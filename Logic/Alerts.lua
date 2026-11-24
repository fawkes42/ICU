local _, ns = ...

local Alerts = {}
ns.Alerts = Alerts

local NAMED_KILLS = 5

function Alerts.AppearCase(entry)
  if entry.marked == "player" then return entry.ally and "blacklistAlly" or "blacklistPlayer" end
  if entry.marked == "guild" then return "blacklistGuild" end
  if entry.marked == "interest" then return entry.ally and "interestAlly" or "interestEnemy" end
  return entry.category or "yellow"
end

local INTEREST_PLACE_KEYS = { sound = "interestSound", list = "interestList" }

function Alerts.PlaceKey(entry, what)
  if entry.marked == "interest" then return INTEREST_PLACE_KEYS[what] or what end
  return what
end

-- before and members are sets { [id] = key }; returns the keys that were not there before.
function Alerts.Joined(before, members)
  local joined = {}
  for id, key in pairs(members) do
    if not before[id] then joined[#joined + 1] = key end
  end
  table.sort(joined)
  return joined
end

local Cooldowns = {}
Cooldowns.__index = Cooldowns

function Alerts.NewCooldowns()
  return setmetatable({ last = {} }, Cooldowns)
end

function Cooldowns:Ready(kind, key, now, interval)
  local id = kind .. "\0" .. key
  local last = self.last[id]
  if last and now - last < interval then return false end
  self.last[id] = now
  return true
end

function Cooldowns:Touch(kind, key, now)
  self.last[kind .. "\0" .. key] = now
end

function Alerts.ZoneAllows(zone, what, places)
  local place = places[zone]
  if not place then return true end
  return place[what] == true
end

function Alerts.KillCase(n)
  if n > NAMED_KILLS then return "killMulti" end
  return "kill" .. n
end

function Alerts.KillText(n, texts, same)
  return Alerts.FormatKillText(same and texts.kill1 or texts[Alerts.KillCase(n)], n)
end

function Alerts.FormatKillText(text, n)
  return ((text or ""):gsub("{n}", tostring(n)))
end

-- A random index from 1..count that is never last (when there is a choice): draw among
-- the others and step over last.
function Alerts.PickRandom(count, last, rand)
  if count <= 1 then return 1 end
  if not last or last > count then return rand(count) end
  local pick = rand(count - 1)
  if pick >= last then pick = pick + 1 end
  return pick
end

-- Removes a pair and appends an empty one, so the pool keeps its fixed size.
function Alerts.RemovePair(pool, index)
  table.remove(pool, index)
  pool[#pool + 1] = { sound = "none", text = "" }
end

function Alerts.UsablePairs(pool)
  local usable = {}
  for index, pair in ipairs(pool) do
    if (pair.sound and pair.sound ~= "none") or (pair.text and pair.text ~= "") then
      usable[#usable + 1] = index
    end
  end
  return usable
end

local Streak = {}
Streak.__index = Streak

function Alerts.NewStreak()
  return setmetatable({ count = 0, last = nil }, Streak)
end

function Streak:Kill(now, window)
  if self.last and now - self.last <= window then
    self.count = self.count + 1
  else
    self.count = 1
  end
  self.last = now
  return self.count
end
