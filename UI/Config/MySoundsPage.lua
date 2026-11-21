local _, ns = ...
local L = ns.L

local function findSound(name)
  for index, sound in ipairs(ns.db.mySounds) do
    if sound.name == name then return index, sound end
  end
end

-- Cases that used a removed sound go back to their default.
local function releaseSound(name)
  for case, choice in pairs(ns.db.sounds) do
    if choice == "my:" .. name then ns.db.sounds[case] = ns.DB.Defaults.sounds[case] end
  end
end

local function step(card, number, text)
  local row = card:Row(32)
  local badge = CreateFrame("Frame", nil, row, "BackdropTemplate")
  badge:SetSize(22, 22)
  badge:SetPoint("LEFT", 0, 0)
  badge:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
  badge:SetBackdropColor(.23, .18, .11, 1)
  local digit = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  digit:SetPoint("CENTER")
  digit:SetText(number)
  ns.Config.Text(row, text, 34, card.width - 34)
end

local function placeholder(field, text)
  local hint = field:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  hint:SetPoint("LEFT", 10, 0)
  hint:SetText(text)
  ns.Config.Paint(hint, ns.Config.COLOR.muted)
  field:HookScript("OnTextChanged", function(self) hint:SetShown(self:GetText() == "") end)
end

ns.Config.AddPage("mysounds", "My sounds", function(page)
  local layout = ns.Config.Layout(page, L["My sounds"], L["Use your own sound files in any alert."])

  local how = layout:Card(L["How to add a sound"])
  step(how, 1, L["Copy an .ogg or .mp3 file to Interface/AddOns/ICU/Sounds/Custom"])
  step(how, 2, L["Restart the game (new files only load when the game starts)"])
  step(how, 3, L["Type the file name and a short name below, then Add"])
  how:Done()

  local mine = layout:Card(L["Your sounds"])
  local inputRow = mine:Row(44)
  local file = ns.Config.Field(inputRow, 210)
  file:SetPoint("LEFT", 0, 0)
  placeholder(file, L["file name, e.g. bruh.ogg"])
  local name = ns.Config.Field(inputRow, 150)
  name:SetPoint("LEFT", file, "RIGHT", 10, 0)
  placeholder(name, L["short name"])

  local boxRow = mine:Row(200)
  local box = ns.Config.ListBox(boxRow, mine.width, 190)
  box:SetPoint("TOPLEFT", 0, -4)

  local function refresh()
    local items = {}
    for _, sound in ipairs(ns.db.mySounds) do
      items[#items + 1] = { text = sound.name .. "   |cff8f8574" .. sound.file .. "|r", sound = sound }
    end
    box:SetItems(items, function(item)
      local index = findSound(item.sound.name)
      if index then table.remove(ns.db.mySounds, index) end
      releaseSound(item.sound.name)
      refresh()
    end, function(row)
      local play = ns.Config.Button(row, L["Play"], 64, function()
        ns.Config.PlayChoice("my:" .. row.item.sound.name)
      end)
      play:SetPoint("RIGHT", row.remove, "LEFT", -8, 0)
      return play
    end, L["No sound yet."])
  end

  local add = ns.Config.Button(inputRow, L["Add"], 90, function()
    local fileText, nameText = strtrim(file:GetText()), strtrim(name:GetText())
    if fileText == "" or nameText == "" then
      ns.Print(L["fill in the file and the name"])
      return
    end
    local _, existing = findSound(nameText)
    if existing then
      existing.file = fileText
    else
      table.insert(ns.db.mySounds, { file = fileText, name = nameText })
    end
    file:SetText("")
    name:SetText("")
    file:ClearFocus()
    name:ClearFocus()
    refresh()
    ns.Config.PlayChoice("my:" .. nameText)
  end)
  add:SetPoint("LEFT", name, "RIGHT", 10, 0)
  mine:Done()

  page.Refresh = refresh
end)
