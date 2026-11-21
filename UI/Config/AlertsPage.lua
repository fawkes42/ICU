local _, ns = ...

local CASES = {
  { "grey", "|cff9d9d9dGrey|r" },
  { "green", "|cff40c040Green|r" },
  { "yellow", "|cffffff00Yellow|r" },
  { "orange", "|cffff8040Orange|r" },
  { "red", "|cffff2020Red / ??|r" },
  { "blacklistPlayer", "Blacklisted player" },
  { "blacklistGuild", "Blacklisted guild" },
  { "targeting", "Targeting you" },
  { "stealth", "Went into stealth" },
}

local CHANNELS = { "Master", "SFX", "Music", "Ambience", "Dialog" }

ns.Config.AddPage("alerts", "Alerts", function(page)
  ns.Config.Heading(page, "Sound when an enemy shows up, by level color or blacklist", 0)
  local pickers = {}
  for i, case in ipairs(CASES) do
    pickers[#pickers + 1] = ns.Config.SoundPicker(page, case[1], case[2], -24 - (i - 1) * 30)
  end

  local y = -24 - #CASES * 30 - 10
  ns.Config.Label(page, "Sound channel", 0, y - 4, 170)
  local channel = CreateFrame("DropdownButton", nil, page, "WowStyle1DropdownTemplate")
  channel:SetPoint("TOPLEFT", 180, y)
  channel:SetWidth(180)
  channel:SetupMenu(function(_, root)
    for _, name in ipairs(CHANNELS) do
      root:CreateRadio(name, function(value) return ns.db.channel == value end,
        function(value) ns.db.channel = value end, name)
    end
  end)

  function page:Refresh()
    for _, picker in ipairs(pickers) do picker:GenerateMenu() end
    channel:GenerateMenu()
  end
end)
