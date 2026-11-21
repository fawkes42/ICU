local palette = {
  trivial = { r = .5, g = .5, b = .5 },
  standard = { r = .25, g = .75, b = .25 },
  difficult = { r = 1, g = 1, b = 0 },
  verydifficult = { r = 1, g = .5, b = .25 },
  impossible = { r = 1, g = .1, b = .1 },
}

T("Category", function(ns)
  eq(ns.Difficulty.Category(-1, nil, palette), "red")
  eq(ns.Difficulty.Category(nil, palette.standard, palette), "red")
  eq(ns.Difficulty.Category(30, palette.verydifficult, palette), "orange")
  eq(ns.Difficulty.Category(30, { r = .25, g = .75, b = .25 }, palette), "green")
  eq(ns.Difficulty.Category(30, { r = .5, g = .5, b = .5 }, palette), "grey")
  eq(ns.Difficulty.Category(30, { r = 0, g = 0, b = 1 }, palette), "yellow")
end)

T("Rank", function(ns)
  eq(ns.Difficulty.Rank("red"), 5)
  eq(ns.Difficulty.Rank("orange"), 4)
  eq(ns.Difficulty.Rank("grey"), 1)
  eq(ns.Difficulty.Rank(nil), 0)
end)
