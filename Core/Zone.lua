local _, ns = ...

local Zone = {}
ns.Zone = Zone

-- Stormwind, Orgrimmar, Ironforge, Thunder Bluff, Darnassus, Undercity (Forever map IDs).
local CAPITALS = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true }

function Zone.Current()
  local inInstance, instanceType = IsInInstance()
  if ns.Readable(inInstance) then
    instanceType = ns.Readable(instanceType)
    if instanceType == "pvp" or instanceType == "arena" then return "battleground" end
    if instanceType == "party" or instanceType == "raid" or instanceType == "scenario" then return "instance" end
  end
  if ns.Readable(C_PvP.GetZonePVPInfo()) == "sanctuary" then return "sanctuary" end
  local mapID = ns.Readable(C_Map.GetBestMapForUnit("player"))
  if mapID and CAPITALS[mapID] then return "city" end
  return "world"
end

function Zone.Allows(what)
  return ns.Alerts.ZoneAllows(Zone.Current(), what, ns.db.places)
end

function Zone.AllowsFor(entry, what)
  return Zone.Allows(ns.Alerts.PlaceKey(entry, what))
end
