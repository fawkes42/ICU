local _, ns = ...
local L = ns.L

local CHANNELS = { "Master", "SFX", "Music", "Ambience", "Dialog" }
local LABEL_WIDTH = 200

local function addCase(card, case, label, color, pickers)
  local row = card:Row()
  ns.Config.Text(row, label, 0, LABEL_WIDTH, color)
  pickers[#pickers + 1] = ns.Config.SoundPicker(row, case, LABEL_WIDTH + 10)
end

ns.Config.AddPage("alerts", "Alerts", function(page)
  local layout = ns.Config.Layout(page, L["Alerts"],
    L["The sound that plays when an enemy shows up. Blacklists win over the level color."])
  local pickers = {}

  local byLevel = layout:Card(L["By level color"])
  addCase(byLevel, "grey", L["Grey"], { .62, .62, .62 }, pickers)
  addCase(byLevel, "green", L["Green"], { .25, .75, .25 }, pickers)
  addCase(byLevel, "yellow", L["Yellow"], { 1, 1, 0 }, pickers)
  addCase(byLevel, "orange", L["Orange"], { 1, .5, .25 }, pickers)
  addCase(byLevel, "red", L["Red / ??"], { 1, .13, .13 }, pickers)
  byLevel:Done()

  local special = layout:Card(L["Special"])
  addCase(special, "blacklistPlayer", L["Blacklisted player"], nil, pickers)
  addCase(special, "blacklistGuild", L["Blacklisted guild"], nil, pickers)
  addCase(special, "blacklistAlly", L["Blacklisted ally"], nil, pickers)
  addCase(special, "interestAlly", L["Interest: ally"], nil, pickers)
  addCase(special, "interestEnemy", L["Interest: enemy"], nil, pickers)
  addCase(special, "targeting", L["Targeting you"], nil, pickers)
  addCase(special, "stealth", L["Went into stealth"], nil, pickers)
  special:Done()

  local group = layout:Card(L["Group"])
  local checks = {}
  checks[1] = ns.Config.Check(group:Row(), 0, L["Card when someone from your lists joins your group"],
    function() return ns.db.groupCard end, function(on) ns.db.groupCard = on end)
  local groupHelp = group:Row(40)
  ns.Config.Text(groupHelp, L["The sound and the chat line always play; this only turns the card off. /icu card shows a sample."],
    0, group.width, ns.Config.COLOR.muted)
  group:Done()

  local volume = layout:Card(L["Volume"])
  local row = volume:Row()
  ns.Config.Text(row, L["Sound channel"], 0, LABEL_WIDTH)
  local channel = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
  channel:SetPoint("LEFT", LABEL_WIDTH + 10, 0)
  channel:SetWidth(200)
  channel:SetupMenu(function(_, root)
    for _, name in ipairs(CHANNELS) do
      root:CreateRadio(name, function(value) return ns.db.channel == value end,
        function(value) ns.db.channel = value end, name)
    end
  end)
  local help = volume:Row(48)
  ns.Config.Text(help, L["The volume slider (Options > Audio) that controls ICU. Master follows only the master volume, so ICU plays even with game effects turned down."],
    0, volume.width, ns.Config.COLOR.muted)
  volume:Done()

  function page:Refresh()
    for _, picker in ipairs(pickers) do picker:GenerateMenu() end
    for _, check in ipairs(checks) do check:Refresh() end
    channel:GenerateMenu()
  end
end)
