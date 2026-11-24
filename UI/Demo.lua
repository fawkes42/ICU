local _, ns = ...

local Demo = {}
ns.Demo = Demo

function Demo.Rows()
  return {
    { key = "Ratazana Sangrenta", class = "ROGUE", level = -1, category = "red", marked = "player", targeting = true, hostile = true },
    { key = "Brutamontes", class = "WARRIOR", level = 34, category = "red", guild = "Guilda Tal", marked = "guild", hostile = true },
    { key = "Fogareu", class = "MAGE", level = 31, category = "orange", hostile = true },
    { key = "Lataria", class = "PALADIN", level = 29, category = "yellow", stealth = true, hostile = true },
    { key = "Pet Lover", class = "HUNTER", level = 27, category = "yellow", gone = true, hostile = true },
    { key = "Moitinha", class = "DRUID", level = 33, category = "red", marked = "player", locked = true, hostile = true },
    { key = "Galhudo", class = "DRUID", level = 31, category = "orange", locked = true, hostile = true },
    { key = "Ninja Aliado", class = "MAGE", level = 30, category = "yellow", marked = "player", ally = true },
    { key = "Streamer Bom", class = "WARRIOR", level = 34, category = "red", marked = "interest", hostile = true },
    { key = "Curandeira Gentil", class = "PRIEST", level = 31, category = "orange", marked = "interest", ally = true },
  }
end

ns.Slash.Register("demo", function()
  ns.List.ShowDemo(not ns.List.IsDemo())
end)
