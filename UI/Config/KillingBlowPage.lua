local _, ns = ...

ns.Config.AddPage("killingblow", "Killing blow", function(page)
  ns.Config.Heading(page, "Sound for each kill in a streak", 0)
  local pickers = {}
  for n = 1, 5 do
    local label = n == 1 and "1st kill" or n == 2 and "2nd kill" or n == 3 and "3rd kill" or (n .. "th kill")
    pickers[n] = ns.Config.SoundPicker(page, "kill" .. n, label, -24 - (n - 1) * 30)
  end

  local y = -24 - 5 * 30 - 10
  local window = ns.Config.Number(page, "The streak ends after no kill for (s)", y,
    function() return ns.db.timers.streakWindow end,
    function(value) ns.db.timers.streakWindow = value end, 1)
  local text = ns.Config.Check(page, "Show \"Killing Blow!\" on screen", 0, y - 34,
    function() return ns.db.killText end,
    function(on) ns.db.killText = on end)

  function page:Refresh()
    for _, picker in ipairs(pickers) do picker:GenerateMenu() end
    window:Refresh()
    text:Refresh()
  end
end)
