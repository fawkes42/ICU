local _, ns = ...
local L = ns.L

local Menus = {}
ns.Menus = Menus

local UNIT_MENUS = {
  "MENU_UNIT_ENEMY_PLAYER", "MENU_UNIT_TARGET", "MENU_UNIT_FOCUS", "MENU_UNIT_PLAYER",
  "MENU_UNIT_PARTY", "MENU_UNIT_RAID_PLAYER", "MENU_UNIT_FRIEND",
}

local function listOf(kind)
  return kind == "player" and ns.db.lists.players or ns.db.lists.guilds
end

local remark

function Menus.Remark()
  if not ns.roster then
    ns.Fire("LISTS_CHANGED")
    return
  end
  for _, entry in pairs(ns.roster.entries) do
    entry.marked = ns.People.Mark(ns.db.lists, entry.key, entry.guild, entry.ally)
    if entry.ally and not entry.marked then ns.roster:Forget(entry.key) end
  end
  ns.Fire("ROSTER_CHANGED")
  ns.Fire("LISTS_CHANGED")
end
remark = Menus.Remark

function Menus.IsListed(kind, key)
  return key ~= nil and listOf(kind)[ns.Names.Fold(key)] ~= nil
end

function Menus.Toggle(kind, key, display)
  local list = listOf(kind)
  local id = ns.Names.Fold(key)
  if list[id] then
    list[id] = nil
  elseif kind == "player" then
    ns.People.SetPlayer(ns.db.lists, display or key, "blacklist")
  else
    ns.People.SetGuild(ns.db.lists, display or key)
  end
  remark()
  return list[id] ~= nil
end

local REASON_POPUP = "ICU_REASON"

local function reasonPopup()
  if StaticPopupDialogs[REASON_POPUP] then return end
  local function editBox(popup)
    return popup.GetEditBox and popup:GetEditBox() or popup.editBox
  end
  local function save(popup, data)
    ns.People.SetReason(ns.db.lists, data.kind, data.key, editBox(popup):GetText())
    remark()
  end
  StaticPopupDialogs[REASON_POPUP] = {
    text = "%s",
    button1 = OKAY,
    button2 = CANCEL,
    hasEditBox = 1,
    maxLetters = ns.People.MAX_REASON,
    editBoxWidth = 320,
    OnShow = function(popup, data)
      local record = data.kind == "guild" and ns.People.Guild(ns.db.lists, data.key)
        or ns.People.Player(ns.db.lists, data.key)
      -- The stored reason has its "|" doubled; the box shows what was typed.
      local box = editBox(popup)
      box:SetText(record and record.reason and record.reason:gsub("||", "|") or "")
      box:SetFocus()
    end,
    OnAccept = save,
    EditBoxOnEnterPressed = function(box, data)
      local popup = box:GetParent()
      save(popup, data)
      popup:Hide()
    end,
    EditBoxOnEscapePressed = function(box) box:GetParent():Hide() end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
  }
end

-- kind = "player" or "guild"; the popup only edits the reason of an entry that already exists.
function Menus.AskReason(kind, key)
  reasonPopup()
  StaticPopup_Show(REASON_POPUP, L["Reason (optional): %s"]:format(key), nil, { kind = kind, key = key })
end

local function addPlayer(key, list)
  ns.People.AddPlayer(ns.db.lists, key, list)
  remark()
  Menus.AskReason("player", key)
end

local function addEntries(root, key, guild, ally)
  local record = ns.People.Player(ns.db.lists, key)
  if not record or record.list ~= "blacklist" then
    root:CreateButton(L["Add to blacklist"], function() addPlayer(key, "blacklist") end)
  end
  if not record or record.list ~= "interest" then
    root:CreateButton(L["Add to interest"], function() addPlayer(key, "interest") end)
  end
  if record then
    root:CreateButton(L["Edit reason"], function() Menus.AskReason("player", key) end)
    root:CreateButton(L["Remove from lists"], function() Menus.Toggle("player", key) end)
  end
  if guild and not ally then
    local guildListed = Menus.IsListed("guild", guild)
    root:CreateButton((guildListed and L["Remove guild <%s> from blacklist"] or L["Add guild <%s> to blacklist"]):format(guild),
      function()
        local added = Menus.Toggle("guild", guild)
        if added then Menus.AskReason("guild", guild) end
      end)
  end
end

function Menus.Open(entry, anchor)
  MenuUtil.CreateContextMenu(anchor, function(_, root)
    root:CreateTitle(entry.key)
    addEntries(root, entry.key, entry.guild, entry.ally)
  end)
end

-- With the controller interface on, an addon entry in these menus ends in a blocked
-- protected call when the menu opens, so they are left alone then.
local function gamepadUI()
  if not (InputUtil and InputUtil.IsGamepadUIEnabled) then return false end
  local ok, on = pcall(InputUtil.IsGamepadUIEnabled)
  return ok and ns.Readable(on) == true
end

local function extendUnitMenu(_, root, contextData)
  if gamepadUI() then return end
  local unit = contextData and contextData.unit
  if not unit then return end
  local info = ns.Scanner.InfoFromUnit(unit, true)
  if not info then return end
  root:CreateDivider()
  root:CreateTitle("ICU")
  addEntries(root, info.key, info.guild, info.ally)
end

ns.On("ICU_READY", function()
  if not (Menu and Menu.ModifyMenu) then return end
  for _, tag in ipairs(UNIT_MENUS) do
    Menu.ModifyMenu(tag, extendUnitMenu)
  end
end)
