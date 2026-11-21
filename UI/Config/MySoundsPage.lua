local _, ns = ...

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

ns.Config.AddPage("mysounds", "My sounds", function(page)
  ns.Config.Heading(page, "Your own sound files", 0)
  ns.Config.Label(page, "Copy .ogg or .mp3 files to Interface/AddOns/ICU/Sounds/Custom, restart the game, "
    .. "then register each one here with a short name. The name shows up in every sound list.", 0, -22, 460)

  ns.Config.Label(page, "File", 0, -76)
  local file = ns.Config.Input(page, 40, -72, 170)
  ns.Config.Label(page, "Name", 230, -76)
  local name = ns.Config.Input(page, 275, -72, 110)

  local box = ns.Config.ListBox(page, 0, -110, 470, 250)

  local function refresh()
    local items = {}
    for _, sound in ipairs(ns.db.mySounds) do
      items[#items + 1] = { text = sound.name .. "  |cff8a7a5a" .. sound.file .. "|r", sound = sound }
    end
    box:SetItems(items, function(item)
      local index = findSound(item.sound.name)
      if index then table.remove(ns.db.mySounds, index) end
      releaseSound(item.sound.name)
      refresh()
    end, function(row)
      local play = ns.Config.Button(row, "Play", 46, function()
        ns.Config.PlayChoice("my:" .. row.item.sound.name)
      end)
      play:SetPoint("RIGHT", row.remove, "LEFT", -4, 0)
      return play
    end)
  end

  local add = ns.Config.Button(page, "Add", 60, function()
    local fileText, nameText = strtrim(file:GetText()), strtrim(name:GetText())
    if fileText == "" or nameText == "" then
      ns.Print("fill in the file and the name")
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
  add:SetPoint("TOPLEFT", 405, -71)

  page.Refresh = refresh
end)
