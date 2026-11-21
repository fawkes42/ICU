-- Runs the tests of the Logic/ files outside the game: lua5.1 tests/run.lua (from the repo root).
local ns = {}

local function list(pattern)
  local files = {}
  local pipe = io.popen("ls " .. pattern .. " 2>/dev/null")
  for line in pipe:lines() do files[#files + 1] = line end
  pipe:close()
  return files
end

for _, path in ipairs(list("Logic/*.lua Locales/*.lua")) do
  assert(loadfile(path))("ICU", ns)
end

local passed, failed = 0, 0

function T(name, fn)
  local ok, err = pcall(fn, ns)
  if ok then
    passed = passed + 1
  else
    failed = failed + 1
    print("FAIL " .. name .. ": " .. tostring(err))
  end
end

function eq(actual, expected)
  if actual ~= expected then
    error(("expected %s, got %s"):format(tostring(expected), tostring(actual)), 2)
  end
end

for _, path in ipairs(list("tests/*_test.lua")) do
  dofile(path)
end

print(passed .. " passed, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
