local ADDON, ns = ...

local handlers = {}
local frame = CreateFrame("Frame")

frame:SetScript("OnEvent", function(_, event, ...)
  for _, fn in ipairs(handlers[event] or {}) do fn(...) end
end)

-- Game events are registered on the frame; internal ones (e.g. "ROSTER_CHANGED") only
-- go through ns.Fire, so their RegisterEvent failure is expected and ignored.
function ns.On(event, fn)
  if not handlers[event] then
    handlers[event] = {}
    pcall(frame.RegisterEvent, frame, event)
  end
  table.insert(handlers[event], fn)
end

function ns.Fire(event, ...)
  for _, fn in ipairs(handlers[event] or {}) do fn(...) end
end

function ns.Print(message)
  print("|cffff5050ICU|r " .. message)
end

ns.On("ADDON_LOADED", function(name)
  if name ~= ADDON then return end
  ICUDB = ns.DB.Prepare(ICUDB)
  ns.db = ICUDB
  ns.Locale.Set(ns.db.language)
  ns.Sounds.Available = ns.Sounds.Bind(ns.Sounds.BuiltIn, SOUNDKIT or {})
  ns.Sounds.Repair(ns.db.sounds, ns.DB.Defaults.sounds, ns.Sounds.Available)
  ns.Fire("ICU_READY")
end)
