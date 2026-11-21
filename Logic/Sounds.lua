local _, ns = ...

local Sounds = {}
ns.Sounds = Sounds

Sounds.CUSTOM_PATH = "Interface\\AddOns\\ICU\\Sounds\\Custom\\"

-- kitName is the key in the client's SOUNDKIT table; Bind keeps the ones this client has.
Sounds.BuiltIn = {
  { id = "ping", label = "Map Ping", kitName = "MAP_PING" },
  { id = "tell", label = "Whisper", kitName = "TELL_MESSAGE" },
  { id = "readycheck", label = "Ready Check", kitName = "READY_CHECK" },
  { id = "raidwarning", label = "Raid Warning", kitName = "RAID_WARNING" },
  { id = "bosswhisper", label = "Boss Whisper", kitName = "UI_RAID_BOSS_WHISPER_WARNING" },
  { id = "alarm", label = "Alarm Clock", kitName = "ALARM_CLOCK_WARNING_3" },
  { id = "invite", label = "Party Invite", kitName = "IG_PLAYER_INVITE" },
  { id = "toast", label = "Friend Online", kitName = "UI_BNET_TOAST" },
}

function Sounds.Bind(list, soundKit)
  local bound = {}
  for _, sound in ipairs(list) do
    local kit = soundKit[sound.kitName]
    if type(kit) == "number" then
      bound[#bound + 1] = { id = sound.id, label = sound.label, kitName = sound.kitName, kit = kit }
    end
  end
  return bound
end

-- A saved "game:" choice the client does not have goes back to its default, or to
-- "none" when the default is missing too. Returns whether anything changed.
function Sounds.Repair(sounds, defaults, available)
  local have = {}
  for _, sound in ipairs(available) do have["game:" .. sound.id] = true end
  local changed = false
  for case, choice in pairs(sounds) do
    if type(choice) == "string" and choice:find("^game:") and not have[choice] then
      local default = defaults[case]
      sounds[case] = (default and have[default]) and default or "none"
      changed = true
    end
  end
  return changed
end

function Sounds.Resolve(choice, mySounds, builtIn)
  if type(choice) ~= "string" or choice == "none" then return nil end
  local kind, id = choice:match("^(%a+):(.+)$")
  if kind == "game" then
    for _, sound in ipairs(builtIn) do
      if sound.id == id then return { kit = sound.kit } end
    end
  elseif kind == "my" then
    for _, sound in ipairs(mySounds) do
      if sound.name == id then return { file = Sounds.CUSTOM_PATH .. sound.file } end
    end
  end
  return nil
end
