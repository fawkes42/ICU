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

local function showText(count)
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
  local texts = {}
  for case, value in pairs(ns.db.killTexts) do texts[case] = L[value] end
  text:SetText(ns.Alerts.KillText(count, texts, ns.db.sameKillText))
  text:SetAlpha(1)
  text:Show()
  text.fade:Stop()
  text.fade:Play()
end

-- count is the streak position; it picks the sound and the text (6 and up share one).
function KillingBlow.Announce(count)
  ns.Audio.PlayCase(ns.Alerts.KillCase(count))
  if ns.db.killText then showText(count) end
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
