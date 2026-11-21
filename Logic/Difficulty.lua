local _, ns = ...

local Difficulty = {}
ns.Difficulty = Difficulty

local CATEGORY_OF = {
  trivial = "grey",
  standard = "green",
  difficult = "yellow",
  verydifficult = "orange",
  impossible = "red",
}

local RANK = { red = 5, orange = 4, yellow = 3, green = 2, grey = 1 }

local function sameColor(a, b)
  return math.abs(a.r - b.r) < 0.01 and math.abs(a.g - b.g) < 0.01 and math.abs(a.b - b.b) < 0.01
end

-- color and palette come from the client (GetQuestDifficultyColor, QuestDifficultyColors),
-- so the categories always match the colors the game itself shows.
function Difficulty.Category(level, color, palette)
  if level == nil or level == -1 then return "red" end
  if color and palette then
    for paletteKey, category in pairs(CATEGORY_OF) do
      if palette[paletteKey] == color then return category end
    end
    for paletteKey, category in pairs(CATEGORY_OF) do
      local candidate = palette[paletteKey]
      if candidate and sameColor(candidate, color) then return category end
    end
  end
  return "yellow"
end

function Difficulty.Rank(category)
  return RANK[category] or 0
end
