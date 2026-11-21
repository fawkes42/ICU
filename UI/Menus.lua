local _, ns = ...
local L = ns.L

local Menus = {}
ns.Menus = Menus

local UNIT_MENUS = { "MENU_UNIT_ENEMY_PLAYER", "MENU_UNIT_TARGET", "MENU_UNIT_FOCUS", "MENU_UNIT_PLAYER" }

local function listOf(kind)
  return kind == "player" and ns.db.lists.players or ns.db.lists.guilds
end

local function remark()
  if not ns.roster then return end
  for _, entry in pairs(ns.roster.entries) do
    if ns.db.lists.players[entry.id] then
      entry.marked = "player"
    elseif entry.guild and ns.db.lists.guilds[ns.Names.Fold(entry.guild)] then
      entry.marked = "guild"
    else
      entry.marked = nil
    end
  end
  ns.Fire("ROSTER_CHANGED")
end

function Menus.IsListed(kind, key)
  return key ~= nil and listOf(kind)[ns.Names.Fold(key)] ~= nil
end

function Menus.Toggle(kind, key, display)
  local list = listOf(kind)
  local id = ns.Names.Fold(key)
  if list[id] then
    list[id] = nil
  else
    list[id] = display or key
  end
  remark()
  return list[id] ~= nil
end

local function addEntries(root, key, guild)
  local listed = Menus.IsListed("player", key)
  root:CreateButton(listed and L["Remove from blacklist"] or L["Add to blacklist"], function()
    Menus.Toggle("player", key)
  end)
  if guild then
    local guildListed = Menus.IsListed("guild", guild)
    root:CreateButton((guildListed and L["Remove guild <%s> from blacklist"] or L["Add guild <%s> to blacklist"]):format(guild),
      function() Menus.Toggle("guild", guild) end)
  end
end

function Menus.Open(entry, anchor)
  MenuUtil.CreateContextMenu(anchor, function(_, root)
    root:CreateTitle(entry.key)
    addEntries(root, entry.key, entry.guild)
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
  local info = ns.Scanner.InfoFromUnit(unit)
  if not info then return end
  root:CreateDivider()
  root:CreateTitle("ICU")
  addEntries(root, info.key, info.guild)
end

ns.On("ICU_READY", function()
  if not (Menu and Menu.ModifyMenu) then return end
  for _, tag in ipairs(UNIT_MENUS) do
    Menu.ModifyMenu(tag, extendUnitMenu)
  end
end)
