-- Loads the whole addon against a minimal fake of the game API and drives the main flows,
-- to catch load errors and calls to names that do not exist. It proves nothing about the
-- look or the real API; that is checked in game.
-- Usage: lua5.1 tests/smoke.lua (from the repo root).

local frames = {}
local now = 1000
local ticker
local combat = false
local plays = {}

local function stub(kind)
  local object = { kind = kind, scripts = {}, events = {}, attributes = {}, shown = true }
  local numbers = {
    GetLeft = 10, GetBottom = 10, GetWidth = 100, GetHeight = 20, GetEffectiveScale = 1, GetStringWidth = 50,
    GetStringHeight = 14,
  }
  return setmetatable(object, {
    __index = function(self, method)
      -- Fields an addon stores on a frame start lowercase and are nil until set; only the
      -- game's own methods (PascalCase) exist from the start.
      if method:match("^%l") then return nil end
      if numbers[method] then return function() return numbers[method] end end
      if method == "SetScript" then return function(s, name, fn) s.scripts[name] = fn end end
      if method == "HookScript" then return function(s, name, fn) s.scripts[name] = fn end end
      if method == "GetScript" then return function(s, name) return s.scripts[name] end end
      if method == "RegisterEvent" then return function(s, event) s.events[event] = true end end
      if method == "SetAttribute" then
        return function(s, k, v)
          if combat then error("SetAttribute in combat") end
          s.attributes[k] = v
        end
      end
      if method == "GetAttribute" then return function(s, k) return s.attributes[k] end end
      if method == "Show" or method == "Hide" or method == "SetPoint" or method == "ClearAllPoints" then
        return function(s, ...)
          if combat and rawget(s, "secure") then error(method .. " on a secure frame in combat") end
          if method == "Show" then s.shown = true elseif method == "Hide" then s.shown = false end
          if method == "SetPoint" then rawset(s, "_point", { ... }) end
        end
      end
      if method == "SetHeight" then return function(s, h) rawset(s, "_height", h) end end
      if method == "SetSize" then return function(s, w, h) rawset(s, "_height", h) end end
      if method == "SetShown" then return function(s, on) s.shown = on and true or false end end
      if method == "IsShown" or method == "IsVisible" then return function(s) return s.shown end end
      if method == "IsPlaying" or method == "GetChecked" then return function() return false end end
      if method == "GetPoint" then return function() return "CENTER", nil, "CENTER", 0, 0 end end
      if method == "GetText" then return function(s) return s.text or "" end end
      if method == "SetText" then return function(s, t) s.text = t end end
      if method == "SetupMenu" then
        return function(s, generator) generator(s, stub("root")) end
      end
      return function() return stub(method) end
    end,
  })
end

local function fire(event, ...)
  for _, frame in ipairs(frames) do
    if frame.events[event] and frame.scripts.OnEvent then frame.scripts.OnEvent(frame, event, ...) end
  end
end

CreateFrame = function(kind, name, parent, template)
  local frame = stub(kind)
  frame.secure = template and template:find("Secure") ~= nil
  frames[#frames + 1] = frame
  if name then _G[name] = frame end
  return frame
end
UIParent = stub("UIParent")
UISpecialFrames = {}
tinsert = table.insert
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
hooksecurefunc = function() end
print = function() end
SlashCmdList = {}
GetTime = function() return now end
local timer
C_Timer = { NewTicker = function(_, fn) ticker = fn end, After = function(_, fn) timer = fn end }
InCombatLockdown = function() return combat end
SOUNDKIT = { MAP_PING = 1, TELL_MESSAGE = 2, READY_CHECK = 3, RAID_WARNING = 4, IG_PLAYER_INVITE = 5, ALARM_CLOCK_WARNING_3 = 6, UI_BNET_TOAST = 7 }
PlaySound = function(kit) plays[#plays + 1] = kit return true end
PlaySoundFile = function(file) plays[#plays + 1] = file return false end
QuestDifficultyColors = {
  trivial = { r = .5, g = .5, b = .5 }, standard = { r = .25, g = .75, b = .25 },
  difficult = { r = 1, g = 1, b = 0 }, verydifficult = { r = 1, g = .5, b = .25 }, impossible = { r = 1, g = .1, b = .1 },
}
GetQuestDifficultyColor = function(level) return level > 30 and QuestDifficultyColors.verydifficult or QuestDifficultyColors.difficult end
RAID_CLASS_COLORS = { ROGUE = { r = 1, g = .96, b = .41 } }
LOCALIZED_CLASS_NAMES_MALE = { ROGUE = "Rogue" }
GameTooltip = stub("GameTooltip")
GameTooltip_Hide = function() end
IsInInstance = function() return false, "none" end
C_PvP = { GetZonePVPInfo = function() return "contested" end }
C_Map = { GetBestMapForUnit = function() return 1413 end }
C_Spell = { GetSpellName = function() return "Stealth" end }
UnitGUID = function() return "Player-1-AAA" end
UnitFactionGroup = function() return "Horde", "Horde" end
GetAchievementCriteriaInfoByID = function() return "", 0, false, 0, 0, "", 0, 0, "7" end
InputUtil = { IsGamepadUIEnabled = function() return false end }
local menus = {}
Menu = { ModifyMenu = function(tag, fn) menus[tag] = fn end }
MenuUtil = { CreateContextMenu = function(anchor, generator) generator(anchor, stub("root")) end }

local enemy = { exists = true, name = "Fetto", second = "Vandike", level = 31, guild = "Bad Guild", targeting = false }
local group = {}
local function member(unit)
  local index = unit:match("^party(%d)$")
  return index and group[tonumber(index)]
end
UnitExists = function(unit)
  if member(unit) then return true end
  return unit:find("nameplate") ~= nil and enemy.exists
end
UnitIsPlayer = function() return true end
UnitIsEnemy = function(_, unit)
  if member(unit) then return false end
  if enemy.secret then return nil end
  return not enemy.ally
end
UnitCanAttack = function(_, unit) if member(unit) then return false end return not enemy.ally end
UnitName = function(unit)
  local name = member(unit)
  if name then return name:match("^(%S+) (.+)$") end
  return enemy.name, enemy.second
end
IsInRaid = function() return false end
GetNumGroupMembers = function() return #group > 0 and #group + 1 or 0 end
StaticPopupDialogs = {}
StaticPopup_Show = function(name, _, _, data)
  local dialog = StaticPopupDialogs[name]
  local box = stub("editbox")
  box.text = "ninja"
  local popup = stub("popup")
  popup.editBox = box
  popup.GetEditBox = function() return box end
  if dialog.OnShow then dialog.OnShow(popup, data) end
  box.text = "ninja"
  dialog.OnAccept(popup, data)
  return popup
end
UnitClass = function() return "Rogue", "ROGUE" end
UnitLevel = function() return enemy.level end
GetGuildInfo = function() return enemy.guild end
UnitIsUnit = function(a, b) return a:find("target$") ~= nil and b == "player" and enemy.targeting end

local ns = {}
local toc = io.open("ICU.toc"):read("*a")
for path in toc:gmatch("[%w/]+%.lua") do
  assert(loadfile(path))("ICU", ns)
end

local function check(label, condition)
  if not condition then error("smoke failed: " .. label, 2) end
end

ICUDB = { version = 2, lists = { players = { bob = "Bob" }, guilds = { ["old guild"] = "Old Guild" } } }
fire("ADDON_LOADED", "ICU")
check("old lists migrated", ns.db.lists.players.bob.name == "Bob" and ns.db.lists.guilds["old guild"].name == "Old Guild")
check("places has interest columns", ns.db.places.world.interestList == true)
check("db ready", ns.db and ns.roster)

fire("NAME_PLATE_UNIT_ADDED", "nameplate1")
check("enemy tracked", ns.roster:Count() == 1)
check("appear sound", #plays == 1)
enemy.targeting = true
now = now + 1
ticker()
check("targeting sound", #plays == 2)
check("list shows one row", #ns.List.Rows() == 1)

ns.Menus.Toggle("guild", "Bad Guild")
ns.Menus.Toggle("player", "Someone Else")
check("guild marked", ns.roster:Get("Fetto Vandike").marked == "guild")
ns.Menus.Open(ns.roster:Get("Fetto Vandike"), stub("anchor"))
menus.MENU_UNIT_TARGET(nil, stub("root"), { unit = "nameplate1" })

fire("PLAYER_REGEN_DISABLED")
combat = true
enemy.name = "Late"
fire("NAME_PLATE_UNIT_ADDED", "nameplate2")
enemy.exists = false
now = now + 70
ticker()
check("expired row kept in combat", ns.roster:Count() == 2)
combat = false
fire("PLAYER_REGEN_ENABLED")
check("rows removed after combat", ns.roster:Count() == 0)
enemy.exists = true
enemy.name = "Fetto"
fire("NAME_PLATE_UNIT_ADDED", "nameplate1")

fire("UNIT_SPELLCAST_SUCCEEDED", "nameplate1", "cast", 1784)
fire("PARTY_KILL", "Player-1-AAA", "Player-2-BBB")

enemy.ally, enemy.name = true, "Amigo"
fire("NAME_PLATE_UNIT_ADDED", "nameplate3")
check("unlisted ally ignored", ns.roster:Get("Amigo Vandike") == nil)
ns.People.SetPlayer(ns.db.lists, "Amigo Vandike", "blacklist", "ninja")
local before = #plays
fire("NAME_PLATE_UNIT_ADDED", "nameplate3")
check("listed ally tracked", ns.roster:Get("Amigo Vandike") and ns.roster:Get("Amigo Vandike").ally == true)
check("ally appear sound", #plays == before + 1)
enemy.targeting = true
ticker()
check("ally never targets", #plays == before + 1)
enemy.ally, enemy.name, enemy.targeting = false, "Fetto", false

check("two lists", #ns.List.All() == 2)
check("main list rows", #ns.List.main:Rows() >= 1)
ns.db.interestListSeparate = true
ns.People.SetPlayer(ns.db.lists, "Amigo Vandike", "interest")
enemy.ally, enemy.name = true, "Amigo"
fire("NAME_PLATE_UNIT_ADDED", "nameplate3")
ticker()
check("ally of interest in the second list", #ns.List.interest:Rows() == 1)
fire("PLAYER_REGEN_DISABLED"); combat = true
ns.List.Refresh()
combat = false; fire("PLAYER_REGEN_ENABLED")
ns.db.interestListSeparate = false
ns.List.Refresh()
check("one list again", #ns.List.interest:Rows() == 0)
enemy.ally, enemy.name = false, "Fetto"

for i = 1, 5 do fire("NAME_PLATE_UNIT_REMOVED", "nameplate" .. i) end
enemy.ally, enemy.name = true, "Novo"
fire("NAME_PLATE_UNIT_ADDED", "nameplate6")
check("unlisted ally not tracked", ns.roster:Get("Novo Vandike") == nil)
ns.People.SetPlayer(ns.db.lists, "Novo Vandike", "blacklist")
ns.Menus.Remark()
ticker()
check("ally listed while on screen shows up", ns.roster:Get("Novo Vandike") ~= nil)
enemy.ally, enemy.secret, enemy.name = false, true, "Segredo"
ns.People.SetPlayer(ns.db.lists, "Segredo Vandike", "blacklist")
fire("NAME_PLATE_UNIT_ADDED", "nameplate7")
check("secret reaction is not taken for an ally", ns.roster:Get("Segredo Vandike") == nil)
enemy.secret, enemy.name = false, "Fetto"
fire("NAME_PLATE_UNIT_ADDED", "nameplate1")
check("enemy on the list before closing", #ns.List.main:Rows() >= 1)
ns.List.main:Dismiss()
check("closed list is empty", #ns.List.main:Rows() == 0)
now = now + ns.db.timers.appearInterval + 1
ticker()
check("the list reopens when the same enemy alerts again", #ns.List.main:Rows() >= 1)
check("interest list starts apart from the main list",
  ICUList._point and ICUInterestList._point and ICUList._point[5] ~= ICUInterestList._point[5])

SlashCmdList.ICU("demo")
check("demo rows", #ns.List.Rows() == 10)
SlashCmdList.ICU("demo")
ns.db.interestListSeparate = true
SlashCmdList.ICU("demo")
check("demo split", #ns.List.main:Rows() == 9 and #ns.List.interest:Rows() == 1)
local function badge(list, kind, key)
  for i, entry in ipairs(list:Rows()) do
    if entry.key == key then return list:RowFrame(i).badges[kind].shown end
  end
end
check("star on the main list", badge(ns.List.main, "interest", "Streamer Bom") == true)
check("no star on the interest list", badge(ns.List.interest, "interest", "Curandeira Gentil") == false)
check("ally badge", badge(ns.List.interest, "ally", "Curandeira Gentil") == true)
SlashCmdList.ICU("demo")
ns.db.interestListSeparate = false
SlashCmdList.ICU("test red")
SlashCmdList.ICU("test kill3")
SlashCmdList.ICU("sounds")
SlashCmdList.ICU("")
for id, page in pairs(ns.Config.pages) do
  if page.frame then check("page " .. id .. " has a height", (rawget(page.frame, "_height") or 0) > 0) end
end
for id, page in pairs(ns.Config.pages) do
  local frame = stub(id)
  page.build(frame)
  if frame.Refresh then frame:Refresh() end
end
do
  local frame = stub("lists")
  ns.Config.pages.lists.build(frame)
  check("lists page has three sections", frame.sections == 3)
  frame:Refresh()
end
ns.List.ShowDemo(true)
ns.List.ApplyLayout()
ns.List.ShowDemo(false)
SlashCmdList.ICU("test killMulti")
ns.db.killMode = "random"
ns.db.killPool[1] = { sound = "game:raidwarning", text = "One {n}" }
ns.db.killPool[3] = { sound = "none", text = "Three" }
for i = 1, 6 do ns.KillingBlow.Announce(i) end
ns.db.killText = false
ns.KillingBlow.Announce(2)
ns.db.killPool = ns.DB.Prepare(nil).killPool
ns.KillingBlow.Announce(1)
ns.db.killMode, ns.db.killText = "streak", true
ns.db.killMode = "random"
ns.db.killPairs = 3
do
  local frame = stub("killingblow-random")
  ns.Config.pages.killingblow.build(frame)
  frame:Refresh()
end
ns.db.killMode = "streak"


ns.Locale.Set("ptBR")
check("ptBR active", ns.L["Enemies (%d)"] == "Inimigos (%d)")
SlashCmdList.ICU("demo")
SlashCmdList.ICU("demo")
SlashCmdList.ICU("test kill2")
SlashCmdList.ICU("test nothing")
for id, page in pairs(ns.Config.pages) do
  local frame = stub(id)
  page.build(frame)
  if frame.Refresh then frame:Refresh() end
end
ns.Menus.Open({ key = "Fetto Vandike", guild = "Bad Guild" }, stub("anchor"))
ns.List.ShowTooltip({ key = "Fetto Vandike", class = "ROGUE", level = 31, category = "orange", targeting = true }, stub("owner"))
ns.People.SetPlayer(ns.db.lists, "Fetto Vandike", "blacklist", "ninja")
ns.List.ShowTooltip({ key = "Fetto Vandike", class = "ROGUE", level = 31, category = "orange", marked = "player", ally = true }, stub("owner"))
ns.Menus.AskReason("player", "Fetto Vandike", "blacklist")
check("reason saved", ns.People.Player(ns.db.lists, "Fetto Vandike").reason == "ninja")
check("still on the blacklist", ns.People.Player(ns.db.lists, "Fetto Vandike").list == "blacklist")
fire("PLAYER_ENTERING_WORLD", true, false)
group = { "Amigo Vandike" }
fire("GROUP_ROSTER_UPDATE")
check("no card while the group loads after login", ns.GroupCard.Count() == 0)
timer()
group = { "Amigo Vandike", "Fetto Vandike" }
fire("GROUP_ROSTER_UPDATE")
check("group card shown", ns.GroupCard.Count() == 1)
fire("GROUP_ROSTER_UPDATE")
check("no second card for the same member", ns.GroupCard.Count() == 1)
group = {}
fire("GROUP_ROSTER_UPDATE")
SlashCmdList.ICU("card")
SlashCmdList.ICU("test interestAlly")
menus.MENU_UNIT_PARTY(nil, stub("root"), { unit = "party1" })

print = _G.io.write
io.write("smoke ok\n")
