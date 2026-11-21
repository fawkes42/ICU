local _, ns = ...

local Demo = {}
ns.Demo = Demo

function Demo.Rows()
  return {
    { key = "Ratazana Sangrenta", class = "ROGUE", level = -1, category = "red", marked = "player", targeting = true },
    { key = "Brutamontes", class = "WARRIOR", level = 34, category = "red", guild = "Guilda Tal", marked = "guild" },
    { key = "Fogareu", class = "MAGE", level = 31, category = "orange" },
    { key = "Lataria", class = "PALADIN", level = 29, category = "yellow", stealth = true },
    { key = "Pet Lover", class = "HUNTER", level = 27, category = "yellow", gone = true },
    { key = "Moitinha", class = "DRUID", level = 33, category = "red", marked = "player", locked = true },
    { key = "Galhudo", class = "DRUID", level = 31, category = "orange", locked = true },
  }
end

ns.Slash.Register("demo", function()
  ns.List.ShowDemo(not ns.List.IsDemo())
end)
