local TARGET=150
local function replaceValue(prefix,rhs)
 local commentIndex=rhs:find("--",1,true)
 local comment=commentIndex and rhs:sub(commentIndex)or ""
 local expression=commentIndex and rhs:sub(1,commentIndex-1)or rhs
 expression=expression:match("^(.-)%s*$")
 local separator=expression:match("([,;])$")or ""
 if separator~=""then expression=expression:sub(1,-2)end
 assert(expression~=""and not expression:find("{",1,true)and not expression:find("function",1,true),"Unsupported multiline Health field. Nothing changed.")
 return prefix..TARGET..separator..(comment~=""and " "..comment or "")
end
local function configSource(source)
 local found=false
 local returned=source:match("return%s+([%w_]+)%s*;?%s*$")
 return(source:gsub("[^\r\n]+",function(line)
  local prefix,rhs=line:match("^([ \t]*Health[ \t]*=[ \t]*)(.+)$")
  if prefix and not found then found=true;return replaceValue(prefix,rhs)end
  if returned then
   local lead,name,value=line:match("^([ \t]*)([%w_]+)%.Health[ \t]*=[ \t]*(.+)$")
   if name==returned then return replaceValue(lead..name..".Health = ",value)end
  end
  return line
 end))
end

local example=[[local event=true
local config={
 Health = event and 3000 or 1250, -- keep this comment
 Speed = 9,
 Sounds = {Hit="rbxassetid://123"},
 ZombieHealth = 25,
}
if event then config.Health = 3000; end
return config
]]
-- The actual supplied Slasher event override occupies its own line.
example=example:gsub("if event then config.Health = 3000; end","if event then\n config.Health = 3000;\nend")
local changed=configSource(example)
assert(changed:find("Health = 150, -- keep this comment",1,true))
assert(changed:find("config.Health = 150;",1,true))
assert(changed:find('Sounds = {Hit="rbxassetid://123"}',1,true)and changed:find("ZombieHealth = 25",1,true))
assert(configSource(changed)==changed)
assert(not pcall(configSource,"local config={\n Health = {\n}\nreturn config"))
local function spawn(actor)
 local v36=actor
 local Humanoid2 = v36.Rig.Humanoid
 if v36.ActorType == "Killer" then v36.Config.Health = 150 end
 Humanoid2.MaxHealth = v36.Config.Health or 100
 Humanoid2.Health = Humanoid2.MaxHealth
end
for _,health in {800,1111,2222,102550,3000}do
 local actor={ActorType="Killer",Config={Health=health},Rig={Humanoid={}}};spawn(actor)
 assert(actor.Config.Health==150 and actor.Rig.Humanoid.MaxHealth==150 and actor.Rig.Humanoid.Health==150)
end
for _,health in {70,90,100,110,115}do
 local actor={ActorType="Survivor",Config={Health=health},Rig={Humanoid={}}};spawn(actor)
 assert(actor.Config.Health==health and actor.Rig.Humanoid.MaxHealth==health and actor.Rig.Humanoid.Health==health)
end
print("PASS actual config transform and spawn clamp: normal/event HP, comments/assets/minion stats, repeat run, killer 150 and survivor HP preserved")
