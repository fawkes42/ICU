local _, ns = ...

local People = {}
ns.People = People

People.MAX_REASON = 100

local function id(key)
  return ns.Names.Fold(key)
end

-- A "|" would start a color or link code when the reason is shown, so it is doubled.
function People.CleanReason(text)
  if type(text) ~= "string" then return nil end
  text = text:match("^%s*(.-)%s*$")
  if text == "" then return nil end
  return (text:sub(1, People.MAX_REASON):gsub("|", "||"))
end

function People.Player(lists, key)
  return key and lists.players[id(key)] or nil
end

function People.Guild(lists, name)
  return name and lists.guilds[id(name)] or nil
end

function People.SetPlayer(lists, key, list, reason)
  lists.players[id(key)] = { name = key, list = list, reason = People.CleanReason(reason) }
end

-- Adds to a list without touching someone already on it (and their reason); true when it changed.
function People.AddPlayer(lists, key, list)
  local record = People.Player(lists, key)
  if record and record.list == list then return false end
  People.SetPlayer(lists, key, list)
  return true
end

function People.SetGuild(lists, name, reason)
  lists.guilds[id(name)] = { name = name, reason = People.CleanReason(reason) }
end

function People.SetReason(lists, kind, key, reason)
  local record = kind == "guild" and People.Guild(lists, key) or People.Player(lists, key)
  if record then record.reason = People.CleanReason(reason) end
end

function People.RemovePlayer(lists, key)
  lists.players[id(key)] = nil
end

function People.RemoveGuild(lists, name)
  lists.guilds[id(name)] = nil
end

-- What the player is on the lists. A guild only counts for enemies.
function People.Mark(lists, key, guild, ally)
  local record = People.Player(lists, key)
  if record then
    if record.list == "interest" then return "interest", record end
    return "player", record
  end
  if not ally then
    local guildRecord = People.Guild(lists, guild)
    if guildRecord then return "guild", guildRecord end
  end
  return nil
end
