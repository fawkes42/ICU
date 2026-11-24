local BUILT_IN = { { id = "ping", label = "Map Ping", kitName = "MAP_PING", kit = 3175 } }
local MINE = { { file = "bruh.ogg", name = "bruh" } }

T("Resolve", function(ns)
  eq(ns.Sounds.Resolve("none", MINE, BUILT_IN), nil)
  eq(ns.Sounds.Resolve(nil, MINE, BUILT_IN), nil)
  eq(ns.Sounds.Resolve("game:ping", MINE, BUILT_IN).kit, 3175)
  eq(ns.Sounds.Resolve("my:bruh", MINE, BUILT_IN).file, "Interface\\AddOns\\ICU\\Sounds\\Custom\\bruh.ogg")
end)

T("Resolve unknown my sound", function(ns)
  eq(ns.Sounds.Resolve("my:gone", MINE, BUILT_IN), nil)
  eq(ns.Sounds.Resolve("game:nope", MINE, BUILT_IN), nil)
  eq(ns.Sounds.Resolve("weird", MINE, BUILT_IN), nil)
end)

T("Bind keeps only kits the client has", function(ns)
  local list = { { id = "a", kitName = "A" }, { id = "b", kitName = "MISSING" } }
  local bound = ns.Sounds.Bind(list, { A = 11 })
  eq(#bound, 1)
  eq(bound[1].kit, 11)
end)

T("every default sound is a built-in id", function(ns)
  local known = {}
  for _, sound in ipairs(ns.Sounds.BuiltIn) do known["game:" .. sound.id] = true end
  for case, choice in pairs(ns.DB.Defaults.sounds) do
    if choice ~= "none" and not known[choice] then error("default for " .. case .. " is unknown: " .. choice) end
  end
end)

T("Repair puts missing game sounds back to the default", function(ns)
  local available = { { id = "ping" }, { id = "toast" } }
  local sounds = { a = "game:levelup", b = "game:ping", c = "my:bruh", d = "game:gone", e = "none" }
  local defaults = { a = "game:toast", b = "game:toast", c = "game:toast", d = "game:alsogone", e = "game:ping" }
  eq(ns.Sounds.Repair(sounds, defaults, available), true)
  eq(sounds.a, "game:toast")
  eq(sounds.b, "game:ping")
  eq(sounds.c, "my:bruh")
  eq(sounds.d, "none")
  eq(sounds.e, "none")
  eq(ns.Sounds.Repair(sounds, defaults, available), false)
end)

T("no built-in sound the Forever client lacks", function(ns)
  for _, sound in ipairs(ns.Sounds.BuiltIn) do
    if sound.id == "levelup" or sound.id == "questfailed" or sound.id == "bosswhisper" then error("still listed: " .. sound.id) end
  end
end)
