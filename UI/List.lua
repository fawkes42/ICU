local _, ns = ...

local List = {}
ns.List = List

local WIDTH = 240
local HEADER = 20
local ROW = 20
local GAP = 2
local LEVEL_WIDTH = 26
local ICON = 14

local ICONS = {
  player = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8",
  guild = "Interface\\Icons\\INV_Misc_TabardPVP_01",
  targeting = "Interface\\Icons\\Ability_EyeOfTheOwl",
  stealth = "Interface\\Icons\\Ability_Stealth",
  locked = "Interface\\PetBattles\\PetBattle-LockIcon",
}

local PALETTE_KEY = {
  grey = "trivial", green = "standard", yellow = "difficult", orange = "verydifficult", red = "impossible",
}
local FALLBACK_COLOR = {
  grey = { r = .62, g = .62, b = .62 }, green = { r = .25, g = .75, b = .25 }, yellow = { r = 1, g = 1, b = 0 },
  orange = { r = 1, g = .5, b = .25 }, red = { r = 1, g = .1, b = .1 },
}
local GONE = { r = .35, g = .35, b = .35 }
local GONE_TEXT = { r = .6, g = .6, b = .6 }

local frame, footer, title, sortButton
local rows = {}
local shown = {}
local inverted = false
local moveMode = false
local demoRows, demoOverflow

local function categoryColor(category)
  local palette = QuestDifficultyColors
  local color = palette and palette[PALETTE_KEY[category]]
  return color or FALLBACK_COLOR[category] or FALLBACK_COLOR.yellow
end

local function classColor(class)
  local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  return color or { r = .5, g = .5, b = .5 }
end

local function savePosition()
  local point, _, relativePoint, x, y = frame:GetPoint()
  ns.db.listPos = { point = point, relativePoint = relativePoint, x = x, y = y }
end

local function restorePosition()
  frame:ClearAllPoints()
  local pos = ns.db.listPos
  if pos then
    frame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
  else
    frame:SetPoint("LEFT", UIParent, "LEFT", 40, 120)
  end
end

local function newIcon(row)
  local icon = row.bar:CreateTexture(nil, "OVERLAY")
  icon:SetSize(ICON, ICON)
  return icon
end

local function newRow(index)
  local row = CreateFrame("Frame", nil, frame)
  row:SetSize(WIDTH - 6, ROW)
  row:SetPoint("TOPLEFT", frame, "TOPLEFT", 3, -(HEADER + 2 + (index - 1) * (ROW + GAP)))

  row.level = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  row.level:SetPoint("LEFT", row, "LEFT", 0, 0)
  row.level:SetWidth(LEVEL_WIDTH)
  row.level:SetJustifyH("CENTER")
  row.level:SetShadowOffset(1, -1)

  row.bar = CreateFrame("Frame", nil, row)
  row.bar:SetPoint("TOPLEFT", row, "TOPLEFT", LEVEL_WIDTH + 2, 0)
  row.bar:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
  -- Rows without a secure button over them (arrived during combat) still get the menu.
  row.bar:EnableMouse(true)
  row.bar:SetScript("OnMouseUp", function(_, mouseButton)
    if mouseButton == "RightButton" and row.entry and not demoRows then ns.Menus.Open(row.entry, row.bar) end
  end)
  row.fill = row.bar:CreateTexture(nil, "BACKGROUND")
  row.fill:SetAllPoints()

  row.name = row.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.name:SetPoint("LEFT", row.bar, "LEFT", 4, 0)
  row.name:SetJustifyH("LEFT")
  row.name:SetShadowOffset(1, -1)

  row.strike = row.bar:CreateTexture(nil, "OVERLAY")
  row.strike:SetHeight(1)
  row.strike:SetColorTexture(GONE_TEXT.r, GONE_TEXT.g, GONE_TEXT.b, 1)
  row.strike:SetPoint("LEFT", row.name, "LEFT", 0, 0)
  row.levelStrike = row:CreateTexture(nil, "OVERLAY")
  row.levelStrike:SetHeight(1)
  row.levelStrike:SetColorTexture(GONE_TEXT.r, GONE_TEXT.g, GONE_TEXT.b, 1)
  row.levelStrike:SetPoint("CENTER", row.level, "CENTER", 0, 0)
  row.levelStrike:SetWidth(18)

  row.icons = {}
  for _, kind in ipairs({ "locked", "stealth", "targeting", "guild", "player" }) do
    local icon = newIcon(row)
    icon:SetTexture(ICONS[kind])
    if kind == "locked" then icon:SetVertexColor(1, .2, .2) end
    row.icons[kind] = icon
  end

  row.glow = CreateFrame("Frame", nil, row.bar, "BackdropTemplate")
  row.glow:SetPoint("TOPLEFT", row.bar, "TOPLEFT", -2, 2)
  row.glow:SetPoint("BOTTOMRIGHT", row.bar, "BOTTOMRIGHT", 2, -2)
  row.glow:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 2 })
  row.glow:SetBackdropBorderColor(1, .23, .23, 1)
  local pulse = row.glow:CreateAnimationGroup()
  pulse:SetLooping("BOUNCE")
  local fade = pulse:CreateAnimation("Alpha")
  fade:SetFromAlpha(1)
  fade:SetToAlpha(.25)
  fade:SetDuration(.4)
  row.pulse = pulse

  rows[index] = row
  return row
end

local function placeIcons(row, entry)
  local x = -3
  for _, kind in ipairs({ "locked", "stealth", "targeting", "guild", "player" }) do
    local on = (kind == "locked" and entry.locked) or (kind == "stealth" and entry.stealth)
      or (kind == "targeting" and entry.targeting) or (kind == entry.marked)
    local icon = row.icons[kind]
    icon:ClearAllPoints()
    if on then
      icon:SetPoint("RIGHT", row.bar, "RIGHT", x, 0)
      icon:Show()
      x = x - ICON - 2
    else
      icon:Hide()
    end
  end
  return -x
end

local function paintRow(row, entry)
  row.entry = entry
  local level = entry.level
  row.level:SetText((level == nil or level == -1) and "??" or tostring(level))

  local iconsWidth = placeIcons(row, entry)
  row.name:SetWidth(WIDTH - LEVEL_WIDTH - 14 - iconsWidth)

  local text = entry.key
  if entry.marked == "guild" and entry.guild then
    text = text .. " |cffffd27a<" .. entry.guild .. ">|r"
  end
  row.name:SetText(text)

  if entry.gone then
    row.fill:SetColorTexture(GONE.r, GONE.g, GONE.b, .85)
    row.level:SetTextColor(GONE_TEXT.r, GONE_TEXT.g, GONE_TEXT.b)
    row.name:SetTextColor(GONE_TEXT.r, GONE_TEXT.g, GONE_TEXT.b)
    row.strike:SetWidth(math.min(row.name:GetStringWidth(), row.name:GetWidth()))
    row.strike:Show()
    row.levelStrike:Show()
  else
    local class = classColor(entry.class)
    row.fill:SetColorTexture(class.r * .7, class.g * .7, class.b * .7, .85)
    local color = categoryColor(entry.category or (level == -1 and "red") or nil)
    row.level:SetTextColor(color.r, color.g, color.b)
    row.name:SetTextColor(1, 1, 1)
    row.strike:Hide()
    row.levelStrike:Hide()
  end

  if entry.targeting then
    row.glow:Show()
    if not row.pulse:IsPlaying() then row.pulse:Play() end
  else
    row.pulse:Stop()
    row.glow:Hide()
  end
end

local function build()
  frame = CreateFrame("Frame", "ICUList", UIParent, "BackdropTemplate")
  frame:SetWidth(WIDTH)
  frame:SetFrameStrata("LOW")
  frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
  frame:SetBackdropColor(.05, .04, .03, .75)
  frame:SetBackdropBorderColor(.35, .29, .18, 1)
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)
  frame:EnableMouse(false)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", function(self) if moveMode then self:StartMoving() end end)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    savePosition()
  end)

  title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -4)

  sortButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  sortButton:SetSize(64, 16)
  sortButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -2)
  sortButton:SetText("danger")
  sortButton:SetScript("OnClick", function()
    inverted = not inverted
    sortButton:SetText(inverted and "easy" or "danger")
    List.Refresh()
  end)

  footer = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  footer:SetJustifyH("CENTER")

  restorePosition()
  frame:Hide()
end

function List.Rows()
  return shown
end

function List.RowFrame(index)
  return rows[index]
end

function List.IsDemo()
  return demoRows ~= nil
end

function List.Refresh()
  if not frame then return end
  local entries, overflow
  if demoRows then
    entries, overflow = demoRows, demoOverflow
  elseif ns.roster and ns.Zone.Allows("list") then
    entries, overflow = ns.roster:Rows(ns.db.maxRows, inverted)
  else
    entries, overflow = {}, 0
  end
  shown = entries

  if #entries == 0 and not moveMode then
    frame:Hide()
    ns.Fire("LIST_REFRESHED")
    return
  end

  title:SetText(("Enemies (%d)"):format(#entries + overflow))
  sortButton:SetEnabled(not InCombatLockdown() and not demoRows)

  for i, entry in ipairs(entries) do
    local row = rows[i] or newRow(i)
    paintRow(row, entry)
    row:Show()
  end
  for i = #entries + 1, #rows do rows[i]:Hide() end

  local height = HEADER + 4 + #entries * (ROW + GAP)
  if overflow > 0 then
    footer:ClearAllPoints()
    footer:SetPoint("TOP", frame, "TOPLEFT", WIDTH / 2, -height + 2)
    footer:SetText(("+%d easier"):format(overflow))
    footer:Show()
    height = height + 14
  else
    footer:Hide()
  end
  frame:SetHeight(height)
  frame:Show()
  ns.Fire("LIST_REFRESHED")
end

function List.SetMoveMode(on)
  moveMode = on
  frame:EnableMouse(on)
  if on and not demoRows then List.ShowDemo(true) end
  if not on and demoRows then List.ShowDemo(false) end
  List.Refresh()
end

function List.ShowDemo(on)
  if on then
    demoRows, demoOverflow = ns.Demo.Rows(), 2
  else
    demoRows, demoOverflow = nil, nil
  end
  List.Refresh()
end

ns.On("ICU_READY", build)
ns.On("ROSTER_CHANGED", List.Refresh)
