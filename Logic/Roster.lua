local _, ns = ...

local Roster = {}
Roster.__index = Roster
ns.Roster = Roster

function Roster.New(opts)
  return setmetatable({
    opts = opts,
    entries = {},
    inCombat = false,
    frozen = nil,
    inverted = false,
    arrivals = 0,
  }, Roster)
end

function Roster:Get(key)
  return key and self.entries[ns.Names.Fold(key)]
end

function Roster:Count()
  local n = 0
  for _ in pairs(self.entries) do n = n + 1 end
  return n
end

function Roster:Seen(info, now)
  if not info.key then return nil end
  local id = ns.Names.Fold(info.key)
  local entry = self.entries[id]
  local isNew = entry == nil
  if isNew then
    self.arrivals = self.arrivals + 1
    entry = { key = info.key, id = id, arrival = self.arrivals }
    self.entries[id] = entry
    if self.inCombat then entry.locked = true end
  end
  entry.class = info.class or entry.class
  entry.level = info.level or entry.level
  entry.category = info.category or entry.category
  entry.guild = info.guild or entry.guild
  entry.marked = info.marked
  entry.ally = info.ally
  entry.hostile = info.hostile
  entry.forgotten = nil
  entry.lastSeen = now
  entry.gone = nil
  entry.stealth = nil
  return entry, isNew
end

-- Out of combat the entry goes now; in combat it waits, because removing a row would shift
-- the rows below it under secure buttons that cannot move until combat ends.
function Roster:Forget(key)
  local entry = self:Get(key)
  if not entry then return end
  if self.inCombat then
    entry.forgotten = true
  else
    self.entries[entry.id] = nil
  end
end

function Roster.InMain(entry, separate)
  return not (separate and Roster.InInterest(entry))
end

function Roster.InInterest(entry)
  return entry.marked == "interest" and not entry.hostile
end

function Roster:SetTargeting(key, targeting)
  local entry = self:Get(key)
  if not entry then return false end
  local changedToTrue = targeting and not entry.targeting
  entry.targeting = targeting or nil
  return changedToTrue and true or false
end

function Roster:SetStealth(key, now)
  local entry = self:Get(key)
  if not entry then return end
  entry.stealth = true
  entry.lastSeen = now
  entry.gone = nil
end

function Roster:Tick(now)
  local changed = false
  for id, entry in pairs(self.entries) do
    local idle = now - entry.lastSeen
    local fadeAfter = entry.stealth and self.opts.stealthFadeAfter or self.opts.fadeAfter
    if not entry.gone and idle >= fadeAfter then
      entry.gone = true
      changed = true
    end
    -- In combat a removed row would shift the rows below it under secure click
    -- buttons that can no longer be moved, so rows only leave out of combat.
    if not self.inCombat and idle >= self.opts.removeAfter then
      self.entries[id] = nil
      changed = true
    end
  end
  return changed
end

local UNMARKED = 6

local function markRank(entry)
  local marked = entry.marked
  if marked == "player" then return entry.ally and 3 or 1 end
  if marked == "guild" then return 2 end
  if marked == "interest" then return entry.ally and 5 or 4 end
  return UNMARKED
end

local function sorted(entries, inverted)
  local list = {}
  for _, entry in pairs(entries) do list[#list + 1] = entry end
  table.sort(list, function(a, b)
    local aMark, bMark = markRank(a), markRank(b)
    if aMark ~= bMark then return aMark < bMark end
    local aMarked = aMark ~= UNMARKED
    local aRank, bRank = ns.Difficulty.Rank(a.category), ns.Difficulty.Rank(b.category)
    if aRank ~= bRank then
      if inverted and not aMarked then return aRank < bRank end
      return aRank > bRank
    end
    return a.id < b.id
  end)
  return list
end

function Roster:EnterCombat()
  self.inCombat = true
  self.frozen = sorted(self.entries, self.inverted)
  self.frozenBy = {}
  for _, entry in pairs(self.entries) do
    entry.atCombatStart = { marked = entry.marked, hostile = entry.hostile, ally = entry.ally }
  end
end

function Roster:LeaveCombat()
  self.inCombat = false
  self.frozen = nil
  self.frozenBy = nil
  for id, entry in pairs(self.entries) do
    entry.locked = nil
    entry.atCombatStart = nil
    if entry.forgotten then self.entries[id] = nil end
  end
end

local function only(list, filter)
  if not filter then return list end
  local out = {}
  for _, entry in ipairs(list) do
    if filter(entry) then out[#out + 1] = entry end
  end
  return out
end

function Roster:Rows(maxRows, inverted, filter)
  local rows = {}
  if self.inCombat then
    -- Which list a row is on is decided once per combat (filters are stable, one per
    -- list): a row moving between lists would slide under another row's secure button.
    local frozen = self.frozenBy[filter or false]
    if not frozen then
      frozen = only(self.frozen, filter and function(entry) return filter(entry.atCombatStart or entry) end)
      self.frozenBy[filter or false] = frozen
    end
    local shown = math.min(#frozen, maxRows)
    for i = 1, shown do rows[i] = frozen[i] end
    local late = {}
    for _, entry in pairs(self.entries) do
      if entry.locked and (not filter or filter(entry)) then late[#late + 1] = entry end
    end
    table.sort(late, function(a, b) return a.arrival < b.arrival end)
    for _, entry in ipairs(late) do rows[#rows + 1] = entry end
    return rows, #frozen - shown
  end
  self.inverted = inverted
  local list = only(sorted(self.entries, inverted), filter)
  local shown = math.min(#list, maxRows)
  for i = 1, shown do rows[i] = list[i] end
  return rows, #list - shown
end
