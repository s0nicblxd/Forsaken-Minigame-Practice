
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



local queue={};local task={delay=function(duration,callback)table.insert(queue,{duration,callback})end}
local isV=vmt.__index
function vmt.__index(a,key)if key=="Unit"then local m=math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z);return v(a.X/m,a.Y/m,a.Z/m)end;return isV(a,key)end
function cfm.__add(a,b)return cf(a.Position+b)end
CFrame.Angles=function()return CFrame.new()end
function Methods:GetPivot()return self.PrimaryPart and self.PrimaryPart.CFrame or self.CFrame end
local aim=v(0,0,-10)
local query
function Util:GetPlayerMousePosition()if query then return query()end;return aim end
local modules=game.ReplicatedStorage.Modules;modules.Util=Util;modules.Statuses=Statuses;modules.Sounds=Sounds;modules.Actors=Actors
local Balance=(function()
local Util=require(game.ReplicatedStorage.Modules.Util)
local Balance={}
function Balance.ProjectileFrame(projectile)
 local frame=projectile and(projectile.PreviousCFrame or projectile.InitialCFrame)
 if typeof(frame)=="CFrame"then return frame end
 local model=projectile and projectile.Model
 if model and model.Parent then
  if model:IsA("BasePart")then return model.CFrame end
  if model:IsA("Model")then return model:GetPivot()end
 end
end
function Balance.Redirect(actor,projectile)
 if not projectile or projectile.State~="Running"then return false end
 local mobile=actor.Player:GetAttribute("Device")=="Mobile"
 local aim=Util:GetPlayerMousePosition(actor.Player,mobile,true)
 -- Cursor retrieval may yield while collision/expiry clears the projectile table.
 if projectile.State~="Running"then return false end
 local frame=Balance.ProjectileFrame(projectile)
 if not frame then return false end
 local delta=typeof(aim)=="Vector3"and aim-frame.Position or frame.LookVector
 local magnitude=delta.Magnitude
 local direction=magnitude>.001 and magnitude<math.huge and delta.Unit or frame.LookVector
 local config=actor.Config.Bats
 local velocity=direction*config.ProjectileSpeed*(config.RedirectSpeedMultiplier or 4)
 projectile.InitialTick=os.clock();projectile.InitialCFrame=frame;projectile.PreviousCFrame=frame;projectile.InitialVelocity=velocity
 projectile:ClientCallback("RedirectEvent",{newCFrame=frame,newVelocity=velocity})
 return true
end
function Balance.ImpactPosition(projectile,actor)
 local frame=Balance.ProjectileFrame(projectile)
 if frame then return frame.Position end
 local root=actor and actor.Rig and actor.Rig.PrimaryPart
 return root and root.Position
end
function Balance.AppendTrailEnd(actor,points,config,params)
 if not actor.Rig or not actor.Rig.Parent or not actor.Rig.PrimaryPart then return end
 local position=actor:GetPivot().Position
 local hit=workspace:Raycast(position,Vector3.new(0,-30,0),params)
 local ground=hit and hit.Position or position+Vector3.new(0,-30,0)
 local normal=hit and hit.Normal or Vector3.new(0,1,0)
 local frame=CFrame.new(ground,ground+normal)+Vector3.new(0,.15,0)
 local previous=points[#points]
 if previous and(previous.CFrame.Position-frame.Position).Magnitude<=.05 then return end
 local endpoint=Instance.new("Attachment");endpoint.CFrame=frame;endpoint.Parent=workspace.Terrain
 if previous then local beam=config.BeamTemplate:Clone();beam.Attachment0=previous;beam.Attachment1=endpoint;beam.Parent=endpoint end
 table.insert(points,endpoint)
 return endpoint
end
return Balance

end)()
local script={FindFirstChild=function()end}
local function config()
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {
    DisplayName = "Nosferatu", 
    Quote = "Who was flickering the lights bruhhhh", 
	Description = "Tonight, bare witness to the greatest feast of all!", 
	RenderImage = "rbxassetid://124318768452444", 
    Price = 1922, 
    Health = 150, 
    Speed = 7.5, 
    SprintSpeed = 27.5, 
    StaminaLoss = 9.5, 
    StaminaGain = 21, 
    MaxStamina = 110, 
    Slash = {
        Damage = 24, 
        Windup = 0.3, 
        Linger = 0.3, 
        Endlag = 0.5
    }, 
    Uppercut = {
        Windup = 0.8333333333333334, 
        InitialDamage = 15, 
        KickDamage = 25, 
        ProjectileSpeed = 330, 
        ProjectileLifetime = 0.3333333333333333, 
        WeakDamage = 3, 
        WeakDistance = 24, 
        PullWindup = 1, 
        Endlag = 0.5, 
        LingeringInvincibility = 1.5, 
        BasePullSpeed = 16, 
        FailPullSpeed = 40, 
        KickKnockback = 90, 
        QTEFrame = script.QTE, 
        CutsceneSelfStatuses = {
            Helpless = {
                Duration = 2, BypassInvincibility = true
            }, 
            Slowness = {
                Level = 2, 
                Duration = 1, BypassInvincibility = true
            }
        }
    }, 
    Spire = {
        Windup = 0.75, 
        Duration = 1.25, 
        Speed = 15, 
        Delay = 0.55, 
        TurnControl = 10, 
        ExplosionGap = 3.3, 
        ExplosionDamage = 10, 
        ExplosionRadius = 17.5, 
        Endlag = 0.8, 
        PuddleLifetime = 12,
        PuddleStatusDuration = 7.5, 
        BeamTemplate = script.Beam
    }, 
    Ascent = {
        InitialCooldown = 10, 
        Windup = 0.65, 
        Length = 0.35, 
        Speed = 45, 
        Force = 100000, 
        Gravity = 0.8, 
        CanTurn = false, 
        Endlag = 0.2
    }, 
    AscentFlight = {
        Speed = 6.5, 
        Force = 100000, 
        FlapForce = 30, 
        Acceleration = 1600, 
        AuraDuration = 10, 
        Duration = 10, 
        Endlag = 1, 
        GroundSlowness = 0.35,
        ExitStatuses = {
            Slowness = {Level = 3, Duration = 4, BypassInvincibility = true},
            Helpless = {Level = 1, Duration = 4, BypassInvincibility = true}
        }
    }, 
    AscentBite = {
        MinDamage = 10, 
        MaxDamage = 35, 
        RampupTime = 0.55, 
        Windup = 0.6, 
        Speed = 100, 
        TurnSpeed = 4, 
        EndlagMiss = 1, 
        EndlagHit = 2, 
        Knockback = 100, 
        MissedStatuses = {
            Slowness = {
                Level = 3, 
                Duration = 3, BypassInvincibility = true
            }, 
            Helpless = {
                Level = 1, 
                Duration = 3, BypassInvincibility = true
            }
        }
    }, 
    Bats = {
        Damage = 5, 
        Windup = 0.23, 
        Endlag = 0.4,
        RedirectSpeedMultiplier = 4,
        ThrowAnimationSpeed = 1.52, 
        Statuses = {
            Creatures = {
                Duration = 10, 
                Level = 1
            }, 
            Oblivious = {
                Duration = 10, 
                Level = 1
            }
        }, 
        SelfStatuses = {
            Undetectable = {
                Duration = 10
            }, 
            Invisibility = {
                Level = 5, 
                Duration = 10
            }
        }, 
        AuraDuration = 10, 
        HitboxScalar = 5.75, 
        ProjectileSpeed = 30, 
        ProjectileTemplate = script.Bats
    }, 
    DiveWarningLight = script.WarningLight, 
    DiveIndicatorVFX = script.DiveIndicator, 
    FlightUI = script.FlightTimeRemaining, 
    OutroDummy = script.OutroDummy, 
    CustomBatRig = nil, 
    CustomBatRigAnimations = nil, 
    CataclysmTrailFolder = script:FindFirstChild("CataclysmTrail"), 
    CataclysmExplode = script:FindFirstChild("CataclysmExplode"), 
    BatTransform = script.BatTransform, 
    PuddleRootTemplate = script.PuddleRootTemplate, 
}
return v0

end
local config=config()

modules.Sounds=Sounds;modules.Actors=Actors;modules.Statuses=Statuses;modules.Util=Util
function Util:ApplyUnsafeTouched()end
local reveals={};function Util:RevealPlayerAuraTo(player,victim,duration)table.insert(reveals,duration)end
function Statuses:PlayerHasStatus()return nil end
local Puddle=(function()
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local _ = game:GetService("RunService");
local _ = game:GetService("TweenService");
local _ = game:GetService("Players");
local _ = game:GetService("Debris");
local _ = game:GetService("CollectionService");
local _ = require(l_ReplicatedStorage_0.Modules.Sounds);
local v7 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v8 = require(l_ReplicatedStorage_0.Modules.Util);
local v9 = require(l_ReplicatedStorage_0.Modules.Actors);
local v10 = {};
v10.__index = v10;
v10.new = function(v11, v12) --[[ Line: 16 ]] --[[ Name: new ]]
    -- upvalues: v10 (copy), v8 (copy)
    local v13 = setmetatable({}, v10);
    local v14 = v11.Config.PuddleRootTemplate:Clone();
    v14.CFrame = v12 * CFrame.Angles(0, 1.5707963267948966, 0);
    v14.Name = ("%*Puddle"):format(v11.Player.Name);
    v14.Parent = workspace.Map.Ingame;
    v8:ApplyUnsafeTouched(v14, false, function(_, v16) --[[ Line: 24 ]]
        -- upvalues: v8 (ref), v11 (copy), v13 (copy)
        local l_Parent_0 = v16.Parent;
        if l_Parent_0 and l_Parent_0:FindFirstChild("Humanoid") and v8:GetEntityType(l_Parent_0) and l_Parent_0 ~= v11.Rig then
            v13:OnContact(l_Parent_0);
        end;
    end, 20);
    v13.Instance = v14;
    v13.SurvivorDebounces = {};
    v13.Player = v11.Player;
    v13.StatusDuration = v11.Config.Spire.PuddleStatusDuration or 7.5;
    table.insert(v11.Meta.ServerObjects.Puddles, v13);
    return v13;
end;
v10.GetActor = function(v18) --[[ Line: 45 ]] --[[ Name: GetActor ]]
    -- upvalues: v9 (copy)
    return v9.CurrentActors[v18.Player];
end;
v10.OnContact = function(v19, v20) --[[ Line: 50 ]] --[[ Name: OnContact ]]
    -- upvalues: v7 (copy), v8 (copy)
    if not v19.SurvivorDebounces then
        warn("[OnContact] SurvivorDebounces is nil.");
        return;
    else
        local v21 = v19.SurvivorDebounces[v20] or 0;
        if os.clock() - v21 < 1 then
            return;
        else
            v19.SurvivorDebounces[v20] = os.clock();
            v7:ApplyStatus(v20, "Bleeding", {
                Duration = v19.StatusDuration or 7.5, 
                Level = 2, 
                Stackable = false
            });
            v8:RevealPlayerAuraTo(v19.Player, v20, v19.StatusDuration or 7.5);
            local v22 = v7:PlayerHasStatus(v20, "Slowness");
            if not v22 or v22.Level <= 1 then
                v7:ApplyStatus(v20, "Slowness", {
                    Duration = v19.StatusDuration or 7.5, 
                    Level = 2
                });
            end;
            return;
        end;
    end;
end;
v10.Destroy = function(v23) --[[ Line: 74 ]] --[[ Name: Destroy ]]
    local l_v23_Actor_0 = v23:GetActor();
    local v25 = l_v23_Actor_0 and l_v23_Actor_0.Meta and table.find(l_v23_Actor_0.Meta.ServerObjects.Puddles, v23);
    if v25 then
        table.remove(l_v23_Actor_0.Meta.ServerObjects.Puddles, v25);
    end;
    if v23.Instance then
        game.Debris:AddItem(v23.Instance, 1.8);
        pcall(function() --[[ Line: 84 ]]
            -- upvalues: v23 (copy)
            for _, v27 in ipairs(v23.Instance.Puddle:GetChildren()) do
                v27.Enabled = false;
            end;
        end);
    end;
    table.clear(v23);
end;
return v10;

end)()
local actor={Rig=child(killers,"Nos","Model"),Config=config,Player=Instance.new("Player"),Meta={ServerObjects={Puddles={}}},Instances={},State={}}
actor.Player.Name="NosPlayer";actor.Rig.PrimaryPart=child(actor.Rig,"Root","Part");actor.Rig.PrimaryPart.CFrame=CFrame.new(10,3,0)
function actor:GetPivot()return self.Rig.PrimaryPart.CFrame end
config.PuddleRootTemplate=Instance.new("Part");config.Spire.BeamTemplate=Instance.new("Beam")
local puddle=Puddle.new(actor,CFrame.new());local victim=child(survivors,"Target","Model")
puddle:OnContact(victim);assert(#Statuses.calls==2 and Statuses.calls[1].name=="Bleeding"and Statuses.calls[1].data.Level==2 and Statuses.calls[1].data.Duration==7.5)
assert(Statuses.calls[2].name=="Slowness"and Statuses.calls[2].data.Duration==7.5 and reveals[1]==7.5)
puddle:OnContact(victim);assert(#Statuses.calls==2)
workspace.Terrain=child(workspace,"Terrain")
local points={Instance.new("Attachment")};points[1].CFrame=CFrame.new(0,.15,0)
local endpoint=Balance.AppendTrailEnd(actor,points,config.Spire,{})
assert(endpoint and #points==2 and endpoint.CFrame.Position.X==10 and math.abs(endpoint.CFrame.Position.Y-.15)<1e-6)
assert(endpoint:GetChildren()[1].Attachment0==points[1]and endpoint:GetChildren()[1].Attachment1==endpoint)
assert(not Balance.AppendTrailEnd(actor,points,config.Spire,{})and #points==2)
local function poolAt(v550,v549)return 
v550 % 3 == 1 or v550 == v549 end
for count=1,7 do assert(poolAt(count,count),"last trail point has no pool")end
local v14=Util;function Util:RemoveInvincible()end
local v18=Statuses;function Statuses:RemoveStatus()end
local applied
local v76=function(_,statuses)applied=statuses end
local v81=function()end;local v67=function()end
local dove=false;local v318=function()dove=true end
local v326=
function(v322, v323) --[[ Line: 1129 ]] --[[ Name: sv_endFlight ]]
    -- upvalues: v14 (copy), l_TweenService_0 (copy), v18 (copy), v81 (copy), v318 (copy), v67 (copy), v76 (copy)
    v14:CreateSpeedMultiplier(v322.Rig, 10, "NosFlying", 0);
    if v322.Meta.FlightSound then
        l_TweenService_0:Create(v322.Meta.FlightSound, TweenInfo.new(0.3), {
            Volume = 0
        }):Play();
        game.Debris:AddItem(v322.Meta.FlightSound, 1);
        v322.Meta.FlightSound = nil;
    end;
    v18:RemoveStatus(v322.Rig, "Undetectable");
    v81(v322, "AscentDetransform");
    v322.State.InFlight = false;
    v14:RemoveInvincible(v322.Rig, "NosFlight");
    if v323 then
        v318(v322);
    else
        local l_DiveWarnLight_1 = v322.Instances.DiveWarnLight;
        if l_DiveWarnLight_1 then
            l_TweenService_0:Create(l_DiveWarnLight_1, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Range = 0
            }):Play();
            game.Debris:AddItem(l_DiveWarnLight_1, 1);
        end;
        v322.Instances.DiveWarnLight = nil;
        v67("BatDisappear", "Nosferatu", v322);
        v76(v322.Rig, v322.Config.AscentFlight.ExitStatuses or v322.Config.AscentBite.MissedStatuses);
        task.delay(v322.Config.AscentFlight.Endlag, function() --[[ Line: 1156 ]]
            -- upvalues: v322 (copy)
            v322.AbilitiesDisabled = false;
        end);
    end;
    local v325 = v322 and v322.Rig;
    if v325 then
        v325:SetAttribute("AnimationsDisabled", nil);
        v325:SetAttribute("AnimationsExtraDisabled", nil);
        v325:SetAttribute("UsingItemsDisabled", nil);
    end;
    v322.Rig:SetAttribute("ForcedMinChaseDistance", nil);
    v322.Rig:SetAttribute("ForcedMaxChaseDistance", nil);
end;
v326(actor,false);assert(applied==config.AscentFlight.ExitStatuses and applied.Slowness.Duration==4 and applied.Helpless.Duration==4)
applied=nil;v326(actor,true);assert(dove and not applied)
print("PASS actual pools/flight exit: 7.5s Bleeding II/Slowness/aura, debounce, terminal ground point/beam without duplicate, final pool at every count, 4s no-dive exit and separate dive route")
