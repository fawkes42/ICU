local QUIET = { sound = false, list = false, targeting = false }
local PLACES = {
  world = { sound = true, list = true, targeting = true },
  city = QUIET,
  sanctuary = QUIET,
  instance = QUIET,
  battleground = { sound = false, list = true, targeting = true },
}

T("AppearCase priority", function(ns)
  eq(ns.Alerts.AppearCase({ marked = "player", category = "grey" }), "blacklistPlayer")
  eq(ns.Alerts.AppearCase({ marked = "guild", category = "red" }), "blacklistGuild")
  eq(ns.Alerts.AppearCase({ category = "orange" }), "orange")
  eq(ns.Alerts.AppearCase({}), "yellow")
end)

T("cooldown blocks for interval", function(ns)
  local cd = ns.Alerts.NewCooldowns()
  eq(cd:Ready("appear", "Bob", 0, 300), true)
  eq(cd:Ready("appear", "Bob", 299, 300), false)
  eq(cd:Ready("targeting", "Bob", 299, 30), true)
  eq(cd:Ready("appear", "Ann", 299, 300), true)
  eq(cd:Ready("appear", "Bob", 300, 300), true)
end)

T("zones", function(ns)
  eq(ns.Alerts.ZoneAllows("world", "sound", PLACES), true)
  eq(ns.Alerts.ZoneAllows("city", "sound", PLACES), false)
  eq(ns.Alerts.ZoneAllows("battleground", "sound", PLACES), false)
  eq(ns.Alerts.ZoneAllows("battleground", "list", PLACES), true)
  eq(ns.Alerts.ZoneAllows("battleground", "targeting", PLACES), true)
  eq(ns.Alerts.ZoneAllows("instance", "list", PLACES), false)
  eq(ns.Alerts.ZoneAllows("nowhere", "sound", PLACES), true)
end)

T("streak", function(ns)
  local s = ns.Alerts.NewStreak()
  eq(s:Kill(0, 10), 1)
  eq(s:Kill(5, 10), 2)
  eq(s:Kill(9, 10), 3)
  eq(s:Kill(30, 10), 1)
  local t = ns.Alerts.NewStreak()
  local last
  for i = 1, 7 do last = t:Kill(i, 10) end
  eq(last, 5)
end)
