local _, ns = ...
local L = ns.L

local CASES = {
  "grey", "green", "yellow", "orange", "red", "blacklistPlayer", "blacklistGuild", "blacklistAlly",
  "interestAlly", "interestEnemy", "targeting", "stealth",
  "kill1", "kill2", "kill3", "kill4", "kill5", "killMulti",
}

local function findCase(name)
  for _, case in ipairs(CASES) do
    if case:lower() == name:lower() then return case end
  end
end

local function test(rest)
  local case = findCase(rest or "")
  if not case then
    ns.Print(L["usage: /icu test <%s>"]:format(table.concat(CASES, "|")))
    return
  end
  local streak = case == "killMulti" and 6 or tonumber(case:match("^kill(%d)$"))
  if streak and ns.KillingBlow then
    ns.KillingBlow.Announce(streak)
    return
  end
  if not ns.Audio.PlayCase(case) then
    ns.Print(L['%s: no sound ("%s" does not play on this client)']:format(case, tostring(ns.db.sounds[case])))
  end
end

ns.Slash.Register("test", test)
