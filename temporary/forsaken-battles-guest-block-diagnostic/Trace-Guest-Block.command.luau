local RunService=game:GetService("RunService")
assert(RunService:IsStudio()and RunService:IsRunning()and RunService:IsServer(),"Start Play, spawn as Guest, and run in the SERVER Command Bar.")
local Players=game:GetService("Players")
local Modules=game:GetService("ReplicatedStorage").Modules
local Actors=require(Modules.Actors)
local Hitboxes=require(Modules.Hitboxes)
local old=workspace:FindFirstChild("GuestBlockDiagnostic")
if old then old:Destroy()end
local owner=Instance.new("Folder");owner.Name="GuestBlockDiagnostic";owner.Parent=workspace
local active=true
local restorers={}
local wrappedBehaviors={}
local function name(object)return object and tostring(object)or "nil"end
local function source(callback)return type(callback)=="function"and debug.info(callback,"s")or "missing"end
local function actorFor(rig)
 for _,actor in pairs(Actors.CurrentActors)do if actor.Rig==rig then return actor end end
end
local function isGuest(rig)
 return rig and(tostring(rig:GetAttribute("ActorDisplayName")or rig.Name):lower():find("guest",1,true)~=nil)
end
local function snapshot(rig,actor)
 local hum=rig and rig:FindFirstChildOfClass("Humanoid")
 local remaining=rig and rig:GetAttribute("GuestReworkParryUntil")
 return string.format("health=%s blocking=%s blocked=%s lock=%s parryRemaining=%.3f",tostring(hum and hum.Health),tostring(actor and actor.Blocking),tostring(actor and actor.Blocked),tostring(actor and actor.AbilityDisablers and actor.AbilityDisablers.GuestReworkBlock),type(remaining)=="number"and math.max(0,remaining-workspace:GetServerTimeNow())or 0)
end
local function attach(actor)
 local behavior=actor and actor.Behavior
 if not behavior or wrappedBehaviors[behavior]or type(behavior.OnHit)~="function"then return end
 local original=behavior.OnHit
 local wrapper
 wrapper=function(self,victim,hit,damage,...)
  if active then print("[Guest block trace] OnHit BEFORE",name(victim.Rig),"ability="..tostring(hit and hit.AbilityType),"projectile="..tostring(hit and hit.IsProjectile),snapshot(victim.Rig,victim))end
  local results=table.pack(original(self,victim,hit,damage,...))
  if active then print("[Guest block trace] OnHit AFTER","result="..tostring(results[1]),snapshot(victim.Rig,victim))end
  return table.unpack(results,1,results.n)
 end
 wrappedBehaviors[behavior]=true;behavior.OnHit=wrapper
 table.insert(restorers,function()if behavior.OnHit==wrapper then behavior.OnHit=original end end)
 print("[Guest block trace] Watching",name(actor.Rig),"OnHit source="..source(original))
end
local count=0
for _,actor in pairs(Actors.CurrentActors)do count+=1;if isGuest(actor.Rig)then attach(actor)end end
print("[Guest block trace] Registry count="..count,"Hitboxes source="..source(Hitboxes.CreateHitbox))
for _,player in Players:GetPlayers()do
 local rig=player.Character
 if isGuest(rig)then local actor=actorFor(rig);print("[Guest block trace] Player",player.Name,"registered="..tostring(actor~=nil),snapshot(rig,actor))end
end
local originalCreate=Hitboxes.CreateHitbox
local wrappedCreate
wrappedCreate=function(self,creator,params,...)
 if not active then return originalCreate(self,creator,params,...)end
 local copy=table.clone(params or {})
 local callbacks=table.clone(copy.Connections or {})
 local oldAbsolute=callbacks.HitAbsolute
 callbacks.HitAbsolute=function(victim,...)
  if isGuest(victim)then
   local actor=actorFor(victim);attach(actor)
   print("[Guest block trace] CONTACT","creator="..name(creator),"ability="..tostring(copy.AbilityType),"projectile="..tostring(copy.IsProjectile),"registered="..tostring(actor~=nil),snapshot(victim,actor))
   task.defer(function()if active then print("[Guest block trace] SETTLED",snapshot(victim,actor))end end)
  end
  if oldAbsolute then return oldAbsolute(victim,...)end
 end
 copy.Connections=callbacks
 local state=originalCreate(self,creator,copy,...)
 local rig=typeof(creator)=="Instance"and(creator:IsA("Model")and creator or creator:IsA("Player")and creator.Character)
 if rig and rig:GetAttribute("GuestBlockTestBot")then print("[Guest block trace] BOT PACKET","move="..tostring(rig:GetAttribute("LastAttack")),"ability="..tostring(state and state.AbilityType),"projectile="..tostring(state and state.IsProjectile))end
 return state
end
Hitboxes.CreateHitbox=wrappedCreate
table.insert(restorers,function()if Hitboxes.CreateHitbox==wrappedCreate then Hitboxes.CreateHitbox=originalCreate end end)
local function cleanup()
 if not active then return end
 active=false
 for _,restore in restorers do restore()end
 print("[Guest block trace] Removed; original callbacks restored.")
end
owner.Destroying:Connect(cleanup)
task.delay(45,function()if active then cleanup();owner:Destroy()end end)
print("[Guest block trace] Active for 45s. Block one M1 and one Behead, then copy the lines starting [Guest block trace]. Delete Workspace.GuestBlockDiagnostic to stop early.")
