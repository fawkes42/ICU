local _, ns = ...
local L = ns.L

local Config = { pages = {} }
ns.Config = Config

local PAGE_ORDER = { "alerts", "lists", "mysounds", "places", "timers", "killingblow" }
local LANGUAGES = { { "enUS", "English" }, { "ptBR", "Português (Brasil)" } }

local WIDTH, HEIGHT, SIDEBAR = 780, 620, 180
local PAD = 28
local ROW = 38
local CARD_PAD = 14
local WHITE = "Interface\\Buttons\\WHITE8x8"

local COLOR = {
  gold = { 1, .82, 0 },
  text = { .91, .86, .75 },
  muted = { .56, .52, .45 },
  header = { .85, .79, .64 },
  card = { .10, .085, .063 },
  cardEdge = { .18, .145, .086 },
  line = { .14, .114, .075 },
  field = { .055, .047, .035 },
  fieldEdge = { .35, .29, .18 },
}
Config.COLOR = COLOR
Config.CARD_PAD = CARD_PAD

local window, scroll, scrollChild
local sideButtons = {}
local current

local function paint(fontString, color)
  fontString:SetTextColor(color[1], color[2], color[3])
end
Config.Paint = paint

-- One physical pixel in this frame's units: with a UI scale other than 100%, a 1-unit
-- edge can fall between pixels and vanish.
local function onePixel(frame)
  if PixelUtil and PixelUtil.GetNearestPixelSize then
    return PixelUtil.GetNearestPixelSize(1, frame:GetEffectiveScale(), 1)
  end
  return 1
end
Config.OnePixel = onePixel

local function backdrop(frame, bg, edge)
  frame:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = onePixel(frame) })
  frame:SetBackdropColor(bg[1], bg[2], bg[3], 1)
  frame:SetBackdropBorderColor(edge[1], edge[2], edge[3], 1)
end

local function select(id)
  for pageID, page in pairs(Config.pages) do
    if page.frame then page.frame:SetShown(pageID == id) end
  end
  local page = Config.pages[id]
  if not page.frame then
    page.frame = CreateFrame("Frame", nil, scrollChild)
    page.frame:SetPoint("TOPLEFT")
    page.frame:SetWidth(scrollChild:GetWidth())
    page.build(page.frame)
    -- Without a height the frame has no place on screen and nothing anchored to it shows.
    page.frame:SetHeight(page.frame.height or 1)
  end
  page.frame:Show()
  scrollChild:SetHeight(page.frame.height or 1)
  scroll:SetVerticalScroll(0)
  if page.frame.Refresh then page.frame:Refresh() end
  for pageID, button in pairs(sideButtons) do
    local on = pageID == id
    button.selected:SetShown(on)
    button.bar:SetShown(on)
    paint(button.text, on and COLOR.gold or COLOR.text)
  end
  current = id
end

local function buildLanguage(sidebar)
  local label = sidebar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  label:SetPoint("BOTTOMLEFT", 16, 92)
  label:SetText(L["Language"])
  paint(label, COLOR.muted)
  local language = CreateFrame("DropdownButton", nil, sidebar, "WowStyle1DropdownTemplate")
  language:SetPoint("BOTTOMLEFT", 14, 58)
  language:SetWidth(SIDEBAR - 28)
  local reload = Config.Button(sidebar, L["Reload"], SIDEBAR - 28, ReloadUI)
  reload:SetPoint("BOTTOMLEFT", 14, 20)
  reload:Hide()
  language:SetupMenu(function(_, root)
    for _, option in ipairs(LANGUAGES) do
      root:CreateRadio(option[2], function(value) return ns.db.language == value end, function(value)
        if ns.db.language ~= value then
          ns.db.language = value
          reload:Show()
        end
      end, option[1])
    end
  end)
end

local function build()
  window = CreateFrame("Frame", "ICUConfig", UIParent, "BackdropTemplate")
  window:SetSize(WIDTH, HEIGHT)
  window:SetPoint("CENTER")
  window:SetFrameStrata("DIALOG")
  backdrop(window, { .078, .066, .05 }, { .35, .29, .18 })
  window:EnableMouse(true)
  window:SetMovable(true)
  window:SetClampedToScreen(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)
  tinsert(UISpecialFrames, "ICUConfig")

  local top = CreateFrame("Frame", nil, window, "BackdropTemplate")
  top:SetPoint("TOPLEFT", 1, -1)
  top:SetPoint("TOPRIGHT", -1, -1)
  top:SetHeight(46)
  top:SetBackdrop({ bgFile = WHITE })
  top:SetBackdropColor(.11, .09, .063, 1)
  local title = top:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("LEFT", 20, 0)
  title:SetText("ICU")
  -- The template's own click hides the button's parent, which here is only the title bar.
  local close = CreateFrame("Button", nil, top, "UIPanelCloseButton")
  close:SetPoint("RIGHT", -8, 0)
  close:SetScript("OnClick", function() window:Hide() end)

  local sidebar = CreateFrame("Frame", nil, window, "BackdropTemplate")
  sidebar:SetPoint("TOPLEFT", top, "BOTTOMLEFT", 0, 0)
  sidebar:SetPoint("BOTTOMLEFT", 1, 1)
  sidebar:SetWidth(SIDEBAR)
  sidebar:SetBackdrop({ bgFile = WHITE })
  sidebar:SetBackdropColor(.063, .051, .035, 1)

  scroll = CreateFrame("ScrollFrame", nil, window, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", PAD, -22)
  scroll:SetPoint("BOTTOMRIGHT", -PAD - 4, 18)
  scrollChild = CreateFrame("Frame", nil, scroll)
  scrollChild:SetSize(WIDTH - SIDEBAR - 2 * PAD - 26, 1)
  scroll:SetScrollChild(scrollChild)

  local y = -14
  for _, id in ipairs(PAGE_ORDER) do
    local page = Config.pages[id]
    if page then
      local button = CreateFrame("Button", nil, sidebar)
      button:SetSize(SIDEBAR, 38)
      button:SetPoint("TOPLEFT", 0, y)
      button.selected = button:CreateTexture(nil, "BACKGROUND")
      button.selected:SetAllPoints()
      button.selected:SetColorTexture(.165, .129, .086, 1)
      button.bar = button:CreateTexture(nil, "ARTWORK")
      button.bar:SetPoint("TOPLEFT")
      button.bar:SetPoint("BOTTOMLEFT")
      button.bar:SetWidth(3)
      button.bar:SetColorTexture(COLOR.gold[1], COLOR.gold[2], COLOR.gold[3], 1)
      button.text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      button.text:SetPoint("LEFT", 22, 0)
      button.text:SetText(L[page.label])
      button:SetHighlightTexture(WHITE)
      button:GetHighlightTexture():SetAlpha(.05)
      button:SetScript("OnClick", function() select(id) end)
      sideButtons[id] = button
      y = y - 38
    end
  end

  buildLanguage(sidebar)
end

-- For pages whose content grows or shrinks after they are built.
function Config.SetPageHeight(page, height)
  page.height = height
  page:SetHeight(height)
  if page:IsShown() then scrollChild:SetHeight(height) end
end

function Config.AddPage(id, label, buildPage)
  Config.pages[id] = { label = label, build = buildPage }
end

function Config.Open()
  if not window then build() end
  window:Show()
  select(current or PAGE_ORDER[1])
end

function Config.Toggle()
  if window and window:IsShown() then window:Hide() else Config.Open() end
end

-- Layout ----------------------------------------------------------------------------
-- A page is a title, a muted subtitle and cards stacked from the top; each card stacks
-- rows. page.height grows as cards are added, for the scroll frame.

function Config.Layout(page, titleText, subtitleText)
  local layout = { width = page:GetWidth() }
  local title = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 0, 0)
  title:SetText(titleText)
  local subtitle = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
  subtitle:SetWidth(layout.width)
  subtitle:SetJustifyH("LEFT")
  subtitle:SetText(subtitleText)
  paint(subtitle, COLOR.muted)
  layout.y = -math.ceil(title:GetStringHeight() + 6 + subtitle:GetStringHeight() + 20)
  page.height = -layout.y

  function layout:Card(headerText)
    local card = CreateFrame("Frame", nil, page, "BackdropTemplate")
    card:SetPoint("TOPLEFT", 0, self.y)
    card:SetWidth(self.width)
    backdrop(card, COLOR.card, COLOR.cardEdge)
    card.width = self.width - 2 * CARD_PAD
    card.y = -CARD_PAD + 4
    if headerText then
      local header = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      header:SetPoint("TOPLEFT", CARD_PAD, -CARD_PAD)
      header:SetText(headerText:upper())
      paint(header, COLOR.header)
      card.y = -CARD_PAD - 20
    end
    local owner = self

    function card:Row(height)
      local row = CreateFrame("Frame", nil, self)
      row:SetPoint("TOPLEFT", CARD_PAD, self.y)
      row:SetSize(self.width, height or ROW)
      if self.rows then
        local line = row:CreateTexture(nil, "BACKGROUND")
        line:SetPoint("TOPLEFT")
        line:SetPoint("TOPRIGHT")
        line:SetHeight(1)
        line:SetColorTexture(COLOR.line[1], COLOR.line[2], COLOR.line[3], 1)
      end
      self.rows = (self.rows or 0) + 1
      self.y = self.y - (height or ROW)
      return row
    end

    function card:Done()
      local height = -self.y + CARD_PAD - 4
      self:SetHeight(height)
      owner.y = owner.y - height - 16
      page.height = -owner.y
    end

    return card
  end

  return layout
end

-- Widgets ---------------------------------------------------------------------------

function Config.Text(row, text, x, width, color)
  local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  label:SetPoint("LEFT", x or 0, 0)
  label:SetJustifyH("LEFT")
  if width then label:SetWidth(width) end
  label:SetText(text)
  paint(label, color or COLOR.text)
  return label
end

function Config.Hint(row, text, anchor)
  local hint = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  hint:SetPoint("LEFT", anchor, "RIGHT", 10, 0)
  hint:SetText(text)
  paint(hint, COLOR.muted)
  return hint
end

function Config.Button(parent, text, width, onClick)
  local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  button:SetSize(width, 26)
  button:SetText(text)
  button:SetScript("OnClick", onClick)
  return button
end

function Config.Field(parent, width, justify)
  local field = CreateFrame("EditBox", nil, parent, "BackdropTemplate")
  field:SetSize(width, 28)
  backdrop(field, COLOR.field, COLOR.fieldEdge)
  field:SetFontObject(GameFontHighlight)
  field:SetTextInsets(10, 10, 0, 0)
  field:SetJustifyH(justify or "LEFT")
  field:SetAutoFocus(false)
  field:SetScript("OnEscapePressed", field.ClearFocus)
  field:SetScript("OnEditFocusGained", function(self)
    self:SetBackdropBorderColor(COLOR.gold[1], COLOR.gold[2], COLOR.gold[3], 1)
  end)
  field:SetScript("OnEditFocusLost", function(self)
    self:SetBackdropBorderColor(COLOR.fieldEdge[1], COLOR.fieldEdge[2], COLOR.fieldEdge[3], 1)
  end)
  return field
end

-- A number saved on Enter or when the field loses focus; anything below minimum is refused.
function Config.Number(row, x, get, set, minimum, unit)
  local field = Config.Field(row, 70, "CENTER")
  field:SetPoint("LEFT", x, 0)
  field:SetNumeric(true)
  local function save()
    local value = tonumber(field:GetText())
    if value and value >= (minimum or 0) then set(value) end
    field:SetText(tostring(get()))
  end
  field:SetScript("OnEnterPressed", function(self)
    save()
    self:ClearFocus()
  end)
  field:HookScript("OnEditFocusLost", save)
  field.Refresh = function(self) self:SetText(tostring(get())) end
  field:Refresh()
  if unit then Config.Hint(row, unit, field) end
  return field
end

function Config.Check(row, x, text, get, set)
  local check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
  check:SetPoint("LEFT", x, 0)
  check:SetSize(26, 26)
  if text then
    check.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    check.label:SetPoint("LEFT", check, "RIGHT", 4, 0)
    check.label:SetText(text)
    paint(check.label, COLOR.text)
  end
  check:SetScript("OnClick", function(self) set(self:GetChecked()) end)
  check.Refresh = function(self) self:SetChecked(get()) end
  check:Refresh()
  return check
end

function Config.PlayChoice(choice)
  if ns.Audio.Play(choice) then return true end
  local mine = type(choice) == "string" and choice:match("^my:(.+)$")
  if mine then
    for _, sound in ipairs(ns.db.mySounds) do
      if sound.name == mine then
        ns.Print(L["file not found: Sounds/Custom/%s (restart the game after copying a new file)"]:format(sound.file))
        return false
      end
    end
  end
  if choice ~= "none" then ns.Print(L["this sound does not play on this client"]) end
  return false
end

-- Dropdown of every sound (None, the game's, the user's), read and written through get/set,
-- followed by a Play button.
function Config.SoundDropdown(row, x, width, get, set)
  local dropdown = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
  dropdown:SetPoint("LEFT", x, 0)
  dropdown:SetWidth(width or 200)
  local function isSelected(value) return get() == value end
  dropdown:SetupMenu(function(_, root)
    root:CreateRadio(L["None"], isSelected, set, "none")
    for _, sound in ipairs(ns.Sounds.Available) do
      root:CreateRadio(L[sound.label], isSelected, set, "game:" .. sound.id)
    end
    if #ns.db.mySounds > 0 then root:CreateDivider() end
    for _, sound in ipairs(ns.db.mySounds) do
      root:CreateRadio(sound.name, isSelected, set, "my:" .. sound.name)
    end
  end)
  local play = Config.Button(row, L["Play"], 64, function() Config.PlayChoice(get()) end)
  play:SetPoint("LEFT", dropdown, "RIGHT", 10, 0)
  return dropdown, play
end

-- The sound dropdown for one case of ns.db.sounds.
function Config.SoundPicker(row, case, x, width)
  return Config.SoundDropdown(row, x, width,
    function() return ns.db.sounds[case] end,
    function(value) ns.db.sounds[case] = value end)
end

-- A removable list inside a scroll frame: rows of text with a remove button, plus an
-- optional extra widget per row built by extra(row).
function Config.ListBox(parent, width, height)
  local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  box:SetSize(width, height)
  backdrop(box, COLOR.field, COLOR.cardEdge)
  local list = CreateFrame("ScrollFrame", nil, box, "UIPanelScrollFrameTemplate")
  list:SetPoint("TOPLEFT", 6, -6)
  list:SetPoint("BOTTOMRIGHT", -28, 6)
  local child = CreateFrame("Frame", nil, list)
  child:SetSize(width - 36, 1)
  list:SetScrollChild(child)
  local rows = {}
  local ITEM = 30

  box.empty = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  box.empty:SetPoint("CENTER")
  paint(box.empty, COLOR.muted)

  function box:SetItems(items, onRemove, extra, emptyText)
    for i, item in ipairs(items) do
      local row = rows[i]
      if not row then
        row = CreateFrame("Frame", nil, child)
        row:SetSize(width - 36, ITEM)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * ITEM)
        row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.text:SetPoint("LEFT", 8, 0)
        row.text:SetJustifyH("LEFT")
        row.remove = CreateFrame("Button", nil, row, "UIPanelCloseButtonNoScripts")
        row.remove:SetSize(24, 24)
        row.remove:SetPoint("RIGHT", -2, 0)
        if extra then row.extra = extra(row) end
        rows[i] = row
      end
      row.text:SetText(item.text)
      row.item = item
      row.remove:SetScript("OnClick", function() onRemove(item) end)
      row:Show()
    end
    for i = #items + 1, #rows do rows[i]:Hide() end
    child:SetHeight(math.max(1, #items * ITEM))
    self.empty:SetText(emptyText or "")
    self.empty:SetShown(#items == 0)
  end

  return box
end

ns.On("ICU_READY", function()
  ns.Slash.default = Config.Toggle
end)
