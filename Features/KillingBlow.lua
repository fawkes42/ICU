local _, ns = ...
local L = ns.L

local KillingBlow = {}
ns.KillingBlow = KillingBlow

-- Statistics > Total Killing Blows: the only kill count left when the client keeps the
-- PARTY_KILL GUIDs secret (seen in instanced PvP).
local TOTAL_KILLS_CRITERIA = 1487

local streak
local totalKills
local text

local function currentTotalKills()
  local ok, _, _, _, _, _, _, _, _, count = pcall(GetAchievementCriteriaInfoByID, TOTAL_KILLS_CRITERIA, 0)
  return ok and tonumber(ns.Readable(count)) or nil
end

local function inInstancedPvP()
  local inInstance, instanceType = IsInInstance()
  instanceType = ns.Readable(instanceType)
  return ns.Readable(inInstance) and (instanceType == "pvp" or instanceType == "arena")
end

local lastPair

local function showText(message)
  if message == "" then return end
  if not text then
    text = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    text:SetPoint("CENTER", UIParent, "CENTER", 0, 220)
    text:SetTextColor(1, .2, .2)
    local group = text:CreateAnimationGroup()
    local hold = group:CreateAnimation("Alpha")
    hold:SetFromAlpha(1)
    hold:SetToAlpha(1)
    hold:SetDuration(1.5)
    hold:SetOrder(1)
    local fade = group:CreateAnimation("Alpha")
    fade:SetFromAlpha(1)
    fade:SetToAlpha(0)
    fade:SetDuration(.8)
    fade:SetOrder(2)
    group:SetScript("OnFinished", function() text:Hide() end)
    text.fade = group
  end
  text:SetText(message)
  text:SetAlpha(1)
  text:Show()
  text.fade:Stop()
  text.fade:Play()
end

local function streakAnnounce(count)
  ns.Audio.PlayCase(ns.Alerts.KillCase(count))
  if not ns.db.killText then return end
  local texts = {}
  for case, value in pairs(ns.db.killTexts) do texts[case] = L[value] end
  showText(ns.Alerts.KillText(count, texts, ns.db.sameKillText))
end

-- Random mode: one used pair (sound + text) per kill, never the same pair twice in a row.
-- Returns false when no pair is filled in, so the streak mode plays instead.
local function randomAnnounce(count)
  local usable = ns.Alerts.UsablePairs(ns.db.killPool)
  if #usable == 0 then return false end
  local lastPosition
  for position, index in ipairs(usable) do
    if index == lastPair then lastPosition = position end
  end
  lastPair = usable[ns.Alerts.PickRandom(#usable, lastPosition, math.random)]
  local pair = ns.db.killPool[lastPair]
  ns.Audio.Play(pair.sound)
  if ns.db.killText then showText(ns.Alerts.FormatKillText(pair.text, count)) end
  return true
end

-- count is the streak position (the number of kills so far in the streak).
function KillingBlow.Announce(count)
  if ns.db.killMode == "random" and randomAnnounce(count) then return end
  streakAnnounce(count)
end

local function onKill()
  KillingBlow.Announce(streak:Kill(GetTime(), ns.db.timers.streakWindow))
end

local function onPartyKill(killerGUID, victimGUID)
  local killer, victim = ns.Readable(killerGUID), ns.Readable(victimGUID)
  if killer and victim then
    if killer == UnitGUID("player") and type(victim) == "string" and victim:find("^Player%-") then
      onKill()
    end
    totalKills = currentTotalKills() or totalKills
    return
  end
  local before = totalKills
  totalKills = currentTotalKills() or totalKills
  if inInstancedPvP() and before and totalKills and totalKills > before then
    onKill()
  end
end

ns.On("ICU_READY", function()
  streak = ns.Alerts.NewStreak()
  totalKills = currentTotalKills()
end)

ns.On("PARTY_KILL", onPartyKill)
