local _, ns = ...
local L = ns.L

local Slash = { commands = {} }
ns.Slash = Slash

function Slash.Register(sub, fn)
  Slash.commands[sub] = fn
end

-- Runs when /icu has no subcommand; the config window replaces it once it exists.
Slash.default = function() ns.Print(L["loaded"]) end

SLASH_ICU1 = "/icu"
SlashCmdList.ICU = function(input)
  local sub, rest = (input or ""):match("^%s*(%S*)%s*(.-)%s*$")
  local fn = Slash.commands[sub:lower()]
  if fn then
    fn(rest)
  else
    Slash.default()
  end
end

Slash.Register("sounds", function()
  local names = {}
  for _, sound in ipairs(ns.Sounds.Available) do names[#names + 1] = sound.id end
  local missing = #ns.Sounds.BuiltIn - #ns.Sounds.Available
  ns.Print(L["game sounds: %s (%d missing on this client)"]:format(table.concat(names, ", "), missing))
end)
