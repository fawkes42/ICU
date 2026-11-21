T("Readable turns secrets into nil", function(ns)
  local SECRET = {}
  issecretvalue = function(v) return v == SECRET end
  eq(ns.Readable(SECRET), nil)
  eq(ns.Readable("x"), "x")
  eq(ns.Readable(nil), nil)
  issecretvalue = nil
  eq(ns.Readable(SECRET), SECRET)
end)
