local _, ns = ...

local Alerts = {}
ns.Alerts = Alerts

local NAMED_KILLS = 5

function Alerts.AppearCase(entry)
  if entry.marked == "player" then return "blacklistPlayer" end
  if entry.marked == "guild" then return "blacklistGuild" end
  return entry.category or "yellow"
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
  local text = same and texts.kill1 or texts[Alerts.KillCase(n)] or ""
  return (text:gsub("{n}", tostring(n)))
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
