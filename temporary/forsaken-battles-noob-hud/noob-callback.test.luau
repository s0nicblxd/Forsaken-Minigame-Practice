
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

modules.NoobSupport=Support;modules.Network=Network;modules.AchievementUtil={IncrementAchievementProgress=function()end};modules.Actors=Actors
game["Run Service"]=RunService;function RunService:IsServer()return true end
local script={Parent="Noob"}
local Behavior=(function()
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {};
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport);
local v1 = require(game.ReplicatedStorage.Modules.Util);
local v2 = require(game.ReplicatedStorage.Modules.Statuses);
local v3 = require(game.ReplicatedStorage.Modules.Network);
local v4 = require(game.ReplicatedStorage.Modules.Sounds);
local v5 = require(game.ReplicatedStorage.Modules.AchievementUtil);
local function v11(v6, v7, v8, ...) --[[ Line: 10 ]] --[[ Name: pcallMethod ]]
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 11 ]]
        -- upvalues: v8 (copy), v6 (copy)
        if v8.Behavior[v6] then
            v8.Behavior[v6](v8.Behavior, v8);
        end;
    end, ...);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v7, v6, l_result_0)));
    end;
end;
v0.Abilities = {
    BloxyCola = {
        LayoutOrder = 1, 
        KeybindType = "AltAbility1", 
        Icon = "rbxassetid://133994175153795", 
        Callback = function(v12, _) --[[ Line: 27 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v5 (copy), v4 (copy), v2 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                local l_StackingThreshold_0 = require(game.ReplicatedStorage.Assets.Items.BloxyCola.Config).StackingThreshold;
                v12.AbilitiesDisabled = true;
                v11("OnBloxyBegin", ("%*/OnBloxyBegin"):format(script.Parent), v12);
                NoobSupport.Sound(v12, "BloxyColaWindup");
                task.delay(1.6, function() --[[ Line: 36 ]]
                    -- upvalues: v12 (copy)
                    v12:ChangeExpression("Drinking", 0.85);
                end);
                task.delay(2.45, function() --[[ Line: 41 ]]
                    -- upvalues: v12 (copy), v11 (ref), v5 (ref), v4 (ref), v2 (ref)
                    if not NoobSupport.Alive(v12) then
                        return;
                    else
                        v11("OnBloxyConsumed", ("%*/OnBloxyConsumed"):format(script.Parent), v12);
                        if v12.Rig:GetAttribute("SpeedDisabled") then
                            v5:IncrementAchievementProgress(v12.Player, "NoobDumb");
                            v4:Play("rbxassetid://8090403894", {
                                Parent = v12.Rig.PrimaryPart
                            });
                            return;
                        else
                            v2:ApplyStatus(v12.Player, "Speed", {
                                Level = 1, 
                                Duration = v12.Config.BloxyColaSpeedTime
                            });
                            v2:RemoveStatus(v12.Player, "Slowness");
                            return;
                        end;
                    end;
                end);
                task.delay(5, function() --[[ Line: 54 ]]
                    -- upvalues: v12 (copy)
                    v12.AbilitiesDisabled = false;
                end);
                task.spawn(function() --[[ Line: 59 ]]
                    -- upvalues: v12 (copy), v5 (ref), l_StackingThreshold_0 (copy)
                    local v15 = os.clock();
                    local v16 = 0;
                    local l_Position_0 = v12.Rig.PrimaryPart.Position;
                    while os.clock() - v15 <= v12.Config.BloxyColaSpeedTime do
                        local v18 = game["Run Service"].Heartbeat:Wait();
                        v16 = v16 + (v12.Rig.PrimaryPart.Velocity * Vector3.new(1, 0, 1, 0) * v18).Magnitude;
                    end;
                    local v19 = v12.Config.BloxyColaAwardThreshold or 140;
                    if (v12.Rig.PrimaryPart.Position - l_Position_0).Magnitude > 220 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobQuick");
                    end;
                    if v19 < v16 then
                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v12.Player, {
                            Action = ("Ran more than %* studs with Bloxy Cola"):format(v19), 
                            RewardType = "Survivalist"
                        });
                    end;
                    if v12.LastDrankCola and os.clock() - v12.LastDrankCola <= l_StackingThreshold_0 then
                        v5:IncrementAchievementProgress(v12.Player, "NoobCola");
                    end;
                    v12.LastDrankCola = os.clock();
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v12.Animations.Drinking1:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinking", true);
                    local l_v1_SpeedMultiplier_0 = v1:CreateSpeedMultiplier(v12.Player, 1, "DrinkingCola");
                    game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                        Value = v12.Config.DrinkingColaSpeedMultiplier
                    }):Play();
                    task.delay(2.45, function() --[[ Line: 101 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_0 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinking", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_0, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_0, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    SlateskinPotion = {
        LayoutOrder = 2, 
        KeybindType = "AltAbility2", 
        Icon = "rbxassetid://133354880475554", 
        Callback = function(v21, v22) --[[ Line: 115 ]] --[[ Name: Callback ]]
            -- upvalues: v2 (copy), v11 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                if v21.SlateskinEffect then
                    NoobSupport.CancelSlate(v21);
                    return "Cancel";
                else
                    v21.AbilitiesDisabled = true;
                    v11("OnSlateBegin", ("%*/OnSlateBegin"):format(script.Parent), v21);
                NoobSupport.Sound(v21, "SlateskinWindup");
                    v21:SetCooldownOf("SlateskinPotion", 2.5);
                    task.delay(0.8, function() --[[ Line: 135 ]]
                        -- upvalues: v21 (copy)
                        v21:ChangeExpression("Drinking", 0.85);
                    end);
                    task.delay(1.2, function() --[[ Line: 140 ]]
                        -- upvalues: v21 (copy), v11 (ref), v2 (ref)
                        if not NoobSupport.Alive(v21) then
                            return;
                        else
                            v11("OnSlateConsumed", ("%*/OnSlateConsumed"):format(script.Parent), v21);
                            v21.SlateskinEffect = v2:ApplyStatus(v21.Player, "Slateskin", {
                                Level = v21.Config.SlateskinLevel, 
                                Duration = v21.Config.SlateskinEffectDuration
                            });
                            local appliedSlate = v21.SlateskinEffect;
                            NoobSupport.SlateApplied(v21, appliedSlate);
                            task.delay(v21.Config.SlateskinEffectDuration, function() --[[ Line: 146 ]]
                                -- upvalues: v21 (ref), v2 (ref)
                                if appliedSlate and v21.SlateskinEffect == appliedSlate then
                                    if NoobSupport.NaturalSlate(v21, appliedSlate) then
                                        v2:ApplyStatus(v21.Player, "Speed", {
                                            Level = 2, 
                                            Duration = v21.Config.SlateskinSpeedDuration
                                        });
                                        require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v21.Player, {
                                            Action = "Slateskin effect ended naturally", 
                                            RewardType = "Survivalist"
                                        });
                                    end;
                                    v21.SlateskinEffect = nil;
                                    v21:SetCooldownOf("SlateskinPotion", v21.Config.SlateskinPotionCooldown);
                                end;
                            end);
                            return;
                        end;
                    end);
                    task.delay(2.5, function() --[[ Line: 168 ]]
                        -- upvalues: v21 (copy)
                        v21.AbilitiesDisabled = false;
                    end);
                    return "Drink";
                end;
            else
                if game["Run Service"]:IsClient() and v22 == "Drink" then
                    v21.Animations.Drinking2:Play();
                    v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", true);
                    local l_v1_SpeedMultiplier_1 = v1:CreateSpeedMultiplier(v21.Player, 1, "DrinkingSlateskin");
                    game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                        Value = v21.Config.DrinkingSlateskinSpeedMultiplier
                    }):Play();
                    task.delay(1.2, function() --[[ Line: 185 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_1 (copy)
                        v3:FireConnection("DisableSprinting", "NoobDrinkingSlateskin", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_1, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_1, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }, 
    Ghostburger = {
        LayoutOrder = 3, 
        KeybindType = "AltAbility3", 
        Icon = "rbxassetid://112547374697556", 
        Callback = function(v24, _) --[[ Line: 199 ]] --[[ Name: Callback ]]
            -- upvalues: v11 (copy), v4 (copy), v2 (copy), v0 (copy), v5 (copy), v3 (copy), v1 (copy)
            if game["Run Service"]:IsServer() then
                v24.AbilitiesDisabled = true;
                v11("OnGhostBegin", ("%*/OnGhostBegin"):format(script.Parent), v24);
                NoobSupport.Sound(v24, "GhostburgerWindup");
                task.delay(0.5, function() --[[ Line: 208 ]]
                    -- upvalues: v24 (copy)
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.4);
                    v24:ChangeExpression("EatStart");
                    task.wait(0.3);
                    v24:ChangeExpression("Eating");
                    task.wait(0.3);
                    task.wait(0.2);
                    v24:ChangeExpression("Eating", 1);
                end);
                task.delay(1.6, function() --[[ Line: 223 ]]
                    -- upvalues: v24 (copy), v4 (ref)
                    local l_PrimaryPart_0 = v24.Rig.PrimaryPart;
                    if l_PrimaryPart_0 then
                        v4:Play(v24.Config.Sounds.GhostburgerEffect, {
                            Parent = l_PrimaryPart_0, 
                            Position = l_PrimaryPart_0.Position
                        });
                    end;
                end);
                task.delay(2, function() --[[ Line: 231 ]]
                    -- upvalues: v24 (copy), v11 (ref), v2 (ref), v0 (ref), v5 (ref)
                    if not NoobSupport.Alive(v24) then
                        return;
                    else
                        v11("OnGhostConsumed", ("%*/OnGhostConsumed"):format(script.Parent), v24);
                        NoobSupport.GhostHeal(v24);
                        task.delay(v24.Config.GhostburgerInvisibilityTime, function() NoobSupport.Sound(v24, "GhostburgerEnd") end);
                        v2:ApplyStatus(v24.Player, "Undetectable", {
                            Level = 1, 
                            Duration = v24.Config.GhostburgerUndetectableTime
                        });
                        v2:ApplyStatus(v24.Player, "Invisibility", {
                            Level = 4, 
                            Duration = v24.Config.GhostburgerInvisibilityTime
                        });
                        if v0:NeedsToHide(v24) then
                            require(game.ReplicatedStorage.Modules.Actors):IncrementActorStats(v24.Player, {
                                Action = "Hid with Ghostburger", 
                                RewardType = "Survivalist"
                            });
                            v5:IncrementAchievementProgress(v24.Player, "NoobGenius");
                        end;
                        return;
                    end;
                end);
                task.delay(5, function() --[[ Line: 255 ]]
                    -- upvalues: v24 (copy)
                    v24.AbilitiesDisabled = false;
                end);
                return;
            else
                if game["Run Service"]:IsClient() then
                    v24.Animations.Eating:Play();
                    v3:FireConnection("DisableSprinting", "NoobGhostBurger", true);
                    local l_v1_SpeedMultiplier_2 = v1:CreateSpeedMultiplier(v24.Player, 1, "EatingGhostburger");
                    game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                        Value = v24.Config.EatingSpeedMultiplier
                    }):Play();
                    task.delay(2, function() --[[ Line: 269 ]]
                        -- upvalues: v3 (ref), l_v1_SpeedMultiplier_2 (copy)
                        v3:FireConnection("DisableSprinting", "NoobGhostBurger", false);
                        game.Debris:AddItem(l_v1_SpeedMultiplier_2, 0.2);
                        game.TweenService:Create(l_v1_SpeedMultiplier_2, TweenInfo.new(0.2), {
                            Value = 1
                        }):Play();
                    end);
                end;
                return;
            end;
        end
    }
};
v0.OnGhostBegin = function(_, v29) --[[ Line: 280 ]] --[[ Name: OnGhostBegin ]]
    if v29.Rig and v29.Rig.Parent then
        v29.Rig.Ghostburger.Transparency = 0.1;
    end;
end;
v0.OnGhostConsumed = function(_, v31) --[[ Line: 286 ]] --[[ Name: OnGhostConsumed ]]
    if v31.Rig and v31.Rig.Parent then
        v31.Rig.Ghostburger.Transparency = 1;
    end;
end;
v0.OnBloxyBegin = function(_, v33) --[[ Line: 292 ]] --[[ Name: OnBloxyBegin ]]
    if v33.Rig and v33.Rig.Parent then
        v33.Rig.BloxyCola.Transparency = 0;
    end;
end;
v0.OnBloxyConsumed = function(_, v35) --[[ Line: 298 ]] --[[ Name: OnBloxyConsumed ]]
    if v35.Rig and v35.Rig.Parent then
        v35.Rig.BloxyCola.Transparency = 1;
    end;
end;
v0.OnSlateBegin = function(_, v37) --[[ Line: 304 ]] --[[ Name: OnSlateBegin ]]
    if v37.Rig and v37.Rig.Parent then
        v37.Rig.Slateskin.Transparency = 0.011;
    end;
end;
v0.OnSlateConsumed = function(_, v39) --[[ Line: 310 ]] --[[ Name: OnSlateConsumed ]]
    if v39.Rig and v39.Rig.Parent then
        v39.Rig.Slateskin.Transparency = 1;
    end;
end;
v0.NeedsToHide = function(_, v41) --[[ Line: 317 ]] --[[ Name: NeedsToHide ]]
    local l_Behavior_0 = v41.Behavior;
    local v43 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength - (os.clock() - l_Behavior_0.LastAuraApplied) or -1;
    local v44 = l_Behavior_0.LastAuraApplied and l_Behavior_0.CurrentAuraLength and v43 > 0;
    local v45 = l_Behavior_0.AILastSeen and os.clock() - l_Behavior_0.AILastSeen < 2;
    return v44 or v45;
end;
v0.OnAuraRevealed = function(_, v47, v48, v49) --[[ Line: 327 ]] --[[ Name: OnAuraRevealed ]]
    local l_Behavior_1 = v47.Behavior;
    local v51 = require(game.ReplicatedStorage.Modules.Actors).CurrentActors[v48];
    local v52 = l_Behavior_1.LastAuraApplied and l_Behavior_1.CurrentAuraLength - (os.clock() - l_Behavior_1.LastAuraApplied) or -1;
    if v51 and v51.Rig.Parent.Name == "Killers" and v52 < v49 then
        l_Behavior_1.LastAuraApplied = os.clock();
        l_Behavior_1.CurrentAuraLength = v49;
    end;
end;
return v0;
end)()
local rig=child(survivors,"Noob","Model");local hum=child(rig,"Humanoid","Humanoid");hum.Health=80;hum.MaxHealth=100
local root=child(rig,"HumanoidRootPart","Part");root.CFrame=CFrame.new();root.Position=v(0,0,0);rig.PrimaryPart=root
child(rig,"Slateskin","Part")
local actor={Rig=rig,Player={},Config={Sounds={},SlateskinPotionCooldown=44,SlateskinLevel=3,SlateskinEffectDuration=6,SlateskinSpeedDuration=2.5},Behavior=Behavior,cooldowns={}}
function actor:SetCooldownOf(name,value)table.insert(self.cooldowns,{name,value})end
function actor:ChangeExpression()end
local liveEffect
function Statuses:ApplyStatus(player,name,data)
 table.insert(self.calls,{name=name,data=data})
 if name=="Slateskin"then liveEffect={Character=rig,Player=player,Data=data,TimeRequired=data.Duration,TimePast=0};return liveEffect end
end
function Statuses:RemoveStatus(player,name)if name=="Slateskin"and liveEffect then liveEffect.Cancelled=true;Support.SlateRemoved(liveEffect)end end
local function consume()
 for _,item in queue do if item.delay==1.2 then item.callback();break end end
end
assert(Behavior.Abilities.SlateskinPotion.Callback(actor)=="Drink");consume()
local first=actor.SlateskinEffect;local oldExpiry
for _,item in queue do if item.delay==6 then oldExpiry=item.callback end end
assert(first and oldExpiry)
assert(Behavior.Abilities.SlateskinPotion.Callback(actor)=="Cancel");assert(actor.cooldowns[#actor.cooldowns][2]==44)
queue={};assert(Behavior.Abilities.SlateskinPotion.Callback(actor)=="Drink");consume()
local second=actor.SlateskinEffect;assert(second and second~=first)
oldExpiry();assert(actor.SlateskinEffect==second)
second.TimePast=6;Statuses:RemoveStatus(actor.Player,"Slateskin")
for _,item in queue do if item.delay==6 then item.callback();break end end
assert(actor.SlateskinEffect==nil and actor.cooldowns[#actor.cooldowns][2]==44)
assert(#Actors.rewards==1 and Statuses.calls[#Statuses.calls].name=="Speed"and Statuses.calls[#Statuses.calls].data.Level==2)
queue={};Behavior.Abilities.SlateskinPotion.Callback(actor);hum.Health=0;consume();assert(actor.SlateskinEffect==nil)
print("PASS actual Noob callback: manual cooldown, stale expiry isolation, natural reward/speed, no consumption after death")
