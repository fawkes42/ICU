local _, ns = ...

local Config = { pages = {} }
ns.Config = Config

local PAGE_ORDER = { "alerts", "lists", "mysounds", "places", "timers", "killingblow" }
local WIDTH, HEIGHT, SIDEBAR = 640, 440, 140

local window, content
local sideButtons = {}
local current

local function select(id)
  for pageID, page in pairs(Config.pages) do
    if page.frame then page.frame:SetShown(pageID == id) end
  end
  local page = Config.pages[id]
  if not page.frame then
    page.frame = CreateFrame("Frame", nil, content)
    page.frame:SetAllPoints()
    page.build(page.frame)
  end
  page.frame:Show()
  if page.frame.Refresh then page.frame:Refresh() end
  for pageID, button in pairs(sideButtons) do
    button.selected:SetShown(pageID == id)
    button.bar:SetShown(pageID == id)
    button.text:SetTextColor(pageID == id and 1 or .75, pageID == id and .82 or .7, pageID == id and 0 or .55)
  end
  current = id
end

local function build()
  window = CreateFrame("Frame", "ICUConfig", UIParent, "BackdropTemplate")
  window:SetSize(WIDTH, HEIGHT)
  window:SetPoint("CENTER")
  window:SetFrameStrata("DIALOG")
  window:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
  window:SetBackdropColor(.08, .07, .05, .97)
  window:SetBackdropBorderColor(.35, .29, .18, 1)
  window:EnableMouse(true)
  window:SetMovable(true)
  window:SetClampedToScreen(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)
  tinsert(UISpecialFrames, "ICUConfig")

  local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 12, -10)
  title:SetText("ICU")
  local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", 2, 2)

  local sidebar = CreateFrame("Frame", nil, window, "BackdropTemplate")
  sidebar:SetPoint("TOPLEFT", 1, -36)
  sidebar:SetPoint("BOTTOMLEFT", 1, 1)
  sidebar:SetWidth(SIDEBAR)
  sidebar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
  sidebar:SetBackdropColor(.05, .045, .03, 1)

  content = CreateFrame("Frame", nil, window)
  content:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 14, -6)
  content:SetPoint("BOTTOMRIGHT", -14, 12)

  local y = -8
  for _, id in ipairs(PAGE_ORDER) do
    local page = Config.pages[id]
    if page then
      local button = CreateFrame("Button", nil, sidebar)
      button:SetSize(SIDEBAR, 26)
      button:SetPoint("TOPLEFT", 0, y)
      button.selected = button:CreateTexture(nil, "BACKGROUND")
      button.selected:SetAllPoints()
      button.selected:SetColorTexture(.23, .18, .11, 1)
      button.bar = button:CreateTexture(nil, "ARTWORK")
      button.bar:SetPoint("TOPLEFT")
      button.bar:SetPoint("BOTTOMLEFT")
      button.bar:SetWidth(3)
      button.bar:SetColorTexture(1, .82, 0, 1)
      button.text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      button.text:SetPoint("LEFT", 14, 0)
      button.text:SetText(page.label)
      button:SetHighlightTexture("Interface\\Buttons\\WHITE8x8")
      button:GetHighlightTexture():SetAlpha(.06)
      button:SetScript("OnClick", function() select(id) end)
      sideButtons[id] = button
      y = y - 26
    end
  end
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

-- Widgets shared by the pages ------------------------------------------------------

function Config.Heading(parent, text, y)
  local heading = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  heading:SetPoint("TOPLEFT", 0, y)
  heading:SetText(text)
  return heading
end

function Config.Label(parent, text, x, y, width)
  local label = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  label:SetPoint("TOPLEFT", x, y)
  label:SetJustifyH("LEFT")
  if width then label:SetWidth(width) end
  label:SetText(text)
  return label
end

function Config.Button(parent, text, width, onClick)
  local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  button:SetSize(width, 22)
  button:SetText(text)
  button:SetScript("OnClick", onClick)
  return button
end

function Config.PlayChoice(choice)
  if ns.Audio.Play(choice) then return true end
  local mine = type(choice) == "string" and choice:match("^my:(.+)$")
  if mine then
    for _, sound in ipairs(ns.db.mySounds) do
      if sound.name == mine then
        ns.Print(("file not found: Sounds/Custom/%s (restart the game after copying a new file)"):format(sound.file))
        return false
      end
    end
  end
  if choice ~= "none" then ns.Print("this sound does not play on this client") end
  return false
end

local function soundLabel(choice)
  if choice == "none" or choice == nil then return "None" end
  local kind, id = choice:match("^(%a+):(.+)$")
  if kind == "game" then
    for _, sound in ipairs(ns.Sounds.Available) do
      if sound.id == id then return sound.label end
    end
  elseif kind == "my" then
    return id
  end
  return choice .. " (missing)"
end

-- A sound picker for one case of ns.db.sounds: label, dropdown and a play button.
function Config.SoundPicker(parent, case, labelText, y)
  Config.Label(parent, labelText, 0, y - 4, 170)
  local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
  dropdown:SetPoint("TOPLEFT", 180, y)
  dropdown:SetWidth(180)
  local function isSelected(value) return ns.db.sounds[case] == value end
  local function setSelected(value) ns.db.sounds[case] = value end
  dropdown:SetupMenu(function(_, root)
    root:CreateRadio("None", isSelected, setSelected, "none")
    for _, sound in ipairs(ns.Sounds.Available) do
      root:CreateRadio(sound.label, isSelected, setSelected, "game:" .. sound.id)
    end
    if #ns.db.mySounds > 0 then root:CreateDivider() end
    for _, sound in ipairs(ns.db.mySounds) do
      root:CreateRadio(sound.name, isSelected, setSelected, "my:" .. sound.name)
    end
  end)
  dropdown:SetDefaultText(soundLabel(ns.db.sounds[case]))
  local play = Config.Button(parent, "Play", 52, function() Config.PlayChoice(ns.db.sounds[case]) end)
  play:SetPoint("LEFT", dropdown, "RIGHT", 8, 0)
  return dropdown
end

function Config.Check(parent, text, x, y, get, set)
  local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  check:SetPoint("TOPLEFT", x, y)
  check:SetSize(24, 24)
  check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  check.label:SetPoint("LEFT", check, "RIGHT", 2, 0)
  check.label:SetText(text or "")
  check:SetScript("OnClick", function(self) set(self:GetChecked()) end)
  check.Refresh = function(self) self:SetChecked(get()) end
  check:Refresh()
  return check
end

function Config.Input(parent, x, y, width, numeric)
  local input = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
  input:SetPoint("TOPLEFT", x + 6, y)
  input:SetSize(width, 20)
  input:SetAutoFocus(false)
  if numeric then input:SetNumeric(true) end
  input:SetScript("OnEscapePressed", input.ClearFocus)
  return input
end

-- A number setting: label + numeric box, saved on Enter or when the box loses focus.
function Config.Number(parent, text, y, get, set, minimum)
  Config.Label(parent, text, 0, y - 3, 240)
  local input = Config.Input(parent, 250, y, 60, true)
  local function save()
    local value = tonumber(input:GetText())
    if value and value >= (minimum or 0) then set(value) end
    input:SetText(tostring(get()))
    input:ClearFocus()
  end
  input:SetScript("OnEnterPressed", save)
  input:SetScript("OnEditFocusLost", save)
  input.Refresh = function(self) self:SetText(tostring(get())) end
  input:Refresh()
  return input
end

-- A removable list: rows of text with an X, inside a scroll frame.
function Config.ListBox(parent, x, y, width, height)
  local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  box:SetPoint("TOPLEFT", x, y)
  box:SetSize(width, height)
  box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
  box:SetBackdropColor(.03, .03, .02, 1)
  box:SetBackdropBorderColor(.3, .25, .15, 1)
  local scroll = CreateFrame("ScrollFrame", nil, box, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 4, -4)
  scroll:SetPoint("BOTTOMRIGHT", -26, 4)
  local child = CreateFrame("Frame", nil, scroll)
  child:SetSize(width - 32, 1)
  scroll:SetScrollChild(child)
  local rows = {}

  function box:SetItems(items, onRemove, extra)
    for i, item in ipairs(items) do
      local row = rows[i]
      if not row then
        row = CreateFrame("Frame", nil, child)
        row:SetSize(width - 32, 20)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * 20)
        row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.text:SetPoint("LEFT", 4, 0)
        row.text:SetJustifyH("LEFT")
        row.remove = CreateFrame("Button", nil, row, "UIPanelCloseButtonNoScripts")
        row.remove:SetSize(20, 20)
        row.remove:SetPoint("RIGHT", 0, 0)
        if extra then row.extra = extra(row) end
        rows[i] = row
      end
      row.text:SetText(item.text)
      row.item = item
      row.remove:SetScript("OnClick", function() onRemove(item) end)
      row:Show()
    end
    for i = #items + 1, #rows do rows[i]:Hide() end
    child:SetHeight(math.max(1, #items * 20))
  end

  return box
end

ns.On("ICU_READY", function()
  ns.Slash.default = Config.Toggle
end)
