assert(not game:GetService("RunService"):IsRunning(),"Stop Play before applying killer HP.")
local TARGET=150
local planned={}
local seen={}
local function plan(object,after)
 if seen[object]then return end
 seen[object]=true
 if object.Source~=after then table.insert(planned,{object=object,before=object.Source,after=after})end
end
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
local configCount=0
local function addConfig(folder)
 local config=folder:FindFirstChild("Config")
 if config and config:IsA("ModuleScript")then
  configCount+=1;plan(config,configSource(config.Source))
 end
end
for _,storage in {game:GetService("ReplicatedStorage"),game:GetService("ServerStorage")}do
 local assets=storage:FindFirstChild("Assets")
 local killers=assets and assets:FindFirstChild("Killers")
 if killers then for _,folder in killers:GetChildren()do addConfig(folder)end end
 local skins=assets and assets:FindFirstChild("Skins")
 local killerSkins=skins and skins:FindFirstChild("Killers")
 if killerSkins then for _,actorFolder in killerSkins:GetChildren()do for _,skin in actorFolder:GetChildren()do addConfig(skin)end end end
end
assert(configCount>0,"No killer Configs found. Nothing changed.")
local actors=game:GetService("ReplicatedStorage"):FindFirstChild("Modules")
actors=actors and actors:FindFirstChild("Actors")
assert(actors and actors:IsA("ModuleScript"),"Missing Actors module. Nothing changed.")
local before="local Humanoid2 = v36.Rig.Humanoid"
local after=before..'\n        if v36.ActorType == "Killer" then v36.Config.Health = 150 end'
local source=actors.Source
if not source:find(after,1,true)then
 local first,last=source:find(before,1,true)
 assert(first and not source:find(before,last+1,true),"Unsupported Actors health setup. Nothing changed; send its current Source.")
 source=source:sub(1,first-1)..after..source:sub(last+1)
end
plan(actors,source)
if #planned==0 then print("All playable killers already use 150 HP. Survivor HP is unchanged.");return end
local backup=Instance.new("Folder");backup.Name="Killer150HPBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game:GetService("ServerStorage")
local ok,err=pcall(function()for _,change in planned do change.object.Source=change.after end end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 error("HP update failed; previous Sources restored: "..tostring(err))
end
print("Playable killers set to 150 HP. Survivor and NPC/training-bot HP unchanged. Save and restart Play. Backup: "..backup:GetFullName())
