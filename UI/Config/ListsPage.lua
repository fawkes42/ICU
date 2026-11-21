local _, ns = ...

local function sortedItems(list)
  local items = {}
  for _, display in pairs(list) do items[#items + 1] = { text = display, key = display } end
  table.sort(items, function(a, b) return a.text:lower() < b.text:lower() end)
  return items
end

local function section(page, kind, title, y)
  ns.Config.Heading(page, title, y)
  local box = ns.Config.ListBox(page, 0, y - 20, 470, 120)
  local input = ns.Config.Input(page, 0, y - 146, 250)
  local function refresh()
    local list = kind == "player" and ns.db.lists.players or ns.db.lists.guilds
    box:SetItems(sortedItems(list), function(item)
      ns.Menus.Toggle(kind, item.key)
      refresh()
    end)
  end
  local function add()
    local text = strtrim(input:GetText())
    if text == "" then return end
    local key = kind == "player" and ns.Names.Key(text) or text
    if not ns.Menus.IsListed(kind, key) then ns.Menus.Toggle(kind, key) end
    input:SetText("")
    input:ClearFocus()
    refresh()
  end
  input:SetScript("OnEnterPressed", add)
  local button = ns.Config.Button(page, "Add", 60, add)
  button:SetPoint("LEFT", input, "RIGHT", 8, 0)
  return refresh
end

ns.Config.AddPage("lists", "Blacklists", function(page)
  local refreshPlayers = section(page, "player", "Players (first name and surname)", 0)
  local refreshGuilds = section(page, "guild", "Guilds", -190)
  function page:Refresh()
    refreshPlayers()
    refreshGuilds()
  end
end)
