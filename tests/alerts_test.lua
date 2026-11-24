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
  eq(last, 7)
end)

T("KillCase", function(ns)
  eq(ns.Alerts.KillCase(1), "kill1")
  eq(ns.Alerts.KillCase(5), "kill5")
  eq(ns.Alerts.KillCase(6), "killMulti")
  eq(ns.Alerts.KillCase(12), "killMulti")
end)

T("KillText", function(ns)
  local texts = { kill1 = "First!", kill2 = "Two", killMulti = "Multi x{n}" }
  eq(ns.Alerts.KillText(1, texts, false), "First!")
  eq(ns.Alerts.KillText(2, texts, false), "Two")
  eq(ns.Alerts.KillText(7, texts, false), "Multi x7")
  eq(ns.Alerts.KillText(7, texts, true), "First!")
  eq(ns.Alerts.KillText(3, { kill1 = "{n} down" }, true), "3 down")
end)

T("PickRandom never repeats the last pick", function(ns)
  for r = 1, 2 do
    local pick = ns.Alerts.PickRandom(3, 2, function() return r end)
    eq(pick ~= 2 and pick >= 1 and pick <= 3, true)
  end
  eq(ns.Alerts.PickRandom(1, 1, function() return 1 end), 1)
  eq(ns.Alerts.PickRandom(3, nil, function() return 3 end), 3)
end)

T("UsablePairs skips empty slots", function(ns)
  local pool = { { sound = "none", text = "" }, { sound = "my:bruh", text = "" }, { sound = "none", text = "Hi" } }
  local usable = ns.Alerts.UsablePairs(pool)
  eq(#usable, 2)
  eq(usable[1], 2)
  eq(usable[2], 3)
end)

T("FormatKillText", function(ns)
  eq(ns.Alerts.FormatKillText("x{n} down", 4), "x4 down")
  eq(ns.Alerts.FormatKillText(nil, 4), "")
end)

T("RemovePair shifts the rest up and keeps the size", function(ns)
  local pool = { { sound = "a", text = "1" }, { sound = "b", text = "2" }, { sound = "c", text = "3" } }
  ns.Alerts.RemovePair(pool, 1)
  eq(#pool, 3)
  eq(pool[1].sound, "b")
  eq(pool[2].sound, "c")
  eq(pool[3].sound, "none")
  eq(pool[3].text, "")
end)

T("appear case by list and side", function(ns)
  eq(ns.Alerts.AppearCase({ marked = "player", ally = true }), "blacklistAlly")
  eq(ns.Alerts.AppearCase({ marked = "player" }), "blacklistPlayer")
  eq(ns.Alerts.AppearCase({ marked = "interest", ally = true }), "interestAlly")
  eq(ns.Alerts.AppearCase({ marked = "interest" }), "interestEnemy")
  eq(ns.Alerts.AppearCase({ category = "green" }), "green")
end)

T("interest has its own place keys", function(ns)
  eq(ns.Alerts.PlaceKey({ marked = "interest" }, "sound"), "interestSound")
  eq(ns.Alerts.PlaceKey({ marked = "interest" }, "list"), "interestList")
  eq(ns.Alerts.PlaceKey({ marked = "player", ally = true }, "sound"), "sound")
  eq(ns.Alerts.PlaceKey({ marked = "interest" }, "targeting"), "targeting")
end)

T("joined lists only new members", function(ns)
  local before = { a = "A", b = "B" }
  local joined = ns.Alerts.Joined(before, { a = "A", b = "B", c = "C", d = "D" })
  eq(table.concat(joined, ","), "C,D")
  eq(#ns.Alerts.Joined(before, { a = "A" }), 0)
end)

T("touch starts the interval", function(ns)
  local c = ns.Alerts.NewCooldowns()
  c:Touch("appear", "bob", 100)
  eq(c:Ready("appear", "bob", 150, 300), false)
  eq(c:Ready("appear", "bob", 401, 300), true)
end)
