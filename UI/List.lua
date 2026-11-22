local _, ns = ...
local L = ns.L

local List = {}
ns.List = List

local HEADER = 30
local ROW = 24
local GAP = 3
local LEVEL_WIDTH = 30
local BADGE = 18
local MIN_WIDTH, MAX_WIDTH = 200, 480
local WHITE = "Interface\\Buttons\\WHITE8x8"

-- kind = { letter or texture, background color, letter color }
local BADGES = {
  player = { texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8", bg = { 0, 0, 0 } },
  guild = { letter = "G", bg = { .42, .29, .06 }, fg = { 1, .82, .48 } },
  targeting = { texture = "Interface\\Cursor\\Crosshairs", bg = { .75, .09, .09 } },
  stealth = { letter = "S", bg = { .24, .16, .35 }, fg = { .85, .78, 1 } },
  locked = { texture = "Interface\\PetBattles\\PetBattle-LockIcon", bg = { .16, .05, .05 }, tint = { 1, .25, .25 } },
}
local BADGE_ORDER = { "locked", "stealth", "targeting", "guild", "player" }

local PALETTE_KEY = {
  grey = "trivial", green = "standard", yellow = "difficult", orange = "verydifficult", red = "impossible",
}
local FALLBACK_COLOR = {
  grey = { r = .62, g = .62, b = .62 }, green = { r = .25, g = .75, b = .25 }, yellow = { r = 1, g = 1, b = 0 },
  orange = { r = 1, g = .5, b = .25 }, red = { r = 1, g = .1, b = .1 },
}
local GONE = { r = .3, g = .3, b = .3 }
local GONE_TEXT = { r = .6, g = .6, b = .6 }

local frame, header, footer, title, sortButton, lockButton, closeButton, grip
local rows = {}
local shown = {}
local inverted = false
local demoRows, demoOverflow
local dismissed

local function categoryColor(category)
  local palette = QuestDifficultyColors
  local color = palette and palette[PALETTE_KEY[category]]
  return color or FALLBACK_COLOR[category] or FALLBACK_COLOR.yellow
end

local function classColor(class)
  local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  return color or { r = .5, g = .5, b = .5 }
end

local function badgeText(kind)
  if kind == "player" then return L["Blacklisted player"] end
  if kind == "guild" then return L["Blacklisted guild"] end
  if kind == "targeting" then return L["Targeting you"] end
  if kind == "stealth" then return L["Went into stealth"] end
  return L["Arrived during combat: cannot be clicked until combat ends"]
end

function List.ShowTooltip(entry, owner)
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  local level = (entry.level == nil or entry.level == -1) and "??" or tostring(entry.level)
  GameTooltip:AddLine(entry.key, 1, 1, 1)
  local color = categoryColor(entry.category)
  GameTooltip:AddLine(L["Level %s"]:format(level), color.r, color.g, color.b)
  if entry.class then
    local className = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[entry.class] or entry.class
    local classRGB = classColor(entry.class)
    GameTooltip:AddLine(className, classRGB.r, classRGB.g, classRGB.b)
  end
  if entry.guild then GameTooltip:AddLine("<" .. entry.guild .. ">", 1, .82, .48) end
  for _, kind in ipairs(BADGE_ORDER) do
    local on = (kind == "locked" and entry.locked) or (kind == "stealth" and entry.stealth)
      or (kind == "targeting" and entry.targeting) or (kind == entry.marked)
    if on then GameTooltip:AddLine("• " .. badgeText(kind), .91, .86, .75) end
  end
  if entry.gone then GameTooltip:AddLine(L["Not seen for a while"], .6, .6, .6) end
  if not entry.locked then
    GameTooltip:AddLine(L["Left click: target · Right click: blacklist"], .56, .52, .45)
  end
  GameTooltip:Show()
end

local function savePosition()
  local point, _, relativePoint, x, y = frame:GetPoint()
  ns.db.listPos = { point = point, relativePoint = relativePoint, x = x, y = y }
end

local function newBadge(parent, kind)
  local spec = BADGES[kind]
  local badge = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  badge:SetSize(BADGE, BADGE)
  badge:SetBackdrop({ bgFile = WHITE })
  badge:SetBackdropColor(spec.bg[1], spec.bg[2], spec.bg[3], 1)
  if spec.texture then
    local icon = badge:CreateTexture(nil, "OVERLAY")
    icon:SetPoint("TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", -2, 2)
    icon:SetTexture(spec.texture)
    if spec.tint then icon:SetVertexColor(spec.tint[1], spec.tint[2], spec.tint[3]) end
  else
    local letter = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    letter:SetPoint("CENTER", 0, 0)
    letter:SetText(spec.letter)
    letter:SetTextColor(spec.fg[1], spec.fg[2], spec.fg[3])
  end
  return badge
end

local function newRow(index)
  local row = CreateFrame("Frame", nil, frame)
  row:SetHeight(ROW)
  row:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -(HEADER + 4 + (index - 1) * (ROW + GAP)))
  row:SetPoint("RIGHT", frame, "RIGHT", -6, 0)

  row.level = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  row.level:SetPoint("LEFT", row, "LEFT", 0, 0)
  row.level:SetWidth(LEVEL_WIDTH)
  row.level:SetJustifyH("CENTER")
  row.level:SetShadowOffset(1, -1)
  row.levelStrike = row:CreateTexture(nil, "OVERLAY")
  -- Whole physical pixels: a 1-unit line can fall between pixels at a UI scale other than 100%.
  row.levelStrike:SetHeight(ns.Config.OnePixel(row) * 2)
  row.levelStrike:SetWidth(20)
  row.levelStrike:SetPoint("CENTER", row.level, "CENTER", 0, 0)
  row.levelStrike:SetColorTexture(GONE_TEXT.r, GONE_TEXT.g, GONE_TEXT.b, 1)

  row.bar = CreateFrame("Frame", nil, row, "BackdropTemplate")
  row.bar:SetPoint("TOPLEFT", row, "TOPLEFT", LEVEL_WIDTH + 4, 0)
  row.bar:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
  -- Rows without a secure button over them (arrived during combat) still get the menu and the tooltip.
  row.bar:EnableMouse(true)
  row.bar:SetScript("OnMouseUp", function(_, mouseButton)
    if mouseButton == "RightButton" and row.entry and not demoRows then ns.Menus.Open(row.entry, row.bar) end
  end)
  row.bar:SetScript("OnEnter", function(self) if row.entry then List.ShowTooltip(row.entry, self) end end)
  row.bar:SetScript("OnLeave", GameTooltip_Hide)
  row.fill = row.bar:CreateTexture(nil, "BACKGROUND")
  row.fill:SetAllPoints()

  row.flash = row.bar:CreateTexture(nil, "BORDER")
  row.flash:SetAllPoints()
  row.flash:SetColorTexture(.85, .05, .05, 1)
  row.flash:SetAlpha(0)
  local pulse = row.flash:CreateAnimationGroup()
  pulse:SetLooping("BOUNCE")
  local fade = pulse:CreateAnimation("Alpha")
  fade:SetFromAlpha(0)
  fade:SetToAlpha(.6)
  fade:SetDuration(.45)
  row.pulse = pulse

  row.border = CreateFrame("Frame", nil, row.bar, "BackdropTemplate")
  row.border:SetPoint("TOPLEFT", -3, 3)
  row.border:SetPoint("BOTTOMRIGHT", 3, -3)
  row.border:SetBackdrop({ edgeFile = WHITE, edgeSize = 3 })
  row.border:SetBackdropBorderColor(1, .16, .16, 1)

  row.name = row.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  row.name:SetPoint("LEFT", row.bar, "LEFT", 8, 0)
  row.name:SetJustifyH("LEFT")
  row.name:SetShadowOffset(1, -1)
  row.strike = row.bar:CreateTexture(nil, "OVERLAY")
  row.strike:SetHeight(ns.Config.OnePixel(row) * 2)
  row.strike:SetPoint("LEFT", row.name, "LEFT", 0, 0)
  row.strike:SetColorTexture(GONE_TEXT.r, GONE_TEXT.g, GONE_TEXT.b, 1)

  row.badges = {}
  for _, kind in ipairs(BADGE_ORDER) do row.badges[kind] = newBadge(row.bar, kind) end

  rows[index] = row
  return row
end

local function placeBadges(row, entry)
  local x = -4
  for _, kind in ipairs(BADGE_ORDER) do
    local on = (kind == "locked" and entry.locked) or (kind == "stealth" and entry.stealth)
      or (kind == "targeting" and entry.targeting) or (kind == entry.marked)
    local badge = row.badges[kind]
    badge:ClearAllPoints()
    if on then
      badge:SetPoint("RIGHT", row.bar, "RIGHT", x, 0)
      badge:Show()
      x = x - BADGE - 3
    else
      badge:Hide()
    end
  end
  return -x
end

local function paintRow(row, entry)
  row.entry = entry
  local level = entry.level
  row.level:SetText((level == nil or level == -1) and "??" or tostring(level))

  local badgesWidth = placeBadges(row, entry)
  row.name:SetWidth(math.max(40, row.bar:GetWidth() - 12 - badgesWidth))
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
    row.fill:SetColorTexture(class.r * .7, class.g * .7, class.b * .7, .9)
    local color = categoryColor(entry.category)
    row.level:SetTextColor(color.r, color.g, color.b)
    row.name:SetTextColor(1, 1, 1)
    row.strike:Hide()
    row.levelStrike:Hide()
  end

  if entry.targeting and not entry.gone then
    row.border:Show()
    if not row.pulse:IsPlaying() then row.pulse:Play() end
  else
    row.pulse:Stop()
    row.flash:SetAlpha(0)
    row.border:Hide()
  end
end

local function headerButton(texture, size, onClick, tooltip)
  -- Children of the title bar, so they sit above it: the bar takes the mouse for dragging.
  local button = CreateFrame("Button", nil, header, "BackdropTemplate")
  button:SetSize(22, 22)
  button:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = ns.Config.OnePixel(button) })
  button:SetBackdropColor(.23, .18, .11, 1)
  button:SetBackdropBorderColor(.35, .29, .18, 1)
  button.icon = button:CreateTexture(nil, "OVERLAY")
  button.icon:SetSize(size, size)
  button.icon:SetPoint("CENTER")
  if texture then button.icon:SetTexture(texture) end
  button:SetScript("OnClick", onClick)
  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine(tooltip(), 1, 1, 1)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", GameTooltip_Hide)
  return button
end

local function canMove()
  return not ns.db.listLocked and not InCombatLockdown()
end

local function updateHeader()
  sortButton.icon:SetAlpha(inverted and 1 or .3)
  sortButton.down:SetAlpha(inverted and .3 or 1)
  local idle = not InCombatLockdown()
  sortButton:SetEnabled(idle)
  sortButton:SetAlpha(idle and 1 or .4)
  local locked = ns.db.listLocked
  lockButton.icon:SetVertexColor(locked and 1 or .55, locked and .82 or .9, locked and 0 or .55)
  header:SetBackdropColor(locked and .165 or .30, locked and .129 or .22, locked and .086 or .07, 1)
  closeButton:SetEnabled(not InCombatLockdown())
  closeButton:SetAlpha(InCombatLockdown() and .4 or 1)
  grip:SetShown(not ns.db.listLocked)
end

local function build()
  frame = CreateFrame("Frame", "ICUList", UIParent, "BackdropTemplate")
  frame:SetFrameStrata("LOW")
  frame:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = ns.Config.OnePixel(frame) })
  frame:SetBackdropColor(.055, .047, .035, .85)
  frame:SetBackdropBorderColor(.35, .29, .18, 1)
  frame:SetMovable(true)
  frame:SetResizable(true)
  frame:SetClampedToScreen(true)
  if frame.SetResizeBounds then frame:SetResizeBounds(MIN_WIDTH, 60, MAX_WIDTH, 2000) end

  header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
  header:SetPoint("TOPLEFT", 1, -1)
  header:SetPoint("TOPRIGHT", -1, -1)
  header:SetHeight(HEADER)
  header:SetBackdrop({ bgFile = WHITE })
  header:SetBackdropColor(.165, .129, .086, 1)
  header:EnableMouse(true)
  header:RegisterForDrag("LeftButton")
  header:SetScript("OnDragStart", function() if canMove() then frame:StartMoving() end end)
  header:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    savePosition()
    List.Refresh()
  end)

  title = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("LEFT", 8, 0)

  closeButton = headerButton("Interface\\Buttons\\UI-StopButton", 14, function()
    if InCombatLockdown() then return end
    if demoRows then
      List.ShowDemo(false)
      return
    end
    dismissed = {}
    for _, entry in ipairs(shown) do dismissed[entry.id or entry.key] = true end
    shown = {}
    frame:Hide()
    ns.Fire("LIST_REFRESHED")
  end, function() return L["Hide until a new enemy shows up"] end)
  closeButton:SetPoint("RIGHT", header, "RIGHT", -4, 0)

  lockButton = headerButton("Interface\\PetBattles\\PetBattle-LockIcon", 14, function()
    ns.db.listLocked = not ns.db.listLocked
    List.Refresh()
  end, function() return ns.db.listLocked and L["Unlock to move and resize"] or L["Lock position and size"] end)
  lockButton:SetPoint("RIGHT", closeButton, "LEFT", -4, 0)

  sortButton = headerButton(nil, 12, function()
    inverted = not inverted
    List.Refresh()
  end, function() return inverted and L["Sorted: easiest first"] or L["Sorted: most dangerous first"] end)
  sortButton:SetPoint("RIGHT", lockButton, "LEFT", -4, 0)
  sortButton:SetWidth(30)
  sortButton.icon:ClearAllPoints()
  sortButton.icon:SetPoint("CENTER", -6, 0)
  sortButton.icon:SetTexture("Interface\\Buttons\\Arrow-Up-Up")
  sortButton.down = sortButton:CreateTexture(nil, "OVERLAY")
  sortButton.down:SetSize(12, 12)
  sortButton.down:SetPoint("CENTER", 6, -2)
  sortButton.down:SetTexture("Interface\\Buttons\\Arrow-Down-Up")

  footer = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  footer:SetJustifyH("CENTER")

  grip = CreateFrame("Button", nil, frame)
  grip:SetSize(16, 16)
  grip:SetPoint("BOTTOMRIGHT", -1, 1)
  grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  grip:SetScript("OnMouseDown", function() if canMove() then frame:StartSizing("BOTTOMRIGHT") end end)
  grip:SetScript("OnMouseUp", function()
    frame:StopMovingOrSizing()
    ns.db.listWidth = math.floor(math.max(MIN_WIDTH, math.min(MAX_WIDTH, frame:GetWidth())))
    savePosition()
    List.ApplyLayout()
  end)

  List.ApplyLayout()
  frame:Hide()
end

function List.ApplyLayout()
  if not frame or InCombatLockdown() then return end
  frame:SetScale((ns.db.listScale or 100) / 100)
  frame:SetWidth(ns.db.listWidth)
  frame:ClearAllPoints()
  local pos = ns.db.listPos
  if pos then
    frame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
  else
    frame:SetPoint("LEFT", UIParent, "LEFT", 40, 120)
  end
  List.Refresh()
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

local function stillDismissed(entries)
  if not dismissed then return false end
  for _, entry in ipairs(entries) do
    if not dismissed[entry.id or entry.key] then
      dismissed = nil
      return false
    end
  end
  return true
end

function List.Refresh()
  if not frame then return end
  local entries, overflow
  if demoRows then
    entries, overflow = demoRows, demoOverflow
    if inverted then
      local marked, rest = {}, {}
      for _, entry in ipairs(demoRows) do table.insert(entry.marked and marked or rest, entry) end
      entries = marked
      for i = #rest, 1, -1 do entries[#entries + 1] = rest[i] end
    end
  elseif ns.roster and ns.Zone.Allows("list") then
    entries, overflow = ns.roster:Rows(ns.db.maxRows, inverted)
  else
    entries, overflow = {}, 0
  end
  shown = entries

  if #entries == 0 or (not demoRows and stillDismissed(entries)) then
    if #entries == 0 then dismissed = nil end
    shown = {}
    frame:Hide()
    ns.Fire("LIST_REFRESHED")
    return
  end

  local titleText = L["Enemies (%d)"]:format(#entries + overflow)
  if not ns.db.listLocked then titleText = titleText .. "  |cff8f8574" .. L["unlocked: drag to move"] .. "|r" end
  title:SetText(titleText)
  updateHeader()

  for i, entry in ipairs(entries) do
    local row = rows[i] or newRow(i)
    row:Show()
    paintRow(row, entry)
  end
  for i = #entries + 1, #rows do rows[i]:Hide() end

  local height = HEADER + 8 + #entries * (ROW + GAP)
  if overflow > 0 then
    footer:ClearAllPoints()
    footer:SetPoint("TOP", frame, "TOP", 0, -height + 2)
    footer:SetText(L["+%d easier"]:format(overflow))
    footer:Show()
    height = height + 16
  else
    footer:Hide()
  end
  frame:SetHeight(height + 4)
  frame:Show()
  ns.Fire("LIST_REFRESHED")
end

function List.ShowDemo(on)
  if on then
    demoRows, demoOverflow = ns.Demo.Rows(), 2
    dismissed = nil
  else
    demoRows, demoOverflow = nil, nil
  end
  List.Refresh()
end

ns.On("ICU_READY", build)
ns.On("ROSTER_CHANGED", List.Refresh)
ns.On("PLAYER_REGEN_ENABLED", function() if frame then updateHeader() end end)
