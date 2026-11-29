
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



local queue={};local spawned={}
local task={delay=function(duration,callback,...)local entry={duration=duration,callback=callback,args={...}};table.insert(queue,entry);return entry end,spawn=function(fn)table.insert(spawned,fn)end,wait=function()return .1 end,cancel=function()end}
local originalNew=Instance.new
function Instance.new(class,parent)local object=originalNew(class,parent);object.ChildAdded=signal();object.Destroying=signal();return object end
function Methods:GetPivot()return self.PrimaryPart.CFrame end
function Methods:SetNetworkOwner()end
local modules=game.ReplicatedStorage.Modules
modules.Statuses=Statuses;modules.Util=Util;modules.Network=Network;modules.Sounds=Sounds;modules.Actors=Actors
modules.Hitboxes={};modules.Schematics={Lighting={}};modules.AchievementUtil={QueryAchievement=function()end}
game.ReplicatedStorage.Systems={Character={Game={Sprinting={}}}}
game.Players=child(game,"Players");game.Lighting=child(game,"Lighting");child(workspace,"Sounds");game.Debris=Debris
function RunService:IsServer()return true end
function RunService:IsClient()return false end
local function require(value)return value end
local Balance=(function()
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)
local Balance = {}
function Balance.PursuitDamage(config, heldTime, hunting, humanoid)
    local damage = 30
    for _, tier in config.PursuitDamageTiers or {{0.75, 30}, {1, 35}, {1.25, 40}} do
        if heldTime >= tier[1] then damage = tier[2] end
    end
    if hunting then
        damage += config.PursuitHuntBonusDamage or 5
        if humanoid then
            local hardDamage = math.clamp(humanoid:GetAttribute("HardDamage") or 0, 0, humanoid.MaxHealth)
            damage += math.floor(hardDamage * (config.PursuitHardDamageBonus or 0.15))
        end
    end
    return damage
end
function Balance.EviscerateRecovery(actor, hit)
    local status = table.clone(actor.Config.EviscerateSlowness)
    if hit then status.Duration *= 0.5 end
    Statuses:ApplyStatus(actor.Rig, "Slowness", status)
end
function Balance.OrbSpeed(config, distance)
    local speed = config.BloodOrbAttractionSpeed or 70
    return math.clamp((config.BloodOrbAttractRange - distance) / config.BloodOrbAttractRange * speed, 0, speed)
end
function Balance.RemainingEndlag(duration, started, now)
    return math.max(0, duration - (started and math.max(0, now - started) or 0))
end
function Balance.NormalizeCollision(rig)
    local function resize(part)
        if part.Name == "CollisionHitbox" and part:IsA("BasePart") then
            part.Size = Vector3.new(2.5, part.Size.Y, 2.5)
        end
    end
    local part = rig:FindFirstChild("CollisionHitbox")
    if part then resize(part); return end
    local added, destroying
    added = rig.ChildAdded:Connect(function(child)
        if child.Name == "CollisionHitbox" then
            resize(child)
            added:Disconnect()
            destroying:Disconnect()
        end
    end)
    destroying = rig.Destroying:Connect(function() added:Disconnect(); destroying:Disconnect() end)
end
return Balance

end)()
modules.SixerBalance=Balance
local NumberRange={new=function(min,max)return {Min=min,Max=max}end};Color3.fromRGB=function()return {}end
local script={}
local config=(function()
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = math.floor;
local v1 = {};
v1 = {
    DisplayName = "Guest 666", 
    Quote = "A kind of beast never before encountered.", 
	RenderImage = "rbxassetid://122077455342322", 
    Price = 1666, 
    Exclusive = false, 
    NotReplicated = false, 
    Health = 150, 
    Speed = 9, 
    SprintSpeed = 27.5, 
    StaminaLoss = 9.5, 
    StaminaGain = 21, 
    MaxStamina = 110, 
    HighlightColor = Color3.new(0.9, 0, 0), 
    ManicSpeed = 1.12, 
    ManicChaseSpeed = 1.07, 
    ManicBuildRate = 0.12, 
    ManicDecayRate = 0.12, 
    ManicConeSize = 40, 
    ManicForceProximity = 30, 
    ManicColorCorrectionProperties = {
        Saturation = 0.3, 
        Contrast = 0.1,
        Brightness = 0.03, 
        TintColor = Color3.new(0.941176, 0.498039, 0.498039)
    }, 
    BloodUI = script.BloodUI, 
    SlashDamage = 20, 
    SlashCooldown = 2, 
    SlashWindup = 0.3, 
    SlashLinger = 0.25, 
    SlashBloodOnHit = 10, 
    SlashBiteTime = 0.65, 
    EviscerateDamage = 10, 
    EviscerateDamagePerBlood = 0, 
    EviscerateBloodOnHit = 15, 
    EviscerateWindup = 0.4, 
    EviscerateLinger = 0.25, 
    EviscerateBiteForce = 3, 
    EviscerateBlood = 10, 
    EviscerateHighlight = 8, 
    EviscerateSlowness = {
        Level = 1, 
        Duration = 2.5, 
        AppliedFrom = "Guest666"
    }, 
    PursuitBlood = 20, 
    PursuitBaseDamage = 5, 
    PursuitMaxDamage = 40, 
    PursuitHardDamageBonus = 0.15, 
    PursuitLength = 0.8, 
    PursuitEndlag = 1.4, 
    PursuitHitEndlag = 1.25, 
    PursuitCooldownReductionPerHighlight = 0, 
    PursuitInitialCooldown = 10, 
    PursuitBaseSpeed = 7, 
    PursuitMaxSpeed = 17, 
    PursuitGravity = 0.6, 
    PursuitMinAngle = 20, 
    PursuitHold = NumberRange.new(0.75, 1.25),
    PursuitDamageTiers = {{0.75, 30}, {1, 35}, {1.25, 40}},
    PursuitHuntBonusDamage = 5, 
    PursuitHorizontalPenalty = 0.8, 
    PursuitDamagePerOrb = 1.5, 
    PursuitCooldownReduction = 2.5, 
    PursuitLandVFX = script.LandingParticle, 
    CryWindup = 0.7,
    CryCastSlowness = 0.75, 
    CryEndlag = 0.9, 
    CryShockwaveTemplate = script.ShockwaveProjectile, 
    CryDamage = 0, 
    CrySlowness = 2, 
    CrySlownessDuration = 4, 
    CryConfusionDuration = 2, 
    CryHuntSelfStatuses = {
        Speed = {
            Duration = 2, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }, 
        Strength = {
            Duration = 6, 
            Level = 1, 
            AppliedFrom = "Guest666"
        }
    }, 
    CryHighlightDuration = 11, 
    CryShockwaveSize = NumberRange.new(6.07, 6.35), 
    CryShockwaveDuration = 0.55, 
    CryOrbDrop = 2, 
    CryShockwaveDistance = 75, 
    CryHuntingSize = 1, 
    CryHuntingDamage = 10, 
    CryLooker = script.AlignOrientation, 
    EcholocationWindup = 0.5, 
    EcholocationEndlag = 1.4, 
    EcholocationDuration = NumberRange.new(5, 15), 
    EcholocationDistance = NumberRange.new(15, 150), 
    BloodHuntInitialCooldown = 15, 
    BloodHuntDuration = 25, 
    BloodHuntKillIncrease = 15, 
    BloodHuntWindup = 1.4, 
    BloodHuntEndlag = 2.4, 
    BloodHuntHeartbeat = script.Heartbeat, 
    BloodHuntVisuals = script.Hunt, 
    BloodHuntVignette = script.Vignette, 
    BloodHuntLMSTime = 6, 
    BloodHuntAtmosphere = {
        Color = Color3.fromRGB(110, 0, 2), 
        Decay = Color3.fromRGB(70, 0, 3), 
        Glare = 0.2, 
        Haze = 10, 
        Density = 0.65
    }, 
    BloodHuntSpeedBoost = 1.04, 
    BloodHuntIncrease = 50, 
    BloodHuntTerror = 0.5, 
    BloodOnKill = 30, 
    BloodStartCount = 0, 
    BloodStartMax = 200, 
    BloodOrbGive = 15, 
    BloodOrbCollectRange = 3.5, 
    BloodOrbCooldownReduction = 3, 
    BloodOrbHighlightDuration = 3, 
    BloodOrbAttractRange = 25, 
    BloodOrbTemplate = script.BloodOrb, 
    BloodOrbVisibleDistance = 90, 
    BloodOrbHighlightTemplate = script.Highlight, 
    BloodOrbLifespan = 90,
    BloodOrbAttractionSpeed = 70,
    HemorrhageDuration = 100, 
    ChaseEnterThreshold = 15, 
    ChaseLeaveThreshold = 80, 
    HipHeight = 0, 
    CollisionHitbox = script.CollisionHitbox, 
    QueryHitbox = script.QueryHitbox, 
    VFXFolder = script.VFX, 
    Tail = script.TailClass, 
    ELMSLighting = script.ELMSLighting, 
    StatusData = {
        TotalTimeMult = 0.75, 
        ExcludeIfAppliedFrom = "Guest666"
    }, 
    Relations = {
        "Noob"
    }, 
    LastManStandingEmotionalData = {
        ThemeID = "rbxassetid://88279626466849", 
        RoundTime = 94
    }, 
}
return v1

end)()
local Random={new=function()return {NextNumber=function()return 1 end}end}
local Behavior=(function()
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {
    PointLight = {
        Brightness = 0, 
        Range = 0
    }, 
    BlurEffect = {
        Size = 0
    }, 
    ColorCorrectionEffect = {
        Saturation = 0, 
        Brightness = 0, 
        Contrast = 0, 
        TintColor = Color3.new(1, 1, 1)
    }
};
local v1 = {};
local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);
local l_RunService_0 = game:GetService("RunService");
local l_CollectionService_0 = game:GetService("CollectionService");
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_TweenService_0 = game:GetService("TweenService");
local l_ServerScriptService_0 = game:GetService("ServerScriptService");
local v7 = require(l_ReplicatedStorage_0.Modules.DataHandler);
local v8 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v9 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v10 = require(l_ReplicatedStorage_0.Modules.Util);
local v11 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v12 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v13 = require(l_ReplicatedStorage_0.Modules.Network);
local v14 = require(l_ReplicatedStorage_0.Modules.Actors);
local _ = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v16 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v17 = l_RunService_0:IsClient() and game.Players.LocalPlayer;
if l_RunService_0:IsClient() then
    local _ = v7:Get();
end;
local function v24(v19) --[[ Line: 30 ]] --[[ Name: getLowestIndexValue ]]
    local v20 = 1e999;
    local v21 = nil;
    for v22, v23 in pairs(v19) do
        assert(typeof(v22) == "number", "Passed dictionary must contain numeric keys only");
        if v22 < v20 then
            v20 = v22;
            v21 = v23;
        end;
    end;
    return v21;
end;
local function v43(v25, v26, v27, v28) --[[ Line: 45 ]] --[[ Name: beamProjectile ]]
    local v29 = v28 ^ 2;
    local v30 = v26 * v28;
    local v31 = 0.5 * v25 * v29 + v30 + v27;
    local v32 = v31 - (v25 * v29 + v30) / 3;
    local v33 = (0.125 * v25 * v29 + 0.5 * v30 + v27 - 0.125 * (v27 + v31)) / 0.375 - v32;
    local l_magnitude_0 = (v33 - v27).magnitude;
    local l_magnitude_1 = (v32 - v31).magnitude;
    local l_unit_0 = (v27 - v31).unit;
    local l_unit_1 = (v33 - v27).unit;
    local l_unit_2 = l_unit_1:Cross(l_unit_0).unit;
    local l_unit_3 = (v32 - v31).unit;
    local l_unit_4 = l_unit_3:Cross(l_unit_0).unit;
    l_unit_0 = l_unit_2:Cross(l_unit_1).unit;
    local v41 = CFrame.new(v27.x, v27.y, v27.z, l_unit_1.x, l_unit_2.x, l_unit_0.x, l_unit_1.y, l_unit_2.y, l_unit_0.y, l_unit_1.z, l_unit_2.z, l_unit_0.z);
    local v42 = CFrame.new(v31.x, v31.y, v31.z, l_unit_3.x, l_unit_4.x, l_unit_0.x, l_unit_3.y, l_unit_4.y, l_unit_0.y, l_unit_3.z, l_unit_4.z, l_unit_0.z);
    return l_magnitude_0, -l_magnitude_1, v41, v42;
end;
local function v58(v44, v45, v46, v47) --[[ Line: 85 ]] --[[ Name: getTrajectoryPoints ]]
    -- upvalues: v43 (copy)
    local v48 = {};
    local l_v46_0 = v46;
    local v50 = nil;
    local v51 = 5;
    for v52 = 0.05, 5, 0.05 do
        local v53 = v52 ^ 2;
        local v54 = v45 * v52;
        local v55 = v44 * 0.5 * v53 + v54 + v46;
        local v56 = vector.create(v55.x, v55.y, v55.z);
        local v57 = v56 - l_v46_0;
        v50 = workspace:Raycast(l_v46_0, v57, v47);
        if v50 then
            v51 = v52 - 0.05 + (v50.Position - l_v46_0).Magnitude / v57.Magnitude * 0.05;
            table.insert(v48, v50.Position);
            break;
        else
            table.insert(v48, v56);
            l_v46_0 = v56;
        end;
    end;
    return v48, v43(v44, v45, v46, v51);
end;
local function _(v59) --[[ Line: 119 ]] --[[ Name: __warn ]]
    warn("[G666]:", v59);
end;
local _ = function(v61) --[[ Line: 123 ]] --[[ Name: getMass ]]
    assert(v61 and v61:IsA("Model"), "Model argument of getMass must be a model");
    local v62 = 0;
    for _, v64 in pairs(v61:GetDescendants()) do
        if v64:IsA("BasePart") then
            v62 = v62 + v64:GetMass();
        end;
    end;
    return v62;
end;
local function _(v66, v67, v68) --[[ Line: 137 ]] --[[ Name: reward ]]
    -- upvalues: v14 (copy)
    v14:IncrementActorStats(v66.Player, {
        Action = v68, 
        RewardType = v67 .. "KillerAction"
    });
end;
local function _(v70, v71, v72) --[[ Line: 144 ]] --[[ Name: changeProp ]]
    if v70[v71] ~= v72 then
        v70[v71] = v72;
    end;
end;
local function v77(v74, v75, v76) --[[ Line: 150 ]] --[[ Name: alphaSequence ]]
    v74 = math.clamp(v74, 0, 1);
    if v74 <= 0.001 then
        return ColorSequence.new(v76);
    elseif v74 >= 0.999 then
        return ColorSequence.new(v75);
    else
        return (ColorSequence.new({
            ColorSequenceKeypoint.new(0, v75), 
            ColorSequenceKeypoint.new(v74, v75), 
            ColorSequenceKeypoint.new(v74 + 0.001, v76), 
            ColorSequenceKeypoint.new(1, v76)
        }));
    end;
end;
local function v80(v78, v79, ...) --[[ Line: 169 ]] --[[ Name: updateUI ]]
    -- upvalues: v13 (copy)
    v13:FireClientConnection(v78.Player, "666UI", "REMOTE_EVENT", v79, ...);
end;
local function v85(v81, v82) --[[ Line: 173 ]] --[[ Name: applyHemmorhage ]]
    -- upvalues: v12 (copy)
    if v12:PlayerHasStatus(v82, "Slateskin") then
        return;
    else
        local v83 = v12:PlayerHasStatus(v82, "Hemmorhage");
        local v84 = math.clamp((v83 and v83.Level or 0) + 1, 1, 3);
        v12:ApplyStatus(v82, "Hemmorhage", {
            Killer = v81, 
            Level = v84, 
            Duration = v81.Config.HemorrhageDuration or 100
        });
        return;
    end;
end;
local function v90(v86, v87) --[[ Line: 181 ]] --[[ Name: __applyStatusesFromDict ]]
    -- upvalues: v12 (copy)
    for v88, v89 in pairs(v87) do
        v12:ApplyStatus(v86, v88, v89);
    end;
end;
local function _() --[[ Line: 187 ]] --[[ Name: isLMS ]]
    -- upvalues: l_RunService_0 (copy), l_ServerScriptService_0 (copy)
    if l_RunService_0:IsClient() then
        return false;
    else
        local v91 = require(l_ServerScriptService_0.Server.Systems.Core.RoundManager);
        if v91 and v91.CurrentSession and v91.CurrentSession.LastSurvivorAlive then
            return true;
        else
            return false;
        end;
    end;
end;
v1.CreateVFX = function(_, v94) --[[ Line: 194 ]] --[[ Name: CreateVFX ]]
    local v95 = {};
    local l_Config_0 = v94.Config;
    local l_Rig_0 = v94.Rig;
    local l_BaseVFX_0 = script.BaseVFX;
    local l_VFXFolder_0 = l_Config_0.VFXFolder;
    for _, v101 in ipairs(l_BaseVFX_0:GetChildren()) do
        local v102 = if l_VFXFolder_0 and l_VFXFolder_0:FindFirstChild(v101.Name) then l_VFXFolder_0[v101.Name] else v101;
        local v103 = v102:GetAttribute("Adornee") or "HumanoidRootPart";
        if l_Rig_0:FindFirstChild(v103) then
            local v104 = v102:Clone();
            v104.Parent = l_Rig_0[v103];
            v95[v101.Name] = v104;
        else
            warn((("[G666/CreateVFX]: Could not create VFX attachment for %* as Adornee %* does not exist"):format(v101.Name, v103)));
        end;
    end;
    return v95;
end;
v1.LastManStanding = function(_, v106, _) --[[ Line: 234 ]] --[[ Name: LastManStanding ]]
    -- upvalues: l_RunService_0 (copy), v80 (copy)
    if l_RunService_0:IsClient() then
        return;
    else
        v106.Rig:SetAttribute("NoBloodHunt", true);
        v80(v106, "BLOOD", v106.Blood, v106.MaxBlood);
        if v106.RemainingHuntTime and v106.Hunting then
            v106.Config.BloodHuntKillIncrease = 0;
            v106.RemainingHuntTime = v106.Config.BloodHuntLMSTime;
        end;
        return;
    end;
end;
v1.Created = function(_, v109) --[[ Line: 251 ]] --[[ Name: Created ]]
    -- upvalues: l_RunService_0 (copy), l_ReplicatedStorage_0 (copy), v10 (copy), v13 (copy), v17 (copy), l_CollectionService_0 (copy), l_TweenService_0 (copy), v1 (copy), v77 (copy), v0 (copy), v9 (copy)
    v109.Blood = v109.Config.BloodStartCount;
    v109.MaxBlood = v109.Config.BloodStartMax;
    v109.Rig.PrimaryPart.Size = Vector3.new(2.5, 3.700000047683716, 2, 0);
    SixerBalance.NormalizeCollision(v109.Rig);
    if l_RunService_0:IsServer() then
        assert(v109.Config.BloodOrbTemplate:IsA("BasePart"), "Blood orb must be a BasePart.");
        v109:SetCooldownOf("DemonicPursuit", v109.Config.PursuitInitialCooldown);
        v109:SetCooldownOf("BloodHunt", v109.Config.BloodHuntInitialCooldown);
        local v110 = {};
        local v111 = {};
        local _ = {};
        local l_Rig_1 = v109.Rig;
        local v114 = Instance.new("Model", workspace.Map);
        v114.Name = v109.Player.Name .. "BloodOrbContainer";
        local v115 = l_ReplicatedStorage_0.Assets.Instances.Nothingburger:Clone();
        v115.Parent = v114;
        v115.Name = "IExist";
        v109.VFX = v109.Behavior:CreateVFX(v109);
        v109.ServerConnections = {};
        v109.Hunting = false;
        v109.RemainingHuntTime = 0;
        v109.BloodOrbs = {};
        v109.BloodContainer = v114;
        v109.Highlights = v110;
        v109.Chases = v111;
        v109.Cache = v109.Cache or {};
        v109.Cache.PursuitCutscene = v10:LoadAnimationFromID(v109.Rig, v109.Config.Animations.DemonicPursuitCutscene.Killer);
        v109.Cache.SlashNormal = v10:LoadAnimationFromID(v109.Rig, v109.Config.Animations.Slash.Slash);
        v109.Cache.SlashPower = v10:LoadAnimationFromID(v109.Rig, v109.Config.Animations.Slash.Bite);
        v109.Rig:SetAttribute("TailPhysicsEnabled", true);
        v109.ShockwaveBuffer = 0;
        v13:SetConnection(("%*666Shockwave"):format(v109.Player.Name), "REMOTE_EVENT", function(v116, v117) --[[ Line: 299 ]]
            -- upvalues: v109 (copy)
            if not v109 or not v117 then
                return;
            elseif v116 ~= v109.Player then
                v116:Kick("do the roar");
                return;
            else
                if v109.Behavior and v109.Behavior.FireShockwave and v109.ShockwaveBuffer then
                    if v109.ShockwaveBuffer > 0 then
                        local l_v109_0 = v109;
                        l_v109_0.ShockwaveBuffer = l_v109_0.ShockwaveBuffer - 1;
                        v109.Behavior.FireShockwave(v109, v117);
                        return;
                    else
                        v116:Kick("do the roar");
                    end;
                end;
                return;
            end;
        end);
        local v119 = 0;
        local l_ManicSpeed_0 = v109.Config.ManicSpeed;
        local l_ManicChaseSpeed_0 = v109.Config.ManicChaseSpeed;
        v109.ManicSpeed = v10:CreateSpeedMultiplier(v109.Player, 1, "666ManicFixation");
        v109.ManicSpeed.Value = 1;
        local v141 = l_RunService_0.Heartbeat:Connect(function(v122) --[[ Line: 322 ]]
            -- upvalues: v109 (copy), l_Rig_1 (copy), v10 (ref), v111 (copy), l_ManicSpeed_0 (copy), l_ManicChaseSpeed_0 (copy), v119 (ref)
            if not v109 or not v109.Rig or not v109.Rig.Parent or not v109.Rig.PrimaryPart then
                return;
            else
                local v123 = v109.Rig:GetAttribute("TerrorMultiplier") or 1;
                for _, v125 in ipairs(workspace.Players.Survivors:GetChildren()) do
                    if not v109.Chases[v125] then
                        local l_PrimaryPart_0 = v125.PrimaryPart;
                        local l_Humanoid_0 = v125:FindFirstChild("Humanoid");
                        if l_PrimaryPart_0 and l_Humanoid_0 and l_Humanoid_0.Health > 0 and ((l_PrimaryPart_0.Position - l_Rig_1.PrimaryPart.Position) * v10.KillerDistanceVector).Magnitude <= v109.Config.ChaseEnterThreshold then
                            v109.Chases[v125] = true;
                        end;
                    end;
                end;
                for v128, _ in pairs(v109.Chases) do
                    if not v10:IsAlive(v128) then
                        v111[v128] = nil;
                    elseif ((v128.PrimaryPart.Position - l_Rig_1.PrimaryPart.Position) * v10.KillerDistanceVector).Magnitude > v109.Config.ChaseLeaveThreshold * v123 then
                        v111[v128] = nil;
                    end;
                end;
                local v130 = 1;
                for v131, v132 in pairs(v109.Highlights) do
                    local v133 = not v109.Behavior.IsHighlighted(v109, v131) and os.clock() - v132[1] > v132[2] + 1.5;
                    if not v10:IsAlive(v131) or v133 then
                        v131:RemoveTag(v109.Player.Name .. "666Highlight");
                        v109.Highlights[v131] = nil;
                    else
                        local v134 = (v131.PrimaryPart.Position - l_Rig_1.PrimaryPart.Position) * v10.KillerDistanceVector;
                        local l_Unit_0 = v134.Unit;
                        local l_Unit_1 = l_Rig_1.PrimaryPart.AssemblyLinearVelocity.Unit;
                        local _ = (v131.PrimaryPart.Position - l_Rig_1.PrimaryPart.Position).Magnitude;
                        if l_Unit_1 == l_Unit_1 and l_Unit_0 == l_Unit_0 and (v134.Magnitude <= v109.Config.ManicForceProximity or l_Unit_0:Dot(l_Unit_1) > math.cos((math.rad(v109.Config.ManicConeSize)))) then
                            if not v111[v131] then
                                v130 = l_ManicSpeed_0;
                            else
                                v130 = l_ManicChaseSpeed_0;
                            end;
                        end;
                    end;
                end;
                if not v109.ManicSpeed or not v109.ManicSpeed.Parent or not v109.ManicSpeed:IsDescendantOf(l_Rig_1) then
                    if v109.ManicSpeed then
                        v109.ManicSpeed:Destroy();
                        v109.ManicSpeed = nil;
                    end;
                    v109.ManicSpeed = v10:CreateSpeedMultiplier(v109.Player, 1, "666ManicFixation");
                    v109.ManicSpeed.Value = 1;
                end;
                v119 = v130 ~= 1 and os.clock() or v119;
                if os.clock() - v119 >= 1 or v130 ~= 1 then
                    local v138 = math.clamp(v109.ManicSpeed.Value < v130 and v109.ManicSpeed.Value + v122 * v109.Config.ManicBuildRate or v109.ManicSpeed.Value - v122 * v109.Config.ManicDecayRate, 1, l_ManicSpeed_0);
                    v109.ManicSpeed.Value = v138;
                end;
                for v139, _ in pairs(v109.BloodOrbs) do
                    if not v139 or not v139.Parent then
                        if v139 then
                            v139:Destroy();
                        end;
                        v109.BloodOrbs[v139] = nil;
                    elseif (v139.Position - v109.Rig.PrimaryPart.Position).Magnitude < v109.Config.BloodOrbCollectRange and v109.Blood < v109.MaxBlood then
                        v109.BloodOrbs[v139] = nil;
                        v109.Behavior.CollectOrb(v109, v139);
                    end;
                end;
                return;
            end;
        end);
        table.insert(v109.ServerConnections, v141);
        return;
    else
        if l_RunService_0:IsClient() then
            local v142 = v17 == v109.Player;
            local v143 = v109.Config.Tail and require(v109.Config.Tail);
            if v143 then
                v109.Tail = v143.new(v109.Rig);
            end;
            v109.ClientConnections = {};
            v109.BloodOrbs = {};
            v109.OrbTransparencyConnection = l_CollectionService_0:GetInstanceAddedSignal((("%*BloodOrb"):format(v109.Player.Name))):Connect(function(v144) --[[ Line: 442 ]]
                -- upvalues: v142 (copy), v109 (copy)
                if v142 then
                    local v145 = v144:WaitForChild("AlignPosition", 2);
                    if v144 and v144.Parent and v145 then
                        local v146 = {
                            Mover = v145
                        };
                        v109.BloodOrbs[v144] = v146;
                        return;
                    end;
                else
                    task.defer(function() --[[ Line: 455 ]]
                        -- upvalues: v144 (copy), v109 (ref)
                        v144.LocalTransparencyModifier = 0.8;
                        v109.Behavior.DelocalizeBloodOrb(v109, v144);
                        table.insert(v109.BloodOrbs, v144);
                    end);
                end;
            end);
            if v142 then
                local v147 = v109.Rig:WaitForChild("Humanoid", 30);
                if v147 then
                    v147.CameraOffset = Vector3.new(0, 1.5, 0, 0);
                    v17.CameraMinZoomDistance = 0;
                    v17.CameraMaxZoomDistance = 20;
                end;
                local v148 = v109.Config.BloodUI:Clone();
                v148.Parent = v17.PlayerGui.TemporaryUI;
                v148.Position = v148.Position + UDim2.fromScale(0, 0.5);
                local v149 = {
                    In = l_TweenService_0:Create(v148, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Position = v148.Position - UDim2.fromScale(0, 0.5)
                    }), 
                    Out = l_TweenService_0:Create(v148, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
                        Position = v148.Position
                    })
                };
                local v150 = nil;
                local v151 = false;
                local l_Timer_0 = v148.Timer;
                local l_Gradient_0 = l_Timer_0.Fill.Gradient;
                local l_Time_0 = l_Timer_0.Time;
                local _ = l_Timer_0.Position;
                local v156 = {
                    In = l_TweenService_0:Create(l_Timer_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = l_Timer_0.Size
                    }), 
                    Out = l_TweenService_0:Create(l_Timer_0, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
                        Size = UDim2.fromScale(0, l_Timer_0.Size.Y.Scale)
                    })
                };
                local v157 = nil;
                local v158 = nil;
                local l_Blood_0 = v148.Blood;
                local l_Gradient_1 = l_Blood_0.Fill.Gradient;
                local l_Count_0 = l_Blood_0.Count;
                local l_Max_0 = l_Blood_0.Max;
                v109.BloodHuntEffects = {};
                local v163 = {};
                local function v166() --[[ Line: 506 ]] --[[ Name: updateAbilityName ]]
                    -- upvalues: v109 (copy), v1 (ref)
                    local v164 = false;
                    if v109.Blood >= v109.MaxBlood then
                        v164 = not v109.Hunting and not v109.Rig:GetAttribute("NoBloodHunt");
                    end;
                    local l_BloodHunt_0 = v109.Behavior.Abilities.BloodHunt;
                    l_BloodHunt_0.Name = v164 and v1.Abilities.BloodHunt.Name or "Blood Rush";
                    l_BloodHunt_0.Icon = v164 and v1.Abilities.BloodHunt.Icon or "rbxassetid://86146830667112";
                end;
                do
                    local l_v150_0, l_v151_0, l_v157_0, l_v158_0 = v150, v151, v157, v158;
                    local function v175() --[[ Line: 514 ]] --[[ Name: setTimerUI ]]
                        -- upvalues: l_v151_0 (ref), l_Timer_0 (copy), v109 (copy), l_Gradient_0 (copy), v77 (ref), l_Time_0 (copy)
                        if not l_v151_0 then
                            return;
                        else
                            l_Timer_0.Visible = true;
                            local v171 = v109.Rig:GetAttribute("BloodHuntDuration") or v109.Config.BloodHuntDuration;
                            local v172 = v109.Rig:GetAttribute("BloodHuntTimer") or v171;
                            l_Gradient_0.Color = v77(v172 / v109.Rig:GetAttribute("BloodHuntDuration"), Color3.new(1, 1, 1), Color3.new(0.1, 0.1, 0.1));
                            local v173 = tostring((math.floor(v172)));
                            v173 = string.rep("0", 2 - string.len(v173)) .. v173;
                            local v174 = tostring(v172 - math.floor(v172));
                            v174 = string.format("%.2f", v174);
                            l_Time_0.Text = ("%*:%*"):format(v173, (v174:sub(v174:len() - 1, v174:len())));
                            return;
                        end;
                    end;
                    local function v176() --[[ Line: 532 ]] --[[ Name: uiAppear ]]
                        -- upvalues: l_v150_0 (ref), v149 (copy), l_v151_0 (ref)
                        if l_v150_0 then
                            pcall(task.cancel, l_v150_0);
                        end;
                        l_v150_0 = nil;
                        v149.In:Play();
                        if l_v151_0 then
                            return;
                        else
                            l_v150_0 = task.delay(3, function() --[[ Line: 540 ]]
                                -- upvalues: v149 (ref)
                                v149.Out:Play();
                            end);
                            return;
                        end;
                    end;
                    local l_BloodStartMax_0 = v109.Config.BloodStartMax;
                    local l_BloodStartCount_0 = v109.Config.BloodStartCount;
                    l_Max_0.Text = tostring(l_BloodStartMax_0);
                    l_Count_0.Text = tostring(l_BloodStartCount_0);
                    l_Gradient_1.Color = v77(l_BloodStartCount_0 / l_BloodStartMax_0, Color3.new(1, 1, 1), Color3.new(0.1, 0.1, 0.1));
                    l_Gradient_0.Color = v77(0, Color3.new(1, 1, 1), Color3.new(0.1, 0.1, 0.1));
                    l_Timer_0.Visible = false;
                    l_Timer_0.Size = UDim2.fromScale(0, l_Timer_0.Size.Y.Scale);
                    v166();
                    v13:SetConnection("666UI", "REMOTE_EVENT", function(v179, ...) --[[ Line: 558 ]]
                        -- upvalues: l_v151_0 (ref), l_v157_0 (ref), l_Timer_0 (copy), v156 (copy), v10 (ref), v109 (copy), v0 (ref), l_TweenService_0 (ref), v163 (copy), v175 (copy), l_v158_0 (ref), l_RunService_0 (ref), v176 (copy), l_Time_0 (copy), l_Max_0 (copy), l_Count_0 (copy), l_Gradient_1 (copy), v77 (ref), v166 (copy)
                        local v180 = table.pack(...);
                        if v179 == "START" then
                            if l_v151_0 then
                                return;
                            else
                                if l_v157_0 then
                                    pcall(task.cancel, l_v157_0);
                                    l_v157_0 = nil;
                                end;
                                l_v151_0 = true;
                                l_Timer_0.Visible = true;
                                v156.In:Play();
                                v10:ToggleLockForAbilityIcon("BloodHunt", "Hunting", true);
                                for _, v182 in ipairs({
                                    "Character", 
                                    "Lighting"
                                }) do
                                    for _, v184 in ipairs(v109.Config.BloodHuntVisuals[v182]:GetChildren()) do
                                        local v185 = v184:Clone();
                                        local v186 = v0[v184.ClassName];
                                        if v186 then
                                            local v187 = {};
                                            for v188, v189 in pairs(v186) do
                                                v187[v188] = v184[v188];
                                                v185[v188] = v189;
                                            end;
                                            local v190 = l_TweenService_0:Create(v185, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), v187);
                                            local v191 = l_TweenService_0:Create(v185, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), v186);
                                            v190:Play();
                                            table.insert(v163, v191);
                                        end;
                                        table.insert(v109.BloodHuntEffects, v185);
                                        v185.Parent = v182 == "Character" and v109.Rig.PrimaryPart or game:GetService("Lighting");
                                    end;
                                end;
                                v175();
                                if l_v158_0 then
                                    l_v158_0:Disconnect();
                                end;
                                l_v158_0 = nil;
                                l_v158_0 = l_RunService_0.Heartbeat:Connect(v175);
                                v109.Hunting = true;
                                v176();
                            end;
                        elseif v179 == "END" then
                            if not l_v151_0 then
                                return;
                            else
                                l_v151_0 = false;
                                if l_v158_0 then
                                    l_v158_0:Disconnect();
                                end;
                                l_v158_0 = nil;
                                l_Time_0.Text = "TIME'S UP";
                                v10:ToggleLockForAbilityIcon("BloodHunt", "Hunting", false);
                                local v192 = v109.BloodHuntEffects or {};
                                for _, v194 in ipairs(v163) do
                                    v194:Play();
                                end;
                                for _, v196 in ipairs(v192) do
                                    game.Debris:AddItem(v196, 1.5);
                                end;
                                table.clear(v192);
                                table.clear(v163);
                                l_v157_0 = task.delay(1.5, function() --[[ Line: 633 ]]
                                    -- upvalues: v156 (ref), l_Timer_0 (ref)
                                    v156.Out:Play();
                                    task.wait(0.6);
                                    l_Timer_0.Visible = false;
                                end);
                                v109.Hunting = nil;
                                v176();
                            end;
                        elseif v179 == "BLOOD" then
                            local v197 = v180[1];
                            local v198 = v180[2];
                            l_Max_0.Text = tostring(v198);
                            l_Count_0.Text = tostring(v197);
                            l_Gradient_1.Color = v77(v197 / v198, Color3.new(1, 1, 1), Color3.new(0.1, 0.1, 0.1));
                            v109.Blood = v197;
                            v109.MaxBlood = v198;
                            v176();
                        end;
                        v166();
                    end);
                    local _ = {};
                    local v200 = {};
                    local v201 = 1;
                    table.insert(v109.ClientConnections, l_CollectionService_0:GetInstanceAddedSignal(v109.Player.Name .. "666Highlight"):Connect(function(v202) --[[ Line: 666 ]]
                        -- upvalues: v200 (copy)
                        v200[v202] = true;
                    end));
                    table.insert(v109.ClientConnections, l_CollectionService_0:GetInstanceRemovedSignal(v109.Player.Name .. "666Highlight"):Connect(function(v203) --[[ Line: 669 ]]
                        -- upvalues: v200 (copy)
                        v200[v203] = nil;
                    end));
                    v13:SetConnection(("%*666DisplayHeartbeat"):format(v109.Player.Name), "REMOTE_EVENT", function(...) --[[ Line: 674 ]]
                        -- upvalues: v109 (copy)
                        v109.Behavior.DisplayHeartbeat(v109, ...);
                    end);
                    v109.BloodOrbs = {};
                    l_RunService_0:BindToRenderStep("UpdateOrbs", 1, function() --[[ Line: 679 ]]
                        -- upvalues: v10 (ref), v109 (copy), v201 (ref)
                        local l_Character_0 = game.Players.LocalPlayer.Character;
                        local v205 = l_Character_0 and l_Character_0.PrimaryPart;
                        if not v10:IsAlive(l_Character_0) then
                            return;
                        else
                            for v206, v207 in pairs(v109.BloodOrbs) do
                                if not v206 or not v206.Parent or not v207.Mover then
                                    v109.BloodOrbs[v206] = nil;
                                else
                                    local l_Magnitude_1 = (v205.Position - v206.Position).Magnitude;
                                    local l_BloodOrbAttractRange_0 = v109.Config.BloodOrbAttractRange;
                                    local v210 = true;
                                    if v109.Blood < v109.MaxBlood then
                                        v210 = v109.Hunting;
                                    end;
                                    local l_Attribute_0 = v109.Rig:GetAttribute("NoBloodHunt");
                                    if l_BloodOrbAttractRange_0 < l_Magnitude_1 or v210 and not l_Attribute_0 then
                                        if v206.Anchored ~= true then
                                            v206.Anchored = true;
                                        end;
                                        local l_Mover_0 = v207.Mover;
                                        if l_Mover_0.Enabled ~= false then
                                            l_Mover_0.Enabled = false;
                                        end;
                                    else
                                        if v206.Anchored ~= false then
                                            v206.Anchored = false;
                                        end;
                                        local l_Mover_1 = v207.Mover;
                                        local l_Position_1 = l_Character_0.PrimaryPart.Position;
                                        if l_Mover_1.Position ~= l_Position_1 then
                                            l_Mover_1.Position = l_Position_1;
                                        end;
                                        l_Mover_1 = v207.Mover;
                                        if l_Mover_1.Enabled ~= true then
                                            l_Mover_1.Enabled = true;
                                        end;
                                        l_Mover_1 = v207.Mover;
                                        l_Position_1 = SixerBalance.OrbSpeed(v109.Config, l_Magnitude_1);
                                        if l_Mover_1.MaxVelocity ~= l_Position_1 then
                                            l_Mover_1.MaxVelocity = l_Position_1;
                                        end;
                                    end;
                                end;
                            end;
                            local v215 = l_Character_0 and l_Character_0:FindFirstChild("SpeedMultipliers") and l_Character_0.SpeedMultipliers:FindFirstChild("666ManicFixation");
                            if v215 then
                                if not v109.ManicLighting or not v109.ManicLighting.Parent then
                                    if v109.ManicLighting then
                                        v109.ManicLighting:Destroy();
                                    end;
                                    v109.ManicLighting = Instance.new("ColorCorrectionEffect", game.Lighting);
                                end;
                                local v216 = math.clamp((v215.Value - 1) / (v109.Config.ManicSpeed - 1), 0, 1);
                                for v217, v218 in pairs(v109.Config.ManicColorCorrectionProperties) do
                                    if typeof(v218) == "Color3" then
                                        local v219 = {};
                                        for _, v221 in ipairs({
                                            "R", 
                                            "G", 
                                            "B"
                                        }) do
                                            table.insert(v219, v10:Lerp(1, v218[v221], v216));
                                        end;
                                        v109.ManicLighting[v217] = Color3.new(v219[1], v219[2], v219[3]);
                                    else
                                        v109.ManicLighting[v217] = v10:Lerp(0, v218, v216);
                                    end;
                                end;
                                v201 = v215.Value;
                            end;
                            return;
                        end;
                    end);
                end;
            end;
            v13:SetConnection(("%*666ShockwaveHit"):format(v109.Player.Name), "REMOTE_EVENT", function() --[[ Line: 741 ]]
                -- upvalues: v109 (copy), v10 (ref), v17 (ref), l_TweenService_0 (ref), l_RunService_0 (ref), v9 (ref)
                local l_Position_2 = v109.Rig.PrimaryPart.Position;
                local l_CurrentCamera_0 = workspace.CurrentCamera;
                local v224 = 0;
                local function _() --[[ Line: 747 ]] --[[ Name: killTween ]]
                    -- upvalues: v109 (ref)
                    if v109.FocusTween then
                        v109.FocusTween:Pause();
                        v109.FocusTween:Destroy();
                        v109.FocusTween = nil;
                    end;
                end;
                if v109.FocusConnection then
                    v109.FocusConnection:Disconnect();
                    v109.FocusConnection = nil;
                end;
                if v109.FocusTween then
                    v109.FocusTween:Pause();
                    v109.FocusTween:Destroy();
                    v109.FocusTween = nil;
                end;
                v10:ApplyCameraShake(0.35, 0.75);
                local l_v10_FOVMultiplier_0 = v10:CreateFOVMultiplier(v17, 1, "666Shockwave");
                local v227 = l_TweenService_0:Create(l_v10_FOVMultiplier_0, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Value = 0.5
                });
                v227:Play();
                game.Debris:AddItem(l_v10_FOVMultiplier_0, 3);
                task.delay(0.12, function() --[[ Line: 761 ]]
                    -- upvalues: v227 (copy), l_TweenService_0 (ref), l_v10_FOVMultiplier_0 (copy)
                    v227:Pause();
                    l_TweenService_0:Create(l_v10_FOVMultiplier_0, TweenInfo.new(1.2000000000000002, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                        Value = 1
                    }):Play();
                end);
                v109.FocusConnection = l_RunService_0.RenderStepped:Connect(function(v228) --[[ Line: 767 ]]
                    -- upvalues: v224 (ref), v109 (ref), l_TweenService_0 (ref), l_CurrentCamera_0 (copy), l_Position_2 (copy)
                    v224 = v224 + v228;
                    if v224 > 0.8 then
                        if v109.FocusTween then
                            v109.FocusTween:Pause();
                            v109.FocusTween:Destroy();
                            v109.FocusTween = nil;
                        end;
                        v109.FocusConnection:Disconnect();
                        return;
                    else
                        if v109.FocusTween then
                            v109.FocusTween:Pause();
                            v109.FocusTween:Destroy();
                            v109.FocusTween = nil;
                        end;
                        v109.FocusTween = l_TweenService_0:Create(l_CurrentCamera_0, TweenInfo.new(math.clamp(v224 / 0.8, 0.1, 1) + 0.2), {
                            CFrame = CFrame.lookAt(l_CurrentCamera_0.CFrame.Position, l_Position_2)
                        });
                        v109.FocusTween:Play();
                        return;
                    end;
                end);
                v9:Play(v109.Config.Sounds.CryHit, {
                    Volume = 0.47, 
                    PlaybackSpeed = Random.new():NextNumber(0.9, 1.1), 
                    Parent = workspace
                });
            end);
            table.insert(v109.ClientConnections, workspace:GetAttributeChangedSignal("BloodHuntActive"):Connect(function() --[[ Line: 784 ]]
                -- upvalues: v10 (ref), v17 (ref), v109 (copy)
                local function _() --[[ Line: 785 ]] --[[ Name: isActive ]]
                    -- upvalues: v10 (ref), v17 (ref), v109 (ref)
                    return v10:IsAlive(v17.Character) and v17.Character.Parent == workspace.Players.Survivors and workspace:GetAttribute("BloodHuntActive") and v109 and v10:IsAlive(v109.Rig);
                end;
                if v10:IsAlive(v17.Character) and v17.Character.Parent == workspace.Players.Survivors and workspace:GetAttribute("BloodHuntActive") and v109 and v10:IsAlive(v109.Rig) then
                    if v17:GetAttribute("HuntVFXActive") then
                        return;
                    else
                        v17:SetAttribute("HuntVFXActive", true);
                        task.spawn(v109.Behavior.StartBloodHuntVFX, v109);
                        while task.wait() and v10:IsAlive(v17.Character) and v17.Character.Parent == workspace.Players.Survivors and workspace:GetAttribute("BloodHuntActive") and v109 and v10:IsAlive(v109.Rig) do

                        end;
                        v17:SetAttribute("HuntVFXActive", nil);
                        if v109 and v109.Behavior and v109.Behavior.EndBloodHuntVFX then
                            task.spawn(v109.Behavior.EndBloodHuntVFX, v109);
                        end;
                    end;
                end;
            end));
        end;
        return;
    end;
end;
v1.Destroyed = function(_, v231) --[[ Line: 808 ]] --[[ Name: Destroyed ]]
    -- upvalues: l_RunService_0 (copy), v13 (copy), v17 (copy)
    if l_RunService_0:IsServer() then
        local v232 = v231.BloodOrbs or {};
        for v233, _ in pairs(v232) do
            v233:Destroy();
        end;
        table.clear(v232);
        v231.BloodOrbs = nil;
        while workspace.Map:FindFirstChild(v231.Player.Name .. "BloodOrbContainer") do
            workspace.Map[v231.Player.Name .. "BloodOrbContainer"]:Destroy();
        end;
        v13:RemoveConnection((("%*666Shockwave"):format(v231.Player.Name)));
        local l_ipairs_0 = ipairs;
        local v236 = v231.ServerConnections or {};
        for _, v238 in l_ipairs_0(v236) do
            v238:Disconnect();
        end;
        return;
    else
        if l_RunService_0:IsClient() then
            local v239 = game.Players.LocalPlayer == v231.Player;
            if v231.Tail and v231.Tail.Destroy then
                v231.Tail:Destroy();
                v231.Tail = nil;
            end;
            if v231.OrbTransparencyConnection then
                v231.OrbTransparencyConnection:Disconnect();
            end;
            if v231.ManicLighting then
                v231.ManicLighting:Destroy();
            end;
            if v231.BloodHuntEffects then
                for _, v241 in ipairs(v231.BloodHuntEffects) do
                    game.Debris:AddItem(v241, 2);
                end;
            end;
            v231.BloodOrbs = nil;
            v13:RemoveConnection(("%*666ShockwaveHit"):format(v231.Player.Name), "REMOTE_EVENT");
            if v239 then
                v13:RemoveConnection("666UI", "REMOTE_EVENT");
                v13:RemoveConnection(("%*666DisplayHeartbeat"):format(v231.Player.Name), "REMOTE_EVENT");
                l_RunService_0:UnbindFromRenderStep("UpdateOrbs");
                l_RunService_0:UnbindFromRenderStep("666PursuitCharge");
                l_RunService_0:UnbindFromRenderStep("666PursuitPrepare");
                l_RunService_0:UnbindFromRenderStep("InfernalCryTransparency");
                v17.CameraMinZoomDistance = 0.5;
                v17.CameraMaxZoomDistance = 12;
            end;
            local l_ipairs_1 = ipairs;
            local v243 = v231.ClientConnections or {};
            for _, v245 in l_ipairs_1(v243) do
                v245:Disconnect();
            end;
            v231.ClientConnections = nil;
            v231.Behavior.EndBloodHuntVFX(v231);
        end;
        return;
    end;
end;
v1.OnExecution = function(_, v247, v248) --[[ Line: 871 ]] --[[ Name: OnExecution ]]
    local v249 = v248.Name == "Noob";
    local _ = v249 and 3.7 or 3;
    local function v252() --[[ Line: 877 ]] --[[ Name: decapitate ]]
        -- upvalues: v248 (copy), v249 (copy)
        local v251 = v248 and v248:FindFirstChild("Torso") and v248:FindFirstChild("Head") and v248.Torso:FindFirstChild("Neck");
        if v251 then
            v251.Enabled = false;
            v248.Head.CollisionGroup = "Ragdolls";
            v248.Head.Velocity = if v249 then Vector3.new(0, -25, 0, 0) else Vector3.new(math.random(-50, 50), 100, math.random(-50, 50));
        end;
    end;
    local v253 = require(game.ReplicatedStorage.Modules.Ragdolls);
    if v249 then
        task.delay(1.53, function() --[[ Line: 890 ]]
            -- upvalues: v247 (copy), v253 (copy), v248 (copy)
            local v254 = (-v247.Rig.PrimaryPart.CFrame.LookVector + Vector3.new(0, 0.5, 0, 0)) * 450;
            v253.AddProfile(v248, {
                AnchorDelay = true, 
                Velocity = v254, 
                Applied = os.clock() + 10
            });
            local l_Humanoid_1 = v248:FindFirstChild("Humanoid");
            if l_Humanoid_1 then
                l_Humanoid_1.BreakJointsOnDeath = false;
                l_Humanoid_1.Health = 0;
            end;
        end);
        task.delay(2.4, v252);
        task.delay(3.22, function() --[[ Line: 900 ]]
            -- upvalues: v248 (copy)
            v248.PrimaryPart.Anchored = false;
        end);
        return;
    else
        v247.Rig:SetAttribute("TailPhysicsEnabled", false);
        delay(3, function() --[[ Line: 905 ]]
            -- upvalues: v247 (copy)
            v247.Rig:SetAttribute("TailPhysicsEnabled", true);
        end);
        local v256 = v247.Rig.PrimaryPart.CFrame.LookVector * -300 + v247.Rig.PrimaryPart.CFrame.RightVector * -60;
        v253.AddProfile(v248, {
            AnchorDelay = true, 
            Velocity = v256, 
            Applied = os.clock() + 10
        });
        task.delay(1.8, function() --[[ Line: 913 ]]
            -- upvalues: v248 (copy), v252 (copy)
            local l_Humanoid_2 = v248:FindFirstChild("Humanoid");
            local l_PrimaryPart_1 = v248.PrimaryPart;
            if l_Humanoid_2 then
                l_Humanoid_2.BreakJointsOnDeath = false;
                l_Humanoid_2.Health = 0;
                v252();
                task.wait(0.65);
                l_PrimaryPart_1.Anchored = false;
                return;
            else
                return;
            end;
        end);
        return;
    end;
end;
v1.OnIntroduction = function(_, _, v261, v262) --[[ Line: 932 ]] --[[ Name: OnIntroduction ]]
    -- upvalues: v10 (copy)
    local _ = v10:CreateFOVMultiplier(game.Players.LocalPlayer, 0.5714285714285714, "JohnDoeIntroScene", v262);
    v261:ScaleTo(1);
end;
v1.OnVictory = function(_, v265, v266, v267, v268) --[[ Line: 938 ]] --[[ Name: OnVictory ]]
    -- upvalues: l_RunService_0 (copy), v10 (copy), l_TweenService_0 (copy)
    local l_Players_0 = game:GetService("Players");
    if v265 == "Start" then
        v267:ScaleTo(1);
        local _ = v266.Config.OutroFrameData;
        local _ = v266.Cache.VictoryKillerTrack;
        local _ = v266.Cache.VictoryCameraTrack;
        local _ = {};
        l_Players_0.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
        local v274 = l_RunService_0.RenderStepped:Connect(function() --[[ Line: 957 ]]
            workspace.CurrentCamera.FieldOfView = 25;
        end);
        task.delay(v268, function() --[[ Line: 961 ]]
            -- upvalues: v274 (copy)
            v274:Disconnect();
        end);
        v10:PlayDummyCutsceneAnimations(v266, v268, "Victory");
        task.spawn(function() --[[ Line: 969 ]]
            -- upvalues: l_Players_0 (copy), l_TweenService_0 (ref)
            local function _() --[[ Line: 970 ]] --[[ Name: check ]]
                -- upvalues: l_Players_0 (ref)
                return l_Players_0.LocalPlayer:GetAttribute("FOVMultipliersDisabled");
            end;
            task.wait(1.9166666666666667);
            if not l_Players_0.LocalPlayer:GetAttribute("FOVMultipliersDisabled") then
                return;
            else
                local v276 = Instance.new("ColorCorrectionEffect", game.Lighting);
                v276.Name = "666Effect";
                l_TweenService_0:Create(v276, TweenInfo.new(0.1), {
                    Brightness = 0.12, 
                    Contrast = 0.2
                }):Play();
                task.wait(0.08333333333333333);
                if not l_Players_0.LocalPlayer:GetAttribute("FOVMultipliersDisabled") then
                    return;
                else
                    l_TweenService_0:Create(v276, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Brightness = 0, 
                        Contrast = 0
                    }):Play();
                    task.wait(1);
                    if not l_Players_0.LocalPlayer:GetAttribute("FOVMultipliersDisabled") then
                        return;
                    else
                        l_TweenService_0:Create(v276, TweenInfo.new(0.48333333333333334, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
                            Brightness = 0.35, 
                            Contrast = 0.9, 
                            Saturation = -0.5
                        }):Play();
                        task.wait(0.48333333333333334);
                        if not l_Players_0.LocalPlayer:GetAttribute("FOVMultipliersDisabled") then
                            return;
                        else
                            local v277 = {
                                {
                                    Brightness = 1, 
                                    Contrast = 0.4, 
                                    Saturation = 1, 
                                    TintColor = Color3.new(1, 0, 0)
                                }, 
                                {
                                    Brightness = 0.2, 
                                    Contrast = -0.4, 
                                    Saturation = -1
                                }, 
                                {
                                    Brightness = 0.5, 
                                    Contrast = 0.4, 
                                    Saturation = 0.4
                                }, 
                                {
                                    Brightness = -2, 
                                    Contrast = -2, 
                                    Saturation = -1, 
                                    TintColor = Color3.new(1, 1, 1)
                                }
                            };
                            for _, v279 in ipairs(v277) do
                                l_TweenService_0:Create(v276, TweenInfo.new(0.05), v279):Play();
                                task.wait(0.05);
                                if not l_Players_0.LocalPlayer:GetAttribute("FOVMultipliersDisabled") then
                                    return;
                                end;
                            end;
                            return;
                        end;
                    end;
                end;
            end;
        end);
        return;
    else
        if v265 == "End" then
            l_Players_0.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
        end;
        return;
    end;
end;
v1.OnStunnedAbsolute = function(_, _) end;
v1.Abilities = {
    ["Carving Slash"] = {
        Name = "Carving Slash", 
        Icon = "rbxassetid://133652393566679", 
        LayoutOrder = 1, 
        KeybindType = "MainAbility", 
        Recharge = 8, 
        Charges = 1, 
        ChargesDisabled = true, 
        Sensitive = true, 
        Cooldown = 2, 
        Callback = function(v282, v283) --[[ Line: 1050 ]] --[[ Name: Callback ]]
            -- upvalues: l_RunService_0 (copy), v9 (copy), v11 (copy), v10 (copy), v12 (copy), v13 (copy), l_TweenService_0 (copy), v14 (copy), v85 (copy)
            local v284 = ("%*666BiteCancel"):format(v282.Player.Name);
            if l_RunService_0:IsServer() then
                local v285 = v282.Behavior.Abilities["Carving Slash"];
                local v286 = false;
                if v285.CurrentCharges > 0 then
                    v286 = v282.Blood >= v282.Config.EviscerateBlood;
                end;
                local v287 = false;
                v282.AbilitiesDisabled = true;
                v282.Cache.SlashNormal:Play();
                task.delay(0.2, function() --[[ Line: 1061 ]]
                    -- upvalues: v9 (ref), v282 (copy)
                    v9:Play(v282.Config.Sounds.Swing, {
                        Parent = v282.Rig.PrimaryPart, 
                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025), 
                        Volume = 0.25
                    });
                end);
                task.delay(v282.Config.SlashWindup, function() --[[ Line: 1066 ]]
                    -- upvalues: v11 (ref), v282 (copy), v10 (ref), v9 (ref), v12 (ref), v286 (ref)
                    local _ = v11:CreateHitbox(v282.Player, { AbilityType = "MainAbility", IsProjectile = false, 
                        Size = Vector3.new(5, 7, 9.25, 0), 
                        CFrameOffset = CFrame.new(0, -1, -3.75), 
                        Damage = v282.Config.SlashDamage, 
                        Time = v282.Config.SlashLinger, 
                        Knockback = 2, 
                        HitMultiple = true, 
                        ExecuteOnKill = true, 
                        Connections = {
                            Hit = function(v288, v289) --[[ Line: 1078 ]] --[[ Name: Hit ]]
                                -- upvalues: v10 (ref), v9 (ref), v282 (ref), v12 (ref), v286 (ref)
                                v10:CreateSpeedMultiplier(v288, 1.5, "HitSpeedBonus", 1.25);
                                if v289 then
                                    v9:Play(v282.Config.Sounds.Hit, {
                                        Parent = v282.Rig.PrimaryPart, 
                                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025), 
                                        Volume = 0.25
                                    });
                                end;
                                local v290 = false;
                                local v291 = v282.Highlights[v288];
                                if v291 then
                                    local v292 = os.clock() - v291[1];
                                    local v293 = v291[2] - v292;
                                    v290 = v291[3];
                                    if v293 > 0.5 then
                                        v282.Behavior.Highlight(v282, v288, v293 / (v290 and 100 or 2));
                                    end;
                                end;
                                if v288:IsDescendantOf(workspace.Players.Survivors) and not v12:PlayerHasStatus(v288, "Slateskin") then
                                    v282.Behavior.GiveBlood(v282, v282.Config.SlashBloodOnHit * (v290 and 2 or 1));
                                end;
                                v286 = v282.Blood >= v282.Config.EviscerateBlood;
                            end
                        }
                    });
                end);
                if v286 then
                    local v295 = os.clock();
                    local function v296() --[[ Line: 1114 ]] --[[ Name: cancel ]]
                        -- upvalues: v287 (ref), v13 (ref), v284 (copy), v282 (copy), v295 (copy)
                        if v287 then
                            return;
                        else
                            v287 = true;
                            v13:RemoveConnection(v284, "REMOTE_EVENT");
                            task.delay(math.clamp(v282.Config.SlashBiteTime - (os.clock() - v295), 0.02, v282.Config.SlashBiteTime), function() --[[ Line: 1119 ]]
                                -- upvalues: v282 (ref)
                                v282.AbilitiesDisabled = false;
                            end);
                            return;
                        end;
                    end;
                    v13:SetConnection(v284, "REMOTE_EVENT", function(v297) --[[ Line: 1124 ]]
                        -- upvalues: v282 (copy), v296 (copy)
                        if v297 ~= v282.Player then
                            v297:Kick("no");
                            return;
                        else
                            if v282.BiteThread then
                                pcall(task.cancel, v282.BiteThread);
                                v282.BiteThread = nil;
                            end;
                            v296();
                            return;
                        end;
                    end);
                    if v282.BiteThread then
                        task.cancel(v282.BiteThread);
                        v282.BiteThread = nil;
                    end;
                    v282.BiteThread = task.delay(v282.Config.SlashBiteTime, function() --[[ Line: 1140 ]]
                        -- upvalues: v287 (ref), v282 (copy), v285 (copy), v296 (copy), v13 (ref), v284 (copy), v9 (ref), v10 (ref), l_TweenService_0 (ref), v11 (ref), v12 (ref), v14 (ref), v85 (ref)
                        if v287 or v282.AbilityDisablers.Execution or v282.Blood < v282.Config.EviscerateBlood or v285.CurrentCharges < 1 or not v282.Rig.PrimaryPart then
                            v296();
                            return;
                        else
                            task.delay(v282.Config.SlashBiteTime, function() --[[ Line: 1147 ]]
                                -- upvalues: v282 (ref)
                                v282.AbilitiesDisabled = false;
                            end);
                            v282.Cache.SlashPower:Play(nil, 0.7, nil);
                            v282.Behavior.GiveBlood(v282, -v282.Config.EviscerateBlood);
                            v13:RemoveConnection(v284, "REMOTE_EVENT");
                            task.delay(0.4, function() --[[ Line: 1157 ]]
                                -- upvalues: v9 (ref), v282 (ref)
                                v9:Play(v282.Config.Sounds.Chomp, {
                                    Parent = v282.Rig.PrimaryPart, 
                                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025), 
                                    Volume = 0.88
                                });
                            end);
                            v282:IncrementCharges("Carving Slash", -1, 1);
                            v282:SetCooldownOf("Carving Slash", 1.75);
                            local l_v10_SpeedMultiplier_0 = v10:CreateSpeedMultiplier(v282.Rig, v282.Config.EviscerateBiteForce, "666EvisLunge", 0.65);
                            l_TweenService_0:Create(l_v10_SpeedMultiplier_0, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                Value = 1
                            }):Play();
                            task.delay(v282.Config.EviscerateWindup, function() --[[ Line: 1169 ]]
                                -- upvalues: v11 (ref), v282 (ref), v10 (ref), v9 (ref), v12 (ref), v14 (ref), v85 (ref), l_TweenService_0 (ref)
                                local v299 = true;
                                local v300 = 0;
                                local _ = v11:CreateHitbox(v282.Player, { AbilityType = "MainAbility", IsProjectile = false, 
                                    Size = Vector3.new(7, 6.75, 7, 0), 
                                    CFrameOffset = CFrame.new(0, -1, -4.25), 
                                    Damage = v282.Config.EviscerateDamage, 
                                    Time = v282.Config.EviscerateLinger, 
                                    Knockback = 2, 
                                    HitMultiple = true, 
                                    ExecuteOnKill = true, 
                                    Connections = {
                                        Hit = function(v301) --[[ Line: 1183 ]] --[[ Name: Hit ]]
                                            -- upvalues: v10 (ref), v300 (ref), v299 (ref), v282 (ref), v9 (ref), v12 (ref), v14 (ref), v85 (ref)
                                            v10:CreateSpeedMultiplier(v301, 1.65, "HitSpeedBonus", 1.25);
                                            v300 = v300 + 1;
                                            if v299 then
                                                local _, v303 = v282.Behavior.IsHighlighted(v282, v301);
                                                if v303 then
                                                    v282.Behavior.Highlight(v282, v301, 0.1);
                                                end;
                                                v282.Behavior.GiveBlood(v282, v282.Config.EviscerateBloodOnHit * (v303 and 2 or 1));
                                                v9:Play(v282.Config.Sounds.Hit, {
                                                    Parent = v282.Rig.PrimaryPart, 
                                                    PlaybackSpeed = Random.new():NextNumber(0.975, 1.025), 
                                                    Volume = 0.25
                                                });
                                                v282:AddRecharge("Carving Slash", 4);
                                            end;
                                            v299 = false;
                                            if v301:IsDescendantOf(workspace.Players.Survivors) and not v12:PlayerHasStatus(v301, "Hemmorhage") and not v12:PlayerHasStatus(v301, "Slateskin") then
                                                v14:IncrementActorStats(v282.Player, {
                                                    Action = "Hemmorhaged Survivor with Eviscerate", 
                                                    RewardType = "EasyKillerAction"
                                                });
                                                v85(v282, v301);
                                            end;
                                        end, 
                                        Ended = function() --[[ Line: 1209 ]] --[[ Name: Ended ]]
                                            -- upvalues: v300 (ref), v12 (ref), v282 (ref)
                                            SixerBalance.EviscerateRecovery(v282, v300 > 0);
                                        end
                                    }
                                });
                                task.wait(0.1);
                                local l_v10_SpeedMultiplier_1 = v10:CreateSpeedMultiplier(v282.Rig, 1, "666EvisSlow", 0.7);
                                l_TweenService_0:Create(l_v10_SpeedMultiplier_1, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                    Value = 0.75
                                }):Play();
                                task.wait(0.2);
                                l_TweenService_0:Create(l_v10_SpeedMultiplier_1, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                    Value = 1
                                }):Play();
                            end);
                            return;
                        end;
                    end);
                else
                    task.delay(v282.Config.SlashBiteTime, function() --[[ Line: 1229 ]]
                        -- upvalues: v282 (copy)
                        v282.AbilitiesDisabled = false;
                    end);
                end;
                return v286;
            else
                if l_RunService_0:IsClient() and v283 then
                    local v306 = false;
                    local _ = os.clock();
                    do
                        local l_v306_0 = v306;
                        local v309 = l_RunService_0.Heartbeat:Connect(function() --[[ Line: 1241 ]]
                            -- upvalues: l_v306_0 (ref), v282 (copy), v13 (ref), v284 (copy)
                            if l_v306_0 then
                                return;
                            else
                                if not v282.HeldAbilities["Carving Slash"] then
                                    l_v306_0 = true;
                                    v13:FireServerConnection(v284, "REMOTE_EVENT");
                                end;
                                return;
                            end;
                        end);
                        task.delay(v282.Config.SlashBiteTime, v309.Disconnect, v309);
                    end;
                end;
                return;
            end;
        end
    }, 
    DemonicPursuit = {
        LayoutOrder = 2, 
        Icon = "rbxassetid://112820220795591", 
        KeybindType = "AltAbility1", 
        FlavorText = "[Hold]", 
        Cooldown = 30, 
        Callback = function(v310, _) --[[ Line: 1262 ]] --[[ Name: Callback ]]
            -- upvalues: l_RunService_0 (copy), v10 (copy), v9 (copy), v13 (copy), v11 (copy), v14 (copy), v16 (copy), v1 (copy), v12 (copy), v85 (copy), l_ReplicatedStorage_0 (copy), v8 (copy), v58 (copy)
            local l_PursuitHold_0 = v310.Config.PursuitHold;
            local v313 = v310.Player.Name .. "666Dash";
            local v314 = v310.Player.Name .. "666Crashed";
            local v315 = RaycastParams.new();
            v315.FilterDescendantsInstances = {
                workspace.Players
            };
            v315.FilterType = Enum.RaycastFilterType.Exclude;
            v315.CollisionGroup = "Killers";
            v315.RespectCanCollide = true;
            if l_RunService_0:IsServer() then
                v310.AbilitiesDisabled = true;
                v310.Rig:SetAttribute("PursuitState", "Charging");
                v310.Rig:SetAttribute("PursuitSpeed", nil);
                task.spawn(function() --[[ Line: 1280 ]]
                    -- upvalues: v310 (copy), v10 (ref), v9 (ref), v13 (ref), v313 (copy), v314 (copy), l_RunService_0 (ref), l_PursuitHold_0 (copy), v11 (ref), v14 (ref), v16 (ref), v1 (ref), v315 (copy), v12 (ref), v85 (ref), l_ReplicatedStorage_0 (ref)
                    local l_PrimaryPart_2 = v310.Rig.PrimaryPart;
                    local v317 = os.clock();
                    local v318 = false;
                    local v319 = false;
                    local _ = v310.Rig.Humanoid;
                    local v321 = nil;
                    local pursuitMissStarted;
                    local v322 = nil;
                    local l_v10_SpeedMultiplier_2 = v10:CreateSpeedMultiplier(v310.Player, 0.01, "666PursuitStart", 5);
                    local v324 = v9:Play(v310.Config.Sounds.DemonicPursuitPrepare, {
                        Parent = l_PrimaryPart_2, 
                        Volume = 1.25
                    });
                    v9:Play(v310.Config.Sounds.DemonicPursuitPrepareWARN, {
                        Parent = v310.Rig.PrimaryPart, 
                        PlaybackSpeed = Random.new():NextNumber(0.975, 1.025), 
                        Volume = 1.25, 
                        RollOffMaxDistance = 67
                    });
                    v13:SetConnection(v313, "REMOTE_EVENT", function(v325) --[[ Line: 1293 ]]
                        -- upvalues: v310 (ref), v318 (ref)
                        if v325 ~= v310.Player then
                            v325:Kick("no");
                            return;
                        else
                            v318 = true;
                            return;
                        end;
                    end);
                    local v326 = false;
                    v13:SetConnection(v314, "REMOTE_EVENT", function(v327, v328) --[[ Line: 1299 ]]
                        -- upvalues: v310 (ref), v321 (ref), v326 (ref), v9 (ref), l_PrimaryPart_2 (copy)
                        if v327 ~= v310.Player then
                            v327:Kick("no");
                            return;
                        elseif v321 then
                            return;
                        elseif v326 then
                            return;
                        else
                            v326 = true;
                            pursuitMissStarted = os.clock();
                            v9:Play(v310.Config.Sounds[v328], {
                                Parent = l_PrimaryPart_2, 
                                Volume = 0.8
                            });
                            task.delay(0.16, function() --[[ Line: 1308 ]]
                                -- upvalues: v321 (ref), v328 (copy)
                                if not v321 then
                                    v321 = v328;
                                end;
                            end);
                            return;
                        end;
                    end);
                    repeat
                        l_RunService_0.Heartbeat:Wait();
                        v319 = v310.Rig:GetAttribute("Stunned");
                    until v318 and os.clock() - v317 >= l_PursuitHold_0.Min or os.clock() - v317 >= l_PursuitHold_0.Max or v319;
                    v13:RemoveConnection(v313, "REMOTE_EVENT");
                    l_v10_SpeedMultiplier_2:Destroy();
                    v324:Destroy();
                    if v319 then
                        v310.Rig:SetAttribute("PursuitState", "Cancelled");
                        v310.AbilitiesDisabled = false;
                        return;
                    else
                        v310.Rig:SetAttribute("PursuitState", "Dashing");
                        local v329 = math.clamp(os.clock() - v317, l_PursuitHold_0.Min, l_PursuitHold_0.Max);
                        local v330 = SixerBalance.PursuitDamage(v310.Config, v329);
                        v9:Play(v310.Config.Sounds.DemonicPursuitLunge, {
                            Parent = l_PrimaryPart_2, 
                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025), 
                            Volume = 0.88
                        });
                        local l_v10_SpeedMultiplier_3 = v10:CreateSpeedMultiplier(v310.Player, 20, "666Pursuit", 99);
                        local v332 = nil;
                        v322 = v11:CreateHitbox(v310.Player, {
                            Size = Vector3.new(7, 14, 7, 0), 
                            CFrameOffset = CFrame.new(0, -3, -2.25), 
                            Damage = 0, 
                            Time = 99, 
                            Knockback = 0, 
                            HitMultiple = true, 
                            Connections = {
                                Hit = function(v333, _) --[[ Line: 1356 ]] --[[ Name: Hit ]]
                                    -- upvalues: v332 (ref), v10 (ref), v322 (ref), v321 (ref), v9 (ref), v310 (ref), l_PrimaryPart_2 (copy), v14 (ref), v329 (copy), l_PursuitHold_0 (ref), v16 (ref), v1 (ref), v317 (copy), v330 (ref), v315 (ref), v12 (ref), v85 (ref), l_ReplicatedStorage_0 (ref), l_RunService_0 (ref), v11 (ref)
                                    if v332 then
                                        return;
                                    elseif not v10:GetEntityType(v333) then
                                        return;
                                    else
                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;
                                        v321 = "Hit";
                                        v9:Play(v310.Config.Sounds.Hit, {
                                            Parent = l_PrimaryPart_2, 
                                            Volume = 0.8
                                        });
                                        v14:IncrementActorStats(v310.Player, {
                                            Action = "Landed Demonic Pursuit", 
                                            RewardType = "RegularKillerAction"
                                        });
                                        if v329 >= l_PursuitHold_0.Max then
                                            v16:QueryAchievement("G666Jumpscare", v310.Player, {
                                                hitCharacter = v333
                                            });
                                        end;
                                        local l_Cooldown_0 = v1.Abilities.DemonicPursuit.Cooldown;
                                        local v336 = 0;
                                        for _, v338 in pairs(v310.Highlights) do
                                            if os.clock() - v338[1] <= v338[2] then
                                                v336 = v336 + v310.Config.PursuitCooldownReductionPerHighlight;
                                            end;
                                        end;
                                        v310:SetCooldownOf("DemonicPursuit", (math.clamp(l_Cooldown_0 - (os.clock() - v317) - v336, 2, l_Cooldown_0)));
                                        v330 = SixerBalance.PursuitDamage(v310.Config, v329, v310.Hunting, v333:FindFirstChildOfClass("Humanoid"));
                                        local l_v310_Pivot_0 = v310:GetPivot();
                                        local l_Position_3 = l_v310_Pivot_0.Position;
                                        local v344 = workspace:Spherecast(l_v310_Pivot_0.Position, 1, Vector3.new(0, -25, 0, 0), v315);
                                        local v345 = v344 and v344.Position + Vector3.new(0, 5.206999778747559, 0, 0) or l_Position_3;
                                        v310:PivotTo(CFrame.new(v345));
                                        if not v12:PlayerHasStatus(v333, "Slateskin") then
                                            v85(v310, v333);
                                        end;
                                        v310.Rig.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
                                        require(l_ReplicatedStorage_0.Modules.Ragdolls).AddProfile(v332, {
                                            AnchorDelay = true, 
                                            Applied = os.clock() + 4
                                        });
                                        v10:GiveInvincible(v310.Rig, "DemonicPursuit");
                                        v10:SetUpCutscene(v310.Rig, v332, CFrame.new(0, 1.8, 0), "DemonicPursuit");
                                        local v346 = v10:LoadAnimationFromID(v332, v310.Config.Animations.DemonicPursuitCutscene.Victim, true);
                                        v346:Play(0.05);
                                        v346.Priority = Enum.AnimationPriority.Action4;
                                        v310.Cache.PursuitCutscene.Priority = Enum.AnimationPriority.Action4;
                                        v310.Cache.PursuitCutscene:Play(0);
                                        v310.Cache.PursuitCutscene.TimePosition = v346.TimePosition;
                                        v9:Play(v310.Config.Sounds.DemonicPursuitCutscene, {
                                            Parent = v310.Rig.PrimaryPart, 
                                            PlaybackSpeed = Random.new():NextNumber(0.975, 1.025), 
                                            Volume = 0.88
                                        });
                                        task.delay(2.55, function() --[[ Line: 1427 ]]
                                            -- upvalues: v310 (ref)
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");
                                        end);
                                        local v347 = {
                                            [35] = {
                                                Damage = v330 / 5, 
                                                Orb = true
                                            }, 
                                            [53] = {
                                                Damage = v330 / 5, 
                                                Orb = true
                                            }, 
                                            [73] = {
                                                Damage = v330 / 5, 
                                                Orb = true
                                            }, 
                                            [95] = {
                                                Damage = v330 / 5, 
                                                Orb = true
                                            }, 
                                            [122] = {
                                                Damage = v330 / 5, 
                                                Smack = true
                                            }
                                        };
                                        local _, v349 = v310.Behavior.IsHighlighted(v310, v333);
                                        if v349 then
                                            v310.Behavior.Highlight(v310, v333, 0.1);
                                        end;
                                        local v350 = false;
                                        local v351 = nil;
                                        v351 = l_RunService_0.Heartbeat:Connect(function() --[[ Line: 1449 ]]
                                            -- upvalues: v347 (copy), v310 (ref), v11 (ref), v333 (copy), v332 (ref), v346 (copy), v10 (ref), v350 (ref), v349 (copy), v351 (ref)
                                            for v352, v353 in pairs(v347) do
                                                if v310.Cache.PursuitCutscene.TimePosition >= v352 / 60 then
                                                    v11:CreateHitbox(v310.Player, {
                                                        Size = Vector3.new(5, 6, 5, 0), 
                                                        CFrame = (v333 and v333.PrimaryPart and v333.PrimaryPart.CFrame or v310.Rig.PrimaryPart.CFrame) * CFrame.new(0, 0, -2) - Vector3.new(0, 2, 0, 0), 
                                                        Damage = v353.Damage, 
                                                        Time = 0.1, 
                                                        Knockback = 0, 
                                                        HitMultiple = true
                                                    });
                                                    if v353.Smack and v332 then
                                                        v346:Stop(0);
                                                        local l_Unit_2 = (-v310.Rig.PrimaryPart.CFrame.RightVector + v310.Rig.PrimaryPart.CFrame.LookVector / 3).Unit;
                                                        v10:ToggleAnchored(v332, "DemonicPursuit", false);
                                                        v10:RagdollLaunch(v310, v332, (l_Unit_2 + Vector3.new(0, 0.30000001192092896, 0, 0)) * 125);
                                                    elseif v353.Orb then
                                                        local v355 = v350 and "L" or "R";
                                                        v350 = not v350;
                                                        v310.Behavior.EmitVFX(v310, "GroundMark" .. v355);
                                                        v310.Behavior.EmitVFX(v310, "Slash" .. v355);
                                                        v310.Behavior.GiveBlood(v310, 5 * (v349 and 2 or 1));
                                                    end;
                                                    v347[v352] = nil;
                                                end;
                                            end;
                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;
                                            task.delay(5, function() --[[ Line: 1489 ]]
                                                -- upvalues: v351 (ref)
                                                if v351 then
                                                    v351:Disconnect();
                                                    v351 = nil;
                                                end;
                                            end);
                                        end);
                                        return;
                                    end;
                                end
                            }
                        });
                        while v10:IsAlive(v310.Rig) and not v321 do
                            l_RunService_0.Heartbeat:Wait();
                        end;
                        if not v10:IsAlive(v310.Rig) then
                            return;
                        else
                            if v322 then
                                v322:Cancel();
                            end;
                            local v356 = v310.Config[("Pursuit%*Endlag"):format(v321)] or v310.Config.PursuitEndlag;
                            if v321 ~= "Hit" then v356 = SixerBalance.RemainingEndlag(v356, pursuitMissStarted, os.clock()); end;
                            if v321 == "Hit" then
                                v356 = v356 + (v310.Cache.PursuitCutscene.Length + 0.2);
                            end;
                            v13:RemoveConnection(v314, "REMOTE_EVENT");
                            v310.Rig:SetAttribute("PursuitState", nil);
                            v10:CreateSpeedMultiplier(v310.Player, 0.5, "666Pursuit", math.max(0, v356 - 0.2), true);
                            l_v10_SpeedMultiplier_3:Destroy();
                            task.wait(v356);
                            v310.AbilitiesDisabled = false;
                            if v321 == "Hit" then
                                v310.Rig.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0, 0);
                                v10:ToggleAnchored(v310.Rig, "DemonicPursuit", false);
                                task.wait(0.35);
                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");
                            end;
                            return;
                        end;
                    end;
                end);
                return;
            else
                if l_RunService_0:IsClient() then
                    v13:FireConnection("DisableSprinting", "666Pursuit", true);
                    v310.Rig:SetAttribute("FootstepsMuted", true);
                    v310.Animations.DemonicPursuitStart:Play(0.1);
                    v310.Animations.DemonicPursuitLoop:Play(0.12);
                    task.spawn(function() --[[ Line: 1555 ]]
                        -- upvalues: v310 (copy), v8 (ref), l_RunService_0 (ref), l_PursuitHold_0 (copy), v58 (ref), v315 (copy), v13 (ref), v313 (copy), v314 (copy), v10 (ref)
                        local v357 = workspace.Gravity * v310.Config.PursuitGravity;
                        local v358 = false;
                        local l_PrimaryPart_3 = v310.Rig.PrimaryPart;
                        local l_Humanoid_5 = v310.Rig.Humanoid;
                        local l_CurrentCamera_1 = workspace.CurrentCamera;
                        local l_PursuitMinAngle_0 = v310.Config.PursuitMinAngle;
                        local l_PursuitHorizontalPenalty_0 = v310.Config.PursuitHorizontalPenalty;
                        local v364 = {};
                        local v365 = {};
                        for _, v367 in ipairs(v310.Rig:GetDescendants()) do
                            if (v367:IsA("BasePart") or v367:IsA("Decal")) and v367.Transparency < 0.9 then
                                table.insert(v364, v367);
                            elseif (v367:IsA("ParticleEmitter") or v367:IsA("Beam")) and v367.Enabled then
                                table.insert(v365, v367);
                                v367.Enabled = false;
                            end;
                        end;
                        local v368 = Instance.new("Beam", workspace);
                        local v369 = Instance.new("Attachment", workspace.Terrain);
                        local v370 = Instance.new("Attachment", workspace.Terrain);
                        v368.Attachment0 = v369;
                        v368.Attachment1 = v370;
                        v368.Segments = 40;
                        v368.Width0 = 1.2;
                        v368.Width1 = 0.35;
                        v368.Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 1), 
                            NumberSequenceKeypoint.new(0.5, 0), 
                            NumberSequenceKeypoint.new(1, 0)
                        });
                        v368.LightInfluence = 0;
                        v368.Brightness = 10;
                        v368.Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)), 
                            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 0)), 
                            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                        });
                        v368.ZOffset = 2;
                        local v371 = v310.Config.PursuitLandVFX:Clone();
                        v371.Parent = v370;
                        v370.Visible = true;
                        local v372 = 0;
                        local l_Unit_3 = (l_CurrentCamera_1.CFrame.LookVector * Vector3.new(1, 0, 1, 0)).Unit;
                        local v374 = 0;
                        local v375 = math.clamp((math.deg((vector.angle(Vector3.new(-0, -1, -0, -0), l_CurrentCamera_1.CFrame.LookVector))) - 90) * 1.1, 0, 80);
                        local v376 = os.clock();
                        if v375 < l_PursuitMinAngle_0 then
                            v375 = 0;
                        end;
                        local v377 = v374 * (v375 / 90);
                        local v378 = v374 * ((90 - math.min(v375 * l_PursuitHorizontalPenalty_0, 80)) / 90);
                        local v379 = 0;
                        v8.StaminaCap = v8.Stamina;
                        l_RunService_0:BindToRenderStep("666PursuitPrepare", Enum.RenderPriority.Character.Value + 1, function() --[[ Line: 1611 ]]
                            -- upvalues: v376 (copy), v379 (ref), l_CurrentCamera_1 (copy), l_Humanoid_5 (copy), l_Unit_3 (ref), v374 (ref), v310 (ref), l_PursuitHold_0 (ref), v375 (ref), l_PursuitMinAngle_0 (copy), v377 (ref), v378 (ref), l_PursuitHorizontalPenalty_0 (copy), v368 (copy), v369 (copy), v370 (copy), v371 (copy), v58 (ref), v357 (copy), v315 (ref), v372 (ref), v364 (copy)
                            local v380 = os.clock() - v376;
                            local v381 = v380 - v379;
                            local v382 = vector.normalize(l_CurrentCamera_1.CFrame.LookVector * Vector3.new(1, 0, 1, 0));
                            if v382 ~= v382 or not l_Humanoid_5 then
                                return;
                            else
                                l_Humanoid_5:Move(v382);
                                l_Unit_3 = (l_CurrentCamera_1.CFrame.LookVector * Vector3.new(1, 0, 1, 0)).Unit;
                                v374 = (v310.Config.PursuitBaseSpeed + (v310.Config.PursuitMaxSpeed - v310.Config.PursuitBaseSpeed) * (v380 / l_PursuitHold_0.Max)) * v310.Config.Speed;
                                v375 = math.clamp((math.deg((vector.angle(Vector3.new(-0, -1, -0, -0), l_CurrentCamera_1.CFrame.LookVector))) - 90) * 1.1, 0, 80);
                                if v375 < l_PursuitMinAngle_0 then
                                    v375 = 0;
                                end;
                                v377 = v374 * (v375 / 90);
                                v378 = v374 * ((90 - math.min(v375 * l_PursuitHorizontalPenalty_0, 80)) / 90);
                                local v383 = Vector3.new(0, 1, 0, 0) * (v310.Rig.CollisionHitbox.Size.Y / 1.6);
                                if v375 == 0 then
                                    local l_CFrame_0 = v310.Rig.PrimaryPart.CFrame;
                                    local v385 = CFrame.new(l_CFrame_0.Position, l_CFrame_0.Position + l_Unit_3) * CFrame.new(0, 0, -(v374 * v310.Config.PursuitLength)) - v383;
                                    local v386 = 0;
                                    local v387 = 0;
                                    local v388 = v310.Rig.PrimaryPart.CFrame - v383;
                                    v368.CurveSize0 = v386;
                                    v368.CurveSize1 = v387;
                                    v369.CFrame = v369.Parent.CFrame:inverse() * v388 * CFrame.Angles(0, 0, 1.5707963267948966);
                                    v370.CFrame = v370.Parent.CFrame:inverse() * v385 * CFrame.Angles(0, 0, 1.5707963267948966);
                                    v371.Enabled = false;
                                else
                                    local _, v390, v391, v392, v393 = v58(Vector3.new(0, 1, 0, 0) * -v357, l_Unit_3 * v378 + Vector3.new(0, 1, 0, 0) * v377, v310.Rig.PrimaryPart.Position, v315);
                                    v368.CurveSize0 = v390;
                                    v368.CurveSize1 = v391;
                                    v369.CFrame = v369.Parent.CFrame:inverse() * v392;
                                    v370.CFrame = v370.Parent.CFrame:inverse() * v393;
                                    v371.Enabled = true;
                                end;
                                if v372 < 0.92 then
                                    local v394 = v381 * 4;
                                    v394 = v394 + math.min(0.92 - (v372 + v394), 0);
                                    for _, v396 in ipairs(v364) do
                                        v396.Transparency = v396.Transparency + v394;
                                    end;
                                    v372 = v372 + v394;
                                end;
                                v379 = v380;
                                return;
                            end;
                        end);
                        while l_RunService_0.Heartbeat:Wait() do
                            if not v310.HeldAbilities.DemonicPursuit and not v358 then
                                v358 = true;
                                v13:FireServerConnection(v313, "REMOTE_EVENT");
                            elseif v310.Rig:GetAttribute("PursuitState") ~= "Charging" then
                                break;
                            end;
                        end;
                        for _, v398 in ipairs(v364) do
                            v398.Transparency = v398.Transparency - v372;
                        end;
                        for _, v400 in ipairs(v365) do
                            v400.Enabled = true;
                        end;
                        l_RunService_0:UnbindFromRenderStep("666PursuitPrepare");
                        v368:Destroy();
                        v370:Destroy();
                        v369:Destroy();
                        v310.Animations.DemonicPursuitStart:Stop(0);
                        v310.Animations.DemonicPursuitLoop:Stop(0);
                        if v310.Rig:GetAttribute("PursuitState") == "Cancelled" then
                            v13:FireConnection("DisableSprinting", "666Pursuit", false);
                            v310.Rig:SetAttribute("FootstepsMuted", false);
                            v8.StaminaCap = nil;
                            return;
                        else
                            local v401 = false;
                            local function _() --[[ Line: 1727 ]] --[[ Name: stop ]]
                                -- upvalues: v401 (ref), v13 (ref), v310 (ref), l_RunService_0 (ref), v8 (ref)
                                if v401 then
                                    return;
                                else
                                    v401 = true;
                                    v13:FireConnection("DisableSprinting", "666Pursuit", false);
                                    v310.Rig:SetAttribute("FootstepsMuted", nil);
                                    l_RunService_0:UnbindFromRenderStep("666PursuitCharge");
                                    v8.StaminaCap = nil;
                                    return;
                                end;
                            end;
                            local v403 = os.clock();
                            local v404 = os.clock();
                            local v405 = l_Unit_3 * v378 + Vector3.new(0, 1, 0, 0) * v377;
                            local l_v405_0 = v405;
                            local v407 = false;
                            local pursuitClientMissStarted;
                            l_RunService_0:BindToRenderStep("666PursuitCharge", Enum.RenderPriority.Character.Value + 1, function() --[[ Line: 1744 ]]
                                -- upvalues: l_Humanoid_5 (copy), l_PrimaryPart_3 (copy), v401 (ref), v13 (ref), v310 (ref), l_RunService_0 (ref), v8 (ref), v404 (ref), v405 (ref), l_Unit_3 (ref), v378 (ref), v377 (ref), v357 (copy), v403 (copy), v407 (ref), v314 (ref), v315 (ref), l_v405_0 (ref)
                                if not l_Humanoid_5 or not l_PrimaryPart_3 or l_PrimaryPart_3.Anchored then
                                    if v401 then
                                        return;
                                    else
                                        v401 = true;
                                        v13:FireConnection("DisableSprinting", "666Pursuit", false);
                                        v310.Rig:SetAttribute("FootstepsMuted", nil);
                                        l_RunService_0:UnbindFromRenderStep("666PursuitCharge");
                                        v8.StaminaCap = nil;
                                        return;
                                    end;
                                else
                                    local v408 = os.clock() - v404;
                                    v310.Rig.PrimaryPart.AssemblyLinearVelocity = v405;
                                    v405 = l_Unit_3 * v378 + Vector3.new(0, 1, 0, 0) * math.max(v377 - v357 * v408, -workspace.Gravity * 2);
                                    if l_Humanoid_5.FloorMaterial ~= Enum.Material.Air then
                                        local v409 = os.clock() - v403;
                                        v404 = os.clock();
                                        if v310.Config.PursuitLength < v409 and not v407 then
                                            v407 = true;
                                            pursuitClientMissStarted = os.clock();
                                            v13:FireServerConnection(v314, "REMOTE_EVENT", v405.Y < -4 and "Landed" or "Slide");
                                            v377 = 0;
                                        elseif v409 > 0.15 then
                                            v377 = 0;
                                        end;
                                    end;
                                    local v410 = workspace:Raycast(l_PrimaryPart_3.Position, v405.Unit * 11, v315);
                                    if v410 and v410.Normal:Dot((Vector3.new(0, 1, 0, 0))) < 0.2 and not v407 then
                                        v407 = true;
                                        pursuitClientMissStarted = os.clock();
                                        v13:FireServerConnection(v314, "REMOTE_EVENT", "Crashed");
                                    end;
                                    l_v405_0 = v405;
                                    return;
                                end;
                            end);
                            v310.Animations.DemonicPursuitLunge:Play(0);
                            while v310.Rig:GetAttribute("PursuitState") do
                                l_RunService_0.RenderStepped:Wait();
                            end;
                            v310.HeldAbilities.DemonicPursuit = nil;
                            local _ = v10:CreateSpeedMultiplier(v310.Player, 0.01, "666PursuitEndlag", SixerBalance.RemainingEndlag(v310.Config.PursuitEndlag, pursuitClientMissStarted, os.clock()), true);
                            v10:CreateSpeedMultiplier(v310.Player, v378, "666PursuitDampening", 0.1);
                            if not v401 then
                                v401 = true;
                                v13:FireConnection("DisableSprinting", "666Pursuit", false);
                                v310.Rig:SetAttribute("FootstepsMuted", nil);
                                l_RunService_0:UnbindFromRenderStep("666PursuitCharge");
                                v8.StaminaCap = nil;
                            end;
                            return;
                        end;
                    end);
                end;
                return;
            end;
        end
    }, 
    InfernalCry = {
        LayoutOrder = 3, 
        Icon = "rbxassetid://85312426208381", 
        KeybindType = "AltAbility2", 
        Cooldown = 20, 
        Callback = function(v412, v413) --[[ Line: 1799 ]] --[[ Name: Callback ]]
            -- upvalues: l_RunService_0 (copy), v9 (copy), v13 (copy), v10 (copy)
            local l_Config_1 = v412.Config;
            local l_CryWindup_0 = l_Config_1.CryWindup;
            local l_CryEndlag_0 = l_Config_1.CryEndlag;
            if l_RunService_0:IsServer() then
                local l_Humanoid_6 = v412.Rig.Humanoid;
                v10:CreateSpeedMultiplier(v412.Rig, l_Config_1.CryCastSlowness, "666CryCast", l_CryWindup_0 + l_CryEndlag_0, true);
                local v418 = Instance.new("Attachment", v412.Rig.PrimaryPart);
                local v419 = v412.Config.CryLooker:Clone();
                v419.Attachment0 = v418;
                v419.CFrame = v412.Rig.PrimaryPart.CFrame;
                v419.Parent = v412.Rig.PrimaryPart;
                l_Humanoid_6.AutoRotate = false;
                v412.AbilitiesDisabled = true;
                task.delay(l_CryWindup_0, function() --[[ Line: 1816 ]]
                    -- upvalues: v418 (copy), v419 (copy), l_Humanoid_6 (copy), l_CryEndlag_0 (copy), v412 (copy)
                    v418:Destroy();
                    v419:Destroy();
                    l_Humanoid_6.AutoRotate = true;
                    task.wait(l_CryEndlag_0);
                    v412.AbilitiesDisabled = false;
                end);
                v412.ShockwaveBuffer = v412.ShockwaveBuffer + 1;
                v9:Play(l_Config_1.Sounds.CryWindup, {
                    Parent = v412.Rig.PrimaryPart, 
                    RollOffMaxDistance = 500
                });
                return v419;
            else
                if l_RunService_0:IsClient() then
                    v13:FireConnection("DisableSprinting", "INFERNALCRY", true);
                    local function v421() --[[ Line: 1832 ]] --[[ Name: getMouse ]]
                        -- upvalues: v412 (copy), v10 (ref)
                        local _ = (v412.Rig.PrimaryPart.CFrame * CFrame.new(0, 0, -20)).Position;
                        if v412.Player:GetAttribute("Device") == "Mobile" then
                            return v10:GetPlayerMousePosition(v412.Player, true);
                        else
                            return v10:GetPlayerMousePosition(v412.Player, false);
                        end;
                    end;
                    task.spawn(function() --[[ Line: 1842 ]]
                        -- upvalues: v413 (copy), l_CryWindup_0 (copy), v10 (ref), v412 (copy), v421 (copy), l_RunService_0 (ref)
                        local v422 = os.clock();
                        while v413 and os.clock() - v422 <= l_CryWindup_0 and v10:IsAlive(v412 and v412.Rig) do
                            local v423 = (v421() - v412.Rig.PrimaryPart.Position) * Vector3.new(1, 0, 1, 0).Unit;
                            if v423 == v423 then
                                v413.CFrame = CFrame.new(v412.Rig.PrimaryPart.Position, v412.Rig.PrimaryPart.Position + v423);
                                l_RunService_0.RenderStepped:Wait();
                            end;
                        end;
                    end);
                    local v424 = 0;
                    local v425 = {};
                    local v426 = {};
                    for _, v428 in ipairs(v412.Rig:GetDescendants()) do
                        if (v428:IsA("BasePart") or v428:IsA("Decal")) and v428.Transparency < 0.9 then
                            table.insert(v425, v428);
                        elseif (v428:IsA("ParticleEmitter") or v428:IsA("Beam")) and v428.Enabled then
                            table.insert(v426, v428);
                            v428.Enabled = false;
                        end;
                    end;
                    local v429 = os.clock();
                    do
                        local l_v424_0, l_v429_0 = v424, v429;
                        l_RunService_0:BindToRenderStep("InfernalCryTransparency", Enum.RenderPriority.Character.Value + 1, function() --[[ Line: 1870 ]]
                            -- upvalues: l_v429_0 (ref), l_v424_0 (ref), v425 (copy)
                            local v432 = os.clock() - l_v429_0;
                            if l_v424_0 < 0.92 then
                                local v433 = v432 * 4;
                                v433 = v433 + math.min(0.92 - (l_v424_0 + v433), 0);
                                for _, v435 in ipairs(v425) do
                                    v435.Transparency = v435.Transparency + v433;
                                end;
                                l_v424_0 = l_v424_0 + v433;
                            end;
                            l_v429_0 = os.clock();
                        end);
                        v412.Animations.Cry:Play(nil, 0.8, nil);
                        task.delay(0.7, function() --[[ Line: 1889 ]]
                            -- upvalues: v10 (ref), v13 (ref)
                            v10:ApplyCameraShake(0.8, 0.6);
                            v13:FireConnection("DisableSprinting", "INFERNALCRY", false);
                        end);
                        task.delay(l_CryWindup_0, function() --[[ Line: 1894 ]]
                            -- upvalues: v13 (ref), v412 (copy), v421 (copy), l_RunService_0 (ref), v425 (copy), l_v424_0 (ref), v426 (copy)
                            v13:FireServerConnection(("%*666Shockwave"):format(v412.Player.Name), "REMOTE_EVENT", (v421() - v412.Rig.PrimaryPart.Position).Unit);
                            l_RunService_0:UnbindFromRenderStep("InfernalCryTransparency");
                            for _, v437 in ipairs(v425) do
                                v437.Transparency = v437.Transparency - l_v424_0;
                            end;
                            for _, v439 in ipairs(v426) do
                                v439.Enabled = true;
                            end;
                        end);
                    end;
                end;
                return;
            end;
        end
    }, 
    BloodHunt = {
        LayoutOrder = 4, 
        Name = "Blood Hunt", 
        Icon = "rbxassetid://90131718849060", 
        KeybindType = "AltAbility3", 
        Cooldown = 30, 
        Callback = function(v440, v441) --[[ Line: 1918 ]] --[[ Name: Callback ]]
            -- upvalues: l_RunService_0 (copy), l_ServerScriptService_0 (copy), v14 (copy), v9 (copy), v13 (copy), v16 (copy), v10 (copy)
            if l_RunService_0:IsServer() then
                if v440.Blood == v440.MaxBlood and not v440.Hunting then
                    local v442;
                    if l_RunService_0:IsClient() then
                        v442 = false;
                    else
                        local v443 = require(l_ServerScriptService_0.Server.Systems.Core.RoundManager);
                        v442 = v443 and v443.CurrentSession and v443.CurrentSession.LastSurvivorAlive and true or false;
                    end;
                    if not v442 then
                        v14:IncrementActorStats(v440.Player, {
                            Action = "Activated Blood Hunt", 
                            RewardType = "EasyKillerAction"
                        });
                        v440.Rig:SetAttribute("Invincible", true);
                        v9:Play(v440.Config.Sounds.BloodHunt, {
                            Parent = v440.Rig.PrimaryPart, 
                            Volume = 0.56, 
                            RollOffMaxDistance = 300
                        });
                        v440.AbilitiesDisabled = true;
                        v440.DisabledAbilities = {
                            BloodHunt = true
                        };
                        task.delay(v440.Config.BloodHuntWindup, function() --[[ Line: 1929 ]]
                            -- upvalues: v440 (copy), v13 (ref), v16 (ref)
                            if not v440 or not v440.BloodOrbs then
                                return;
                            else
                                v440.Behavior.EmitVFX(v440, "RoarEnable");
                                v440.Behavior.EmitVFX(v440, "RoarEmit");
                                for _, v445 in ipairs(game.Players:GetPlayers()) do
                                    if v445 ~= v440.Player then
                                        local v446 = v445.Character and v445.Character.PrimaryPart and v445.Character.PrimaryPart.Position;
                                        local v447 = v446 and (v440.Rig.PrimaryPart.Position - v446).Magnitude;
                                        if v447 and v447 < 75 then
                                            v13:FireClientConnection(v445, "ApplyCameraShake", "REMOTE_EVENT", math.clamp(75 - v447, 0, 75) / 75 * 0.8, 1.8);
                                        end;
                                    end;
                                end;
                                v16:QueryAchievement("G666NuhUh", v440.Player);
                                v440.Behavior.StartBloodHunt(v440);
                                task.wait(v440.Config.BloodHuntEndlag);
                                if not v440 or not v440.BloodOrbs then
                                    return;
                                else
                                    v440.Rig:SetAttribute("Invincible", false);
                                    v440.AbilitiesDisabled = false;
                                    return;
                                end;
                            end;
                        end);
                        return true;
                    end;
                end;
                v440.BloodCooldownData = nil;
                v440.AbilitiesDisabled = true;
                task.delay(v440.Config.EcholocationWindup + v440.Config.EcholocationEndlag, function() --[[ Line: 1964 ]]
                    -- upvalues: v440 (copy)
                    v440.AbilitiesDisabled = false;
                end);
                task.delay(v440.Config.EcholocationWindup, function() --[[ Line: 1968 ]]
                    -- upvalues: v10 (ref), v440 (copy)
                    for _, v449 in ipairs(workspace.Players.Survivors:GetChildren()) do
                        if v10:IsAlive(v449) then
                            local v450 = vector.magnitude(v449.PrimaryPart.Position - v440.Rig.PrimaryPart.Position);
                            local l_Config_2 = v440.Config;
                            local l_EcholocationDistance_0 = l_Config_2.EcholocationDistance;
                            local l_EcholocationDuration_0 = l_Config_2.EcholocationDuration;
                            local v454 = l_EcholocationDistance_0.Max - l_EcholocationDistance_0.Min;
                            local v455 = math.clamp(v450, l_EcholocationDistance_0.Min, l_EcholocationDistance_0.Max) - l_EcholocationDistance_0.Min;
                            local v456 = l_EcholocationDuration_0.Min + (l_EcholocationDuration_0.Max - l_EcholocationDuration_0.Min) * (v455 / v454);
                            v440.Behavior.Highlight(v440, v449, v456);
                            v440.Highlights[v449][3] = true;
                        end;
                    end;
                end);
                v9:Play(v440.Config.Sounds.Echolocation, {
                    Parent = workspace.Sounds,
                    Volume = 0.56
                });
                return false;
            else
                if l_RunService_0:IsClient() then
                    if v441 then
                        v440.Animations.BloodHuntActivate:Play(0.175);
                        v10:ApplyCameraShake(0.1, 1.61);
                        local _ = v10:CreateSpeedMultiplier(v440.Player, 0, "666BloodHuntStart", v440.Config.BloodHuntWindup + v440.Config.BloodHuntEndlag - 0.3, true);
                        if not v10:GetSettingValue("EpilepsyMode") then
                            local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                            l_ColorCorrectionEffect_0.Parent = game.Lighting;
                            l_ColorCorrectionEffect_0.Name = "GuestRoar";
                            l_ColorCorrectionEffect_0.Brightness = 0;
                            l_ColorCorrectionEffect_0.Contrast = 0;
                            l_ColorCorrectionEffect_0.Saturation = 0;
                            l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                            l_ColorCorrectionEffect_0.Enabled = true;
                            game:GetService("Debris"):AddItem(l_ColorCorrectionEffect_0, 4);
                            game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1.61, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 0.737255, 0.737255)
                            }):Play();
                            game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1.61, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                Contrast = 0.1
                            }):Play();
                            game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1.61, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                Saturation = 0.2
                            }):Play();
                            local l_v10_FOVMultiplier_2 = v10:CreateFOVMultiplier(v440.Player, 1, "Roaring");
                            game.TweenService:Create(l_v10_FOVMultiplier_2, TweenInfo.new(1.61, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                Value = 0.875
                            }):Play();
                            game:GetService("Debris"):AddItem(l_v10_FOVMultiplier_2, 4);
                            task.delay(1.61, function() --[[ Line: 2021 ]]
                                -- upvalues: l_v10_FOVMultiplier_2 (copy), l_ColorCorrectionEffect_0 (copy)
                                game.TweenService:Create(l_v10_FOVMultiplier_2, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 9), {
                                    Value = 1.1
                                }):Play();
                                game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                    TintColor = Color3.new(1, 0.184314, 0.184314)
                                }):Play();
                                game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                    Contrast = 0.5
                                }):Play();
                                game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                    Saturation = 1
                                }):Play();
                            end);
                            task.delay(2.6, function() --[[ Line: 2029 ]]
                                -- upvalues: l_ColorCorrectionEffect_0 (copy), l_v10_FOVMultiplier_2 (copy)
                                game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                    Contrast = 0
                                }):Play();
                                game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                    Saturation = 0
                                }):Play();
                                game.TweenService:Create(l_v10_FOVMultiplier_2, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                    Value = 1
                                }):Play();
                                game.TweenService:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                    TintColor = Color3.new(1, 1, 1)
                                }):Play();
                            end);
                        end;
                        task.delay(1.61, function() --[[ Line: 2037 ]]
                            -- upvalues: v10 (ref)
                            v10:ApplyCameraShake(1, 1.5);
                        end);
                        return;
                    else
                        local _ = v10:CreateSpeedMultiplier(v440.Player, 0, "666BloodHuntStart", v440.Config.BloodHuntWindup + v440.Config.BloodHuntEndlag - 0.3, true);
                        v440.Animations.EcholocationActivate:Play(0.175);
                    end;
                end;
                return;
            end;
        end
    }
};
v1.DisplayHeartbeat = function(v461, v462, v463) --[[ Line: 2051 ]] --[[ Name: DisplayHeartbeat ]]
    -- upvalues: l_RunService_0 (copy), l_TweenService_0 (copy)
    assert(l_RunService_0:IsClient(), "Attempted to display heartbeat on server");
    while v462:FindFirstChild("HeartbeatHighlight") do
        v462.HeartbeatHighlight:Destroy();
    end;
    local l_PrimaryPart_4 = v462.PrimaryPart;
    local v465 = math.clamp(vector.magnitude(v461.Rig.PrimaryPart.Position - l_PrimaryPart_4.Position) / 45 + 0.5, 0.5, 3);
    local v466 = Instance.new("Highlight", v462);
    v466.Name = "HeartbeatHighlight";
    v466.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
    v466.FillTransparency = 0;
    v466.FillColor = if v463 then Color3.new(1, 0.482353, 0.482353) else Color3.new(0.568627, 0, 0);
    v466.OutlineTransparency = 0;
    v466.OutlineColor = if v463 then Color3.new(1, 0.309804, 0.309804) else Color3.new(0, 0, 0);
    l_TweenService_0:Create(v466, TweenInfo.new(v465, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
        FillTransparency = 1
    }):Play();
    l_TweenService_0:Create(v466, TweenInfo.new(v465 * 1.65, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
        OutlineTransparency = 1
    }):Play();
    game.Debris:AddItem(v466, v465 + 1);
end;
v1.EmitVFX = function(v467, v468) --[[ Line: 2078 ]] --[[ Name: EmitVFX ]]
    -- upvalues: v10 (copy)
    assert(v467, "must pass killerInfo as argument");
    local v469 = v467.VFX and v467.VFX[v468];
    if v469 then
        v10:EmitParticles(v469);
        return;
    else
        warn((("Particle %* not found"):format(v468)));
        return;
    end;
end;
v1.StartBloodHuntVFX = function(v470) --[[ Line: 2091 ]] --[[ Name: StartBloodHuntVFX ]]
    -- upvalues: v17 (copy), l_TweenService_0 (copy), v9 (copy), l_RunService_0 (copy), v10 (copy), v24 (copy)
    assert(v470, "must pass killerInfo as argument");
    assert(v470.Behavior.EndBloodHuntVFX, "StartBloodHuntVFX must have a pairing disable method");
    if v470.BloodHuntVFX then
        return;
    else
        v470.BloodHuntVFX = {};
        local l_PlayerGui_0 = v17.PlayerGui;
        local v472 = Instance.new("ColorCorrectionEffect", game.Lighting);
        local function _() --[[ Line: 2102 ]] --[[ Name: guard ]]
            -- upvalues: v470 (copy), v472 (copy)
            return not (v470 and v470.BloodHuntVFX and v470.BloodHuntVFX.ColorCorrection == v472 and v472.Parent);
        end;
        local v474 = l_TweenService_0:Create(v472, TweenInfo.new(1.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Saturation = -1, 
            Brightness = 0.3, 
            Contrast = 0.5, 
            TintColor = Color3.new(1, 0.5, 0.5)
        });
        local v475 = l_TweenService_0:Create(v472, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            Brightness = -0.1, 
            Saturation = -0.6, 
            Contrast = 0.3, 
            TintColor = Color3.new(0.737255, 0.294118, 0.294118)
        });
        local v476 = l_TweenService_0:Create(v472, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            Brightness = 0.06, 
            Saturation = -0.55, 
            Contrast = 0.2, 
            TintColor = Color3.new(1, 0.101961, 0.101961)
        });
        local v477 = l_TweenService_0:Create(v472, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            Brightness = 0, 
            Saturation = 0, 
            Contrast = 0, 
            TintColor = Color3.new(1, 1, 1)
        });
        local v478 = {};
        local l_Atmosphere_0 = game.Lighting:FindFirstChildOfClass("Atmosphere");
        if not l_Atmosphere_0 then
            l_Atmosphere_0 = Instance.new("Atmosphere", game.Lighting);
            l_Atmosphere_0:SetAttribute("Artificial", true);
        end;
        for v480, _ in pairs(v470.Config.BloodHuntAtmosphere) do
            v478[v480] = l_Atmosphere_0[v480];
        end;
        local v482 = l_TweenService_0:Create(l_Atmosphere_0, TweenInfo.new(1.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), v470.Config.BloodHuntAtmosphere);
        local v483 = l_TweenService_0:Create(l_Atmosphere_0, TweenInfo.new(1.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), v478);
        local l_Sounds_0 = v470.Config.Sounds;
        for _, v486 in ipairs({
            l_Sounds_0.AmbBloodHuntStart
        }) do
            v9:Play(v486);
        end;
        v482:Play();
        v474:Play();
        v470.BloodHuntVFX.Connections = {};
        v470.BloodHuntVFX.Instances = {};
        v470.BloodHuntVFX.Tweens = {
            Garbage = {
                v474, 
                v475, 
                v476, 
                v482
            }, 
            Reversal = {
                v483, 
                v477
            }
        };
        v470.BloodHuntVFX.ColorCorrection = v472;
        v470.BloodHuntVFX.Fog = l_Atmosphere_0;
        task.wait(1.8);
        if not (v470 and v470.BloodHuntVFX and v470.BloodHuntVFX.ColorCorrection == v472 and v472.Parent) then
            return;
        else
            local l_AmbBloodHuntTheme_0 = l_Sounds_0.AmbBloodHuntTheme;
            v9:PlayTheme(l_AmbBloodHuntTheme_0.ID, {
                Priority = 3, 
                Name = ("%*BloodHunt"):format(v470.Player.Name), 
                Volume = l_AmbBloodHuntTheme_0.Volume, 
                PlaybackRegionsEnabled = l_AmbBloodHuntTheme_0.LoopRegion, 
                LoopRegion = l_AmbBloodHuntTheme_0.LoopRegion, 
                Looped = true
            });
            local v488 = Instance.new("ColorCorrectionEffect", game.Lighting);
            local v489 = v470.Config.BloodHuntVisuals.Survivor.SurvivorSpotlight:Clone();
            local v490 = v470.Config.BloodHuntVignette.VignetteA:Clone();
            local v491 = v470.Config.BloodHuntVignette.VignetteB:Clone();
            v470.BloodHuntVFX.Instances.Vignettes = {
                v490, 
                v491, 
                v488, 
                v489
            };
            v490.Parent = l_PlayerGui_0.TemporaryUI;
            v491.Parent = l_PlayerGui_0.TemporaryUI;
            local v492 = nil;
            local v493 = nil;
            local v494 = 1;
            v470.BloodHuntVFX.Connections.Heartbeat = l_RunService_0.Heartbeat:Connect(function(v495) --[[ Line: 2186 ]]
                -- upvalues: v10 (ref), v470 (copy), v17 (ref), v492 (ref), v488 (copy), v490 (copy), v491 (copy), v494 (ref), v24 (ref), l_Sounds_0 (copy), v493 (ref), v9 (ref)
                if not v10:IsAlive(v470.Rig) or not v10:IsAlive(v17.Character) then
                    return;
                else
                    if v492 then
                        local l_PlaybackLoudness_0 = v492.PlaybackLoudness;
                        v488.Brightness = -math.clamp(l_PlaybackLoudness_0 / 15000, 0, 1);
                        v488.Contrast = math.clamp(l_PlaybackLoudness_0 / 15000, 0, 1);
                        local v497 = 1.3 - math.clamp(l_PlaybackLoudness_0 / 15000 * 3, 0, 0.15);
                        v490.Size = UDim2.fromScale(v497, v497);
                        v491.Size = UDim2.fromScale(v497, v497);
                    end;
                    v494 = v494 + v495;
                    local v498 = vector.magnitude(v470.Rig.PrimaryPart.Position - v17.Character.PrimaryPart.Position) < 40;
                    local v499 = 60 / (v498 and v24(l_Sounds_0.TerrorRadiusThemes) or l_Sounds_0.AmbBloodHuntTheme).BPM;
                    if v493 ~= v499 then
                        v493 = v499;
                        v494 = 0;
                        return;
                    else
                        v493 = v499;
                        if v494 < v499 then
                            return;
                        else
                            v494 = v494 - v499;
                            v492 = v9:Play(v498 and l_Sounds_0.AmbBloodHuntHeartbeatFast or l_Sounds_0.AmbBloodHuntHeartbeatSlow);
                            return;
                        end;
                    end;
                end;
            end);
            v9:Play(l_Sounds_0.AmbBloodHuntBell);
            v474:Pause();
            v472.Brightness = 1;
            v472.Saturation = 3;
            v472.TintColor = Color3.new(0.7, 0, 0);
            v489.Parent = v17.Character.PrimaryPart;
            v475:Play();
            task.wait(1.2);
            if not (v470 and v470.BloodHuntVFX and v470.BloodHuntVFX.ColorCorrection == v472 and v472.Parent) then
                return;
            else
                v475:Pause();
                v476:Play();
                return;
            end;
        end;
    end;
end;
v1.EndBloodHuntVFX = function(v500) --[[ Line: 2234 ]] --[[ Name: EndBloodHuntVFX ]]
    -- upvalues: v9 (copy), v10 (copy)
    assert(v500, "must pass killerInfo as argument");
    if not v500.BloodHuntVFX then
        return;
    else
        if v500.BloodHuntVFX.ColorCorrection then
            game.Debris:AddItem(v500.BloodHuntVFX.ColorCorrection, 1);
        end;
        if v500.BloodHuntVFX.Fog and v500.BloodHuntVFX.Fog:GetAttribute("Artificial") then
            game.Debris:AddItem(v500.BloodHuntVFX.Fog, 1);
        end;
        v9:StopTheme(v500.Player.Name .. "BloodHunt", 0.4, true);
        for _, v502 in pairs(v500.BloodHuntVFX.Connections) do
            v502:Disconnect();
        end;
        for _, v504 in pairs(v500.BloodHuntVFX.Tweens.Reversal) do
            v504:Play();
        end;
        for _, v506 in pairs(v500.BloodHuntVFX.Tweens.Garbage) do
            v506:Pause();
        end;
        v10:RecursiveDestroy(v500.BloodHuntVFX.Instances);
        table.clear(v500.BloodHuntVFX);
        v500.BloodHuntVFX = nil;
        return;
    end;
end;
v1.DelocalizeBloodOrb = function(_, v508) --[[ Line: 2274 ]] --[[ Name: DelocalizeBloodOrb ]]
    for _, v510 in ipairs(v508:GetDescendants()) do
        if v510:IsA("Trail") or v510:IsA("Beam") or v510:IsA("ParticleEmitter") then
            v510.Enabled = false;
        elseif v510:IsA("Decal") or v510:IsA("Texture") then
            v510.Transparency = 0.8;
        elseif v510:IsA("BasePart") then
            v510.LocalTransparencyModifier = 0.8;
        end;
    end;
end;
v1.ToggleOrbVisibility = function(_, v512, v513) --[[ Line: 2287 ]] --[[ Name: ToggleOrbVisibility ]]
    if not v512 or not v512.Parent or not v512:FindFirstChild("Innards") then
        return;
    else
        v512.Transparency = v513 and 0 or 1;
        v512.Innards.Transparency = v513 and 0 or 1;
        v512.Innards.Aura.Enabled = v513;
        v512.Innards.ParticleAttachment.Ring.Enabled = false;
        return;
    end;
end;
if l_RunService_0:IsClient() then
    return v1;
else
    v1.OnKill = function(v514, _) --[[ Line: 2304 ]] --[[ Name: OnKill ]]
        v514.Behavior.GiveBlood(v514, v514.Config.BloodOnKill);
        if v514.Hunting then
            v514:SetCooldownOf("Carving Slash", 0);
            v514:IncrementCharges("Carving Slash", 1, 1);
            v514:SetCooldownOf("DemonicPursuit", 0);
            v514:SetCooldownOf("InfernalCry", 0);
            v514:SetCooldownOf("BloodHunt", 0);
            v514.HuntKills = (v514.HuntKills or 0) + 1;
            local v516 = v514.Config.BloodHuntKillIncrease * 0.75 ^ (v514.HuntKills - 1);
            v514.RemainingHuntTime = v514.RemainingHuntTime + v516;
        end;
    end;
    v1.StartBloodHunt = function(v517) --[[ Line: 2322 ]] --[[ Name: StartBloodHunt ]]
        -- upvalues: v10 (copy), v80 (copy), l_RunService_0 (copy), v13 (copy), v12 (copy), v9 (copy)
        if v517.Hunting then
            return;
        else
            v517.RemainingHuntTime = v517.Config.BloodHuntDuration;
            local l_PrimaryPart_5 = v517.Rig.PrimaryPart;
            v517.Hunting = true;
            v517.HuntDrainMultipliers = {};
            v517.HuntingThread = task.spawn(function() --[[ Line: 2337 ]]
                -- upvalues: v517 (copy), v10 (ref), l_PrimaryPart_5 (copy), v80 (ref), l_RunService_0 (ref), v13 (ref), v12 (ref)
                local function _() --[[ Line: 2338 ]] --[[ Name: guard ]]
                    -- upvalues: v517 (ref), v10 (ref), l_PrimaryPart_5 (ref)
                    if v517 and v517.Hunting and v10:IsAlive(v517.Rig) and l_PrimaryPart_5 and l_PrimaryPart_5.Parent and v517.RemainingHuntTime > 0 then
                        return true;
                    else
                        return false;
                    end;
                end;
                v517.Rig:SetAttribute("TerrorMultiplier", v517.Config.BloodHuntTerror);
                v517.Rig:SetAttribute("BloodHuntDuration", v517.RemainingHuntTime);
                v517.Rig:SetAttribute("BloodHuntTimer", v517.RemainingHuntTime);
                v10:GiveStackableAttribute(workspace, "BloodHuntActive", v517.Player.Name);
                v80(v517, "START");
                local v520 = {};
                while if v517 and v517.Hunting and v10:IsAlive(v517.Rig) and l_PrimaryPart_5 and l_PrimaryPart_5.Parent then v517.RemainingHuntTime > 0 else false do
                    local v521 = l_RunService_0.Heartbeat:Wait();
                    if if v517 and v517.Hunting and v10:IsAlive(v517.Rig) and l_PrimaryPart_5 and l_PrimaryPart_5.Parent then v517.RemainingHuntTime > 0 else false then
                        local v522 = 1;
                        for _, v524 in ipairs(v517.HuntDrainMultipliers) do
                            if v524 and typeof(v524) == "number" then
                                v522 = v522 * v524;
                            end;
                        end;
                        for v525, v526 in pairs(v517.Chases) do
                            if v526 and v525 then
                                v522 = v522 / 2;
                                break;
                            end;
                        end;
                        v517.RemainingHuntTime = math.clamp(v517.RemainingHuntTime - v521 * v522, 0, v517.Config.BloodHuntDuration);
                        if not v517.HeartbeatBlock or os.clock() - v517.HeartbeatBlock >= 5 then
                            for _, v528 in ipairs(workspace.Players.Survivors:GetChildren()) do
                                if v10:IsAlive(v528) then
                                    v520[v528] = v520[v528] or 0;
                                    v520[v528] = v520[v528] + v521;
                                    if math.clamp(vector.magnitude(v528.PrimaryPart.Position - v517.Rig.PrimaryPart.Position) / 30, 0.5, 5) <= v520[v528] then
                                        v520[v528] = 0;
                                        v13:FireClientConnection(v517.Player, ("%*666DisplayHeartbeat"):format(v517.Player.Name), "REMOTE_EVENT", v528, v12:PlayerHasStatus(v528, "Hemmorhage") and true or false);
                                    end;
                                end;
                            end;
                        end;
                        v517.Rig:SetAttribute("BloodHuntTimer", v517.RemainingHuntTime);
                    else
                        break;
                    end;
                end;
                if v517 and v517.Behavior then
                    v517.Behavior.EndBloodHunt(v517);
                end;
            end);
            v517:SetCooldownOf("Carving Slash", 0);
            v517:IncrementCharges("Carving Slash", 1, 1);
            v517:SetCooldownOf("DemonicPursuit", 0);
            v517:SetCooldownOf("InfernalCry", 0);
            v517:SetCooldownOf("BloodHunt", 0);
            v10:CreateSpeedMultiplier(v517.Rig, v517.Config.BloodHuntSpeedBoost, "666BloodHunt");
            v9:Play(v517.Config.Sounds.BloodHuntStart, {
                Parent = v517.Rig.PrimaryPart, 
                RollOffMaxDistance = 600, 
                Volume = 0.6
            });
            v517.BloodHuntLoopSound = v9:Play(v517.Config.Sounds.BloodHuntLoop, {
                Parent = v517.Rig.PrimaryPart, 
                RollOffMaxDistance = 35, 
                Looped = true, 
                Volume = 0.3
            });
            return;
        end;
    end;
    v1.EndBloodHunt = function(v529) --[[ Line: 2413 ]] --[[ Name: EndBloodHunt ]]
        -- upvalues: v10 (copy), v9 (copy), v80 (copy)
        if not v529.Hunting then
            return;
        else
            v10:RemoveStackableAttribute(workspace, "BloodHuntActive", v529.Player.Name);
            v529.HuntKills = nil;
            v529.RemainingHuntTime = 0;
            v529.Hunting = false;
            if v529.BloodHuntLoopSound then
                v529.BloodHuntLoopSound:Destroy();
                v529.BloodHuntLoopSound = nil;
            end;
            v529.MaxBlood = v529.MaxBlood + v529.Config.BloodHuntIncrease;
            v529.Behavior.GiveBlood(v529, -v529.MaxBlood);
            v529.HeartbeatBlock = nil;
            v529.Rig:SetAttribute("StunnedDisabled", nil);
            v9:Play(v529.Config.Sounds.BloodHuntEnd, {
                Parent = v529.Rig.PrimaryPart, 
                RollOffMaxDistance = 50
            });
            v80(v529, "END");
            task.delay(3, function() --[[ Line: 2437 ]]
                -- upvalues: v529 (copy)
                v529.DisabledAbilities = nil;
            end);
            v10:CreateSpeedMultiplier(v529.Rig, v529.Config.BloodHuntSpeedBoost, "666BloodHunt", 0.05, true);
            v529.Rig:SetAttribute("TerrorMultiplier", nil);
            return;
        end;
    end;
    v1.FireShockwave = function(v530, v531) --[[ Line: 2449 ]] --[[ Name: FireShockwave ]]
        -- upvalues: v9 (copy), l_TweenService_0 (copy), v11 (copy), v12 (copy), v90 (copy), v13 (copy), v14 (copy), v16 (copy)
        local l_Rig_2 = v530.Rig;
        local l_PrimaryPart_6 = l_Rig_2.PrimaryPart;
        local l_Config_3 = v530.Config;
        local l_CryShockwaveSize_0 = l_Config_3.CryShockwaveSize;
        local v536 = v530.Hunting and l_Config_3.CryHuntingSize or 1;
        local l_CryShockwaveDuration_0 = l_Config_3.CryShockwaveDuration;
        local l_CryShockwaveDistance_0 = l_Config_3.CryShockwaveDistance;
        local v539 = l_Config_3.CrySlownessDuration + (v530.Hunting and 2 or 0);
        if not l_Rig_2 or not l_PrimaryPart_6 or not v531 then
            return;
        elseif l_Rig_2:GetAttribute("Stunned") then
            return;
        else
            v530.Behavior.EmitVFX(v530, "RoarEnable");
            v530.Behavior.EmitVFX(v530, "RoarEmit");
            v9:Play(l_Config_3.Sounds.CryShockwave, {
                Parent = l_PrimaryPart_6, 
                RollOffMaxDistance = 800
            });
            if v531 ~= v531 then
                v531 = Vector3.new(0, 1, 0, 0);
            end;
            local v540 = CFrame.lookAt(l_PrimaryPart_6.Position, l_PrimaryPart_6.Position + v531);
            local v541 = l_Config_3.CryShockwaveTemplate:Clone();
            v541.Anchored = true;
            v541.Size = Vector3.new(l_CryShockwaveSize_0.Min, l_CryShockwaveSize_0.Min, 3) * v536;
            v541.CFrame = v540;
            v541.Name = ("%*666Shockwave"):format(v530.Player.Name);
            v541.Parent = workspace.Map.Ingame;
            l_TweenService_0:Create(v541, TweenInfo.new(l_CryShockwaveDuration_0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = Vector3.new(l_CryShockwaveSize_0.Max, l_CryShockwaveSize_0.Max, 1) * v536, 
                CFrame = v540 * CFrame.new(0, 0, -l_CryShockwaveDistance_0), 
                Transparency = 1
            }):Play();
            l_TweenService_0:Create(v541.VFX, TweenInfo.new(l_CryShockwaveDuration_0 + 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Transparency = 1
            }):Play();
            game.Debris:AddItem(v541, l_CryShockwaveDuration_0 + 0.3);
            local v542 = false;
            local _ = v11:CreateHitbox(v530.Player, {
                Size = function() --[[ Line: 2497 ]] --[[ Name: Size ]]
                    -- upvalues: v541 (copy)
                    return v541.Size;
                end, 
                CFrame = function() --[[ Line: 2498 ]] --[[ Name: CFrame ]]
                    -- upvalues: v541 (copy)
                    return v541.CFrame;
                end, 
                Damage = v530.Hunting and v530.Config.CryHuntingDamage or v530.Config.CryDamage, 
                Time = l_CryShockwaveDuration_0, 
                HitMultiple = true, 
                IsProjectile = true, 
                DeathProfile = {
                    Velocity = (v531 + Vector3.new(0, 0.20000000298023224, 0, 0)) * 700
                }, 
                Connections = {
                    Hit = function(v543, _) --[[ Line: 2508 ]] --[[ Name: Hit ]]
                        -- upvalues: v12 (ref), l_Config_3 (copy), v539 (copy), v536 (copy), v90 (ref), l_Rig_2 (copy), v530 (copy), v13 (ref), v542 (ref), v14 (ref), v16 (ref)
                        local l_PlayerFromCharacter_0 = game.Players:GetPlayerFromCharacter(v543);
                        v12:ApplyStatus(v543, "Blindness", {
                            Level = l_Config_3.CrySlowness, 
                            Duration = v539
                        });
                        if v530.Hunting and v543:IsDescendantOf(workspace.Players.Survivors) then
                            v90(l_Rig_2, v530.Config.CryHuntSelfStatuses);
                        end;
                        v530.Behavior.Highlight(v530, v543, l_Config_3.CryHighlightDuration);
                        if l_PlayerFromCharacter_0 then
                            v13:FireClientConnection(l_PlayerFromCharacter_0, ("%*666ShockwaveHit"):format(v530.Player.Name), "REMOTE_EVENT");
                        end;
                        if not v543:IsDescendantOf(workspace.Players.Survivors) then
                            return;
                        else
                            if v12:PlayerHasStatus(v543, "Hemmorhage") then
                                for _ = 1, v530.Config.CryOrbDrop do
                                    v530.Behavior.SpawnBloodOrb(v530, v543.PrimaryPart.Position + Vector3.new(math.random(-1.5, 1.5), math.random(-1.5, 1.5), math.random(-1.5, 1.5)), v543);
                                end;
                                if not v542 then
                                    v14:IncrementActorStats(v530.Player, {
                                        Action = "Hit Hemmorhaged Survivor with Infernal Cry", 
                                        RewardType = "EasyKillerAction"
                                    });
                                end;
                            elseif not v542 then
                                v14:IncrementActorStats(v530.Player, {
                                    Action = "Hit Survivor with Infernal Cry", 
                                    RewardType = "EasyKillerAction"
                                });
                            end;
                            local l_Humanoid_7 = v543:FindFirstChild("Humanoid");
                            if v530.Hunting and l_Humanoid_7 and l_Humanoid_7.Health <= 0 then
                                v16:IncrementAchievementProgress(v530.Player, "G666FusRoDah");
                            end;
                            v542 = true;
                            return;
                        end;
                    end
                }
            });
            return;
        end;
    end;
    v1.SpawnBloodOrb = function(v549, v550, v551) --[[ Line: 2553 ]] --[[ Name: SpawnBloodOrb ]]
        if not v549 or not v549.Behavior or not v549.BloodContainer or not v549.BloodContainer.Parent or not v549.BloodOrbs then
            return;
        else
            local v552 = v549.Config.BloodOrbTemplate:Clone();
            v552.Parent = v549.BloodContainer;
            v552.CFrame = CFrame.new(v550);
            v552.Anchored = false;
            v552:SetNetworkOwner(v549.Player);
            for _, v554 in ipairs(v552:GetDescendants()) do
                if v554:IsA("BasePart") then
                    v554.Anchored = false;
                    v554:SetNetworkOwner(v549.Player);
                end;
            end;
            game.Debris:AddItem(v552, v549.Config.BloodOrbLifespan);
            local v555 = Instance.new("Attachment", v552);
            local v556 = Instance.new("AlignPosition", v552);
            v556.Mode = Enum.PositionAlignmentMode.OneAttachment;
            v556.MaxForce = 1e999;
            v556.Responsiveness = 200;
            v556.MaxVelocity = 0;
            v556.Position = v552.Position;
            v556.Attachment0 = v555;
            v549.BloodOrbs[v552] = {
                Character = v551, 
                Spawned = os.clock()
            };
            v552:AddTag((("%*BloodOrb"):format(v549.Player.Name)));
            return;
        end;
    end;
    v1.GiveBlood = function(v557, v558) --[[ Line: 2594 ]] --[[ Name: GiveBlood ]]
        -- upvalues: l_RunService_0 (copy), l_ServerScriptService_0 (copy), v80 (copy)
        if math.clamp(v557.Blood + v558, 0, v557.MaxBlood) == v557.LastBlood then
            return;
        else
            v557.Blood = math.clamp(v557.Blood + v558, 0, v557.MaxBlood);
            local v559 = false;
            if v557.Blood == v557.MaxBlood then
                v559 = not v557.Hunting;
                if v559 then
                    local v560;
                    if l_RunService_0:IsClient() then
                        v560 = false;
                    else
                        local v561 = require(l_ServerScriptService_0.Server.Systems.Core.RoundManager);
                        v560 = v561 and v561.CurrentSession and v561.CurrentSession.LastSurvivorAlive and true or false;
                    end;
                    v559 = not v560;
                end;
            end;
            if v559 then
                v557.BloodCooldownData = {
                    v557:IsOnCooldown("BloodHunt") or 0, 
                    os.clock()
                };
                v557:SetCooldownOf("BloodHunt", 0);
            elseif not v559 and v557.BloodCooldownData then
                local v562 = os.clock() - v557.BloodCooldownData[2];
                v557:SetCooldownOf("BloodHunt", (math.max(v557.BloodCooldownData[1] - v562, 0)));
                v557.BloodCooldownData = nil;
            end;
            v80(v557, "BLOOD", v557.Blood, v557.MaxBlood);
            v557.LastBlood = v557.Blood;
            return;
        end;
    end;
    v1.CollectOrb = function(v563, v564) --[[ Line: 2617 ]] --[[ Name: CollectOrb ]]
        -- upvalues: v9 (copy), v10 (copy)
        local v565 = v563.BloodOrbs or {};
        v563.Behavior.GiveBlood(v563, v563.Config.BloodOrbGive);
        v9:Play(v563.Config.Sounds.BloodOrbCollect, {
            Parent = v563.Rig.PrimaryPart
        });
        local v566 = v565[v564];
        if v566 and v10:IsAlive(v566.Character) then
            local v567 = v563.Behavior.IsHighlighted(v563, v566.Character);
            if not v567 or v567 < v563.Config.BloodOrbHighlightDuration then
                v563.Behavior.Highlight(v563, v566.Character, v563.Config.BloodOrbHighlightDuration);
            end;
        end;
        for v568, _ in pairs(v563.Behavior.Abilities) do
            local v570 = v563:IsOnCooldown(v568);
            if v568 ~= "Carving Slash" and v570 then
                v563:SetCooldownOf(v568, (math.max(v570 - v563.Config.BloodOrbCooldownReduction, 0)));
            end;
        end;
        v565[v564] = nil;
        v564:Destroy();
    end;
    v1.Highlight = function(v571, v572, v573) --[[ Line: 2651 ]] --[[ Name: Highlight ]]
        -- upvalues: v10 (copy)
        v573 = v573 or 10;
        v572 = typeof(v572) == "table" and v572.Rig or v572;
        v10:RevealPlayerAuraTo(v571.Player, v572, v573, v571.Config.HighlightColor or Color3.new(0.9, 0, 0));
        v572:AddTag(v571.Player.Name .. "666Highlight");
        v571.Highlights[v572] = {
            os.clock(), 
            v573
        };
    end;
    v1.IsHighlighted = function(v574, v575) --[[ Line: 2660 ]] --[[ Name: IsHighlighted ]]
        v575 = typeof(v575) == "table" and v575.Rig or v575;
        local v576 = v574.Highlights and v574.Highlights[v575];
        local v577 = v576 and v576[3];
        return v576 and os.clock() - v576[1] <= v576[2], v577;
    end;
    return v1;
end;
end)()
local rig=child(killers,"Sixer","Model");local root=child(rig,"HumanoidRootPart","Part");root.CFrame=CFrame.new();root.Position=v(0,0,0);rig.PrimaryPart=root;local ownerHum=child(rig,"Humanoid","Humanoid");ownerHum.MaxHealth=150;ownerHum.Health=150
local player=Instance.new("Player");player.Name="Tester";player.Character=rig
local actor={Rig=rig,Player=player,Config=config,Behavior=Behavior,Cache={},AbilityDisablers={},HeldAbilities={},Highlights={},ServerConnections={}}
function actor:GetPivot()return rig:GetPivot()end
local function target(name)
 local model=child(survivors,name or "Target","Model");local hum=child(model,"Humanoid","Humanoid");hum.Health=100;hum.MaxHealth=100
 local part=child(model,"Root","Part");part.CFrame=CFrame.new();part.Position=v(0,0,0);model.PrimaryPart=part
 return model,hum
end

Enum.EasingStyle={Quad=1};Enum.EasingDirection={Out=1}
Enum.PositionAlignmentMode={OneAttachment=1}
local Random={new=function()return {NextNumber=function()return 1 end}end}
local hitboxes={};modules.Hitboxes.CreateHitbox=function(_,owner,data)table.insert(hitboxes,data);return {Cancel=function()end}end
local cooldowns={};function actor:IsOnCooldown(name)return 10 end
function actor:SetCooldownOf(name,value)cooldowns[name]=value end
function actor:IncrementCharges()end
function actor:AddRecharge()end
function Util:IsAlive(model)return model and model.Parent~=nil end
function Statuses:PlayerHasStatus()return nil end
function Network:SetConnection()end
function Network:RemoveConnection()end
actor.Behavior=table.clone(Behavior)
actor.Behavior.GiveBlood=function(a,amount)a.Blood+=amount end
actor.Behavior.IsHighlighted=function()return nil,false end
actor.Behavior.Highlight=function(a,model,duration)a.Highlights[model]={now,duration,true}end
actor.Behavior.EmitVFX=function()end
actor.Config.Sounds={};actor.Blood=100;actor.MaxBlood=200;actor.BloodOrbs={}
actor.BloodContainer=child(map,"Orbs","Model")
config.BloodOrbTemplate=Instance.new("Part");config.BloodOrbTemplate.Position=v(0,0,0)
local debris={};function Debris:AddItem(object,duration)table.insert(debris,{object,duration})end
Behavior.SpawnBloodOrb(actor,v(0,0,0),nil)
assert(#debris==1 and debris[1][2]==90)
local orb=debris[1][1];Behavior.CollectOrb(actor,orb)
assert(orb.Destroyed and cooldowns["Carving Slash"]==nil and cooldowns.DemonicPursuit==7 and cooldowns.BloodHunt==7)
local function fireDuration(duration)
 local pending=table.clone(queue)
 for _,timer in pending do if timer.duration==duration then timer.callback(table.unpack(timer.args))end end
end
actor.Behavior.Abilities=table.clone(Behavior.Abilities);actor.Behavior.Abilities["Carving Slash"]=table.clone(Behavior.Abilities["Carving Slash"]);actor.Behavior.Abilities["Carving Slash"].CurrentCharges=1
actor.Cache.SlashNormal={Play=function()end};actor.Cache.SlashPower={Play=function()end}
for _,hit in {false,true}do
 actor.Blood=100;actor.BiteThread=nil;queue={};hitboxes={};Statuses.calls={}
 Behavior.Abilities["Carving Slash"].Callback(actor)
 fireDuration(.65);fireDuration(.4)
 local bite=hitboxes[#hitboxes];assert(bite and bite.Damage==10)
 if hit then local victim=target();bite.Connections.Hit(victim)end
 bite.Connections.Ended()
 local recovery=Statuses.calls[#Statuses.calls];assert(recovery.rig==rig and recovery.name=="Slowness"and recovery.data.Duration==(hit and 1.25 or 2.5))
 if hit then assert(Statuses.calls[1].name=="Hemmorhage"and Statuses.calls[1].data.Duration==100)end
end
config.CryLooker=Instance.new("AlignOrientation");actor.ShockwaveBuffer=0;queue={}
local slows={};local makeSlow=Util.CreateSpeedMultiplier
function Util:CreateSpeedMultiplier(parent,value,name,duration,...)table.insert(slows,{name,value,duration});return makeSlow(self,parent,value,name)end
Behavior.Abilities.InfernalCry.Callback(actor)
assert(slows[1][1]=="666CryCast" and slows[1][2]==.75 and math.abs(slows[1][3]-1.6)<1e-6)
assert(actor.AbilitiesDisabled and actor.ShockwaveBuffer==1)
fireDuration(.7);assert(not actor.AbilitiesDisabled)
config.CryShockwaveTemplate=Instance.new("Part");child(config.CryShockwaveTemplate,"VFX","Part")
local sizes={}
for _,hunt in {false,true}do
 actor.Hunting=hunt;hitboxes={};Statuses.calls={}
 Behavior.FireShockwave(actor,v(0,0,-1))
 local wave=hitboxes[1];assert(wave)
 sizes[hunt and 2 or 1]=wave.Size()
 local victim=target();function Methods:GetPlayerFromCharacter()return nil end
 wave.Connections.Hit(victim)
 local speed,strength
 for _,entry in Statuses.calls do if entry.rig==rig and entry.name=="Speed"then speed=entry.data elseif entry.rig==rig and entry.name=="Strength"then strength=entry.data end end
 if hunt then assert(speed and speed.Duration==2 and strength and strength.Duration==6)else assert(not speed and not strength)end
 assert(actor.Highlights[victim][2]==11)
end
assert(sizes[1].X==sizes[2].X and sizes[1].X==6.35)
local audio
function Sounds:Play(id,props)audio=props end
actor.Hunting=false;actor.Blood=0;actor.MaxBlood=200
Behavior.Abilities.BloodHunt.Callback(actor)
assert(audio.Parent==workspace.Sounds and audio.RollOffMaxDistance==nil)
print("PASS actual Sixer callbacks: orb expiry/collection excludes Slash, Eviscerate hit/miss recovery and 100s Hemorrhage, Cry cast slow/equal hunt size/buffs, global Blood Rush audio")
