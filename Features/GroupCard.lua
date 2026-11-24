local _, ns = ...
local L = ns.L

local GroupCard = {}
ns.GroupCard = GroupCard

local WIDTH = 420
local TOP = -140
local GAP = 8
local DURATION = 10
local WHITE = "Interface\\Buttons\\WHITE8x8"
local EDGE = { blacklist = { .75, .22, .17 }, interest = { .18, .80, .44 } }
local FACTION_ICON = {
  Horde = "Interface\\TargetingFrame\\UI-PVP-Horde",
  Alliance = "Interface\\TargetingFrame\\UI-PVP-Alliance",
}

local cards = {}
local pool = {}
local members = {}
-- After a login or reload the group fills in over a few updates; nobody joins then.
local seeding = true
local SETTLE = 5

local function classColor(class)
  local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  return color or { r = 1, g = 1, b = 1 }
end

local function levelColor(level)
  if not level or level == -1 then return { r = 1, g = .1, b = .1 } end
  return GetQuestDifficultyColor(level)
end

local function layout()
  local y = TOP
  for _, card in ipairs(cards) do
    card:ClearAllPoints()
    card:SetPoint("TOP", UIParent, "TOP", 0, y)
    y = y - card:GetHeight() - GAP
  end
end

local function close(card)
  for i, shown in ipairs(cards) do
    if shown == card then table.remove(cards, i) break end
  end
  card:Hide()
  pool[#pool + 1] = card
  layout()
end

local function newCard()
  local card = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
  card:SetSize(WIDTH, 80)
  card:SetFrameStrata("HIGH")
  card:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = ns.Config.OnePixel(card) })
  card:SetBackdropColor(.05, .05, .055, .9)
  card:EnableMouse(true)

  card.edge = card:CreateTexture(nil, "ARTWORK")
  card.edge:SetPoint("TOPLEFT")
  card.edge:SetPoint("BOTTOMLEFT")
  card.edge:SetWidth(5)

  card.icon = card:CreateTexture(nil, "ARTWORK")
  card.icon:SetSize(34, 34)
  card.icon:SetPoint("TOPLEFT", 14, -10)
  card.icon:SetTexCoord(0, .62, 0, .62)

  card.name = card:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  card.name:SetPoint("TOPLEFT", card.icon, "TOPRIGHT", 10, -1)
  card.level = card:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  card.level:SetPoint("TOPRIGHT", -34, -11)

  card.closeButton = CreateFrame("Button", nil, card, "UIPanelCloseButtonNoScripts")
  card.closeButton:SetSize(22, 22)
  card.closeButton:SetPoint("TOPRIGHT", -6, -6)
  card.closeButton:SetScript("OnClick", function() close(card) end)

  card.sub = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  card.sub:SetPoint("TOPLEFT", card.name, "BOTTOMLEFT", 0, -3)
  card.reason = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  card.reason:SetPoint("TOPLEFT", card.icon, "BOTTOMLEFT", 44, -6)
  card.reason:SetWidth(WIDTH - 72)
  card.reason:SetJustifyH("LEFT")
  card.foot = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  card.foot:SetPoint("BOTTOMRIGHT", -12, 9)

  card.bar = card:CreateTexture(nil, "OVERLAY")
  card.bar:SetPoint("BOTTOMLEFT", 5, 1)
  card.bar:SetHeight(2)

  -- The bar shrinks with the time left; the mouse over the card holds it.
  card:SetScript("OnUpdate", function(self, elapsed)
    if self:IsMouseOver() then return end
    self.left = self.left - elapsed
    if self.left <= 0 then
      close(self)
      return
    end
    self.bar:SetWidth(math.max(1, (WIDTH - 5) * self.left / DURATION))
  end)
  return card
end

-- spec = { key, class, level, category, marked = "player"|"interest", reason }
function GroupCard.Show(spec)
  local card = table.remove(pool) or newCard()
  local kind = spec.marked == "interest" and "interest" or "blacklist"
  local edge = EDGE[kind]
  card.edge:SetColorTexture(edge[1], edge[2], edge[3], 1)
  card.bar:SetColorTexture(edge[1], edge[2], edge[3], 1)
  card:SetBackdropBorderColor(edge[1], edge[2], edge[3], 1)
  card.icon:SetTexture(FACTION_ICON[ns.Readable(UnitFactionGroup("player"))] or FACTION_ICON.Horde)

  local class = classColor(spec.class)
  card.name:SetText(spec.key)
  card.name:SetTextColor(class.r, class.g, class.b)
  local level = levelColor(spec.level)
  card.level:SetText((spec.level == nil or spec.level == -1) and "??" or tostring(spec.level))
  card.level:SetTextColor(level.r, level.g, level.b)

  local className = spec.class and LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[spec.class]
  -- Raid marker 1 is the star; emoji do not render in the game fonts.
  local listText = kind == "interest" and ("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:12|t " .. L["Interest"])
    or L["Blacklisted player"]
  card.sub:SetText(className and (className .. " · " .. listText) or listText)
  card.foot:SetText(L["joined your group"]:upper())
  card.foot:SetTextColor(edge[1], edge[2], edge[3])

  local height = 72
  if spec.reason then
    card.reason:SetText('"' .. spec.reason .. '"')
    card.reason:Show()
    height = height + card.reason:GetStringHeight() + 6
  else
    card.reason:Hide()
  end
  card:SetHeight(height)

  card.left = DURATION
  card.bar:SetWidth(WIDTH - 5)
  card:Show()
  cards[#cards + 1] = card
  layout()
end

function GroupCard.Count()
  return #cards
end

local function currentMembers()
  local set = {}
  local count = ns.Readable(GetNumGroupMembers()) or 0
  if count == 0 then return set end
  local raid = ns.Readable(IsInRaid())
  local prefix, last = raid and "raid" or "party", raid and count or 4
  for i = 1, last do
    local unit = prefix .. i
    if ns.Readable(UnitExists(unit)) then
      local name, second = UnitName(unit)
      local key = ns.Names.Key(ns.Readable(name), ns.Readable(second))
      if key then set[ns.Names.Fold(key)] = { key = key, unit = unit } end
    end
  end
  return set
end

local function keysOf(set)
  local out = {}
  for id, member in pairs(set) do out[id] = member.key end
  return out
end

local function announce(member)
  local info = ns.Scanner.InfoFromUnit(member.unit, true)
  if not info or (info.marked ~= "player" and info.marked ~= "interest") then return end
  local record = ns.People.Player(ns.db.lists, info.key)
  local reason = record and record.reason
  ns.Audio.PlayCase(ns.Alerts.AppearCase(info))
  if ns.cooldowns then ns.cooldowns:Touch("appear", ns.Names.Fold(info.key), GetTime()) end
  local line = info.marked == "interest" and L["%s (interest) joined your group"]
    or L["%s (blacklist) joined your group"]
  line = line:format(info.key)
  ns.Print(reason and (line .. ': "' .. reason .. '"') or line)
  if ns.db.groupCard then
    GroupCard.Show({
      key = info.key, class = info.class, level = info.level, category = info.category,
      marked = info.marked, reason = reason,
    })
  end
end

local function onRosterUpdate()
  local now = currentMembers()
  if seeding then
    members = now
    return
  end
  local before = keysOf(members)
  for _, key in ipairs(ns.Alerts.Joined(before, keysOf(now))) do
    announce(now[ns.Names.Fold(key)])
  end
  members = now
end

ns.On("ICU_READY", function()
  members = currentMembers()
end)
ns.On("GROUP_ROSTER_UPDATE", onRosterUpdate)
ns.On("PLAYER_ENTERING_WORLD", function(isInitialLogin, isReloadingUi)
  if not (isInitialLogin or isReloadingUi) then return end
  seeding = true
  C_Timer.After(SETTLE, function()
    members = currentMembers()
    seeding = false
  end)
end)

ns.Slash.Register("card", function()
  GroupCard.Show({ key = "Ninja Aliado", class = "MAGE", level = 30, marked = "player",
    reason = L["Rolled need on mail as a mage"] })
  GroupCard.Show({ key = "Curandeira Gentil", class = "PRIEST", level = 33, marked = "interest" })
end)
