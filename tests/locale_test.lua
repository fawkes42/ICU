local function sourceFiles()
  local files = {}
  local pipe = io.popen("find Core Detect Features UI Logic -name '*.lua'")
  for line in pipe:lines() do files[#files + 1] = line end
  pipe:close()
  return files
end

local function usedKeys()
  local keys = {}
  for _, path in ipairs(sourceFiles()) do
    local source = io.open(path):read("*a")
    for key in source:gmatch('L%["(.-)"%]') do keys[key] = path end
    for key in source:gmatch("L%['(.-)'%]") do keys[key] = path end
    for key in source:gmatch('AddPage%("[^"]+",%s*"(.-)"') do keys[key] = path end
  end
  return keys
end

local function specifiers(text)
  local found = {}
  for spec in text:gmatch("%%[sd]") do found[#found + 1] = spec end
  return table.concat(found)
end

T("L falls back to English", function(ns)
  ns.Locale.Set("enUS")
  eq(ns.L["Enemies (%d)"], "Enemies (%d)")
  eq(ns.L["never translated"], "never translated")
end)

T("L translates after Set", function(ns)
  ns.Locale.Set("ptBR")
  eq(ns.L["Enemies (%d)"], "Inimigos (%d)")
  eq(ns.L["never translated"], "never translated")
  ns.Locale.Set("enUS")
end)

T("every L key has a ptBR entry", function(ns)
  local missing = {}
  for key, path in pairs(usedKeys()) do
    if not ns.Locales.ptBR[key] then missing[#missing + 1] = path .. ": " .. key end
  end
  table.sort(missing)
  if #missing > 0 then error("missing ptBR:\n  " .. table.concat(missing, "\n  ")) end
end)

T("every built-in sound label has a ptBR entry", function(ns)
  for _, sound in ipairs(ns.Sounds.BuiltIn) do
    if not ns.Locales.ptBR[sound.label] then error("missing ptBR: " .. sound.label) end
  end
end)

T("every ptBR entry is still used", function(ns)
  local used = usedKeys()
  for _, sound in ipairs(ns.Sounds.BuiltIn) do used[sound.label] = true end
  for _, text in pairs(ns.DB.Defaults.killTexts) do used[text] = true end
  local stale = {}
  for key in pairs(ns.Locales.ptBR) do
    if not used[key] then stale[#stale + 1] = key end
  end
  table.sort(stale)
  if #stale > 0 then error("unused ptBR:\n  " .. table.concat(stale, "\n  ")) end
end)

T("translations keep format specifiers", function(ns)
  for key, text in pairs(ns.Locales.ptBR) do
    if specifiers(key) ~= specifiers(text) then error("specifiers differ: " .. key) end
  end
end)

T("language defaults to enUS", function(ns)
  eq(ns.DB.Prepare(nil).language, "enUS")
end)
