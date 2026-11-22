local _, ns = ...

local DB = {}
ns.DB = DB

local VERSION = 2

local function quiet()
  return { sound = false, list = false, targeting = false }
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
    world = { sound = true, list = true, targeting = true },
    city = quiet(),
    sanctuary = quiet(),
    instance = quiet(),
    battleground = { sound = false, list = true, targeting = true },
  },
  sounds = {
    grey = "none",
    green = "game:ping",
    yellow = "game:tell",
    orange = "game:readycheck",
    red = "game:raidwarning",
    blacklistPlayer = "game:bosswhisper",
    blacklistGuild = "game:alarm",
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

function DB.Prepare(saved)
  local db = type(saved) == "table" and saved or {}
  fill(db, DB.Defaults)
  db.version = VERSION
  return db
end
