local _, ns = ...

local Locale = {}
ns.Locale = Locale
ns.Locales = ns.Locales or {}

local current

-- Keys are the English texts; a missing translation shows the English one.
ns.L = setmetatable({}, {
  __index = function(_, text)
    return current and current[text] or text
  end,
})

function Locale.Set(language)
  current = ns.Locales[language]
end
