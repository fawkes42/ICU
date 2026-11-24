local _, ns = ...
local L = ns.L

local LABEL_WIDTH = 180
local COLUMN = 90

ns.Config.AddPage("places", "Places", function(page)
  local layout = ns.Config.Layout(page, L["Places"],
    L["Where ICU warns you. Killing blow sounds play everywhere."])
  local places = {
    { "world", L["Open world"] },
    { "city", L["Capital cities"] },
    { "sanctuary", L["Sanctuaries"] },
    { "instance", L["Dungeons and raids"] },
    { "battleground", L["Battlegrounds"] },
  }
  local checks = {}

  -- Two cards: five columns do not fit the window's width.
  local function placeTable(title, columns)
    local card = layout:Card(title)
    local header = card:Row(30)
    for c, column in ipairs(columns) do
      ns.Config.Text(header, column[2], LABEL_WIDTH + (c - 1) * COLUMN, COLUMN, ns.Config.COLOR.header)
    end
    for _, place in ipairs(places) do
      local row = card:Row()
      ns.Config.Text(row, place[2], 0, LABEL_WIDTH)
      local settings = ns.db.places[place[1]]
      for c, column in ipairs(columns) do
        checks[#checks + 1] = ns.Config.Check(row, LABEL_WIDTH + (c - 1) * COLUMN, nil,
          function() return settings[column[1]] end,
          function(on)
            settings[column[1]] = on
            ns.Fire("ROSTER_CHANGED")
          end)
      end
    end
    card:Done()
  end

  placeTable(L["Enemies and blacklist"], { { "sound", L["Sound"] }, { "list", L["List"] }, { "targeting", L["Targeting you"] } })
  placeTable(L["Interest"], { { "interestSound", L["Sound"] }, { "interestList", L["List"] } })

  function page:Refresh()
    for _, check in ipairs(checks) do check:Refresh() end
  end
end)
