local _, ns = ...

local ClickLayer = {}
ns.ClickLayer = ClickLayer

local container
local buttonsByList = {}
local pending = false
local syncList

local function onMouseUp(self, mouseButton)
  if mouseButton == "RightButton" and self.entry then
    ns.Menus.Open(self.entry, self)
  end
end

local function newButton(buttons, index)
  local button = CreateFrame("Button", nil, container, "SecureActionButtonTemplate")
  button:RegisterForClicks("AnyDown", "AnyUp")
  button:SetAttribute("type1", "macro")
  button:SetHighlightTexture("Interface\\Buttons\\WHITE8x8")
  button:GetHighlightTexture():SetAlpha(.12)
  button:HookScript("OnMouseUp", onMouseUp)
  button:HookScript("OnEnter", function(self) if self.entry then ns.List.ShowTooltip(self.entry, self) end end)
  button:HookScript("OnLeave", GameTooltip_Hide)
  buttons[index] = button
  return button
end

-- The secure buttons are anchored to UIParent, never to the list rows: a frame that a
-- protected frame is anchored to becomes protected itself, and the list must stay free
-- to show, hide and resize its rows during combat.
function ClickLayer.Sync()
  if not container then return end
  if InCombatLockdown() then
    pending = true
    return
  end
  pending = false
  for _, list in ipairs(ns.List.All()) do
    buttonsByList[list] = buttonsByList[list] or {}
    syncList(list, buttonsByList[list])
  end
end

syncList = function(list, buttons)
  local entries = list:IsDemo() and {} or list:Rows()
  local uiScale = UIParent:GetEffectiveScale()
  for index, entry in ipairs(entries) do
    local row = list:RowFrame(index)
    local button = buttons[index] or newButton(buttons, index)
    if entry.locked or not row or not row:IsVisible() or not row.bar:GetLeft() then
      button:Hide()
    else
      local scale = row.bar:GetEffectiveScale() / uiScale
      button:ClearAllPoints()
      button:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", row.bar:GetLeft() * scale, row.bar:GetBottom() * scale)
      button:SetSize(row.bar:GetWidth() * scale, row.bar:GetHeight() * scale)
      local macro = ns.Names.TargetMacro(entry.key)
      if button.macro ~= macro then
        button:SetAttribute("macrotext1", macro)
        button.macro = macro
      end
      button.entry = entry
      button:Show()
    end
  end
  for index = #entries + 1, #buttons do
    buttons[index].entry = nil
    buttons[index]:Hide()
  end
end

ns.On("ICU_READY", function()
  container = CreateFrame("Frame", "ICUClickLayer", UIParent)
  container:SetFrameStrata("MEDIUM")
  container:SetAllPoints(UIParent)
end)

ns.On("LIST_REFRESHED", ClickLayer.Sync)
ns.On("COMBAT_ENDED", function()
  if pending then ClickLayer.Sync() end
end)
