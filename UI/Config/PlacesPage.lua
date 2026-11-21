local _, ns = ...

local PLACES = {
  { "world", "Open world" },
  { "city", "Capital cities" },
  { "sanctuary", "Sanctuaries" },
  { "instance", "Dungeons and raids" },
  { "battleground", "Battlegrounds" },
}
local COLUMNS = { { "sound", "Sound" }, { "list", "List" }, { "targeting", "Targeting you" } }

ns.Config.AddPage("places", "Places", function(page)
  ns.Config.Heading(page, "Where ICU warns you", 0)
  for c, column in ipairs(COLUMNS) do
    ns.Config.Label(page, column[2], 180 + (c - 1) * 100, -28)
  end
  local checks = {}
  for p, place in ipairs(PLACES) do
    local y = -50 - (p - 1) * 30
    ns.Config.Label(page, place[2], 0, y - 5, 170)
    for c, column in ipairs(COLUMNS) do
      local settings = ns.db.places[place[1]]
      checks[#checks + 1] = ns.Config.Check(page, nil, 185 + (c - 1) * 100, y,
        function() return settings[column[1]] end,
        function(on)
          settings[column[1]] = on
          ns.Fire("ROSTER_CHANGED")
        end)
    end
  end
  ns.Config.Label(page, "Killing blow sounds play everywhere.", 0, -60 - #PLACES * 30, 460)
  function page:Refresh()
    for _, check in ipairs(checks) do check:Refresh() end
  end
end)
