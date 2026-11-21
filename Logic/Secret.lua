local _, ns = ...

-- The Forever client can hand out opaque "secret" values that cannot be compared,
-- concatenated or used as table keys; treat them as unknown.
function ns.Readable(value)
  if value == nil then return nil end
  if issecretvalue and issecretvalue(value) then return nil end
  return value
end
