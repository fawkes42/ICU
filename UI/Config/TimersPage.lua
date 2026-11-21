local _, ns = ...

local TIMERS = {
  { "fadeAfter", "Strike out after not seen for (s)", 1 },
  { "stealthFadeAfter", "Strike out a stealthed enemy after (s)", 1 },
  { "removeAfter", "Remove from the list after (s)", 1 },
  { "appearInterval", "Warn again about the same player after (s)", 0 },
  { "targetingInterval", "Warn again about targeting after (s)", 0 },
}

ns.Config.AddPage("timers", "List & timers", function(page)
  ns.Config.Heading(page, "Timers", 0)
  local inputs = {}
  for i, timer in ipairs(TIMERS) do
    inputs[#inputs + 1] = ns.Config.Number(page, timer[2], -24 - (i - 1) * 28,
      function() return ns.db.timers[timer[1]] end,
      function(value) ns.db.timers[timer[1]] = value end, timer[3])
  end

  local y = -24 - #TIMERS * 28 - 16
  ns.Config.Heading(page, "Enemy list", y)
  inputs[#inputs + 1] = ns.Config.Number(page, "Maximum rows", y - 24,
    function() return ns.db.maxRows end,
    function(value)
      ns.db.maxRows = value
      ns.Fire("ROSTER_CHANGED")
    end, 1)

  local moving = false
  local move
  move = ns.Config.Button(page, "Move list", 120, function()
    if InCombatLockdown() then return end
    moving = not moving
    ns.List.SetMoveMode(moving)
    move:SetText(moving and "Lock list" or "Move list")
  end)
  move:SetPoint("TOPLEFT", 0, y - 60)
  ns.Config.Label(page, "Shows sample rows; drag the title to move it.", 130, y - 64, 330)

  function page:Refresh()
    for _, input in ipairs(inputs) do input:Refresh() end
  end
end)
