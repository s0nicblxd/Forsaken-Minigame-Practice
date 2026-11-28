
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



local originalNew=Instance.new
function Instance.new(class,parent)local object=originalNew(class,parent);object.Destroying=signal();return object end
local queue={};local task={delay=function(delay,callback)table.insert(queue,{delay=delay,callback=callback})end,spawn=function(callback)local co=coroutine.create(callback);assert(coroutine.resume(co));return co end}
RunService.RenderStepped=signal()

local modules=game.ReplicatedStorage.Modules;modules.Util=Util;modules.Sounds=Sounds;modules.Statuses=Statuses
local hits={};modules.Hitboxes={CreateHitbox=function(_,player,config)table.insert(hits,config)end}
Enum.PartType={Ball=1,Cylinder=2};Enum.Material={Neon=1,Slate=2}
Color3.fromRGB=function()return {}end
CFrame.Angles=function()return CFrame.new()end
function Methods:GetPivot()return self.PrimaryPart.CFrame end
local healCo
function task.spawn(callback)healCo=coroutine.create(callback);assert(coroutine.resume(healCo));return healCo end
function RunService.Heartbeat:Wait()return coroutine.yield()end
local Support=(function()
local Modules=game.ReplicatedStorage.Modules
local Util=require(Modules.Util)
local Sounds=require(Modules.Sounds)
local Statuses=require(Modules.Statuses)
local Hitboxes=require(Modules.Hitboxes)
local RunService=game:GetService("RunService")
local Support={}
function Support.Alive(actor)
 local rig=actor and actor.Rig
 local hum=rig and rig:FindFirstChildOfClass("Humanoid")
 return rig and rig.Parent and hum and hum.Health>0
end
function Support.Sound(actor,key,options)
 if not Support.Alive(actor)then return end
 local id=actor.Config.Sounds and actor.Config.Sounds[key]
 if not id then return end
 options=options or {};options.Parent=options.Parent or actor.Rig.PrimaryPart
 local ok,result=pcall(Sounds.Play,Sounds,id,options)
 return ok and result or nil
end
function Support.HealBudget(health,maximum,percent,minimum)
 local missing=math.max(0,maximum-health)
 return math.min(missing,math.max(missing*math.max(0,percent)/100,math.max(0,minimum)))
end
function Support.GhostHeal(actor)
 if not Support.Alive(actor)then return end
 local rig=actor.Rig;local hum=rig:FindFirstChildOfClass("Humanoid");local config=actor.Config
 local budget=Support.HealBudget(hum.Health,hum.MaxHealth,config.GhostburgerHealingPercent or 25,config.GhostburgerHealingMinimum or 6)
 if budget<=0 then return end
 local duration=config.GhostburgerHealingDuration or 7
 if duration<=0 then Util:Heal(hum,budget,actor.Player);return end
 task.spawn(function()
  local elapsed=0
  while elapsed<duration do
   local dt=RunService.Heartbeat:Wait()
   if not Support.Alive(actor)or hum.Parent~=rig or hum.Health>=hum.MaxHealth then return end
   local step=math.min(dt,duration-elapsed);elapsed+=step
   Util:Heal(hum,math.min(budget*step/duration,hum.MaxHealth-hum.Health),actor.Player)
  end
 end)
end
function Support.SlateApplied(actor,effect)
 if not effect then actor:SetCooldownOf("SlateskinPotion",actor.Config.SlateskinPotionCooldown);return end
 effect.NoobActor=actor
 effect.NoobLoopSound=Support.Sound(actor,"SlateskinActiveLoop",{Looped=true})
 local rig=actor.Rig
 effect.NoobPriorFootstep=rig:GetAttribute("FootstepOverride")
 rig:SetAttribute("FootstepOverride","SlateskinFootsteps")
end
function Support.Shockwave(actor)
 if not Support.Alive(actor)or not actor.Rig.PrimaryPart then return end
 local root=actor.Rig.PrimaryPart;local origin=root.Position;local config=actor.Config
 Hitboxes:CreateHitbox(actor.Player,{Damage=0,Time=.1,HitMultiple=true,Team="Killers",PredictVelocity=false,Size=Vector3.new(1,1,1)*(config.SlateskinShatterSize or 14),Shape=Enum.PartType.Ball,Knockback=function(target)
  local delta=(target:GetPivot().Position-origin)*Vector3.new(1,0,1)
  return(delta.Magnitude>.1 and delta.Unit or root.CFrame.LookVector)*(config.SlateskinShatterKnockback or 6)
 end})
 local ring=Instance.new("Part");ring.Name="NoobSlateskinShockwave";ring.Shape=Enum.PartType.Cylinder
 ring.Size=Vector3.new(.12,.2,.2);ring.CFrame=CFrame.new(origin)*CFrame.Angles(0,0,math.pi/2)
 ring.Anchored=true;ring.CanCollide=false;ring.CanTouch=false;ring.CanQuery=false;ring.Material=Enum.Material.Neon;ring.Color=Color3.fromRGB(160,185,220);ring.Transparency=.55;ring.Parent=workspace:FindFirstChild("Map")or workspace
 local size=config.SlateskinShatterSize or 14
 game:GetService("TweenService"):Create(ring,TweenInfo.new(.35),{Size=Vector3.new(.12,size,size),Transparency=1}):Play()
 game:GetService("Debris"):AddItem(ring,.4)
 for i=1,8 do
  local angle=i*math.pi/4
  local shard=Instance.new("Part");shard.Name="NoobSlateShard";shard.Size=Vector3.new(.3,.35,.3)
  shard.Anchored=true;shard.CanCollide=false;shard.CanTouch=false;shard.CanQuery=false;shard.Material=Enum.Material.Slate;shard.Color=Color3.fromRGB(99,95,98)
  shard.CFrame=CFrame.new(origin+Vector3.new(math.cos(angle),0,math.sin(angle)));shard.Parent=ring.Parent
  game:GetService("TweenService"):Create(shard,TweenInfo.new(.35),{CFrame=shard.CFrame*CFrame.new(math.cos(angle)*2,-1,math.sin(angle)*2),Transparency=1}):Play()
  game:GetService("Debris"):AddItem(shard,.4)
 end
end
function Support.CancelSlate(actor)
 local effect=actor.SlateskinEffect
 if not effect then return end
 local active=not effect.Cancelled
 effect.NoobManualCancelled=true;actor.SlateskinEffect=nil
 Statuses:RemoveStatus(actor.Player,"Slateskin")
 actor:SetCooldownOf("SlateskinPotion",actor.Config.SlateskinPotionCooldown)
 if active and Support.Alive(actor)then
  Statuses:ApplyStatus(actor.Player,"Speed",{Level=1,Duration=actor.Config.SlateskinCancelSpeedDuration or 2.5})
  Support.Sound(actor,"SlateskinManualCancel");Support.Shockwave(actor)
 end
end
function Support.NaturalSlate(actor,effect)
 return effect and Support.Alive(actor)and not effect.NoobManualCancelled and not effect.NoobBroken and(not effect.Cancelled or effect.NoobEndedNaturally)
end
function Support.PriorityOn(effect)
 if effect.NoobPriorityActive then return end
 local rig=effect.Character
 effect.NoobPriorityBefore=rig:GetAttribute("HitboxPriority")
 effect.NoobPriorityApplied=(tonumber(effect.NoobPriorityBefore)or 1)+1
 effect.NoobPriorityActive=true;rig:SetAttribute("HitboxPriority",effect.NoobPriorityApplied)
end
function Support.PriorityOff(effect)
 if not effect.NoobPriorityActive then return end
 effect.NoobPriorityActive=nil
 local rig=effect.Character;local current=rig:GetAttribute("HitboxPriority")
 if current==effect.NoobPriorityApplied then rig:SetAttribute("HitboxPriority",effect.NoobPriorityBefore)
 elseif type(current)=="number"then rig:SetAttribute("HitboxPriority",current-1)end
end
function Support.SlateRemoved(effect)
 Support.PriorityOff(effect)
 effect.NoobEndedNaturally=not effect.NoobBroken and not effect.NoobManualCancelled and(effect.TimePast or 0)>=(effect.TimeRequired or (effect.Data and effect.Data.Duration) or 6)-.05
 if effect.NoobLoopSound then effect.NoobLoopSound:Destroy();effect.NoobLoopSound=nil end
 local actor=effect.NoobActor
 if actor then
  if actor.Rig:GetAttribute("FootstepOverride")=="SlateskinFootsteps"then actor.Rig:SetAttribute("FootstepOverride",effect.NoobPriorFootstep)end
  if not effect.NoobManualCancelled then Support.Sound(actor,"SlateskinEnd")end
 end
end
return Support

end)()
local rig=child(survivors,"Noob","Model");local hum=child(rig,"Humanoid","Humanoid");hum.Health=60;hum.MaxHealth=100
local root=child(rig,"HumanoidRootPart","Part");root.CFrame=CFrame.new();root.Position=v(0,0,0);rig.PrimaryPart=root
local actor={Rig=rig,Player={},Config={Sounds={},SlateskinPotionCooldown=44},cooldowns={}}
function actor:SetCooldownOf(name,value)table.insert(self.cooldowns,{name,value})end
assert(Support.HealBudget(20,100,25,6)==20 and Support.HealBudget(95,100,25,6)==5 and Support.HealBudget(90,100,25,6)==6)
Support.GhostHeal(actor);for i=1,7 do assert(coroutine.resume(healCo,1))end;assert(math.abs(hum.Health-70)<1e-7)
hum.Health=95;Support.GhostHeal(actor);for i=1,7 do if coroutine.status(healCo)~="dead"then assert(coroutine.resume(healCo,1))end end;assert(math.abs(hum.Health-100)<1e-7)
hum.Health=50;Support.GhostHeal(actor);assert(coroutine.resume(healCo,1));local prior=hum.Health;hum.Health=0;assert(coroutine.resume(healCo,1));assert(hum.Health==0)
hum.Health=50;Support.GhostHeal(actor);assert(coroutine.resume(healCo,1));hum.Health=100;assert(coroutine.resume(healCo,1));assert(math.abs(hum.Health-100)<1e-7)
local effect={Character=rig,Data={Duration=6},TimePast=0,TimeRequired=6}
Support.PriorityOn(effect);Support.PriorityOn(effect);assert(rig:GetAttribute("HitboxPriority")==2)
Support.PriorityOff(effect);assert(rig:GetAttribute("HitboxPriority")==nil)
rig:SetAttribute("HitboxPriority",4);Support.PriorityOn(effect);rig:SetAttribute("HitboxPriority",7);Support.PriorityOff(effect);assert(rig:GetAttribute("HitboxPriority")==6)
rig:SetAttribute("HitboxPriority",nil);Support.PriorityOn(effect);Support.SlateApplied(actor,effect);effect.TimePast=6;Support.SlateRemoved(effect);effect.Cancelled=true;assert(Support.NaturalSlate(actor,effect))
local broken={Character=rig,Data={Duration=6},TimePast=6,NoobBroken=true};Support.SlateRemoved(broken);assert(not Support.NaturalSlate(actor,broken))
hum.Health=50;effect={Character=rig,Data={Duration=6},TimePast=2};actor.SlateskinEffect=effect
function Statuses:RemoveStatus()effect.Cancelled=true;Support.SlateRemoved(effect)end
Support.CancelSlate(actor);assert(actor.SlateskinEffect==nil and actor.cooldowns[#actor.cooldowns][2]==44)
assert(#hits==1 and hits[1].Damage==0 and hits[1].Team=="Killers"and hits[1].Size.X==14 and hits[1].HitMultiple)
assert(not Support.NaturalSlate(actor,effect));Support.CancelSlate(actor);assert(#hits==1)
print("PASS Noob: heal budget/minimum/cap, seven-second delivery, death/full-health stop, priority restoration, natural/broken/manual Slateskin and shockwave")
