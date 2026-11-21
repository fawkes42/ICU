local _, ns = ...
local L = ns.L

local CASES = { "kill1", "kill2", "kill3", "kill4", "kill5", "killMulti" }

local function caseLabel(case)
  if case == "killMulti" then return L["6th and up"] end
  return L["Kill #%d"]:format(tonumber(case:match("%d")))
end

ns.Config.AddPage("killingblow", "Killing blow", function(page)
  local layout = ns.Config.Layout(page, L["Killing blow"],
    L["A sound and a text for each kill of a streak. {n} in a text becomes the number of kills."])

  local streak = layout:Card()
  local pickers, texts = {}, {}
  for _, case in ipairs(CASES) do
    local row = streak:Row()
    ns.Config.Text(row, caseLabel(case), 0, 90)
    local dropdown, play = ns.Config.SoundPicker(row, case, 96, 160)
    pickers[#pickers + 1] = dropdown
    local text = ns.Config.Field(row, streak.width - 96 - 160 - 10 - 64 - 14)
    text:SetPoint("LEFT", play, "RIGHT", 14, 0)
    local function save()
      ns.db.killTexts[case] = text:GetText()
    end
    text:SetScript("OnEnterPressed", function(self)
      save()
      self:ClearFocus()
    end)
    text:HookScript("OnEditFocusLost", save)
    text.Refresh = function(self)
      self:SetText(L[ns.db.killTexts[case] or ""])
      self:SetEnabled(case == "kill1" or not ns.db.sameKillText)
      self:SetAlpha(self:IsEnabled() and 1 or .4)
    end
    texts[#texts + 1] = text
  end
  streak:Done()

  local options = layout:Card(L["Options"])
  local showRow = options:Row()
  local show = ns.Config.Check(showRow, 0, L["Show the text on screen"],
    function() return ns.db.killText end, function(on) ns.db.killText = on end)
  local same = ns.Config.Check(showRow, 260, L["Same text for every kill"],
    function() return ns.db.sameKillText end, function(on)
      ns.db.sameKillText = on
      for _, text in ipairs(texts) do text:Refresh() end
    end)
  local windowRow = options:Row()
  ns.Config.Text(windowRow, L["The streak ends after no kill for"], 0, 250)
  local window = ns.Config.Number(windowRow, 260, function() return ns.db.timers.streakWindow end,
    function(value) ns.db.timers.streakWindow = value end, 1, L["seconds"])
  options:Done()

  function page:Refresh()
    for _, picker in ipairs(pickers) do picker:GenerateMenu() end
    for _, text in ipairs(texts) do text:Refresh() end
    show:Refresh()
    same:Refresh()
    window:Refresh()
  end
end)
