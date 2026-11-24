local _, ns = ...

local DB = {}
ns.DB = DB

local VERSION = 3

local function quiet()
  return { sound = false, list = false, targeting = false, interestSound = false, interestList = false }
end

DB.Defaults = {
  timers = {
    fadeAfter = 10,
    removeAfter = 60,
    stealthFadeAfter = 30,
    appearInterval = 300,
    targetingInterval = 30,
    streakWindow = 10,
  },
  language = "enUS",
  listScale = 100,
  listWidth = 260,
  listLocked = false,
  interestListSeparate = false,
  interestListWidth = 260,
  interestListLocked = false,
  groupCard = true,
  sameKillText = false,
  killMode = "streak",
  killPairs = 1,
  killPool = {
    { sound = "none", text = "" },
    { sound = "none", text = "" },
    { sound = "none", text = "" },
    { sound = "none", text = "" },
    { sound = "none", text = "" },
    { sound = "none", text = "" },
    { sound = "none", text = "" },
    { sound = "none", text = "" },
  },
  killTexts = {
    kill1 = "Killing Blow!",
    kill2 = "Double Kill!",
    kill3 = "Triple Kill!",
    kill4 = "Quad Kill!",
    kill5 = "Penta Kill!",
    killMulti = "Multi Kill! x{n}",
  },
  maxRows = 8,
  channel = "Master",
  killText = true,
  places = {
    world = { sound = true, list = true, targeting = true, interestSound = true, interestList = true },
    city = quiet(),
    sanctuary = quiet(),
    instance = quiet(),
    battleground = { sound = false, list = true, targeting = true, interestSound = false, interestList = true },
  },
  sounds = {
    grey = "none",
    green = "game:ping",
    yellow = "game:tell",
    orange = "game:readycheck",
    red = "game:raidwarning",
    blacklistPlayer = "game:alarm",
    blacklistGuild = "game:alarm",
    blacklistAlly = "game:alarm",
    interestAlly = "game:toast",
    interestEnemy = "game:tell",
    targeting = "game:invite",
    stealth = "game:toast",
    kill1 = "game:raidwarning",
    kill2 = "game:raidwarning",
    kill3 = "game:raidwarning",
    kill4 = "game:raidwarning",
    kill5 = "game:raidwarning",
    killMulti = "game:raidwarning",
  },
  lists = { players = {}, guilds = {} },
  mySounds = {},
}

local function copy(value)
  if type(value) ~= "table" then return value end
  local out = {}
  for k, v in pairs(value) do out[k] = copy(v) end
  return out
end

local function fill(target, defaults)
  for key, default in pairs(defaults) do
    if target[key] == nil then
      target[key] = copy(default)
    elseif type(target[key]) == "table" and type(default) == "table" then
      fill(target[key], default)
    end
  end
end

-- Up to v2 a list entry was just the display name.
local function migrateLists(lists)
  for id, entry in pairs(lists.players) do
    if type(entry) == "string" then lists.players[id] = { name = entry, list = "blacklist" } end
  end
  for id, entry in pairs(lists.guilds) do
    if type(entry) == "string" then lists.guilds[id] = { name = entry } end
  end
end

function DB.Prepare(saved)
  local db = type(saved) == "table" and saved or {}
  fill(db, DB.Defaults)
  migrateLists(db.lists)
  db.version = VERSION
  return db
end
