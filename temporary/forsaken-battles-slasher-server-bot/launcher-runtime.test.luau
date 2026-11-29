
local writes=0
local failAt=nil
local function copy(t)local out={};for k,v in pairs(t)do out[k]=v end;return out end
local Methods={}
local mt={}
function mt.__index(self,k)
 if Methods[k]then return Methods[k] end
 if k=="Parent"then return self._parent end
 local value=self._props[k]
 if value~=nil then return value end
 return self:FindFirstChild(k)
end
function mt.__newindex(self,k,v)
 if k=="Parent"then
  if self._parent then local old=self._parent._children;local i=table.find(old,self);if i then table.remove(old,i)end end
  rawset(self,"_parent",v);if v then table.insert(v._children,self)end
 else
  if k=="Source"then writes+=1;if failAt==writes then error("Injected Source write failure")end end
  self._props[k]=v
 end
end
local Instance={}
function Instance.new(class,parent)
 local self=setmetatable({_props={ClassName=class,Name=class},_children={},_attrs={}},mt)
 if parent then self.Parent=parent end
 return self
end
function Methods:IsA(class)
 return self.ClassName==class or class=="LuaSourceContainer"and(self.ClassName=="Script"or self.ClassName=="ModuleScript"or self.ClassName=="LocalScript")or class=="BasePart"and(self.ClassName=="Part"or self.ClassName=="MeshPart")
end
function Methods:FindFirstChild(name,recursive)
 for _,child in ipairs(self._children)do if child.Name==name then return child end end
 if recursive then for _,child in ipairs(self._children)do local found=child:FindFirstChild(name,true);if found then return found end end end
end
function Methods:FindFirstChildOfClass(class)for _,child in ipairs(self._children)do if child:IsA(class)then return child end end end
function Methods:GetChildren()return table.clone(self._children)end
function Methods:GetDescendants()local out={};for _,child in ipairs(self._children)do table.insert(out,child);for _,desc in ipairs(child:GetDescendants())do table.insert(out,desc)end end;return out end
function Methods:SetAttribute(k,v)self._attrs[k]=v end
function Methods:GetAttribute(k)return self._attrs[k]end
function Methods:Clone()
 local object=Instance.new(self.ClassName);object._props=copy(self._props);object._attrs=copy(self._attrs)
 for _,child in ipairs(self._children)do child:Clone().Parent=object end
 return object
end
function Methods:Destroy()self.Parent=nil;self.Destroyed=true;for _,child in ipairs(self:GetChildren())do child:Destroy()end end
function Methods:GetFullName()return (self.Parent and self.Parent:GetFullName().."."or "")..self.Name end
local game,workspace
local function child(parent,name,class)local o=Instance.new(class or "Folder");o.Name=name;o.Parent=parent;return o end
local function fresh()
 writes=0;failAt=nil
 game=Instance.new("DataModel");workspace=child(game,"Workspace","Workspace")
 local rep=child(game,"ReplicatedStorage");local assets=child(rep,"Assets");local survivors=child(assets,"Survivors")
 local modules=child(rep,"Modules");local statuses=child(modules,"StatusEffects");local misc=child(modules,"Misc")
 for _,name in {"Actors","Util","Statuses","Network","Sounds"}do child(modules,name,"ModuleScript")end
 for _,name in {"Maid","Trove"}do child(misc,name,"ModuleScript")end
 child(game,"ServerStorage")
 function game:GetService(name)
  if name=="RunService"then return {IsStudio=function()return true end,IsRunning=function()return false end}end
  if name=="ChangeHistoryService"then return {SetWaypoint=function()end}end
  return self:FindFirstChild(name)
 end
 return survivors,statuses
end

local nativeTypeof=typeof
local function typeof(value)if type(value)=="table"and value._cf then return "CFrame"end;if type(value)=="table"and value._props then return "Instance"end;return nativeTypeof(value)end
local function signal()
 local entries={}
 return {Connect=function(_,callback)
  local object={Active=true};function object:Disconnect()self.Active=false end
  table.insert(entries,{object,callback});return object
 end,Fire=function(_,...)
  for _,entry in table.clone(entries)do if entry[1].Active then entry[2](...)end end
 end,Count=function()local n=0;for _,entry in entries do if entry[1].Active then n+=1 end end;return n end}
end

fresh()
local now=100
local os={clock=function()return now end}
function workspace:GetServerTimeNow()return now end
local vmt={}
local function v(x,y,z)return setmetatable({X=x,Y=y,Z=z},vmt)end
function vmt.__index(a,key)if key=="Magnitude"then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end end
function vmt.__add(a,b)return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
function vmt.__sub(a,b)return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
function vmt.__mul(a,b)return v(a.X*b,a.Y*b,a.Z*b)end
local cfm={}
local function cf(pos)return setmetatable({_cf=true,Position=pos,RightVector=v(1,0,0),UpVector=v(0,1,0),LookVector=v(0,0,-1)},cfm)end
function cfm.__index(a,key)
 if key=="GetComponents"then return function(self)return self.Position.X,self.Position.Y,self.Position.Z,1,0,0,0,1,0,0,0,1 end end
 if key=="Rotation"then local result=cf(v(0,0,0));result.LookVector=a.LookVector;return result end
 if key=="ToObjectSpace"then return function(self,other)return cf(other.Position-self.Position)end end
end
function cfm.__mul(a,b)
 local look=a.LookVector
 local pos=v(-look.Z*b.Position.X-look.X*b.Position.Z,b.Position.Y,look.X*b.Position.X-look.Z*b.Position.Z)
 local result=cf(a.Position+pos);result.LookVector=b.LookVector;return result
end
local Vector3={new=v}
local CFrame={new=function(x,y,z)return cf(type(x)=="table"and x or v(x or 0,y or 0,z or 0))end,lookAt=function(position,target)local result=cf(position);result.LookVector=target-position;return result end}
local RaycastParams={new=function()return {}end};local OverlapParams={new=function()return {}end}
local Enum={RaycastFilterType={Exclude=1},BulkMoveMode={FireCFrameChanged=1}}
function workspace:BulkMoveTo(parts,frames)for i,part in parts do part.CFrame=frames[i];part.Position=frames[i].Position end end
local Color3={new=function()return {}end}
function Methods:AddTag(name)self:SetAttribute("Tag_"..name,true)end
function Methods:IsDescendantOf(parent)local object=self.Parent;while object do if object==parent then return true end;object=object.Parent end;return false end
local cloneBase=Methods.Clone
function Methods:Clone()
 local result=cloneBase(self)
 if self.PrimaryPart then result.PrimaryPart=result:FindFirstChild(self.PrimaryPart.Name,true)end
 return result
end
function Methods:PivotTo(frame)
 self.PivotCalls=(self.PivotCalls or 0)+1
 local delta=frame.Position-self.PrimaryPart.CFrame.Position
 for _,part in self:GetDescendants()do if part:IsA("BasePart")then part.CFrame=CFrame.new(part.CFrame.Position+delta);part.Position=part.CFrame.Position end end
end
local players=child(workspace,"Players");local survivors=child(players,"Survivors");local killers=child(players,"Killers")
local map=child(workspace,"Map");child(map,"Ingame")
local floor=child(map,"Floor","Part");floor.Transparency=0
local blocked=false;local wall=false;local grounded=true
function workspace:Raycast(origin,direction)
 if direction.Y<0 then return grounded and {Position=v(origin.X,0,origin.Z),Normal=v(0,1,0),Instance=floor}or nil end
 return wall and {Instance=floor}or nil
end
function workspace:GetPartBoundsInBox()
 if blocked then local block=child(map,"Block","Part");block.Transparency=0;return {floor,block}end
 return {}
end
local heartbeat=signal()
local RunService={Heartbeat=heartbeat}
local Debris={AddItem=function()end}
local Actors={CurrentActors={},rewards={}}
function Actors:IncrementActorStats(player,data)table.insert(self.rewards,data)end
local Network={events={}}
function Network:FireClientConnection(player,name,kind,...)table.insert(self.events,{name=name,args={...}})end
function Network:FireAllClientConnection(name,kind,...)table.insert(self.events,{name=name,args={...}})end
local Util={}
function Util:CreateSpeedMultiplier(rig,value,name)local number=child(rig,name,"NumberValue");number.Value=value;return number end
function Util:LoadAnimationFromID()return nil end
function Util:RevealPlayerAuraTo()end
function Util:Heal(hum,value)hum.Health=math.min(hum.MaxHealth,hum.Health+value)end
local Statuses={calls={}}
function Statuses:ApplyStatus(rig,name,data)table.insert(self.calls,{rig=rig,name=name,data=data})end
local Sounds={Play=function()end}
local Rules=(function()
local Rules={}
function Rules.ActivityRemaining(last,now)return type(last)=="number"and math.max(0,10-(now-last))or 0 end
function Rules.EffectRadius(config,kind,count)
 local radius=config[kind=="Sentry"and "SentryDamageRadius"or "DispenserHealingRadius"]/2
 if kind=="Sentry"then radius=math.clamp(radius*(1-math.max(0,count-1)*config.SentryRangeReductionPercentage/100),config.SentryMinimumRange,radius)end
 return radius
end
function Rules.SlowLevel(config,builders)return builders>1 and config.SentryStackedSlownessLevel or config.SentrySlownessLevel end
function Rules.Points(kind,value)
 return math.ceil(math.clamp(kind=="Sentry"and value^.5*1.2 or value^.95*.35,0,20))
end
return Rules

end)()
local modules=game.ReplicatedStorage.Modules
modules.Actors=Actors;modules.Network=Network;modules.Util=Util;modules.Statuses=Statuses;modules.Sounds=Sounds
local getter=game.GetService
function game:GetService(name)if name=="RunService"then return RunService elseif name=="Debris"then return Debris end;return getter(self,name)end
local script={Parent={Rules=Rules}}
local function require(value)return value end
local TweenInfo={new=function()return {}end}
Enum.ExplosionType={NoCraters=1}
local TweenService={Create=function(_,object,info,props)return {Play=function()for key,value in props do object[key]=value end end}end}
local serviceGetter=game.GetService
function game:GetService(name)if name=="TweenService"then return TweenService elseif name=="Players"then return {GetPlayers=function()return {}end}end;return serviceGetter(self,name)end
local ss=child(game,"ServerScriptService");local server=child(ss,"Server");local systems=child(server,"Systems");local data=child(systems,"Data")
local tracker=child(data,"CombatStatistics","ModuleScript");function tracker:RecordDamage()end
function Methods:GetPlayingAnimationTracks()return {}end



function RunService:IsStudio()return true end
function RunService:IsRunning()return true end
function RunService:IsServer()return true end
Enum.RunContext={Server=1}
local script=nil
local previous=child(game.ServerScriptService,"FBSlasherTrainingBot","Script")
local controller=child(workspace,"SlasherTrainingController")
local function launch()
local RunService=game:GetService("RunService")
assert(RunService:IsStudio()and RunService:IsRunning()and RunService:IsServer(),"Start Play and use the SERVER Command Bar.")
local ServerScriptService=game:GetService("ServerScriptService")
local previous=ServerScriptService:FindFirstChild("FBSlasherTrainingBot")
if previous then previous:Destroy()end
local controller=workspace:FindFirstChild("SlasherTrainingController")
if controller then controller:Destroy()end
local host=Instance.new("Script")
host.Name="FBSlasherTrainingBot"
host.RunContext=Enum.RunContext.Server
host.Disabled=false
host.Source=[========[
local RunService=game:GetService("RunService")
assert(RunService:IsStudio()and RunService:IsRunning()and RunService:IsServer(),"Start Play and run this in the SERVER Command Bar.")
assert(script and script:IsA("Script"),"Use Spawn-Slasher-Training-Bot.command.luau; this body must execute as a real server Script.")
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local Modules=ReplicatedStorage.Modules
local Actors=require(Modules.Actors)
local Hitboxes=require(Modules.Hitboxes)
local Statuses=require(Modules.Statuses)
local Util=require(Modules.Util)
local Sounds=require(Modules.Sounds)
local Rage=require(Modules.SlasherSupport)
local config=require(ReplicatedStorage.Assets.Killers.Slasher.Config)
local prior=workspace:FindFirstChild("SlasherTrainingController")
if prior then prior:Destroy()end
local controller=Instance.new("Folder")
controller.Name="SlasherTrainingController";controller:SetAttribute("TargetPlayer","");controller:SetAttribute("RagingPace",false);controller:SetAttribute("AlwaysRaging",true);controller.Parent=workspace
local alive,rig,actor,currentHitbox=true,nil,nil,nil
local targetPlayer
local tracks,connections,abilityTimers={},{},{}
local attackGeneration=0
local random=Random.new()
local function cleanup(skipRig,skipController,skipScript)
 if not alive then return end
 alive=false;attackGeneration+=1
 for _,connection in connections do connection:Disconnect()end
 if currentHitbox then currentHitbox:Cancel();currentHitbox=nil end
 if rig then
  if Actors.CurrentActors[rig]==actor then Actors.CurrentActors[rig]=nil end
  Rage.Destroy({Rig=rig})
  Statuses:RemoveStatuses(rig)
  if not skipRig then rig:Destroy()end
 end
 if not skipController and controller.Parent then controller:Destroy()end
 if not skipScript and script.Parent then script:Destroy()end
end
table.insert(connections,controller.Destroying:Connect(function()cleanup(false,true)end))
table.insert(connections,script.Destroying:Connect(function()cleanup(false,false,true)end))
local function registeredActor(character,player)
 local actor=player and Actors.CurrentActors[player]or Actors.CurrentActors[character]
 if actor and actor.Rig==character then return actor end
 for _,candidate in pairs(Actors.CurrentActors)do if candidate.Rig==character then return candidate end end
end
local waitingForActor=false
local function targetRig()
 local name=controller:GetAttribute("TargetPlayer")
 targetPlayer=name and name~=""and Players:FindFirstChild(name)or targetPlayer and targetPlayer.Parent==Players and targetPlayer or Players:GetPlayers()[1]
 local character=targetPlayer and targetPlayer.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not humanoid or humanoid.Health<=0 or not character.PrimaryPart then return nil end
 local targetActor=registeredActor(character,targetPlayer)
 if not targetActor then
  controller:SetAttribute("RegisteredTarget",false)
  if not waitingForActor then warn("[Slasher Test Bot] Waiting for the target's real server actor. Spawn as a survivor; attacks are paused until registration is ready.");waitingForActor=true end
  return nil
 end
 if tostring(targetActor.ActorName or character:GetAttribute("ActorDisplayName")or character.Name):lower():find("guest",1,true)and(type(targetActor.Behavior)~="table"or type(targetActor.Behavior.OnHit)~="function")then
  controller:SetAttribute("RegisteredTarget",false)
  if not waitingForActor then warn("[Slasher Test Bot] Guest's server actor has no OnHit callback; attacks paused.");waitingForActor=true end
  return nil
 end
 if waitingForActor then print("[Slasher Test Bot] Server actor found; target ready.")end
 waitingForActor=false;controller:SetAttribute("RegisteredTarget",true)
 return character
end
local function blocked()
 if actor.AbilitiesDisabled or rig:GetAttribute("AbilitiesDisabled")then return true end
 for _,disabled in actor.AbilityDisablers do if disabled then return true end end
 return false
end
local function hasStatus(name)return Statuses:PlayerHasStatus(rig,name)~=nil end
local function stunned()return rig:GetAttribute("Stunned")or hasStatus("Stunned")end
local function endRage()
 if not actor or not actor.State.isEnraged or controller:GetAttribute("AlwaysRaging")then return end
 actor.State.isEnraged=false;Rage.EndRage(actor)
 if controller:GetAttribute("RagingPace")then controller:SetAttribute("RagingPace",false)end
end
local function setup(target)
 local assets=ServerStorage:FindFirstChild("Assets")
 local rigs=assets and assets:FindFirstChild("Rigs")
 local killers=rigs and rigs:FindFirstChild("Killers")
 local slasher=killers and killers:FindFirstChild("Slasher")
 local template=slasher and slasher:FindFirstChild("Default")
 assert(template and template:IsA("Model"),"Missing ServerStorage.Assets.Rigs.Killers.Slasher.Default")
 rig=template:Clone();rig.Name="Slasher_BlockTest";rig:SetAttribute("GuestBlockTestBot",true);rig:SetAttribute("Team","Killers");rig:SetAttribute("HitboxPriority",1);rig:RemoveTag("Replicating")
 local humanoid=assert(rig:FindFirstChildOfClass("Humanoid"),"Slasher rig has no Humanoid")
 local root=assert(rig:FindFirstChild("HumanoidRootPart")or rig.PrimaryPart,"Slasher rig has no root");rig.PrimaryPart=root
 humanoid.MaxHealth=1000;humanoid.Health=1000;humanoid.WalkSpeed=config.Speed or 9;humanoid.DisplayName="Slasher — Block Test"
 for _,part in rig:GetDescendants()do
  if part:IsA("BasePart")then part.Anchored=false end
  if part:IsA("Script")or part:IsA("LocalScript")then part:Destroy()end
 end
 for _,name in {"SpeedMultipliers","ResistanceMultipliers"}do
  if not rig:FindFirstChild(name)then local folder=Instance.new("Folder");folder.Name=name;folder.Parent=rig end
 end
 local players=workspace:FindFirstChild("Players")or Instance.new("Folder");players.Name="Players";players.Parent=workspace
 local folder=players:FindFirstChild("Killers")or Instance.new("Folder");folder.Name="Killers";folder.Parent=players
 rig.Parent=folder;rig:PivotTo(target.PrimaryPart.CFrame*CFrame.new(0,0,-9));pcall(function()root:SetNetworkOwner(nil)end)
 actor={Rig=rig,Player=rig,Config=config,ActorName="Slasher",ActorType="Killer",ActorSkin="Default",Behavior={},Cache={},State={},Instances={},Meta={},Animations=tracks,AbilityDisablers={}}
 function actor:GetPivot()return rig:GetPivot()end
 function actor:DisableAbilities(source,active,duration)
  local token={};abilityTimers[source]=token;self.AbilityDisablers[source]=active and true or nil
  if active then
   attackGeneration+=1
   if currentHitbox then currentHitbox:Cancel();currentHitbox=nil end
   for _,name in {"Slash","EnragedSlash","Behead"}do if tracks[name]then tracks[name]:Stop(.05)end end
   if source=="Stunned"and rig.Parent then humanoid.WalkSpeed=0;humanoid:MoveTo(root.Position);humanoid.AutoRotate=true end
  end
  if duration then task.delay(duration,function()if alive and abilityTimers[source]==token then self:DisableAbilities(source,not active)end end)end
 end
 Actors.CurrentActors[rig]=actor
 table.insert(connections,rig.Destroying:Connect(function()cleanup(true,false)end));table.insert(connections,humanoid.Died:Connect(function()cleanup()end))
 table.insert(connections,controller:GetAttributeChangedSignal("RagingPace"):Connect(function()
  if not alive then return end
  if controller:GetAttribute("RagingPace")then
   if actor.State.isEnraged then return end
   actor.State.isEnraged=true;Rage.StartRage(actor)
   local generation=rig:GetAttribute("FBRagingSerial")
   task.delay(config.EnragedTime or 15,function()if alive and rig:GetAttribute("FBRagingSerial")==generation then endRage()end end)
  elseif controller:GetAttribute("AlwaysRaging")then controller:SetAttribute("RagingPace",true)
  else endRage()end
 end))
 table.insert(connections,controller:GetAttributeChangedSignal("AlwaysRaging"):Connect(function()
  if not alive then return end
  if controller:GetAttribute("AlwaysRaging")then controller:SetAttribute("RagingPace",true)else endRage()end
 end))
 controller:SetAttribute("RagingPace",true)
 local animator=humanoid:FindFirstChildOfClass("Animator")or Instance.new("Animator",humanoid)
 for _,name in {"Idle","Walk","Slash","EnragedSlash","Behead"}do
  local id=config.Animations[name]
  if type(id)=="string"and id~=""then
   local animation=Instance.new("Animation");animation.AnimationId=id
   local ok,track=pcall(function()return animator:LoadAnimation(animation)end);animation:Destroy()
   if ok then track.Looped=name=="Idle"or name=="Walk";track.Priority=track.Looped and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action;tracks[name]=track end
  end
 end
 local function locomotion(moving)
  local wanted=moving and "Walk"or "Idle"
  for _,name in {"Idle","Walk"}do local track=tracks[name];if track then if name==wanted then if not track.IsPlaying then track:Play(.15)end elseif track.IsPlaying then track:Stop(.15)end end end
 end
 local function trainAttack(character)
  if blocked()or stunned()or hasStatus("Helpless")or not character.PrimaryPart or not registeredActor(character,Players:GetPlayerFromCharacter(character))then return end
  local generation=attackGeneration
  local move=random:NextInteger(1,2)==1 and "Slash"or "Behead"
  local enraged=actor.State.isEnraged==true
  rig:SetAttribute("LastAttack",move);humanoid:MoveTo(root.Position);humanoid.AutoRotate=false;locomotion(false)
  local pos=character.PrimaryPart.Position;local flat=Vector3.new(pos.X,root.Position.Y,pos.Z)
  if(flat-root.Position).Magnitude>.01 then root.CFrame=CFrame.lookAt(root.Position,flat)end
  local animation=enraged and move=="Slash"and "EnragedSlash"or move
  if tracks[animation]then tracks[animation]:Play(.05)end
  if config.Sounds.Swing then Sounds:Play(config.Sounds.Swing,{Parent=root})end
  task.wait(config[move.."Windup"]or(move=="Slash"and .2 or .45))
  if not alive or not rig.Parent or humanoid.Health<=0 then return end
  if generation~=attackGeneration or blocked()or stunned()or hasStatus("Helpless")then humanoid.AutoRotate=true;return end
  local slash=move=="Slash"
  currentHitbox=Hitboxes:CreateHitbox(rig,{
   Size=slash and Vector3.new(4.5,6,7.5)or Vector3.new(8,2,7),CFrameOffset=CFrame.new(0,0,slash and -1.75 or -2),AbilityType=slash and "MainAbility"or "AltAbility1",
   IsProjectile=false,Time=config[move.."Linger"]or .25,Knockback=2,HitMultiple=false,ExecuteOnKill=false,
   HitFilter=function(victim)return registeredActor(victim,Players:GetPlayerFromCharacter(victim))~=nil end,
   Damage=function(victim)
    local hum=victim:FindFirstChildOfClass("Humanoid");if not hum then return 0 end
    local damage=config[(enraged and "Enraged"or "")..move.."Damage"]or config[move.."Damage"]or 20
    return math.min(damage,math.max(0,hum.Health-1))
   end,
   Connections={Hit=function(victim)
    if not alive then return end
    if config.Sounds.Hit then Sounds:Play(config.Sounds.Hit,{Parent=root})end
    Util:CreateSpeedMultiplier(victim,1.5,"SlasherTestHit",slash and 1.25 or .9)
    if not slash then Statuses:ApplyStatus(victim,"Helpless",{Level=1,Duration=8})end
    endRage()
   end}
  })
  task.wait((config[move.."Linger"]or .25)+.1);currentHitbox=nil
  if alive and rig.Parent then humanoid.AutoRotate=true end
 end
 print("[Slasher Test Bot] Ready: M1/Behead 50/50, current Slasher damage, no bleeding or executions. AlwaysRaging is ON. Disable that controller attribute to test rage ending/linger. Delete that controller to stop.")
 local nextAttack=os.clock()+2
 while alive and rig.Parent and humanoid.Health>0 do
  local character=targetRig()
  local multiplier=1
  for _,value in rig.SpeedMultipliers:GetChildren()do if value:IsA("NumberValue")then multiplier*=value.Value end end
  local slow=Statuses:PlayerHasStatus(rig,"Slowness");if slow then multiplier*=math.max(0,1-.1*slow.Level)end
  humanoid.WalkSpeed=stunned()and 0 or(actor.State.isEnraged and config.EnragedSpeed or config.Speed or 9)*multiplier
  if character then
   local distance=(character.PrimaryPart.Position-root.Position).Magnitude
   if distance>4.5 then humanoid:MoveTo(character.PrimaryPart.Position);locomotion(not stunned())
   else humanoid:MoveTo(root.Position);locomotion(false);if os.clock()>=nextAttack and not blocked()and not stunned()and not hasStatus("Helpless")then trainAttack(character);nextAttack=os.clock()+2.5 end end
  else humanoid:MoveTo(root.Position);locomotion(false)end
  task.wait(.1)
 end
end
task.spawn(function()
 local ok,err=xpcall(function()
  local target
  repeat target=targetRig();if not target and alive then task.wait(.25)end until target or not alive
  if alive then setup(target)end
 end,debug.traceback)
 if not ok then warn("[Slasher Test Bot] "..tostring(err))end
 cleanup()
end)
print("[Slasher Test Bot] Server Script started; waiting for a living, registered player character.")
]========]
host.Parent=ServerScriptService
print("[Slasher Test Bot] Launched a real server Script; the bot now uses the game's server actor registry. Delete Workspace.SlasherTrainingController or ServerScriptService.FBSlasherTrainingBot to stop.")

end
launch()
local host=assert(game.ServerScriptService:FindFirstChild("FBSlasherTrainingBot"))
assert(host~=previous and previous.Parent==nil and controller.Parent==nil)
assert(host:IsA("Script")and host.RunContext==Enum.RunContext.Server and host.Disabled==false)
assert(host.Source==[========[
local RunService=game:GetService("RunService")
assert(RunService:IsStudio()and RunService:IsRunning()and RunService:IsServer(),"Start Play and run this in the SERVER Command Bar.")
assert(script and script:IsA("Script"),"Use Spawn-Slasher-Training-Bot.command.luau; this body must execute as a real server Script.")
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local Modules=ReplicatedStorage.Modules
local Actors=require(Modules.Actors)
local Hitboxes=require(Modules.Hitboxes)
local Statuses=require(Modules.Statuses)
local Util=require(Modules.Util)
local Sounds=require(Modules.Sounds)
local Rage=require(Modules.SlasherSupport)
local config=require(ReplicatedStorage.Assets.Killers.Slasher.Config)
local prior=workspace:FindFirstChild("SlasherTrainingController")
if prior then prior:Destroy()end
local controller=Instance.new("Folder")
controller.Name="SlasherTrainingController";controller:SetAttribute("TargetPlayer","");controller:SetAttribute("RagingPace",false);controller:SetAttribute("AlwaysRaging",true);controller.Parent=workspace
local alive,rig,actor,currentHitbox=true,nil,nil,nil
local targetPlayer
local tracks,connections,abilityTimers={},{},{}
local attackGeneration=0
local random=Random.new()
local function cleanup(skipRig,skipController,skipScript)
 if not alive then return end
 alive=false;attackGeneration+=1
 for _,connection in connections do connection:Disconnect()end
 if currentHitbox then currentHitbox:Cancel();currentHitbox=nil end
 if rig then
  if Actors.CurrentActors[rig]==actor then Actors.CurrentActors[rig]=nil end
  Rage.Destroy({Rig=rig})
  Statuses:RemoveStatuses(rig)
  if not skipRig then rig:Destroy()end
 end
 if not skipController and controller.Parent then controller:Destroy()end
 if not skipScript and script.Parent then script:Destroy()end
end
table.insert(connections,controller.Destroying:Connect(function()cleanup(false,true)end))
table.insert(connections,script.Destroying:Connect(function()cleanup(false,false,true)end))
local function registeredActor(character,player)
 local actor=player and Actors.CurrentActors[player]or Actors.CurrentActors[character]
 if actor and actor.Rig==character then return actor end
 for _,candidate in pairs(Actors.CurrentActors)do if candidate.Rig==character then return candidate end end
end
local waitingForActor=false
local function targetRig()
 local name=controller:GetAttribute("TargetPlayer")
 targetPlayer=name and name~=""and Players:FindFirstChild(name)or targetPlayer and targetPlayer.Parent==Players and targetPlayer or Players:GetPlayers()[1]
 local character=targetPlayer and targetPlayer.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not humanoid or humanoid.Health<=0 or not character.PrimaryPart then return nil end
 local targetActor=registeredActor(character,targetPlayer)
 if not targetActor then
  controller:SetAttribute("RegisteredTarget",false)
  if not waitingForActor then warn("[Slasher Test Bot] Waiting for the target's real server actor. Spawn as a survivor; attacks are paused until registration is ready.");waitingForActor=true end
  return nil
 end
 if tostring(targetActor.ActorName or character:GetAttribute("ActorDisplayName")or character.Name):lower():find("guest",1,true)and(type(targetActor.Behavior)~="table"or type(targetActor.Behavior.OnHit)~="function")then
  controller:SetAttribute("RegisteredTarget",false)
  if not waitingForActor then warn("[Slasher Test Bot] Guest's server actor has no OnHit callback; attacks paused.");waitingForActor=true end
  return nil
 end
 if waitingForActor then print("[Slasher Test Bot] Server actor found; target ready.")end
 waitingForActor=false;controller:SetAttribute("RegisteredTarget",true)
 return character
end
local function blocked()
 if actor.AbilitiesDisabled or rig:GetAttribute("AbilitiesDisabled")then return true end
 for _,disabled in actor.AbilityDisablers do if disabled then return true end end
 return false
end
local function hasStatus(name)return Statuses:PlayerHasStatus(rig,name)~=nil end
local function stunned()return rig:GetAttribute("Stunned")or hasStatus("Stunned")end
local function endRage()
 if not actor or not actor.State.isEnraged or controller:GetAttribute("AlwaysRaging")then return end
 actor.State.isEnraged=false;Rage.EndRage(actor)
 if controller:GetAttribute("RagingPace")then controller:SetAttribute("RagingPace",false)end
end
local function setup(target)
 local assets=ServerStorage:FindFirstChild("Assets")
 local rigs=assets and assets:FindFirstChild("Rigs")
 local killers=rigs and rigs:FindFirstChild("Killers")
 local slasher=killers and killers:FindFirstChild("Slasher")
 local template=slasher and slasher:FindFirstChild("Default")
 assert(template and template:IsA("Model"),"Missing ServerStorage.Assets.Rigs.Killers.Slasher.Default")
 rig=template:Clone();rig.Name="Slasher_BlockTest";rig:SetAttribute("GuestBlockTestBot",true);rig:SetAttribute("Team","Killers");rig:SetAttribute("HitboxPriority",1);rig:RemoveTag("Replicating")
 local humanoid=assert(rig:FindFirstChildOfClass("Humanoid"),"Slasher rig has no Humanoid")
 local root=assert(rig:FindFirstChild("HumanoidRootPart")or rig.PrimaryPart,"Slasher rig has no root");rig.PrimaryPart=root
 humanoid.MaxHealth=1000;humanoid.Health=1000;humanoid.WalkSpeed=config.Speed or 9;humanoid.DisplayName="Slasher — Block Test"
 for _,part in rig:GetDescendants()do
  if part:IsA("BasePart")then part.Anchored=false end
  if part:IsA("Script")or part:IsA("LocalScript")then part:Destroy()end
 end
 for _,name in {"SpeedMultipliers","ResistanceMultipliers"}do
  if not rig:FindFirstChild(name)then local folder=Instance.new("Folder");folder.Name=name;folder.Parent=rig end
 end
 local players=workspace:FindFirstChild("Players")or Instance.new("Folder");players.Name="Players";players.Parent=workspace
 local folder=players:FindFirstChild("Killers")or Instance.new("Folder");folder.Name="Killers";folder.Parent=players
 rig.Parent=folder;rig:PivotTo(target.PrimaryPart.CFrame*CFrame.new(0,0,-9));pcall(function()root:SetNetworkOwner(nil)end)
 actor={Rig=rig,Player=rig,Config=config,ActorName="Slasher",ActorType="Killer",ActorSkin="Default",Behavior={},Cache={},State={},Instances={},Meta={},Animations=tracks,AbilityDisablers={}}
 function actor:GetPivot()return rig:GetPivot()end
 function actor:DisableAbilities(source,active,duration)
  local token={};abilityTimers[source]=token;self.AbilityDisablers[source]=active and true or nil
  if active then
   attackGeneration+=1
   if currentHitbox then currentHitbox:Cancel();currentHitbox=nil end
   for _,name in {"Slash","EnragedSlash","Behead"}do if tracks[name]then tracks[name]:Stop(.05)end end
   if source=="Stunned"and rig.Parent then humanoid.WalkSpeed=0;humanoid:MoveTo(root.Position);humanoid.AutoRotate=true end
  end
  if duration then task.delay(duration,function()if alive and abilityTimers[source]==token then self:DisableAbilities(source,not active)end end)end
 end
 Actors.CurrentActors[rig]=actor
 table.insert(connections,rig.Destroying:Connect(function()cleanup(true,false)end));table.insert(connections,humanoid.Died:Connect(function()cleanup()end))
 table.insert(connections,controller:GetAttributeChangedSignal("RagingPace"):Connect(function()
  if not alive then return end
  if controller:GetAttribute("RagingPace")then
   if actor.State.isEnraged then return end
   actor.State.isEnraged=true;Rage.StartRage(actor)
   local generation=rig:GetAttribute("FBRagingSerial")
   task.delay(config.EnragedTime or 15,function()if alive and rig:GetAttribute("FBRagingSerial")==generation then endRage()end end)
  elseif controller:GetAttribute("AlwaysRaging")then controller:SetAttribute("RagingPace",true)
  else endRage()end
 end))
 table.insert(connections,controller:GetAttributeChangedSignal("AlwaysRaging"):Connect(function()
  if not alive then return end
  if controller:GetAttribute("AlwaysRaging")then controller:SetAttribute("RagingPace",true)else endRage()end
 end))
 controller:SetAttribute("RagingPace",true)
 local animator=humanoid:FindFirstChildOfClass("Animator")or Instance.new("Animator",humanoid)
 for _,name in {"Idle","Walk","Slash","EnragedSlash","Behead"}do
  local id=config.Animations[name]
  if type(id)=="string"and id~=""then
   local animation=Instance.new("Animation");animation.AnimationId=id
   local ok,track=pcall(function()return animator:LoadAnimation(animation)end);animation:Destroy()
   if ok then track.Looped=name=="Idle"or name=="Walk";track.Priority=track.Looped and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action;tracks[name]=track end
  end
 end
 local function locomotion(moving)
  local wanted=moving and "Walk"or "Idle"
  for _,name in {"Idle","Walk"}do local track=tracks[name];if track then if name==wanted then if not track.IsPlaying then track:Play(.15)end elseif track.IsPlaying then track:Stop(.15)end end end
 end
 local function trainAttack(character)
  if blocked()or stunned()or hasStatus("Helpless")or not character.PrimaryPart or not registeredActor(character,Players:GetPlayerFromCharacter(character))then return end
  local generation=attackGeneration
  local move=random:NextInteger(1,2)==1 and "Slash"or "Behead"
  local enraged=actor.State.isEnraged==true
  rig:SetAttribute("LastAttack",move);humanoid:MoveTo(root.Position);humanoid.AutoRotate=false;locomotion(false)
  local pos=character.PrimaryPart.Position;local flat=Vector3.new(pos.X,root.Position.Y,pos.Z)
  if(flat-root.Position).Magnitude>.01 then root.CFrame=CFrame.lookAt(root.Position,flat)end
  local animation=enraged and move=="Slash"and "EnragedSlash"or move
  if tracks[animation]then tracks[animation]:Play(.05)end
  if config.Sounds.Swing then Sounds:Play(config.Sounds.Swing,{Parent=root})end
  task.wait(config[move.."Windup"]or(move=="Slash"and .2 or .45))
  if not alive or not rig.Parent or humanoid.Health<=0 then return end
  if generation~=attackGeneration or blocked()or stunned()or hasStatus("Helpless")then humanoid.AutoRotate=true;return end
  local slash=move=="Slash"
  currentHitbox=Hitboxes:CreateHitbox(rig,{
   Size=slash and Vector3.new(4.5,6,7.5)or Vector3.new(8,2,7),CFrameOffset=CFrame.new(0,0,slash and -1.75 or -2),AbilityType=slash and "MainAbility"or "AltAbility1",
   IsProjectile=false,Time=config[move.."Linger"]or .25,Knockback=2,HitMultiple=false,ExecuteOnKill=false,
   HitFilter=function(victim)return registeredActor(victim,Players:GetPlayerFromCharacter(victim))~=nil end,
   Damage=function(victim)
    local hum=victim:FindFirstChildOfClass("Humanoid");if not hum then return 0 end
    local damage=config[(enraged and "Enraged"or "")..move.."Damage"]or config[move.."Damage"]or 20
    return math.min(damage,math.max(0,hum.Health-1))
   end,
   Connections={Hit=function(victim)
    if not alive then return end
    if config.Sounds.Hit then Sounds:Play(config.Sounds.Hit,{Parent=root})end
    Util:CreateSpeedMultiplier(victim,1.5,"SlasherTestHit",slash and 1.25 or .9)
    if not slash then Statuses:ApplyStatus(victim,"Helpless",{Level=1,Duration=8})end
    endRage()
   end}
  })
  task.wait((config[move.."Linger"]or .25)+.1);currentHitbox=nil
  if alive and rig.Parent then humanoid.AutoRotate=true end
 end
 print("[Slasher Test Bot] Ready: M1/Behead 50/50, current Slasher damage, no bleeding or executions. AlwaysRaging is ON. Disable that controller attribute to test rage ending/linger. Delete that controller to stop.")
 local nextAttack=os.clock()+2
 while alive and rig.Parent and humanoid.Health>0 do
  local character=targetRig()
  local multiplier=1
  for _,value in rig.SpeedMultipliers:GetChildren()do if value:IsA("NumberValue")then multiplier*=value.Value end end
  local slow=Statuses:PlayerHasStatus(rig,"Slowness");if slow then multiplier*=math.max(0,1-.1*slow.Level)end
  humanoid.WalkSpeed=stunned()and 0 or(actor.State.isEnraged and config.EnragedSpeed or config.Speed or 9)*multiplier
  if character then
   local distance=(character.PrimaryPart.Position-root.Position).Magnitude
   if distance>4.5 then humanoid:MoveTo(character.PrimaryPart.Position);locomotion(not stunned())
   else humanoid:MoveTo(root.Position);locomotion(false);if os.clock()>=nextAttack and not blocked()and not stunned()and not hasStatus("Helpless")then trainAttack(character);nextAttack=os.clock()+2.5 end end
  else humanoid:MoveTo(root.Position);locomotion(false)end
  task.wait(.1)
 end
end
task.spawn(function()
 local ok,err=xpcall(function()
  local target
  repeat target=targetRig();if not target and alive then task.wait(.25)end until target or not alive
  if alive then setup(target)end
 end,debug.traceback)
 if not ok then warn("[Slasher Test Bot] "..tostring(err))end
 cleanup()
end)
print("[Slasher Test Bot] Server Script started; waiting for a living, registered player character.")
]========])
launch();local nextHost=game.ServerScriptService:FindFirstChild("FBSlasherTrainingBot")
assert(not host.Parent and nextHost~=host)
print("PASS Command Bar launcher with script=nil: real server Script, exact runtime Source, explicit server RunContext, replacing old host/controller")
