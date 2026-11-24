local _, ns = ...

local Scanner = {}
ns.Scanner = Scanner

local STEALTH_SPELLS = {
  [1784] = true, [1785] = true, [1786] = true, [1787] = true, -- Stealth
  [1856] = true, [1857] = true, -- Vanish
  [5215] = true, [6783] = true, [9913] = true, -- Prowl
}
local STEALTH_NAMES = { Stealth = true, Vanish = true, Prowl = true }

-- A rogue loses his nameplate the moment he stealths, and the cast event arrives after
-- it on a token that points at nobody; the plate's last name is kept this long.
local GONE_WINDOW = 1.5

local plateKeys = {}
local goneKeys = {}
local cooldowns

local function isStealthSpell(spellID)
  if STEALTH_SPELLS[spellID] then return true end
  local name = C_Spell and C_Spell.GetSpellName and ns.Readable(C_Spell.GetSpellName(spellID))
  return name ~= nil and STEALTH_NAMES[name] == true
end

-- Allies only count when they are on one of the lists; anyone = true returns every player
-- (the right-click menu needs allies that are not listed yet).
function Scanner.InfoFromUnit(unit, anyone)
  if not ns.Readable(UnitExists(unit)) then return nil end
  if not ns.Readable(UnitIsPlayer(unit)) then return nil end
  -- A secret reaction says nothing about the side, so the unit is left out.
  local enemy = ns.Readable(UnitIsEnemy("player", unit))
  if enemy == nil then return nil end
  local ally = not enemy
  local name, second = UnitName(unit)
  local key = ns.Names.Key(ns.Readable(name), ns.Readable(second))
  if not key then return nil end
  local guild = ns.Readable((GetGuildInfo(unit)))
  local marked = ns.People.Mark(ns.db.lists, key, guild, ally)
  if ally and not marked and not anyone then return nil end

  local _, class = UnitClass(unit)
  local level = ns.Readable(UnitLevel(unit))
  local category
  if level then
    local color = level ~= -1 and GetQuestDifficultyColor(level) or nil
    category = ns.Difficulty.Category(level, color, QuestDifficultyColors)
  end

  return {
    key = key,
    class = ns.Readable(class),
    level = level,
    category = category,
    guild = guild,
    marked = marked,
    ally = ally,
    hostile = ns.Readable(UnitCanAttack("player", unit)) and true or false,
  }
end

local function checkTargeting(unit, entry, now)
  if entry.ally then return end
  if not ns.Zone.AllowsFor(entry, "targeting") then
    ns.roster:SetTargeting(entry.key, false)
    return
  end
  local ok, same = pcall(UnitIsUnit, unit .. "target", "player")
  local targeting = ok and ns.Readable(same) == true
  if ns.roster:SetTargeting(entry.key, targeting)
    and cooldowns:Ready("targeting", entry.id, now, ns.db.timers.targetingInterval) then
    ns.Audio.PlayCase("targeting")
  end
end

local function process(unit, now)
  local info = Scanner.InfoFromUnit(unit)
  if not info then return nil end
  local entry, isNew = ns.roster:Seen(info, now)
  if cooldowns:Ready("appear", entry.id, now, ns.db.timers.appearInterval) then
    if ns.Zone.AllowsFor(entry, "sound") then ns.Audio.PlayCase(ns.Alerts.AppearCase(entry)) end
    ns.Fire("APPEAR_ALERT", entry)
  end
  checkTargeting(unit, entry, now)
  if isNew then ns.Fire("ROSTER_CHANGED") end
  return entry
end

-- Every player plate is kept (false = not on the list yet), so an ally added to a list
-- while his plate is already up shows on the next tick.
local function tick()
  local now = GetTime()
  for unit in pairs(plateKeys) do
    local entry = process(unit, now)
    plateKeys[unit] = entry and entry.key or false
  end
  ns.roster:Tick(now)
  ns.Fire("ROSTER_CHANGED")
end

local function onStealthCast(unit, spellID, now)
  local key = plateKeys[unit]
  if not key then
    local gone = goneKeys[unit]
    if gone and now - gone.at <= GONE_WINDOW then key = gone.key end
  end
  if not key and (unit == "target" or unit == "focus") then
    local info = Scanner.InfoFromUnit(unit)
    key = info and info.key
  end
  local entry = key and ns.roster:Get(key)
  if not entry or entry.ally then return end
  ns.roster:SetStealth(entry.key, now)
  if ns.Zone.AllowsFor(entry, "sound") then ns.Audio.PlayCase("stealth") end
  ns.Fire("ROSTER_CHANGED")
end

ns.On("ICU_READY", function()
  ns.roster = ns.Roster.New(ns.db.timers)
  cooldowns = ns.Alerts.NewCooldowns()
  ns.cooldowns = cooldowns
  C_Timer.NewTicker(1, tick)
end)

ns.On("NAME_PLATE_UNIT_ADDED", function(unit)
  if not ns.roster then return end
  local entry = process(unit, GetTime())
  plateKeys[unit] = entry and entry.key or false
end)

ns.On("NAME_PLATE_UNIT_REMOVED", function(unit)
  local key = plateKeys[unit]
  plateKeys[unit] = nil
  if not key then return end
  goneKeys[unit] = { key = key, at = GetTime() }
  ns.roster:SetTargeting(key, false)
end)

ns.On("PLAYER_TARGET_CHANGED", function() if ns.roster then process("target", GetTime()) end end)
ns.On("PLAYER_FOCUS_CHANGED", function() if ns.roster then process("focus", GetTime()) end end)
ns.On("UPDATE_MOUSEOVER_UNIT", function() if ns.roster then process("mouseover", GetTime()) end end)

ns.On("UNIT_SPELLCAST_SUCCEEDED", function(unit, _, spellID)
  if not ns.roster then return end
  spellID = ns.Readable(spellID)
  if not spellID or not isStealthSpell(spellID) then return end
  onStealthCast(unit, spellID, GetTime())
end)

ns.On("PLAYER_REGEN_DISABLED", function()
  if not ns.roster then return end
  ns.roster:EnterCombat()
  ns.Fire("ROSTER_CHANGED")
end)

ns.On("PLAYER_REGEN_ENABLED", function()
  if not ns.roster then return end
  ns.roster:LeaveCombat()
  ns.roster:Tick(GetTime())
  ns.Fire("ROSTER_CHANGED")
  ns.Fire("COMBAT_ENDED")
end)
