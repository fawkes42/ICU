local _, ns = ...
local L = ns.L

local CASES = { "kill1", "kill2", "kill3", "kill4", "kill5", "killMulti" }
local PAIRS = 8
local ROW = 38
local ADD_ROW = 44

local function caseLabel(case)
  if case == "killMulti" then return L["6th and up"] end
  return L["Kill #%d"]:format(tonumber(case:match("%d")))
end

-- A text field saved on Enter or when it loses focus; enabled() greys it out when false.
local function textField(row, width, get, set, enabled)
  local field = ns.Config.Field(row, width)
  local function save() set(field:GetText()) end
  field:SetScript("OnEnterPressed", function(self)
    save()
    self:ClearFocus()
  end)
  field:HookScript("OnEditFocusLost", save)
  field.Refresh = function(self)
    self:SetText(get() or "")
    local on = not enabled or enabled()
    self:SetEnabled(on)
    self:SetAlpha(on and 1 or .4)
  end
  return field
end

local function lastUsedPair()
  local last = 0
  for index, pair in ipairs(ns.db.killPool) do
    if pair.sound ~= "none" or (pair.text or "") ~= "" then last = index end
  end
  return last
end

ns.Config.AddPage("killingblow", "Killing blow", function(page)
  local layout = ns.Config.Layout(page, L["Killing blow"],
    L["A sound and a text for each kill. {n} in a text becomes the number of kills in the streak."])
  local pickers, texts = {}, {}
  local streak, random, showMode

  local modeCard = layout:Card(L["Mode"])
  local modeRow = modeCard:Row()
  ns.Config.Text(modeRow, L["How ICU picks the sound and the text"], 0, 260)
  local mode = CreateFrame("DropdownButton", nil, modeRow, "WowStyle1DropdownTemplate")
  mode:SetPoint("LEFT", 270, 0)
  mode:SetWidth(200)
  mode:SetupMenu(function(_, root)
    for _, option in ipairs({ { "streak", L["By streak"] }, { "random", L["Random"] } }) do
      root:CreateRadio(option[2], function(value) return ns.db.killMode == value end, function(value)
        ns.db.killMode = value
        showMode()
      end, option[1])
    end
  end)
  modeCard:Done()

  local options = layout:Card(L["Options"])
  local showRow = options:Row()
  local show = ns.Config.Check(showRow, 0, L["Show the text on screen"],
    function() return ns.db.killText end, function(on) ns.db.killText = on end)
  local same = ns.Config.Check(showRow, 260, L["Same text for every kill"],
    function() return ns.db.sameKillText end, function(on)
      ns.db.sameKillText = on
      for _, text in ipairs(texts) do text:Refresh() end
    end)
  local windowRow = options:Row()
  ns.Config.Text(windowRow, L["The streak ends after no kill for"], 0, 250)
  local window = ns.Config.Number(windowRow, 260, function() return ns.db.timers.streakWindow end,
    function(value) ns.db.timers.streakWindow = value end, 1, L["seconds"])
  options:Done()

  -- The streak and the random cards take the same place, last on the page, so the random
  -- one can grow and shrink; only the chosen mode's card shows.
  local top = layout.y
  streak = layout:Card(L["By streak"])
  for _, case in ipairs(CASES) do
    local row = streak:Row(ROW)
    ns.Config.Text(row, caseLabel(case), 0, 90)
    local dropdown, play = ns.Config.SoundPicker(row, case, 96, 160)
    pickers[#pickers + 1] = dropdown
    local text = textField(row, streak.width - 96 - 160 - 10 - 64 - 14,
      function() return L[ns.db.killTexts[case] or ""] end,
      function(value) ns.db.killTexts[case] = value end,
      function() return case == "kill1" or not ns.db.sameKillText end)
    text:SetPoint("LEFT", play, "RIGHT", 14, 0)
    texts[#texts + 1] = text
  end
  streak:Done()

  layout.y = top
  random = layout:Card(L["Random pairs"])
  local help = random:Row(30)
  ns.Config.Text(help, L["Each kill draws one pair that has a sound or a text, never the same pair twice in a row."],
    0, random.width, ns.Config.COLOR.muted)
  local rows = {}
  local refreshPairs
  for index = 1, PAIRS do
    local rowTop = random.y
    local row = random:Row(ROW)
    row.top = rowTop
    ns.Config.Text(row, "#" .. index, 0, 30, ns.Config.COLOR.muted)
    -- Read through ns.db.killPool[index] on every call: removing a pair shifts the tables.
    local dropdown, play = ns.Config.SoundDropdown(row, 36, 160,
      function() return ns.db.killPool[index].sound end,
      function(value) ns.db.killPool[index].sound = value end)
    pickers[#pickers + 1] = dropdown
    local text = textField(row, random.width - 36 - 160 - 10 - 64 - 14 - 34,
      function() return ns.db.killPool[index].text end,
      function(value) ns.db.killPool[index].text = value end)
    text:SetPoint("LEFT", play, "RIGHT", 14, 0)
    texts[#texts + 1] = text
    local remove = CreateFrame("Button", nil, row, "UIPanelCloseButtonNoScripts")
    remove:SetSize(24, 24)
    remove:SetPoint("RIGHT", 0, 0)
    remove:SetScript("OnClick", function()
      ns.Alerts.RemovePair(ns.db.killPool, index)
      ns.db.killPairs = math.max(1, ns.db.killPairs - 1)
      refreshPairs()
    end)
    rows[index] = row
  end
  local addRow = CreateFrame("Frame", nil, random)
  addRow:SetSize(random.width, ADD_ROW)
  local add = ns.Config.Button(addRow, L["+ Add pair"], 170, function()
    ns.db.killPairs = math.min(PAIRS, ns.db.killPairs + 1)
    refreshPairs()
  end)
  add:SetPoint("LEFT", 0, 0)
  random:Done()

  function refreshPairs()
    local count = math.max(1, math.min(PAIRS, ns.db.killPairs))
    for index, row in ipairs(rows) do row:SetShown(index <= count) end
    addRow:ClearAllPoints()
    addRow:SetPoint("TOPLEFT", rows[count], "BOTTOMLEFT", 0, 0)
    addRow:SetShown(count < PAIRS)
    random:SetHeight(-rows[count].top + ROW + (count < PAIRS and ADD_ROW or 0) + ns.Config.CARD_PAD - 4)
    for _, text in ipairs(texts) do text:Refresh() end
    for _, picker in ipairs(pickers) do picker:GenerateMenu() end
    showMode()
  end

  function showMode()
    local isRandom = ns.db.killMode == "random"
    streak:SetShown(not isRandom)
    random:SetShown(isRandom)
    local card = isRandom and random or streak
    ns.Config.SetPageHeight(page, -top + card:GetHeight() + 16)
  end

  function page:Refresh()
    ns.db.killPairs = math.max(ns.db.killPairs, lastUsedPair(), 1)
    mode:GenerateMenu()
    show:Refresh()
    same:Refresh()
    window:Refresh()
    refreshPairs()
  end
end)
