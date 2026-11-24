local _, ns = ...
local L = ns.L

local LABEL_WIDTH = 300

local function number(card, label, get, set, minimum, unit, inputs)
  local row = card:Row()
  ns.Config.Text(row, label, 0, LABEL_WIDTH)
  inputs[#inputs + 1] = ns.Config.Number(row, LABEL_WIDTH + 10, get, set, minimum, unit)
end

ns.Config.AddPage("timers", "List & timers", function(page)
  local layout = ns.Config.Layout(page, L["List & timers"],
    L["How the enemy list looks and how long people stay on it."])
  local inputs = {}

  local list = layout:Card(L["Enemy list"])
  number(list, L["Maximum rows"], function() return ns.db.maxRows end, function(value)
    ns.db.maxRows = value
    ns.Fire("ROSTER_CHANGED")
  end, 1, nil, inputs)
  number(list, L["Size"], function() return ns.db.listScale end, function(value)
    ns.db.listScale = math.max(50, math.min(200, value))
    ns.List.ApplyLayout()
  end, 50, "%", inputs)
  local separate = ns.Config.Check(list:Row(), 0, L["Separate interest list"],
    function() return ns.db.interestListSeparate end, function(on)
      ns.db.interestListSeparate = on
      ns.List.ApplyLayout()
    end)
  local demoRow = list:Row(44)
  local demo = ns.Config.Button(demoRow, L["Show sample list"], 200, function()
    ns.List.ShowDemo(not ns.List.IsDemo())
  end)
  demo:SetPoint("LEFT", 0, 0)
  local helpRow = list:Row(40)
  ns.Config.Text(helpRow, L["Drag the list by its title; the lock on it keeps it in place. Drag its corner to resize."],
    0, list.width, ns.Config.COLOR.muted)
  list:Done()

  local timers = layout:Card(L["Timers"])
  local seconds = L["seconds"]
  local function timer(key, label, minimum)
    number(timers, label, function() return ns.db.timers[key] end,
      function(value) ns.db.timers[key] = value end, minimum, seconds, inputs)
  end
  timer("fadeAfter", L["Strike out after not seen for"], 1)
  timer("stealthFadeAfter", L["Strike out a stealthed enemy after"], 1)
  timer("removeAfter", L["Remove from the list after"], 1)
  timer("appearInterval", L["Warn again about the same player after"], 0)
  timer("targetingInterval", L["Warn again about targeting after"], 0)
  timers:Done()

  function page:Refresh()
    separate:Refresh()
    for _, input in ipairs(inputs) do input:Refresh() end
  end
end)
