local _, ns = ...

local Names = {}
ns.Names = Names

-- Forever characters have a first name and a surname, and the client hands the surname
-- where other clients hand the realm ("Fetto-Vandike"). The display key is "Fetto Vandike".
function Names.Key(name, second)
  if type(name) ~= "string" or name == "" then return nil end
  if not second or second == "" then
    local first, rest = name:match("^([^%-]+)%-(.+)$")
    if first then name, second = first, rest end
  end
  if second and second ~= "" then
    return name .. " " .. second
  end
  return name
end

function Names.Fold(key)
  return (key:lower())
end

-- "/targetexact Fetto-Vandike" finds nobody on Forever. Each fallback line only runs while
-- nothing is targeted, so a later line never replaces a player already found.
function Names.TargetMacro(key)
  local first, second = key:match("^(%S+)%s+(.+)$")
  if not first then
    return "/targetexact " .. key
  end
  return table.concat({
    "/cleartarget",
    "/targetexact " .. key,
    "/targetexact [noexists] " .. first .. "-" .. second,
    "/targetexact [noexists] " .. first,
    "/target [noexists] " .. key,
  }, "\n")
end
