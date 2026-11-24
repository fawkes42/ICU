local _, ns = ...
local L = ns.L

local REASON_COLOR = "|cff8f8574"

-- which = "blacklist" | "interest" for players, nil for guilds.
local function sortedItems(records, which)
  local items = {}
  for _, record in pairs(records) do
    if not which or record.list == which then
      local text = record.name
      if record.reason then text = text .. "  " .. REASON_COLOR .. "— " .. record.reason .. "|r" end
      items[#items + 1] = { text = text, key = record.name, sort = record.name:lower() }
    end
  end
  table.sort(items, function(a, b) return a.sort < b.sort end)
  return items
end

local function editButton(kind)
  return function(row)
    local button = ns.Config.Button(row, L["Reason"], 70, function()
      if row.item then ns.Menus.AskReason(kind, row.item.key) end
    end)
    button:SetPoint("RIGHT", row.remove, "LEFT", -6, 0)
    return button
  end
end

-- kind = "player" | "guild"; which = the player list this section shows.
local function section(layout, kind, which, title, placeholder, emptyText)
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
    local records = kind == "player" and ns.db.lists.players or ns.db.lists.guilds
    box:SetItems(sortedItems(records, which), function(item)
      if kind == "player" then
        ns.People.RemovePlayer(ns.db.lists, item.key)
      else
        ns.People.RemoveGuild(ns.db.lists, item.key)
      end
      ns.Menus.Remark()
    end, editButton(kind), emptyText)
  end
  local function add()
    local text = strtrim(field:GetText())
    if text == "" then return end
    if kind == "player" then
      ns.People.AddPlayer(ns.db.lists, ns.Names.Key(text), which)
    elseif not ns.People.Guild(ns.db.lists, text) then
      ns.People.SetGuild(ns.db.lists, text)
    end
    ns.Menus.Remark()
    field:SetText("")
    field:ClearFocus()
  end
  field:SetScript("OnEnterPressed", add)
  local button = ns.Config.Button(inputRow, L["Add"], 90, add)
  button:SetPoint("LEFT", field, "RIGHT", 10, 0)
  card:Done()
  return refresh
end

ns.Config.AddPage("lists", "Lists", function(page)
  local layout = ns.Config.Layout(page, L["Lists"],
    L["People you want to know about, with an optional reason. You can also right click a row of the list or anyone's portrait."])
  local refreshers = {
    section(layout, "player", "blacklist", L["Blacklisted players"], L["first name and surname"],
      L["No player on the blacklist yet."]),
    section(layout, "guild", nil, L["Blacklisted guilds"], L["guild name"], L["No guild on the blacklist yet."]),
    section(layout, "player", "interest", L["Interest"], L["first name and surname"],
      L["No player on the interest list yet."]),
  }
  page.sections = #refreshers
  function page:Refresh()
    for _, refresh in ipairs(refreshers) do refresh() end
  end
  -- A reason saved from the popup, or a move between lists, changes more than one section.
  ns.On("LISTS_CHANGED", function() page:Refresh() end)
end)
