local _, ns = ...
local L = ns.L

local function sortedItems(list)
  local items = {}
  for _, display in pairs(list) do items[#items + 1] = { text = display, key = display } end
  table.sort(items, function(a, b) return a.text:lower() < b.text:lower() end)
  return items
end

local function section(layout, kind, title, placeholder, emptyText)
  local card = layout:Card(title)
  local inputRow = card:Row(44)
  local field = ns.Config.Field(inputRow, 300)
  field:SetPoint("LEFT", 0, 0)
  local hint = inputRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  hint:SetPoint("LEFT", field, "LEFT", 10, 0)
  hint:SetText(placeholder)
  ns.Config.Paint(hint, ns.Config.COLOR.muted)
  field:HookScript("OnTextChanged", function(self) hint:SetShown(self:GetText() == "") end)

  local boxRow = card:Row(170)
  local box = ns.Config.ListBox(boxRow, card.width, 160)
  box:SetPoint("TOPLEFT", 0, -4)

  local function refresh()
    local list = kind == "player" and ns.db.lists.players or ns.db.lists.guilds
    box:SetItems(sortedItems(list), function(item)
      ns.Menus.Toggle(kind, item.key)
      refresh()
    end, nil, emptyText)
  end
  local function add()
    local text = strtrim(field:GetText())
    if text == "" then return end
    local key = kind == "player" and ns.Names.Key(text) or text
    if not ns.Menus.IsListed(kind, key) then ns.Menus.Toggle(kind, key) end
    field:SetText("")
    field:ClearFocus()
    refresh()
  end
  field:SetScript("OnEnterPressed", add)
  local button = ns.Config.Button(inputRow, L["Add"], 90, add)
  button:SetPoint("LEFT", field, "RIGHT", 10, 0)
  card:Done()
  return refresh
end

ns.Config.AddPage("lists", "Blacklists", function(page)
  local layout = ns.Config.Layout(page, L["Blacklists"],
    L["Players and guilds you always want to hear about. You can also right click a row of the list, or an enemy's portrait."])
  local refreshPlayers = section(layout, "player", L["Players"], L["first name and surname"],
    L["No player on the blacklist yet."])
  local refreshGuilds = section(layout, "guild", L["Guilds"], L["guild name"], L["No guild on the blacklist yet."])
  function page:Refresh()
    refreshPlayers()
    refreshGuilds()
  end
end)
