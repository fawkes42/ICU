local _, ns = ...

local Audio = {}
ns.Audio = Audio

function Audio.Play(choice)
  local spec = ns.Sounds.Resolve(choice, ns.db.mySounds, ns.Sounds.Available)
  if not spec then return false end
  local willPlay
  if spec.kit then
    willPlay = PlaySound(spec.kit, ns.db.channel)
  else
    willPlay = PlaySoundFile(spec.file, ns.db.channel)
  end
  return ns.Readable(willPlay) and true or false
end

function Audio.PlayCase(case)
  return Audio.Play(ns.db.sounds[case])
end
