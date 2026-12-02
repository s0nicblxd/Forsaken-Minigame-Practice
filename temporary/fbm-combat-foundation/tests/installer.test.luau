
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



local game=Instance.new("DataModel")
local workspace
local function child(parent,name,class)local object=Instance.new(class or "Folder");object.Name=name;object.Parent=parent;return object end
local function put(path,class)
 local parent=game;local pieces=string.split(path,"/")
 for i,name in pieces do parent=parent:FindFirstChild(name)or child(parent,name,i==#pieces and(class or "Folder")or "Folder")end
 return parent
end
local oldNew=Instance.new
function Instance.new(class,parent)
 local object=oldNew(class)
 object.AncestryChanged=signal();object.DescendantAdded=signal();object.HealthChanged=signal();object.CharacterAdded=signal()
 object._tags={}
 if class=="Humanoid"then object.Health=100;object.MaxHealth=100;object.WalkSpeed=16;object.HipHeight=0;object.DisplayDistanceType="Viewer"end
 if class=="Part"then object.Size={Y=2};object.Position={Y=0};object.CanCollide=true;object.CanTouch=true;object.CanQuery=true;object.CollisionGroup="Players";object.Anchored=false end
 if parent then object.Parent=parent end
 return object
end
local oldSet=mt.__newindex
function mt.__newindex(self,k,v)
 oldSet(self,k,v)
 if k=="Parent"then
  if self.AncestryChanged then self.AncestryChanged:Fire(self,v)end
  local parent=v
  while parent do if parent.DescendantAdded then parent.DescendantAdded:Fire(self)end;parent=parent.Parent end
 elseif k=="Character"and self.CharacterAdded then self.CharacterAdded:Fire(v)
 elseif k=="Health"and self.HealthChanged then self.HealthChanged:Fire(v)end
end
function Methods:GetTags()local tags={};for tag in self._tags do table.insert(tags,tag)end;return tags end
function Methods:HasTag(tag)return self._tags[tag]==true end
function Methods:AddTag(tag)self._tags[tag]=true end
function Methods:RemoveTag(tag)self._tags[tag]=nil end
function Methods:ClearAllChildren()for _,object in self:GetChildren()do object:Destroy()end end
function Methods:PivotTo(cf)self.LastPivot=cf;if self.PrimaryPart then self.PrimaryPart.Position=cf.Position end end
function Methods:SetNetworkOwner(player)self.Owner=player end
function Methods:GetServerTimeNow()return os.clock()end
local vmt={}
local function vec(x,y,z)return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},vmt)end
function vmt.__sub(a,b)return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
function vmt.__add(a,b)return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
local Vector3={new=vec,zero=vec(0,0,0)}
local CFrame={new=function(v)return {Position=v,Rotation={}}end}
local Enum={HumanoidRigType={R6="R6"},HumanoidDisplayDistanceType={None="None"},RaycastFilterType={Exclude="Exclude"}}
local RaycastParams={new=function()return {}end}
function Methods:Clone()
 local remap={}
 local function clone(object)
  local new=Instance.new(object.ClassName);remap[object]=new
  for k,v in object._props do
   if k~="AncestryChanged"and k~="DescendantAdded"and k~="HealthChanged"and k~="CharacterAdded"then new[k]=v end
  end
  new._attrs=copy(object._attrs);new._tags=copy(object._tags)
  for _,c in object:GetChildren()do clone(c).Parent=new end
  return new
 end
 local result=clone(self)
 for old,new in remap do if old.PrimaryPart then new.PrimaryPart=remap[old.PrimaryPart]end end
 return result
end
workspace=child(game,"Workspace","Workspace");workspace.FallenPartsDestroyHeight=-500
local players=child(game,"Players");players.PlayerAdded=signal();players.PlayerRemoving=signal()
function players:GetPlayers()return self:GetChildren()end
function players:GetPlayerFromCharacter(character)for _,player in self:GetPlayers()do if player.Character==character then return player end end end
local heartbeat=signal()
local groups={Default=true,Players=true,Survivors=true,Killers=true,InvisibleWalls=true}
local collisions={}
local physics={
 IsCollisionGroupRegistered=function(_,name)return groups[name]==true end,
 RegisterCollisionGroup=function(_,name)groups[name]=true end,
 GetRegisteredCollisionGroups=function()local result={};for name in groups do table.insert(result,{name=name})end;return result end,
 CollisionGroupSetCollidable=function(_,a,b,value)collisions[b]=value end,
}
function game:GetService(name)
 if name=="RunService"then return {IsServer=function()return true end,Heartbeat=heartbeat}end
 if name=="PhysicsService"then return physics end
 return self:FindFirstChild(name)
end
local modules={}
local function require(module)return modules[module]end
local warnings={}
local function warn(message)table.insert(warnings,message)end
local now=100
local realClock=os.clock
local os={clock=function()return now end}
local function rig(name,parent)
 local model=child(parent,name,"Model");model.Archivable=false
 local root=child(model,"HumanoidRootPart","Part");root.Position=vec(0,0,0);root.CanCollide=false
 local torso=child(model,"Torso","Part");torso.Position=vec(0,0,0)
 local hum=child(model,"Humanoid","Humanoid");hum.RigType="R6";hum:SetAttribute("BaseSpeed",16)
 model.PrimaryPart=root
 return model
end
local function player(name)
 local p=child(players,name,"Player");p:SetAttribute("Loaded",true)
 p.Character=rig(name,workspace.Players.Spectating)
 return p
end
function Methods:LoadCharacterAsync()
 local old=self.Character
 self.Character=rig(self.Name,workspace.Players.Spectating)
 if old then old:Destroy()end
end
local rep=put("ReplicatedStorage")
local core=put("ServerScriptService/Server/Systems/Core")
put("Workspace/Players/Spectating");put("Workspace/Players/Survivors");put("Workspace/Players/Killers")
local config=put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/DeathChoice/Config","ModuleScript")
local Config={GhostTag="Ghost",Attribute="DeathChoice",SwitchAttribute="GhostSwitchReadyAt",SwitchCooldown=2,
 HauntRange=60,CheerRange=120,HauntCooldown=30,CheerCooldown=30,CheerLines={{},{},{},{},{}},
 HauntRemote="GhostHaunt",CheerRemote="GhostCheer",Remote="DeathChoice",AbilityRemote="GhostAbility",JoinAttribute="GhostJoinOpen",VoidMargin=50}
modules[config]=Config
local callbacks={};local sent={}
local Network={SetConnection=function(_,name,kind,fn)callbacks[name]=fn end,RemoveConnection=function(_,name)callbacks[name]=nil end,
 FireClientConnection=function(_,recipient,name,kind,...)table.insert(sent,{player=recipient,name=name,args={...}})end}
modules[put("ReplicatedStorage/Modules/Network","ModuleScript")]=Network
local creates=0
local Actors={CurrentActors={}}
function Actors.CreateActor(_,p,role)
 creates+=1
 assert(not p.Character:HasTag("Ghost"));assert(p.Character:FindFirstChildOfClass("Humanoid").MaxHealth==100)
 return {Player=p,ActorType=role}
end
modules[put("ReplicatedStorage/Modules/Actors","ModuleScript")]=Actors
local applied=0
local Statuses={ApplyStatus=function()applied+=1;return "applied"end}
modules[put("ReplicatedStorage/Modules/Statuses","ModuleScript")]=Statuses
local spawnCalls=0
local controller={TrySpawn=function()spawnCalls+=1;return true end}
local originalSpawn=controller.TrySpawn
modules[put("ServerScriptService/CombatSpawnPads/Controller","ModuleScript")]=controller

function Methods:WaitForChild(name)return self:FindFirstChild(name)end
function Methods:GetAttributeChangedSignal(name)
 self._signals=self._signals or {};if not self._signals[name]then self._signals[name]=signal()end;return self._signals[name]
end
local oldSetAttribute=Methods.SetAttribute
function Methods:SetAttribute(name,value)oldSetAttribute(self,name,value);if self._signals and self._signals[name]then self._signals[name]:Fire()end end
local make=Instance.new
function Instance.new(class,parent)local object=make(class,parent);object.Died=signal();object.Changed=signal();object.Activated=signal();return object end
local pending={}
local function resume(thread,...)
 local ok,delay=coroutine.resume(thread,...);assert(ok,delay)
 if coroutine.status(thread)~="dead"then table.insert(pending,{thread=thread,time=now+(tonumber(delay)or 0)})end
 return thread
end
local task={spawn=function(fn,...)return resume(coroutine.create(fn),...)end,wait=function(delay)return coroutine.yield(delay or .01)end,
 defer=function(fn)table.insert(pending,{thread=coroutine.create(fn),time=now})end,
 delay=function(delay,fn)local thread=coroutine.create(fn);table.insert(pending,{thread=thread,time=now+delay});return thread end,
 cancel=function(thread)for _,job in pending do if job.thread==thread then job.cancelled=true end end end}
local function advance(delta)
 now+=delta
 local repeatWork=true
 while repeatWork do
  repeatWork=false
  for i=#pending,1,-1 do if pending[i].time<=now then local job=table.remove(pending,i);if not job.cancelled then resume(job.thread)end;repeatWork=true end end
 end
end
local service=game.GetService
local soundService=child(game,"SoundService");child(soundService,"Soundtrack","SoundGroup")
child(game,"Lighting")
local tween={Create=function()return {Play=function()end}end}
function game:GetService(name)
 if name=="RunService"then return {IsClient=function()return true end,Heartbeat=heartbeat}end
 if name=="TweenService"then return tween end
 if name=="Debris"then return {AddItem=function(_,item,delay)task.delay(delay,function()item:Destroy()end)end}end
 return service(self,name)
end
local Color3={new=function()return {}end}
local Vector2={new=function()return {}end}
local UDim2={fromScale=function()return {}end}
local TweenInfo={new=function()return {}end}
Enum.EasingStyle={Sine="Sine",Back="Back"};Enum.EasingDirection={Out="Out"}
local player=player("Local");players.LocalPlayer=player
local pg=child(player,"PlayerGui","PlayerGui")
local settings=child(child(player,"PlayerData"),"Settings")
local toggle=child(settings,"DeathScreenEnabled","BoolValue");toggle.Value=true
modules[put("ReplicatedStorage/Modules/DataHandler","ModuleScript")]={ReadPath=function()return settings end}
modules[put("ReplicatedStorage/Modules/Sounds","ModuleScript")]={PlayTheme=function()local old=soundService:FindFirstChild("deathLobby");if old then return old end;return child(soundService,"deathLobby","Sound")end,Play=function()end}
local resources=put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/Resources")
local template=child(resources,"DeathUI","ScreenGui");template.DisplayOrder=12;child(child(template,"Frame","Frame"),"DeathImage","ImageLabel")
child(resources,"DeathVignette","ScreenGui")
child(resources,"SoundGroupMuter","EqualizerSoundEffect")
local starts,shows,stops,releases=0,0,0,0
modules[put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/DeathChoice","ModuleScript")]={
 ReleaseHud=function()releases+=1 end,
 FreezeHud=function()end,Config={ScreenTime=3.5},
 Start=function()starts+=1;return {ShowScene=function()shows+=1 end,Stop=function()stops+=1 end}end,
}

function Methods:IsDescendantOf(root)local p=self.Parent;while p do if p==root then return true end;p=p.Parent end;return false end
local service=game.GetService
local rs={IsServer=function()return true end,IsClient=function()return false end,Heartbeat=heartbeat}
function game:GetService(name)if name=="RunService"then return rs end;return service(self,name)end
local function prepare(p,role)
 p.CharacterRemoving=signal();p.Character.Destroying=signal();p.Character.Humanoid.PlatformStand=false;p.Character.Parent=put("Workspace/Players/"..role)
 return p.Character
end
local owner=prepare(player,"Killers")
local victimPlayer=child(players,"Victim","Player");victimPlayer.Character=rig("Victim",workspace.Players.Survivors)
local victim=prepare(victimPlayer,"Survivors")
workspace.Players.Survivors.ChildAdded=signal();workspace.Players.Killers.ChildAdded=signal()
local actor={Rig=owner,Player=player,Cache={PursuitCutscene={Stop=function(self)self.Stopped=true end}},State={},AbilitiesDisabled=true}
local actorMap={[owner]=actor}
local Util={GetActor=function(_,rig)return actorMap[rig]end}
modules[put("ReplicatedStorage/Modules/Util","ModuleScript")]=Util

os.time=function()return 1234 end
local service=game.GetService
function game:GetService(name)if name=="RunService"then return {IsRunning=function()return false end}end;return service(self,name)end
put("ServerStorage")
local targets={}
targets[ [==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========] ]=put([==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========] ].Source=[==========[-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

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
-- uploaded animation edits stay intact]==========]
targets[ [==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========] ]=put([==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========] ].Source=[==========[




local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local TweenService = game:GetService("TweenService");
local Players = game:GetService("Players");
local Debris = game:GetService("Debris");
game:GetService("Lighting");
game:GetService("UserInputService");
local Sounds = require(ReplicatedStorage.Modules.Sounds);
local Actors = require(ReplicatedStorage.Modules.Actors);
local Ragdolls = require(ReplicatedStorage.Modules.Ragdolls);
local Lighting = require(ReplicatedStorage.Modules.Schematics.Lighting);
local Util = require(ReplicatedStorage.Modules.Util);
local Sprinting = require(ReplicatedStorage.Systems.Character.Game.Sprinting);
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes);
local Maid = require(ReplicatedStorage.Modules.Misc.Maid);
local Statuses = require(ReplicatedStorage.Modules.Statuses);
local Network = require(ReplicatedStorage.Modules.Network);
require(ReplicatedStorage.Modules.AchievementUtil);
local Device = require(ReplicatedStorage.Modules.Device);
local Projectiles = require(ReplicatedStorage.Modules.Projectiles);
local sv_AzureConstruct = require(script.sv_AzureConstruct);
local sv_Golem = require(script.sv_Golem);
local resolveAzureGrabConfig = require(script.GrabConfigDefaults);
local AnimationSupport = require(script.OptionalAnimations);
local spawn = task.spawn;
local delay = task.delay;
local u1 = RunService:IsClient();
local u2 = RunService:IsServer();
local u3 = RunService:IsStudio();
TweenInfo.new(1);
Random.new();
TweenInfo.new(0.2);
local u4;

if u1 then
	u4 = Players.LocalPlayer;
else
	u4 = u1;
end;

local u5 = {
	DivotSize = 3,
	DivotSizeDeviance = 0.25,
	DivotDepth = 0,
	WidthDeviance = 0.12,
	Tweens = true,
	AwayRotation = -45,
	AwayRotationDeviance = 1,
	RandomRotation = 25,
	TimeInterval = 0.01,
	TweenConfig = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
};

local function changeProp(p6, p7, p8)
	if p8 ~= p6[p7] then
		p6[p7] = p8;
	end;
end;

local function reconcile(p9, p10)
	for i, v in pairs(p10) do
		if p9[i] == nil then
			p9[i] = v;
		end;
	end;

	return p9;
end;

local function cWait(p11, p12, ...)

	local v13 = os.clock();

	while os.clock() - v13 < p11 do
		if p12(...) then
			return true;
		end;

		RunService.PostSimulation:Wait();
	end;

	return p12(...) and true or false;
end;

local function checkForPathInDict(p14, p15)
	local v16 = string.split(p15, "/");

	for i = 1, #v16 do
		if not p14[v16[i]] then
			return false;
		end;

		p14 = p14[v16[i]];
	end;

	return true;
end;

local function flattenVector(p17)
	return Vector3.new(p17.X, 0, p17.Z);
end;

local function sv_reward(p18, p19, p20)

	Actors:IncrementActorStats(p18.Player, {
		Action = p20,
		RewardType = p19 .. "KillerAction"
	});
end;

local function flRandom(p21, p22)
	return p21 + Random.new():NextNumber() * (p22 - p21);
end;

local function __displayWarn(p23)
end;

local function __getStunValidator(u24)

	return function()

		return (not Util:IsAlive(u24.Rig) or u24.Rig:GetAttribute("Stunned")) and true or false;
	end;
end;

local u25 = {};

local function freezeStamina(u26, p27)

	local u28 = os.clock();
	u25[u26] = u28;
	Sprinting:SetStaminaFrozen(u26, true);
	task.delay(p27, function()

		if u25[u26] ~= u28 then
			return;
		end;

		u25[u26] = nil;
		Sprinting:SetStaminaFrozen(u26, false);
	end);
end;

local function beamProjectile(p29, p30, p31, p32)
	local v33 = p32 ^ 2;
	local v34 = p30 * p32;
	local v35 = 0.5 * p29 * v33 + v34 + p31;
	local v36 = v35 - (p29 * v33 + v34) / 3;
	local v37 = (0.125 * p29 * v33 + 0.5 * v34 + p31 - 0.125 * (p31 + v35)) / 0.375 - v36;
	local magnitude = (v37 - p31).magnitude;
	local magnitude2 = (v36 - v35).magnitude;
	local unit = (p31 - v35).unit;
	local unit2 = (v37 - p31).unit;
	local unit3 = unit2:Cross(unit).unit;
	local unit4 = (v36 - v35).unit;
	local unit5 = unit4:Cross(unit).unit;
	local unit6 = unit3:Cross(unit2).unit;
	local v38 = CFrame.new(p31.x, p31.y, p31.z, unit2.x, unit3.x, unit6.x, unit2.y, unit3.y, unit6.y, unit2.z, unit3.z, unit6.z);
	local v39 = CFrame.new(v35.x, v35.y, v35.z, unit4.x, unit5.x, unit6.x, unit4.y, unit5.y, unit6.y, unit4.z, unit5.z, unit6.z);

	return magnitude, -magnitude2, v38, v39;
end;

local function getTrajectoryPoints(p40, p41, p42, p43)

	local v44 = p42;
	local v45 = {};

	for i = 0.05, 5, 0.05 do
		local v46 = p40 * 0.5 * i ^ 2 + p41 * i + p42;
		local v47 = vector.create(v46.x, v46.y, v46.z);
		local v48 = v47 - v44;
		local v49 = workspace:Raycast(v44, v48, p43);

		if v49 then
			local v50 = i - 0.05 + (v49.Position - v44).Magnitude / v48.Magnitude * 0.05;
			table.insert(v45, v49.Position);

			return v45, beamProjectile(p40, p41, p42, v50);
		end;

		table.insert(v45, v47);
		v44 = v47;
	end;

	return v45, beamProjectile(p40, p41, p42, 5);
end;

local clientDrawnConstructs = {};

local function __pcallMethod(u51, u52, ...)
	local success, result = pcall(function(...)

		if u52.Behavior[u51] then
			return u52.Behavior[u51](u52.Behavior, u52, ...);
		end;
	end, ...);

	if success then
		return result;
	end;

	warn((`[Azure]: Failed to call .{u51}() due to: {result}, {debug.traceback()}`));
end;

local function __playSound(p53, p54, p55)

	local v56 = Util:CopyTable(p55 or {
		Volume = 0.35,
		PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
	});

	if not (p55 and (p55.Parent or p55.Position)) then
		v56.Parent = p53.Rig.PrimaryPart;
	end;

	return Sounds:Play(p53.Config.Sounds[p54], v56);
end;

local u57 = {
	GroundBulb = 3,
	Vine = 3
};

local function getConstructLimit(p58, p59)

	local v60 = p58.Config.ConstructLimits or (p58.Config.MaxConstructs or p58.Config.TrapLimits);

	if v60 then
		v60 = v60[p59];
	end;

	if typeof(v60) == "number" then
		return v60;
	end;

	local v61 = p58.Config.ConstructConfigs and p58.Config.ConstructConfigs[p59];

	if v61 then
		v61 = v61.Limit or (v61.MaxAmount or v61.MaxCount);
	end;

	return typeof(v61) ~= "number" and (u57[p59] or 3) or v61;
end;

local function __cullConstruct(p62, p63, p64)
	local v65 = {};

	for _, v in pairs(p62.State.Constructs) do
		if p63 == v.Type then
			table.insert(v65, v);
		end;
	end;

	if p64 <= #v65 then
		table.sort(v65, function(p66, p67)
			return (p66.CreationIndex or 0) < (p67.CreationIndex or 0);
		end);
		v65[1]:Destroy();
	end;

	table.clear(v65);
end;

local function hasActiveGolem(p68)
	local v69 = p68.State and p68.State.Golems and next(p68.State.Golems) ~= nil;

	return v69;
end;

local u77 = {
	getTentacles = function(p70, p71)
		return p71.Rig:FindFirstChild("AZURETENTACLESRIG"):FindFirstChild("Tentacles");
	end,

	getGrabbingTentacle = function(p72, p73, p74)
		return p74:FindFirstChild("Top.R");
	end,

	OnStunnedAbsolute = function(p75, p76)

		if p76 and (p76.State and p76.State.ControllingGolem) then
			Statuses:ApplyStatus(p76.Rig, "Slowness", {
				Level = 2,
				Duration = 2.5,
				AppliedFrom = "Azure"
			});
			Statuses:ApplyStatus(p76.Rig, "Helpless", {
				Level = 1,
				Duration = 2.5,
				AppliedFrom = "Azure"
			});
		end;
	end
};

if u2 then
	function u77.sv_IsNearPlantSpawn(_, actor, position)
		local radius = actor.Config.PlantSpawnExclusionRadius or 20

		for _, part in workspace:GetDescendants() do
			if not part:IsA("BasePart") then continue end
			local isSpawn = part:IsA("SpawnLocation")
			local ancestor = part.Parent
			while not isSpawn and ancestor and ancestor ~= workspace do
				isSpawn = ancestor.Name == "SpawnPoints" or ancestor.Name == "BotSpawns"
				ancestor = ancestor.Parent
			end
			if isSpawn and (part.Position - position).Magnitude <= radius then
				return true
			end
		end
		return false
	end;

	function u77.sv_GetBlockingConstruct(p78, p79, p80)
		local PlacementRadius = p79.Config.PlacementRadius;
		local PlacementYFactor = p79.Config.PlacementYFactor;

		for _, v in pairs(p79.State.Constructs) do
			local v81 = v.Root and v.Root.Position;

			if v81 and ((v81 - p80) * Vector3.new(1, PlacementYFactor, 1)).Magnitude <= PlacementRadius then
				return v;
			end;
		end;

		return nil;
	end;

	function u77.sv_AddOblationProgress(p82, p83, p84)

		if p83.State and (p83.State.Golems and next(p83.State.Golems) ~= nil) then
			return;
		end;

		local v85 = math.max(0, tonumber(p84) or 0);
		local v86 = p83.State.OblationProgress + v85;
		local v87 = math.floor(v86 / 100);

		if p83.State.Oblation >= p83.Config.Oblation.Max and v87 > 0 then
			p83.State.OblationProgress = 99;

			return;
		end;

		if v87 > 0 then
			__pcallMethod("sv_IncreaseOblation", p83, v87);
		end;

		p83.State.OblationProgress = v86 % 100;
	end;

	function u77.sv_IncreaseOblation(p88, p89, p90)
		if p89.State and (p89.State.Golems and next(p89.State.Golems) ~= nil) then
			return;
		end;

		p89.State.Oblation = math.clamp(p89.State.Oblation + (p90 or 1), 0, p89.Config.Oblation.Max);
		p89.Rig:SetAttribute("Oblation", p89.State.Oblation);
	end;

	function u77.sv_DecreaseOblation(p91, p92, p93)
		p92.State.Oblation = math.clamp(p92.State.Oblation - (p93 or 1), 0, p92.Config.Oblation.Max);
		p92.Rig:SetAttribute("Oblation", p92.State.Oblation);
	end;

	function u77.sv_CreateConstruct(p94, u95, p96, p97)

		local v98 = Util:CopyTable(p97 or {});
		v98.Meta = Util:CopyTable(u95.Config.ConstructConfigs[p96]);
		local u99 = sv_AzureConstruct.new(p96, u95, v98);
		u95.State.ConstructCreationIndex = (u95.State.ConstructCreationIndex or 0) + 1;
		u99.CreationIndex = u95.State.ConstructCreationIndex;
		local UUID = u99.UUID;
		local u100 = Util:CopyTable(p97 or {});
		u100.UUID = u99.UUID;
		u100.Type = p96;
		u100.Root = u99.Root;
		u95:PCallAllClients("CreateConstruct", u100);
		u99:AddCallback("PostNetwork", function(p101, ...)

			u95:PCallAllClients("ConstructEvent", u100, p101, ...);
		end, "FireAllClients");
		u95.State.Constructs[UUID] = u99;
		u99:AddCallback("OnDestroyed", function()

			u95:PCallAllClients("DestroyConstruct", u100);
			u95.State.Constructs[UUID] = nil;
		end, "RemoveFromActor");
		u99.Prompt.Triggered:Connect(function(u102)

			local Character = u102.Character;
			local v103 = not Util:IsAlive(Character) and "You\'re dead." or ((tostring(Character.Parent) ~= "Survivors" and not workspace:GetAttribute("FriendlyFire")) and "You\'re no survivor." or (Character:GetAttribute("AzureQTEActive") and "You\'re busy." or (vector.magnitude(Character.PrimaryPart.Position - u99.Root.Position) > 10 and "Move closer." or (u99.QTEActive and "Someone\'s already working on this." or ((Character.PrimaryPart.Anchored or checkForPathInDict(u99 or {}, "newConstruct/Callbacks/ServerQTEEnd/QTEEndedServer")) and "You can\'t do that right now." or (not u99.QTEEnabled and "It\'s angry." or (not u99:HasLOS(Character) and "You can\'t see it." or nil)))))));

			if v103 then
				Network:FireClientConnection(u102, `{u95.Player.Name}AzureQTEWarning`, "REMOTE_EVENT", v103);

				return;
			end;

			u99.QTETokenIndex = (u99.QTETokenIndex or 0) + 1;
			local QTETokenIndex = u99.QTETokenIndex;
			local u104 = Character:FindFirstChildOfClass("Humanoid");
			local u105 = Maid.new();
			local Health = u104.Health;
			u99:ToggleQTEEnabled("BeingWorkedOn", false);
			Character:SetAttribute("AzureQTEActive", true);
			u99:StartQTE(u102);
			Network:FireClientConnection(u102, `{u95.Player.Name}AzureBeginQTE`, "REMOTE_EVENT", u99.Root);
			u105:Add(Character.AncestryChanged:Connect(function()

				u99:EndQTE();
			end));
			u105:Add(u104.HealthChanged:Connect(function()

				if Health > u104.Health then
					u99:EndQTE();
				end;

				Health = u104.Health;
			end));
			u105:Add(Character.PrimaryPart:GetPropertyChangedSignal("Position"):Connect(function()

				if vector.magnitude(Character.PrimaryPart.Position - u99.Root.Position) > 7.5 then
					u99:EndQTE();
				end;
			end));
			u99:AddCallback("ServerQTEEnd", function()

				u99:ToggleQTEEnabled("BeingWorkedOn", true);
				Character:SetAttribute("AzureQTEActive", nil);

				if u102 then
					Network:FireClientConnection(u102, `{u95.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT", u99.Root, QTETokenIndex);
				end;

				u105:Destroy();
				u99:RemoveCallback("ServerQTEEnd", "QTEEndedServer");
			end, "QTEEndedServer");
		end);
		u95.Maid:Add(u99);

		return u99;
	end;

	function u77.sv_OnMeleeHit(p106, p107, p108)
		for _, v in pairs(p107.State.Constructs) do
			if v.Type == "Vine" and p108 == v.AttachedCharacter then
				v:FireConnection("Release", p108);
			end;
		end;
	end;

	function u77.sv_CreateGolemRig(p109, p110, p111)
		local v112 = p110.Config.Instances.Golem:Clone();

		for _, descendant in ipairs(v112:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false;
				descendant.Massless = true;
				descendant.RootPriority = -10;
			end;
		end;

		v112:PivotTo(p110:GetPivot());
		v112.Parent = p110.Rig;
		v112.PrimaryPart.RootJoint.Part0 = p110.Rig.PrimaryPart;
		v112.PrimaryPart.RootJoint.Parent = p110.Rig.PrimaryPart;
		v112.PrimaryPart:Destroy();

		return v112;
	end;

	function u77.sv_ToggleAzureVisible(p113, p114, p115)
		if p115 then
			for _, descendant in ipairs(p114.Rig:GetDescendants()) do
				if (descendant:IsA("BasePart") or descendant:IsA("Decal")) and descendant:GetAttribute("OGTransparency") then
					descendant.Transparency = descendant:GetAttribute("OGTransparency");
				elseif (descendant:IsA("ParticleEmitter") or (descendant:IsA("Beam") or (descendant:IsA("Trail") or descendant:IsA("BillboardGui")))) and descendant:GetAttribute("OGEnabled") then
					descendant.Enabled = descendant:GetAttribute("OGEnabled");
				end;
			end;

			return;
		end;

		for _, descendant in ipairs(p114.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") or descendant:IsA("Decal") then
				descendant:SetAttribute("OGTransparency", descendant.Transparency);
				descendant.Transparency = 1;
			elseif descendant:IsA("ParticleEmitter") or (descendant:IsA("Beam") or (descendant:IsA("Trail") or descendant:IsA("BillboardGui"))) then
				descendant:SetAttribute("OGEnabled", descendant.Enabled);
				descendant.Enabled = false;
			end;
		end;
	end;

	function u77.sv_CreateAzureStatue(p116, p117, p118)

		local v119 = p117.Config.Instances.KillerFlower:Clone();
		v119:PivotTo(p118);
		v119.Parent = workspace.Map;
		p117:PCallAllClients("AnimateAzureStatue", v119, false);
		local v120 = p117.Rig:Clone();

		for _, descendant in ipairs(v120:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true;
				descendant.CanCollide = false;
				descendant.CanQuery = false;
			end;
		end;

		v120.PrimaryPart.Anchored = true;
		v120.Parent = workspace.Map;
		local v121 = AnimationSupport.Load(Util, v120, p117.Config.Animations.GolemStateEnter, false, "GolemStateEnter");
		local u122 = AnimationSupport.Load(Util, v120, p117.Config.Animations.GolemStateIdle, false, "GolemStateIdle");
		v121.Stopped:Once(function()

			u122:Play();
		end);
		p117.State.FakeAzureStatue = v120;
		v121:Play();

		return v119;
	end;

	function u77.sv_CreateGolemStatue(p123, p124, p125)
		local v126 = p125:Clone();

		for _, descendant in ipairs(v126:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true;
				descendant.CanCollide = false;
				descendant.CanQuery = false;
				descendant.Material = Enum.Material.Slate;
				descendant.Color = Color3.new(0.2, 0.2, 0.2);
			elseif descendant:IsA("Decal") or (descendant:IsA("SurfaceAppearance") or descendant:IsA("JointInstance")) then
				descendant:Destroy();
			end;
		end;

		p124.Config.Instances.GolemStatue.SurfaceAppearance:Clone().Parent = v126["Cube.001"];
		v126.Parent = workspace.Map.Ingame;

		return v126;
	end;

	function u77.sv_DestroyAzureStatue(p127, u128, p129)

		Debris:AddItem(p129, 1);
		u128:PCallAllClients("AnimateAzureStatue", p129, true);
		u128.Rig:PivotTo(u128.State.FakeAzureStatue:GetPivot());
		u128.State.FakeAzureStatue:Destroy();
		u128.State.FakeAzureStatue = nil;
		local rig = u128.Rig
		local root = rig.PrimaryPart
		local humanoid = rig:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid then return end
		local key = "AzureReturn_" .. tostring(os.clock())
		local finished, track, stopped, died = false, nil, nil, nil
		local function release()
			if finished then return end
			finished = true
			if stopped then stopped:Disconnect() end
			if died then died:Disconnect() end
			if track then track:Stop(0.1); track:Destroy() end

			Util:RemoveStackableProperty(root, "Anchored", key)
			if root.Parent and not root.Anchored then
				local ok, err = pcall(function()
					if u128.Player and u128.Player.Parent == game:GetService("Players") then
						root:SetNetworkOwner(u128.Player)
					else
						root:SetNetworkOwnershipAuto()
					end
				end)
				if not ok then warn("[Azure return] Physics handoff: " .. tostring(err)) end
			end
		end
		Util:GiveStackableProperty(root, "Anchored", key)

		task.delay(5, release)
		died = humanoid.Died:Connect(release)
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not animator then release(); return end
		local ok, err = pcall(function()
			track = AnimationSupport.Load(Util, rig, u128.Config.Animations.GolemStateExit, false, "GolemStateExit")
			track.Looped = false
			stopped = track.Stopped:Connect(release)
			track:Play(0, 1, 1.5)
		end)
		if not ok then
			release()
			warn("[Azure return] Exit animation failed: " .. tostring(err))
		end
	end;

	function u77.sv_DestroyGolemStatue(p131, p132, p133)
		p133:Destroy();
	end;

	local function sv_getGolemTransferCooldown(p134)
		return p134.Config.Golem.TransferCooldown or (p134.Config.GolemTransferCooldown or 3);
	end;

	local u135 = nil;

	local function sv_clearGolemSpawnLock(p136, p137)
		if p137 and p137 ~= p136.Cache.GolemSpawnLockToken then
			return;
		end;

		if not p136.State.GolemSpawnLocked then
			return;
		end;

		p136.State.GolemSpawnLocked = nil;
		p136.Cache.GolemSpawnLockToken = nil;
		p136.AbilitiesDisabled = false;
		p136.DisabledAbilities = nil;
		p136:PCallLocal("SetGolemSpawnAbilityLocks", false);
	end;

	local function sv_startGolemSpawnLock(u138, u139, p140, u141)

		if p140 <= 0 then
			if u141 and u135 then
				u135(u138, u139);
			end;

			return;
		end;

		local u142 = os.clock();
		u138.State.GolemSpawnLocked = true;
		u138.Cache.GolemSpawnLockToken = u142;
		u138:PCallLocal("SetGolemSpawnAbilityLocks", true);
		u138.AbilitiesDisabled = true;
		u138.DisabledAbilities = {
			Slash = true,
			Sow = true,
			Blossom = true,
			Grab = true,
			Unravel = true
		};
		task.delay(p140, function()

			if not u138.State or u138.State.ControllingGolem ~= u139 then
				return;
			end;

			local v143 = u138;
			local v144 = u142;

			if (not v144 or v144 == v143.Cache.GolemSpawnLockToken) and v143.State.GolemSpawnLocked then
				v143.State.GolemSpawnLocked = nil;
				v143.Cache.GolemSpawnLockToken = nil;
				v143.AbilitiesDisabled = false;
				v143.DisabledAbilities = nil;
				v143:PCallLocal("SetGolemSpawnAbilityLocks", false);
			end;

			if u141 and (u138.State and (u138.State.ControllingGolem == u139 and u135)) then
				u135(u138, u139);
			end;
		end);
	end;

	local function sv_updateGolemLifetimeDisplay(p145, p146)
		if p146 and (p146.UUID and p146.RemainingLifetime) then
			p145:PCallLocal("UpdateGolemLifetime", p146.UUID, p146.RemainingLifetime);
		end;
	end;

	local function sv_pauseGolemLifetime(p147, p148)
		if not p148 then
			return;
		end;

		if p148.LifetimeStartedAt then
			local v149 = os.clock() - p148.LifetimeStartedAt;
			p148.RemainingLifetime = math.max((p148.RemainingLifetime or 0) - v149, 0);
			p148.LifetimeStartedAt = nil;
		end;

		p148.LifetimeToken = (p148.LifetimeToken or 0) + 1;

		if p148 and (p148.UUID and p148.RemainingLifetime) then
			p147:PCallLocal("UpdateGolemLifetime", p148.UUID, p148.RemainingLifetime);
		end;
	end;

	u135 = function(u150, u151)
		if not u151 then
			return false;
		end;

		local v152 = u151.RemainingLifetime or u151.Lifetime;

		if not v152 or v152 <= 0 then
			u151:Destroy();

			return false;
		end;

		u151.RemainingLifetime = v152;
		u151.LifetimeStartedAt = os.clock();
		u151.LifetimeToken = (u151.LifetimeToken or 0) + 1;
		local LifetimeToken = u151.LifetimeToken;

		if u151 and (u151.UUID and u151.RemainingLifetime) then
			u150:PCallLocal("UpdateGolemLifetime", u151.UUID, u151.RemainingLifetime);
		end;

		task.delay(v152, function()

			if u151.LifetimeToken ~= LifetimeToken then
				return;
			end;

			if u150.State and (u150.State.Golems and (u150.State.Golems[u151.UUID] == u151 and u151.BeingControlled)) then
				u151.RemainingLifetime = 0;
				u151:Destroy();
			end;
		end);

		return true;
	end;

	function u77.sv_ControlGolem(p153, p154, p155, p156)

		if p154.State.ControllingGolem then
			return;
		end;

		local v157 = p156 == "Newborn" and true or p156 == "EmpoweredNewborn";
		local v158 = p154.Config.GolemSpawn.Windup or 0;
		local v159;

		if v157 then
			v159 = v158 > 0;
		else
			v159 = v157;
		end;

		if v159 then
			local v160 = p155.RemainingLifetime or p155.Lifetime;

			if not v160 or v160 <= 0 then
				p155:Destroy();

				return;
			end;

			p155.RemainingLifetime = v160;
			p155.LifetimeStartedAt = nil;
			p155.LifetimeToken = (p155.LifetimeToken or 0) + 1;

			if p155 and (p155.UUID and p155.RemainingLifetime) then
				p154:PCallLocal("UpdateGolemLifetime", p155.UUID, p155.RemainingLifetime);
			end;
		elseif not u135(p154, p155) then
			return;
		end;

		if p155.Statue then
			__pcallMethod("sv_DestroyGolemStatue", p154, p155.Statue);
			p155.Statue = nil;
		end;



		Util:GiveInvincible(p154.Rig, "AzureInflorescence_" .. tostring(os.clock()), 5);
		p155.BeingControlled = true;
		Util:GiveStackableAttribute(p154.Rig, "StunnedDisabled", "Golem");
		p154.Config.StatusData = {
			TotalTimeMult = 0.75,
			ExcludeIfAppliedFrom = "Azure"
		};
		local v161 = p154.Rig.PrimaryPart.CFrame * CFrame.new(0, -p154.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		local v162 = __pcallMethod("sv_CreateAzureStatue", p154, v161);
		p154.State.GolemReturnDummy = {
			Rig = v162,
			CFrame = p154.Rig.PrimaryPart.CFrame
		};

		if v162 then
			p154.Maid:Add(v162);
		end;

		__playSound(p154, "GolemAzureLeave", {
			Position = v161.Position
		});
		local v163 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		});
		v163.Parent = p154.Rig.PrimaryPart;
		Sounds:Play(p154.Config.Sounds.GolemControlled, v163);
		p154.Maid:Add(v162);
		__pcallMethod("sv_ToggleAzureVisible", p154, false);
		local CFrame2 = p154.Rig.PrimaryPart.CFrame;
		p154:PivotTo(p155.CFrame);
		local Empowered = p155.Empowered;
		local v164 = __pcallMethod("sv_CreateGolemRig", p154, p156 == "EmpoweredNewborn");

		if v164 then
			p154.Maid:Add(v164);
		end;

		if Empowered then
			local v165 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v165.Parent = p154.Rig.PrimaryPart;
			Sounds:Play(p154.Config.Sounds.GolemEnragedSpawn, v165);
			local v166 = __playSound(p154, "GolemEnragedIdle", {
				Looped = true
			});
			game.Debris:AddItem(v166, p154.Config.Golem.EnragedLifetime);
		end;

		p154.State.CurrentGolemRig = v164;
		p154.State.ControllingGolem = p155;
        p154.Rig:SetAttribute("FBAzureGolemActive", true)
        p154.Rig:SetAttribute("FBAzureGolemTransition", true)
        local transitionRig = p154.Rig
        local transitionToken = (transitionRig:GetAttribute("FBAzureTransitionToken") or 0) + 1
        transitionRig:SetAttribute("FBAzureTransitionToken", transitionToken)
        local function hideGolemShield(effect)
            if effect:IsA("ForceField") and transitionRig:GetAttribute("FBAzureGolemActive") and not transitionRig:GetAttribute("FBAzureGolemTransition") then
                if effect:GetAttribute("FBAzureShieldVisible") == nil then effect:SetAttribute("FBAzureShieldVisible", effect.Visible) end
                effect.Visible = false
            end
        end
        if p154.State.GolemShieldConnection then p154.State.GolemShieldConnection:Disconnect() end
        p154.State.GolemShieldConnection = transitionRig.DescendantAdded:Connect(hideGolemShield)
        p154.Maid:Add(p154.State.GolemShieldConnection)
        task.delay(5, function()
            if transitionRig.Parent and transitionRig:GetAttribute("FBAzureTransitionToken") == transitionToken then
                transitionRig:SetAttribute("FBAzureGolemTransition", false)
                for _, effect in transitionRig:GetDescendants() do hideGolemShield(effect) end
            end
        end)
		p154.Rig:SetAttribute("FootstepOverride", "GolemFootsteps");
		Util:CreateSpeedMultiplier(p154.Player, 0, "AzureGolemControl", p156 == "Control" and 0 or p154.Config.GolemSpawn.Windup, true);
		Util:CreateSpeedMultiplier(p154.Player, p154.Config.Golem.WalkspeedMultiplier, "GolemDefaultWalkspeed");
		Util:SetSpeedCap(p154.Rig, "GolemSpeedy", p154.Config.Golem.WalkspeedMultiplier * p154.Config.SprintSpeed + 5);
		local v167 = {
			Slash = p154.Config.Smash.Cooldown,
			Sow = p154.Config.GolemShockwave.Cooldown,
			Blossom = p154.Config.GolemFissure.Cooldown
		};
		p154.Cache.BaseCooldownTicks = {};
		p154.Cache.GolemTimeFlag = os.clock();

		for _, v in ipairs({ "Slash", "Sow", "Blossom" }) do
			p154.Cache.BaseCooldownTicks[v] = p154:IsOnCooldown(v);
			local v168 = p155.Cooldowns[v] or 0;
			local v169 = os.clock() - v168;
			p154:SetCooldownOf(v, (math.max(0, (v167[v] or 3) - v169)));
		end;

		p154:PCallLocal("ControlGolem", p155.UUID, p155.Empowered, p155.RemainingLifetime, not v159, CFrame2);

		if v157 then
			sv_startGolemSpawnLock(p154, p155, v158, v159);
			p154:PlayVoiceline("CreateGolem", {
				Priority = 2
			});
		else
			p154:SetCooldownOf("Unravel", p154.Config.Golem.TransferCooldown or (p154.Config.GolemTransferCooldown or 3));
		end;

		for _, v in pairs(p154.State.RootDistances) do
			v.Origin = p154.Rig.PrimaryPart.Position + Vector3.new(0, -p154.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		end;
	end;

	function u77.sv_ReleaseGolem(p170, p171, p172)

		if not p171.State.ControllingGolem or p172 ~= p171.State.ControllingGolem then
			return;
		end;

		p171.Config.StatusData = nil;
		Util:RemoveStackableAttribute(p171.Rig, "StunnedDisabled", "Golem");
		Util:GiveInvincible(p171.Rig, "GolemSwitch_" .. tostring(os.clock()), p171.Config.Golem.InvulnOnSwitch);
        p171.Rig:SetAttribute("FBAzureTransitionToken", (p171.Rig:GetAttribute("FBAzureTransitionToken") or 0) + 1)
        p171.Rig:SetAttribute("FBAzureGolemTransition", true)
        p171.Rig:SetAttribute("FBAzureGolemActive", false)
        if p171.State.GolemShieldConnection then p171.State.GolemShieldConnection:Disconnect(); p171.State.GolemShieldConnection = nil end
        for _, effect in p171.Rig:GetDescendants() do
            if effect:IsA("ForceField") and effect:GetAttribute("FBAzureShieldVisible") ~= nil then
                effect.Visible = effect:GetAttribute("FBAzureShieldVisible")
                effect:SetAttribute("FBAzureShieldVisible", nil)
            end
        end
		local GolemReturnDummy = p171.State.GolemReturnDummy;

		if not GolemReturnDummy then
			return;
		end;

		p172.CFrame = p171:GetPivot();
		p172.BeingControlled = false;

		if p172 then
			if p172.LifetimeStartedAt then
				local v173 = os.clock() - p172.LifetimeStartedAt;
				p172.RemainingLifetime = math.max((p172.RemainingLifetime or 0) - v173, 0);
				p172.LifetimeStartedAt = nil;
			end;

			p172.LifetimeToken = (p172.LifetimeToken or 0) + 1;

			if p172 and (p172.UUID and p172.RemainingLifetime) then
				p171:PCallLocal("UpdateGolemLifetime", p172.UUID, p172.RemainingLifetime);
			end;
		end;

		Util:SetSpeedCap(p171.Rig, "GolemSpeedy", 223, 0);
		__playSound(p171, "GolemReleased", {
			Position = p172.CFrame.Position
		});
		p171:PlayVoiceline("ReleaseGolem", {
			Priority = 2
		});
		local v174 = __pcallMethod("sv_CreateGolemStatue", p171, p171.State.CurrentGolemRig);
		p171.State.CurrentGolemRig:Destroy();
		p171.State.CurrentGolemRig = nil;
		p172.Statue = v174;
		local CFrame2 = p171.Rig.PrimaryPart.CFrame;
		__pcallMethod("sv_DestroyAzureStatue", p171, GolemReturnDummy.Rig);
		p171.State.GolemReturnDummy = nil;
		p171.State.ControllingGolem = nil;
		p171.Rig:SetAttribute("FootstepOverride", nil);
		Util:CreateSpeedMultiplier(p171.Player, 1, "AzureGolemControl", 0);
		Util:CreateSpeedMultiplier(p171.Player, 1, "GolemDefaultWalkspeed", 0);

		for _, v in ipairs({ "Slash", "Sow", "Blossom" }) do
			local v175 = (p171.Cache.BaseCooldownTicks[v] or 0) - (os.clock() - p171.Cache.GolemTimeFlag);
			p171:SetCooldownOf(v, (math.max(v175, 0)));
			p171.Cache.BaseCooldownTicks[v] = p171:IsOnCooldown(v);
		end;

		p171.Cache.BaseCooldownTicks = nil;
		p171.Cache.GolemTimeFlag = nil;
		p171:PCallLocal("ReleaseGolem", p172.UUID, v174, p172.CFrame, p172.RemainingLifetime, CFrame2);

		if p171.State.GolemSpawnLocked then
			p171.State.GolemSpawnLocked = nil;
			p171.Cache.GolemSpawnLockToken = nil;
			p171.AbilitiesDisabled = false;
			p171.DisabledAbilities = nil;
			p171:PCallLocal("SetGolemSpawnAbilityLocks", false);
		end;

		p171:SetCooldownOf("Unravel", p171.Config.Golem.TransferCooldown or (p171.Config.GolemTransferCooldown or 3));
		__pcallMethod("sv_ToggleAzureVisible", p171, true);
		local v176 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		});
		v176.Parent = p171.Rig.PrimaryPart;
		Sounds:Play(p171.Config.Sounds.GolemAzureReturn, v176);

		for _, v in pairs(p171.State.RootDistances) do
			v.Origin = p171:GetPivot().Position;
		end;
	end;


	function u77.sv_GrabSurvivor(_, actor, victim)
		if actor.State.GrabbingFlag then return end
		local rig, grab = actor.Rig, resolveAzureGrabConfig(actor)
		local function alive(model)
			return model and model:IsDescendantOf(workspace) and model.PrimaryPart
				and model:FindFirstChildOfClass("Humanoid") and Util:IsAlive(model)
		end
		if not alive(rig) or not alive(victim) then
			u77:sv_MissGrab(actor)
			return
		end
		local root, humanoid = rig.PrimaryPart, rig:FindFirstChildOfClass("Humanoid")
		local victimRoot, victimHumanoid = victim.PrimaryPart, victim:FindFirstChildOfClass("Humanoid")
		local victimActor = Util:GetActor(victim)
		local tracks, connections, objects, physics = {}, {}, {}, {}
		local phase, cleaned, detached = "pull", false, false
		local ragdolled = false
		local oldAnchored, oldAutoRotate = root.Anchored, humanoid.AutoRotate
		local oldPlatformStand = victimHumanoid.PlatformStand
		local invincibleKey = "AzureGrab_" .. tostring(os.clock())
		local freeze, victimSpeed, attachment
		local frozen = false
		local invincibleUntil
		local function safe(fn)
			local ok, err = pcall(fn)
			if not ok then warn("[Azure Enstrangle] cleanup: " .. tostring(err)) end
		end
		local function valid()
			return not cleaned and not actor.Destroyed and alive(rig) and alive(victim)
				and rig.PrimaryPart == root and victim.PrimaryPart == victimRoot
				and (phase == "flight" or not rig:GetAttribute("Stunned"))
		end
		local function speedLock(model, name)
			assert(valid(), "Grab cancelled before applying movement lock")
			local folder = model:FindFirstChild("SpeedMultipliers")
			if not folder then
				folder = Instance.new("Folder")
				folder.Name = "SpeedMultipliers"
				folder.Parent = model
			end
			local previous = folder:FindFirstChild(name)
			if previous then previous:Destroy() end
			local value = Instance.new("NumberValue")
			value.Name = name
			value.Value = 0
			value.Parent = folder
			return value
		end
		local function own(object)
			table.insert(objects, object)
			return object
		end
		local function unfreeze()
			if not frozen then return end
			frozen = false
			if freeze then freeze:Destroy(); freeze = nil end
			if root.Parent then
				root.Anchored = oldAnchored
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero


				if not oldAnchored then
					safe(function()
						if actor.Player and actor.Player.Parent == game:GetService("Players") then
							root:SetNetworkOwner(actor.Player)
						else
							root:SetNetworkOwnershipAuto()
						end
					end)
				end
			end
			if humanoid.Parent then humanoid.AutoRotate = oldAutoRotate end
		end
		local function detach()
			if detached then return end
			detached = true
			for _, object in objects do safe(function() object:Destroy() end) end
			for part, props in physics do
				if part.Parent then
					part.Massless = props.Massless
					part.CanCollide = props.CanCollide
				end
			end
			for name, track in tracks do
				if name ~= "GrabThrow" and name ~= "GrabVictimThrow" then
					safe(function() track:Stop(0.05) end)
				end
			end
		end
		local function cleanup()
			if cleaned then return end
			cleaned = true
			for _, connection in connections do connection:Disconnect() end
			safe(detach)
			safe(unfreeze)
			for _, track in tracks do
				safe(function() track:Stop(0); track:Destroy() end)
			end
			if phase ~= "impact" or not invincibleUntil or os.clock() >= invincibleUntil then
				safe(function() Util:RemoveInvincible(rig, invincibleKey) end)
			end
			if victimSpeed then safe(function() victimSpeed:Destroy() end) end
			safe(function() Util:RemoveStackableAttribute(victim, "Airborne", "AzureGrab") end)
			safe(function()
				victim:SetAttribute("AzureGrabbed", nil)
				victim:SetAttribute("IgnoreNoclip", nil)
				if victimHumanoid.Parent and not ragdolled then victimHumanoid.PlatformStand = oldPlatformStand end
				if victimRoot.Parent and not victimRoot.Anchored then victimRoot:SetNetworkOwnershipAuto() end
			end)
			if victimActor then safe(function() victimActor:DisableAbilities("AzureGrabbing", false) end) end
			safe(function() rig:SetAttribute("MoveAnimationOverwrite", nil) end)
			actor.State.GrabbingFlag = nil
			actor.State.ThrowRequest = nil
			actor.State.AzureGrabCleanup = nil
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {}
			safe(function() actor:PCallLocal("SetGrabAbilityLocks", false) end)
			safe(function() actor:PCallLocal("SetGrabStaminaRegenReduction", false) end)
			safe(function() actor:PCallLocal("SetGrabSprintDisabled", false) end)
			safe(function() Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT", Vector3.new(0, 0, -1)) end)
			safe(function() actor:PCallAllClients("OnHomingStopped") end)
			safe(function() actor:PCallLocal("OnHomingStopped") end)
			safe(function() actor:PCallAllClients("OnThrowEnded", victim) end)
			safe(function() actor:PCallLocal("ResetGrabVisuals") end)
			if ragdolled and phase ~= "impact" and alive(victim) then
				safe(function() Ragdolls.DisableRagdoll(victim) end)
			end
		end
		actor.State.GrabbingFlag = true
		actor.State.ThrowRequest = nil
		actor.State.AzureGrabCleanup = cleanup

		for _, model in {rig, victim} do
			table.insert(connections, model.Destroying:Connect(cleanup))
			table.insert(connections, model.AncestryChanged:Connect(function()
				if not model:IsDescendantOf(workspace) then cleanup() end
			end))
			local hum = model:FindFirstChildOfClass("Humanoid")
			table.insert(connections, hum.Died:Connect(cleanup))
		end

		local function load(name, model)
			assert(valid(), "Grab cancelled before loading animation")
			local track = AnimationSupport.Load(Util, model, actor.Config.Animations[name], false, name)
			track.Looped = name:match("Idle$") ~= nil or name:match("Walk$") ~= nil
				or name:match("Run$") ~= nil or name == "GrabPullingLoop" or name == "GrabVictimHooked"
			track.Priority = Enum.AnimationPriority.Action
			tracks[name] = track
			return track
		end
		local function waitTrack(track, maxTime, update, marker)
			local began, stopped, reached = os.clock(), false, false
			local stoppedConnection = track.Stopped:Connect(function() stopped = true end)
			table.insert(connections, stoppedConnection)
			local markerConnection
			if marker then
				markerConnection = track:GetMarkerReachedSignal(marker):Connect(function() reached = true end)
				table.insert(connections, markerConnection)
			end
			track:Play(0.025)
			while valid() do
				local elapsed = os.clock() - began
				if update then update(elapsed) end

				local deadline = track.Length > 0 and math.min(track.Length + 0.25, maxTime) or maxTime
				if reached or stopped or elapsed >= deadline then break end
				task.wait()
			end
			stoppedConnection:Disconnect()
			if markerConnection then markerConnection:Disconnect() end
			return valid()
		end
		local function applyImpact(result, velocity, releasedAt)
			if not valid() then return end
			local position, normal = result.Position, result.Normal


			local hitboxFolder = workspace:FindFirstChild("Hitboxes")
			if hitboxFolder then
				local display = Instance.new("Part")
				display.Name = tostring(actor.Player) .. "Hitbox"
				display.Shape = Enum.PartType.Ball
				display.Size = Vector3.new(1, 1, 1) * grab.BlastRadius * 2
				display.CFrame = CFrame.new(position)
				display.Color = Color3.new(0.5, 1, 0.5)
				display.Transparency = 1
				display.Anchored = true
				display.CanCollide = false
				display.CanTouch = false
				display.CanQuery = false
				display.CastShadow = false
				display.Parent = hitboxFolder
				Debris:AddItem(display, 0.36)
			end
			phase = "impact"
			local close = (position - root.Position).Magnitude <= (grab.CloseThrowDistance or 20)
			if close then
				local helpless = Statuses:ApplyStatus(rig, "Helpless", {
					Level = 1, Duration = grab.CloseThrowHelpless or 4
				})

				if helpless then helpless.TimeRequired = grab.CloseThrowHelpless or 4 end
				local slowness = Statuses:ApplyStatus(rig, "Slowness", {Level = 2, Duration = 2})
				if slowness then slowness.TimeRequired = 2 end
			end
			victim:SetAttribute("AzureGrabbed", nil)

			victim:SetAttribute("AzureThrowLandedUntil", os.clock() + (grab.PlantTriggerDuration or 1.5))
			local bounce = (velocity - 2 * velocity:Dot(normal) * normal) / 4
			victim:PivotTo(CFrame.new(position + normal * 2))
			Ragdolls.AddProfile(victim, {Velocity = bounce})
			Ragdolls.EnableRagdoll(victim, grab.RagdollDuration)
			victimRoot.AssemblyLinearVelocity = bounce
			__playSound(actor, "GrabImpact", {RollOffMaxDistance = 300, Position = position})
			actor:PCallAllClients("OnGroundExplode", position, result.Instance)
			local effect = actor.Config.Instances.SlamVFX:Clone()
			effect.Parent = workspace.Terrain
			effect.CFrame = CFrame.new(position, position + normal) * CFrame.Angles(math.pi / 2, 0, 0)
			Debris:AddItem(effect, 4)
			Util:EmitParticles(effect)

			local healthBefore = victimHumanoid.Health + (victimHumanoid:GetAttribute("Overheal") or 0)
			Util:ApplyDamage(victim, grab.Damage, nil, actor.Rig)
			local healthAfter = victimHumanoid.Health + (victimHumanoid:GetAttribute("Overheal") or 0)
			if healthBefore > healthAfter then
				__pcallMethod("sv_AddOblationProgress", actor, (healthBefore - healthAfter) * actor.Config.Oblation.BuildPerDamage)
			end
			Actors:IncrementActorStats(actor.Player, {Action = "Threw Survivor", RewardType = "EasyKillerAction"})
			local nearby = workspace.Players.Survivors:GetChildren()
			if workspace:GetAttribute("FriendlyFire") then
				for _, other in workspace.Players.Killers:GetChildren() do table.insert(nearby, other) end
			end
			for _, other in nearby do
				if other == victim or other == rig or not alive(other) then continue end
				local delta = other.PrimaryPart.Position - position
				if delta.Magnitude > grab.BlastRadius then continue end
				local horizontal = Vector3.new(delta.X, 0, delta.Z)
				local direction = horizontal.Magnitude > 0.001 and horizontal.Unit or Vector3.zero
				local knockback = (direction + Vector3.new(0, 0.6, 0)) * grab.KnockbackPower
				other.PrimaryPart.AssemblyLinearVelocity = knockback
				Ragdolls.AddProfile(other, {Velocity = knockback})
				Ragdolls.EnableRagdoll(other, grab.RagdollDuration)
				Actors:IncrementActorStats(actor.Player, {
					Action = tostring(other.Parent) == "Killers" and "Threw Survivor into Killer" or "Threw Survivor into Survivor",
					RewardType = "EasyKillerAction"
				})
			end
		end
		local ok, err = xpcall(function()
			__pcallMethod("sv_OnMeleeHit", actor, victim)
			if not valid() then return end
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {Slash = true, Sow = true, Blossom = true, Unravel = true}
			actor:PCallLocal("SetGrabAbilityLocks", true, true)
			actor:PCallLocal("SetGrabStaminaRegenReduction", true)
			actor:PCallLocal("SetGrabSprintDisabled", true)
			victimSpeed = speedLock(victim, "AzureGrab")
			Util:GiveStackableAttribute(victim, "Airborne", "AzureGrab")
			victim:SetAttribute("AzureGrabbed", true)
			victim:SetAttribute("IgnoreNoclip", true)
			victimHumanoid.PlatformStand = true
			if victimActor then victimActor:DisableAbilities("AzureGrabbing", true) end
			for _, part in victim:GetDescendants() do
				if part:IsA("BasePart") then
					physics[part] = {Massless = part.Massless, CanCollide = part.CanCollide}
					part.Massless = true
					part.CanCollide = false
				end
			end
			if not victimRoot.Anchored then victimRoot:SetNetworkOwner(nil) end
			attachment = own(Instance.new("Attachment", root))
			local victimAttachment = own(Instance.new("Attachment", victimRoot))
			local align = own(Instance.new("AlignPosition", victimRoot))
			align.Attachment0, align.Attachment1 = victimAttachment, attachment
			align.Responsiveness, align.RigidityEnabled = 200, true
			local orientation = own(Instance.new("AlignOrientation", victimRoot))
			orientation.Attachment0, orientation.Attachment1 = victimAttachment, attachment
			orientation.Responsiveness, orientation.RigidityEnabled = 200, true
			local initial = victimRoot.Position
			local reelDirection = root.CFrame.LookVector
			local victimRotation = victimRoot.CFrame.Rotation
			local offset = CFrame.new(0, 0, -3)
			attachment.CFrame = root.CFrame:ToObjectSpace(CFrame.new(initial))
			local function pull(elapsed)
				local targetPosition = root.Position + reelDirection * 3
				local alpha = TweenService:GetValue(math.clamp(elapsed / grab.PullTime, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
				local position = initial:Lerp(targetPosition, alpha)
				attachment.CFrame = root.CFrame:ToObjectSpace(CFrame.new(position) * victimRotation)
			end
			__playSound(actor, "Grabbed", {Parent = victimRoot})
			Sounds:Play(actor.Config.Sounds.Grab, {Parent = root, Volume = 0.35})
			actor:PlayVoiceline("GrabHit", {Priority = 2})
			load("GrabVictimHooked", victim):Play(0.025)
			load("GrabPullingLoop", rig):Play(0.025)
			local pullStart = os.clock()
			while valid() and os.clock() - pullStart < grab.PullTime do
				pull(os.clock() - pullStart)
				task.wait()
			end
			if not valid() then return end
			attachment.CFrame = offset
			tracks.GrabVictimHooked:Stop(0.05)
			tracks.GrabPullingLoop:Stop(0.05)
			phase = "success"
			actor:PCallLocal("SetGrabSprintDisabled", true)
			frozen = true
			freeze = speedLock(rig, "AzureGrabSuccess")
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			root.Anchored = true
			humanoid.AutoRotate = false
			Util:GiveInvincible(rig, invincibleKey)
			local success = load("GrabShootSuccess", rig)
			load("GrabVictimSuccess", victim):Play(0.025)
			if not waitTrack(success, grab.SuccessAnimationTimeout or 8) then return end
			tracks.GrabShootSuccess:Stop(0.05)
			tracks.GrabVictimSuccess:Stop(0.05)
			unfreeze()
			invincibleUntil = os.clock() + 0.5
			task.delay(0.5, function() safe(function() Util:RemoveInvincible(rig, invincibleKey) end) end)
			phase = "hold"
			actor.DisabledAbilities = {Sow = true, Blossom = true, Unravel = true}
			actor:PCallLocal("SetGrabAbilityLocks", true, false)
			actor:PCallLocal("SetGrabSprintDisabled", false)
			actor:SetCooldownOf("Slash", 0)
			actor:SetCooldownOf("Grab", 0)
			rig:SetAttribute("MoveAnimationOverwrite", "Grab")
			for _, name in {"GrabIdle", "GrabWalk", "GrabRun"} do load(name, rig) end
			for _, name in {"GrabVictimIdle", "GrabVictimWalk", "GrabVictimRun"} do load(name, victim) end
			Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT")
			actor:PCallAllClients("OnHomingStart")
			actor:PCallLocal("OnHomingStart")
			actor.State.ThrowRequest = false
			local holdStart, movement = os.clock(), nil
			while valid() and actor.State.ThrowRequest == false and os.clock() - holdStart < grab.HoldMaxDuration do
				local speed = root.AssemblyLinearVelocity.Magnitude
				local nextMovement = speed > 12 and "Run" or speed > 1 and "Walk" or "Idle"
				if nextMovement ~= movement then
					if movement then
						tracks["Grab" .. movement]:Stop(0.1)
						tracks["GrabVictim" .. movement]:Stop(0.1)
					end
					tracks["Grab" .. nextMovement]:Play(0.1)
					tracks["GrabVictim" .. nextMovement]:Play(0.1)
					movement = nextMovement
				end
				task.wait()
			end
			local cancelled = actor.State.ThrowRequest == "Cancel"
			actor.State.ThrowRequest = nil
			actor:PCallAllClients("OnHomingStopped")
			actor:PCallLocal("OnHomingStopped")
			if not valid() then return end
			if cancelled then

				phase = "cancelled"
				detach()
				victimRoot.AssemblyLinearVelocity = Vector3.zero
				victimRoot.AssemblyAngularVelocity = Vector3.zero
				actor:SetCooldownOf("Grab", grab.CooldownCancel or grab.CooldownMiss)
				cleanup()
				local helpless = Statuses:ApplyStatus(rig, "Helpless", {Level = 1, Duration = 2})
				if helpless then helpless.TimeRequired = 2 end
				return
			end
			phase = "release"
			actor.AbilitiesDisabled = true
			local throwTrack = load("GrabThrow", rig)
			local victimThrow = load("GrabVictimThrow", victim)
			for _, name in {"GrabIdle", "GrabWalk", "GrabRun", "GrabVictimIdle", "GrabVictimWalk", "GrabVictimRun"} do
				tracks[name]:Stop(0.05)
			end
			throwTrack:Play(0.025)
			if not waitTrack(victimThrow, grab.ThrowAnimationTimeout or 8, nil, "Throw") then return end

			if not valid() then return end
			local direction = actor.State.MousePosition
			if typeof(direction) ~= "Vector3" or direction.Magnitude < 0.001
				or direction.Magnitude ~= direction.Magnitude or direction.Magnitude == math.huge then
				direction = root.CFrame.LookVector
			end
			direction = direction.Unit
			Network:FireClientConnection(actor.Player, "SetTrackingMousePosition", "REMOTE_EVENT", direction)
			detach()
			phase = "flight"
			actor:PCallLocal("SetGrabStaminaRegenReduction", false)
			rig:SetAttribute("MoveAnimationOverwrite", nil)
			actor:PCallLocal("SetGrabAbilityLocks", false)
			actor.AbilitiesDisabled = false
			actor.DisabledAbilities = {}
			actor:SetCooldownOf("Grab", grab.CooldownSuccess)
			local releasedAt = os.clock()
			local helpless = Statuses:ApplyStatus(rig, "Helpless", {Level = 1, Duration = grab.ThrowHelpless or 2})
			if helpless then helpless.TimeRequired = grab.ThrowHelpless or 2 end
			Ragdolls.EnableRagdoll(victim)
			ragdolled = true
			victimRoot:SetNetworkOwner(nil)
			local velocity = direction * grab.ThrowVelocity
			victimRoot.AssemblyLinearVelocity = velocity
			Sounds:Play(actor.Config.Sounds.GrabThrow, {Parent = root, Volume = 0.35})
			__playSound(actor, "GrabThrown", {Parent = victimRoot})
			actor:PlayVoiceline("GrabThrow", {Priority = 2})
			local trail = actor.Config.Instances.ThrowTrailVFX:Clone()
			for _, child in trail:GetChildren() do
				child.Parent = victim:FindFirstChild("Torso") or victimRoot
				own(child)
			end
			trail:Destroy()
			actor:PCallAllClients("OnThrown", victim)
			local params = RaycastParams.new()
			params.FilterDescendantsInstances = {workspace.Players}
			params.CollisionGroup = workspace:GetAttribute("FriendlyFire") and "Default" or "Survivors"
			params.RespectCanCollide = true
			local previousPosition = victimRoot.Position
			while valid() and os.clock() - releasedAt < 3 do
				local dt = task.wait()
				if not valid() then return end
				velocity -= Vector3.new(0, workspace.Gravity * grab.GravityCoefficient * dt, 0)
				local displacement = victimRoot.Position - previousPosition
				local result = displacement.Magnitude > 0.001 and workspace:Raycast(previousPosition, displacement, params)
				result = result or workspace:Raycast(victimRoot.Position, velocity * dt * 2, params)
				if not result and os.clock() - releasedAt > 0.2 then
					result = workspace:Raycast(victimRoot.Position, Vector3.new(0, -3.4, 0), params)
				end
				if result then applyImpact(result, velocity, releasedAt); return end
				previousPosition = victimRoot.Position
				victimRoot.AssemblyLinearVelocity = velocity
			end
			if valid() then
				phase = "impact"
				Ragdolls.EnableRagdoll(victim, grab.RagdollDuration)
			end
		end, debug.traceback)
		if phase == "pull" or phase == "success" or phase == "hold" or phase == "release" then
			safe(function() actor:SetCooldownOf("Grab", grab.CooldownMiss) end)
		end

		for _, object in objects do safe(function() object:Destroy() end) end
		cleanup()
		if not ok then warn("[Azure Enstrangle] " .. tostring(err)) end
	end;

	function u77.sv_MissGrab(p255, p256)

		p256:PCallLocal("SetGrabSprintDisabled", false);
		p256:PCallLocal("SetGrabStaminaRegenReduction", false);
		p256:PCallLocal("SetGrabAbilityLocks", false);
		p256.State.GrabWindingUp = false;
		p256.State.GrabReadyToFire = false;
		p256:SetCooldownOf("Grab", p256.Config.Grab.CooldownMiss);
		Util:CreateSpeedMultiplier(p256.Rig, p256.Config.Grab.MissSlowness, "AzureGrabMissed", p256.Config.Grab.MissSlownessDuration);
		p256.AbilitiesDisabled = false;
		p256.DisabledAbilities = {};
	end;

	function u77.sv_UpdateFlowers(p257, p258, p259, p260)
		p258:PCallAllClients("UpdateFlowers", p259, p260);
	end;
else
	local function getRandomRotationCF(p261)
		local Angles = CFrame.Angles;
		local v262 = Random.new():NextNumber(-p261, p261);
		local v263 = math.rad(v262);
		local v264 = Random.new():NextNumber(-p261, p261);
		local v265 = math.rad(v264);
		local v266 = Random.new():NextNumber(-p261, p261);

		return Angles(v263, v265, (math.rad(v266)));
	end;

	local function getRandomScaleVector(p267)
		local v268 = p267 or 0.25;
		local v269 = Random.new():NextNumber(1 - v268, v268 + 1);
		local v270 = Random.new():NextNumber(1 - v268, v268 + 1);
		local v271 = Random.new();

		return Vector3.new(v269, v270, v271:NextNumber(1 - v268, v268 + 1));
	end;

	local function getAbilityIcon(p272)

		local v273 = u4 and u4:FindFirstChild("PlayerGui");

		if v273 then
			v273 = v273:FindFirstChild("MainUI");
		end;

		if v273 then
			v273 = v273:FindFirstChild("AbilityContainer");
		end;

		if v273 then
			v273 = v273:FindFirstChild(p272);
		end;

		return v273;
	end;

	local function setAbilityCount(p274, p275, p276, p277)

		local v278 = u4 and u4:FindFirstChild("PlayerGui");

		if v278 then
			v278 = v278:FindFirstChild("MainUI");
		end;

		if v278 then
			v278 = v278:FindFirstChild("AbilityContainer");
		end;

		if v278 then
			v278 = v278:FindFirstChild(p275);
		end;

		if v278 then
			v278 = v278:FindFirstChild("Charges");
		end;

		if not v278 then
			return;
		end;

		p274.Cache.AbilityCountTextColors = p274.Cache.AbilityCountTextColors or {};

		if not p274.Cache.AbilityCountTextColors[p275] then
			p274.Cache.AbilityCountTextColors[p275] = v278.TextColor3;
		end;

		local v279 = math.min(p276, p277);
		v278.Text = v279 <= 0 and "" or tostring(v279);
		local v280;

		if p277 <= v279 then
			v280 = Color3.fromRGB(255, 70, 70);
		else
			v280 = p274.Cache.AbilityCountTextColors[p275];
		end;

		v278.TextColor3 = v280;
	end;

	local function setAbilityIconVisible(p281, p282, p283)

		local v284 = u4 and u4:FindFirstChild("PlayerGui");

		if v284 then
			v284 = v284:FindFirstChild("MainUI");
		end;

		if v284 then
			v284 = v284:FindFirstChild("AbilityContainer");
		end;

		if v284 then
			v284 = v284:FindFirstChild(p282);
		end;

		if not v284 then
			return;
		end;

		p281.Cache.HiddenAbilityIconSizes = p281.Cache.HiddenAbilityIconSizes or {};
		local HiddenAbilityIconSizes = p281.Cache.HiddenAbilityIconSizes;

		if p283 then
			if HiddenAbilityIconSizes[p282] then
				v284.Size = HiddenAbilityIconSizes[p282];
				HiddenAbilityIconSizes[p282] = nil;
			end;

			v284.Visible = true;

			return;
		end;

		if not HiddenAbilityIconSizes[p282] then
			HiddenAbilityIconSizes[p282] = v284.Size;
		end;

		v284.Visible = false;
		v284.Size = UDim2.fromScale(0, 0);
	end;

	local function updateConstructCounters(p285)

		local v286 = p285.State.ConstructCounts or {};
		setAbilityCount(p285, "Sow", v286.GroundBulb or 0, (getConstructLimit(p285, "GroundBulb")));
		setAbilityCount(p285, "Blossom", v286.Vine or 0, (getConstructLimit(p285, "Vine")));
	end;

	local function getGolemLifetimeBarData(p287)
		local Golems = p287.State.Golems;

		if not Golems then
			return nil;
		end;

		local v288 = p287.State.ControllingGolem or p287.State.SelectedGolem;

		if v288 then
			v288 = Golems[v288];
		end;

		return v288;
	end;

	local function updateGolemLifetimeBar(p289)
		local Unravel = p289.Behavior.Abilities.Unravel;
		local Golems = p289.State.Golems;
		local v290;

		if Golems then
			v290 = p289.State.ControllingGolem or p289.State.SelectedGolem;

			if v290 then
				v290 = Golems[v290];
			end;
		else
			v290 = nil;
		end;

		if not (v290 and (v290.Lifetime and v290.RemainingLifetime)) then
			Unravel.ChargeDuration = nil;
			Unravel.CurrentRecharge = nil;
			Unravel.RechargeInverted = nil;
			Unravel.RechargePaused = nil;

			return;
		end;

		local v291 = math.clamp(v290.RemainingLifetime, 0, v290.Lifetime);

		if p289.State.ControllingGolem and v290.LifetimeStartedAt then
			local v292 = v291 - (os.clock() - v290.LifetimeStartedAt);
			v291 = math.max(v292, 0);
		end;

		Unravel.ChargeDuration = v290.Lifetime;
		Unravel.CurrentRecharge = math.clamp(v290.Lifetime - v291, 0, v290.Lifetime);
		Unravel.RechargeInverted = true;
		Unravel.RechargePaused = not (p289.State.ControllingGolem and v290.LifetimeStartedAt);
	end;

	function u77.lcl_DenyBuild(p293, p294, p295, message)

		Util:CreateWarning("AzureBuildNo", message or "Move further away from your other plants.");
		__playSound(p294, "BuildDenied", {
			Parent = workspace
		});
	end;

	function u77.lcl_SetGolemSpawnAbilityLocks(p296, p297, u298)

		task.defer(function()

			for _, v in ipairs({ "Slash", "Sow", "Blossom", "Unravel" }) do
				Util:ToggleLockForAbilityIcon(v, "GolemSpawn", u298);
			end;
		end);
	end;

	function u77.lcl_ResetGrabVisuals(_, actor)
		if actor.State then
			actor.State.GrabAimingSequence = nil
			actor.State.GrabAimingBeam = nil
			actor.State.TrackingMousePosition = nil
			actor.State.GrabbedRoot = nil
		end
		actor.LookFlag = nil
		if actor.Cache then
			actor.Cache.AzureFacingToken = nil
			actor.Cache.AzureAimRenderToken = nil
			actor.Cache.AzureHoldRenderToken = nil
		end
		RunService:UnbindFromRenderStep("AzureCameraUpdate")
		RunService:UnbindFromRenderStep("AzureCameraUpdateHoming")
		RunService:UnbindFromRenderStep("MouseTracking")
		local rig = actor.Rig
		local hum = rig and rig:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		rig:SetAttribute("AzureGrabFacing", nil)
		rig:SetAttribute("DirectionalMovementDisabled", nil)
		rig:SetAttribute("MoveAnimationOverwrite", nil)
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			local ids = {}
			for name, id in actor.Config.Animations do
				if name:match("^Grab") and typeof(id) == "string" then ids[id] = true end
			end
			for _, track in animator:GetPlayingAnimationTracks() do
				if track.Animation and ids[track.Animation.AnimationId] then track:Stop(0) end
			end
		end
		if actor.Destroyed or hum.Health <= 0 or not rig:IsDescendantOf(workspace) then return end
		local shiftLock = require(ReplicatedStorage.Systems.Player.Game.SmoothShiftLock)
		hum.AutoRotate = not shiftLock:IsEnabled()
		actor.Moving = nil
		if actor.AnimationType == false or rig:GetAttribute("Ragdolling") then return end
		local prefix = actor.AnimationType or (hum.Health - (hum:GetAttribute("FakeDamage") or 0) <= hum.MaxHealth / 2 and "Injured" or "")
		local root = rig.PrimaryPart
		local moving = root and Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude > 0.5
		local name = moving and (Sprinting.IsSprinting and "Run" or "Walk") or "Idle"
		local track = actor.Animations and actor.Animations[prefix .. name]
		if track and not track.IsPlaying then track:Play(0.1) end
	end;

	function u77.lcl_SetGrabSprintDisabled(_, actor, disabled)
		actor.Cache = actor.Cache or {}
		if disabled then
			actor.Cache.AzureGrabResumeSprint = actor.Cache.AzureGrabResumeSprint or Sprinting.IsSprinting
		end
		Network:FireConnection("DisableSprinting", "AzureGrab", disabled)
		if disabled then

			if Sprinting.__speedMultiplier then
				TweenService:Create(Sprinting.__speedMultiplier, TweenInfo.new(0), {Value = 1}):Play()
			end
			if Sprinting.__FOVMultiplier then
				TweenService:Create(Sprinting.__FOVMultiplier, TweenInfo.new(0.1), {Value = 1}):Play()
			end
		end
		if not disabled then
			local resumeMobile = actor.Cache.AzureGrabResumeSprint
			actor.Cache.AzureGrabResumeSprint = nil
			if Sprinting.CanSprint and Sprinting.BindsEnabled then
				if Device:GetPlayerDevice() == "Mobile" then
					if resumeMobile and not Sprinting.IsSprinting and Sprinting.__sprintHandler then
						Sprinting.__sprintHandler("Sprinting", Enum.UserInputState.Begin)
					end
				else
					Sprinting:SyncHeldKey()
				end
			end
		end
	end;

	function u77.lcl_SetGrabAbilityLocks(p299, p300, u301, lockSlash)

		task.defer(function()

			for _, v in ipairs({ "Sow", "Blossom", "Unravel" }) do
				Util:ToggleLockForAbilityIcon(v, "AzureGrab", u301);
			end;
			Util:ToggleLockForAbilityIcon("Slash", "AzureGrab", u301 and lockSlash == true);
		end);
	end;

	function u77.lcl_SetGrabStaminaRegenReduction(p302, p303, p304)

		if p304 then
			if p303.Cache.AzureGrabStaminaGain == nil then
				p303.Cache.AzureGrabStaminaGain = Sprinting.StaminaGain or 20;
			end;

			Sprinting.StaminaGain = p303.Cache.AzureGrabStaminaGain * 0.25;
		elseif p303.Cache.AzureGrabStaminaGain ~= nil then
			Sprinting.StaminaGain = p303.Cache.AzureGrabStaminaGain;
			p303.Cache.AzureGrabStaminaGain = nil;
		end;

		if not p304 then
			p303.Cache.AzureGrabConnected = nil;
		end;
	end;

	function u77.lcl_RegisterSeeker(p305, p306, p307)

		p306.State.ActiveSeekers = p306.State.ActiveSeekers or {};
		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = true;
		Part.CanTouch = true;
		Part.Transparency = u3 and 0.9 or 1;
		Part.Size = Vector3.new(8, 8, 8);
		Part.Anchored = true;
		Part.Name = "SeekerHoverHitbox";
		Part.Parent = workspace.Map.Ingame;
		Part.Shape = Enum.PartType.Ball;
		Part.CFrame = p307.CFrame;
		Part:SetAttribute("UUID", p307.UUID);
		p306.State.ActiveSeekers[p307.UUID] = {
			Selectable = false,
			HoverHitbox = Part
		};
	end;

	function u77.lcl_UnregisterSeeker(p308, p309, p310)
		p309.State.ActiveSeekers = p309.State.ActiveSeekers or {};
		local v311 = p309.State.ActiveSeekers[p310.UUID];

		if v311 then
			v311.HoverHitbox:Destroy();
			table.clear(v311);
			p309.State.ActiveSeekers[p310.UUID] = nil;
		end;
	end;

	function u77.lcl_CreateGolemStatueHighlight(p312, p313, p314)
		local Highlight = Instance.new("Highlight");
		Highlight.FillTransparency = 0.9;
		Highlight.OutlineTransparency = 0.7;
		Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
		Highlight.FillColor = Color3.new(0.341176, 0.12549, 0.384314);
		Highlight.Parent = p314;

		return Highlight;
	end;

	function u77.lcl_ToggleStatueHighlight(p315, p316, p317, p318)
		p317.FillTransparency = p318 and 0.1 or 0.9;
		p317.OutlineTransparency = p318 and 0.1 or 0.7;
		local v319;

		if p318 then
			v319 = Color3.new(0.701961, 0, 1);
		else
			v319 = Color3.new(0.341176, 0.12549, 0.384314);
		end;

		p317.FillColor = v319;
	end;

	function u77.lcl_CreateGolem(p320, p321, p322)

		if not p321.State.Golems then
			return;
		end;

		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = true;
		Part.CanTouch = true;
		Part.Transparency = u3 and 0.9 or 1;
		Part.Size = Vector3.new(8, 8, 8);
		Part.Anchored = true;
		Part.Name = "GolemHoverHitbox";
		Part.Parent = workspace.Map.Ingame;
		Part.Shape = Enum.PartType.Ball;
		Part.CFrame = p322.CFrame;
		Part:SetAttribute("UUID", p322.UUID);
		p321.State.Golems[p322.UUID] = {
			Selectable = false,
			HoverHitbox = Part,
			Lifetime = p322.Lifetime,
			RemainingLifetime = p322.RemainingLifetime or p322.Lifetime
		};
		updateGolemLifetimeBar(p321);
		AnimationSupport.Track(p321, "GolemSpawn"):Play();
		Util:ApplyCameraShake(0.25, 4.8);
		p321.Behavior:EnableStomping(p321);
		local MassInfectionShockwaveVignette = p321.Config.Instances.MassInfectionShockwaveVignette;
		local u323;

		if MassInfectionShockwaveVignette then
			u323 = MassInfectionShockwaveVignette:Clone();
		else
			u323 = MassInfectionShockwaveVignette;
		end;

		u323.Name = "AZURELONGSHINE";
		u323.Parent = p321.Player.PlayerGui;
		local u324 = u323:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u324.ImageTransparency = 1;
			TweenService:Create(u324, TweenInfo.new(4.8, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(4.8, function()

				TweenService:Create(u324, TweenInfo.new(1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(5.8, function()

				u323:Destroy();
			end);
		end;
	end;

	function u77.lcl_UpdateGolemLifetime(p325, p326, p327, p328)

		local v329 = p326.State.Golems and p326.State.Golems[p327];

		if not v329 then
			return;
		end;

		v329.RemainingLifetime = p328;

		if p327 == p326.State.ControllingGolem then
			v329.LifetimeStartedAt = os.clock();
		else
			v329.LifetimeStartedAt = nil;
		end;

		updateGolemLifetimeBar(p326);
	end;

	function u77.lcl_DestroyGolem(p330, p331, p332)

		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p331, false);
		local v333 = p331.State.Golems[p332];

		if not v333 then
			return;
		end;

		if v333.HoverHitbox then
			v333.HoverHitbox:Destroy();
		end;

		if v333.Highlight then
			v333.Highlight:Destroy();
			v333.Highlight = nil;
		end;

		p331.State.Golems[p332] = nil;
		table.clear(v333);

		if not next(p331.State.Golems) then
			p331.Behavior.Abilities.Unravel.ChargeDuration = nil;
			p331.Behavior.Abilities.Unravel.CurrentRecharge = nil;
			p331.Behavior.Abilities.Unravel.RechargeInverted = nil;
			p331.Behavior.Abilities.Unravel.RechargePaused = nil;
		end;

		local MassInfectionShockwaveVignette = p331.Config.Instances.MassInfectionShockwaveVignette;
		local u334;

		if MassInfectionShockwaveVignette then
			u334 = MassInfectionShockwaveVignette:Clone();
		else
			u334 = MassInfectionShockwaveVignette;
		end;

		u334.Name = "AZUREQUICKSHINE";
		u334.Parent = p331.Player.PlayerGui;
		local u335 = u334:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u335.ImageTransparency = 1;
			TweenService:Create(u335, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u335, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u334:Destroy();
			end);
		end;
	end;

	function u77.lcl_ControlGolem(p336, u337, p338, p339, p340, p341, p342)

		local v343 = u337.State.Golems[p338];

		if not v343 then
			return;
		end;

		v343.RemainingLifetime = p340 or v343.RemainingLifetime;
		local v344;

		if p341 == false then
			v344 = nil;
		else
			v344 = os.clock();
		end;

		v343.LifetimeStartedAt = v344;
		v343.Statue = nil;

		if v343.Highlight then
			v343.Highlight:Destroy();
			v343.Highlight = nil;
		end;

		if p339 then
			Util:ToggleLockForAbilityIcon("Unravel", "PowerGolem", true);
		else
			u337.Behavior.Abilities.Unravel.Name = "Burrowing";
			u337.Behavior.Abilities.Unravel.Icon = "rbxassetid://118807424032527";
		end;

		u337.Behavior.Abilities.Slash.Name = "Pummeling";
		u337.Behavior.Abilities.Slash.Icon = "rbxassetid://140315649585204";
		u337.Behavior.Abilities.Sow.Name = "Blooming";
		u337.Behavior.Abilities.Sow.Icon = "rbxassetid://137117538410289";
		u337.Behavior.Abilities.Blossom.Name = "Unearthing";
		u337.Behavior.Abilities.Blossom.Icon = "rbxassetid://93057344813136";
		setAbilityIconVisible(u337, "Grab", false);
		Util:ToggleLockForAbilityIcon("Grab", "Golem", true);
		u337.Cache.CachedStaminaData = {
			Stamina = Sprinting.Stamina,
			MaxStamina = Sprinting.MaxStamina
		};
		u337.Cache.LastStamina = Sprinting.Stamina;
		local Stamina = u337.Config.Golem.Stamina;
		local v345 = v343.LastExited or 0;
		local v346 = (v343.LastStamina or 40) + (os.clock() - v345) * u337.Config.Golem.StaminaGainIdle;
		local v347 = math.clamp(v346, 0, Stamina);
		Sprinting.MaxStamina = Stamina;
		Sprinting.Stamina = v347;

		if p342 == nil then
			TweenService:Create(Util:CreateCameraOffset(u337.Rig, Vector3.new(0, 0, 0), "Golem"), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 4, 0)
			}):Play();
		else
			local u348 = p342.Position + Vector3.new(0, 1.5, 0);
			local u349 = Util:CreateCameraOffset(u337.Rig, Vector3.new(0, 0, 0), "Golem");
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play();
			local u350 = nil;
			u350 = RunService.RenderStepped:Connect(function(p351)

				local Value = NumberValue.Value;
				u349.Value = (u337.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(u348):Lerp(Vector3.new(0, 4, 0), NumberValue.Value);

				if Value >= 1 then
					u350:Disconnect();
				end;
			end);
		end;

		local MassInfectionShockwaveVignette = u337.Config.Instances.MassInfectionShockwaveVignette;
		local u352;

		if MassInfectionShockwaveVignette then
			u352 = MassInfectionShockwaveVignette:Clone();
		else
			u352 = MassInfectionShockwaveVignette;
		end;

		u352.Name = "AZUREQUICKSHINE";
		u352.Parent = u337.Player.PlayerGui;
		local u353 = u352:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u353.ImageTransparency = 1;
			TweenService:Create(u353, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u353, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u352:Destroy();
			end);
		end;

		u337.State.ControllingGolem = p338;
		u337.AnimationType = "Golem";
		updateGolemLifetimeBar(u337);
	end;

	function u77.lcl_ReleaseGolem(p354, u355, p356, p357, p358, p359, p360)

		local v361 = u355.State.Golems[p356];

		if not v361 then
			return;
		end;

		v361.HoverHitbox.CFrame = p358;
		v361.Statue = p357;
		v361.Highlight = __pcallMethod("lcl_CreateGolemStatueHighlight", u355, p357);
		v361.RemainingLifetime = p359 or v361.RemainingLifetime;
		v361.LifetimeStartedAt = nil;
		v361.LastExited = os.clock();
		v361.LastStamina = Sprinting.Stamina;
		u355.Behavior.Abilities.Unravel.Name = "Inflorescence";
		u355.Behavior.Abilities.Unravel.Icon = "rbxassetid://109425766636886";
		u355.Behavior.Abilities.Slash.Name = "Perforating";
		u355.Behavior.Abilities.Slash.Icon = "rbxassetid://123556520269026";
		u355.Behavior.Abilities.Sow.Name = "Seeker Bulb";
		u355.Behavior.Abilities.Sow.Icon = "rbxassetid://109787679155717";
		u355.Behavior.Abilities.Blossom.Name = "Stigmatize";
		u355.Behavior.Abilities.Blossom.Icon = "rbxassetid://117545955019424";
		local v362 = u355.Cache.CachedStaminaData or {};
		local v363 = v362.MaxStamina or u355.Config.MaxStamina;
		local v364 = math.clamp(v362.Stamina or (u355.Cache.LastStamina or v363), 0, v363);
		Sprinting.MaxStamina = v363;
		Sprinting.Stamina = v364;

		if p360 == nil then
			TweenService:Create(Util:CreateCameraOffset(u355.Rig, Vector3.new(0, 4, 0), "Golem", 0.75), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
		else
			local u365 = p360.Position + Vector3.new(0, 1.5, 0);
			local u366 = Util:CreateCameraOffset(u355.Rig, Vector3.new(0, 0, 0), "Golem");
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play();
			local u367 = nil;
			u367 = RunService.RenderStepped:Connect(function(p368)

				local Value = NumberValue.Value;
				u366.Value = (u355.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(u365 + Vector3.new(0, 4, 0)):Lerp(Vector3.new(0, 0, 0), NumberValue.Value);

				if Value >= 1 then
					u367:Disconnect();
				end;
			end);
		end;

		Util:ToggleLockForAbilityIcon("Grab", "Golem", false);
		setAbilityIconVisible(u355, "Grab", true);
		local v369 = u4 and u4:FindFirstChild("PlayerGui");

		if v369 then
			v369 = v369:FindFirstChild("MainUI");
		end;

		if v369 then
			v369 = v369:FindFirstChild("AbilityContainer");
		end;

		if v369 then
			v369 = v369:FindFirstChild("Grab");
		end;

		if v369 then
			u355.Cache.HiddenAbilityIconSizes = u355.Cache.HiddenAbilityIconSizes or {};
			local HiddenAbilityIconSizes = u355.Cache.HiddenAbilityIconSizes;

			if HiddenAbilityIconSizes.Grab then
				v369.Size = HiddenAbilityIconSizes.Grab;
				HiddenAbilityIconSizes.Grab = nil;
			end;

			v369.Visible = true;
		end;

		u355.State.ControllingGolem = nil;
		u355.AnimationType = nil;
		updateGolemLifetimeBar(u355);
		local MassInfectionShockwaveVignette = u355.Config.Instances.MassInfectionShockwaveVignette;
		local u370;

		if MassInfectionShockwaveVignette then
			u370 = MassInfectionShockwaveVignette:Clone();
		else
			u370 = MassInfectionShockwaveVignette;
		end;

		u370.Name = "AZUREQUICKSHINE";
		u370.Parent = u355.Player.PlayerGui;
		local u371 = u370:FindFirstChildOfClass("ImageLabel");

		if MassInfectionShockwaveVignette then
			u371.ImageTransparency = 1;
			TweenService:Create(u371, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play();
			task.delay(0.2, function()

				TweenService:Create(u371, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play();
			end);
			task.delay(1, function()

				u370:Destroy();
			end);
		end;
	end;

	function u77.lcl_OnHomingStopped(p372, p373)
		p373.LookFlag = nil;
		p373.Cache.HomingInstances = nil;
	end;

	function u77.lcl_OnHomingStart(p374, u375)

		local Attachment = Instance.new("Attachment", u375.Rig.PrimaryPart);
		local u376 = u375.Config.Instances.HomingLooker:Clone();
		u376.Attachment0 = Attachment;
		u376.CFrame = u375.Rig.PrimaryPart.CFrame;
		u376.Parent = u375.Rig.PrimaryPart;
		local u377 = Util:CreateFOVMultiplier(u375.Player, 1, "ScopeAzure");
		TweenService:Create(u377, TweenInfo.new(1.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play();
		u375.LookFlag = true;
		local facingToken = {};
		u375.Cache.AzureFacingToken = facingToken;
		u375.Rig:SetAttribute("AzureGrabFacing", true);
		u375.Rig.Humanoid.AutoRotate = false;
		u375.Rig:SetAttribute("DirectionalMovementDisabled", true);
		task.spawn(function()

			local u378 = Util:CreateCameraOffset(u375.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming");
			TweenService:Create(u378, TweenInfo.new(0.3), {
				Value = Vector3.new(2.5, 1, 0)
			}):Play();
			u375.Cache.AzureHoldRenderToken = facingToken;
			RunService:BindToRenderStep("AzureCameraUpdateHoming", Enum.RenderPriority.Camera.Value + 2, function()
				if u375.Cache.AzureFacingToken ~= facingToken then return end;

				local LookVector = workspace.CurrentCamera.CFrame.LookVector;
				local v379 = Vector3.new(LookVector.X, 0, LookVector.Z);

				if v379.Magnitude < 0.001 or v379 ~= v379 then
					return;
				end;

				u376.CFrame = CFrame.new(u375.Rig.PrimaryPart.Position, u375.Rig.PrimaryPart.Position + v379);
			end);

			while u375.LookFlag and u375.Cache.AzureFacingToken == facingToken and u375.Rig:IsDescendantOf(workspace) do
				RunService.Heartbeat:Wait();
			end;

			if u375.Cache.AzureHoldRenderToken == facingToken then
				RunService:UnbindFromRenderStep("AzureCameraUpdateHoming");
				u375.Cache.AzureHoldRenderToken = nil;
			end;
			if u375.Cache.AzureFacingToken ~= facingToken then
				Attachment:Destroy(); u376:Destroy(); u378:Destroy(); u377:Destroy();
				return;
			end;
			u375.Cache.AzureFacingToken = nil;
			TweenService:Create(u378, TweenInfo.new(0.3), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
			TweenService:Create(u377, TweenInfo.new(0.3), {
				Value = 1
			}):Play();
			task.delay(0.3, function()

				u378:Destroy();
				u377:Destroy();
			end);
			RunService:UnbindFromRenderStep("AzureCameraUpdateHoming");
			Attachment:Destroy();
			u376:Destroy();
			u375.Rig:SetAttribute("AzureGrabFacing", nil);
			local humanoid = u375.Rig:FindFirstChildOfClass("Humanoid");
			if humanoid then humanoid.AutoRotate = true end;
			u375.Rig:SetAttribute("DirectionalMovementDisabled", nil);
		end);
	end;

	function u77.lcl_InitHomingUI(p380, p381, p382)

		local v383 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

		for _, descendant in pairs(p382:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				local v384 = {
					ImageTransparency = descendant.ImageTransparency
				};
				descendant.ImageTransparency = 1;
				TweenService:Create(descendant, v383, v384):Play();
			elseif descendant:IsA("TextLabel") then
				local v385 = {
					TextTransparency = descendant.TextTransparency,
					TextStrokeTransparency = descendant.TextStrokeTransparency
				};
				descendant.TextTransparency = 1;
				descendant.TextStrokeTransparency = 1;
				TweenService:Create(descendant, v383, v385):Play();
			end;
		end;
	end;

	function u77.lcl_UpdateHomingUI(p386, p387, p388, p389)
		local v390 = math.clamp(p389, 0, 1);
		local RingFrame = p388.RingFrame;
		local LeftFill = RingFrame.LeftClip.LeftFill;
		local RightFill = RingFrame.RightClip.RightFill;
		local UIGradient = LeftFill.UIGradient;
		local UIGradient2 = RightFill.UIGradient;
		local v391 = v390 * 360;

		if v390 <= 0 then
			LeftFill.Visible = false;
			RightFill.Visible = false;

			return;
		end;

		RightFill.Visible = true;

		if v391 <= 180 then
			LeftFill.Visible = false;
			UIGradient2.Enabled = true;
			UIGradient2.Rotation = v391;

			return;
		end;

		UIGradient2.Enabled = true;
		UIGradient2.Rotation = 180;
		LeftFill.Visible = true;
		UIGradient.Enabled = true;
		UIGradient.Rotation = v391;
	end;

	function u77.lcl_DestroyHomingUI(p392, p393, p394)

		local v395 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In);

		for _, descendant in pairs(p394:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				TweenService:Create(descendant, v395, {
					ImageTransparency = 1
				}):Play();
			elseif descendant:IsA("TextLabel") then
				TweenService:Create(descendant, v395, {
					TextTransparency = 1,
					TextStrokeTransparency = 1
				}):Play();
			end;
		end;

		game.Debris:AddItem(p394, 0.6);
	end;

	function u77.lcl_StartMouseTracking(p396, p397)

		local Attachment = Instance.new("Attachment");
		local Attachment2 = Instance.new("Attachment");
		local v398 = p397.Config.Instances.TrajectoryBeam:Clone();
		local v399 = p397.Config.Instances.TrajectoryTarget:Clone();
		local Grab = resolveAzureGrabConfig(p397);
		local ThrowVelocity = Grab.ThrowVelocity;
		local v400 = workspace.Gravity * Grab.GravityCoefficient;
		local v401 = RaycastParams.new();
		v401.RespectCanCollide = true;
		v401.CollisionGroup = "Killers";
		v401.FilterType = Enum.RaycastFilterType.Exclude;
		v401.FilterDescendantsInstances = workspace.Players:GetDescendants();
		Attachment2.Parent = workspace.Terrain;
		v398.Parent = workspace.Map.Ingame;
		v399.Parent = workspace.Map.Ingame;
		v398.Attachment0 = Attachment;
		v398.Attachment1 = Attachment2;
		local v402 = {};
		local v403 = 0;

		for _, descendant in ipairs(p397.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") then
				table.insert(v402, descendant);
			end;
		end;

		local v404 = 0;

		while p397.State and p397.State.TrackingMousePosition do
			if p397.State.MousePosition then
				local v405 = p397.State.GrabbedRoot or p397.Rig.PrimaryPart;
				if not v405 or not v405.Parent then break end;
				local _, v406, v407, v408, v409 = getTrajectoryPoints(Vector3.new(0, 1, 0) * -v400, (p397.State.MousePosition or Vector3.new(0, 0, 1)).Unit * ThrowVelocity, v405.CFrame.Position, v401);
				local v410 = math.max(0, 0.75 - v404);
				v404 = v404 + math.clamp(v403 * 2, 0, v410);
				Attachment.Parent = v405;
				v398.CurveSize0 = v406;
				v398.CurveSize1 = v407;
				Attachment.CFrame = Attachment.Parent.CFrame:inverse() * v408;
				Attachment2.CFrame = Attachment2.Parent.CFrame:inverse() * v409;
				v399:PivotTo(v409);
				v403 = task.wait();
			else
				task.wait();
			end;
		end;

		spawn(function()
			for _ = 1, 16 do
				task.wait();
			end;
		end);
		Attachment:Destroy();
		Attachment2:Destroy();
		v398:Destroy();
		v399:Destroy();
	end;

	function u77.cl_UpdateFlowers(p411, u412, p413, p414)

		local function createOneFlower(p415)

			local u416 = u412.Config.Instances.InfectionFlower:Clone();
			local v417 = math.random(0, 1);
			local v418 = v417 == 0 and -1 or v417;
			local v419 = p415:FindFirstChild("Torso") or p415:FindFirstChild("UpperTorso");

			if v419 ~= nil then
				local v420 = CFrame.new((math.random() - 0.5) * v419.Size.X, (math.random() - 0.5) * v419.Size.Y, v418 * v419.Size.Z / 2) * CFrame.Angles(v418 == -1 and -1.5707963267948966 or 1.5707963267948966, 0, 0) * CFrame.Angles(0, math.random() * 2 * 3.141592653589793, 0);
				local NumberValue = Instance.new("NumberValue");
				NumberValue.Name = "SizeValue";
				NumberValue:GetPropertyChangedSignal("Value"):Connect(function()

					u416:ScaleTo((math.max(NumberValue.Value, 0.01)));
				end);
				NumberValue.Value = 0.01;
				NumberValue.Parent = u416;
				local Weld = Instance.new("Weld");
				Weld.C0 = v420;
				Weld.Part0 = v419;
				Weld.Part1 = u416.PrimaryPart;
				Weld.Parent = u416.PrimaryPart;

				for _, descendant in pairs(u416:GetDescendants()) do
					if descendant:IsA("BasePart") and descendant ~= u416.PrimaryPart then
						local Weld2 = Instance.new("Weld");
						Weld2.C0 = u416.PrimaryPart.CFrame:ToObjectSpace(descendant.CFrame);
						Weld2.Part0 = u416.PrimaryPart;
						Weld2.Part1 = descendant;
						Weld2.Parent = descendant;
						descendant.Anchored = false;
					end;
				end;

				u416.PrimaryPart.Anchored = false;
				u416.Parent = p415;
				TweenService:Create(NumberValue, TweenInfo.new(0.5), {
					Value = 0.6
				}):Play();

				return {
					Character = p415,
					FlowerModel = u416,
					FlowerSize = NumberValue,
					FlowerWeld = Weld
				};
			end;
		end;

		local function deleteOneFlower(p421)

			local v422 = u412.State.FlowersGenerated[p421];

			if v422 == nil then
				return;
			end;

			local u423 = v422.Flowers[1];

			if u423 == nil then
				return;
			end;

			TweenService:Create(u423.FlowerSize, TweenInfo.new(1), {
				Value = 0
			}):Play();
			task.delay(1, function()

				u423.FlowerModel:Destroy();
			end);
			table.remove(v422.Flowers, 1);
			v422.Count = v422.Count - 1;
		end;

		local function deleteAllFlowers(p424)

			local v425 = u412.State.FlowersGenerated[p424];

			if v425 == nil then
				return;
			end;

			for _ = #v425.Flowers, 1, -1 do
				deleteOneFlower(p424);
			end;
		end;

		local v426 = u412.State.FlowersGenerated[p413];

		if v426 == nil then
			v426 = {
				Count = 0,
				Flowers = {}
			};
			u412.State.FlowersGenerated[p413] = v426;
		end;

		if p414 ~= v426.Count then
			if p414 < v426.Count then
				for _ = #v426.Flowers, p414 + 1, -1 do
					deleteOneFlower(p413);
				end;
			elseif v426.Count < p414 then
				for _ = 1, p414 - v426.Count do
					local v427 = createOneFlower(p413);
					table.insert(v426.Flowers, v427);
					v426.Count = v426.Count + 1;
				end;
			end;
		end;

		if v426.Count == 0 then
			u412.State.FlowersGenerated[p413] = nil;
		end;
	end;

	function u77.lcl_HighlightCharacterInReachForGrab(p428, p429, p430, p431)

		p429.State.HighlightedCharacters = p429.State.HighlightedCharacters or {};

		if p429.State.HighlightedCharacters[p430] then
			return;
		end;

		if p430:GetAttribute("Undetectable") == true then
			return;
		end;

		local Highlight = Instance.new("Highlight");
		Highlight.Name = "AzureReachHighlight";
		Highlight.FillTransparency = 1;
		Highlight.FillColor = Color3.fromRGB(255, 0, 251);
		Highlight.OutlineTransparency = 0.5;
		Highlight.OutlineColor = Color3.fromRGB(255, 0, 251);
		Highlight.DepthMode = Enum.HighlightDepthMode.Occluded;
		Highlight.Parent = p430;
		p429.State.HighlightedCharacters[p430] = Highlight;
		local v432 = TweenService:Create(Highlight, TweenInfo.new(0.2), {
			FillTransparency = 0,
			OutlineTransparency = 0
		});
		v432:Play();
		v432.Completed:Connect(function(p433)

			if p433 == Enum.PlaybackState.Completed then
				TweenService:Create(Highlight, TweenInfo.new(0.4), {
					FillColor = Color3.fromRGB(0, 0, 0)
				}):Play();
				TweenService:Create(Highlight, TweenInfo.new(0.8), {
					FillTransparency = 0.75,
					OutlineTransparency = 0.5
				}):Play();
			end;
		end);
	end;

	function u77.lcl_RemoveHighlightCharacterInReachForGrab(p434, p435, p436, p437)

		p435.State.HighlightedCharacters = p435.State.HighlightedCharacters or {};
		local u438 = p435.State.HighlightedCharacters[p436];

		if u438 == nil then
			return;
		end;

		TweenService:Create(u438, TweenInfo.new(0.4), {
			FillTransparency = 1,
			OutlineTransparency = 1
		}):Play();
		task.delay(0.4, function()

			u438:Destroy();
		end);
		p435.State.HighlightedCharacters[p436] = nil;
	end;

	function u77.lcl_StartGrabAiming(p439, u440)

		local Attachment = Instance.new("Attachment", u440.Rig.PrimaryPart);
		local u441 = u440.Config.Instances.HomingLooker:Clone();
		u441.PrimaryAxisOnly = false;
		u441.Responsiveness = 200;
		u441.Attachment0 = Attachment;
		u441.CFrame = u440.Rig.PrimaryPart.CFrame;
		u441.Parent = u440.Rig.PrimaryPart;
		u440.State.GrabAimingSequence = true;
		local facingToken = {};
		u440.Cache.AzureFacingToken = facingToken;
		u440.Rig:SetAttribute("AzureGrabFacing", true);
		local lastAimSent = -math.huge;
		u440.State.HighlightedCharacters = u440.State.HighlightedCharacters or {};
		local u442 = Util:CreateFOVMultiplier(u440.Player, 1, "AzureScopeGrab");
		TweenService:Create(u442, TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play();
		u440.LookFlag = true;
		u440.Rig.Humanoid.AutoRotate = false;
		task.spawn(function()

			local u443 = Util:CreateCameraOffset(u440.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming");
			TweenService:Create(u443, TweenInfo.new(0.55, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Value = Vector3.new(2.5, 1, 0)
			}):Play();

			for _, child in pairs(workspace.Players.Survivors:GetChildren()) do
				if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
					__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child, true);
				else
					__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child, true);
				end;
			end;
			if workspace:GetAttribute("FriendlyFire") then
				for _, child in pairs(workspace.Players.Killers:GetChildren()) do
					if child == u440.Rig then continue end
					if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
						__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child, true);
					else
						__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child, true);
					end;
				end;
			end

			u440.Cache.AzureAimRenderToken = facingToken;
			RunService:BindToRenderStep("AzureCameraUpdate", Enum.RenderPriority.Camera.Value + 5, function()
				if u440.Cache.AzureFacingToken ~= facingToken then return end;

				if not (u440.Rig and u440.Rig.PrimaryPart) then
					return;
				end;

				local LookVector = workspace.CurrentCamera.CFrame.LookVector;
				if os.clock() - lastAimSent >= 0.05 then
					lastAimSent = os.clock();
					Network:FireServerConnection(`{u440.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", LookVector);
				end;
				local v444 = Vector3.new(LookVector.X, 0, LookVector.Z);

				if v444.Magnitude < 0.001 or v444 ~= v444 then
					return;
				end;



				u441.CFrame = CFrame.lookAt(u440.Rig.PrimaryPart.Position, u440.Rig.PrimaryPart.Position + v444);

				for _, child in pairs(workspace.Players.Survivors:GetChildren()) do
					if (u440.Rig.PrimaryPart.Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
						__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child);
					else
						__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child);
					end;
				end;
				if workspace:GetAttribute("FriendlyFire") then
					for _, child in pairs(workspace.Players.Killers:GetChildren()) do
						if child == u440.Rig then continue end
						if (u440.Rig:GetPivot().Position - child:GetPivot().Position).Magnitude >= u440.Config.Grab.HookRange or child:GetAttribute("Undetectable") then
							__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, child);
						else
							__pcallMethod("lcl_HighlightCharacterInReachForGrab", u440, child);
						end;
					end;
				end
			end);

			while u440.State.GrabAimingSequence == true and u440.Cache.AzureFacingToken == facingToken and u440.Rig:IsDescendantOf(workspace) do
				RunService.Heartbeat:Wait();
			end;

			if u440.Cache.AzureAimRenderToken == facingToken then
				RunService:UnbindFromRenderStep("AzureCameraUpdate");
				u440.Cache.AzureAimRenderToken = nil;
			end;
			if u440.Cache.AzureFacingToken ~= facingToken then
				Attachment:Destroy(); u441:Destroy(); u443:Destroy(); u442:Destroy();
				return;
			end;
			u440.Cache.AzureFacingToken = nil;
			for i, _ in pairs(u440.State.HighlightedCharacters) do
				__pcallMethod("lcl_RemoveHighlightCharacterInReachForGrab", u440, i);
			end;

			TweenService:Create(u443, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 0, 0)
			}):Play();
			TweenService:Create(u442, TweenInfo.new(0.3), {
				Value = 1
			}):Play();
			task.delay(0.5, function()

				u443:Destroy();
				u442:Destroy();
			end);
			RunService:UnbindFromRenderStep("AzureCameraUpdate");
			Attachment:Destroy();
			u441:Destroy();
			u440.Rig:SetAttribute("AzureGrabFacing", nil);
			local humanoid = u440.Rig:FindFirstChildOfClass("Humanoid");
			if humanoid then humanoid.AutoRotate = true end;
		end);
	end;

	function u77.lcl_EndGrabAiming(p445, u446)
		u446.State.GrabAimingSequence = nil;

	end;

	function u77.lcl_StartGrabAimingBeamEffect(p447, u448)
		u448.State.GrabAimingBeam = true;
		local Attachment = Instance.new("Attachment");
		local Attachment2 = Instance.new("Attachment");
		local u449 = u448.Config.Instances.TrajectoryBeam:Clone();
		local v450 = u448.Config.Instances.TargetParticle and u448.Config.Instances.TargetParticle:Clone();
		local u451 = u448.Config.Instances.TrajectoryTarget:Clone();
		local Grab = resolveAzureGrabConfig(u448);
		local u452 = RaycastParams.new();
		u452.RespectCanCollide = true;
		u452.CollisionGroup = "Killers";
		u452.FilterType = Enum.RaycastFilterType.Exclude;
		u452.FilterDescendantsInstances = workspace.Players:GetDescendants();
		Attachment2.Parent = workspace.Terrain;
		u449.Parent = workspace.Map.Ingame;

		if v450 then
			v450.Parent = Attachment2;
		end;

		u451.Parent = workspace.Map.Ingame;
		u449.Attachment0 = Attachment;
		u449.Attachment1 = Attachment2;
		local BillboardGui = Instance.new("BillboardGui");
		BillboardGui.Name = "HomingScopeBillboard";
		BillboardGui.Adornee = u451;
		BillboardGui.Size = UDim2.new(2, 0, 2, 0);
		BillboardGui.StudsOffset = Vector3.new(0, 0.5, 0);
		BillboardGui.AlwaysOnTop = true;
		BillboardGui.LightInfluence = 0;
		BillboardGui.Parent = u451;
		local v453 = u448.Config.Instances.HomingScopeEffect:Clone();
		v453.BackgroundTransparency = 1;
		v453.Size = UDim2.new(1, 0, 1, 0);
		v453.Parent = BillboardGui;
		task.spawn(function()

			while u448.State.GrabAimingBeam ~= nil do
				local v454 = u448.State.GrabbedRoot or u448.Rig.PrimaryPart;



				if not v454 or not v454.Parent then
					break;
				end;

				local Position = v454.CFrame.Position;
				local v455 = workspace.CurrentCamera.CFrame.LookVector * Grab.HookRange;
				local v456 = workspace:Raycast(Position, v455, u452);
				local v457;

				if v456 then
					v457 = v456.Position;
				else
					v457 = Position + v455;
				end;

				local Rotation = CFrame.lookAt(v457, Position).Rotation;
				Attachment.Parent = v454;
				Attachment.CFrame = CFrame.new(0, 0, 0);
				Attachment2.CFrame = CFrame.new(v457) * Rotation;
				u451:PivotTo(CFrame.new(v457) * Rotation);
				task.wait();
			end;

			Attachment:Destroy();
			Attachment2:Destroy();
			u449:Destroy();
			u451:Destroy();
		end);
	end;

	function u77.lcl_EndGrabAimingBeamEffect(p458, u459)
		u459.State.GrabAimingBeam = nil;
	end;

	function u77.lcl_ClearRemoveAllFlowers(p460, p461)

		local FlowersGenerated = p461.State.FlowersGenerated;

		if FlowersGenerated == nil then
			return;
		end;

		for i, _ in pairs(FlowersGenerated) do
			u77:cl_UpdateFlowers(p461, i, 0);
		end;
	end;

	function u77.cl_ListenForCrackRoots(p462, u463, u464)

		local CrackVisualiserOptions = u463.Config.CrackVisualiserOptions;
		local u465 = {};
		local u466 = {};
		local u467 = true;

		for i, v in pairs(u5) do
			if CrackVisualiserOptions[i] == nil then
				CrackVisualiserOptions[i] = v;
			end;
		end;

		local function onChildAdded(p468)

			if u465[p468] then
				return;
			end;

			u465[p468] = true;
			local DivotSize = CrackVisualiserOptions.DivotSize;

			for i = 0, p468.Size.Z, DivotSize / 2 do
				for i2 = -1, 1, 2 do
					local v469 = DivotSize * getRandomScaleVector(CrackVisualiserOptions.DivotSizeDeviance);
					local Part = Instance.new("Part");
					local v470 = p468.Size.X * CrackVisualiserOptions.WidthMultiplier;
					local v471 = v470 * i2 * 0.75 + Random.new():NextNumber(-v470 * CrackVisualiserOptions.WidthDeviance, v470 * CrackVisualiserOptions.WidthDeviance);
					local v472 = CFrame.new(v471, -CrackVisualiserOptions.DivotDepth, -i + p468.Size.Z / 2);
					local AwayRotation = CrackVisualiserOptions.AwayRotation;
					local AwayRotationDeviance = CrackVisualiserOptions.AwayRotationDeviance;
					local fromAxisAngle = CFrame.fromAxisAngle;
					local v473 = p468.CFrame.RightVector * i2;
					local v474 = Random.new():NextNumber(AwayRotation - AwayRotationDeviance, AwayRotation + AwayRotationDeviance);
					local v475 = fromAxisAngle(v473, (math.rad(v474))) * getRandomRotationCF(CrackVisualiserOptions.RandomRotation);

					if CrackVisualiserOptions.Tweens and CrackVisualiserOptions.TweenConfig then
						Part.CFrame = p468.CFrame * v472 * getRandomRotationCF(360) - p468.CFrame.YVector * 3;
						TweenService:Create(Part, CrackVisualiserOptions.TweenConfig, {
							Size = v469,
							CFrame = p468.CFrame * v472 * v475
						}):Play();
					else
						Part.CFrame = p468.CFrame * v472 * v475;
						Part.Size = v469;
					end;

					Part.CanCollide = false;
					Part.CanQuery = false;
					Part.CanTouch = false;
					Part.Material = p468.Material;
					Part.Color = p468.Color;
					Part.Anchored = true;
					Part.Parent = workspace.Map;
					table.insert(u466, Part);

					if CrackVisualiserOptions.TimeInterval > 0 then
						task.wait(CrackVisualiserOptions.TimeInterval);
					end;

					if not u464.Parent then
						break;
					end;
				end;
			end;
		end;

		u464.ChildAdded:Connect(onChildAdded);

		for _, child in u464:GetChildren() do
			onChildAdded(child);
		end;

		task.spawn(function()

			local v476 = tostring(u464) .. "SpeedMultiplier";

			while true do
				while true do
					if not u467 then
						return;
					end;

					local Character = u4.Character;

					if (tostring(Character.Parent) ~= "Survivors" and not workspace:GetAttribute("FriendlyFire")) or not Util:IsAlive(Character) then
						break;
					end;

					local SpeedMultipliers = Character:FindFirstChild("SpeedMultipliers");

					if SpeedMultipliers then
						local v477 = OverlapParams.new();
						v477.FilterType = Enum.RaycastFilterType.Include;
						v477.FilterDescendantsInstances = { Character.PrimaryPart };
						local v478 = false;

						for i, _ in pairs(u465) do
							if #workspace:GetPartsInPart(i, v477) > 0 then
								v478 = true;
								break;
							end;
						end;

						if v478 then
							if not SpeedMultipliers:FindFirstChild(v476) then
								Util:CreateSpeedMultiplier(Character, u463.Config.GolemFissure.VictimSpeedMult, v476);
							end;
						elseif SpeedMultipliers:FindFirstChild(v476) then
							SpeedMultipliers:FindFirstChild(v476):Destroy();
						end;

						task.wait(0.016666666666666666);

						if not u467 and SpeedMultipliers:FindFirstChild(v476) then
							SpeedMultipliers:FindFirstChild(v476):Destroy();
						end;
					else
						task.wait();
					end;
				end;

				task.wait();
			end;
		end);
		u464.AncestryChanged:Connect(function()

			u467 = nil;

			for _, v in ipairs(u466) do
				if CrackVisualiserOptions.Tweens and CrackVisualiserOptions.TweenConfig then
					TweenService:Create(v, CrackVisualiserOptions.TweenConfig, {
						Size = Vector3.new(0, 0, 0)
					}):Play();
					Debris:AddItem(v, 3);
				else
					v:Destroy();
				end;
			end;
		end);
	end;

	function u77.cl_OnHomingStart(p479, p480)

		if p480.Player == u4 then
			return;
		end;

		__playSound(p480, "GrabWarning", {
			RollOffMaxDistance = 100
		});
		local v481 = p480.Config.Instances.EyeGlintVFX:Clone();
		v481.Parent = p480.Rig.Head;
		v481.VFX:Emit(6);
		game.Debris:AddItem(v481, 2);
		local v482 = p480.Config.Instances.HomingSpotlightOthers:Clone();
		local v483 = {
			Angle = v482.Angle,
			Range = v482.Range,
			Color = v482.Color,
			Brightness = v482.Brightness
		};
		v482.Color = Color3.new(1, 1, 1);
		v482.Range = 0;
		v482.Angle = 0;
		v482.Brightness = 1;
		v482.Parent = p480.Rig.PrimaryPart;
		TweenService:Create(v482, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), v483):Play();
		p480.Cache = p480.Cache or {};
		p480.Cache.HomeInstances = {
			SpotLight = v482
		};
	end;

	function u77.cl_OnHomingStopped(p484, p485)

		if p485.Player == u4 then
			return;
		end;

		local v486 = p485.Cache and p485.Cache.HomeInstances and p485.Cache.HomeInstances.SpotLight;

		if not v486 then
			return;
		end;

		TweenService:Create(v486, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Angle = 0,
			Brightness = 0,
			Range = 0
		}):Play();
		game.Debris:AddItem(v486, 0.9);
		table.clear(p485.Cache.HomeInstances);
		p485.Cache.HomeInstances = nil;
	end;

	function u77.cl_UpdateTentacleTrackingPart(p487, u488, u489)

		u488.State.GrabbedRoot = u489;
		local PreAnimation = RunService.PreAnimation;

		if u488.UpdateTentacleConnection then
			u488.UpdateTentacleConnection:Disconnect();
			u488.UpdateTentacleConnection = nil;
		end;

		if u488.BezierBoneTracker then
			u488.BezierBoneTracker:Destroy();
			u488.BezierBoneTracker = nil;
		end;

		local v490 = __pcallMethod("getTentacles", u488);

		if not v490 and u3 then
			warn("[Azure]: This Azure has no tentacles!");
		end;

		local v491 = __pcallMethod("getGrabbingTentacle", u488, v490);

		if v491 then
			local v492 = v491;

			while v491 do
				if v491:IsA("Bone") then
					v491.Transform = CFrame.identity;
				end;

				v491 = v491:FindFirstChildOfClass("Bone");
			end;

			v491 = v492;
		end;

		if not (u489 and v491) then
			if u3 then
				warn("[Azure]: Failed to get grabbing tentacle!");
			end;

			return;
		end;

		local Torso = u488.Rig:FindFirstChild("Torso");

		if not Torso then
			if u3 then
				warn("[Azure]: Failed to find Torso for tentacle tracking!");
			end;

			return;
		end;

		local CFrame2 = Torso.CFrame;
		local u493 = os.clock();
		local v494 = {};

		repeat
			table.insert(v494, v491);
			v491 = v491:FindFirstChildOfClass("Bone");
		until not v491;

		local u495 = Torso.Position - CFrame2.LookVector * 0.8 + CFrame2.UpVector * 0.4;
		local u496 = Torso.Position + CFrame2.RightVector * 1 * 7 + CFrame2.UpVector * 7 - CFrame2.LookVector * 4;
		local Position = u489.Position;
		u488.BezierBoneTracker = Util:BezierBoneTracking(v490, v494, u495, u496, Position, 1, 1);
		u488.UpdateTentacleConnection = PreAnimation:Connect(function(p497)

			if not u488.BezierBoneTracker then
				return;
			end;

			local CFrame3 = Torso.CFrame;
			u495 = Torso.Position - CFrame3.LookVector * 0.8 + CFrame3.UpVector * 0.4;
			u496 = Torso.Position + CFrame3.RightVector * 1 * 7 + CFrame3.UpVector * 7 - CFrame3.LookVector * 4;
			Position = u489.CFrame.Position;
			u488.BezierBoneTracker.StartPoint = u495;
			u488.BezierBoneTracker.ControlPoint = u496;
			u488.BezierBoneTracker.EndPoint = Position;
			local BezierBoneTracker = u488.BezierBoneTracker;
			local v498 = (os.clock() - u493) / 0.1;
			BezierBoneTracker.Time = math.clamp(v498, 0.1, 1);
		end);
		u488.Maid:Add(u488.UpdateTentacleConnection);
		u488.Maid:Add(u488.BezierBoneTracker);
	end;

	function u77.cl_OnThrown(p499, u500, u501)

		local PrimaryPart = u501.PrimaryPart;

		if not PrimaryPart then
			return;
		end;

		local u502 = u500.Config.Instances.ThrowWindVFX:Clone();
		u502.Parent = workspace.Terrain;
		u500.Cache = u500.Cache or {};
		u500.Cache.TrailVFXInstances = u500.Cache.TrailVFXInstances or {};
		u500.Cache.TrailVFXInstances[u501] = u502;
		u500.Maid:Add(u502);
		task.spawn(function()

			while u502.Parent and Util:IsAlive(u501) do
				local AssemblyLinearVelocity = PrimaryPart.AssemblyLinearVelocity;
				u502.WorldCFrame = CFrame.new(PrimaryPart.Position, PrimaryPart.Position - (AssemblyLinearVelocity.Magnitude <= 0.01 and Vector3.new(0, 1, 0) or AssemblyLinearVelocity));
				task.wait();
			end;

			if u500.Cache.TrailVFXInstances[u501] then
				local v503 = u500.Cache.TrailVFXInstances[u501];
				u500.Cache.TrailVFXInstances[u501] = nil;
				v503:Destroy();
			end;
		end);
	end;

	function u77.cl_OnThrowEnded(p504, p505, p506)
		if p505.Cache and (p505.Cache.TrailVFXInstances and p505.Cache.TrailVFXInstances[p506]) then
			local v507 = p505.Cache.TrailVFXInstances[p506];
			p505.Cache.TrailVFXInstances[p506] = nil;
			v507:Destroy();
		end;
	end;

	function u77.cl_CreateConstruct(p508, p509, p510)

		local _ = p509.Player == u4;
		local Type = p510.Type;

		if p510.UUID and clientDrawnConstructs[p510.UUID] then
			return;
		end;
		p510.Owner = p509.Player;
		local v511 = p509.Config.ClientConstructBehavior[Type];

		if not v511 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		local v512 = p509.Config.ConstructConfigs and p509.Config.ConstructConfigs[Type];

		if not v512 then
			warn((`[{script:GetFullName()}]: No server construct data for type: {Type}`));
		end;

		p510.Model = p509.Config.Instances[`{Type}Model`];

		for i, v in pairs(p509.Config.ClientConstructConfigs[Type]) do
			p510[i] = v;
		end;

		p510.Meta = v512 or {};
		v511.Create(p510);
		if p510.UUID then
			clientDrawnConstructs[p510.UUID] = true;

			local root = p510.Root;
			if typeof(root) == "Instance" then
				local uuid, constructType = p510.UUID, p510.Type;
				root.AncestryChanged:Connect(function(_, parent)
					if not parent and clientDrawnConstructs[uuid] then
						__pcallMethod("cl_DestroyConstruct", p509, { UUID = uuid, Type = constructType });
					end;
				end);
			end;
		end;

		if p509.Player == u4 and (p510.Type == "GroundBulb" or p510.Type == "Vine") then
			p509.State.ConstructCounts = p509.State.ConstructCounts or {};
			p509.State.ConstructCounts[p510.Type] = (p509.State.ConstructCounts[p510.Type] or 0) + 1;
			updateConstructCounters(p509);
		end;

		if p510.Type == "Seeker" and p509.Player == u4 then
			v511.CreateLocalUI(p510.UUID);
			__pcallMethod("lcl_RegisterSeeker", p509, p510);
		end;
	end;

	function u77.cl_ConstructEvent(p513, p514, p515, p516, ...)

		local Type = p515.Type;
		local v517 = p514.Config.ClientConstructBehavior[Type];

		if not v517 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		local v518 = v517[p516];

		if v518 then
			v518(p515.UUID, ...);
		else
			warn((`[{script:GetFullName()}]: No client construct event for {p516}`));
		end;

		local v519 = p514.Player == u4 and (p515.Type == "Seeker" and (p516 == "OnDetectedChanged" and p514.State.ActiveSeekers[p515.UUID]));

		if v519 then
			v519.Selectable = table.pack(...)[1] > 0;
		end;
	end;

	function u77.cl_DestroyConstruct(p520, p521, p522)

		local Type = p522.Type;
		local v523 = p521.Config.ClientConstructBehavior[Type];

		if not v523 then
			warn((`[{script:GetFullName()}]: No client construct data for type: {Type}`));

			return;
		end;

		v523.Destroy(p522.UUID);
		if p522.UUID then
			clientDrawnConstructs[p522.UUID] = nil;
		end;

		if p521.Player == u4 and (p522.Type == "GroundBulb" or p522.Type == "Vine") then
			p521.State.ConstructCounts = p521.State.ConstructCounts or {};
			p521.State.ConstructCounts[p522.Type] = math.max((p521.State.ConstructCounts[p522.Type] or 1) - 1, 0);
			updateConstructCounters(p521);
		end;

		if p522.Type == "Seeker" and p521.Player == u4 then
			__pcallMethod("lcl_UnregisterSeeker", p521, p522);
		end;
	end;

	function u77.cl_OnGroundExplode(p524, p525, p526, p527, p528)

		local v529 = p528 or 1;
		local SavedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel;
		local v530;

		if SavedQualityLevel == Enum.SavedQualitySetting.Automatic then
			v530 = 2;
		else
			local v531 = tonumber((3 + SavedQualityLevel.Value) / 13);
			v530 = math.floor(v531);
		end;

		for _ = 1, math.random(1, (math.floor((v530 or 0) / 2) + 1) * v529) do
			local Part = Instance.new("Part");
			local v532 = 2 + Random.new():NextNumber() * 1;
			local v533 = 1.5 + Random.new():NextNumber() * 1.5;
			local v534 = 2 + Random.new():NextNumber() * 1;
			Part.Size = Vector3.new(v532, v533, v534) * (v529 / 2 + 0.5);
			Part.CanCollide = false;
			Part.CanQuery = false;
			Part.CanTouch = false;
			Part.Color = p527.Color;
			Part.Material = p527.Material;
			Part.Transparency = p527.Transparency + 0.1;
			Part.CFrame = CFrame.new(p526);
			local v535 = math.random(-45, 45);
			local v536 = math.random(25, 75);
			Part.AssemblyLinearVelocity = Vector3.new(v535, v536, math.random(-45, 45)) * v529;
			local v537 = math.random(-45, 45);
			local v538 = math.random(-45, 45);
			Part.AssemblyAngularVelocity = Vector3.new(v537, v538, math.random(-45, 45)) * v529;
			Part.Parent = workspace;
			delay(1, function()

				TweenService:Create(Part, TweenInfo.new(0.5), {
					Transparency = 1
				}):Play();
			end);
			game:GetService("Debris"):AddItem(Part, 2);
		end;
	end;

	function u77.cl_StartRoots(p539, p540)
		p540.State.RootsFromGolem = {};
	end;

	function u77.cl_GREP(p541, p542, p543, p544, p545)

		local Part = Instance.new("Part");
		Part.CanCollide = false;
		Part.CanQuery = false;
		Part.CanTouch = false;
		Part.AudioCanCollide = false;
		Part.Anchored = true;
		Part.Transparency = 1;
		Part.Size = p544;
		Part.CFrame = p543;
		local v546 = p542.Config.Instances.RootImages:GetChildren();
		local v547 = v546[math.random(1, #v546)]:Clone();
		v547.Transparency = 1;
		v547.Parent = Part;
		Part.Parent = workspace;
		TweenService:Create(v547, TweenInfo.new(0.3), {
			Transparency = 0
		}):Play();
		table.insert(p542.State.RootsFromGolem, p545 == true and 1 or #p542.State.RootsFromGolem + 1, Part);
	end;

	function u77.cl_HideAllRoots(p548, u549)

		task.spawn(function()

			local v550 = table.clone(u549.State.RootsFromGolem);
			u549.State.RootsFromGolem = nil;

			for i = #v550, 1, -1 do
				local v551 = v550[i];
				local v552 = v551 and v551:FindFirstChildOfClass("Decal");

				if v552 then
					TweenService:Create(v552, TweenInfo.new(0.3), {
						Transparency = 1
					}):Play();
				end;

				task.wait(0.016666666666666666);
				Debris:AddItem(v551, 1);
			end;
		end);
	end;

	function u77.cl_AnimateAzureStatue(p553, p554, u555, p556)

		local v557 = p556 == false and 1 or 0;
		local NumberValue = Instance.new("NumberValue");
		NumberValue.Value = p556 == false and 0 or 1;
		NumberValue:GetPropertyChangedSignal("Value"):Connect(function()

			u555:ScaleTo((math.max(NumberValue.Value, 0.01)));
		end);

		if p556 == true then
			TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = v557
			}):Play();

			return;
		end;

		TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Value = v557
		}):Play();
	end;

	function u77.EnableStomping(p558, p559)

		assert(p558, "must pass killerInfo as argument");
		local LocalPlayer = Players.LocalPlayer;

		if LocalPlayer ~= p559.Player then
			return;
		end;

		for i, v in pairs(p559.Animations) do
			if i:find("GolemWalk") then
				v.KeyframeReached:Connect(function(p560)

					if p560 == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.1, 0.2);
					end;
				end);
			elseif i:find("GolemRun") then
				v.KeyframeReached:Connect(function(p561)

					if p561 == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.2, 0.15);
					end;
				end);
			end;
		end;
	end;
end;

u77.Abilities = {
	Slash = {
		LayoutOrder = 1,
		Name = "Perforating",
		Icon = "rbxassetid://123556520269026",
		KeybindType = "MainAbility",
		Cooldown = 1.8,

		Callback = function(u562, p563)

			local Slash = u562.Config.Slash;
			("%*AzureCancel"):format(u562.Player.Name);

			if not RunService:IsServer() then
				if RunService:IsClient() then
					local v564 = p563 == nil and {
						IsGolem = false,
						IgnoreHit = false
					} or p563;

					if v564.IgnoreHit == true then
						return;
					end;

					if v564.IsGolem then
						AnimationSupport.Track(u562, "GolemSlash"):Play(nil, 0.8, nil);

						return;
					end;

					AnimationSupport.Track(u562, "Slash"):Play(0.2);
				end;

				return;
			end;

			if u562.State.GrabReadyToFire then
				u562.State.GrabFireRequested = true;

				return {
					IsGolem = false,
					IgnoreHit = true
				};
			end;

			if u562.State.GrabbingFlag == true then
				if u562.State.ThrowRequest == false then
					u562.State.ThrowRequest = true;
				end;

				return {
					IsGolem = false,
					IgnoreHit = true
				};
			end;

			if u562.State.ControllingGolem then
				if u562.State.GolemSpawnLocked then
					return nil;
				end;

				u562.AbilitiesDisabled = true;
				u562.State.ControllingGolem.Cooldowns.Slash = os.clock();
				local Empowered = u562.State.ControllingGolem.Empowered;
				local u565;

				if u562.State.ControllingGolem.Empowered then
					u565 = u562.Config.SmashPower;
				else
					u565 = u562.Config.Smash;
				end;

				local v566 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				});
				v566.Parent = u562.Rig.PrimaryPart;
				Sounds:Play(u562.Config.Sounds[Empowered and "SmashPowerWindup" or "SmashPower"], v566);
				u562:SetCooldownOf("Slash", u565.Cooldown or 2);
				task.delay(u565.Windup + u565.Linger + 0.25, function()

					u562.AbilitiesDisabled = false;
				end);
				spawn(function()

					local GolemTimeFlag = u562.Cache.GolemTimeFlag;

					if cWait(u565.Windup, function()

						return u562.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						u562.AbilitiesDisabled = false;

						return;
					end;

					local v567 = u562;
					local v568 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v568.Parent = v567.Rig.PrimaryPart;
					Sounds:Play(v567.Config.Sounds[Empowered and "SmashPower" or "Smash"], v568);
					Hitboxes:CreateMainAbilityHitbox(u562.Player, {
						Size = Vector3.new(8, 4, 10),
						Knockback = 2,
						HitMultiple = true,
						ExecuteOnKill = false,
						CFrameOffset = CFrame.new(0, 0, -3.5),

						Damage = function(p569)

							local v570 = Statuses:PlayerHasStatus(p569, "Atropa");
							local v571;

							if v570 then
								v571 = (v570.Level or 1) * u565.DamagePerAtropa;
								v570.Data = v570.Data or {};
								v570.Data.IsHit = true;
								Statuses:RemoveStatus(p569, "Atropa");
							else
								v571 = 0;
							end;

							return u565.Damage + v571;
						end,

						Time = u565.Linger,
						DeathProfile = {
							KillEffects = {
								Split = true
							}
						},
						AbilityType = u77.Abilities.Slash.KeybindType,
						Connections = {
							Hit = function(p572, p573)

								Util:CreateSpeedMultiplier(p572, 1.5, "HitSpeedBonus", 1.25);

								if p573 then
									u562:PlayVoiceline("SmashHit", {
										Priority = 2
									});
									local v574 = u562;
									local v575 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									});
									v575.Parent = v574.Rig.PrimaryPart;
									Sounds:Play(v574.Config.Sounds.SmashHit, v575);
								end;

								__pcallMethod("sv_OnMeleeHit", u562, p572);
							end
						}
					});
				end);

				return {
					IsGolem = true,
					IgnoreHit = false
				};
			end;

			u562.AbilitiesDisabled = true;
			local v576 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v576.Parent = u562.Rig.PrimaryPart;
			Sounds:Play(u562.Config.Sounds.SlashWindup, v576);
			spawn(function()

				local u577 = u562;

				if cWait(Slash.Windup, function()

					return (not Util:IsAlive(u577.Rig) or u577.Rig:GetAttribute("Stunned")) and true or false;
				end) then
					u562.AbilitiesDisabled = false;

					return;
				end;

				local v578 = u562;
				local v579 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				});
				v579.Parent = v578.Rig.PrimaryPart;
				Sounds:Play(v578.Config.Sounds.Slash, v579);
				os.clock();
				Hitboxes:CreateMainAbilityHitbox(u562.Player, {
					Size = Vector3.new(4.5, 6, 8.5),
					Knockback = 2,
					HitMultiple = false,
					ExecuteOnKill = true,

					CFrameOffset = function()
						return CFrame.new(0, 0, -2.25);
					end,

					Damage = function(p580)

						local v581 = Statuses:PlayerHasStatus(p580, "Atropa");
						local v582;

						if v581 then
							v582 = (v581.Level or 1) * Slash.DamagePerAtropa;
							v581.Data = v581.Data or {};
							v581.Data.IsHit = true;
							__pcallMethod("sv_IncreaseOblation", u562, (math.ceil(v581.Level or 1)));
							Statuses:RemoveStatus(p580, "Atropa");
						else
							v582 = 0;
						end;

						return Slash.Damage + v582;
					end,

					Time = Slash.Linger,
					AbilityType = u77.Abilities.Slash.KeybindType,
					Connections = {
						Hit = function(p583, p584)

							Util:CreateSpeedMultiplier(p583, 1.5, "HitSpeedBonus", 1.25);

							if p584 then
								u562:PlayVoiceline("StabHit", {
									Priority = 2
								});
								local v585 = u562;
								local v586 = Util:CopyTable({
									Volume = 0.35,
									PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
								});
								v586.Parent = v585.Rig.PrimaryPart;
								Sounds:Play(v585.Config.Sounds.SlashHit, v586);
							end;

							__pcallMethod("sv_OnMeleeHit", u562, p583);
						end
					}
				});
				task.delay(Slash.Endlag, function()

					u562.AbilitiesDisabled = false;
				end);
			end);
		end
	},
	Grab = {
		LayoutOrder = 4,
		Icon = "rbxassetid://115907381502841",
		KeybindType = "AltAbility3",
		Cooldown = 1,
		Name = "Enstrangle",

		Callback = function(u587, p588)

			local Grab = resolveAzureGrabConfig(u587);

			if not u2 then
				return;
			end;

			if u587.State.GrabbingFlag == true then
				if u587.State.ThrowRequest == false then
					u587.State.ThrowRequest = "Cancel";
				end;

				return;
			end;

			if u587.State.GrabWindingUp then
				u587.State.GrabCancelRequested = true;

				return;
			end;

			if u587.State.ControllingGolem then
				return nil;
			end;

			u587.AbilitiesDisabled = false;
			u587.DisabledAbilities = {
				Slash = true,
				Sow = true,
				Blossom = true,
				Unravel = true
			};
			u587.State.GrabWindingUp = true;
			u587.State.GrabCancelRequested = false;
			u587.State.GrabFireRequested = false;
			u587.State.GrabReadyToFire = false;
			u587.State.MousePosition = nil;
			u587.State.LastMouseUpdate = nil;
			u587:PCallLocal("SetGrabSprintDisabled", true);
			u587:PCallLocal("SetGrabStaminaRegenReduction", true);
			u587:PCallLocal("SetGrabAbilityLocks", true, true);

			local function setAzureWindupTransparency(p589)

				for _, descendant in ipairs(u587.Rig:GetDescendants()) do
					if descendant:IsA("BasePart") or descendant:IsA("Decal") then
						if p589 ~= 0 and descendant:GetAttribute("OGWindupTransparency") == nil then
							descendant:SetAttribute("OGWindupTransparency", descendant.Transparency);
						end;

						if p589 == 0 then
							local v590 = descendant:GetAttribute("OGWindupTransparency");

							if v590 ~= nil then
								descendant.Transparency = v590;
								descendant:SetAttribute("OGWindupTransparency", nil);
							end;
						else
							local v591 = descendant:GetAttribute("OGWindupTransparency") or 0;
							descendant.Transparency = math.max(v591, p589);
						end;
					end;
				end;
			end;

			setAzureWindupTransparency(0.5);
			u587:PCallLocal("StartGrabAiming");
			u587:PCallLocal("StartGrabAimingBeamEffect");
			local v592 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v592.Parent = u587.Rig.PrimaryPart;
			Sounds:Play(u587.Config.Sounds.SlashWindup, v592);
			local v593 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabWindup, false, "GrabWindup");
			local u594 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabShootFailed, false, "GrabShootFailed");
			local u595 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabShoot, false, "GrabShoot");
			v593:Play();

			local function grabInterrupted()

				return u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false);
			end;

			local v596 = os.clock();

			while os.clock() - v596 < Grab.Windup and (not u587.State.GrabCancelRequested and (Util:IsAlive(u587.Rig) and not u587.Rig:GetAttribute("Stunned"))) do
				task.wait();
			end;

			if u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false) then
				local GrabCancelRequested = u587.State.GrabCancelRequested;
				u587.AbilitiesDisabled = false;
				u587.DisabledAbilities = {};
				u587.State.GrabWindingUp = false;
				setAzureWindupTransparency(0);
				u587:PCallLocal("EndGrabAiming");
				u587:PCallLocal("EndGrabAimingBeamEffect");
				v593:Stop();
				u595:Stop();
				u594:Stop();

				u587:PCallLocal("SetGrabSprintDisabled", false);
				u587:PCallLocal("SetGrabStaminaRegenReduction", false);
				u587:PCallLocal("SetGrabAbilityLocks", false);
				if GrabCancelRequested then
					u587:SetCooldownOf("Grab", Grab.CooldownCancel or Grab.CooldownMiss);

					return;
				end;

				__pcallMethod("sv_MissGrab", u587);

				return;
			end;

			u587.State.GrabReadyToFire = true;
			u587:PCallLocal("SetGrabAbilityLocks", true, false);
			u587.DisabledAbilities = {
				Sow = true,
				Blossom = true,
				Unravel = true
			};
			local v597 = AnimationSupport.Load(Util, u587.Rig, u587.Config.Animations.GrabWindupIdle, false, "GrabWindupIdle");
			v593:Stop();
			v597.Looped = true;
			v597:Play();

			while not u587.State.GrabFireRequested and (not u587.State.GrabCancelRequested and (Util:IsAlive(u587.Rig) and not u587.Rig:GetAttribute("Stunned"))) do
				local root = u587.Rig.PrimaryPart;
				if not root then break end;
				local velocity = root.AssemblyLinearVelocity;
				local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 0.5;
				v597:AdjustWeight(moving and 0 or 1, 0.1);
				task.wait();
			end;

			v597:Stop();
			u587.State.GrabReadyToFire = false;

			if u587.State.GrabCancelRequested and true or ((not Util:IsAlive(u587.Rig) or u587.Rig:GetAttribute("Stunned")) and true or false) then
				local GrabCancelRequested = u587.State.GrabCancelRequested;
				u587.AbilitiesDisabled = false;
				u587.DisabledAbilities = {};
				u587.State.GrabWindingUp = false;
				setAzureWindupTransparency(0);
				u587:PCallLocal("EndGrabAiming");
				u587:PCallLocal("EndGrabAimingBeamEffect");
				v593:Stop();
				v597:Stop();
				u595:Stop();
				u594:Stop();

				u587:PCallLocal("SetGrabSprintDisabled", false);
				u587:PCallLocal("SetGrabStaminaRegenReduction", false);
				u587:PCallLocal("SetGrabAbilityLocks", false);
				if GrabCancelRequested then
					u587:SetCooldownOf("Grab", Grab.CooldownCancel or Grab.CooldownMiss);

					return;
				end;

				__pcallMethod("sv_MissGrab", u587);

				return;
			end;

			u587.State.GrabWindingUp = false;
			u587.AbilitiesDisabled = true;
			setAzureWindupTransparency(0);
			u587:PCallLocal("EndGrabAiming");
			u587:PCallLocal("EndGrabAimingBeamEffect");
			v593:Stop();
			u595:Play();
			local v598 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			});
			v598.Parent = u587.Rig.PrimaryPart;
			Sounds:Play(u587.Config.Sounds.Slash, v598);
			local v599 = Grab.ProjectileLifetime or Grab.Linger;
			local v600 = Grab.ProjectileHitboxSize or Vector3.new(1.5, 1.5, 4);
			local v601 = Grab.ProjectileStartOffset or 2;
			local v602 = math.max((Grab.ProjectileRange or (Grab.HookRange or 15)) - v601 - v600.Z / 2, 0);
			local v603 = Grab.ProjectileSpeed or v602 / math.max(v599, 0.05);
			local v604 = ReplicatedStorage.Assets.Instances.Nothingburger:Clone();
			local u605 = false;
			local u606 = nil;

			for _, v in ipairs({ v604, table.unpack(v604:GetDescendants()) }) do
				if v:IsA("BasePart") then
					v.Transparency = 1;
					v.CanCollide = false;
					v.CanQuery = false;
					v.CanTouch = false;
				end;
			end;

			local v607 = RaycastParams.new();
			v607.RespectCanCollide = true;
			v607.CollisionGroup = "Killers";
			v607.FilterType = Enum.RaycastFilterType.Exclude;
			v607.FilterDescendantsInstances = { workspace.Players, v604 };
			local aimDirection = u587.State.MousePosition;
			if typeof(aimDirection) ~= "Vector3" or aimDirection.Magnitude < 0.001
				or aimDirection.Magnitude ~= aimDirection.Magnitude or aimDirection.Magnitude == math.huge then
				aimDirection = u587:GetPivot().LookVector;
			end;
			aimDirection = aimDirection.Unit;
			local launchPosition = u587:GetPivot().Position + aimDirection * v601;
			u606 = Projectiles.new({
				Owner = u587.Player,
				Lifetime = v599,
				InitialCFrame = CFrame.lookAt(launchPosition, launchPosition + aimDirection),
				InitialVelocity = aimDirection * v603,
				Model = v604,
				CastParams = v607,
				HitboxConfig = {
					Damage = Grab.HitDamage,
					Knockback = 0,
					HitMultiple = false,
					PredictVelocity = false,
					ExecuteOnKill = false,
					Size = v600,
					Time = v599,
					AbilityType = u77.Abilities.Grab.KeybindType,
					Connections = {
						Hit = function(p608, p609)

							if u605 or p608 == u587.Rig then
								return;
							end;

							u605 = true;

							if p609 then
								u587:PlayVoiceline("StabHit", {
									Priority = 2
								});
								local v610 = u587;
								local v611 = Util:CopyTable({
									Volume = 0.35,
									PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
								});
								v611.Parent = v610.Rig.PrimaryPart;
								Sounds:Play(v610.Config.Sounds.SlashHit, v611);
							end;

							u594:Destroy();
							u595:Stop();
							u606:Destroy();
							__pcallMethod("sv_GrabSurvivor", u587, p608);
						end
					}
				},
				Callbacks = {
					HitOther = function(p612)
						p612:Destroy();
					end,

					Ended = function()

						if u605 then
							return;
						end;

						u605 = true;
						u595:Stop();
						u594:Play();
						__pcallMethod("sv_MissGrab", u587);
						u587.AbilitiesDisabled = false;
					end
				}
			});
			u606:Launch();
		end
	},
	Sow = {
		LayoutOrder = 2,
		Name = "Seeker Bulb",
		Icon = "rbxassetid://109787679155717",
		KeybindType = "AltAbility1",
		Cooldown = 12,

		Callback = function(u613, p614)

			if u2 then
				local Sow = u613.Config.Sow;

				if not u613.State.ControllingGolem then
					u613:PlayVoiceline("Seeker", {
						Priority = 2
					});
					u613.AbilitiesDisabled = true;
					spawn(function()

						Util:CreateSpeedMultiplier(u613.Rig, 0.6, "PlacingBuilding", Sow.Windup + Sow.Endlag - 0.1, true);
						local u615 = u613;
						local v616 = cWait(Sow.Windup, function()

							return (not Util:IsAlive(u615.Rig) or u615.Rig:GetAttribute("Stunned")) and true or false;
						end);
						local v617 = u613;
						local v618 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						});
						v618.Parent = v617.Rig.PrimaryPart;
						Sounds:Play(v617.Config.Sounds.SowWindup, v618);

						if v616 then
							u613.AbilitiesDisabled = false;

							return;
						end;

						__pcallMethod("sv_DecreaseOblation", u613, 0);
						local v619 = u613;
						local v620 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						});
						v620.Parent = v619.Rig.PrimaryPart;
						Sounds:Play(v619.Config.Sounds.Sow, v620);
						local v621 = RaycastParams.new();
						v621.FilterType = Enum.RaycastFilterType.Exclude;
						v621.FilterDescendantsInstances = { workspace.Players };
						v621.CollisionGroup = "Killers";
						v621.RespectCanCollide = true;
						local v622 = u613:GetPivot();
						local Position = v622.Position;
						local LookVector = v622.LookVector;
						local v623 = Vector3.new(LookVector.X, 0, LookVector.Z).Unit * Sow.Range;
						local v624 = workspace:Raycast(Position, v623, v621) or workspace:Raycast(Position + v623, Vector3.new(-0, -20, -0), v621);

						if v624 then
							v622 = CFrame.new(v624.Position, v624.Position + v624.Normal);
						end;

						if __pcallMethod("sv_IsNearPlantSpawn", u613, v622.Position) then
							u613:PCallLocal("DenyBuild", nil, "Move away from spawn to put your traps.");
							u613:SetCooldownOf("Sow", 0);
							u613.AbilitiesDisabled = false;
							return;
						end;

						local v625 = __pcallMethod("sv_GetBlockingConstruct", u613, v622.Position);

						if v625 then
							v625:FireAllClients("DenyBuild");
							u613:PCallLocal("DenyBuild", v625.UUID);
							u613:SetCooldownOf("Sow", 0);
							u613.AbilitiesDisabled = false;
							__pcallMethod("sv_IncreaseOblation", u613, 0);

							return;
						end;

						__cullConstruct(u613, "GroundBulb", (getConstructLimit(u613, "GroundBulb")));
						local v626 = __pcallMethod("sv_CreateConstruct", u613, "GroundBulb", {
							CFrame = v622
						});

						local function createHitVFX(p627)

							local v628 = u613.Config.Instances.BulbHitVFX:Clone();
							v628.Parent = workspace.Terrain;
							v628.CFrame = p627;
							game.Debris:AddItem(v628, 1);
							Util:EmitParticles(v628);
						end;

						v626:AddCallback("OnSurfaceHit", function(p629)

							local v630 = CFrame.new(p629.Position);
							local v631 = u613.Config.Instances.BulbHitVFX:Clone();
							v631.Parent = workspace.Terrain;
							v631.CFrame = v630;
							game.Debris:AddItem(v631, 1);
							Util:EmitParticles(v631);
						end, "VFX");
						v626:AddCallback("OnCharacterHit", function(p632)

							local _ = tostring(p632.Parent) == "Survivors";
							local v633 = p632:GetPivot();
							local v634 = u613.Config.Instances.BulbHitVFX:Clone();
							v634.Parent = workspace.Terrain;
							v634.CFrame = v633;
							game.Debris:AddItem(v634, 1);
							Util:EmitParticles(v634);
						end, "VFX");
						local u635 = u613;
						cWait(Sow.Endlag, function()

							return (not Util:IsAlive(u635.Rig) or u635.Rig:GetAttribute("Stunned")) and true or false;
						end);
						u613.AbilitiesDisabled = false;
					end);

					return "Plant";
				end;

				if u613.State.GolemSpawnLocked then
					return "Cancel";
				end;

				u613.AbilitiesDisabled = true;
				local GolemTimeFlag = u613.Cache.GolemTimeFlag;
				local GolemShockwave = u613.Config.GolemShockwave;
				u613.State.ControllingGolem.Cooldowns.Sow = os.clock();
				u613:SetCooldownOf("Sow", GolemShockwave.Cooldown);
				spawn(function()

					u613:PlayVoiceline("ShockwaveGolem", {
						Priority = 2
					});
					local v636 = u613;
					local v637 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v637.Parent = v636.Rig.PrimaryPart;
					Sounds:Play(v636.Config.Sounds.ShockwaveWindup, v637);
					local v638 = Util:CreateSpeedMultiplier(u613.Player, GolemShockwave.Lunge, "GolemShockwaveLunge");
					TweenService:Create(v638, TweenInfo.new(GolemShockwave.Windup, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Value = 0.1
					}):Play();

					if cWait(GolemShockwave.Windup, function()

						return u613.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						TweenService:Create(v638, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
							Value = 1
						}):Play();
						Debris:AddItem(v638, 0.2);
						u613.AbilitiesDisabled = false;

						return;
					end;

					TweenService:Create(v638, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						Value = 1
					}):Play();
					Debris:AddItem(v638, 1);
					Hitboxes:CreateHitbox(u613.Player, {
						Time = 0.05,
						Knockback = false,
						HitMultiple = true,
						ExecuteOnKill = false,
						Size = Vector3.new(1, 1, 1) * GolemShockwave.Radius * 2,
						Shape = Enum.PartType.Ball,

						Damage = function(p639)

							local v640 = Util:GetActor(p639);
							local v641;

							if v640 and v640.GetPivot then
								v641 = v640:GetPivot();
							else
								v641 = p639:GetPivot();
							end;

							local v642 = 1 - (u613:GetPivot().Position - v641.Position).Magnitude / GolemShockwave.Radius;
							local v643 = TweenService:GetValue(math.clamp(v642, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out);

							return GolemShockwave.Damage * v643;
						end,

						CFrameOffset = CFrame.new(0, -2, 0),
						DeathProfile = {
							KillEffects = {
								Flatten = true
							}
						},
						Connections = {
							Hit = function(p644)

								local v645 = Util:GetActor(p644);
								local v646;

								if v645 and v645.GetPivot then
									v646 = v645:GetPivot();
								else
									v646 = p644:GetPivot();
								end;

								local Unit = (v646.Position - u613:GetPivot().Position).Unit;
								local v647 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6, 0)) * GolemShockwave.KnockbackPower;

								if tostring(p644.Parent) == "Survivors" then
									Actors:IncrementActorStats(u613.Player, {
										Action = "Hit Survivor with Shockwave",
										RewardType = "EasyKillerAction"
									});
								else
									Actors:IncrementActorStats(u613.Player, {
										Action = "Hit Killer with Shockwave",
										RewardType = "EasyKillerAction"
									});
								end;

								p644.PrimaryPart.AssemblyLinearVelocity = v647;
								Ragdolls.AddProfile(p644, {
									Velocity = v647
								});
								Ragdolls.EnableRagdoll(p644, 0.8);
							end
						}
					});
					local v648 = u613;
					local v649 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v649.Parent = v648.Rig.PrimaryPart;
					Sounds:Play(v648.Config.Sounds.Shockwave, v649);
					delay(GolemShockwave.Endlag, function()

						u613.AbilitiesDisabled = false;
					end);
				end);

				return "Golem";
			end;

			if p614 ~= "Golem" then
				if p614 == "Plant" then
					AnimationSupport.Track(u613, "Sow"):Play();
				end;

				return;
			end;

			AnimationSupport.Track(u613, "GolemShockwave"):Play(nil, nil, 1.5);
			local GolemShockwave = u613.Config.GolemShockwave;
			freezeStamina("GolemShockwave", GolemShockwave.Windup + 0.9);
			task.delay(GolemShockwave.Windup, function()

				Util:ApplyCameraShake(0.2, GolemShockwave.Endlag);
			end);
		end
	},
	Blossom = {
		LayoutOrder = 3,
		Name = "Stigmatize",
		Icon = "rbxassetid://117545955019424",
		KeybindType = "AltAbility2",
		Cooldown = 15,

		Callback = function(u650, p651)

			local Blossom = u650.Config.Blossom;

			if u2 then
				if not u650.State.ControllingGolem then
					u650:PlayVoiceline("Stigmatize", {
						Priority = 2
					});
					__pcallMethod("sv_DecreaseOblation", u650, 0);
					u650.AbilitiesDisabled = true;
					local v652 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					});
					v652.Parent = u650.Rig.PrimaryPart;
					Sounds:Play(u650.Config.Sounds.Blossom, v652);
					spawn(function()

						Util:CreateSpeedMultiplier(u650.Rig, 0.2, "PlacingBuilding", Blossom.Windup + Blossom.Endlag - 0.1, true);
						local u653 = u650;

						if cWait(Blossom.Windup, function()

							return (not Util:IsAlive(u653.Rig) or u653.Rig:GetAttribute("Stunned")) and true or false;
						end) then
							u650.AbilitiesDisabled = false;

							return;
						end;

						local v654 = RaycastParams.new();
						v654.FilterType = Enum.RaycastFilterType.Exclude;
						v654.FilterDescendantsInstances = { workspace.Players };
						v654.CollisionGroup = "Killers";
						v654.RespectCanCollide = true;
						local Position = u650:GetPivot().Position;
						local v655 = workspace:Raycast(u650:GetPivot().Position, Vector3.new(0, -9, 0), v654);
						local v656;

						if v655 then
							v656 = v655.Position;
						else
							v656 = Position + Vector3.new(-0, -20, -0);
						end;

						local v657 = CFrame.new(v656) * u650:GetPivot().Rotation;
						if __pcallMethod("sv_IsNearPlantSpawn", u650, v657.Position) then
							u650:PCallLocal("DenyBuild", nil, "Move away from spawn to put your traps.");
							u650:SetCooldownOf("Blossom", 0);
							u650.AbilitiesDisabled = false;
							return;
						end;

						local v658 = __pcallMethod("sv_GetBlockingConstruct", u650, v657.Position);

						if v658 then
							u650:PCallLocal("DenyBuild", v658.UUID);
							u650:SetCooldownOf("Blossom", 0);
							u650.AbilitiesDisabled = false;

							return;
						end;

						__cullConstruct(u650, "Vine", (getConstructLimit(u650, "Vine")));
						__pcallMethod("sv_CreateConstruct", u650, "Vine", {
							CFrame = v657
						}):AddCallback("OnCharacterHit", function(p659)

							if tostring(p659.Parent) == "Survivors" then
								Actors:IncrementActorStats(u650.Player, {
									Action = "Trapped Survivor with Vine",
									RewardType = "RegularKillerAction"
								});
								u650:PlayVoiceline("StigmatizeGrab", {
									Priority = 2
								});
							else
								Actors:IncrementActorStats(u650.Player, {
									Action = "Trapped Killer with Vine",
									RewardType = "RegularKillerAction"
								});
								u650:PlayVoiceline("StigmatizeGrab", {
									Priority = 2
								});
							end;
						end, "Reward");
						delay(Blossom.Endlag, function()

							u650.AbilitiesDisabled = false;
						end);
					end);

					return "Plant";
				end;

				if u650.State.GolemSpawnLocked then
					return "Cancel";
				end;

				u650.AbilitiesDisabled = true;
				local GolemTimeFlag = u650.Cache.GolemTimeFlag;
				local GolemFissure = u650.Config.GolemFissure;
				u650.State.ControllingGolem.Cooldowns.Blossom = os.clock();
				u650:SetCooldownOf("Blossom", GolemFissure.Cooldown);
				Util:CreateSpeedMultiplier(u650.Rig, 0.01, "Stimpy", GolemFissure.Windup + GolemFissure.Endlag - 0.1, true);
				u650:PlayVoiceline("StompGolem", {
					Priority = 2
				});
				spawn(function()

					__playSound(u650, "FissureWindup", {
						RollOffMaxDistance = 100
					});

					if cWait(GolemFissure.Windup, function()

						return u650.Cache.GolemTimeFlag ~= GolemTimeFlag;
					end) then
						u650.AbilitiesDisabled = false;

						return;
					end;

					local u660 = RaycastParams.new();
					u660.FilterType = Enum.RaycastFilterType.Exclude;
					u660.FilterDescendantsInstances = { workspace.Players };
					u660.CollisionGroup = "Killers";
					u660.RespectCanCollide = true;
					local Model = Instance.new("Model", workspace.Map.Ingame);
					Model.Name = "GolemCracks" .. game.HttpService:GenerateGUID(false);
					u650.Maid:Add(Model);
					game.Debris:AddItem(Model, GolemFissure.CrackLifetime);
					u650:PCallAllClients("ListenForCrackRoots", Model);
					local u661 = 0;
					local LookVector = u650:GetPivot().LookVector;
					local u662 = Vector3.new(LookVector.X, 0, LookVector.Z);
					local Position = u650:GetPivot().Position;
					local u663 = Position;
					local u664 = GolemFissure.GroundProbeHeight or 6;
					local u665 = GolemFissure.GroundProbeDepth or 18;
					spawn(function()

						__playSound(u650, "FissureStomp", {
							RollOffMaxDistance = 250
						});
						local v666 = 0;
						local u667 = {};

						while u661 < GolemFissure.Distance do
							v666 = v666 + 1;
							local v668;

							if u661 <= 0 then
								v668 = Position;
							else
								v668 = u663 + u662 * GolemFissure.StudInterval;
							end;

							local v669 = v668 + Vector3.new(0, u664, 0);
							local v670 = workspace:Raycast(v669, Vector3.new(0, -(u664 + u665), 0), u660);

							if not v670 then
								return;
							end;

							__playSound(u650, "FissureExplosion", {
								Position = v670.Position,
								PlaybackSpeed = 0.9 + Random.new():NextNumber() * 0.20000000000000007
							});
							u650:PCallAllClients("OnGroundExplode", v670.Position, v670.Instance);
							Hitboxes:CreateHitbox(u650.Player, {
								Time = 0.04,
								Knockback = false,
								HitMultiple = true,
								ExecuteOnKill = false,
								Size = Vector3.new(1, 1, 1) * GolemFissure.HitboxSize,
								Shape = Enum.PartType.Ball,

								Damage = function(p671)

									if u667[p671] then
										return 0;
									end;

									u667[p671] = true;

									if tostring(p671.Parent) == "Survivors" then
										Actors:IncrementActorStats(u650.Player, {
											Action = "Hit Survivor with Fissure",
											RewardType = "EasyKillerAction"
										});
									else
										Actors:IncrementActorStats(u650.Player, {
											Action = "Hit Killer with Fissure",
											RewardType = "EasyKillerAction"
										});
									end;

									return GolemFissure.Damage;
								end,

								CFrame = CFrame.new(v670.Position),
								CastPoint = v670.Position + Vector3.new(0, 0.5, 0),
								Connections = {
									Hit = function(p672)

										local v673 = Util:GetActor(p672);
										local v674;

										if v673 and v673.GetPivot then
											v674 = v673:GetPivot();
										else
											v674 = p672:GetPivot();
										end;

										local Unit = (v674.Position - u650:GetPivot().Position).Unit;
										local v675 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6, 0)) * GolemFissure.KnockbackPower;
										p672.PrimaryPart.AssemblyLinearVelocity = v675;
										Ragdolls.AddProfile(p672, {
											Velocity = v675
										});
										Ragdolls.EnableRagdoll(p672, 1);
									end
								}
							});

							if u663 then
								local v676 = u663 - v670.Position;
								local Instance2 = v670.Instance;
								os.clock();
								local Part = Instance.new("Part");
								Part.CanCollide = false;
								Part.Anchored = true;
								Part.Transparency = u3 and 0.5 or 1;
								Part.CFrame = CFrame.lookAt(v670.Position + v676 / 2, v670.Position + v676);
								Part.Size = Vector3.new(GolemFissure.CrackWidth, GolemFissure.CrackHeight, v676.Magnitude);
								Part.CollisionGroup = "Killers";
								Part.Name = tostring(v666);
								Part.Color = Instance2.Color;
								Part.Material = Instance2.Material;
								Part.Parent = Model;
							end;

							u661 = u661 + GolemFissure.StudInterval;
							u663 = v670.Position;
							task.wait(GolemFissure.TimeInterval);
						end;
					end);
					delay(GolemFissure.Endlag, function()

						u650.AbilitiesDisabled = false;
					end);
				end);

				return "Golem";
			end;

			if p651 ~= "Plant" then
				if p651 == "Golem" then
					AnimationSupport.Track(u650, "GolemFissure"):Play(nil, nil, 0.8125);
					local GolemFissure = u650.Config.GolemFissure;
					task.delay(GolemFissure.Windup, function()

						Util:ApplyCameraShake(0.1, GolemFissure.Endlag);
					end);
				end;

				return;
			end;

			AnimationSupport.Track(u650, "Stigmatize"):Play(0.025, nil, 1.55);
			Util:ToggleSprinting("Blossom", false, Blossom.Windup + Blossom.Endlag);
		end
	},
	Unravel = {
		LayoutOrder = 5,
		Name = "Inflorescence",
		Icon = "rbxassetid://109425766636886",
		KeybindType = "AltAbility4",

		Callback = function(u677, p678)

			if not u2 then
				return;
			end;

			if u677.State.GolemSpawnLocked then
				return "Cancel";
			end;

			if u677.State.ControllingGolem then
				if u677.State.ControllingGolem.Empowered then
					return "Cancel";
				end;

				__pcallMethod("sv_ReleaseGolem", u677, u677.State.ControllingGolem);

				return "Release";
			end;

			local _, v679 = next(u677.State.Golems);

			if v679 then
				u677:PlayVoiceline("SwapGolem", {
					Priority = 2
				});
				__pcallMethod("sv_ControlGolem", u677, v679, "Control");

				return;
			end;

			if u677.Config.Oblation.Max > u677.State.Oblation then
				u677:SetCooldownOf("Unravel", 1);

				return "Cancel";
			end;

			Actors:IncrementActorStats(u677.Player, {
				Action = "Summoned a Golem",
				RewardType = "RegularKillerAction"
			});
			local v680 = u677:GetPivot();
			local v681 = u677.Config.Oblation.Max - u677.State.Oblation + 1;
			__pcallMethod("sv_DecreaseOblation", u677, u677.Config.Oblation.Max);
			__playSound(u677, "GolemSpawned", {
				Position = v680.Position
			});
			local v682 = u677.Config.Golem.BaseLifetime + u677.Config.Golem.LifetimePerOblation * v681;
			local u683 = sv_Golem.new(u677, v680, v682);
			local UUID = u683.UUID;
			u683.Lifetime = v682;
			u683.RemainingLifetime = v682;
			u683.LifetimeToken = 0;
			u677:PCallLocal("CreateGolem", {
				UUID = UUID,
				CFrame = v680,
				Lifetime = v682,
				RemainingLifetime = v682
			});
			u677:PCallAllClients("StartRoots");
			u677.Maid:Add(u683);
			u683.Empowered = false;
			u677.State.Golems[UUID] = u683;
			u683:AddCallback("OnDestroyed", function()

				__pcallMethod("sv_ReleaseGolem", u677, u683);

				if u683.Statue then
					__pcallMethod("sv_DestroyGolemStatue", u677, u683.Statue);
				end;

				u677.State.Golems[UUID] = nil;
				u677:PCallLocal("DestroyGolem", UUID);
				u677:PCallAllClients("HideAllRoots");
			end, "ServerOnDestroyed");
			__pcallMethod("sv_ControlGolem", u677, u683, "Newborn");
		end
	}
};

function u77.Created(p684, u685)
 resolveAzureGrabConfig(u685);
 AnimationSupport.Prepare(u685);

	local Config = u685.Config;
	u685.Maid = Maid.new();
	u685.Meta = {};
	u685.Instances = {};
	u685.State = {};
	u685.State.Oblation = Config.Oblation.Start;
	u685.State.OblationTickFlag = 0;
	u685.State.OblationProgress = 0;
	u685.State.KilledSurvivors = 0;
	u685.State.Constructs = {};
	u685.State.ConstructCreationIndex = 0;
	u685.State.Golems = {};
	u685.State.FlowersGenerated = {};
	u685.NetworkConnections = {};
	u685.ConnectionDictionary = {};
	u685.Rig:SetAttribute("Oblation", u685.State.Oblation);

	if not u2 then
		local v686 = u685.Player == u4;
		local u687 = nil;
		u685.NetworkConnections.PCallAllClients = { `{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT", function(p688, ...)

			__pcallMethod("cl_" .. p688, u685, ...);
		end);


		local function catchUpConstruct(model)
			if not (model and model:IsA("Model")) or model:GetAttribute("ConstructOwner") ~= u685.Player.UserId then
				return;
			end;
			local uuid, constructType = model:GetAttribute("ConstructUUID"), model:GetAttribute("ConstructType");
			local cframe = model:GetAttribute("ConstructCFrame");
			if not (uuid and constructType and typeof(cframe) == "CFrame") or clientDrawnConstructs[uuid] or model:GetAttribute("ConstructDead") then
				return;
			end;
			local data = { UUID = uuid, Type = constructType, Root = model.PrimaryPart, CFrame = cframe };
			__pcallMethod("cl_CreateConstruct", u685, data);
			local level = model:GetAttribute("ConstructPowerLevel");
			if clientDrawnConstructs[uuid] and level then
				__pcallMethod("cl_ConstructEvent", u685, { UUID = uuid, Type = constructType }, "SetPowerLevel", level, model:GetAttribute("ConstructSleepTimer") or 0);
			end;
		end;
		local ingame = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame");
		if ingame then
			task.defer(function()
				for _, child in ingame:GetChildren() do
					catchUpConstruct(child);
				end;
			end);

			local addedConnection = ingame.ChildAdded:Connect(function(child)
				if child:IsA("Model") then
					task.delay(1.5, function()
						if child.Parent then
							catchUpConstruct(child);
						end;
					end);
				end;
			end);
			u685.Rig.Destroying:Once(function()
				addedConnection:Disconnect();
			end);
		end;
		u685.NetworkConnections.BeginQTE = { `{u685.Player.Name}AzureBeginQTE`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureBeginQTE`, "REMOTE_EVENT", function(u689)

			local Behavior = require(u685.Config.Instances.ClientQTEModules.Behavior);
			local UI = require(u685.Config.Instances.ClientQTEModules.UI);
			u687 = Behavior.new(UI, u689);
			u687:AddCallback("OnDestroyed", function(p690)

				u687 = nil;
				Network:FireServerConnection(`{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT", u689, p690);
			end, "FireServer");
		end);
		u685.NetworkConnections.ServerForceEndQTE = { `{u685.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureForceQTEStop`, "REMOTE_EVENT", function(p691)

			if u687 and p691 == u687.WorkingOn then
				u687:Destroy();
			end;
		end);
		u685.NetworkConnections.awdangit = { `{u685.Player.Name}AzureQTEWarning`, "REMOTE_EVENT" };
		Network:SetConnection(`{u685.Player.Name}AzureQTEWarning`, "REMOTE_EVENT", function(p692)

			Util:CreateWarning("son", p692);
		end);

		if v686 then
			u685.State.ActiveSeekers = {};
			u685.State.ConstructCounts = {
				GroundBulb = 0,
				Vine = 0
			};
			u685.NetworkConnections.PCallLocal = { `{u685.Player.Name}PCallLocal`, "REMOTE_EVENT" };
			Network:SetConnection(`{u685.Player.Name}PCallLocal`, "REMOTE_EVENT", function(p693, ...)

				__pcallMethod("lcl_" .. p693, u685, ...);
			end);
			u685.NetworkConnections.GetHover = { `{u685.Player.Name}AzureGetHover`, "REMOTE_FUNCTION" };
			Network:SetConnection(`{u685.Player.Name}AzureGetHover`, "REMOTE_FUNCTION", function()

				return u685.State.SelectedGolem and { u685.State.SelectedGolem, "Golem" } or (u685.State.SelectedSeeker and { u685.State.SelectedSeeker, "Seeker" } or nil);
			end);
			local u694 = u4:GetAttribute("Device") or "PC";
			local CurrentCamera = workspace.CurrentCamera;
			local u695 = u4:GetMouse();
			local u696 = u685.Config.Instances.OhMyGodBruh:Clone();
			u696.Parent = u4.PlayerGui.TemporaryUI;
			u685.Maid:Add(u696);

			if Device:GetPlayerDevice() == "Mobile" then
				u696.Position = UDim2.fromScale(0.9, 0.075);
			end;

			u685.Cache.OblationAbilityLocks = u685.Cache.OblationAbilityLocks or {};

			local function setOblationLock(p697, p698)

				if p698 == u685.Cache.OblationAbilityLocks[p697] then
					return;
				end;

				u685.Cache.OblationAbilityLocks[p697] = p698;
				Util:ToggleLockForAbilityIcon(p697, "Oblation", p698);
			end;

			local u699 = -1;
			local NumberValue = Instance.new("NumberValue");
			NumberValue.Value = 0;
			u685.ConnectionDictionary.LocalTick = RunService.Heartbeat:Connect(function(p700)

				local v701 = 1 - 0.95 ^ (p700 * 60);
				local v702 = u685.Rig:GetAttribute("Oblation") or 0;
				local Start = u685.Config.Oblation.Start;
				local v703 = math.clamp((v702 - Start) / (u685.Config.Oblation.Max - Start), 0, 1);

				if v702 ~= u699 then
					TweenService:Create(u696.Fill, TweenInfo.new(0.3), {
						Size = UDim2.fromScale(1.5, v703 * 0.9 + 0.35)
					}):Play();
					u699 = v702;
				end;

				if math.abs(v703 - 1) <= 0.001 then
					NumberValue.Value = math.lerp(NumberValue.Value, 90, v701);
				elseif math.abs(v703) <= 0.001 then
					NumberValue.Value = math.lerp(NumberValue.Value, 0, v701);
				end;

				local Spawn = u696.Spawn;
				Spawn.Rotation = Spawn.Rotation + NumberValue.Value * p700;
				local Spawn2 = u696.Spawn;
				Spawn2.Rotation = Spawn2.Rotation % 360;

				if u685.State.ControllingGolem then
					u685.State.LastCameraCFrame = CurrentCamera.CFrame;
					u685.State.LastCameraFocus = CurrentCamera.Focus;
				end;

				local v704;

				if u694 == "PC" then
					v704 = CurrentCamera:ScreenPointToRay(u695.X, u695.Y);
				else
					v704 = Ray.new(CurrentCamera.CFrame.Position, CurrentCamera.CFrame.LookVector);
				end;

				local v705 = Ray.new(v704.Origin, v704.Direction.Unit * 450);
				local v706 = RaycastParams.new();
				v706.CollisionGroup = "Killers";
				v706.FilterDescendantsInstances = {};
				v706.FilterType = Enum.RaycastFilterType.Include;

				if u685.State.ControllingGolem then
					u685.State.SelectedSeeker = nil;
					u685.State.SelectedGolem = nil;
				else
					for _, v in pairs(u685.State.ActiveSeekers) do
						if v.HoverHitbox and (v.HoverHitbox:GetAttribute("UUID") and v.Selectable) then
							v706:AddToFilter(v.HoverHitbox);
						end;
					end;

					local v707 = workspace:Spherecast(v705.Origin, 7, v705.Direction, v706);

					if v707 and v707.Instance then
						local v708 = v707.Instance:GetAttribute("UUID");
						u685.State.SelectedSeeker = v708;
						u685.State.SelectedGolem = nil;
					else
						u685.State.SelectedSeeker = nil;
						u685.State.SelectedGolem = nil;
					end;
				end;

				for i, _ in pairs(u685.State.ActiveSeekers) do
					__pcallMethod("cl_ConstructEvent", u685, {
						Type = "Seeker",
						UUID = i
					}, "UpdateSelectionStatus", i == u685.State.SelectedSeeker);
				end;

				for _, v in pairs(u685.State.Golems) do
					local Highlight = v.Highlight;

					if Highlight and v.Statue then
						__pcallMethod("lcl_ToggleStatueHighlight", u685, Highlight, false);
					end;
				end;

				local v709 = u685.State.ControllingGolem ~= nil;
				local v710 = next(u685.State.Golems) ~= nil;
				u685.Behavior.Abilities.Unravel.Name = v709 and "Burrowing" or (v710 and "Control" or (u685.State.SelectedSeeker and "Create" or "Inflorescence"));
				local v711 = not (v709 or v710) and v702 < 15;

				if v711 == u685.Cache.OblationAbilityLocks.Unravel then
					return;
				end;

				u685.Cache.OblationAbilityLocks.Unravel = v711;
				Util:ToggleLockForAbilityIcon("Unravel", "Oblation", v711);
			end);
			Network:SetConnection("SetTrackingMousePosition", "REMOTE_EVENT", function(p712)

				u685.State.TrackingMousePosition = not p712 or false;

				if p712 then
					TweenService:Create(Util:CreateFOVMultiplier(u4, 1.2, "AzureAiming", 0.7), TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Value = 1
					}):Play();
					u685.State.MousePosition = p712;
					RunService:UnbindFromRenderStep("MouseTracking");

					return;
				end;

				spawn(function()

					__pcallMethod("lcl_StartMouseTracking", u685);
				end);
				RunService:BindToRenderStep("MouseTracking", 1, function()

					local CFrame2 = workspace.CurrentCamera.CFrame;
					local Unit = CFrame2.LookVector;
					u685.State.MousePosition = Unit;
					Network:FireServerConnection(`{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", Unit);
				end);
				TweenService:Create(Util:CreateFOVMultiplier(u4, 1, "AzureAiming"), TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Value = 1.2
				}):Play();
			end);
		end;

		return;
	end;

	task.spawn(function()















	end);

	function u685.PCallAllClients(p713, p714, ...)

		Network:FireAllClientConnection(`{u685.Player.Name}PCallAllClients`, "REMOTE_EVENT", p714, ...);
	end;

	function u685.PCallLocal(p715, p716, ...)

		Network:FireClientConnection(u685.Player, `{u685.Player.Name}PCallLocal`, "REMOTE_EVENT", p716, ...);
	end;

	u685.NetworkConnections.EndAzureQTE = { `{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT" };
	Network:SetConnection(`{u685.Player.Name}EndAzureQTE`, "REMOTE_EVENT", function(p719, p720, p721)

		local v722;

		if p719 then
			v722 = p719.Character;
		else
			v722 = p719;
		end;

		if not v722 or (not Util:IsAlive(v722) or (tostring(v722.Parent) ~= "Survivors")) then
			return;
		end;

		local v723 = nil;

		for _, v in pairs(u685.State.Constructs) do
			if p720 == v.Root then
				v723 = v;
				break;
			end;
		end;

		if not v723 or p719 ~= v723.WorkedOnBy then
			return;
		end;

		if Util:GetActor(p719) and p721 then
			Actors:IncrementActorStats(p719, {
				Action = "Disarmed an Azure trap",
				Money = 5,
				EXP = 5,
				RewardType = nil
			});
		end;

		v723:GiveCharacterAtropa(p719.Character, u685.Config.AtropaOnDefuse);
		v723:EndQTE(p721);
	end);
	u685.NetworkConnections.UpdateMouse = { `{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT" };
	Network:SetConnection(`{u685.Player.Name}AzureUpdateMouse`, "REMOTE_EVENT", function(p724, p725)

		if p724 ~= u685.Player then
			p724:Kick();

			return;
		end;

		if typeof(p725) ~= "Vector3" or p725.X ~= p725.X or p725.Y ~= p725.Y
			or p725.Z ~= p725.Z or p725.Magnitude == math.huge then
			return;
		end;

		local v726 = (p725.Magnitude <= 0.001 or math.isinf(p725.Magnitude)) and Vector3.new(0, 0, 1) or p725;
		u685.State.MousePosition = v726;
		u685.State.LastMouseUpdate = os.clock();
	end);
	u685.NetworkConnections.Grab = { `{u685.Player.Name}AzureRequestGrab`, "REMOTE_FUNCTION" };
	Network:SetConnection(`{u685.Player.Name}AzureRequestGrab`, "REMOTE_FUNCTION", function(p727, u728)

		if p727 ~= u685.Player then
			return false;
		end;

		if not u685.State.HomingActive then
			return false;
		end;

		if not Hitboxes:LineOfSight(u685.Rig, u728) then
			return false;
		end;

		u685.AbilitiesDisabled = true;
		u685.DisabledAbilities = {};
		spawn(function()

			u685.State.HomingActive = false;
			__pcallMethod("sv_GrabSurvivor", u685, u728);
		end);

		return true;
	end);
	u685.State.RootDistances = { {
			Distance = 0,
			Origin = nil
		}, {
			Distance = 3.3333333333333335,
			Origin = nil
		}, {
			Distance = 6.666666666666667,
			Origin = nil
		} };
	local u729 = Vector3.new(0, 0, 0);
	u685.Maid:Add(RunService.Heartbeat:Connect(function()

		local v730 = {};
		local v731 = u685.Rig.PrimaryPart.Position + Vector3.new(0, -u685.Rig.PrimaryPart.Size.Y / 2 * 3, 0);
		local Magnitude = (v731 - u729).Magnitude;

		if Magnitude <= 0.001 then
			return;
		end;

		for _, v in pairs(u685.State.RootDistances) do
			if v.Origin == nil then
				v.Origin = v731;
			end;

			local v732 = v.Distance + Magnitude;

			if v732 >= 10 then
				v730[#v730 + 1] = { v.Origin, v731 };
				v732 = v732 % 10;
				v.Origin = v731;
			end;

			v.Distance = v732;
		end;

		u729 = v731;

		if not u685.State.ControllingGolem then
			return;
		end;

		for _, v in pairs(v730) do
			local v733 = v[1] - v[2];
			u685:PCallAllClients("GREP", CFrame.new(v[2], v[2] + (v733.Magnitude <= 0.001 and Vector3.new(0, 0, 1) or v733.Unit)) * CFrame.new((math.random() - 0.5) / 0.5 * 5 / 4, 0, -5), Vector3.new(5, 0, 10), false);
		end;
	end));
end;

function u77.Destroyed(p734, p735)

	if p735.Destroyed then
		return;
	end;

	p735.Destroyed = true;
	if u2 and p735.State and p735.State.AzureGrabCleanup then
		p735.State.AzureGrabCleanup();
	end;

	if u1 then
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p735, false);
		__pcallMethod("lcl_ResetGrabVisuals", p735);
		__pcallMethod("lcl_SetGrabSprintDisabled", p735, false);
		p735.LookFlag = nil;
		if p735.State then p735.State.GrabAimingSequence = nil end;
		if p735.Rig then p735.Rig:SetAttribute("AzureGrabFacing", nil) end;
		__pcallMethod("lcl_SetGrabAbilityLocks", p735, false);
		__pcallMethod("lcl_SetGrabStaminaRegenReduction", p735, false);
		__pcallMethod("lcl_ClearRemoveAllFlowers", p735);
	end;

	p735.Maid:Destroy();

	for i, v in p735.ConnectionDictionary do
		v:Disconnect();
		p735.NetworkConnections[i] = nil;
	end;

	for i, v in p735.NetworkConnections do
		Network:RemoveConnection(v[1], v[2]);
		p735.NetworkConnections[i] = nil;
	end;

	for _, v in p735.Instances do
		if typeof(v) == "table" then
			for _, v2 in v do
				if v2 and v2.Parent then
					v2:Destroy();
				end;
			end;
		else
			v:Destroy();
		end;
	end;
end;

function u77.OnIntroduction(p736, u737, p738, u739)

	local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 3);
	local CurrentCamera = workspace.CurrentCamera;

	local function __initialize()

		Lighting:SetCustomLighting(u737.Config.Instances.VictoryLighting);
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
		Util:PlayDummyCutsceneAnimations(u737, u739, "Introduction");

		if not CurrentCamera then
			return;
		end;

		CurrentCamera.FieldOfView = 18;
	end;

	workspace.Misc:WaitForChild(u737.Player.Name .. "CameraRig", 3);
	local v740 = u737.Config.Instances.Spawn:Clone();
	v740.PrimaryPart.Anchored = true;
	v740:PivotTo(KillerCutsceneBackground.PrimaryPart.CFrame);
	v740.Parent = KillerCutsceneBackground;
	game.Debris:AddItem(v740, 15);
	local v741 = AnimationSupport.Load(Util, v740, (u737.Config.Animations.Introduction or {}).SpawnRig, true);
	v741:Play(0);
	local v742 = os.clock();
	v741.TimePosition = os.clock() - v742;
	spawn(__initialize);
	task.delay(u739, function()

		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
		Lighting:SetAsCurrentLighting();
	end);
	task.wait(1.2666666666666666);
	local MassInfectionShockwaveVignette = u737.Config.Instances.MassInfectionShockwaveVignette;
	local u743;

	if MassInfectionShockwaveVignette then
		u743 = MassInfectionShockwaveVignette:Clone();
	else
		u743 = MassInfectionShockwaveVignette;
	end;

	u743.Name = "AZUREQUICKSHINE";
	u743.Parent = u737.Player.PlayerGui;
	local u744 = u743:FindFirstChildOfClass("ImageLabel");

	if MassInfectionShockwaveVignette then
		u744.ImageTransparency = 1;
		TweenService:Create(u744, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play();
		task.delay(0.2, function()

			TweenService:Create(u744, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play();
		end);
		task.delay(1, function()

			u743:Destroy();
		end);
	end;

	task.wait(1.5333333333333334);
	local MassInfectionShockwaveVignette2 = u737.Config.Instances.MassInfectionShockwaveVignette;
	local u745;

	if MassInfectionShockwaveVignette2 then
		u745 = MassInfectionShockwaveVignette2:Clone();
	else
		u745 = MassInfectionShockwaveVignette2;
	end;

	u745.Name = "AZUREQUICKSHINE";
	u745.Parent = u737.Player.PlayerGui;
	local u746 = u745:FindFirstChildOfClass("ImageLabel");

	if MassInfectionShockwaveVignette2 then
		u746.ImageTransparency = 1;
		TweenService:Create(u746, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play();
		task.delay(0.2, function()

			TweenService:Create(u746, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play();
		end);
		task.delay(1, function()

			u745:Destroy();
		end);
	end;
end;

function u77.OnVictory(p747, p748, u749, u750, u751)

	if p748 ~= "Start" then
		if p748 == "End" then
			Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
			Lighting:SetAsCurrentLighting();
			local AzureStabCC = u4.PlayerGui:FindFirstChild("AzureStabCC");

			if AzureStabCC then
				AzureStabCC:Destroy();
			end;

			local AzureStabCC2 = u4.PlayerGui:FindFirstChild("AzureStabCC2");

			if AzureStabCC2 then
				AzureStabCC2:Destroy();
			end;
		end;

		return;
	end;

	Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
	local CurrentCamera = workspace.CurrentCamera;
	CurrentCamera.FieldOfView = 40;
	Lighting:SetCustomLighting(u749.Config.Instances.VictoryLighting);
	task.spawn(function()

		local v752 = os.clock();
		local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
		local v753 = u749.Config.Instances.GhostKnife:Clone();
		v753.Parent = u750.PrimaryPart;
		v753.GhostWeld.Part0 = u750["Right Arm"];
		game.Debris:AddItem(v753, 15);
		local v754 = u749.Config.Instances.Golem:Clone();
		u749.Config.Instances.AnimController:Clone().Parent = v754;
		v754.PrimaryPart.Anchored = true;
		v754:PivotTo(KillerCutsceneBackground.PrimaryPart.CFrame);
		v754.Parent = KillerCutsceneBackground;
		v754:PivotTo(v754:GetPivot() * CFrame.new(0, -3, 0) * CFrame.Angles(0, 0, 0));
		game.Debris:AddItem(v754, 15);
		local v755 = AnimationSupport.Load(Util, v754, "rbxassetid://117770287268670", true);
		v755:Play(0);
		v755.TimePosition = os.clock() - v752;
		TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			FieldOfView = 55
		}):Play();
		task.wait(4.25);
		local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting);
		ColorCorrectionEffect.Name = "AzureStabCC";
		ColorCorrectionEffect.Contrast = 0;
		ColorCorrectionEffect.Brightness = 0;
		ColorCorrectionEffect.Saturation = 0;
		ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1);
		TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			Brightness = 0,
			Contrast = 1,
			Saturation = 4,
			TintColor = Color3.new(0.72549, 0, 0.92549)
		}):Play();
		game.Debris:AddItem(ColorCorrectionEffect, u751);
		TweenService:Create(CurrentCamera, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			FieldOfView = 65
		}):Play();
		task.wait(2.5833333333333335);
		local ColorCorrectionEffect2 = Instance.new("ColorCorrectionEffect", game.Lighting);
		ColorCorrectionEffect2.Name = "AzureStabCC2";
		ColorCorrectionEffect2.Contrast = 0;
		ColorCorrectionEffect2.Brightness = 0;
		ColorCorrectionEffect2.TintColor = Color3.new(1, 1, 1);
		game.Debris:AddItem(ColorCorrectionEffect2, u751);
		TweenService:Create(ColorCorrectionEffect2, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Brightness = -2,
			Contrast = 1,
			Saturation = 3,
			TintColor = Color3.new(0, 0, 0)
		}):Play();
	end);
end;

function u77.OnInflictedDamage(p756, p757, p758)

	__pcallMethod("sv_AddOblationProgress", p756, p758 * p756.Config.Oblation.BuildPerDamage);
end;

function u77.OnKill(p759, p760, p761)
	if p760.Parent == workspace.Players.Survivors or workspace:GetAttribute("FriendlyFire") then
		local State = p759.State;
		State.KilledSurvivors = State.KilledSurvivors + 1;
	end;
end;

function u77.OnExecution(_,actor,victim)
 return require(script.ExecutionCompatibility).Run(actor,victim)
end;


return u77;

-- uploaded animation edits stay intact]==========]
targets[ [==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========] ]=put([==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],"ModuleScript");targets[ [==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========] ].Source=[==========[-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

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
                    local _ = v11:CreateHitbox(v282.Player, {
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
                                local _ = v11:CreateHitbox(v282.Player, {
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
-- uploaded animation edits stay intact]==========]
targets[ [==========[ServerStorage/Assets/Killers/Azure/Behavior]==========] ]=put([==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],"ModuleScript");targets[ [==========[ServerStorage/Assets/Killers/Azure/Behavior]==========] ].Source=[==========[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

game:GetService("Lighting")
game:GetService("UserInputService")

local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Actors = require(ReplicatedStorage.Modules.Actors)
local Ragdolls = require(ReplicatedStorage.Modules.Ragdolls)
local Lighting = require(ReplicatedStorage.Modules.Schematics.Lighting)
local Util = require(ReplicatedStorage.Modules.Util)
local Sprinting = require(ReplicatedStorage.Systems.Character.Game.Sprinting)
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes)
local Maid = require(ReplicatedStorage.Modules.Misc.Maid)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Network = require(ReplicatedStorage.Modules.Network)

require(ReplicatedStorage.Modules.AchievementUtil)

local Device = require(ReplicatedStorage.Modules.Device)
local Projectiles = require(ReplicatedStorage.Modules.Projectiles)
local sv_AzureConstruct = require(script.sv_AzureConstruct)
local sv_Golem = require(script.sv_Golem)
local _ = math.random
local _ = table.insert
local _ = table.sort
local _ = task.wait
local spawn = task.spawn
local delay = task.delay
local _ = coroutine.close
local v27 = RunService:IsClient()
local v28 = RunService:IsServer()
local v29 = RunService:IsStudio()

TweenInfo.new(1)
Random.new()
TweenInfo.new(0.2)

local v30 = v27 and Players.LocalPlayer

if v27 then
	local _ = workspace.CurrentCamera
end

local t1 = {
	DivotSize = 3,
	DivotSizeDeviance = 0.25,
	DivotDepth = 0,
	WidthDeviance = 0.12,
	Tweens = true,
	AwayRotation = -45,
	AwayRotationDeviance = 1,
	RandomRotation = 25,
	TimeInterval = 0.01,
	TweenConfig = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
}

local function changeProp(p1, p2, p3) -- line: 64
	if p3 ~= p1[p2] then
		p1[p2] = p3
	end
end
local function reconcile(p4, p5) -- line: 70
	for k, v in pairs(p5) do
		if p4[k] == nil then
			p4[k] = v
		end
	end

	return p4
end
local function cWait(n1: number, p6: ((...any) -> ...any)?, ...) -- line: 82
	-- upvalues: RunService (copy)
	local elapsed = os.clock()

	while n1 > os.clock() - elapsed do
		if p6(...) then
			return true
		end

		RunService.PostSimulation:Wait()
	end

	if p6(...) then
		return true
	end

	return false
end
local function checkForPathInDict(t2: {[any]: any}, s1: string) -- line: 96
	local parts = string.split(s1, "/")

	for i = 1, #parts do
		if not t2[parts[i]] then
			return false
		end

		t2 = t2[parts[i]]
	end

	return true
end
local function flattenVector(vector3: Vector3) -- line: 109
	return (Vector3.new(vector3.X, 0, vector3.Z))
end
local function sv_reward(p7, s2: string, p8) -- line: 113
	-- upvalues: Actors (copy)
	Actors:IncrementActorStats(p7.Player, {
		Action = p8,
		RewardType = s2 .. "KillerAction"
	})
end
local function flRandom(p9, p10) -- line: 123
	return p9 + Random.new():NextNumber() * (p10 - p9)
end
local function __displayWarn(s3: string) -- line: 130
	-- upvalues: v29 (copy)
	if v29 then
		warn(`[Azure]: { s3 }`)
	end
end
local function __getStunValidator(p11) -- line: 139
	-- upvalues: Util (copy)
	return function() -- line: 140
		-- upvalues: Util (copy), p11 (copy)
		if Util:IsAlive(p11.Rig) and not p11.Rig:GetAttribute("Stunned") then
			return false
		end

		return true
	end
end

local t3 = {}

local function freezeStamina(s4: string, n2: number) -- line: 146
	-- upvalues: t3 (copy), Sprinting (copy)
	local elapsed = os.clock()

	t3[s4] = elapsed
	Sprinting:SetStaminaFrozen(s4, true)
	task.delay(n2, function() -- line: 151
		-- upvalues: t3 (copy), s4 (copy), elapsed (copy), Sprinting (copy)
		if t3[s4] ~= elapsed then
			return
		end

		t3[s4] = nil
		Sprinting:SetStaminaFrozen(s4, false)
	end)
end
local function beamProjectile(p12, p13, p14, p15) -- line: 161
	local v96 = p15 ^ 2
	local v97 = p13 * p15
	local v98 = 0.5 * p12 * v96 + v97 + p14
	local v99 = v98 - (p12 * v96 + v97) / 3
	local v100 = (0.125 * p12 * v96 + 0.5 * v97 + p14 - 0.125 * (p14 + v98)) / 0.375 - v99
	local magnitude = (v100 - p14).magnitude
	local magnitude2 = (v99 - v98).magnitude
	local unit = (p14 - v98).unit
	local unit2 = (v100 - p14).unit
	local unit3 = unit2:Cross(unit).unit
	local unit4 = (v99 - v98).unit
	local unit5 = unit4:Cross(unit).unit
	local unit6 = unit3:Cross(unit2).unit
	local cFrame = CFrame.new(p14.x, p14.y, p14.z, unit2.x, unit3.x, unit6.x, unit2.y, unit3.y, unit6.y, unit2.z, unit3.z, unit6.z)
	local cFrame2 = CFrame.new(v98.x, v98.y, v98.z, unit4.x, unit5.x, unit6.x, unit4.y, unit5.y, unit6.y, unit4.z, unit5.z, unit6.z)

	return magnitude, -magnitude2, cFrame, cFrame2
end
local function getTrajectoryPoints(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, p16) -- line: 193
	-- upvalues: beamProjectile (copy)
	local t4 = {}
	local v116 = vector3_3
	local n3 = 5

	for i = 0.05, 5, 0.05 do
		local v119 = i ^ 2
		local v120 = vector3_2 * i
		local v121 = vector3 * 0.5 * v119 + v120 + vector3_3
		local v122 = vector.create(v121.x, v121.y, v121.z)
		local v123 = v122 - v116
		local raycastResult = workspace:Raycast(v116, v123, p16)

		if raycastResult then
			n3 = i - 0.05 + (raycastResult.Position - v116).Magnitude / v123.Magnitude * 0.05
			table.insert(t4, raycastResult.Position)

			return t4, beamProjectile(vector3, vector3_2, vector3_3, n3)
		end

		table.insert(t4, v122)
		v116 = v122
	end

	return t4, beamProjectile(vector3, vector3_2, vector3_3, n3)
end
local function __pcallMethod(s5: string, p17, ...) -- line: 236
	local ok, result = pcall(function(...) -- line: 238
		-- upvalues: p17 (copy), s5 (copy)
		if p17.Behavior[s5] then
			return p17.Behavior[s5](p17.Behavior, p17, ...)
		end
	end, ...)

	if not ok then
		warn(`[Azure]: Failed to call .{ s5 }() due to: { result }, { debug.traceback() }`)

		return
	end

	return result
end
local function __playSound(t5: {[any]: any}, s6: string, t6: {[any]: any}?) -- line: 256
	-- upvalues: Util (copy), Sounds (copy)
	local v132 = Util:CopyTable(t6 or {
		Volume = 0.35,
		PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
	})

	if not t6 or (not t6.Parent or not true) and not t6.Position then
		v132.Parent = t5.Rig.PrimaryPart
	end

	return Sounds:Play(t5.Config.Sounds[s6], v132)
end

local t7 = {
	GroundBulb = 3,
	Vine = 3
}

local function getConstructLimit(p18, s7: string) -- line: 272
	-- upvalues: t7 (copy)
	local v135 = p18.Config.ConstructLimits or (p18.Config.MaxConstructs or p18.Config.TrapLimits)
	local v136 = v135 and v135[s7]

	if typeof(v136) == "number" then
		return v136
	end

	local v137 = p18.Config.ConstructConfigs and p18.Config.ConstructConfigs[s7]
	local v138 = v137 and (v137.Limit or (v137.MaxAmount or v137.MaxCount))

	if typeof(v138) == "number" then
		return v138
	end

	return t7[s7] or 3
end
local function __cullConstruct(p19, s8: string, n4: number) -- line: 292
	local t8 = {}

	for _, v in pairs(p19.State.Constructs) do
		if s8 == v.Type then
			table.insert(t8, v)
		end
	end

	if n4 <= #t8 then
		table.sort(t8, function(p20, p21) -- line: 301
			return (p20.CreationIndex or 0) < (p21.CreationIndex or 0)
		end)
		t8[1]:Destroy()
	end

	table.clear(t8)
end
local function hasActiveGolem(p22) -- line: 309
	return p22.State and (p22.State.Golems and next(p22.State.Golems) ~= nil)
end

local t9 = {
	getTentacles = function(_, p24) -- line: 324
		return p24.Rig:FindFirstChild("AZURETENTACLESRIG"):FindFirstChild("Tentacles")
	end,
	getGrabbingTentacle = function(_, _, p27) -- line: 328
		return p27:FindFirstChild("Top.R")
	end,
	OnStunnedAbsolute = function(_, p29) -- line: 332
		-- upvalues: Statuses (copy)
		if p29 and (p29.State and p29.State.ControllingGolem) then
			Statuses:ApplyStatus(p29.Rig, "Slowness", {
				Level = 2,
				Duration = 2.5,
				AppliedFrom = "Azure"
			})
			Statuses:ApplyStatus(p29.Rig, "Helpless", {
				Level = 1,
				Duration = 2.5,
				AppliedFrom = "Azure"
			})
		end
	end
}

if v28 then
	function t9.sv_GetBlockingConstruct(_: {[any]: any}, p30, vector3: Vector3) -- line: 340
		local PlacementRadius = p30.Config.PlacementRadius
		local PlacementYFactor = p30.Config.PlacementYFactor

		for _, v in pairs(p30.State.Constructs) do
			local v160 = v.Root and v.Root.Position

			if v160 then
				if not (PlacementRadius >= ((v160 - vector3) * Vector3.new(1, PlacementYFactor, 1)).Magnitude) then
					continue
				end

				return v
			end

			warn("idk what happened here tbh")
		end

		return nil
	end
	function t9.sv_AddOblationProgress(_: {[any]: any}, p31, n5: number) -- line: 362
		-- upvalues: __pcallMethod (copy)
		if p31.State and (p31.State.Golems and next(p31.State.Golems) ~= nil) then
			return
		end

		if workspace:GetAttribute("CooldownsDisabled") then
			n5 = 22222
		end

		local v164 = p31.State.OblationProgress + n5
		local v165 = math.floor(v164 / 100)
		local v166 = v164 % 100

		if p31.State.Oblation > p31.Config.Oblation.Max and v165 > 0 then
			p31.State.OblationProgress = 99

			return
		end

		if v165 > 0 then
			__pcallMethod("sv_IncreaseOblation", p31, v165)
		end

		p31.State.OblationProgress = v166
	end
	function t9.sv_IncreaseOblation(_: {[any]: any}, p32, n6: number) -- line: 387
		if p32.State and (p32.State.Golems and next(p32.State.Golems) ~= nil) then
			return
		end

		p32.State.Oblation = math.clamp(p32.State.Oblation + (n6 or 1), 0, p32.Config.Oblation.Max)
		p32.Rig:SetAttribute("Oblation", p32.State.Oblation)
	end
	function t9.sv_DecreaseOblation(_: {[any]: any}, p33, n7: number) -- line: 396
		p33.State.Oblation = math.clamp(p33.State.Oblation - (n7 or 1), 0, p33.Config.Oblation.Max)
		p33.Rig:SetAttribute("Oblation", p33.State.Oblation)
	end
	function t9.sv_CreateConstruct(_: {[any]: any}, p34, s9: string, t15: {[any]: any}) -- line: 401
		-- upvalues: Util (copy), sv_AzureConstruct (copy), checkForPathInDict (copy), Maid (copy), Network (copy)
		local v177 = Util:CopyTable(t15 or {})

		v177.Meta = Util:CopyTable(p34.Config.ConstructConfigs[s9])

		local v178 = sv_AzureConstruct.new(s9, p34, v177)

		p34.State.ConstructCreationIndex = (p34.State.ConstructCreationIndex or 0) + 1
		v178.CreationIndex = p34.State.ConstructCreationIndex

		local UUID = v178.UUID
		local v180 = Util:CopyTable(t15 or {})

		v180.UUID = v178.UUID
		v180.Type = s9
		v180.Root = v178.Root
		p34:PCallAllClients("CreateConstruct", v180)
		v178:AddCallback("PostNetwork", function(p35, ...) -- line: 417
			-- upvalues: p34 (copy), v180 (copy)
			p34:PCallAllClients("ConstructEvent", v180, p35, ...)
		end, "FireAllClients")
		p34.State.Constructs[UUID] = v178
		v178:AddCallback("OnDestroyed", function() -- line: 423
			-- upvalues: p34 (copy), v180 (copy), UUID (copy)
			p34:PCallAllClients("DestroyConstruct", v180)
			p34.State.Constructs[UUID] = nil
		end, "RemoveFromActor")
		v178.Prompt.Triggered:Connect(function(p36) -- line: 428
			-- upvalues: Util (copy), v178 (copy), checkForPathInDict (copy), Maid (copy), Network (copy), p34 (copy)
			local s10 = nil
			local Character = p36.Character

			if not Util:IsAlive(Character) then
				s10 = "You're dead."
			elseif tostring(Character.Parent) ~= "Survivors" then
				s10 = "You're no survivor."
			elseif Character:GetAttribute("AzureQTEActive") then
				s10 = "You're busy."
			elseif vector.magnitude(Character.PrimaryPart.Position - v178.Root.Position) > 10 then
				s10 = "Move closer."
			elseif v178.QTEActive then
				s10 = "Someone's already working on this."
			elseif Character.PrimaryPart.Anchored or checkForPathInDict(v178 or {}, "newConstruct/Callbacks/ServerQTEEnd/QTEEndedServer") then
				s10 = "You can't do that right now."
			elseif not v178.QTEEnabled then
				s10 = "It's angry."
			elseif not v178:HasLOS(Character) then
				s10 = "You can't see it."
			end

			if not s10 then
				v178.QTETokenIndex = (v178.QTETokenIndex or 0) + 1

				local QTETokenIndex = v178.QTETokenIndex
				local Humanoid = Character:FindFirstChildOfClass("Humanoid")
				local v735 = Maid.new()
				local Health = Humanoid.Health

				warn("server began qte")
				warn("server firing start to client")
				v178:ToggleQTEEnabled("BeingWorkedOn", false)
				Character:SetAttribute("AzureQTEActive", true)
				v178:StartQTE(p36)
				Network:FireClientConnection(p36, `{ p34.Player.Name }AzureBeginQTE`, "REMOTE_EVENT", v178.Root)
				v735:Add(Character.AncestryChanged:Connect(function() -- line: 466
					-- upvalues: v178 (copy)
					warn("server automatically ended qte")
					v178:EndQTE()
				end))
				v735:Add(Humanoid.HealthChanged:Connect(function() -- line: 471
					-- upvalues: Health (ref), Humanoid (copy), v178 (copy)
					if Health > Humanoid.Health then
						warn("server automatically ended qte")
						v178:EndQTE()
					end

					Health = Humanoid.Health
				end))
				v735:Add(Character.PrimaryPart:GetPropertyChangedSignal("Position"):Connect(function() -- line: 479
					-- upvalues: Character (copy), v178 (copy)
					if vector.magnitude(Character.PrimaryPart.Position - v178.Root.Position) > 7.5 then
						warn("server automatically ended qte")
						v178:EndQTE()
					end
				end))
				v178:AddCallback("ServerQTEEnd", function() -- line: 486
					-- upvalues: v178 (copy), Character (copy), p36 (copy), Network (copy), p34 (copy), QTETokenIndex (copy), v735 (copy)
					warn("server qteend called by callback function")
					v178:ToggleQTEEnabled("BeingWorkedOn", true)
					Character:SetAttribute("AzureQTEActive", nil)

					if p36 then
						warn("server firing to original player")
						Network:FireClientConnection(p36, `{ p34.Player.Name }AzureForceQTEStop`, "REMOTE_EVENT", v178.Root, QTETokenIndex)
					end

					v735:Destroy()
					v178:RemoveCallback("ServerQTEEnd", "QTEEndedServer")
				end, "QTEEndedServer")

				return
			end

			Network:FireClientConnection(p36, `{ p34.Player.Name }AzureQTEWarning`, "REMOTE_EVENT", s10)
		end)
		p34.Maid:Add(v178)

		return v178
	end
	function t9.sv_OnMeleeHit(_: {[any]: any}, p37, p38) -- line: 510
		for _, v in pairs(p37.State.Constructs) do
			if v.Type == "Vine" and p38 == v.AttachedCharacter then
				v:FireConnection("Release", p38)
			end
		end
	end
	function t9.sv_CreateGolemRig(_: {[any]: any}, p39, _: boolean) -- line: 521
		-- upvalues: Util (copy)
		if not Util:IsAlive(p39 and p39.Rig) then
			warn("he dead")
		end

		local clone = p39.Config.Instances.Golem:Clone()

		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.CanCollide = false
				descendant.Massless = true
				descendant.RootPriority = -10
			end
		end

		clone:PivotTo(p39:GetPivot())
		clone.Parent = p39.Rig
		clone.PrimaryPart.RootJoint.Part0 = p39.Rig.PrimaryPart
		clone.PrimaryPart.RootJoint.Parent = p39.Rig.PrimaryPart
		clone.PrimaryPart:Destroy()

		return clone
	end
	function t9.sv_ToggleAzureVisible(_: {[any]: any}, p40, b2: boolean) -- line: 542
		if not b2 then
			for _, descendant in ipairs(p40.Rig:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					descendant:SetAttribute("OGTransparency", descendant.Transparency)
					descendant.Transparency = 1
				elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("BillboardGui") then
					descendant:SetAttribute("OGEnabled", descendant.Enabled)
					descendant.Enabled = false
				end
			end

			return
		end

		for _, descendant in ipairs(p40.Rig:GetDescendants()) do
			if (descendant:IsA("BasePart") or descendant:IsA("Decal")) and descendant:GetAttribute("OGTransparency") then
				descendant.Transparency = descendant:GetAttribute("OGTransparency")
			elseif (descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("BillboardGui")) and descendant:GetAttribute("OGEnabled") then
				descendant.Enabled = descendant:GetAttribute("OGEnabled")
			end
		end
	end
	function t9.sv_CreateAzureStatue(_: {[any]: any}, p41, cFrame: CFrame) -- line: 567
		-- upvalues: Util (copy)
		local clone = p41.Config.Instances.KillerFlower:Clone()

		clone:PivotTo(cFrame)
		clone.Parent = workspace.Map
		p41:PCallAllClients("AnimateAzureStatue", clone, false)

		local clone2 = p41.Rig:Clone()

		for _, descendant in ipairs(clone2:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true
				descendant.CanCollide = false
				descendant.CanQuery = false
			end
		end

		clone2.PrimaryPart.Anchored = true
		clone2.Parent = workspace.Map

		local v206 = Util:LoadAnimationFromID(clone2, p41.Config.Animations.GolemStateEnter)
		local v207 = Util:LoadAnimationFromID(clone2, p41.Config.Animations.GolemStateIdle)

		v206.Stopped:Once(function() -- line: 587
			-- upvalues: v207 (copy)
			v207:Play()
		end)
		p41.State.FakeAzureStatue = clone2
		v206:Play()

		return clone
	end
	function t9.sv_CreateGolemStatue(_: {[any]: any}, p42, p43) -- line: 596
		local clone = p43:Clone()

		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanQuery = false
				descendant.Material = Enum.Material.Slate
				descendant.Color = Color3.new(0.2, 0.2, 0.2)
			elseif descendant:IsA("Decal") or descendant:IsA("SurfaceAppearance") or descendant:IsA("JointInstance") then
				descendant:Destroy()
			end
		end

		p42.Config.Instances.GolemStatue.SurfaceAppearance:Clone().Parent = clone["Cube.001"]
		clone.Parent = workspace.Map.Ingame

		return clone
	end
	function t9.sv_DestroyAzureStatue(_: {[any]: any}, p44, p45) -- line: 617
		-- upvalues: Debris (copy), Util (copy)
		Debris:AddItem(p45, 1)
		p44:PCallAllClients("AnimateAzureStatue", p45, true)
		p44.Rig:PivotTo(p44.State.FakeAzureStatue:GetPivot())
		p44.State.FakeAzureStatue:Destroy()
		p44.State.FakeAzureStatue = nil

		local v217 = Util:LoadAnimationFromID(p44.Rig, p44.Config.Animations.GolemStateExit)

		v217:Play(0)
		v217.Stopped:Once(function() -- line: 627
			-- upvalues: Util (copy), p44 (copy)
			Util:ToggleAnchored(p44.Rig, "AzureReturn", false)
		end)
		Util:ToggleAnchored(p44.Rig, "AzureReturn", true)
	end
	function t9.sv_DestroyGolemStatue(_: {[any]: any}, _, p47) -- line: 633
		p47:Destroy()
	end

	local function sv_getGolemTransferCooldown(p48) -- line: 637
		return p48.Config.Golem.TransferCooldown or (p48.Config.GolemTransferCooldown or 3)
	end

	local u54 = nil

	local function sv_clearGolemSpawnLock(p49, p50) -- line: 643
		if p50 and p50 ~= p49.Cache.GolemSpawnLockToken then
			return
		end

		if not p49.State.GolemSpawnLocked then
			return
		end

		p49.State.GolemSpawnLocked = nil
		p49.Cache.GolemSpawnLockToken = nil
		p49.AbilitiesDisabled = false
		p49.DisabledAbilities = nil
		p49:PCallLocal("SetGolemSpawnAbilityLocks", false)
	end
	local function sv_startGolemSpawnLock(p51, p52, n8: number, b3: boolean?) -- line: 659
		-- upvalues: u54 (ref)
		if n8 <= 0 then
			if b3 and u54 then
				u54(p51, p52)
			end

			return
		end

		local elapsed = os.clock()

		p51.State.GolemSpawnLocked = true
		p51.Cache.GolemSpawnLockToken = elapsed
		p51:PCallLocal("SetGolemSpawnAbilityLocks", true)
		p51.AbilitiesDisabled = true
		p51.DisabledAbilities = {
			Slash = true,
			Sow = true,
			Blossom = true,
			Grab = true,
			Unravel = true
		}
		task.delay(n8, function() -- line: 680
			-- upvalues: p51 (copy), p52 (copy), elapsed (copy), b3 (copy), u54 (ref)
			if not p51.State or p51.State.ControllingGolem ~= p52 then
				return
			end

			local v737 = p51
			local v738 = elapsed

			if (not v738 or v738 == v737.Cache.GolemSpawnLockToken) and v737.State.GolemSpawnLocked then
				v737.State.GolemSpawnLocked = nil
				v737.Cache.GolemSpawnLockToken = nil
				v737.AbilitiesDisabled = false
				v737.DisabledAbilities = nil
				v737:PCallLocal("SetGolemSpawnAbilityLocks", false)
			end

			if b3 and p51.State and p51.State.ControllingGolem == p52 and u54 then
				u54(p51, p52)
			end
		end)
	end
	local function sv_updateGolemLifetimeDisplay(p53, p54) -- line: 692
		if p54 and (p54.UUID and p54.RemainingLifetime) then
			p53:PCallLocal("UpdateGolemLifetime", p54.UUID, p54.RemainingLifetime)
		end
	end
	local function sv_pauseGolemLifetime(p55, p56) -- line: 698
		if not p56 then
			return
		end

		if p56.LifetimeStartedAt then
			local v233 = os.clock() - p56.LifetimeStartedAt

			p56.RemainingLifetime = math.max((p56.RemainingLifetime or 0) - v233, 0)
			p56.LifetimeStartedAt = nil
		end

		p56.LifetimeToken = (p56.LifetimeToken or 0) + 1

		if p56 and p56.UUID and p56.RemainingLifetime then
			p55:PCallLocal("UpdateGolemLifetime", p56.UUID, p56.RemainingLifetime)
		end
	end

	function u54(p57, p58) -- line: 713
		if not p58 then
			return false
		end

		local v236 = p58.RemainingLifetime or p58.Lifetime

		if not v236 or v236 <= 0 then
			p58:Destroy()

			return false
		end

		p58.RemainingLifetime = v236
		p58.LifetimeStartedAt = os.clock()
		p58.LifetimeToken = (p58.LifetimeToken or 0) + 1

		local LifetimeToken = p58.LifetimeToken

		if p58 and p58.UUID and p58.RemainingLifetime then
			p57:PCallLocal("UpdateGolemLifetime", p58.UUID, p58.RemainingLifetime)
		end

		task.delay(v236, function() -- line: 730
			-- upvalues: p58 (copy), LifetimeToken (copy), p57 (copy)
			if p58.LifetimeToken ~= LifetimeToken then
				return
			end

			if p57.State and p57.State.Golems and p57.State.Golems[p58.UUID] == p58 and p58.BeingControlled then
				p58.RemainingLifetime = 0
				p58:Destroy()
			end
		end)

		return true
	end
	function t9.sv_ControlGolem(_: {[any]: any}, p59, p60, s11: string) -- line: 743
		-- upvalues: u54 (ref), __pcallMethod (copy), Util (copy), __playSound (copy), Sounds (copy), sv_startGolemSpawnLock (copy)
		if p59.State.ControllingGolem then
			return
		end

		local v242 = s11 == "Newborn" or s11 == "EmpoweredNewborn"
		local v243 = p59.Config.GolemSpawn.Windup or 0
		local v244 = v242 and v243 > 0

		if v244 then
			local v245 = p60.RemainingLifetime or p60.Lifetime

			if not v245 or v245 <= 0 then
				p60:Destroy()

				return
			end

			p60.RemainingLifetime = v245
			p60.LifetimeStartedAt = nil
			p60.LifetimeToken = (p60.LifetimeToken or 0) + 1

			if p60 and p60.UUID and p60.RemainingLifetime then
				p59:PCallLocal("UpdateGolemLifetime", p60.UUID, p60.RemainingLifetime)
			end
		elseif not u54(p59, p60) then
			return
		end

		if p60.Statue then
			__pcallMethod("sv_DestroyGolemStatue", p59, p60.Statue)
			p60.Statue = nil
		end

		p60.BeingControlled = true
		Util:GiveStackableAttribute(p59.Rig, "StunnedDisabled", "Golem")
		p59.Config.StatusData = {
			TotalTimeMult = 0.75,
			ExcludeIfAppliedFrom = "Azure"
		}

		local v246 = p59.Rig.PrimaryPart.CFrame * CFrame.new(0, -p59.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
		local v247 = __pcallMethod("sv_CreateAzureStatue", p59, v246)

		p59.State.GolemReturnDummy = {
			Rig = v247,
			CFrame = p59.Rig.PrimaryPart.CFrame
		}

		if v247 then
			p59.Maid:Add(v247)
		end

		__playSound(p59, "GolemAzureLeave", {
			Position = v246.Position
		})

		local v248 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v248.Parent = p59.Rig.PrimaryPart
		Sounds:Play(p59.Config.Sounds.GolemControlled, v248)
		p59.Maid:Add(v247)
		__pcallMethod("sv_ToggleAzureVisible", p59, false)

		local PrimaryPartCFrame = p59.Rig.PrimaryPart.CFrame

		p59:PivotTo(p60.CFrame)

		local Empowered = p60.Empowered
		local v251 = __pcallMethod("sv_CreateGolemRig", p59, s11 == "EmpoweredNewborn")

		if v251 then
			p59.Maid:Add(v251)
		end

		if Empowered then
			local v252 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			})

			v252.Parent = p59.Rig.PrimaryPart
			Sounds:Play(p59.Config.Sounds.GolemEnragedSpawn, v252)

			local v253 = __playSound(p59, "GolemEnragedIdle", {
				Looped = true
			})

			game.Debris:AddItem(v253, p59.Config.Golem.EnragedLifetime)
		end

		p59.State.CurrentGolemRig = v251
		p59.State.ControllingGolem = p60
        p59.Rig:SetAttribute("FBAzureGolemActive", true)
        p59.Rig:SetAttribute("FBAzureGolemTransition", true)
        local transitionRig = p59.Rig
        local transitionToken = (transitionRig:GetAttribute("FBAzureTransitionToken") or 0) + 1
        transitionRig:SetAttribute("FBAzureTransitionToken", transitionToken)
        local function hideGolemShield(effect)
            if effect:IsA("ForceField") and transitionRig:GetAttribute("FBAzureGolemActive") and not transitionRig:GetAttribute("FBAzureGolemTransition") then
                if effect:GetAttribute("FBAzureShieldVisible") == nil then effect:SetAttribute("FBAzureShieldVisible", effect.Visible) end
                effect.Visible = false
            end
        end
        if p59.State.GolemShieldConnection then p59.State.GolemShieldConnection:Disconnect() end
        p59.State.GolemShieldConnection = transitionRig.DescendantAdded:Connect(hideGolemShield)
        p59.Maid:Add(p59.State.GolemShieldConnection)
        task.delay(5, function()
            if transitionRig.Parent and transitionRig:GetAttribute("FBAzureTransitionToken") == transitionToken then
                transitionRig:SetAttribute("FBAzureGolemTransition", false)
                for _, effect in transitionRig:GetDescendants() do hideGolemShield(effect) end
            end
        end)
		p59.Rig:SetAttribute("FootstepOverride", "GolemFootsteps")
		Util:CreateSpeedMultiplier(p59.Player, 0, "AzureGolemControl", if s11 ~= "Control" then p59.Config.GolemSpawn.Windup else 0, true)
		Util:CreateSpeedMultiplier(p59.Player, p59.Config.Golem.WalkspeedMultiplier, "GolemDefaultWalkspeed")
		Util:SetSpeedCap(p59.Rig, "GolemSpeedy", p59.Config.Golem.WalkspeedMultiplier * p59.Config.SprintSpeed + 5)

		local t24 = {
			Slash = p59.Config.Smash.Cooldown,
			Sow = p59.Config.GolemShockwave.Cooldown,
			Blossom = p59.Config.GolemFissure.Cooldown
		}

		p59.Cache.BaseCooldownTicks = {}
		p59.Cache.GolemTimeFlag = os.clock()

		for _, v in ipairs({
			"Slash",
			"Sow",
			"Blossom"
		}) do
			p59.Cache.BaseCooldownTicks[v] = p59:IsOnCooldown(v)

			local v257 = p60.Cooldowns[v] or 0
			local v258 = os.clock() - v257

			p59:SetCooldownOf(v, (math.max(0, (t24[v] or 3) - v258)))
		end

		p59:PCallLocal("ControlGolem", p60.UUID, p60.Empowered, p60.RemainingLifetime, not v244, PrimaryPartCFrame)

		if v242 then
			sv_startGolemSpawnLock(p59, p60, v243, v244)
			p59:PlayVoiceline("CreateGolem", {
				Priority = 2
			})
		else
			p59:SetCooldownOf("Unravel", p59.Config.Golem.TransferCooldown or (p59.Config.GolemTransferCooldown or 3))
		end

		for _, v in pairs(p59.State.RootDistances) do
			v.Origin = p59.Rig.PrimaryPart.Position + Vector3.new(0, -p59.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
		end
	end
	function t9.sv_ReleaseGolem(_, p62, p63) -- line: 854
		-- upvalues: Util (copy), __playSound (copy), __pcallMethod (copy), Sounds (copy)
		if not p62.State.ControllingGolem or p63 ~= p62.State.ControllingGolem then
			return
		end

		p62.Config.StatusData = nil
		Util:RemoveStackableAttribute(p62.Rig, "StunnedDisabled", "Golem")
		Util:GiveInvincible(p62.Rig, "GolemSwitch", p62.Config.Golem.InvulnOnSwitch)
        p62.Rig:SetAttribute("FBAzureTransitionToken", (p62.Rig:GetAttribute("FBAzureTransitionToken") or 0) + 1)
        p62.Rig:SetAttribute("FBAzureGolemTransition", true)
        p62.Rig:SetAttribute("FBAzureGolemActive", false)
        if p62.State.GolemShieldConnection then p62.State.GolemShieldConnection:Disconnect(); p62.State.GolemShieldConnection = nil end
        for _, effect in p62.Rig:GetDescendants() do
            if effect:IsA("ForceField") and effect:GetAttribute("FBAzureShieldVisible") ~= nil then
                effect.Visible = effect:GetAttribute("FBAzureShieldVisible")
                effect:SetAttribute("FBAzureShieldVisible", nil)
            end
        end

		local GolemReturnDummy = p62.State.GolemReturnDummy

		if not GolemReturnDummy then
			warn("oh thats not good")

			return
		end

		p63.CFrame = p62:GetPivot()
		p63.BeingControlled = false

		if p63 then
			if p63.LifetimeStartedAt then
				local v265 = os.clock() - p63.LifetimeStartedAt

				p63.RemainingLifetime = math.max((p63.RemainingLifetime or 0) - v265, 0)
				p63.LifetimeStartedAt = nil
			end

			p63.LifetimeToken = (p63.LifetimeToken or 0) + 1

			if p63 and p63.UUID and p63.RemainingLifetime then
				p62:PCallLocal("UpdateGolemLifetime", p63.UUID, p63.RemainingLifetime)
			end
		end

		Util:SetSpeedCap(p62.Rig, "GolemSpeedy", 223, 0)
		__playSound(p62, "GolemReleased", {
			Position = p63.CFrame.Position
		})
		p62:PlayVoiceline("ReleaseGolem", {
			Priority = 2
		})

		local v266 = __pcallMethod("sv_CreateGolemStatue", p62, p62.State.CurrentGolemRig)

		p62.State.CurrentGolemRig:Destroy()
		p62.State.CurrentGolemRig = nil
		p63.Statue = v266

		local PrimaryPartCFrame = p62.Rig.PrimaryPart.CFrame

		__pcallMethod("sv_DestroyAzureStatue", p62, GolemReturnDummy.Rig)
		p62.State.GolemReturnDummy = nil
		p62.State.ControllingGolem = nil
		p62.Rig:SetAttribute("FootstepOverride", nil)
		Util:CreateSpeedMultiplier(p62.Player, 1, "AzureGolemControl", 0)
		Util:CreateSpeedMultiplier(p62.Player, 1, "GolemDefaultWalkspeed", 0)

		for _, v in ipairs({
			"Slash",
			"Sow",
			"Blossom"
		}) do
			p62:SetCooldownOf(v, (math.max((p62.Cache.BaseCooldownTicks[v] or 0) - (os.clock() - p62.Cache.GolemTimeFlag), 0)))
			p62.Cache.BaseCooldownTicks[v] = p62:IsOnCooldown(v)
		end

		p62.Cache.BaseCooldownTicks = nil
		p62.Cache.GolemTimeFlag = nil
		p62:PCallLocal("ReleaseGolem", p63.UUID, v266, p63.CFrame, p63.RemainingLifetime, PrimaryPartCFrame)

		if p62.State.GolemSpawnLocked then
			p62.State.GolemSpawnLocked = nil
			p62.Cache.GolemSpawnLockToken = nil
			p62.AbilitiesDisabled = false
			p62.DisabledAbilities = nil
			p62:PCallLocal("SetGolemSpawnAbilityLocks", false)
		end

		p62:SetCooldownOf("Unravel", p62.Config.Golem.TransferCooldown or (p62.Config.GolemTransferCooldown or 3))
		__pcallMethod("sv_ToggleAzureVisible", p62, true)

		local v270 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v270.Parent = p62.Rig.PrimaryPart
		Sounds:Play(p62.Config.Sounds.GolemAzureReturn, v270)

		for _, v in pairs(p62.State.RootDistances) do
			v.Origin = p62:GetPivot().Position
		end
	end
	function t9.sv_GrabSurvivor(_: {[any]: any}, p64, p65) -- line: 917
		-- upvalues: Util (copy), __pcallMethod (copy), __playSound (copy), Sounds (copy), Network (copy), RunService (copy), Ragdolls (copy), Statuses (copy), Hitboxes (copy), Actors (copy), TweenService (copy), spawn (copy)
		if p64.State.GrabbingFlag then
			return
		end

		p64.State.GrabbingFlag = true

		local Grab = p64.Config.Grab
		local Actor = Util:GetActor(p65)

		if Actor and Actor.GetPivot then
			Actor:GetPivot()
		else
			p65:GetPivot()
		end

		__pcallMethod("sv_OnMeleeHit", p64, p65)
		Util:CreateSpeedMultiplier(p65, 0, "AzureGrab")
		Util:GiveStackableAttribute(p65, "Airborne", "AzureGrab")
		p65:SetAttribute("AzureGrabbed", true)

		if Actor then
			Actor:DisableAbilities("AzureGrabbing", true)
		end

		local n9 = 0

		for _, child in p65:GetChildren() do
			if child:IsA("BasePart") then
				n9 += child:GetMass()
			end
		end

		__playSound(p64, "Grabbed", {
			Parent = p65.PrimaryPart
		})

		local v281 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v281.Parent = p64.Rig.PrimaryPart
		Sounds:Play(p64.Config.Sounds.Grab, v281)
		p64:PlayVoiceline("GrabHit", {
			Priority = 2
		})
		Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", true)

		local v282 = Util:LoadAnimationFromID(p64.Rig, p64.Config.Animations.GrabThrow, false)
		local v283 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimThrow, false)
		local v284 = Util:LoadAnimationFromID(p64.Rig, p64.Config.Animations.GrabShootSuccess, false)
		local v285 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimSuccess, false)
		local v286 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimIdle, false)
		local v287 = Util:LoadAnimationFromID(p65, p64.Config.Animations.GrabVictimWalk, false)

		v284:Play(0.025)
		v285:Play(0.025)
		p65.Humanoid.PlatformStand = true

		for _, descendant in pairs(p65:GetDescendants()) do
			if descendant:IsA("BasePart") then
				descendant.Massless = true
			end
		end

		p65.PrimaryPart.Massless = true
		Util:ToggleAnchored(p64.Rig, "AzureGrab", true)

		local Weld = Instance.new("Weld")

		Weld.Part0 = p64.Rig.PrimaryPart
		Weld.Part1 = p65.PrimaryPart
		Weld.C0 = CFrame.new(0, 0, 0)
		Weld.Parent = p65.PrimaryPart

		local u291 = false

		v284.Stopped:Once(function() -- line: 979
			-- upvalues: u291 (ref)
			u291 = true
		end)

		while u291 == false and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false and (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() ~= true do
			task.wait()
		end

		Util:ToggleAnchored(p64.Rig, "AzureGrab", false)

		if (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
			p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
			p64.State.GrabbingFlag = false
			Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
			Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

			if Actor then
				Actor:DisableAbilities("AzureGrabbing", false)
			end

			v284:Stop()
			v285:Stop()
			Weld:Destroy()
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			pcall(function() -- line: 1021
				-- upvalues: p65 (copy)
				p65:SetAttribute("AzureGrabbed", nil)
				p65.PrimaryPart.Massless = false
				p65.Humanoid.PlatformStand = false
			end)

			return
		end

		p64.AbilitiesDisabled = false
		p64.DisabledAbilities = {
			Sow = true,
			Blossom = true,
			Unravel = true
		}
		p64.Rig:SetAttribute("MoveAnimationOverwrite", "Grab")
		v286:Play()

		local function u292() -- line: 1040
		end

		local connection = RunService.Heartbeat:Connect(function() -- line: 1041
			-- upvalues: p64 (copy), v286 (copy), v287 (copy)
			local n10 = 0

			pcall(function() -- line: 1042
				-- upvalues: n10 (ref), p64 (copy)
				n10 = p64.Rig.PrimaryPart.AssemblyLinearVelocity.Magnitude
			end)

			if n10 > 0.03 then
				if v286.IsPlaying == true then
					v286:Stop()
				end

				if v287.IsPlaying == false then
					v287:Play()
				end
			else
				if v286.IsPlaying == false then
					v286:Play()
				end

				if v287.IsPlaying == true then
					v287:Stop()
				end
			end
		end)
		local connection2 = RunService.Heartbeat:Connect(function() -- line: 1062
			-- upvalues: Util (copy), p65 (copy), u292 (ref), p64 (copy)
			if Util:IsAlive(p65) ~= true then
				u292()
			end

			if Util:IsAlive(p64.Rig) ~= true then
				u292()
			end
		end)

		function u292() -- line: 1071
			-- upvalues: connection (copy), connection2 (copy), Weld (copy), v286 (copy), v287 (copy), p65 (copy), p64 (copy)
			connection:Disconnect()
			connection2:Disconnect()
			Weld:Destroy()
			v286:Stop()
			v287:Stop()

			if p65 then
				if p65:FindFirstChild("Humanoid") then
					p65.Humanoid.PlatformStand = false
				end

				if p65.PrimaryPart then
					p65.PrimaryPart.Massless = false
				end
			end

			if p64 and p64.Rig then
				p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
			end

			if p64 and p64.DisabledAbilities then
				p64.DisabledAbilities.Sow = nil
				p64.DisabledAbilities.Blossom = nil
				p64.DisabledAbilities.Unravel = nil
			end
		end

		v283:GetMarkerReachedSignal("Throw"):Once(function() -- line: 1091
			-- upvalues: u292 (ref), Ragdolls (copy), p65 (copy), v283 (copy)
			u292()
			Ragdolls.EnableRagdoll(p65)
			v283:Stop()
		end)

		local v295 = Util:CopyTable({
			Volume = 0.35,
			PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
		})

		v295.Parent = p64.Rig.PrimaryPart
		Sounds:Play(p64.Config.Sounds.GrabThrow, v295)
		Network:FireClientConnection(p64.Player, "SetTrackingMousePosition", "REMOTE_EVENT")
		p64:PCallAllClients("OnHomingStart")
		p64:PCallLocal("OnHomingStart")
		p64.State.ThrowRequest = false

		local elapsed = os.clock()

		while os.clock() - elapsed <= p64.Config.Grab.HoldMaxDuration and p64.State.ThrowRequest ~= true and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false and (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() ~= true do
			task.wait()
		end

		p64.State.ThrowRequest = nil
		p64:PCallAllClients("OnHomingStopped")
		p64:PCallLocal("OnHomingStopped")

		if (function() -- line: 140
			-- upvalues: Util (copy), p64 (copy)
			if Util:IsAlive(p64.Rig) and not p64.Rig:GetAttribute("Stunned") then
				return false
			end

			return true
		end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
			p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
			p64.State.GrabbingFlag = false
			Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
			Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

			if Actor then
				Actor:DisableAbilities("AzureGrabbing", false)
			end

			connection:Disconnect()
			connection2:Disconnect()
			Weld:Destroy()
			v286:Stop()
			v287:Stop()
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			pcall(function() -- line: 1149
				-- upvalues: p65 (copy)
				p65:SetAttribute("AzureGrabbed", nil)
				p65.PrimaryPart.Massless = false
				p65.Humanoid.PlatformStand = false
			end)
			pcall(function() -- line: 1154
				-- upvalues: p64 (copy)
				p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
			end)

			return
		end

		local function throw(vector3: Vector3) -- line: 1161
			-- upvalues: p65 (copy), Grab (copy), n9 (ref), p64 (copy), Util (copy), Sounds (copy), __playSound (copy), Statuses (copy), Actor (copy), Ragdolls (copy), Hitboxes (copy), Actors (copy), TweenService (copy), RunService (copy)
			local PrimaryPart = p65.PrimaryPart
			local t26 = {}
			local u743 = vector3 * Grab.ThrowVelocity

			PrimaryPart.AssemblyLinearVelocity = u743

			local elapsed2 = os.clock()
			local connection3 = nil
			local raycastParams = RaycastParams.new()

			raycastParams.FilterDescendantsInstances = { workspace.Players }
			raycastParams.CollisionGroup = "Survivors"
			raycastParams.RespectCanCollide = true

			local BodyVelocity = Instance.new("BodyVelocity", PrimaryPart)

			BodyVelocity.MaxForce = Vector3.new(1, 1, 1) * n9 * 70000
			BodyVelocity.Velocity = u743
			BodyVelocity.P = 10000000000

			local v748 = p64
			local v749 = Util:CopyTable({
				Volume = 0.35,
				PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
			})

			v749.Parent = v748.Rig.PrimaryPart
			Sounds:Play(v748.Config.Sounds.GrabThrow, v749)
			__playSound(p64, "GrabThrown", {
				Parent = p65.PrimaryPart
			})
			p64:PlayVoiceline("GrabThrow", {
				Priority = 2
			})

			local clone = p64.Config.Instances.ThrowTrailVFX:Clone()

			for _, child in ipairs(clone:GetChildren()) do
				child.Parent = p65:FindFirstChild("Torso") or p65.PrimaryPart
				table.insert(t26, child)
			end

			p64:PCallAllClients("OnThrown", p65)

			local function endThrow(vector3_4: Vector3, raycastResult: RaycastResult?) -- line: 1192
				-- upvalues: t26 (copy), p64 (copy), p65 (copy), Grab (copy), Statuses (copy), connection3 (ref), BodyVelocity (copy), Util (copy), Actor (copy), __playSound (copy), Ragdolls (copy), Hitboxes (copy), Actors (copy), TweenService (copy)
				for _, v in ipairs(t26 or {}) do
					v:Destroy()
				end

				p64.State.GrabbingFlag = nil

				if p65 then
					p65:SetAttribute("AzureGrabbed", nil)
				end

				local v960 = Grab.CloseThrowDistance or 20
				local v961 = false

				if raycastResult and p64.Rig and p64.Rig.PrimaryPart then
					v961 = v960 >= (raycastResult.Position - p64.Rig.PrimaryPart.Position).Magnitude
				end

				local v962 = not v961 and 2 or 4

				if v961 then
					Statuses:ApplyStatus(p64.Rig, "Slowness", {
						Level = 2,
						Duration = 2
					})
				end

				Statuses:ApplyStatus(p64.Rig, "Helpless", {
					Level = 1,
					Duration = v962
				})
				task.delay(0.65, function() -- line: 1214
					-- upvalues: p64 (copy)
					p64.AbilitiesDisabled = false
					p64.DisabledAbilities = {}
				end)
				task.delay(v962, function() -- line: 1219
					-- upvalues: p64 (copy)
					p64:PCallLocal("SetGrabAbilityLocks", false)
				end)
				p64:PCallLocal("SetGrabStaminaRegenReduction", false)

				if connection3 then
					connection3:Disconnect()
				end

				if BodyVelocity then
					BodyVelocity:Destroy()
				end

				if Util:IsAlive(p65) then
					Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
					Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

					if Actor then
						Actor:DisableAbilities("AzureGrabbing", false)
					end

					if raycastResult then
						local raycastResultPosition = raycastResult.Position
						local Normal = raycastResult.Normal
						local Instance2 = raycastResult.Instance
						local Unit = vector3_4.Unit
						local Unit2 = Normal.Unit
						local v968 = (Unit - 2 * Unit:Dot(Unit2) * Unit2) / 4

						__playSound(p64, "GrabImpact", {
							RollOffMaxDistance = 300,
							Position = raycastResultPosition
						})

						local clone3 = p64.Config.Instances.SlamVFX:Clone()

						clone3.Parent = workspace.Terrain
						clone3.CFrame = CFrame.new(raycastResultPosition, raycastResultPosition + Normal) * CFrame.Angles(1.5707963267948966, 0, 0)
						game.Debris:AddItem(clone3, 4)
						Util:EmitParticles(clone3)

						local cFrame = CFrame.new(raycastResultPosition + Normal * 2)

						if Actor then
							Actor:PivotTo(cFrame)
						else
							p65:PivotTo(cFrame)
						end

						Ragdolls.AddProfile(p65, {
							Velocity = v968
						})
						Ragdolls.EnableRagdoll(p65, p64.Config.Grab.RagdollDuration)
						p65.PrimaryPart.AssemblyLinearVelocity = v968
						p64:PCallAllClients("OnGroundExplode", raycastResultPosition, Instance2)
						Hitboxes:CreateHitbox(p64.Player, {
							Time = 0.05,
							Knockback = false,
							HitMultiple = true,
							ExecuteOnKill = false,
							Size = Vector3.new(1, 1, 1) * Grab.BlastRadius * 2,
							Shape = Enum.PartType.Ball,
							Damage = function(p66) -- line: 1270
								-- upvalues: p65 (copy), p64 (copy), Actors (copy), Grab (copy), Util (copy), TweenService (copy)
								if p66 == p65 then
									local v1023 = p64

									Actors:IncrementActorStats(v1023.Player, {
										Action = "Threw Survivor",
										RewardType = "EasyKillerAction"
									})

									return Grab.Damage
								end

								if tostring(p66.Parent) == "Survivors" then
									local v1024 = p64

									Actors:IncrementActorStats(v1024.Player, {
										Action = "Threw Survivor into Survivor",
										RewardType = "EasyKillerAction"
									})
								end

								local Actor2 = Util:GetActor(p66)
								local v1026 = if not Actor2 or not Actor2.GetPivot then p66:GetPivot() else Actor2:GetPivot()
								local Magnitude = (p64:GetPivot().Position - v1026.Position).Magnitude
								local Value = TweenService:GetValue(math.clamp(1 - Magnitude / Grab.BlastRadius, 0, 1), Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

								return Grab.Damage * Value
							end,
							CFrame = CFrame.new(raycastResultPosition),
							Connections = {
								Hit = function(p67) -- line: 1292
									-- upvalues: p65 (copy), Util (copy), p64 (copy), Grab (copy), Ragdolls (copy)
									if p67 == p65 then
										return
									end

									local Actor3 = Util:GetActor(p67)
									local Unit3 = (((if not Actor3 or not Actor3.GetPivot then p67:GetPivot() else Actor3:GetPivot())).Position - p64:GetPivot().Position).Unit
									local v1032 = (Vector3.new(Unit3.X, 0, Unit3.Z) + Vector3.new(0, 0.6000000238418579, 0)) * Grab.KnockbackPower

									p67.PrimaryPart.AssemblyLinearVelocity = v1032
									Ragdolls.AddProfile(p67, {
										Velocity = v1032
									})
									Ragdolls.EnableRagdoll(p67, p64.Config.Grab.RagdollDuration)
								end
							}
						})
					end
				end

				p64:PCallAllClients("OnThrowEnded", p65)
			end

			local elapsed3 = os.clock()

			connection3 = RunService.Heartbeat:Connect(function(dt) -- line: 1319
				-- upvalues: Util (copy), p65 (copy), p64 (copy), elapsed2 (copy), endThrow (copy), u743 (ref), Grab (copy), PrimaryPart (copy), elapsed3 (copy), raycastParams (copy), BodyVelocity (copy)
				if not Util:IsAlive(p65) or (not Util:IsAlive(p64.Rig) or not (os.clock() - elapsed2 < 3)) then
					endThrow(u743)

					return
				end

				u743 -= Vector3.new(0, 1, 0) * workspace.Gravity * Grab.GravityCoefficient * dt

				local v972 = u743 * dt * 2

				if v972.Magnitude < 2 then
					v972 = u743.Unit * 5

					if v972 ~= v972 then
						endThrow(u743)

						return
					end
				end

				local _ = PrimaryPart.Position + v972
				local v974 = os.clock() - elapsed3
				local raycastResult = workspace:Raycast(PrimaryPart.Position, v972, raycastParams)

				if v974 > 0.2 and not raycastResult then
					raycastResult = workspace:Raycast(PrimaryPart.Position, Vector3.new(-0, -3.4000000953674316, -0), raycastParams)
				end

				if raycastResult then
					endThrow(u743, raycastResult)

					return
				end

				BodyVelocity.Velocity = u743
			end)
		end

		spawn(function() -- line: 1349
			-- upvalues: v282 (copy), v283 (copy), Util (copy), p64 (copy), p65 (copy), Actor (copy), connection (copy), connection2 (copy), Weld (copy), v286 (copy), v287 (copy), Network (copy), throw (copy)
			v282:Play()
			v283:Play()

			local u755 = false

			v283:GetMarkerReachedSignal("Throw"):Once(function() -- line: 1354
				-- upvalues: u755 (ref)
				u755 = true
			end)

			while u755 == false and Util:IsAlive(p64.Rig) ~= false and Util:IsAlive(p65) ~= false do
				local v756 = p64

				if (function() -- line: 140
					-- upvalues: Util (copy), v756 (copy)
					if Util:IsAlive(v756.Rig) and not v756.Rig:GetAttribute("Stunned") then
						return false
					end

					return true
				end)() == true then
					break
				end

				task.wait()
			end

			local v757 = p64

			if (function() -- line: 140
				-- upvalues: Util (copy), v757 (copy)
				if Util:IsAlive(v757.Rig) and not v757.Rig:GetAttribute("Stunned") then
					return false
				end

				return true
			end)() or (Util:IsAlive(p64.Rig) == false or Util:IsAlive(p65) == false) then
				p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownMiss)
				p64.State.GrabbingFlag = false
				Util:CreateSpeedMultiplier(p65, 1, "AzureGrab", 0)
				Util:RemoveStackableAttribute(p65, "Airborne", "AzureGrab")

				if Actor then
					Actor:DisableAbilities("AzureGrabbing", false)
				end

				connection:Disconnect()
				connection2:Disconnect()
				Weld:Destroy()
				v286:Stop()
				v287:Stop()
				v282:Stop()
				v283:Stop()
				Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
				p64.AbilitiesDisabled = false
				p64.DisabledAbilities = {}
				pcall(function() -- line: 1399
					-- upvalues: p65 (copy)
					p65:SetAttribute("AzureGrabbed", nil)
					p65.PrimaryPart.Massless = false
					p65.Humanoid.PlatformStand = false
				end)
				pcall(function() -- line: 1404
					-- upvalues: p64 (copy)
					p64.Rig:SetAttribute("MoveAnimationOverwrite", nil)
				end)

				return
			end

			local v758 = p64.State.MousePosition or p64:GetPivot().LookVector

			Network:FireClientConnection(p64.Player, "SetTrackingMousePosition", "REMOTE_EVENT", v758)
			Network:FireClientConnection(p64.Player, "DisableSprintingSV", "REMOTE_EVENT", "AzureGrab", false)
			p64.AbilitiesDisabled = false
			p64.DisabledAbilities = {}
			p64:PCallLocal("SetGrabAbilityLocks", false)
			p64:PCallLocal("SetGrabStaminaRegenReduction", false)
			p64.State.GrabbingFlag = nil
			task.defer(function() -- line: 1442
				-- upvalues: p64 (copy), throw (copy), v758 (copy)
				p64:SetCooldownOf("Grab", p64.Config.Grab.CooldownSuccess)
				throw(v758)
			end)
		end)
	end
	function t9.sv_MissGrab(_, p69) -- line: 1449
		-- upvalues: Util (copy)
		p69:SetCooldownOf("Grab", p69.Config.Grab.CooldownMiss)
		Util:CreateSpeedMultiplier(p69.Rig, p69.Config.Grab.MissSlowness, "AzureGrabMissed", p69.Config.Grab.MissSlownessDuration)
	end
	function t9.sv_UpdateFlowers(_: {[any]: any}, p70, p71, n11: number) -- line: 1455
		p70:PCallAllClients("UpdateFlowers", p71, n11)
	end
else
	local function getRandomRotationCF(n12: number) -- line: 1460
		return CFrame.Angles(math.rad((Random.new():NextNumber(-n12, n12))), math.rad((Random.new():NextNumber(-n12, n12))), (math.rad((Random.new():NextNumber(-n12, n12)))))
	end
	local function getRandomScaleVector(n13: number) -- line: 1464
		local v306 = n13 or 0.25

		return (Vector3.new(Random.new():NextNumber(1 - v306, v306 + 1), Random.new():NextNumber(1 - v306, v306 + 1), Random.new():NextNumber(1 - v306, v306 + 1)))
	end
	local function getAbilityIcon(s12: string) -- line: 1469
		-- upvalues: v30 (copy)
		local v308 = v30 and v30:FindFirstChild("PlayerGui")
		local v309 = v308 and v308:FindFirstChild("MainUI")
		local v310 = v309 and v309:FindFirstChild("AbilityContainer")

		return v310 and v310:FindFirstChild(s12)
	end
	local function setAbilityCount(p72, s13: string, n14: number, n15: number) -- line: 1477
		-- upvalues: v30 (copy)
		local v315 = v30 and v30:FindFirstChild("PlayerGui")
		local v316 = v315 and v315:FindFirstChild("MainUI")
		local v317 = v316 and v316:FindFirstChild("AbilityContainer")
		local v318 = v317 and v317:FindFirstChild(s13)
		local v319 = v318 and v318:FindFirstChild("Charges")

		if not v319 then
			return
		end

		p72.Cache.AbilityCountTextColors = p72.Cache.AbilityCountTextColors or {}

		if not p72.Cache.AbilityCountTextColors[s13] then
			p72.Cache.AbilityCountTextColors[s13] = v319.TextColor3
		end

		local v320 = math.min(n14, n15)

		v319.Text = not (v320 > 0) and "" or tostring(v320)
		v319.TextColor3 = if not (n15 <= v320) then p72.Cache.AbilityCountTextColors[s13] else Color3.fromRGB(255, 70, 70)
	end
	local function setAbilityIconVisible(p73, s14: string, b4: boolean) -- line: 1494
		-- upvalues: v30 (copy)
		local v324 = v30 and v30:FindFirstChild("PlayerGui")
		local v325 = v324 and v324:FindFirstChild("MainUI")
		local v326 = v325 and v325:FindFirstChild("AbilityContainer")
		local v327 = v326 and v326:FindFirstChild(s14)

		if not v327 then
			return
		end

		p73.Cache.HiddenAbilityIconSizes = p73.Cache.HiddenAbilityIconSizes or {}

		local HiddenAbilityIconSizes = p73.Cache.HiddenAbilityIconSizes

		if b4 then
			if HiddenAbilityIconSizes[s14] then
				v327.Size = HiddenAbilityIconSizes[s14]
				HiddenAbilityIconSizes[s14] = nil
			end

			v327.Visible = true

			return
		end

		if not HiddenAbilityIconSizes[s14] then
			HiddenAbilityIconSizes[s14] = v327.Size
		end

		v327.Visible = false
		v327.Size = UDim2.fromScale(0, 0)
	end
	local function updateConstructCounters(p74) -- line: 1518
		-- upvalues: setAbilityCount (copy), getConstructLimit (copy)
		local v330 = p74.State.ConstructCounts or {}

		setAbilityCount(p74, "Sow", v330.GroundBulb or 0, (getConstructLimit(p74, "GroundBulb")))
		setAbilityCount(p74, "Blossom", v330.Vine or 0, (getConstructLimit(p74, "Vine")))
	end
	local function getGolemLifetimeBarData(p75) -- line: 1525
		local Golems = p75.State.Golems

		if not Golems then
			return nil
		end

		local v333 = p75.State.ControllingGolem or p75.State.SelectedGolem
		local v334 = v333 and Golems[v333]

		if v334 then
			return v334
		end

		for _, v in pairs(Golems) do
			return v
		end

		return nil
	end
	local function updateGolemLifetimeBar(p76) -- line: 1544
		local Unravel = p76.Behavior.Abilities.Unravel
		local Golems = p76.State.Golems
		local v340, g344

		if not Golems then
			v340 = nil
		else
			local v341 = p76.State.ControllingGolem or p76.State.SelectedGolem

			v340 = v341 and Golems[v341]

			if v340 then
			else
				g344 = nil

				for _, v in pairs(Golems) do
					v340 = v
					g344 = true

					if g344 then
						break
					end
				end

				if not g344 then
					v340 = nil
				end
			end
		end

		g344 = false

		if not v340 or not v340.Lifetime or not v340.RemainingLifetime then
			Unravel.ChargeDuration = nil
			Unravel.CurrentRecharge = nil
			Unravel.RechargeInverted = nil
			Unravel.RechargePaused = nil

			return
		end

		local v345 = math.clamp(v340.RemainingLifetime, 0, v340.Lifetime)

		if p76.State.ControllingGolem and v340.LifetimeStartedAt then
			v345 = math.max(v345 - (os.clock() - v340.LifetimeStartedAt), 0)
		end

		Unravel.ChargeDuration = v340.Lifetime
		Unravel.CurrentRecharge = math.clamp(v340.Lifetime - v345, 0, v340.Lifetime)
		Unravel.RechargeInverted = true
		Unravel.RechargePaused = not p76.State.ControllingGolem or not v340.LifetimeStartedAt
	end

	function t9.lcl_DenyBuild(_: {[any]: any}, p77, _: string) -- line: 1566
		-- upvalues: Util (copy), __playSound (copy)
		Util:CreateWarning("AzureBuildNo", "Move further away from your other plants.")
		__playSound(p77, "BuildDenied", {
			Parent = workspace
		})
	end
	function t9.lcl_SetGolemSpawnAbilityLocks(_: {[any]: any}, _, b5: boolean) -- line: 1571
		-- upvalues: Util (copy)
		task.defer(function() -- line: 1572
			-- upvalues: Util (copy), b5 (copy)
			for _, v in ipairs({
				"Slash",
				"Sow",
				"Blossom",
				"Unravel"
			}) do
				Util:ToggleLockForAbilityIcon(v, "GolemSpawn", b5)
			end
		end)
	end
	function t9.lcl_SetGrabAbilityLocks(_: {[any]: any}, _, b6: boolean) -- line: 1579
		-- upvalues: Util (copy)
		task.defer(function() -- line: 1580
			-- upvalues: Util (copy), b6 (copy)
			for _, v in ipairs({
				"Slash",
				"Sow",
				"Blossom",
				"Unravel"
			}) do
				Util:ToggleLockForAbilityIcon(v, "AzureGrab", b6)
			end
		end)
	end
	function t9.lcl_SetGrabStaminaRegenReduction(_: {[any]: any}, p80, b7: boolean) -- line: 1588
		-- upvalues: Sprinting (copy)
		if b7 then
			if p80.Cache.AzureGrabStaminaGain == nil then
				p80.Cache.AzureGrabStaminaGain = Sprinting.StaminaGain or 20
			end

			Sprinting.StaminaGain = p80.Cache.AzureGrabStaminaGain * 0.25
		elseif p80.Cache.AzureGrabStaminaGain ~= nil then
			Sprinting.StaminaGain = p80.Cache.AzureGrabStaminaGain
			p80.Cache.AzureGrabStaminaGain = nil
		end

		if not b7 then
			p80.Cache.AzureGrabConnected = nil
		end
	end
	function t9.lcl_RegisterSeeker(_: {[any]: any}, p81, t33: {[any]: any}) -- line: 1603
		-- upvalues: v29 (copy)
		p81.State.ActiveSeekers = p81.State.ActiveSeekers or {}

		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = true
		Part.CanTouch = true
		Part.Transparency = not v29 and 1 or 0.9
		Part.Size = Vector3.new(8, 8, 8)
		Part.Anchored = true
		Part.Name = "SeekerHoverHitbox"
		Part.Parent = workspace.Map.Ingame
		Part.Shape = Enum.PartType.Ball
		Part.CFrame = t33.CFrame
		Part:SetAttribute("UUID", t33.UUID)
		p81.State.ActiveSeekers[t33.UUID] = {
			Selectable = false,
			HoverHitbox = Part
		}
	end
	function t9.lcl_UnregisterSeeker(_: {[any]: any}, p82, t35: {[any]: any}) -- line: 1622
		p82.State.ActiveSeekers = p82.State.ActiveSeekers or {}

		local v365 = p82.State.ActiveSeekers[t35.UUID]

		if v365 then
			v365.HoverHitbox:Destroy()
			table.clear(v365)
			p82.State.ActiveSeekers[t35.UUID] = nil
		end
	end
	function t9.lcl_CreateGolemStatueHighlight(_: {[any]: any}, _, p84) -- line: 1632
		local Highlight = Instance.new("Highlight")

		Highlight.FillTransparency = 0.9
		Highlight.OutlineTransparency = 0.7
		Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		Highlight.FillColor = Color3.new(0.341176, 0.12549, 0.384314)
		Highlight.Parent = p84

		return Highlight
	end
	function t9.lcl_ToggleStatueHighlight(_: {[any]: any}, _, p86, b8: boolean) -- line: 1643
		p86.FillTransparency = not b8 and 0.9 or 0.1
		p86.OutlineTransparency = not b8 and 0.7 or 0.1
		p86.FillColor = if not b8 then Color3.new(0.341176, 0.12549, 0.384314) else Color3.new(0.701961, 0, 1)
	end
	function t9.lcl_CreateGolem(_: {[any]: any}, p87, t39: {[any]: any}) -- line: 1649
		-- upvalues: v29 (copy), updateGolemLifetimeBar (copy), Util (copy), TweenService (copy)
		if not p87.State.Golems then
			return
		end

		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = true
		Part.CanTouch = true
		Part.Transparency = not v29 and 1 or 0.9
		Part.Size = Vector3.new(8, 8, 8)
		Part.Anchored = true
		Part.Name = "GolemHoverHitbox"
		Part.Parent = workspace.Map.Ingame
		Part.Shape = Enum.PartType.Ball
		Part.CFrame = t39.CFrame
		Part:SetAttribute("UUID", t39.UUID)
		p87.State.Golems[t39.UUID] = {
			Selectable = false,
			HoverHitbox = Part,
			Lifetime = t39.Lifetime,
			RemainingLifetime = t39.RemainingLifetime or t39.Lifetime
		}
		updateGolemLifetimeBar(p87)
		p87.Animations.GolemSpawn:Play()
		Util:ApplyCameraShake(0.25, 4.8)
		p87.Behavior:EnableStomping(p87)

		local MassInfectionShockwaveVignette = p87.Config.Instances.MassInfectionShockwaveVignette
		local v379 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v379.Name = "AZURELONGSHINE"
		v379.Parent = p87.Player.PlayerGui

		local ImageLabel = v379:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(4.8, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(4.8, function() -- line: 1691
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(5.8, function() -- line: 1698
				-- upvalues: v379 (copy)
				v379:Destroy()
			end)
		end
	end
	function t9.lcl_UpdateGolemLifetime(_: {[any]: any}, p88, p89, n16: number?) -- line: 1704
		-- upvalues: updateGolemLifetimeBar (copy)
		local v385 = p88.State.Golems and p88.State.Golems[p89]

		if not v385 then
			return
		end

		v385.RemainingLifetime = n16

		if p89 == p88.State.ControllingGolem then
			v385.LifetimeStartedAt = os.clock()
		else
			v385.LifetimeStartedAt = nil
		end

		updateGolemLifetimeBar(p88)
	end
	function t9.lcl_DestroyGolem(_, p91, p92) -- line: 1717
		-- upvalues: __pcallMethod (copy), TweenService (copy)
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p91, false)

		local v389 = p91.State.Golems[p92]

		if not v389 then
			return
		end

		if v389.HoverHitbox then
			v389.HoverHitbox:Destroy()
		end

		if v389.Highlight then
			v389.Highlight:Destroy()
			v389.Highlight = nil
		end

		p91.State.Golems[p92] = nil
		table.clear(v389)

		if not next(p91.State.Golems) then
			p91.Behavior.Abilities.Unravel.ChargeDuration = nil
			p91.Behavior.Abilities.Unravel.CurrentRecharge = nil
			p91.Behavior.Abilities.Unravel.RechargeInverted = nil
			p91.Behavior.Abilities.Unravel.RechargePaused = nil
		end

		local MassInfectionShockwaveVignette = p91.Config.Instances.MassInfectionShockwaveVignette
		local v391 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v391.Name = "AZUREQUICKSHINE"
		v391.Parent = p91.Player.PlayerGui

		local ImageLabel = v391:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1754
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1761
				-- upvalues: v391 (copy)
				v391:Destroy()
			end)
		end
	end
	function t9.lcl_ControlGolem(_: {[any]: any}, p93, p94, p95, n17: number?, b9: boolean?, cFrame: CFrame?) -- line: 1768
		-- upvalues: Util (copy), setAbilityIconVisible (copy), Sprinting (copy), TweenService (copy), RunService (copy), updateGolemLifetimeBar (copy)
		local v400 = p93.State.Golems[p94]

		if not v400 then
			return
		end

		v400.RemainingLifetime = n17 or v400.RemainingLifetime
		v400.LifetimeStartedAt = if b9 ~= false then os.clock() else nil
		v400.Statue = nil

		if v400.Highlight then
			v400.Highlight:Destroy()
			v400.Highlight = nil
		end

		if not p95 then
			p93.Behavior.Abilities.Unravel.Name = "Burrowing"
		else
			Util:ToggleLockForAbilityIcon("Unravel", "PowerGolem", true)
		end

		p93.Behavior.Abilities.Slash.Name = "Pummeling"
		p93.Behavior.Abilities.Sow.Name = "Blooming"
		p93.Behavior.Abilities.Blossom.Name = "Unearthing"
		setAbilityIconVisible(p93, "Grab", false)
		Util:ToggleLockForAbilityIcon("Grab", "Golem", true)
		p93.Cache.CachedStaminaData = {
			Stamina = Sprinting.Stamina,
			MaxStamina = Sprinting.MaxStamina
		}
		p93.Cache.LastStamina = Sprinting.Stamina

		local Stamina = p93.Config.Golem.Stamina
		local v402 = v400.LastStamina or 40
		local v403 = v400.LastExited or 0
		local v404 = math.clamp(v402 + (os.clock() - v403) * p93.Config.Golem.StaminaGainIdle, 0, Stamina)

		Sprinting.MaxStamina = Stamina
		Sprinting.Stamina = v404

		if cFrame == nil then
			local v405 = Util:CreateCameraOffset(p93.Rig, Vector3.new(0, 0, 0), "Golem")

			TweenService:Create(v405, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = Vector3.new(0, 4, 0)
			}):Play()
		else
			local v406 = cFrame.Position + Vector3.new(0, 1.5, 0)
			local v407 = Util:CreateCameraOffset(p93.Rig, Vector3.new(0, 0, 0), "Golem")
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Value = 0
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play()

			local connection = nil

			connection = RunService.RenderStepped:Connect(function(_: number) -- line: 1820
				-- upvalues: NumberValue (copy), v406 (copy), p93 (copy), v407 (copy), connection (ref)
				local NumberValueValue = NumberValue.Value
				local v765 = v406

				v407.Value = (p93.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(v765):Lerp(Vector3.new(0, 4, 0), NumberValue.Value)

				if NumberValueValue >= 1 then
					connection:Disconnect()
				end
			end)
		end

		local MassInfectionShockwaveVignette = p93.Config.Instances.MassInfectionShockwaveVignette
		local v411 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v411.Name = "AZUREQUICKSHINE"
		v411.Parent = p93.Player.PlayerGui

		local ImageLabel = v411:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1847
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1854
				-- upvalues: v411 (copy)
				v411:Destroy()
			end)
		end

		p93.State.ControllingGolem = p94
		p93.AnimationType = "Golem"
		updateGolemLifetimeBar(p93)
	end
	function t9.lcl_ReleaseGolem(_: {[any]: any}, p96, p97, p98, p99, n19: number?, cFrame: CFrame?) -- line: 1864
		-- upvalues: __pcallMethod (copy), Sprinting (copy), Util (copy), TweenService (copy), RunService (copy), v30 (copy), updateGolemLifetimeBar (copy)
		local v420 = p96.State.Golems[p97]

		if not v420 then
			return
		end

		v420.HoverHitbox.CFrame = p99
		v420.Statue = p98
		v420.Highlight = __pcallMethod("lcl_CreateGolemStatueHighlight", p96, p98)
		v420.RemainingLifetime = n19 or v420.RemainingLifetime
		v420.LifetimeStartedAt = nil
		v420.LastExited = os.clock()
		v420.LastStamina = Sprinting.Stamina
		p96.Behavior.Abilities.Unravel.Name = "Inflorescence"
		p96.Behavior.Abilities.Slash.Name = "Perforating"
		p96.Behavior.Abilities.Sow.Name = "Seeker Bulb"
		p96.Behavior.Abilities.Blossom.Name = "Stigmatize"

		local v421 = p96.Cache.CachedStaminaData or {}
		local v422 = v421.MaxStamina or p96.Config.MaxStamina
		local v423 = math.clamp(v421.Stamina or (p96.Cache.LastStamina or v422), 0, v422)

		Sprinting.MaxStamina = v422
		Sprinting.Stamina = v423

		if cFrame == nil then
			local v424 = Util:CreateCameraOffset(p96.Rig, Vector3.new(0, 4, 0), "Golem", 0.75)

			TweenService:Create(v424, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Value = Vector3.new(0, 0, 0)
			}):Play()
		else
			local v425 = cFrame.Position + Vector3.new(0, 1.5, 0)
			local v426 = Util:CreateCameraOffset(p96.Rig, Vector3.new(0, 0, 0), "Golem")
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Value = 0
			TweenService:Create(NumberValue, TweenInfo.new(0.75), {
				Value = 1
			}):Play()

			local connection = nil

			connection = RunService.RenderStepped:Connect(function(_: number) -- line: 1901
				-- upvalues: NumberValue (copy), v425 (copy), p96 (copy), v426 (copy), connection (ref)
				local NumberValueValue = NumberValue.Value
				local v768 = v425 + Vector3.new(0, 4, 0)

				v426.Value = (p96.Rig.PrimaryPart.CFrame * CFrame.new(0, 1.5, 0)):PointToObjectSpace(v768):Lerp(Vector3.new(0, 0, 0), NumberValue.Value)

				if NumberValueValue >= 1 then
					connection:Disconnect()
				end
			end)
		end

		Util:ToggleLockForAbilityIcon("Grab", "Golem", false)

		local v429 = v30 and v30:FindFirstChild("PlayerGui")
		local v430 = v429 and v429:FindFirstChild("MainUI")
		local v431 = v430 and v430:FindFirstChild("AbilityContainer")
		local v432 = v431 and v431:FindFirstChild("Grab")

		if v432 then
			p96.Cache.HiddenAbilityIconSizes = p96.Cache.HiddenAbilityIconSizes or {}

			local HiddenAbilityIconSizes = p96.Cache.HiddenAbilityIconSizes

			if HiddenAbilityIconSizes.Grab then
				v432.Size = HiddenAbilityIconSizes.Grab
				HiddenAbilityIconSizes.Grab = nil
			end

			v432.Visible = true
		end

		p96.State.ControllingGolem = nil
		p96.AnimationType = nil
		updateGolemLifetimeBar(p96)

		local MassInfectionShockwaveVignette = p96.Config.Instances.MassInfectionShockwaveVignette
		local v435 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

		v435.Name = "AZUREQUICKSHINE"
		v435.Parent = p96.Player.PlayerGui

		local ImageLabel = v435:FindFirstChildOfClass("ImageLabel")

		if MassInfectionShockwaveVignette then
			ImageLabel.ImageTransparency = 1
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 0.9
			}):Play()
			task.delay(0.2, function() -- line: 1938
				-- upvalues: TweenService (copy), ImageLabel (copy)
				TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
					ImageTransparency = 1
				}):Play()
			end)
			task.delay(1, function() -- line: 1945
				-- upvalues: v435 (copy)
				v435:Destroy()
			end)
		end
	end
	function t9.lcl_OnHomingStopped(_, p101) -- line: 1951
		p101.LookFlag = nil
		p101.Cache.HomingInstances = nil
	end
	function t9.lcl_OnHomingStart(_, p103) -- line: 1964
		-- upvalues: Util (copy), TweenService (copy), RunService (copy)
		local Attachment = Instance.new("Attachment", p103.Rig.PrimaryPart)
		local clone = p103.Config.Instances.HomingLooker:Clone()

		clone.Attachment0 = Attachment
		clone.CFrame = p103.Rig.PrimaryPart.CFrame
		clone.Parent = p103.Rig.PrimaryPart

		local v443 = Util:CreateFOVMultiplier(p103.Player, 1, "ScopeAzure")

		TweenService:Create(v443, TweenInfo.new(1.2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Value = 0.75
		}):Play()
		p103.LookFlag = true
		p103.Rig.Humanoid.AutoRotate = false
		p103.Rig:SetAttribute("DirectionalMovementDisabled", true)
		task.spawn(function() -- line: 1976
			-- upvalues: Util (copy), p103 (copy), TweenService (copy), RunService (copy), clone (copy), v443 (copy), Attachment (copy)
			local v769 = Util:CreateCameraOffset(p103.Rig, Vector3.new(0, 0, 0), "AzureGrabAiming")

			TweenService:Create(v769, TweenInfo.new(0.3), {
				Value = Vector3.new(2.5, 1, 0)
			}):Play()
			RunService:BindToRenderStep("AzureCameraUpdate", Enum.RenderPriority.Camera.Value + 2, function() -- line: 1980
				-- upvalues: clone (copy), p103 (copy)
				local LookVector = workspace.CurrentCamera.CFrame.LookVector
				local vector3 = Vector3.new(LookVector.X, 0, LookVector.Z)

				if vector3 ~= vector3 then
					return
				end

				clone.CFrame = CFrame.new(p103.Rig.PrimaryPart.Position, p103.Rig.PrimaryPart.Position + vector3)
			end)

			while p103.LookFlag do
				RunService.Heartbeat:Wait()
			end

			TweenService:Create(v769, TweenInfo.new(0.3), {
				Value = Vector3.new(0, 0, 0)
			}):Play()
			TweenService:Create(v443, TweenInfo.new(0.3), {
				Value = 1
			}):Play()
			task.delay(0.3, function() -- line: 1997
				-- upvalues: v769 (copy), v443 (copy)
				v769:Destroy()
				v443:Destroy()
			end)
			RunService:UnbindFromRenderStep("AzureCameraUpdate")
			Attachment:Destroy()
			clone:Destroy()
			p103.Rig.Humanoid.AutoRotate = true
			p103.Rig:SetAttribute("DirectionalMovementDisabled", nil)
		end)
	end
	function t9.lcl_InitHomingUI(_: {[any]: any}, _, p105) -- line: 2009
		-- upvalues: TweenService (copy)
		local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		for _, descendant in pairs(p105:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				local t44 = {
					ImageTransparency = descendant.ImageTransparency
				}

				descendant.ImageTransparency = 1
				TweenService:Create(descendant, tweenInfo, t44):Play()
			elseif descendant:IsA("TextLabel") then
				local t45 = {
					TextTransparency = descendant.TextTransparency,
					TextStrokeTransparency = descendant.TextStrokeTransparency
				}

				descendant.TextTransparency = 1
				descendant.TextStrokeTransparency = 1
				TweenService:Create(descendant, tweenInfo, t45):Play()
			end
		end
	end
	function t9.lcl_UpdateHomingUI(_: {[any]: any}, _, p107, p108) -- line: 2032
		local v456 = math.clamp(p108, 0, 1)
		local RingFrame = p107.RingFrame
		local LeftFill = RingFrame.LeftClip.LeftFill
		local RightFill = RingFrame.RightClip.RightFill
		local UIGradient = LeftFill.UIGradient
		local UIGradient2 = RightFill.UIGradient
		local v462 = v456 * 360

		if v456 <= 0 then
			LeftFill.Visible = false
			RightFill.Visible = false

			return
		end

		RightFill.Visible = true

		if v462 <= 180 then
			LeftFill.Visible = false
			UIGradient2.Enabled = true
			UIGradient2.Rotation = v462

			return
		end

		UIGradient2.Enabled = true
		UIGradient2.Rotation = 180
		LeftFill.Visible = true
		UIGradient.Enabled = true
		UIGradient.Rotation = v462
	end
	function t9.lcl_DestroyHomingUI(_: {[any]: any}, _, p110) -- line: 2065
		-- upvalues: TweenService (copy)
		local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		for _, descendant in pairs(p110:GetDescendants()) do
			if descendant:IsA("ImageLabel") then
				TweenService:Create(descendant, tweenInfo, {
					ImageTransparency = 1
				}):Play()
			elseif descendant:IsA("TextLabel") then
				TweenService:Create(descendant, tweenInfo, {
					TextTransparency = 1,
					TextStrokeTransparency = 1
				}):Play()
			end
		end

		game.Debris:AddItem(p110, 0.6)
	end
	function t9.lcl_StartMouseTracking(_, p112) -- line: 2077
		-- upvalues: getTrajectoryPoints (copy), spawn (copy)
		local Attachment = Instance.new("Attachment")
		local Attachment2 = Instance.new("Attachment")
		local clone = p112.Config.Instances.TrajectoryBeam:Clone()
		local clone4 = p112.Config.Instances.TrajectoryTarget:Clone()
		local Grab = p112.Config.Grab
		local ThrowVelocity = Grab.ThrowVelocity
		local v477 = workspace.Gravity * Grab.GravityCoefficient
		local raycastParams = RaycastParams.new()

		raycastParams.RespectCanCollide = true
		raycastParams.CollisionGroup = "Killers"
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = workspace.Players:GetDescendants()
		Attachment2.Parent = workspace.Terrain
		clone.Parent = workspace.Map.Ingame
		clone4.Parent = workspace.Map.Ingame
		clone.Attachment0 = Attachment
		clone.Attachment1 = Attachment2

		local n21 = 0
		local t48 = {}

		for _, descendant in ipairs(p112.Rig:GetDescendants()) do
			if descendant:IsA("BasePart") then
				table.insert(t48, descendant)
			end
		end

		local n22 = 0

		while p112.State and p112.State.TrackingMousePosition do
			if not p112.State.MousePosition then
				task.wait()
			else
				local v484 = p112.State.GrabbedRoot or p112.Rig.PrimaryPart
				local CFrame2 = v484.CFrame
				local v486 = (p112.State.MousePosition or Vector3.new(0, 0, 1)).Unit * ThrowVelocity
				local _, v488, v489, v490, v491 = getTrajectoryPoints(Vector3.new(0, 1, 0) * -v477, v486, CFrame2.Position, raycastParams)
				local v492 = math.clamp(n21 * 2, 0, (math.max(0, 0.75 - n22)))

				if v492 > 0 then
					for _, _ in t48 do
					end
				end

				n22 += v492
				Attachment.Parent = v484
				clone.CurveSize0 = v488
				clone.CurveSize1 = v489
				Attachment.CFrame = Attachment.Parent.CFrame:inverse() * v490
				Attachment2.CFrame = Attachment2.Parent.CFrame:inverse() * v491
				clone4:PivotTo(v491)
				n21 = task.wait()
			end
		end

		spawn(function() -- line: 2141
			-- upvalues: t48 (copy)
			for _ = 1, 16 do
				for _, _ in t48 do
				end

				task.wait()
			end
		end)
		Attachment:Destroy()
		Attachment2:Destroy()
		clone:Destroy()
		clone4:Destroy()
	end
	function t9.cl_UpdateFlowers(_: {[any]: any}, p113, p114, n23: number) -- line: 2156
		-- upvalues: TweenService (copy)
		local function createOneFlower(p115) -- line: 2157
			-- upvalues: p113 (copy), TweenService (copy)
			local clone = p113.Config.Instances.InfectionFlower:Clone()
			local v775 = math.random(0, 1)

			if v775 == 0 then
				v775 = -1
			end

			local v776 = p115:FindFirstChild("Torso") or p115:FindFirstChild("UpperTorso")

			if v776 == nil then
				return
			end

			local v777 = CFrame.new((math.random() - 0.5) * v776.Size.X, (math.random() - 0.5) * v776.Size.Y, v775 * v776.Size.Z / 2) * CFrame.Angles(v775 ~= -1 and 1.5707963267948966 or -1.5707963267948966, 0, 0) * CFrame.Angles(0, math.random() * 2 * 3.141592653589793, 0)
			local NumberValue = Instance.new("NumberValue")

			NumberValue.Name = "SizeValue"
			NumberValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 2175
				-- upvalues: clone (copy), NumberValue (copy)
				clone:ScaleTo((math.max(NumberValue.Value, 0.01)))
			end)
			NumberValue.Value = 0.01
			NumberValue.Parent = clone

			local Weld = Instance.new("Weld")

			Weld.C0 = v777
			Weld.Part0 = v776
			Weld.Part1 = clone.PrimaryPart
			Weld.Parent = clone.PrimaryPart

			for _, descendant in pairs(clone:GetDescendants()) do
				if descendant:IsA("BasePart") and descendant ~= clone.PrimaryPart then
					local Weld2 = Instance.new("Weld")

					Weld2.C0 = clone.PrimaryPart.CFrame:ToObjectSpace(descendant.CFrame)
					Weld2.Part0 = clone.PrimaryPart
					Weld2.Part1 = descendant
					Weld2.Parent = descendant
					descendant.Anchored = false
				end
			end

			clone.PrimaryPart.Anchored = false
			clone.Parent = p115
			TweenService:Create(NumberValue, TweenInfo.new(0.5), {
				Value = 0.6
			}):Play()

			return {
				Character = p115,
				FlowerModel = clone,
				FlowerSize = NumberValue,
				FlowerWeld = Weld
			}
		end
		local function deleteOneFlower(p116) -- line: 2209
			-- upvalues: p113 (copy), TweenService (copy)
			local v784 = p113.State.FlowersGenerated[p116]

			if v784 == nil then
				return
			end

			local v785 = v784.Flowers[1]

			if v785 == nil then
				return
			end

			TweenService:Create(v785.FlowerSize, TweenInfo.new(1), {
				Value = 0
			}):Play()
			task.delay(1, function() -- line: 2222
				-- upvalues: v785 (copy)
				v785.FlowerModel:Destroy()
			end)
			table.remove(v784.Flowers, 1)
			v784.Count = v784.Count - 1
		end
		local function deleteAllFlowers(p117) -- line: 2229
			-- upvalues: p113 (copy), deleteOneFlower (copy)
			local v787 = p113.State.FlowersGeneratedDatat[p117]

			if v787 == nil then
				return
			end

			for _ = #v787.Flowers, 1, -1 do
				deleteOneFlower(p117)
			end
		end

		local v502 = p113.State.FlowersGenerated[p114]

		if v502 == nil then
			v502 = {
				Count = 0,
				Flowers = {}
			}
			p113.State.FlowersGenerated[p114] = v502
		end

		if n23 ~= v502.Count then
			if n23 < v502.Count then
				for _ = #v502.Flowers, n23 + 1, -1 do
					deleteOneFlower(p114)
				end
			elseif n23 > v502.Count then
				for _ = 1, n23 - v502.Count do
					local v505 = createOneFlower(p114)

					table.insert(v502.Flowers, v505)
					v502.Count = v502.Count + 1
				end
			end
		end

		if v502.Count == 0 then
			p113.State.FlowersGenerated[p114] = nil
		end
	end
	function t9.lcl_ClearRemoveAllFlowers(_, p119) -- line: 2270
		-- upvalues: t9 (copy)
		local FlowersGenerated = p119.State.FlowersGenerated

		if FlowersGenerated == nil then
			return
		end

		for k, _ in pairs(FlowersGenerated) do
			t9:cl_UpdateFlowers(p119, k, 0)
		end
	end
	function t9.cl_ListenForCrackRoots(_: {[any]: any}, p120, p121) -- line: 2281
		-- upvalues: t1 (copy), getRandomScaleVector (copy), getRandomRotationCF (copy), TweenService (copy), v30 (copy), Util (copy), Debris (copy)
		local u514 = true
		local t51 = {}
		local t52 = {}
		local CrackVisualiserOptions = p120.Config.CrackVisualiserOptions
		local v518 = t1

		for k, v in pairs(v518) do
			if CrackVisualiserOptions[k] == nil then
				CrackVisualiserOptions[k] = v
			end
		end

		local v521 = CrackVisualiserOptions

		local function onChildAdded(p122) -- line: 2287
			-- upvalues: t51 (copy), v521 (copy), getRandomScaleVector (copy), getRandomRotationCF (copy), TweenService (copy), t52 (copy), p121 (copy)
			if t51[p122] then
				return
			end

			t51[p122] = true

			local DivotSize = v521.DivotSize

			for i = 0, p122.Size.Z, DivotSize / 2 do
				for j = -1, 1, 2 do
					local v793 = DivotSize * getRandomScaleVector(v521.DivotSizeDeviance)
					local Part = Instance.new("Part")
					local v795 = p122.Size.X * v521.WidthMultiplier
					local v796 = v795 * j * 0.75 + Random.new():NextNumber(-v795 * v521.WidthDeviance, v795 * v521.WidthDeviance)
					local cFrame = CFrame.new(v796, -v521.DivotDepth, -i + p122.Size.Z / 2)
					local AwayRotation = v521.AwayRotation
					local AwayRotationDeviance = v521.AwayRotationDeviance
					local v800 = CFrame.fromAxisAngle(p122.CFrame.RightVector * j, (math.rad((Random.new():NextNumber(AwayRotation - AwayRotationDeviance, AwayRotation + AwayRotationDeviance))))) * getRandomRotationCF(v521.RandomRotation)

					if v521.Tweens and v521.TweenConfig then
						Part.CFrame = p122.CFrame * cFrame * getRandomRotationCF(360) - p122.CFrame.YVector * 3
						TweenService:Create(Part, v521.TweenConfig, {
							Size = v793,
							CFrame = p122.CFrame * cFrame * v800
						}):Play()
					else
						Part.CFrame = p122.CFrame * cFrame * v800
						Part.Size = v793
					end

					Part.CanCollide = false
					Part.CanQuery = false
					Part.CanTouch = false
					Part.Material = p122.Material
					Part.Color = p122.Color
					Part.Anchored = true
					Part.Parent = workspace.Map
					table.insert(t52, Part)

					if v521.TimeInterval > 0 then
						task.wait(v521.TimeInterval)
					end

					if not p121.Parent then
						break
					end
				end
			end
		end

		p121.ChildAdded:Connect(onChildAdded)

		for _, child in p121:GetChildren() do
			onChildAdded(child)
		end

		task.spawn(function() -- line: 2340
			-- upvalues: p121 (copy), u514 (ref), v30 (copy), Util (copy), t51 (copy), p120 (copy)
			local v801 = tostring(p121) .. "SpeedMultiplier"

			while u514 do
				local Character = v30.Character

				if tostring(Character.Parent) ~= "Survivors" or not Util:IsAlive(Character) then
					task.wait()
				else
					local SpeedMultipliers = Character:FindFirstChild("SpeedMultipliers")

					if not SpeedMultipliers then
						task.wait()
					else
						local overlapParams = OverlapParams.new()

						overlapParams.FilterType = Enum.RaycastFilterType.Include
						overlapParams.FilterDescendantsInstances = { Character.PrimaryPart }

						local v805 = false

						for k, _ in pairs(t51) do
							if #workspace:GetPartsInPart(k, overlapParams) > 0 then
								v805 = true

								break
							end
						end

						if v805 then
							if not SpeedMultipliers:FindFirstChild(v801) then
								Util:CreateSpeedMultiplier(Character, p120.Config.GolemFissure.VictimSpeedMult, v801)
							end
						elseif SpeedMultipliers:FindFirstChild(v801) then
							SpeedMultipliers:FindFirstChild(v801):Destroy()
						end

						task.wait(0.016666666666666666)

						if not u514 and SpeedMultipliers:FindFirstChild(v801) then
							SpeedMultipliers:FindFirstChild(v801):Destroy()
						end
					end
				end
			end
		end)
		p121.AncestryChanged:Connect(function() -- line: 2388
			-- upvalues: u514 (ref), t52 (copy), v521 (copy), TweenService (copy), Debris (copy)
			u514 = nil

			for _, v in ipairs(t52) do
				if v521.Tweens and v521.TweenConfig then
					TweenService:Create(v, v521.TweenConfig, {
						Size = Vector3.new(0, 0, 0)
					}):Play()
					Debris:AddItem(v, 3)
				else
					v:Destroy()
				end
			end
		end)
	end
	function t9.cl_OnHomingStart(_, p124) -- line: 2402
		-- upvalues: v30 (copy), __playSound (copy), TweenService (copy)
		if p124.Player == v30 then
			return
		end

		__playSound(p124, "GrabWarning", {
			RollOffMaxDistance = 100
		})

		local clone = p124.Config.Instances.EyeGlintVFX:Clone()

		clone.Parent = p124.Rig.Head
		clone.VFX:Emit(6)
		game.Debris:AddItem(clone, 2)

		local clone5 = p124.Config.Instances.HomingSpotlightOthers:Clone()
		local t53 = {
			Angle = clone5.Angle,
			Range = clone5.Range,
			Color = clone5.Color,
			Brightness = clone5.Brightness
		}

		clone5.Color = Color3.new(1, 1, 1)
		clone5.Range = 0
		clone5.Angle = 0
		clone5.Brightness = 1
		clone5.Parent = p124.Rig.PrimaryPart
		TweenService:Create(clone5, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), t53):Play()
		p124.Cache = p124.Cache or {}
		p124.Cache.HomeInstances = {
			SpotLight = clone5
		}
	end
	function t9.cl_OnHomingStopped(_, p126) -- line: 2426
		-- upvalues: v30 (copy), TweenService (copy)
		if p126.Player == v30 then
			return
		end

		local v532 = p126.Cache and (p126.Cache.HomeInstances and p126.Cache.HomeInstances.SpotLight)

		if not v532 then
			warn("theres nothing")

			return
		end

		TweenService:Create(v532, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Angle = 0,
			Brightness = 0,
			Range = 0
		}):Play()
		game.Debris:AddItem(v532, 0.9)
		table.clear(p126.Cache.HomeInstances)
		p126.Cache.HomeInstances = nil
	end
	function t9.cl_UpdateTentacleTrackingPart(_, p128, p129) -- line: 2439
		-- upvalues: RunService (copy), __pcallMethod (copy), v29 (copy), Util (copy)
		p128.State.GrabbedRoot = p129

		local PreAnimation = RunService.PreAnimation

		if p128.UpdateTentacleConnection then
			p128.UpdateTentacleConnection:Disconnect()
			p128.UpdateTentacleConnection = nil
		end

		if p128.BezierBoneTracker then
			p128.BezierBoneTracker:Destroy()
			p128.BezierBoneTracker = nil
		end

		local v537 = __pcallMethod("getTentacles", p128)

		if not v537 and v29 then
			warn("[Azure]: This Azure has no tentacles!")
		end

		local v538 = __pcallMethod("getGrabbingTentacle", p128, v537)

		if not p129 or not v538 then
			if v29 then
				warn("[Azure]: Failed to get grabbing tentacle!")
			end

			return
		end

		v538.Transform = CFrame.identity

		local Torso = p128.Rig:FindFirstChild("Torso")
		local TorsoCFrame = Torso.CFrame
		local elapsed = os.clock()
		local t54 = {}

		repeat
			table.insert(t54, v538)
			v538 = v538:FindFirstChildOfClass("Bone")
		until not v538

		local u543 = Torso.Position - TorsoCFrame.LookVector * 0.8 + TorsoCFrame.UpVector * 0.4
		local u544 = Torso.Position + TorsoCFrame.RightVector * 1 * 7 + TorsoCFrame.UpVector * 7 - TorsoCFrame.LookVector * 4
		local p129Position = p129.Position

		p128.BezierBoneTracker = Util:BezierBoneTracking(v537, t54, u543, u544, p129Position, 1, 1)
		p128.UpdateTentacleConnection = PreAnimation:Connect(function(_) -- line: 2490
			-- upvalues: p128 (copy), Torso (copy), p129 (copy), u543 (ref), u544 (ref), p129Position (ref), elapsed (copy)
			if not p128.BezierBoneTracker then
				return
			end

			local TorsoCFrame2 = Torso.CFrame
			local p129CFrame = p129.CFrame

			u543 = Torso.Position - TorsoCFrame2.LookVector * 0.8 + TorsoCFrame2.UpVector * 0.4
			u544 = Torso.Position + TorsoCFrame2.RightVector * 1 * 7 + TorsoCFrame2.UpVector * 7 - TorsoCFrame2.LookVector * 4
			p129Position = p129CFrame.Position
			p128.BezierBoneTracker.StartPoint = u543
			p128.BezierBoneTracker.ControlPoint = u544
			p128.BezierBoneTracker.EndPoint = p129Position
			p128.BezierBoneTracker.Time = math.clamp((os.clock() - elapsed) / 0.1, 0.1, 1)
		end)
		p128.Maid:Add(p128.UpdateTentacleConnection)
		p128.Maid:Add(p128.BezierBoneTracker)
	end
	function t9.cl_OnThrown(_, p132, p133) -- line: 2519
		-- upvalues: Util (copy)
		local PrimaryPart = p133.PrimaryPart

		if not PrimaryPart then
			return
		end

		local clone = p132.Config.Instances.ThrowWindVFX:Clone()

		clone.Parent = workspace.Terrain
		p132.Cache = p132.Cache or {}
		p132.Cache.TrailVFXInstances = p132.Cache.TrailVFXInstances or {}
		p132.Cache.TrailVFXInstances[p133] = clone
		p132.Maid:Add(clone)
		task.spawn(function() -- line: 2532
			-- upvalues: clone (copy), Util (copy), p133 (copy), PrimaryPart (copy), p132 (copy)
			while clone.Parent and Util:IsAlive(p133) do
				local AssemblyLinearVelocity = PrimaryPart.AssemblyLinearVelocity

				if AssemblyLinearVelocity.Magnitude <= 0.01 then
					AssemblyLinearVelocity = Vector3.new(0, 1, 0)
				end

				clone.WorldCFrame = CFrame.new(PrimaryPart.Position, PrimaryPart.Position - AssemblyLinearVelocity)
				task.wait()
			end

			if p132.Cache.TrailVFXInstances[p133] then
				local v814 = p132.Cache.TrailVFXInstances[p133]

				p132.Cache.TrailVFXInstances[p133] = nil
				v814:Destroy()
			end
		end)
	end
	function t9.cl_OnThrowEnded(_, p135, p136) -- line: 2550
		if p135.Cache and (p135.Cache.TrailVFXInstances and p135.Cache.TrailVFXInstances[p136]) then
			local v554 = p135.Cache.TrailVFXInstances[p136]

			p135.Cache.TrailVFXInstances[p136] = nil
			v554:Destroy()
		end
	end
	function t9.cl_CreateConstruct(_: {[any]: any}, p137, t56: {[any]: any}) -- line: 2558
		-- upvalues: v30 (copy), updateConstructCounters (copy), __pcallMethod (copy)
		if p137.Player ~= v30 then
		end

		local t56Type = t56.Type

		t56.Owner = p137.Player

		local v559 = p137.Config.ClientConstructBehavior[t56Type]

		if not v559 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { t56Type }`)

			return
		end

		local v560 = p137.Config.ConstructConfigs and p137.Config.ConstructConfigs[t56Type]

		if not v560 then
			warn(`[{ script:GetFullName() }]: No server construct data for type: { t56Type }`)
		end

		t56.Model = p137.Config.Instances[`{ t56Type }Model`]

		for k, v in pairs(p137.Config.ClientConstructConfigs[t56Type]) do
			t56[k] = v
		end

		t56.Meta = v560 or {}
		v559.Create(t56)

		if p137.Player == v30 and (t56.Type == "GroundBulb" or t56.Type == "Vine") then
			p137.State.ConstructCounts = p137.State.ConstructCounts or {}
			p137.State.ConstructCounts[t56.Type] = (p137.State.ConstructCounts[t56.Type] or 0) + 1
			updateConstructCounters(p137)
		end

		if t56.Type == "Seeker" and p137.Player == v30 then
			v559.CreateLocalUI(t56.UUID)
			__pcallMethod("lcl_RegisterSeeker", p137, t56)
		end
	end
	function t9.cl_ConstructEvent(_, p139, p140, p141, ...) -- line: 2606
		-- upvalues: v30 (copy)
		local p140Type = p140.Type
		local v568 = p139.Config.ClientConstructBehavior[p140Type]

		if not v568 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { p140Type }`)

			return
		end

		local v569 = v568[p141]

		if v569 then
			v569(p140.UUID, ...)
		else
			warn(`[{ script:GetFullName() }]: No client construct event for { p141 }`)
		end

		if p139.Player == v30 and p140.Type == "Seeker" and p141 == "OnDetectedChanged" then
			local v570 = p139.State.ActiveSeekers[p140.UUID]

			if v570 then
				warn("event thing", p140, p141, ...)
				v570.Selectable = table.pack(...)[1] > 0
			end
		end
	end
	function t9.cl_DestroyConstruct(_, p143, p144) -- line: 2630
		-- upvalues: v30 (copy), updateConstructCounters (copy), __pcallMethod (copy)
		local p144Type = p144.Type
		local v575 = p143.Config.ClientConstructBehavior[p144Type]

		if not v575 then
			warn(`[{ script:GetFullName() }]: No client construct data for type: { p144Type }`)

			return
		end

		v575.Destroy(p144.UUID)

		if p143.Player == v30 and (p144.Type == "GroundBulb" or p144.Type == "Vine") then
			p143.State.ConstructCounts = p143.State.ConstructCounts or {}
			p143.State.ConstructCounts[p144.Type] = math.max((p143.State.ConstructCounts[p144.Type] or 1) - 1, 0)
			updateConstructCounters(p143)
		end

		if p144.Type == "Seeker" and p143.Player == v30 then
			__pcallMethod("lcl_UnregisterSeeker", p143, p144)
		end
	end
	function t9.cl_OnGroundExplode(_: {[any]: any}, _, vector3: Vector3, p146, n24: number) -- line: 2651
		-- upvalues: delay (copy), TweenService (copy)
		local v581 = n24 or 1
		local SavedQualityLevel = UserSettings():GetService("UserGameSettings").SavedQualityLevel
		local v583 = ((if SavedQualityLevel ~= Enum.SavedQualitySetting.Automatic then math.floor((tonumber((3 + SavedQualityLevel.Value) / 13))) else 2)) or 0

		for _ = 1, math.random(1, (math.floor(v583 / 2) + 1) * v581) do
			local Part = Instance.new("Part")

			Part.Size = Vector3.new(2 + Random.new():NextNumber() * 1, 1.5 + Random.new():NextNumber() * 1.5, 2 + Random.new():NextNumber() * 1) * (v581 / 2 + 0.5)
			Part.CanCollide = false
			Part.CanQuery = false
			Part.CanTouch = false
			Part.Color = p146.Color
			Part.Material = p146.Material
			Part.Transparency = p146.Transparency + 0.1
			Part.CFrame = CFrame.new(vector3)
			Part.AssemblyLinearVelocity = Vector3.new(math.random(-45, 45), math.random(25, 75), math.random(-45, 45)) * v581
			Part.AssemblyAngularVelocity = Vector3.new(math.random(-45, 45), math.random(-45, 45), math.random(-45, 45)) * v581
			Part.Parent = workspace
			delay(1, function() -- line: 2671
				-- upvalues: TweenService (copy), Part (copy)
				TweenService:Create(Part, TweenInfo.new(0.5), {
					Transparency = 1
				}):Play()
			end)
			game:GetService("Debris"):AddItem(Part, 2)
		end
	end
	function t9.cl_StartRoots(_, p148) -- line: 2678
		p148.State.RootsFromGolem = {}
	end
	function t9.cl_GREP(_: {[any]: any}, p149, cFrame: CFrame, vector3: Vector3, b10: boolean) -- line: 2682
		-- upvalues: TweenService (copy)
		local Part = Instance.new("Part")

		Part.CanCollide = false
		Part.CanQuery = false
		Part.CanTouch = false
		Part.AudioCanCollide = false
		Part.Anchored = true
		Part.Transparency = 1
		Part.Size = vector3
		Part.CFrame = cFrame

		local children = p149.Config.Instances.RootImages:GetChildren()
		local clone = children[math.random(1, #children)]:Clone()

		clone.Transparency = 1
		clone.Parent = Part
		Part.Parent = workspace
		TweenService:Create(clone, TweenInfo.new(0.3), {
			Transparency = 0
		}):Play()

		local n25 = 1

		if b10 ~= true then
			n25 = #p149.State.RootsFromGolem + 1
		end

		table.insert(p149.State.RootsFromGolem, n25, Part)
	end
	function t9.cl_HideAllRoots(_, p151) -- line: 2709
		-- upvalues: TweenService (copy), Debris (copy)
		task.spawn(function() -- line: 2710
			-- upvalues: p151 (copy), TweenService (copy), Debris (copy)
			local v815 = table.clone(p151.State.RootsFromGolem)

			p151.State.RootsFromGolem = nil

			for i = #v815, 1, -1 do
				local v817 = v815[i]

				if v817 then
					local Decal = v817:FindFirstChildOfClass("Decal")

					if Decal then
						TweenService:Create(Decal, TweenInfo.new(0.3), {
							Transparency = 1
						}):Play()
					end
				end

				task.wait(0.016666666666666666)
				Debris:AddItem(v817, 1)
			end
		end)
	end
	function t9.cl_AnimateAzureStatue(_: {[any]: any}, _, p153, b11: boolean?) -- line: 2727
		-- upvalues: TweenService (copy)
		local v603 = b11 ~= false and 1 or 0
		local v604 = b11 ~= false and 0 or 1
		local NumberValue = Instance.new("NumberValue")

		NumberValue.Value = v603
		NumberValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 2732
			-- upvalues: NumberValue (copy), p153 (copy)
			local NumberValueValue = NumberValue.Value

			p153:ScaleTo((math.max(NumberValueValue, 0.01)))
		end)

		if b11 == true then
			TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Value = v604
			}):Play()

			return
		end

		TweenService:Create(NumberValue, TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Value = v604
		}):Play()
	end
	function t9.EnableStomping(p154, p155) -- line: 2744
		-- upvalues: Players (copy), Util (copy)
		assert(p154, "must pass killerInfo as argument")

		local LocalPlayer = Players.LocalPlayer

		if LocalPlayer ~= p155.Player then
			return
		end

		for k, v in pairs(p155.Animations) do
			if k:find("GolemWalk") then
				v.KeyframeReached:Connect(function(keyframe) -- line: 2751
					-- upvalues: LocalPlayer (copy), Util (copy)
					if keyframe == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.1, 0.2)
					end
				end)
			elseif k:find("GolemRun") then
				v.KeyframeReached:Connect(function(keyframe) -- line: 2757
					-- upvalues: LocalPlayer (copy), Util (copy)
					if keyframe == "Footstep" and not LocalPlayer.Character:GetAttribute("FootstepsMuted") then
						Util:ApplyCameraShake(0.2, 0.15)
					end
				end)
			end
		end
	end
end

t9.Abilities = {
	Slash = {
		LayoutOrder = 1,
		Name = "Perforating",
		Icon = "rbxassetid://123556520269026",
		KeybindType = "MainAbility",
		Cooldown = 1.8,
		Callback = function(p156, p157) -- line: 2774
			-- upvalues: RunService (copy), Util (copy), Sounds (copy), spawn (copy), cWait (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
			local Slash = p156.Config.Slash;

			("%*AzureCancel"):format(p156.Player.Name)

			if RunService:IsServer() then
				if p156.State.GrabbingFlag == true then
					if p156.State.ThrowRequest == false then
						p156.State.ThrowRequest = true
					end

					return {
						IsGolem = false,
						IgnoreHit = true
					}
				end

				if p156.State.ControllingGolem then
					if p156.State.GolemSpawnLocked then
						return nil
					end

					p156.AbilitiesDisabled = true
					p156.State.ControllingGolem.Cooldowns.Slash = os.clock()

					local Empowered = p156.State.ControllingGolem.Empowered
					local v615 = if not p156.State.ControllingGolem.Empowered then p156.Config.Smash else p156.Config.SmashPower
					local v616 = not Empowered and "SmashPower" or "SmashPowerWindup"
					local v617 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v617.Parent = p156.Rig.PrimaryPart
					Sounds:Play(p156.Config.Sounds[v616], v617)
					p156:SetCooldownOf("Slash", v615.Cooldown or 2)
					task.delay(v615.Windup + v615.Linger + 0.25, function() -- line: 2802
						-- upvalues: p156 (copy)
						p156.AbilitiesDisabled = false
					end)
					spawn(function() -- line: 2806
						-- upvalues: p156 (copy), cWait (copy), v615 (copy), Empowered (copy), Util (copy), Sounds (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
						local GolemTimeFlag = p156.Cache.GolemTimeFlag

						if cWait(v615.Windup, function() -- line: 2808
							-- upvalues: p156 (copy), GolemTimeFlag (copy)
							if p156.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							p156.AbilitiesDisabled = false

							return
						end

						local v823 = p156
						local v824 = not Empowered and "Smash" or "SmashPower"
						local v825 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v825.Parent = v823.Rig.PrimaryPart
						Sounds:Play(v823.Config.Sounds[v824], v825)
						Hitboxes:CreateHitbox(p156.Player, {
							Size = Vector3.new(8, 4, 10),
							Knockback = 2,
							HitMultiple = true,
							ExecuteOnKill = false,
							CFrameOffset = CFrame.new(0, 0, -3.5),
							Damage = function(p158) -- line: 2820
								-- upvalues: Statuses (copy), v615 (copy), __pcallMethod (copy), p156 (copy)
								local n26 = 0
								local v980 = Statuses:PlayerHasStatus(p158, "Atropa")

								if v980 then
									n26 = (v980.Level or 1) * v615.DamagePerAtropa
									v980.Data = v980.Data or {}
									v980.Data.IsHit = true
									__pcallMethod("sv_IncreaseOblation", p156, (math.ceil(v980.Level or 1)))
									Statuses:RemoveStatus(p158, "Atropa")
								end

								return v615.Damage + n26
							end,
							Time = v615.Linger,
							DeathProfile = {
								KillEffects = {
									Split = true
								}
							},
							AbilityType = t9.Abilities.Slash.KeybindType,
							Connections = {
								Hit = function(p159, p160) -- line: 2843
									-- upvalues: Util (copy), p156 (copy), Sounds (copy), __pcallMethod (copy)
									Util:CreateSpeedMultiplier(p159, 1.5, "HitSpeedBonus", 1.25)

									if p160 then
										p156:PlayVoiceline("SmashHit", {
											Priority = 2
										})

										local v983 = p156
										local v984 = Util:CopyTable({
											Volume = 0.35,
											PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
										})

										v984.Parent = v983.Rig.PrimaryPart
										Sounds:Play(v983.Config.Sounds.SmashHit, v984)
									end

									__pcallMethod("sv_OnMeleeHit", p156, p159)
								end
							}
						})
					end)

					return {
						IsGolem = true,
						IgnoreHit = false
					}
				end

				p156.AbilitiesDisabled = true

				local v618 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v618.Parent = p156.Rig.PrimaryPart
				Sounds:Play(p156.Config.Sounds.SlashWindup, v618)
				spawn(function() -- line: 2864
					-- upvalues: cWait (copy), Slash (copy), p156 (copy), Util (copy), Sounds (copy), Hitboxes (copy), Statuses (copy), __pcallMethod (copy), t9 (copy)
					local v826 = cWait
					local Windup = Slash.Windup
					local v828 = p156

					if v826(Windup, function() -- line: 140
						-- upvalues: Util (copy), v828 (copy)
						if Util:IsAlive(v828.Rig) and not v828.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end) then
						p156.AbilitiesDisabled = false

						return
					end

					local v829 = p156
					local v830 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v830.Parent = v829.Rig.PrimaryPart
					Sounds:Play(v829.Config.Sounds.Slash, v830)
					os.clock()
					Hitboxes:CreateHitbox(p156.Player, {
						Size = Vector3.new(4.5, 6, 8.5),
						Knockback = 2,
						HitMultiple = false,
						ExecuteOnKill = true,
						CFrameOffset = function() -- line: 2879
							return CFrame.new(0, 0, -2.25)
						end,
						Damage = function(p161) -- line: 2880
							-- upvalues: Statuses (copy), Slash (copy), __pcallMethod (copy), p156 (copy)
							local n27 = 0
							local v987 = Statuses:PlayerHasStatus(p161, "Atropa")

							if v987 then
								n27 = (v987.Level or 1) * Slash.DamagePerAtropa
								v987.Data = v987.Data or {}
								v987.Data.IsHit = true
								__pcallMethod("sv_IncreaseOblation", p156, (math.ceil(v987.Level or 1)))
								Statuses:RemoveStatus(p161, "Atropa")
							end

							return Slash.Damage + n27
						end,
						Time = Slash.Linger,
						AbilityType = t9.Abilities.Slash.KeybindType,
						Connections = {
							Hit = function(p162, p163) -- line: 2903
								-- upvalues: Util (copy), p156 (copy), Sounds (copy), __pcallMethod (copy)
								Util:CreateSpeedMultiplier(p162, 1.5, "HitSpeedBonus", 1.25)

								if p163 then
									p156:PlayVoiceline("StabHit", {
										Priority = 2
									})

									local v990 = p156
									local v991 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									})

									v991.Parent = v990.Rig.PrimaryPart
									Sounds:Play(v990.Config.Sounds.SlashHit, v991)
								end

								__pcallMethod("sv_OnMeleeHit", p156, p162)
							end
						}
					})
					task.delay(Slash.Endlag, function() -- line: 2915
						-- upvalues: p156 (copy)
						p156.AbilitiesDisabled = false
					end)
				end)

				return
			end

			if RunService:IsClient() then
				if p157 == nil then
					p157 = {
						IsGolem = false,
						IgnoreHit = false
					}
				end

				if p157.IgnoreHit == true then
					return
				end

				if p157.IsGolem then
					p156.Animations.GolemSlash:Play(nil, 0.8, nil)

					return
				end

				p156.Animations.Slash:Play(0.2)
			end
		end
	},
	Grab = {
		LayoutOrder = 4,
		Icon = "rbxassetid://115907381502841",
		KeybindType = "AltAbility3",
		Cooldown = 1,
		Name = "Enstrangle",
		Callback = function(p164, _: boolean?) -- line: 2946
			-- upvalues: v28 (copy), Util (copy), Sounds (copy), __pcallMethod (copy), ReplicatedStorage (copy), Projectiles (copy), t9 (copy)
			local Grab = p164.Config.Grab

			if v28 then
				if p164.State.GrabbingFlag == true then
					if p164.State.ThrowRequest == false then
						p164.State.ThrowRequest = true
					end

					return
				end

				if p164.State.ControllingGolem then
					return nil
				end

				p164.AbilitiesDisabled = true

				local v622 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v622.Parent = p164.Rig.PrimaryPart
				Sounds:Play(p164.Config.Sounds.SlashWindup, v622)

				local v623 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabWindup, true)
				local v624 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabShootFailed, true)
				local v625 = Util:LoadAnimationFromID(p164.Rig, p164.Config.Animations.GrabShoot, true)

				v623:Play()
				v623.Stopped:Wait()

				if (function() -- line: 140
					-- upvalues: Util (copy), p164 (copy)
					if Util:IsAlive(p164.Rig) and not p164.Rig:GetAttribute("Stunned") then
						return false
					end

					return true
				end)() == true then
					p164.AbilitiesDisabled = false
					v625:Stop()
					v624:Stop()
					__pcallMethod("sv_MissGrab", p164)

					return
				end

				v625:Play()

				local v626 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v626.Parent = p164.Rig.PrimaryPart
				Sounds:Play(p164.Config.Sounds.Slash, v626)

				local v627 = Grab.ProjectileLifetime or Grab.Linger
				local v628 = Grab.ProjectileHitboxSize or Vector3.new(4.5, 6, 4)
				local v629 = Grab.ProjectileStartOffset or 2
				local v630 = math.max((Grab.ProjectileRange or 15) - v629 - v628.Z / 2, 0)
				local v631 = Grab.ProjectileSpeed or v630 / math.max(v627, 0.05)
				local u632 = false
				local u633 = nil
				local clone = ReplicatedStorage.Assets.Instances.Nothingburger:Clone()

				for _, v in ipairs({
					clone,
					table.unpack(clone:GetDescendants())
				}) do
					if v:IsA("BasePart") then
						v.Transparency = 1
						v.CanCollide = false
						v.CanQuery = false
						v.CanTouch = false
					end
				end

				local raycastParams = RaycastParams.new()

				raycastParams.RespectCanCollide = true
				raycastParams.CollisionGroup = "Killers"
				raycastParams.FilterType = Enum.RaycastFilterType.Exclude
				raycastParams.FilterDescendantsInstances = {
					workspace.Players,
					clone
				}
				u633 = Projectiles.new({
					Owner = p164.Player,
					Lifetime = v627,
					InitialCFrame = p164:GetPivot() * CFrame.new(0, 0, -v629),
					InitialVelocity = p164:GetPivot().LookVector * v631,
					Model = clone,
					CastParams = raycastParams,
					HitboxConfig = {
						Damage = 0,
						Knockback = 0,
						HitMultiple = false,
						PredictVelocity = false,
						ExecuteOnKill = false,
						Size = v628,
						Time = v627,
						AbilityType = t9.Abilities.Grab.KeybindType,
						Connections = {
							Hit = function(p165, p166) -- line: 3018
								-- upvalues: u632 (ref), p164 (copy), Util (copy), Sounds (copy), v624 (copy), v625 (copy), u633 (ref), __pcallMethod (copy)
								if u632 or p165 == p164.Rig then
									return
								end

								u632 = true

								if p166 then
									p164:PlayVoiceline("StabHit", {
										Priority = 2
									})

									local v833 = p164
									local v834 = Util:CopyTable({
										Volume = 0.35,
										PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
									})

									v834.Parent = v833.Rig.PrimaryPart
									Sounds:Play(v833.Config.Sounds.SlashHit, v834)
								end

								v624:Destroy()
								v625:Stop()
								u633:Destroy()
								__pcallMethod("sv_GrabSurvivor", p164, p165)
							end
						}
					},
					Callbacks = {
						HitOther = function(p167) -- line: 3038
							p167:Destroy()
						end,
						Ended = function() -- line: 3041
							-- upvalues: u632 (ref), v625 (copy), v624 (copy), __pcallMethod (copy), p164 (copy)
							if u632 then
								return
							end

							u632 = true
							v625:Stop()
							v624:Play()
							__pcallMethod("sv_MissGrab", p164)
							p164.AbilitiesDisabled = false
						end
					}
				})
				u633:Launch()

				return
			end
		end
	},
	Sow = {
		LayoutOrder = 2,
		Name = "Seeker Bulb",
		Icon = "rbxassetid://109787679155717",
		KeybindType = "AltAbility1",
		Cooldown = 12,
		Callback = function(p168, s16: string) -- line: 3072
			-- upvalues: v28 (copy), spawn (copy), Util (copy), Sounds (copy), TweenService (copy), cWait (copy), Debris (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), delay (copy), __cullConstruct (copy), getConstructLimit (copy), __pcallMethod (copy), freezeStamina (copy)
			if v28 then
				local Sow = p168.Config.Sow

				if p168.State.ControllingGolem then
					if p168.State.GolemSpawnLocked then
						return "Cancel"
					end

					p168.AbilitiesDisabled = true

					local GolemTimeFlag = p168.Cache.GolemTimeFlag
					local GolemShockwave = p168.Config.GolemShockwave

					p168.State.ControllingGolem.Cooldowns.Sow = os.clock()
					p168:SetCooldownOf("Sow", GolemShockwave.Cooldown)
					spawn(function() -- line: 3089
						-- upvalues: p168 (copy), Util (copy), Sounds (copy), GolemShockwave (copy), TweenService (copy), cWait (copy), GolemTimeFlag (copy), Debris (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), delay (copy)
						p168:PlayVoiceline("ShockwaveGolem", {
							Priority = 2
						})

						local v836 = p168
						local v837 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v837.Parent = v836.Rig.PrimaryPart
						Sounds:Play(v836.Config.Sounds.ShockwaveWindup, v837)

						local v838 = Util:CreateSpeedMultiplier(p168.Player, GolemShockwave.Lunge, "GolemShockwaveLunge")

						TweenService:Create(v838, TweenInfo.new(GolemShockwave.Windup, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Value = 0.1
						}):Play()

						if cWait(GolemShockwave.Windup, function() -- line: 3095
							-- upvalues: p168 (copy), GolemTimeFlag (copy)
							if p168.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							TweenService:Create(v838, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
								Value = 1
							}):Play()
							Debris:AddItem(v838, 0.2)
							p168.AbilitiesDisabled = false

							return
						end

						TweenService:Create(v838, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
							Value = 1
						}):Play()
						Debris:AddItem(v838, 1)
						Hitboxes:CreateHitbox(p168.Player, {
							Time = 0.05,
							Knockback = false,
							HitMultiple = true,
							ExecuteOnKill = false,
							Size = Vector3.new(1, 1, 1) * GolemShockwave.Radius * 2,
							Shape = Enum.PartType.Ball,
							Damage = function(p169) -- line: 3110
								-- upvalues: Util (copy), p168 (copy), TweenService (copy), GolemShockwave (copy)
								local Actor = Util:GetActor(p169)
								local v994 = if not Actor or not Actor.GetPivot then p169:GetPivot() else Actor:GetPivot()
								local Magnitude = (p168:GetPivot().Position - v994.Position).Magnitude
								local Value = TweenService:GetValue(math.clamp(1 - Magnitude / GolemShockwave.Radius, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

								return GolemShockwave.Damage * Value
							end,
							CFrameOffset = CFrame.new(0, -2, 0),
							DeathProfile = {
								KillEffects = {
									Flatten = true
								}
							},
							Connections = {
								Hit = function(p170) -- line: 3126
									-- upvalues: Util (copy), p168 (copy), GolemShockwave (copy), Actors (copy), Ragdolls (copy)
									local Actor = Util:GetActor(p170)
									local Unit = (((if not Actor or not Actor.GetPivot then p170:GetPivot() else Actor:GetPivot())).Position - p168:GetPivot().Position).Unit
									local v1000 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6000000238418579, 0)) * GolemShockwave.KnockbackPower

									if tostring(p170.Parent) == "Survivors" then
										local v1001 = p168

										Actors:IncrementActorStats(v1001.Player, {
											Action = "Hit Survivor with Shockwave",
											RewardType = "EasyKillerAction"
										})
									end

									p170.PrimaryPart.AssemblyLinearVelocity = v1000
									Ragdolls.AddProfile(p170, {
										Velocity = v1000
									})
									Ragdolls.EnableRagdoll(p170, 0.8)
								end
							}
						})

						local v839 = p168
						local v840 = Util:CopyTable({
							Volume = 0.35,
							PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
						})

						v840.Parent = v839.Rig.PrimaryPart
						Sounds:Play(v839.Config.Sounds.Shockwave, v840)
						delay(GolemShockwave.Endlag, function() -- line: 3148
							-- upvalues: p168 (copy)
							p168.AbilitiesDisabled = false
						end)
					end)

					return "Golem"
				end

				if p168.State.Oblation < 0 then
					p168:SetCooldownOf("Sow", 1)

					return "Cancel"
				end

				p168:PlayVoiceline("Seeker", {
					Priority = 2
				})
				p168.AbilitiesDisabled = true
				spawn(function() -- line: 3164
					-- upvalues: Util (copy), p168 (copy), Sow (copy), cWait (copy), Sounds (copy), __cullConstruct (copy), getConstructLimit (copy), __pcallMethod (copy)
					Util:CreateSpeedMultiplier(p168.Rig, 0.6, "PlacingBuilding", Sow.Windup + Sow.Endlag - 0.1, true)

					local v841 = cWait
					local Windup = Sow.Windup
					local v843 = p168
					local v844 = v841(Windup, function() -- line: 140
						-- upvalues: Util (copy), v843 (copy)
						if Util:IsAlive(v843.Rig) and not v843.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end)
					local v845 = p168
					local v846 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v846.Parent = v845.Rig.PrimaryPart
					Sounds:Play(v845.Config.Sounds.SowWindup, v846)

					if v844 then
						p168.AbilitiesDisabled = false

						return
					end

					__cullConstruct(p168, "GroundBulb", (getConstructLimit(p168, "GroundBulb")))
					__pcallMethod("sv_DecreaseOblation", p168, 0)

					local v847 = p168
					local v848 = Util:CopyTable({
						Volume = 0.35,
						PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
					})

					v848.Parent = v847.Rig.PrimaryPart
					Sounds:Play(v847.Config.Sounds.Sow, v848)

					local raycastParams = RaycastParams.new()

					raycastParams.FilterType = Enum.RaycastFilterType.Exclude
					raycastParams.FilterDescendantsInstances = { workspace.Players }
					raycastParams.CollisionGroup = "Killers"
					raycastParams.RespectCanCollide = true

					local Pivot = p168:GetPivot()
					local PivotPosition = Pivot.Position
					local LookVector = Pivot.LookVector
					local v853 = Vector3.new(LookVector.X, 0, LookVector.Z).Unit * Sow.Range
					local v854 = workspace:Raycast(PivotPosition, v853, raycastParams) or workspace:Raycast(PivotPosition + v853, Vector3.new(-0, -20, -0), raycastParams)
					local v855 = if not v854 then Pivot else CFrame.new(v854.Position, v854.Position + v854.Normal)
					local v856 = __pcallMethod("sv_GetBlockingConstruct", p168, v855.Position)

					if v856 then
						v856:FireAllClients("DenyBuild")
						p168:PCallLocal("DenyBuild", v856.UUID)
						p168:SetCooldownOf("Sow", 0)
						p168.AbilitiesDisabled = false
						__pcallMethod("sv_IncreaseOblation", p168, 0)

						return
					end

					local v857 = __pcallMethod("sv_CreateConstruct", p168, "GroundBulb", {
						CFrame = v855
					})

					local function createHitVFX(cFrame: CFrame) -- line: 3206
						-- upvalues: p168 (copy), Util (copy)
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = cFrame
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end

					v857:AddCallback("OnSurfaceHit", function(p171) -- line: 3214
						-- upvalues: p168 (copy), Util (copy)
						local cFrame = CFrame.new(p171.Position)
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = cFrame
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end, "VFX")
					v857:AddCallback("OnCharacterHit", function(p172) -- line: 3217
						-- upvalues: p168 (copy), Util (copy)
						if tostring(p172.Parent) ~= "Survivors" then
						end

						local Pivot2 = p172:GetPivot()
						local clone = p168.Config.Instances.BulbHitVFX:Clone()

						clone.Parent = workspace.Terrain
						clone.CFrame = Pivot2
						game.Debris:AddItem(clone, 1)
						Util:EmitParticles(clone)
					end, "VFX")

					local v859 = cWait
					local Endlag = Sow.Endlag
					local v861 = p168

					v859(Endlag, function() -- line: 140
						-- upvalues: Util (copy), v861 (copy)
						if Util:IsAlive(v861.Rig) and not v861.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end)
					p168.AbilitiesDisabled = false
				end)

				return "Plant"
			end

			if s16 == "Golem" then
				p168.Animations.GolemShockwave:Play(nil, nil, 1.5)

				local GolemShockwave = p168.Config.GolemShockwave

				freezeStamina("GolemShockwave", GolemShockwave.Windup + 0.9)
				task.delay(GolemShockwave.Windup, function() -- line: 3237
					-- upvalues: Util (copy), GolemShockwave (copy)
					Util:ApplyCameraShake(0.2, GolemShockwave.Endlag)
				end)

				return
			end

			if s16 == "Plant" then
				p168.Animations.Sow:Play()
			end
		end
	},
	Blossom = {
		LayoutOrder = 3,
		Name = "Stigmatize",
		Icon = "rbxassetid://117545955019424",
		KeybindType = "AltAbility2",
		Cooldown = 15,
		Callback = function(p173, s17: string) -- line: 3253
			-- upvalues: v28 (copy), Util (copy), spawn (copy), __playSound (copy), cWait (copy), Hitboxes (copy), Actors (copy), Ragdolls (copy), v29 (copy), delay (copy), __pcallMethod (copy), Sounds (copy), __cullConstruct (copy), getConstructLimit (copy)
			local Blossom = p173.Config.Blossom

			if v28 then
				if p173.State.ControllingGolem then
					if p173.State.GolemSpawnLocked then
						return "Cancel"
					end

					p173.AbilitiesDisabled = true

					local GolemTimeFlag = p173.Cache.GolemTimeFlag
					local GolemFissure = p173.Config.GolemFissure

					p173.State.ControllingGolem.Cooldowns.Blossom = os.clock()
					p173:SetCooldownOf("Blossom", GolemFissure.Cooldown)
					Util:CreateSpeedMultiplier(p173.Rig, 0.01, "Stimpy", GolemFissure.Windup + GolemFissure.Endlag - 0.1, true)
					p173:PlayVoiceline("StompGolem", {
						Priority = 2
					})
					spawn(function() -- line: 3272
						-- upvalues: __playSound (copy), p173 (copy), cWait (copy), GolemFissure (copy), GolemTimeFlag (copy), spawn (copy), Hitboxes (copy), Actors (copy), Util (copy), Ragdolls (copy), v29 (copy), delay (copy)
						__playSound(p173, "FissureWindup", {
							RollOffMaxDistance = 100
						})

						if cWait(GolemFissure.Windup, function() -- line: 3274
							-- upvalues: p173 (copy), GolemTimeFlag (copy)
							if p173.Cache.GolemTimeFlag ~= GolemTimeFlag then
								return true
							end

							return false
						end) then
							p173.AbilitiesDisabled = false

							return
						end

						local raycastParams = RaycastParams.new()

						raycastParams.FilterType = Enum.RaycastFilterType.Exclude
						raycastParams.FilterDescendantsInstances = { workspace.Players }
						raycastParams.CollisionGroup = "Killers"
						raycastParams.RespectCanCollide = true

						local Model = Instance.new("Model", workspace.Map.Ingame)

						Model.Name = "GolemCracks" .. game.HttpService:GenerateGUID(false)
						p173.Maid:Add(Model)
						game.Debris:AddItem(Model, GolemFissure.CrackLifetime)
						p173:PCallAllClients("ListenForCrackRoots", Model)

						local n28 = 0
						local LookVector = p173:GetPivot().LookVector
						local vector3 = Vector3.new(LookVector.X, 0, LookVector.Z)
						local Position = p173:GetPivot().Position
						local u868 = Position
						local v869 = GolemFissure.GroundProbeHeight or 6
						local v870 = GolemFissure.GroundProbeDepth or 18

						spawn(function() -- line: 3301
							-- upvalues: __playSound (copy), p173 (copy), n28 (ref), GolemFissure (copy), Position (copy), u868 (ref), vector3 (copy), v869 (copy), v870 (copy), raycastParams (copy), Hitboxes (copy), Actors (copy), Util (copy), Ragdolls (copy), v29 (copy), Model (copy)
							local t60 = {}
							local n29 = 0

							__playSound(p173, "FissureStomp", {
								RollOffMaxDistance = 250
							})

							while n28 < GolemFissure.Distance do
								n29 += 1

								local v1012 = ((if not (n28 <= 0) then u868 + vector3 * GolemFissure.StudInterval else Position)) + Vector3.new(0, v869, 0)
								local raycastResult = workspace:Raycast(v1012, Vector3.new(0, -(v869 + v870), 0), raycastParams)

								if not raycastResult then
									return
								end

								__playSound(p173, "FissureExplosion", {
									Position = raycastResult.Position,
									PlaybackSpeed = 0.9 + Random.new():NextNumber() * 0.20000000000000007
								})
								p173:PCallAllClients("OnGroundExplode", raycastResult.Position, raycastResult.Instance)
								Hitboxes:CreateHitbox(p173.Player, {
									Time = 0.04,
									Knockback = false,
									HitMultiple = true,
									ExecuteOnKill = false,
									Size = Vector3.new(1, 1, 1) * GolemFissure.HitboxSize,
									Shape = Enum.PartType.Ball,
									Damage = function(p174) -- line: 3323
										-- upvalues: t60 (copy), p173 (copy), Actors (copy), GolemFissure (copy)
										if t60[p174] then
											return 0
										end

										t60[p174] = true

										if tostring(p174.Parent) == "Survivors" then
											local v1034 = p173

											Actors:IncrementActorStats(v1034.Player, {
												Action = "Hit Survivor with Fissure",
												RewardType = "EasyKillerAction"
											})
										end

										return GolemFissure.Damage
									end,
									CFrame = CFrame.new(raycastResult.Position),
									CastPoint = raycastResult.Position + Vector3.new(0, 0.5, 0),
									Connections = {
										Hit = function(p175) -- line: 3341
											-- upvalues: Util (copy), p173 (copy), GolemFissure (copy), Ragdolls (copy)
											local Actor = Util:GetActor(p175)
											local Unit = (((if not Actor or not Actor.GetPivot then p175:GetPivot() else Actor:GetPivot())).Position - p173:GetPivot().Position).Unit
											local v1038 = (Vector3.new(Unit.X, 0, Unit.Z) + Vector3.new(0, 0.6000000238418579, 0)) * GolemFissure.KnockbackPower

											p175.PrimaryPart.AssemblyLinearVelocity = v1038
											Ragdolls.AddProfile(p175, {
												Velocity = v1038
											})
											Ragdolls.EnableRagdoll(p175, 1)
										end
									}
								})

								if u868 then
									local v1014 = u868 - raycastResult.Position
									local Instance3 = raycastResult.Instance

									os.clock()

									local Part = Instance.new("Part")

									Part.CanCollide = false
									Part.Anchored = true
									Part.Transparency = not v29 and 1 or 0.5
									Part.CFrame = CFrame.lookAt(raycastResult.Position + v1014 / 2, raycastResult.Position + v1014)
									Part.Size = Vector3.new(GolemFissure.CrackWidth, GolemFissure.CrackHeight, v1014.Magnitude)
									Part.CollisionGroup = "Killers"
									Part.Name = tostring(n29)
									Part.Color = Instance3.Color
									Part.Material = Instance3.Material
									Part.Parent = Model
								end

								n28 += GolemFissure.StudInterval
								u868 = raycastResult.Position
								task.wait(GolemFissure.TimeInterval)
							end
						end)
						delay(GolemFissure.Endlag, function() -- line: 3428
							-- upvalues: p173 (copy)
							p173.AbilitiesDisabled = false
						end)
					end)

					return "Golem"
				end

				if p173.State.Oblation < 0 then
					p173:SetCooldownOf("Blossom", 1)

					return "Cancel"
				end

				p173:PlayVoiceline("Stigmatize", {
					Priority = 2
				})
				__pcallMethod("sv_DecreaseOblation", p173, 0)
				p173.AbilitiesDisabled = true

				local v649 = Util:CopyTable({
					Volume = 0.35,
					PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993
				})

				v649.Parent = p173.Rig.PrimaryPart
				Sounds:Play(p173.Config.Sounds.Blossom, v649)
				spawn(function() -- line: 3447
					-- upvalues: Util (copy), p173 (copy), Blossom (copy), cWait (copy), __pcallMethod (copy), __cullConstruct (copy), getConstructLimit (copy), Actors (copy), delay (copy)
					Util:CreateSpeedMultiplier(p173.Rig, 0.2, "PlacingBuilding", Blossom.Windup + Blossom.Endlag - 0.1, true)

					local v871 = cWait
					local Windup = Blossom.Windup
					local v873 = p173

					if v871(Windup, function() -- line: 140
						-- upvalues: Util (copy), v873 (copy)
						if Util:IsAlive(v873.Rig) and not v873.Rig:GetAttribute("Stunned") then
							return false
						end

						return true
					end) then
						p173.AbilitiesDisabled = false

						return
					end

					local raycastParams = RaycastParams.new()

					raycastParams.FilterType = Enum.RaycastFilterType.Exclude
					raycastParams.FilterDescendantsInstances = { workspace.Players }
					raycastParams.CollisionGroup = "Killers"
					raycastParams.RespectCanCollide = true

					local Position = p173:GetPivot().Position
					local raycastResult = workspace:Raycast(p173:GetPivot().Position, Vector3.new(0, -9, 0), raycastParams)
					local v877 = CFrame.new((if not raycastResult then Position + Vector3.new(-0, -20, -0) else raycastResult.Position)) * p173:GetPivot().Rotation
					local v878 = __pcallMethod("sv_GetBlockingConstruct", p173, v877.Position)

					if v878 then
						p173:PCallLocal("DenyBuild", v878.UUID)
						p173:SetCooldownOf("Blossom", 0)
						p173.AbilitiesDisabled = false

						return
					end

					__cullConstruct(p173, "Vine", (getConstructLimit(p173, "Vine")))
					__pcallMethod("sv_CreateConstruct", p173, "Vine", {
						CFrame = v877
					}):AddCallback("OnCharacterHit", function(p176) -- line: 3479
						-- upvalues: p173 (copy), Actors (copy)
						if tostring(p176.Parent) == "Survivors" then
							local v1018 = p173

							Actors:IncrementActorStats(v1018.Player, {
								Action = "Trapped Survivor with Vine",
								RewardType = "RegularKillerAction"
							})
							p173:PlayVoiceline("StigmatizeGrab", {
								Priority = 2
							})
						end
					end, "Reward")
					delay(Blossom.Endlag, function() -- line: 3486
						-- upvalues: p173 (copy)
						p173.AbilitiesDisabled = false
					end)
				end)

				return "Plant"
			end

			if s17 == "Plant" then
				p173.Animations.Stigmatize:Play(0.025, nil, 1.55)
				Util:ToggleSprinting("Blossom", false, Blossom.Windup + Blossom.Endlag)

				return
			end

			if s17 == "Golem" then
				p173.Animations.GolemFissure:Play(nil, nil, 0.8125)

				local GolemFissure = p173.Config.GolemFissure

				task.delay(GolemFissure.Windup, function() -- line: 3502
					-- upvalues: Util (copy), GolemFissure (copy)
					Util:ApplyCameraShake(0.1, GolemFissure.Endlag)
				end)
			end
		end
	},
	Unravel = {
		LayoutOrder = 5,
		Name = "Inflorescence",
		Icon = "rbxassetid://109425766636886",
		KeybindType = "AltAbility4",
		Callback = function(p177, _: string) -- line: 3516
			-- upvalues: v28 (copy), __pcallMethod (copy), Actors (copy), __playSound (copy), sv_Golem (copy)
			local _ = p177.Config.Unravel

			if v28 then
				if p177.State.GolemSpawnLocked then
					return "Cancel"
				end

				if p177.State.ControllingGolem then
					if p177.State.ControllingGolem.Empowered then
						return "Cancel"
					end

					__pcallMethod("sv_ReleaseGolem", p177, p177.State.ControllingGolem)

					return "Release"
				end

				local _, v655 = next(p177.State.Golems)

				if v655 then
					p177:PlayVoiceline("SwapGolem", {
						Priority = 2
					})
					__pcallMethod("sv_ControlGolem", p177, v655, "Control")

					return
				end

				if p177.Config.Oblation.Max > p177.State.Oblation then
					p177:SetCooldownOf("Unravel", 1)

					return "Cancel"
				end

				Actors:IncrementActorStats(p177.Player, {
					Action = "Summoned a Golem",
					RewardType = "RegularKillerAction"
				})

				local Pivot = p177:GetPivot()
				local v657 = p177.Config.Oblation.Max - p177.State.Oblation + 1

				__pcallMethod("sv_DecreaseOblation", p177, p177.Config.Oblation.Max)
				__playSound(p177, "GolemSpawned", {
					Position = Pivot.Position
				})

				local v658 = p177.Config.Golem.BaseLifetime + p177.Config.Golem.LifetimePerOblation * v657
				local v659 = sv_Golem.new(p177, Pivot, v658)
				local UUID = v659.UUID

				v659.Lifetime = v658
				v659.RemainingLifetime = v658
				v659.LifetimeToken = 0
				p177:PCallLocal("CreateGolem", {
					UUID = UUID,
					CFrame = Pivot,
					Lifetime = v658,
					RemainingLifetime = v658
				})
				p177:PCallAllClients("StartRoots")
				p177.Maid:Add(v659)
				v659.Empowered = false
				p177.State.Golems[UUID] = v659
				v659:AddCallback("OnDestroyed", function() -- line: 3565
					-- upvalues: __pcallMethod (copy), p177 (copy), v659 (copy), UUID (copy)
					__pcallMethod("sv_ReleaseGolem", p177, v659)

					if v659.Statue then
						__pcallMethod("sv_DestroyGolemStatue", p177, v659.Statue)
					end

					p177.State.Golems[UUID] = nil
					p177:PCallLocal("DestroyGolem", UUID)
					p177:PCallAllClients("HideAllRoots")
				end, "ServerOnDestroyed")
				__pcallMethod("sv_ControlGolem", p177, v659, "Newborn")

				return
			end
		end
	}
}

function t9.Created(_, p179) -- line: 3592
	-- upvalues: Maid (copy), v28 (copy), Util (copy), Network (copy), RunService (copy), __pcallMethod (copy), Actors (copy), Hitboxes (copy), spawn (copy), v30 (copy), Device (copy), TweenService (copy)
	local Config = p179.Config

	p179.Maid = Maid.new()
	p179.Meta = {}
	p179.Instances = {}
	p179.State = {}
	p179.State.Oblation = Config.Oblation.Start
	p179.State.OblationTickFlag = 0
	p179.State.OblationProgress = 0
	p179.State.KilledSurvivors = 0
	p179.State.Constructs = {}
	p179.State.ConstructCreationIndex = 0
	p179.State.Golems = {}
	p179.State.FlowersGenerated = {}
	p179.NetworkConnections = {}
	p179.ConnectionDictionary = {}
	p179.Rig:SetAttribute("Oblation", p179.State.Oblation)

	if v28 then
		task.spawn(function() -- line: 3616
			-- upvalues: Util (copy), p179 (copy)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabWindup, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShoot, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShootFailed, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabShootSuccess, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabWalk, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabThrow, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimSuccess, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimWalk, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GrabVictimThrow, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateEnter, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateIdle, true)
			Util:LoadAnimationFromID(p179.Rig, p179.Config.Animations.GolemStateExit, true)
		end)

		function p179.PCallAllClients(_: {[any]: any}, s19: string, ...) -- line: 3635
			-- upvalues: Network (copy), p179 (copy)
			warn("calling function", s19)
			Network:FireAllClientConnection(`{ p179.Player.Name }PCallAllClients`, "REMOTE_EVENT", s19, ...)
		end
		function p179.PCallLocal(_: {[any]: any}, s20: string, ...) -- line: 3640
			-- upvalues: Network (copy), p179 (copy)
			Network:FireClientConnection(p179.Player, `{ p179.Player.Name }PCallLocal`, "REMOTE_EVENT", s20, ...)
		end

		local t63 = {}

		p179.Maid:Add(RunService.Heartbeat:Connect(function(_: number) -- line: 3652
			-- upvalues: t63 (copy), Util (copy), __pcallMethod (copy), p179 (copy), Config (copy)
			for _, child in ipairs(workspace.Players.Survivors:GetChildren()) do
				if not t63[child] and Util:IsAlive(child) and child.Humanoid.Health <= child.Humanoid.MaxHealth / 2 then
					__pcallMethod("sv_AddOblationCharge", p179, Config.Oblation.BuildPerInjured)
					t63[child] = true
					child.AncestryChanged:Once(function() -- line: 3664
						-- upvalues: t63 (copy), child (copy)
						t63[child] = nil
					end)
				end
			end
		end))
		p179.NetworkConnections.EndAzureQTE = {
			`{ p179.Player.Name }EndAzureQTE`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }EndAzureQTE`, "REMOTE_EVENT", function(p180, p181, b13: boolean) -- line: 3673
			-- upvalues: Util (copy), p179 (copy), Actors (copy)
			if not Util:IsAlive(p180 and p180.Character) and p180.Character.Parent.Name == "Survivors" then
				return
			end

			local v889 = nil

			for _, v in pairs(p179.State.Constructs) do
				if p181 == v.Root then
					v889 = v

					break
				end
			end

			if not v889 or p180 ~= v889.WorkedOnBy then
				return
			end

			if Util:GetActor(p180) and b13 then
				Actors:IncrementActorStats(p180, {
					Action = "Disarmed an Azure trap",
					Money = 5,
					EXP = 5,
					RewardType = nil
				})
			end

			v889:GiveCharacterAtropa(p180.Character, p179.Config.AtropaOnDefuse)
			v889:EndQTE(b13)
		end)
		p179.NetworkConnections.UpdateMouse = {
			`{ p179.Player.Name }AzureUpdateMouse`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureUpdateMouse`, "UREMOTE_EVENT", function(p182, vector3: Vector3) -- line: 3705
			-- upvalues: p179 (copy)
			if p182 ~= p179.Player then
				p182:Kick()

				return
			end

			if vector3.X ~= vector3.X or vector3.Y ~= vector3.Y or vector3.Z ~= vector3.Z then
				p182:Kick()
			end

			if vector3.Magnitude <= 0.001 or math.isinf(vector3.Magnitude) then
				vector3 = Vector3.new(0, 0, 1)
			end

			p179.State.MousePosition = vector3
			p179.State.LastMouseUpdate = os.clock()
		end)
		p179.NetworkConnections.Grab = {
			`{ p179.Player.Name }AzureRequestGrab`,
			"REMOTE_FUNCTION"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureRequestGrab`, "REMOTE_FUNCTION", function(p183, p184) -- line: 3718
			-- upvalues: p179 (copy), Hitboxes (copy), spawn (copy), __pcallMethod (copy)
			if p183 ~= p179.Player then
				return false
			end

			if not p179.State.HomingActive then
				return false
			end

			if not Hitboxes:LineOfSight(p179.Rig, p184) then
				return false
			end

			p179.AbilitiesDisabled = true
			p179.DisabledAbilities = {}
			spawn(function() -- line: 3734
				-- upvalues: p179 (copy), __pcallMethod (copy), p184 (copy)
				p179.State.HomingActive = false
				__pcallMethod("sv_GrabSurvivor", p179, p184)
			end)

			return true
		end)
		p179.State.RootDistances = {
			[1] = {
				Distance = 0,
				Origin = nil
			},
			[2] = {
				Distance = 3.3333333333333335,
				Origin = nil
			},
			[3] = {
				Distance = 6.666666666666667,
				Origin = nil
			}
		}

		local vector3 = Vector3.new(0, 0, 0)

		p179.Maid:Add(RunService.Heartbeat:Connect(function() -- line: 3759
			-- upvalues: p179 (copy), vector3 (ref)
			local t64 = {}
			local v897 = p179.Rig.PrimaryPart.Position + Vector3.new(0, -p179.Rig.PrimaryPart.Size.Y / 2 * 3, 0)
			local Magnitude = (v897 - vector3).Magnitude

			if Magnitude <= 0.001 then
				return
			end

			for _, v in pairs(p179.State.RootDistances) do
				if v.Origin == nil then
					v.Origin = v897
				end

				local v901 = v.Distance + Magnitude

				if v901 >= 10 then
					t64[#t64 + 1] = {
						v.Origin,
						v897
					}
					v901 %= 10
					v.Origin = v897
				end

				v.Distance = v901
			end

			vector3 = v897

			local _, v903 = next(p179.State.Golems)

			if v903 == nil then
				return
			end

			local v904 = p179.State.ControllingGolem ~= nil

			for _, v in pairs(t64) do
				local v907 = v[1] - v[2]
				local v908 = if not (v907.Magnitude <= 0.001) then v907.Unit else Vector3.new(0, 0, 1)
				local v909 = CFrame.new(v[2], v[2] + v908) * CFrame.new((math.random() - 0.5) / 0.5 * 5 / 4, 0, -5)

				p179:PCallAllClients("GREP", v909, Vector3.new(5, 0, 10), not v904)
			end
		end))

		return
	end

	local v666 = p179.Player == v30
	local u667 = nil

	p179.NetworkConnections.PCallAllClients = {
		`{ p179.Player.Name }PCallAllClients`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }PCallAllClients`, "REMOTE_EVENT", function(p185, ...) -- line: 3814
		-- upvalues: __pcallMethod (copy), p179 (copy)
		__pcallMethod("cl_" .. p185, p179, ...)
	end)
	p179.NetworkConnections.BeginQTE = {
		`{ p179.Player.Name }AzureBeginQTE`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureBeginQTE`, "REMOTE_EVENT", function(p186) -- line: 3819
		-- upvalues: p179 (copy), u667 (ref), Network (copy)
		warn("client received message to begin qte")

		local Behavior = require(p179.Config.Instances.ClientQTEModules.Behavior)
		local UI = require(p179.Config.Instances.ClientQTEModules.UI)

		u667 = Behavior.new(UI, p186)
		u667:AddCallback("OnDestroyed", function(b14: boolean) -- line: 3827
			-- upvalues: u667 (ref), Network (copy), p179 (copy), p186 (copy)
			warn("client ondestroyed callback called")
			u667 = nil
			Network:FireServerConnection(`{ p179.Player.Name }EndAzureQTE`, "REMOTE_EVENT", p186, b14)
		end, "FireServer")
	end)
	p179.NetworkConnections.ServerForceEndQTE = {
		`{ p179.Player.Name }AzureForceQTEStop`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureForceQTEStop`, "REMOTE_EVENT", function(p187) -- line: 3836
		-- upvalues: u667 (ref)
		warn("client received message to end qte")

		if u667 and p187 == u667.WorkingOn then
			warn("client destroying qte object from server request")
			u667:Destroy()
		end
	end)
	p179.NetworkConnections.awdangit = {
		`{ p179.Player.Name }AzureQTEWarning`,
		"REMOTE_EVENT"
	}
	Network:SetConnection(`{ p179.Player.Name }AzureQTEWarning`, "REMOTE_EVENT", function(s21: string) -- line: 3845
		-- upvalues: Util (copy)
		Util:CreateWarning("son", s21)
	end)

	if v666 then
		p179.State.ActiveSeekers = {}
		p179.State.ConstructCounts = {
			GroundBulb = 0,
			Vine = 0
		}
		p179.NetworkConnections.PCallLocal = {
			`{ p179.Player.Name }PCallLocal`,
			"REMOTE_EVENT"
		}
		Network:SetConnection(`{ p179.Player.Name }PCallLocal`, "REMOTE_EVENT", function(p188, ...) -- line: 3853
			-- upvalues: __pcallMethod (copy), p179 (copy)
			__pcallMethod("lcl_" .. p188, p179, ...)
		end)
		p179.NetworkConnections.GetHover = {
			`{ p179.Player.Name }AzureGetHover`,
			"REMOTE_FUNCTION"
		}
		Network:SetConnection(`{ p179.Player.Name }AzureGetHover`, "REMOTE_FUNCTION", function() -- line: 3858
			-- upvalues: p179 (copy)
			if p179.State.SelectedGolem then
				return {
					p179.State.SelectedGolem,
					"Golem"
				}
			end

			if p179.State.SelectedSeeker then
				return {
					p179.State.SelectedSeeker,
					"Seeker"
				}
			end

			return nil
		end)

		local v668 = v30:GetAttribute("Device") or "PC"
		local CurrentCamera = workspace.CurrentCamera
		local Mouse = v30:GetMouse()
		local clone = p179.Config.Instances.OhMyGodBruh:Clone()

		clone.Parent = v30.PlayerGui.TemporaryUI
		p179.Maid:Add(clone)

		if Device:GetPlayerDevice() == "Mobile" then
			clone.Position = UDim2.fromScale(0.9, 0.075)
		end

		p179.Cache.OblationAbilityLocks = p179.Cache.OblationAbilityLocks or {}

		local function setOblationLock(s22: string, b15: boolean) -- line: 3881
			-- upvalues: p179 (copy), Util (copy)
			if b15 == p179.Cache.OblationAbilityLocks[s22] then
				return
			end

			p179.Cache.OblationAbilityLocks[s22] = b15
			Util:ToggleLockForAbilityIcon(s22, "Oblation", b15)
		end

		local n31 = -1
		local NumberValue = Instance.new("NumberValue")

		NumberValue.Value = 0
		p179.ConnectionDictionary.LocalTick = RunService.Heartbeat:Connect(function(dt: number) -- line: 3893
			-- upvalues: p179 (copy), n31 (ref), TweenService (copy), clone (copy), NumberValue (copy), CurrentCamera (copy), v668 (copy), Mouse (copy), __pcallMethod (copy), Util (copy)
			local v920 = 1 - 0.95 ^ (dt * 60)
			local v921 = p179.Rig:GetAttribute("Oblation") or 0
			local Start = p179.Config.Oblation.Start
			local Max = p179.Config.Oblation.Max
			local v924 = math.clamp((v921 - Start) / (Max - Start), 0, 1)

			if v921 ~= n31 then
				TweenService:Create(clone.Fill, TweenInfo.new(0.3), {
					Size = UDim2.fromScale(1.5, v924 * 0.9 + 0.35)
				}):Play()
				n31 = v921
			end

			if math.abs(v924 - 1) <= 0.001 then
				NumberValue.Value = math.lerp(NumberValue.Value, 90, v920)
			elseif math.abs(v924) <= 0.001 then
				NumberValue.Value = math.lerp(NumberValue.Value, 0, v920)
			end

			local Spawn = clone.Spawn

			Spawn.Rotation = Spawn.Rotation + NumberValue.Value * dt

			local Spawn2 = clone.Spawn

			Spawn2.Rotation = Spawn2.Rotation % 360

			if p179.State.ControllingGolem then
				p179.State.LastCameraCFrame = CurrentCamera.CFrame
				p179.State.LastCameraFocus = CurrentCamera.Focus
			end

			local v927 = if v668 ~= "PC" then Ray.new(CurrentCamera.CFrame.Position, CurrentCamera.CFrame.LookVector) else CurrentCamera:ScreenPointToRay(Mouse.X, Mouse.Y)
			local ray = Ray.new(v927.Origin, v927.Direction.Unit * 450)
			local raycastParams = RaycastParams.new()

			raycastParams.CollisionGroup = "Killers"
			raycastParams.FilterDescendantsInstances = {}
			raycastParams.FilterType = Enum.RaycastFilterType.Include

			if not p179.State.ControllingGolem then
				for _, v in pairs(p179.State.ActiveSeekers) do
					if v.HoverHitbox and v.HoverHitbox:GetAttribute("UUID") and v.Selectable then
						raycastParams:AddToFilter(v.HoverHitbox)
					end
				end

				local v932 = workspace:Spherecast(ray.Origin, 7, ray.Direction, raycastParams)

				if v932 and v932.Instance then
					local UUID = v932.Instance:GetAttribute("UUID")

					p179.State.SelectedSeeker = UUID
					p179.State.SelectedGolem = nil
				else
					p179.State.SelectedSeeker = nil
					p179.State.SelectedGolem = nil
				end
			else
				p179.State.SelectedSeeker = nil
				p179.State.SelectedGolem = nil
			end

			for k, _ in pairs(p179.State.ActiveSeekers) do
				__pcallMethod("cl_ConstructEvent", p179, {
					Type = "Seeker",
					UUID = k
				}, "UpdateSelectionStatus", k == p179.State.SelectedSeeker)
			end

			for _, v in pairs(p179.State.Golems) do
				local Highlight = v.Highlight
				local Statue = v.Statue

				if Highlight and Statue then
					__pcallMethod("lcl_ToggleStatueHighlight", p179, Highlight, false)
				end
			end

			local v940 = p179.State.ControllingGolem ~= nil
			local v941 = next(p179.State.Golems) ~= nil

			p179.Behavior.Abilities.Unravel.Name = if not v940 then if not v941 then not p179.State.SelectedSeeker and "Inflorescence" or "Create" else "Control" else "Burrowing"

			local v942 = not v940 and (not v941 and v921 < 15)

			if v942 == p179.Cache.OblationAbilityLocks.Unravel then
				return
			end

			p179.Cache.OblationAbilityLocks.Unravel = v942
			Util:ToggleLockForAbilityIcon("Unravel", "Oblation", v942)
		end)
		Network:SetConnection("SetTrackingMousePosition", "REMOTE_EVENT", function(vector3: Vector3) -- line: 3980
			-- upvalues: p179 (copy), spawn (copy), __pcallMethod (copy), RunService (copy), Network (copy), Util (copy), v30 (copy), TweenService (copy)
			p179.State.TrackingMousePosition = not vector3 or false

			if not vector3 then
				spawn(function() -- line: 3984
					-- upvalues: __pcallMethod (copy), p179 (copy)
					__pcallMethod("lcl_StartMouseTracking", p179)
				end)
				RunService:BindToRenderStep("MouseTracking", 1, function() -- line: 3988
					-- upvalues: p179 (copy), Network (copy)
					local CurrentCameraCFrame = workspace.CurrentCamera.CFrame
					local Unit = (CurrentCameraCFrame.LookVector - CurrentCameraCFrame.RightVector * 0.1 + CurrentCameraCFrame.UpVector * 0.2).Unit

					p179.State.MousePosition = Unit
					Network:FireServerConnection(`{ p179.Player.Name }AzureUpdateMouse`, "UREMOTE_EVENT", Unit)
				end)

				local v944 = Util:CreateFOVMultiplier(v30, 1, "AzureAiming")

				TweenService:Create(v944, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Value = 1.2
				}):Play()

				return
			end

			local v945 = Util:CreateFOVMultiplier(v30, 1.2, "AzureAiming", 0.7)

			TweenService:Create(v945, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 1
			}):Play()
			p179.State.MousePosition = vector3
			RunService:UnbindFromRenderStep("MouseTracking")
		end)
	end
end
function t9.Destroyed(_, p190) -- line: 4018
	-- upvalues: v27 (copy), __pcallMethod (copy), v28 (copy), v29 (copy), Network (copy)
	warn("actorInfo destroyed called", debug.traceback())

	if p190.Destroyed then
		warn("nononono")

		return
	end

	p190.Destroyed = true

	if v27 then
		__pcallMethod("lcl_SetGolemSpawnAbilityLocks", p190, false)
		__pcallMethod("lcl_SetGrabAbilityLocks", p190, false)
		__pcallMethod("lcl_SetGrabStaminaRegenReduction", p190, false)
		__pcallMethod("lcl_ClearRemoveAllFlowers", p190)
	end

	warn("Destroying maid......")
	p190.Maid:Destroy()

	local v677 = `{ not v28 and "CLIENT" or "SERVER" } | Destroyed Maid!`

	if v29 then
		warn(`[Azure]: { v677 }`)
	end

	for v678, v679 in p190.ConnectionDictionary do
		local v680 = `{ not v28 and "CLIENT" or "SERVER" } | Disconnected connection: { v679 }`

		if v29 then
			warn(`[Azure]: { v680 }`)
		end

		v679:Disconnect()
		p190.NetworkConnections[v678] = nil
	end

	for v681, v682 in p190.NetworkConnections do
		local v683 = `{ not v28 and "CLIENT" or "SERVER" } | Disconnected network connection: { v682[2] }/{ v682[1] }`

		if v29 then
			warn(`[Azure]: { v683 }`)
		end

		Network:RemoveConnection(v682[1], v682[2])
		p190.NetworkConnections[v681] = nil
	end

	for _, v685 in p190.Instances do
		if typeof(v685) == "table" then
			for _, v687 in v685 do
				if v687 and v687.Parent then
					local v688 = `{ not v28 and "CLIENT" or "SERVER" } | Removed instance reference: { v687 }`

					if v29 then
						warn(`[Azure]: { v688 }`)
					end

					v687:Destroy()
				end
			end
		else
			v685:Destroy()
		end
	end

	warn("actorInfo destroyed finished", debug.traceback())
end
function t9.OnIntroduction(_, p192, _, p194) -- line: 4070
	-- upvalues: Lighting (copy), Players (copy), Util (copy), spawn (copy), TweenService (copy)
	local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 3)
	local CurrentCamera = workspace.CurrentCamera

	local function __initialize() -- line: 4073
		-- upvalues: Lighting (copy), p192 (copy), Players (copy), Util (copy), p194 (copy), CurrentCamera (copy)
		Lighting:SetCustomLighting(p192.Config.Instances.VictoryLighting)
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true)
		Util:PlayDummyCutsceneAnimations(p192, p194, "Introduction")

		if not CurrentCamera then
			return
		end

		CurrentCamera.FieldOfView = 18
	end

	workspace.Misc:WaitForChild(p192.Player.Name .. "CameraRig", 3)

	local clone = p192.Config.Instances.Spawn:Clone()

	clone.PrimaryPart.Anchored = true
	clone:SetPrimaryPartCFrame(KillerCutsceneBackground.PrimaryPart.CFrame)
	clone.Parent = KillerCutsceneBackground
	game.Debris:AddItem(clone, 15)

	local v697 = Util:LoadAnimationFromID(clone, p192.Config.Animations.Introduction.SpawnRig, true)

	v697:Play(0)

	local timestamp = tick()

	v697.TimePosition = tick() - timestamp
	spawn(__initialize)
	task.delay(p194, function() -- line: 4098
		-- upvalues: Players (copy), Lighting (copy)
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil)
		Lighting:SetAsCurrentLighting()
	end)
	task.wait(1.2666666666666666)

	local MassInfectionShockwaveVignette = p192.Config.Instances.MassInfectionShockwaveVignette
	local v700 = MassInfectionShockwaveVignette and MassInfectionShockwaveVignette:Clone()

	v700.Name = "AZUREQUICKSHINE"
	v700.Parent = p192.Player.PlayerGui

	local ImageLabel = v700:FindFirstChildOfClass("ImageLabel")

	if MassInfectionShockwaveVignette then
		ImageLabel.ImageTransparency = 1
		TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play()
		task.delay(0.2, function() -- line: 4117
			-- upvalues: TweenService (copy), ImageLabel (copy)
			TweenService:Create(ImageLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play()
		end)
		task.delay(1, function() -- line: 4124
			-- upvalues: v700 (copy)
			v700:Destroy()
		end)
	end

	task.wait(1.5333333333333334)

	local MassInfectionShockwaveVignette2 = p192.Config.Instances.MassInfectionShockwaveVignette
	local v703 = MassInfectionShockwaveVignette2 and MassInfectionShockwaveVignette2:Clone()

	v703.Name = "AZUREQUICKSHINE"
	v703.Parent = p192.Player.PlayerGui

	local ImageLabel2 = v703:FindFirstChildOfClass("ImageLabel")

	if MassInfectionShockwaveVignette2 then
		ImageLabel2.ImageTransparency = 1
		TweenService:Create(ImageLabel2, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
			ImageTransparency = 0.8
		}):Play()
		task.delay(0.2, function() -- line: 4144
			-- upvalues: TweenService (copy), ImageLabel2 (copy)
			TweenService:Create(ImageLabel2, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
				ImageTransparency = 1
			}):Play()
		end)
		task.delay(1, function() -- line: 4151
			-- upvalues: v703 (copy)
			v703:Destroy()
		end)
	end
end
function t9.OnVictory(_: {[any]: any}, p195, p196, p197, p198) -- line: 4158
	-- upvalues: Players (copy), Lighting (copy), Util (copy), TweenService (copy), v30 (copy)
	if p195 == "Start" then
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true)

		local CurrentCamera = workspace.CurrentCamera

		CurrentCamera.FieldOfView = 40
		Lighting:SetCustomLighting(p196.Config.Instances.VictoryLighting)
		task.spawn(function() -- line: 4167
			-- upvalues: p196 (copy), p197 (copy), Util (copy), TweenService (copy), CurrentCamera (copy), p198 (copy)
			local timestamp = tick()
			local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5)
			local clone = p196.Config.Instances.GhostKnife:Clone()

			clone.Parent = p197.PrimaryPart
			clone.GhostWeld.Part0 = p197["Right Arm"]
			game.Debris:AddItem(clone, 15)

			local clone6 = p196.Config.Instances.Golem:Clone()

			p196.Config.Instances.AnimController:Clone().Parent = clone6
			clone6.PrimaryPart.Anchored = true
			clone6:SetPrimaryPartCFrame(KillerCutsceneBackground.PrimaryPart.CFrame)
			clone6.Parent = KillerCutsceneBackground
			clone6:PivotTo(clone6:GetPrimaryPartCFrame() * CFrame.new(0, -3, 0) * CFrame.Angles(0, 0, 0))
			game.Debris:AddItem(clone6, 15)

			local v950 = Util:LoadAnimationFromID(clone6, "rbxassetid://106484303976581", true)

			v950:Play(0)
			v950.TimePosition = tick() - timestamp
			TweenService:Create(CurrentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				FieldOfView = 55
			}):Play()
			task.wait(4.25)

			local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting)

			ColorCorrectionEffect.Name = "AzureStabCC"
			ColorCorrectionEffect.Contrast = 0
			ColorCorrectionEffect.Brightness = 0
			ColorCorrectionEffect.Saturation = 0
			ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1)
			TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				Brightness = 0,
				Contrast = 1,
				Saturation = 4,
				TintColor = Color3.new(0.72549, 0, 0.92549)
			}):Play()
			game.Debris:AddItem(ColorCorrectionEffect, p198)
			TweenService:Create(CurrentCamera, TweenInfo.new(2.5833333333333335, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				FieldOfView = 65
			}):Play()
			task.wait(2.5833333333333335)

			local ColorCorrectionEffect2 = Instance.new("ColorCorrectionEffect", game.Lighting)

			ColorCorrectionEffect2.Name = "AzureStabCC2"
			ColorCorrectionEffect2.Contrast = 0
			ColorCorrectionEffect2.Brightness = 0
			ColorCorrectionEffect2.TintColor = Color3.new(1, 1, 1)
			game.Debris:AddItem(ColorCorrectionEffect2, p198)
			TweenService:Create(ColorCorrectionEffect2, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Brightness = -2,
				Contrast = 1,
				Saturation = 3,
				TintColor = Color3.new(0, 0, 0)
			}):Play()
		end)

		return
	end

	if p195 == "End" then
		Players.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil)
		Lighting:SetAsCurrentLighting()

		local AzureStabCC = v30.PlayerGui:FindFirstChild("AzureStabCC")

		if AzureStabCC then
			AzureStabCC:Destroy()
		end

		local AzureStabCC2 = v30.PlayerGui:FindFirstChild("AzureStabCC2")

		if AzureStabCC2 then
			AzureStabCC2:Destroy()
		end
	end
end
function t9.OnInflictedDamage(p199, _, n32: number) -- line: 4246
	-- upvalues: __pcallMethod (copy)
	__pcallMethod("sv_AddOblationProgress", p199, n32 * p199.Config.Oblation.BuildPerDamage)
end
function t9.OnKill(p201, p202, _: number) -- line: 4250
	if p202.Parent == workspace.Players.Survivors then
		local State = p201.State

		State.KilledSurvivors = State.KilledSurvivors + 1
	end
end
function t9.OnExecution(_,actor,victim)
 return require(script.ExecutionCompatibility).Run(actor,victim)
end;


return t9


-- uploaded animation edits stay intact]==========]
targets[ [==========[ReplicatedStorage/Modules/Statuses]==========] ]=put([==========[ReplicatedStorage/Modules/Statuses]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Modules/Statuses]==========] ].Source=[==========[local t1 = {
	CurrentStatuses = {},
	StatusCounts = {}
}
local ReplicatedStorage = game:GetService("ReplicatedStorage")

game:GetService("CollectionService")

local RunService = game:GetService("RunService")
local Network = require(game.ReplicatedStorage.Modules.Network)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Util = require(game.ReplicatedStorage.Modules.Util)
local Signal = require(game.ReplicatedStorage.Modules.Misc.Signal)
local StatusEffects = game.ReplicatedStorage.Modules.StatusEffects

local function statusClient(target, ...)
	if typeof(target) == "Instance" and target:IsA("Player") then
		Network:FireClientConnection(target, ...)
	end
end

function t1.ApplyStatus(_: {[any]: any}, p1, s1: string, t3: {[any]: any}) -- line: 18
	-- upvalues: RunService (copy), t1 (copy), StatusEffects (copy), Util (copy), ReplicatedStorage (copy), Sounds (copy), Network (copy)
	assert(RunService:IsServer(), "Can only apply statuses on server.")

	if typeof(p1) ~= "Instance" then return end
	t3 = t3 or {}
	local v13 = p1:IsA("Model") and (game.Players:GetPlayerFromCharacter(p1) or p1) or p1
	local v14 = v13:IsA("Model") and v13 or v13:IsA("Player") and v13.Character
	if not v14 or not v14.Parent then return end

	t1.CurrentStatuses[v13] = t1.CurrentStatuses[v13] or {}

	local v15 = StatusEffects:FindFirstChild(tostring(s1), true)
	local v16 = v15 and require(v15)
	local v17 = t1.CurrentStatuses[v13][s1] ~= nil
	local v18 = t1.CurrentStatuses[v13][s1] or v16 and Util:CopyTable(v16)

	if v18 and v14 then
		local v19 = require(ReplicatedStorage.Modules.Actors).CurrentActors[v13]
        local incomingDurationScale=1
        if v19 and v19.Behavior and v19.Behavior.GetIncomingStatusDurationMultiplier then
            incomingDurationScale=v19.Behavior:GetIncomingStatusDurationMultiplier(v19,s1,v16 and v16.Data) or 1
            if incomingDurationScale~=1 or v18.JDIncomingScaled then
                t3=Util:CopyTable(t3 or {})
                t3.Duration=(tonumber(t3.Duration) or tonumber(v16 and v16.Data and v16.Data.Duration) or 10)*incomingDurationScale
            end
        end
		local v20 = v19 and v19.Config.StatusData

		if v20 and v20.ExcludeApplying and table.find(v20.ExcludeApplying, s1) then
			return
		end

		if v19 and v19.Behavior and v19.Behavior[`On{ s1 }Absolute`] then
			v19.Behavior[`On{ s1 }Absolute`](v19.Behavior, v19)
		end

		if v18.Level and t3 and t3.Level and t3.Level < v18.Level and not t3.Stackable then
			return
		end

		if v14:GetAttribute(`{ s1 }Disabled`) then
			return
		end

		for k, v in pairs(t3 or {}) do
			v18.Data[k] = v
		end

		if v19 then
			Sounds:PlayVoiceline(v19, `{ s1 }Status`, {
				Priority = 5
			})
		end


		if v17 then
			if v18.Data.TimeStackable == false then
				return
			end

			if t3.TimeStackable == false then
				return
			end

			v18.TimePast = 0
            if incomingDurationScale~=1 or v18.JDIncomingScaled then v18.TimeRequired=tonumber(v18.Data.Duration) or v18.TimeRequired end
            v18.JDIncomingScaled=incomingDurationScale~=1 or nil

			if v18.Data.Stackable then
				v18.Level = math.clamp(v18.Level + (t3 and t3.Level or 1), 1, v18.Data.MaxLevel or 99)
			elseif v18.Data.Level and v18.Data.Level > v18.Level then
				v18.Level = v18.Data.Level
			end

			if v18.Applied then
				v18:Applied()
			end

			statusClient(v13, "StatusUpdated", "REMOTE_EVENT", s1, {
				TimePast = 0,
				Level = v18.Level,
				Duration = v18.Data.Duration or v18.TimeRequired
			})

			if v19 and v19.Behavior and v19.Behavior[`On{ s1 }`] then
				v19.Behavior[`On{ s1 }`](v19.Behavior, v19)
			end

			return v18
		end

		v18.Player = v13
		v18.Character = v14
		v18.Level = v18.Data.Level or 1
		v18.AppliedFrom = t3.AppliedFrom or "None"
		v18.TimeRequired = tonumber(v18.Data.Duration) or 10
        v18.JDIncomingScaled=incomingDurationScale~=1 or nil
		v18.TimePast = 0

		local function __updateStatusData(t4: {[any]: any}) -- line: 128
			-- upvalues: v18 (copy), v19 (copy)
			if not t4 then
				return
			end

			if (t4.ExcludeIfAppliedFrom or "") == v18.AppliedFrom then
				return
			end

			local v62 = t4.TotalTimeMult or 0

			if v62 > 0 and v19 and v19.Hunting then
				v62 = if not v19.Hunting then v62 else 0.5
			end

			if v62 > 0 then
				local v63 = v18

				v63.TimeRequired = v63.TimeRequired * v62

				local Data = v18.Data

				Data.Duration = Data.Duration * v62
			end
		end

		if v20 and (v20.ExcludeIfAppliedFrom or "") ~= v18.AppliedFrom then
			local v27 = v20.TotalTimeMult or 0

			if v27 > 0 and v19 and v19.Hunting then
				v27 = if not v19.Hunting then v27 else 0.5
			end

			if v27 > 0 then
				v18.TimeRequired = v18.TimeRequired * v27

				local Data = v18.Data

				Data.Duration = Data.Duration * v27
			end
		end

		local PrimaryPart = v14.PrimaryPart

		if PrimaryPart and PrimaryPart.Parent then
			local v30 = Sounds:Play(v18.Data.SFX, {
				Looped = true,
				RollOffMinDistance = 16,
				RollOffMaxDistance = 48,
				Parent = PrimaryPart
			})

			if v30 then
				v30.Name = `{ s1 }StatusSFX`
				game.Debris:AddItem(v30, 30)
			end
		end

		t1.CurrentStatuses[v13][s1] = v18
		t1.StatusCounts[v13] = (t1.StatusCounts[v13] or 0) + 1
		if v18.Applied then v18:Applied() end
		if not t1.CurrentStatuses[v13] or t1.CurrentStatuses[v13][s1] ~= v18 then return end
		statusClient(v13, "StatusApplied", "REMOTE_EVENT", s1, v18, v18.Data)

		if v19 and v19.Behavior and v19.Behavior[`On{ s1 }`] then
			v19.Behavior[`On{ s1 }`](v19.Behavior, v19)
		end

		if t1:GetStatusCount(v13) >= 4 then
			require(ReplicatedStorage.Modules.AchievementUtil):IncrementAchievementProgress(v13, "LotsaStatuses")
		end

		t1.StatusApplied:Fire(v13, s1, v18, v17)

		return v18
	end
end
function t1.RemoveStatus(_, p3, p4) -- line: 186
	-- upvalues: t1 (copy), Network (copy), ReplicatedStorage (copy)
	if p3 and p3:IsA("Model") then
		p3 = game.Players:GetPlayerFromCharacter(p3) or p3
	end

	local v34 = t1.CurrentStatuses[p3] and t1.CurrentStatuses[p3][p4]

	if v34 then
		t1.CurrentStatuses[p3][p4] = nil
		t1.StatusCounts[p3] = math.max((t1.StatusCounts[p3] or 1) - 1, 0)
		if v34.Removed then
			v34:Removed()
		end

		statusClient(p3, "StatusRemoved", "REMOTE_EVENT", p4)

		local v35 = p3:IsA("Player") and p3.Character or p3
		local v36 = v35 and v35:FindFirstChild(`{ p4 }StatusSFX`, true)

		if v36 then
			game.Debris:AddItem(v36, 0.25)
			game.TweenService:Create(v36, TweenInfo.new(0.25), {
				Volume = 0
			}):Play()
		end

		local v37 = require(ReplicatedStorage.Modules.Actors).CurrentActors[p3]

		if v37 and v37.Behavior and v37.Behavior[`{ p4 }Ended`] then
			v37.Behavior[`{ p4 }Ended`](v37.Behavior, v37)
		end

	end

	if t1.CurrentStatuses[p3] and next(t1.CurrentStatuses[p3]) == nil then
		table.clear(t1.CurrentStatuses[p3])
		t1.CurrentStatuses[p3] = nil
		t1.StatusCounts[p3] = nil
	end
end
function t1.RemoveStatuses(_, p6, _) -- line: 230
	-- upvalues: t1 (copy)
	if p6 and p6:IsA("Model") then
		p6 = game.Players:GetPlayerFromCharacter(p6) or p6
	end

	for k, _ in pairs(t1.CurrentStatuses[p6] or {}) do
		t1:RemoveStatus(p6, k)
	end

	t1.CurrentStatuses[p6] = nil
	t1.StatusCounts[p6] = nil
end
function t1.GetStatusCount(_, p9) -- line: 246
	-- upvalues: t1 (copy)
	return t1.StatusCounts[p9] or -1
end
function t1.PlayerHasStatus(_, p11, p12) -- line: 250
	-- upvalues: t1 (copy)
	if typeof(p11) ~= "Instance" then return nil end
	local v48 = p11:IsA("Model") and (game.Players:GetPlayerFromCharacter(p11) or p11) or p11

	return t1.CurrentStatuses[v48] and t1.CurrentStatuses[v48][p12]
end
function t1.Start(_) -- line: 255
	-- upvalues: RunService (copy), Util (copy), t1 (copy), StatusEffects (copy), Network (copy)
	if RunService:IsServer() then
		Util.OnCharacterAdded(function(_, p15) -- line: 259
			-- upvalues: t1 (copy)
			t1:RemoveStatuses(p15)
		end)
		game.Players.PlayerRemoving:Connect(function(player) -- line: 264
			-- upvalues: t1 (copy)
			t1:RemoveStatuses(player)
		end)
		RunService.Heartbeat:Connect(function(dt: number) -- line: 268
			-- upvalues: t1 (copy)
			for v69, v70 in t1.CurrentStatuses do
				for v71, v72 in v70 do
					v72.TimePast = v72.TimePast + dt

					if not v69.Parent or not v72.Character.Parent or v72.TimePast >= v72.TimeRequired then
						t1:RemoveStatus(v69, v71)
					elseif v72.Heartbeat then
						v72:Heartbeat(dt)
					end
				end
			end
		end)
	elseif RunService:IsClient() then
		local LocalPlayer = game.Players.LocalPlayer
		local clone = script.StatusContainer:Clone()

		clone.Parent = LocalPlayer.PlayerGui.MainUI
		t1.CurrentStatuses[LocalPlayer] = {}

		local v52 = t1.CurrentStatuses[LocalPlayer]

		local function onStatusApplied(s2: string, t5: {[any]: any}, t6: {[any]: any}) -- line: 298
			-- upvalues: v52 (copy), LocalPlayer (copy), StatusEffects (copy), Util (copy), clone (copy), t1 (copy)
			local Level = t5.Level
			local Duration = t6.Duration
			local Icon = t6.Icon
			local Hidden = t6.Hidden

			if v52[s2] then
				local v80 = v52[s2]

				v80.TimePast = 0
				v80.TimeRequired = Duration
				v80.Level = Level
				v80.CurrentTimeDisplay = 123456789

				if v80.Info.Applied then
					v80.Info:Applied()
				end
			else
				local t7 = {
					TimePast = 0,
					TimeRequired = Duration,
					Level = Level,
					Player = LocalPlayer,
					Character = LocalPlayer.Character,
					Data = t6
				}
				local s2_2 = StatusEffects:FindFirstChild(s2, true)
				local v83 = Util:CopyTable(require(s2_2))

				v83.__index = v83
				t7.Info = setmetatable(t7, v83)

				if t7.Info.Applied then
					t7.Info:Applied()
				end

				t7.UI = script.StatusDisplay:Clone()
				t7.UI.Name = s2
				t7.UI.Timer.Text = Util:FormatTime(math.round(t7.TimeRequired - t7.TimePast), "Clock")
				t7.UI.Title.Text = `{ s2 } { Util:IntToRoman(t7.Level) }`
				t7.UI.IconHolder.Icon.Image = Icon or ""
				t7.UI.Visible = not Hidden
				t7.UI.Parent = clone
				v52[s2] = t7
			end

			t1.StatusApplied:FireDeferred(LocalPlayer, s2, t6, false)
		end
		local function onStatusUpdated(s3: string, t8: {[any]: any}) -- line: 345
			-- upvalues: v52 (copy), Util (copy), t1 (copy), LocalPlayer (copy)
			local v86 = v52[s3]

			if not v86 or not v86.UI then
				return
			end

			v86.TimePast = t8.TimePast or 0
			v86.TimeRequired = t8.Duration or v86.TimeRequired
			v86.Level = t8.Level or v86.Level
			v86.CurrentTimeDisplay = 123456789
			v86.UI.Timer.Text = Util:FormatTime(v86.CurrentTimeDisplay, "Clock")
			v86.UI.Title.Text = `{ s3 } { Util:IntToRoman(v86.Level) }`

			if v86.Info.Applied then
				v86.Info:Applied()
			end

			t1.StatusApplied:FireDeferred(LocalPlayer, s3, t8, true)
		end
		local function onStatusRemoved(s4: string) -- line: 368
			-- upvalues: v52 (copy)
			local v88 = v52[s4]

			if v88 then
				if v88.Info.Removed then
					v88.Info:Removed()
				end

				v88.UI:Destroy()
				v52[s4] = nil
			end
		end
		local function update(n1: number) -- line: 378
			-- upvalues: v52 (copy), Util (copy)
			for k, v in pairs(v52) do
				v.TimePast = v.TimePast + n1

				if v.Info.Heartbeat then
					v.Info:Heartbeat(n1)
				end

				local v92 = math.ceil(v.TimeRequired - v.TimePast)

				if v92 ~= v.CurrentTimeDisplay then
					v.CurrentTimeDisplay = v92
					task.defer(function() -- line: 388
						-- upvalues: v (copy), Util (copy), k (copy)
						if not v.UI or not v.UI.Parent then
							return
						end

						v.UI.Timer.Text = Util:FormatTime(v.CurrentTimeDisplay, "Clock")
						v.UI.Title.Text = `{ k } { Util:IntToRoman(v.Level) }`
					end)
				end

				if v.TimePast >= v.TimeRequired then
					if v.Info.Removed then
						v.Info:Removed()
					end

					if v.UI and v.UI.Parent then
						v.UI:Destroy()
					end

					v52[k] = nil
				end
			end
		end
		local function reset() -- line: 410
			-- upvalues: v52 (copy)
			for k, _ in pairs(v52) do
				local v95 = v52[k]

				if v95 then
					if v95.Info.Removed then
						v95.Info:Removed()
					end

					v95.UI:Destroy()
					v52[k] = nil
				end
			end
		end

		Network:SetConnection("StatusApplied", "REMOTE_EVENT", onStatusApplied)
		Network:SetConnection("StatusUpdated", "REMOTE_EVENT", onStatusUpdated)
		Network:SetConnection("StatusRemoved", "REMOTE_EVENT", onStatusRemoved)
		RunService.Heartbeat:Connect(update)
		LocalPlayer.CharacterAdded:Connect(reset)
	end

	for _, descendant in ipairs(StatusEffects:GetDescendants()) do
		if descendant:IsA("ModuleScript") and not descendant:HasTag("CannotInit") then
			local lib = require(descendant)

			if lib.Init then
				lib:Init()
			end
		end
	end
end

t1.StatusApplied = Signal.new()

return t1


-- uploaded animation edits stay intact]==========]
targets[ [==========[ReplicatedStorage/Modules/StatusEffects/Resistance]==========] ]=put([==========[ReplicatedStorage/Modules/StatusEffects/Resistance]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Modules/StatusEffects/Resistance]==========] ].Source=[==========[return {
	Data = {
		Duration = 10,
		MaxLevel = 10,
		Stackable = false,
		Description = "Makes you less susceptible to damage.\nEvery level of this status makes you receive 20% less damage."
	},
	Applied = function(p1) -- line: 11
		if game["Run Service"]:IsServer() and p1.Character then
			local num = tonumber(p1.Level * 20)

			if num then
				require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p1.Character, num, "ResistanceStatus", p1.Data.Duration)
			end
		end
	end,
	Removed = function(p2) -- line: 21
		if game["Run Service"]:IsServer() and p2.Character then
			require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p2.Character, 1, "ResistanceStatus", 0)
		end
	end
}


-- uploaded animation edits stay intact]==========]
targets[ [==========[ReplicatedStorage/Modules/StatusEffects/Vulnerable]==========] ]=put([==========[ReplicatedStorage/Modules/StatusEffects/Vulnerable]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Modules/StatusEffects/Vulnerable]==========] ].Source=[==========[
return {
	Data = {
		Duration = 10,
		MaxLevel = 10,
		Stackable = false,
		IsNegative = true,
		Description = "Makes you more susceptible to damage.\nEvery level of this status makes you receive 20% more damage."
	},
	Applied = function(p1) -- line: 12
		if game["Run Service"]:IsServer() and p1.Character then
			local num = tonumber(p1.Level * 20)

			if num then
				require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p1.Character, -num, "VulnerableStatus", p1.Data.Duration)
			end
		end
	end,
	Removed = function(p2) -- line: 22
		if game["Run Service"]:IsServer() and p2.Character then
			require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p2.Character, 1, "VulnerableStatus", 0)
		end
	end
}

-- uploaded animation edits stay intact]==========]
targets[ [==========[ReplicatedStorage/Modules/StatusEffects/Hemmorhage]==========] ]=put([==========[ReplicatedStorage/Modules/StatusEffects/Hemmorhage]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Modules/StatusEffects/Hemmorhage]==========] ].Source=[==========[local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

game:GetService("CollectionService")

local TweenService = game:GetService("TweenService")
local Util = require(ReplicatedStorage.Modules.Util)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Network = require(ReplicatedStorage.Modules.Network)
local Actors = require(ReplicatedStorage.Modules.Actors)
local v8 = RunService:IsServer()
local v9 = RunService:IsClient()
local t1 = {
	Order = 5,
	AbilityName = nil,
	RequestTitle = "Request Healing",
	NotificationTitle = "PLAYERNAME is bleeding and wants help!"
}
local t2 = {
	SoundId = "rbxassetid://7740696902"
}
local t3 = {
	SoundId = "rbxassetid://1489909826",
	Looped = true
}
local _ = {
	Healer = "rbxassetid://77885332459085",
	Victim = "rbxassetid://104000070312797"
}

local function updateBar(p1, p2, p3) -- line: 31
	-- upvalues: TweenService (copy)
	local v19 = math.clamp(p2, 0, p3) / p3
	local v20 = if v19 ~= 0 then 1 / v19 else 0

	TweenService:Create(p1.Clipping, TweenInfo.new(0.15), {
		Size = UDim2.fromScale(v19, 1)
	}):Play()
	TweenService:Create(p1.Clipping.Top, TweenInfo.new(0.15), {
		Size = UDim2.fromScale(v20, 1)
	}):Play()
end
local function hasTruthy(t4: {[any]: any}) -- line: 42
	if not t4 then
		return false
	end

	for _, v in pairs(t4) do
		if v then
			return true
		end
	end

	return false
end

return {
	Data = {
		Duration = 1e999,
		MaxLevel = 3,
		Description = "Slowly makes health unhealable.\nEffect can only be reversed by teammates.\nStacks will increase rate of effect."
	},
	Applied = function(p4) -- line: 62
		-- upvalues: Actors (copy), v8 (copy), ReplicatedStorage (copy), Util (copy), Network (copy), Sounds (copy), t3 (copy), RunService (copy), t1 (copy), v9 (copy)
		local Player = p4.Player
		local v26 = if not p4.Player:IsA("Model") then Player and Player.Character else p4.Player
		local v27 = if not p4.Player:IsA("Player") then nil else Actors.CurrentActors[Player]

		p4.ConnectionName = `{ not Player and "Unknown" or Player.Name }HemmorhageRequest`

		if v8 then
			if p4.Activated2 then
				v26:SetAttribute("HemmorhageProgress", 0)

				return
			end

			local Statuses = require(ReplicatedStorage.Modules.Statuses)
			local _ = p4.Data.Killer

			v26:SetAttribute("HemmorhageDecay", nil)
			v26:SetAttribute("HemmorhageProgress", 0)

			if v26.PrimaryPart and v26.PrimaryPart:FindFirstChild("HemmorhagePrompt") then
				return
			end

			p4.Particles = {}

			local v30 = v26:FindFirstChild("Torso") or v26.PrimaryPart

			for _, child in pairs(script.Particles:GetChildren()) do
				local clone = child:Clone()

				clone.Enabled = true
				clone.Parent = v30
				table.insert(p4.Particles, clone)
			end

			local t5 = {}

			p4.Healed = false
			p4.Healing = false

			local function attemptHeal(p5) -- line: 97
				-- upvalues: Player (copy), p4 (copy), Statuses (copy), v26 (copy), Util (copy), t5 (ref), Network (copy), Sounds (copy), t3 (copy), RunService (copy), Actors (copy)
				if not Player or not Player:IsA("Player") then
					p4.Healed = true
					Statuses:RemoveStatus(v26, "Hemmorhage")

					return "this person wasn't a player so we've just gone ahead and removed it automatically ok yeah"
				end

				if not p4 or p4.Healed or p4.Healing then
					return "Error"
				end

				if p5 == Player then
					return "You can't heal yourself."
				end

				if not Util:IsAlive(p5.Character) or not p5.Character:IsDescendantOf(workspace.Players.Survivors) then
					return "You're dead bruh"
				end

				if os.clock() - (t5[p5] or 0) > 15 then
					return "They haven't asked you yet."
				end

				if p4.Healed then
					return "They are fully healed already."
				end

				if p4.Healing then
					return "They are already being healed."
				end

				local v68 = v26
				local Humanoid = v68:FindFirstChild("Humanoid")
				local Actor = Util:GetActor(v68)
				local v71 = Player
				local Character = p5.Character
				local Humanoid2 = Character:FindFirstChild("Humanoid")
				local Actor2 = Util:GetActor(Character)
				local player = game.Players:GetPlayerFromCharacter(Character)

				local function getDistance() -- line: 138
					-- upvalues: Actor (copy), Actor2 (copy)
					if not Actor or (not Actor2 or not Actor.GetPivot or not Actor2.GetPivot) then
						return 999
					end

					return (Actor2:GetPivot().Position - Actor:GetPivot().Position).Magnitude
				end

				if not Humanoid or not Humanoid2 then
					return "This guy is dead."
				end

				if not Actor or not Actor2 then
					return "This person doesn't know what he's doing."
				end

				if ((if not not Actor and (not not Actor2 and (not not Actor.GetPivot and Actor2.GetPivot)) then (Actor2:GetPivot().Position - Actor:GetPivot().Position).Magnitude else 999)) > 9 then
					return "Get closer."
				end

				if not Actor.AbilitiesDisabled then
					local DisabledAbilities = Actor.DisabledAbilities
					local g86 = nil
					local v83 = nil
					local g91 = nil
					local v88 = nil
					local g96 = nil
					local v93 = nil
					local v78, g81

					if not DisabledAbilities then
						v78 = false
					else
						g81 = nil
						v78 = nil

						for _, v in pairs(DisabledAbilities) do
							if v then
								v78 = true
								g81 = true
							end

							if g81 then
								break
							end
						end

						if not g81 then
							v78 = false
						end
					end

					g81 = false

					if not v78 then
						local AbilityDisablers = Actor.AbilityDisablers

						if not AbilityDisablers then
							v83 = false
						else
							for _, v in pairs(AbilityDisablers) do
								if v then
									v83 = true
									g86 = true
								end

								if g86 then
									break
								end
							end

							if not g86 then
								v83 = false
							end
						end

						g86 = false

						if not v83 and not v68.PrimaryPart.Anchored then
							if not Actor2.AbilitiesDisabled then
								local DisabledAbilities2 = Actor2.DisabledAbilities

								if not DisabledAbilities2 then
									v88 = false
								else
									for _, v in pairs(DisabledAbilities2) do
										if v then
											v88 = true
											g91 = true
										end

										if g91 then
											break
										end
									end

									if not g91 then
										v88 = false
									end
								end

								g91 = false

								if not v88 then
									local AbilityDisablers2 = Actor2.AbilityDisablers

									if not AbilityDisablers2 then
										v93 = false
									else
										for _, v in pairs(AbilityDisablers2) do
											if v then
												v93 = true
												g96 = true
											end

											if g96 then
												break
											end
										end

										if not g96 then
											v93 = false
										end
									end

									g96 = false

									if not v93 and not Character.PrimaryPart.Anchored then
										local v97 = CFrame.new(0, 0, -3) * CFrame.Angles(0, 3.141592653589793, 0)
										local Pivot = Actor2:GetPivot()
										local Pivot2 = Actor:GetPivot()
										local cFrame = CFrame.new(Pivot.Position, (Vector3.new(Pivot2.Position.X, Pivot.Y, Pivot2.Position.Z)))

										if cFrame ~= cFrame then
											return "Something went wrong."
										end

										local raycastParams = RaycastParams.new()

										raycastParams.CollisionGroup = "Survivors"
										raycastParams.RespectCanCollide = true
										raycastParams.FilterType = Enum.RaycastFilterType.Exclude
										raycastParams.FilterDescendantsInstances = { workspace.Players }

										if workspace:Spherecast(Pivot.Position, 2, (cFrame * v97).Position - Pivot.Position, raycastParams) then
											return "There is something in the way."
										end

										if not workspace:Raycast((cFrame * v97).Position, Vector3.new(0, -5, 0), raycastParams) then
											return "They will fall. Move to flat ground."
										end

										Network:FireAllClientConnection("ShowHemmorhagePrompt", "REMOTE_EVENT", false, v26, p4.ConnectionName)
										task.spawn(function() -- line: 194
											-- upvalues: Util (copy), v68 (copy), Character (copy), Actor (copy), cFrame (copy), v97 (copy), Actor2 (copy), t5 (ref), p4 (copy), v26 (copy), v71 (copy), Sounds (copy), t3 (copy), Humanoid (copy), Humanoid2 (copy), Network (copy), player (copy), RunService (copy), Actors (copy), Statuses (copy), Player (copy)
											Util:ToggleAnchored(v68, "Hemmorhage", true)
											Util:ToggleAnchored(Character, "Hemmorhage", true)
											Util:GiveStackableAttribute(v68, "NoItems", "Hemmorhage")
											Util:GiveStackableAttribute(Character, "NoItems", "Hemmorhage")
											Actor:PivotTo(cFrame * v97)
											Actor2:PivotTo(cFrame)
											Actor:DisableAbilities("HealedHemmorhage", true)
											Actor2:DisableAbilities("HealingHemmorhage", true)
											t5 = {}
											p4.HealingConnections = {}
											p4.Healing = true

											local u132 = true
											local _ = os.clock
											local HemmorhageProgress = v26:GetAttribute("HemmorhageProgress")
											local n1 = 0
											local v136 = `{ v71.Name }HemmorhageCancel`
											local v137 = Sounds:Play(t3, {
												Parent = v68.PrimaryPart
											})
											local Health = Humanoid.Health

											p4.HealingConnections.HealthChangedVictim = Humanoid.HealthChanged:Connect(function(n2: number) -- line: 220
												-- upvalues: Health (ref), u132 (ref)
												if n2 < Health then
													u132 = false
												end

												Health = n2
											end)

											local Health2 = Humanoid2.Health

											p4.HealingConnections.HealthChangedVictim = Humanoid2.HealthChanged:Connect(function(n3: number) -- line: 228
												-- upvalues: Health2 (ref), u132 (ref)
												if n3 < Health2 then
													u132 = false
												end

												Health2 = n3
											end)
											Network:SetConnection(v136, "REMOTE_EVENT", function(p6) -- line: 235
												-- upvalues: v71 (copy), player (copy), u132 (ref)
												if p6 == v71 or p6 == player then
													u132 = false
												end
											end)
											Network:FireClientConnection(v71, "HemmorhageHealStart", "REMOTE_EVENT", v71, player)
											Network:FireClientConnection(player, "HemmorhageHealStart", "REMOTE_EVENT", v71, player)

											local g140 = nil

											repeat
												if not u132 or not Util:IsAlive(v68) or not Util:IsAlive(Character) or not (((if not not Actor and (not not Actor2 and (not not Actor.GetPivot and Actor2.GetPivot)) then (Actor2:GetPivot().Position - Actor:GetPivot().Position).Magnitude else 999)) < 6) or p4.Healed then
													g140 = true
												end

												if g140 then
													break
												end

												local v141 = n1 * 100 / 8
												local HemmorhageProgress2 = v26:GetAttribute("HemmorhageProgress")

												v26:SetAttribute("HemmorhageProgress", HemmorhageProgress2 + v141)
												n1 = RunService.PostSimulation:Wait()
												HemmorhageProgress = (not p4 or not v26) and 1e999 or v26:GetAttribute("HemmorhageProgress")

												if p4.Healed then
													g140 = true
												end

												if g140 then
													break
												end
											until HemmorhageProgress >= 100

											if not g140 then
												if not g140 then
													Actors:IncrementActorStats(player, {
														Action = "Healed a Hemmorhaged Survivor",
														Money = 10,
														EXP = 30
													})
												end
											end

											g140 = false

											if Actor then
												Actor:DisableAbilities("HealedHemmorhage", false)
											end

											if Actor2 then
												Actor2:DisableAbilities("HealingHemmorhage", false)
											end

											Network:RemoveConnection(v136, "REMOTE_EVENT")

											if v71 then
												Network:FireClientConnection(v71, "HemmorhageHealStop", "REMOTE_EVENT", v71, player)
											end

											if player then
												Network:FireClientConnection(player, "HemmorhageHealStop", "REMOTE_EVENT", v71, player)
											end

											if v137 then
												v137:Destroy()
											end

											Util:RemoveStackableAttribute(v68, "Airborne", "HemmorHeal")
											Util:RemoveStackableAttribute(Character, "Airborne", "HemmorHeal")
											Util:RemoveStackableAttribute(v68, "NoItems", "Hemmorhage")
											Util:RemoveStackableAttribute(Character, "NoItems", "Hemmorhage")
											Util:ToggleAnchored(v68, "Hemmorhage", false)
											Util:ToggleAnchored(Character, "Hemmorhage", false)

											for _, v in pairs(p4.HealingConnections) do
												v:Disconnect()
											end

											p4.HealingConnections = nil
											p4.Healing = false

											if not p4.Healed and HemmorhageProgress >= 100 then
												p4.Healed = true
												Statuses:RemoveStatus(Player, "Hemmorhage")
												Actors:CreateChatInteraction(v71, "Thanks/HemmorhageAsk", Actor2)
											end
										end)

										return nil
									end
								end
							end

							return "You seem occupied with something."
						end
					end
				end

				return "They seem occupied with something."
			end

			Network:SetConnection(p4.ConnectionName, "REMOTE_EVENT", function(p7) -- line: 314
				-- upvalues: attemptHeal (copy), Network (copy)
				local v103 = attemptHeal(p7)

				if v103 then
					Network:FireClientConnection(p7, "HemmorhageDisplayWarning", "REMOTE_EVENT", v103)
				end
			end)

			if v27 then
				v27.Config.Requesting = v27.Config.Requesting or {}
				v27.Config.Requesting.HemmorhageAsk = Util:CopyTable(t1)

				function v27.Config.Requesting.HemmorhageAsk.Callback(p8, p9) -- line: 326
					-- upvalues: p4 (copy), t5 (ref), Network (copy), v26 (copy)
					game.Players:GetPlayerFromCharacter(p8)

					local player = game.Players:GetPlayerFromCharacter(p9)

					if p4.Healing then
						return
					end

					t5[player] = os.clock()
					Network:FireClientConnection(player, "ShowHemmorhagePrompt", "REMOTE_EVENT", true, v26, p4.ConnectionName)
				end
			end

			for _, player in ipairs(game.Players:GetPlayers()) do
				if player ~= Player then
					Network:FireClientConnection(player, "ReplicateHemmorhageRequest", "REMOTE_EVENT", Player, true)
				end
			end
		elseif v9 and v27 and not p4.Activated2 then
			local SurvivorRequests = require(ReplicatedStorage.Systems.Character.Game.SurvivorRequests)

			if v27 then
				v27.Cache = v27.Cache or {}

				if not v27.Cache.HemmorhageTutorialNode then
					local v39 = Player:GetAttribute("Device") ~= "Mobile" and "clicking" or "tapping"

					Util:CreateWarning("HemmorhageWarn", `You are Hemmorhaged! Use a Medkit or request another Survivor to remove it by { v39 } on them!`)
				end

				v27.Cache.HemmorhageTutorialNode = true
			end

			v27.Config.Requesting = v27.Config.Requesting or {}
			v27.Config.Requesting.HemmorhageAsk = Util:CopyTable(t1)
			SurvivorRequests:UpdateAll()
		end

		p4.Activated2 = true
	end,
	Removed = function(p10) -- line: 372
		-- upvalues: Actors (copy), v8 (copy), Util (copy), Sounds (copy), t2 (copy), Network (copy), v9 (copy), ReplicatedStorage (copy)
		local Player = p10.Player
		local v42 = if not p10.Player:IsA("Model") then Player and Player.Character else p10.Player
		local v43 = if not p10.Player:IsA("Player") then nil else Actors.CurrentActors[Player]

		if v8 then
			require(game.ReplicatedStorage.Modules.Statuses)

			local v44 = v42 and v42:FindFirstChild("Humanoid")

			p10.Healed = true

			if p10.Particles then
				for _, v in ipairs(p10.Particles) do
					v:Destroy()
				end
			end

			if Util:IsAlive(v42) then
				Sounds:Play(t2, {
					Parent = v42.PrimaryPart
				})
			end

			if v42 and v44 then
				local n4 = 0

				task.spawn(function() -- line: 398
					-- upvalues: v42 (copy), Util (copy), n4 (ref), v44 (copy)
					v42:SetAttribute("HemmorhageDecay", true)

					while Util:IsAlive(v42) and v42:GetAttribute("HemmorhageDecay") do
						while n4 >= 0.4 do
							local v107 = v44:GetAttribute("HardDamage") or 0

							v44:SetAttribute("HardDamage", (math.max(0, v107 - 1)))
							n4 -= 0.4
						end

						if v44:GetAttribute("HardDamage") and v44:GetAttribute("HardDamage") <= 0 then
							v44:SetAttribute("HardDamage", 0)

							break
						end

						n4 += task.wait()
					end

					if v42 then
						v42:SetAttribute("HemmorhageDecay", nil)
					end
				end)
				v42:SetAttribute("HemmorhageProgress", nil)
			end

			Network:RemoveConnection(p10.ConnectionName, "REMOTE_EVENT")

			if v43 and v43.Config then
				v43.Config.Requesting = v43.Config.Requesting or {}
				v43.Config.Requesting.HemmorhageAsk = nil
			end

			for _, player in ipairs(game.Players:GetPlayers()) do
				if player ~= Player then
					Network:FireClientConnection(player, "ReplicateHemmorhageRequest", "REMOTE_EVENT", Player, false)
				end
			end

			return
		end

		if v9 then
			local SurvivorRequests = require(ReplicatedStorage.Systems.Character.Game.SurvivorRequests)

			if v43 then
				v43.Config.Requesting = v43.Config.Requesting or {}
				v43.Config.Requesting.HemmorhageAsk = nil
				SurvivorRequests:UpdateAll()
			end
		end
	end,
	Heartbeat = function(p11, p12) -- line: 448
		-- upvalues: v8 (copy), Util (copy)
		local Player = p11.Player
		local v54 = if not p11.Player:IsA("Model") then Player and Player.Character else p11.Player

		if v8 then
			if not p11.BloodCounter then
				p11.BloodCounter = 0
			end

			if not p11.OrbCounter then
				p11.OrbCounter = 0
			end

			p11.BloodCounter = p11.BloodCounter + p12

			local Humanoid = v54:FindFirstChild("Humanoid")

			if not Util:IsAlive(v54) then
				p11.Healed = true
				require(game.ReplicatedStorage.Modules.Statuses):RemoveStatus(v54, "Hemmorhage")

				return
			end

			local Killer = p11.Data.Killer

			if not Killer then
				return
			end

			local PrimaryPart = v54.PrimaryPart
			local v58 = Killer and (Killer.Rig and Killer.PrimaryPart)
			local Magnitude = vector.create(PrimaryPart.AssemblyLinearVelocity.X, 0, PrimaryPart.AssemblyLinearVelocity.Z).Magnitude

			if not v58 or not (PrimaryPart.Position - v58.Position).Magnitude then
			end

			local v60 = Killer and (Killer.Chases and Killer.Chases[v54])
			local v61 = Magnitude > (v54:GetAttribute("BaseSpeed") or 16) + 2
			local v62 = if not v60 then not v61 and 1 or 1.25 else 0.5

			p11.OrbCounter = p11.OrbCounter + p12 * v62

			if p11.BloodCounter >= 0.8 / (0.5 + p11.Data.Level / 2) then
				local v63 = Humanoid:GetAttribute("HardDamage") or 0

				if v63 + 1 >= Humanoid.MaxHealth - 1 then
					Humanoid:SetAttribute("HardDamage", Humanoid.MaxHealth - 1)
				else
					Humanoid:SetAttribute("HardDamage", v63 + 1)
				end

				p11.BloodCounter = 0
			end

			if p11.OrbCounter >= 8 / (0.33 + p11.Data.Level / 3) and Killer and Killer.Rig and Killer.Rig.PrimaryPart then
				if Killer and Killer.Behavior and Killer.Behavior.SpawnBloodOrb then
					Killer.Behavior.SpawnBloodOrb(Killer, PrimaryPart.Position, v54)
				end

				p11.OrbCounter = 0
			end
		end
	end,
	Init = function(_) -- line: 512
		-- upvalues: v8 (copy), v9 (copy), Network (copy), Util (copy), RunService (copy), updateBar (copy), Actors (copy), t1 (copy)
		if v8 then
			return
		end

		if v9 then
			local LocalPlayer = game.Players.LocalPlayer
			local t6 = {}

			Network:SetConnection("HemmorhageHealStart", "REMOTE_EVENT", function(p14, _) -- line: 519
				-- upvalues: LocalPlayer (copy), Util (copy), RunService (copy), updateBar (copy), Network (copy), t6 (copy)
				local ControlModule = require(game.Players.LocalPlayer.PlayerScripts.PlayerModule.ControlModule)
				local v111 = p14 ~= LocalPlayer and "rbxassetid://77885332459085" or "rbxassetid://104000070312797"
				local v112 = Util:LoadAnimationFromID(LocalPlayer.Character, v111, false)
				local t7 = {}
				local elapsed = os.clock()
				local u115 = false
				local clone = game.ReplicatedStorage.Assets.UI.ProgressBar:Clone()

				clone.Title.Text = "Healing"
				clone.Parent = LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI")

				local function getAttribute() -- line: 531
					-- upvalues: p14 (copy)
					return p14 and (not not p14.Character and p14.Character:GetAttribute("HemmorhageProgress")) or 0
				end

				v112:Play()
				table.insert(t7, RunService.PreRender:Connect(function(_) -- line: 537
					-- upvalues: clone (copy), updateBar (copy), p14 (copy), elapsed (copy), u115 (ref), ControlModule (copy), Network (copy)
					if not clone or not clone:FindFirstChild("Bar") then
						return
					end

					updateBar(clone.Bar, p14 and (not not p14.Character and p14.Character:GetAttribute("HemmorhageProgress")) or 0, 100)

					if os.clock() - elapsed > 0.4 and not u115 and workspace.CurrentCamera.CFrame:VectorToWorldSpace(ControlModule:GetMoveVector()) ~= Vector3.new(0, 0, 0) then
						u115 = true
						Network:FireServerConnection(`{ p14.Name }HemmorhageCancel`, "REMOTE_EVENT")
					end
				end))
				t6[p14.Character] = {
					Animation = v112,
					Connections = t7,
					UI = clone
				}
			end)
			Network:SetConnection("HemmorhageHealStop", "REMOTE_EVENT", function(p17, _) -- line: 558
				-- upvalues: t6 (copy)
				local v120 = t6[p17.Character]

				if v120 then
					v120.Animation:Stop()

					if v120.UI then
						v120.UI:Destroy()
					end

					for _, v in pairs(v120.Connections) do
						v:Disconnect()
					end
				end
			end)
			Network:SetConnection("ReplicateHemmorhageRequest", "REMOTE_EVENT", function(p19, b1: boolean) -- line: 573
				-- upvalues: Actors (copy), Util (copy), t1 (copy)
				local v125 = Actors.CurrentActors[p19]

				if not v125 then
					return
				end

				if b1 then
					v125.Config.Requesting = v125.Config.Requesting or {}
					v125.Config.Requesting.HemmorhageAsk = Util:CopyTable(t1)

					return
				end

				if v125.Config.Requesting then
					v125.Config.Requesting.HemmorhageAsk = nil
				end
			end)
			Network:SetConnection("ShowHemmorhagePrompt", "REMOTE_EVENT", function(p20, p21, s1: string) -- line: 584
				-- upvalues: Util (copy), Network (copy)
				if not Util:IsAlive(p21) then
					return
				end

				local HemmorhagePrompt = p21.PrimaryPart:FindFirstChild("HemmorhagePrompt")

				if HemmorhagePrompt then
					HemmorhagePrompt:Destroy()
				end

				if p20 then
					local clone = script.Prompt:Clone()

					clone.Parent = p21.PrimaryPart
					clone.Name = "HemmorhagePrompt"
					game.Debris:AddItem(clone, 13)
					clone.Triggered:Connect(function() -- line: 599
						-- upvalues: Network (copy), s1 (copy)
						Network:FireServerConnection(s1, "REMOTE_EVENT")
					end)
				end
			end)
			Network:SetConnection("HemmorhageDisplayWarning", "REMOTE_EVENT", function(p22) -- line: 604
				-- upvalues: Util (copy)
				Util:CreateWarning("HemmorhageWarning", p22)
			end)
		end
	end
}


-- uploaded animation edits stay intact]==========]
targets[ [==========[ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]==========] ]=put([==========[ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]==========],"ModuleScript");targets[ [==========[ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]==========] ].Source=[==========[local t1 = {}
local hiddenCommands = {ForceNextMap=true,ForceNextGamemode=true,ForceNextKiller=true,ForceRoundEnd=true,ForceIntermissionEnd=true,ToggleMapVoting=true,MaxKillerCap=true}
local lockedCommands = {ToggleTimer=true,ToggleFriendlyFire=true}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getGroupRank()

	local LocalPlayer = Players.LocalPlayer

	if game:GetService("RunService"):IsStudio() then
		return 255
	end

	if workspace:GetAttribute("Testing") then
		return 255
	end

	if LocalPlayer.UserId <= 0 then
		return 255
	end

	if game.CreatorType == Enum.CreatorType.User and LocalPlayer.UserId == game.CreatorId then
		return 255
	end

	local rank = LocalPlayer:GetAttribute("Rank")
    if type(rank) == "number" then return rank end
    local n1 = 0

	if game.CreatorType == Enum.CreatorType.Group then
		pcall(function()

			n1 = LocalPlayer:GetRankInGroup(game.CreatorId)
		end)
	end

	return n1
end
local function checkVIPOwner()

	local LocalPlayer = Players.LocalPlayer

	return workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
end

function t1.Start(_)

	local Initializer = require(ReplicatedStorage.Initializer)
	local Network = require(ReplicatedStorage.Modules.Network)

	t1.ModMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("ModPanel", script.ModScreen)

	local Contents = t1.ModMenu.Menu.ModContainer.Contents
	local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations)
	local Templates = ReplicatedStorage.Systems.Player.UI.Menus.Settings.Templates
	local Templates2 = script.Templates

	task.spawn(function()

		local LocalPlayer = Players.LocalPlayer
		local v18 = workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
		local v19 = getGroupRank()

		local function createCommandUI(p2)

			if hiddenCommands[p2.Name] then return end
			if p2.RequiredRank and ((not v18 or not p2.AllowedInVIP) and (GroupRankTranslations[p2.RequiredRank] or (tonumber(p2.RequiredRank) or 255)) > v19) then
				return
			end

			local clone = Templates2.Command:Clone()

			clone.Title.Visible = p2.Title ~= nil and p2.Title ~= false
			clone.Title.Text = tostring(p2.Title)
			clone.LayoutOrder = tonumber(p2.LayoutOrder) or 0
			clone.ZIndex = 1
			clone.Parent = Contents

            clone.Name = p2.Name or "Command"
            if lockedCommands[p2.Name] then
                clone.Title.Text = p2.Name == "ToggleTimer" and "Disable Timer" or "Friendly Fire"
                clone.Execute.Visible = true
                clone.Execute.Active = false
                clone.Execute.Selectable = false
                clone.Execute.AutoButtonColor = false
                clone.Execute.Title.Text = "Not your decision."
                clone.Execute.Title.TextColor3 = Color3.fromRGB(255, 70, 70)
                return
            end
			if p2.DisplayedAttribute then
				clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				workspace:GetAttributeChangedSignal((tostring(p2.DisplayedAttribute))):Connect(function()

					clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				end)
			end

			local t2 = {}
			local t3 = {}

			local function resetParamsToDefault()

				for k, v in pairs(p2.Parameters or {}) do
					t2[k] = v.DefaultValue
				end

				for _, v in pairs(t3) do
					v.Value = v.DefaultValue
					v:OnUpdate()
				end
			end

			resetParamsToDefault()

			for k, v in pairs(p2.Parameters or {}) do
				local v33 = Templates2:FindFirstChild(`{ tostring(v.Type) }Parameter`)

				if v33 then
					local clone2 = v33:Clone()

					clone2.LayoutOrder = k + 10
					clone2.Title.Visible = v.Title ~= nil and v.Title ~= false
					clone2.Title.Text = tostring(v.Title)
					clone2.Parent = clone

					local v35 = ({
						Textbox = "String"
					})[v.Type] or v.Type

					if v35 then
						local v36 = Instance.new(`{ v35 }Value`)

						v36.Value = v.DefaultValue or v36.Value
						v36.Parent = clone2

						for k2, v2 in pairs(v.Metadata or {}) do
							local v39 = v2
							local SharedModeratorCommands = require(ReplicatedStorage.Modules.Misc.SharedModeratorCommands)

							v36:SetAttribute(k2, typeof(v39) == "function" and v39() or (typeof(v39) == "string" and (not not SharedModeratorCommands[v39] and SharedModeratorCommands[v39]()) or v39))
						end

						if tostring(v.Title):find("Player") then
							local function updateOptions()

								local v51 = v.Metadata and (not not v.Metadata.AllPlayersOptionDisabled and {}) or { "All" }

								for _, player in pairs(Players:GetPlayers()) do
									table.insert(v51, player.Name)
								end

								local v54 = table.concat(v51, "|")

								v36:SetAttribute("Options", v54)
							end

							updateOptions()
							Players.PlayerAdded:Connect(updateOptions)
							Players.PlayerRemoving:Connect(updateOptions)
						end

						local v42 = Templates:FindFirstChild((tostring(v.Type)))

						if v42 then
							local v43 = require(v42):CreateSettingUI(v36, clone2, function(p3)

								t2[k] = p3

								if not p2.Executable then
									require(ReplicatedStorage.Modules.Network):FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))

									if p2.ResetOnExecution then
										resetParamsToDefault()
									end
								end
							end)

							v43:OnUpdate()
							v43.DefaultValue = v.DefaultValue
							table.insert(t3, v43)
						end
					end
				end
			end

			local Sounds = require(ReplicatedStorage.Modules.Sounds)

			clone.Execute.Visible = p2.Executable == true
			clone.Execute.Title.Text = p2.ExecuteTitle or "Execute"
			clone.Execute.Activated:Connect(function()

				Network:FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))
				Sounds:Play("switch")

				if p2.ResetOnExecution then
					resetParamsToDefault()
				end
			end)
			clone.Execute.MouseEnter:Connect(function()

				Sounds:Play("hover")
			end)
			clone.Execute.MouseLeave:Connect(function()

				Sounds:Play("hoverEnd")
			end)
		end

		local v21 = Network:FireServerConnection("GetCommandData", "REMOTE_FUNCTION")

		for _, v in pairs(type(v21) == "table" and v21 or {}) do
            local ok, err = pcall(createCommandUI, v)
            if not ok then warn("Command panel row failed: " .. tostring(err)) end
        end

		if v18 or v19 >= (GroupRankTranslations.Moderator or 200) then
			require(ReplicatedStorage.Modules.CombatUIRepairs).CommandButton(t1.ModMenu)
			UserInputService.InputBegan:Connect(function(input, gameProcessed)

				if gameProcessed then
					return
				end

				if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonStart then
					t1.ModMenu:ToggleMenu()
				end
			end)
		end
	end)
end

return t1


-- uploaded animation edits stay intact]==========]
local function apply()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play before installing the combined FBM fix.")
local function find(path)local object=game;for segment in path:gmatch("[^/]+")do object=object and object:FindFirstChild(segment)end;return object end
local changes={
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);]==========],after=[==========[local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);
local GrabOwnership = require(game.ReplicatedStorage.Modules.GrabOwnership);]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                    if v332 then
                                        return;
                                    elseif not v10:GetEntityType(v333) then]==========],after=[==========[                                    if v332 then
                                        return;
                                    elseif not GrabOwnership.CanEnter(v310.Rig, v333, "DemonicPursuit") then
                                        return;
                                    elseif not v10:GetEntityType(v333) then]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;]==========],after=[==========[                                        local pursuitLease = GrabOwnership.BeginPursuit(v310, v333)
                                        if not pursuitLease then return end
                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                        v346:Play(0.05);]==========],after=[==========[                                        pursuitLease.VictimTrack = v346
                                        v346:Play(0.05);]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            for v352, v353 in pairs(v347) do]==========],after=[==========[                                            if not pursuitLease.Active then
                                                if v351 then v351:Disconnect(); v351 = nil end
                                                return
                                            end
                                            for v352, v353 in pairs(v347) do]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;]==========],after=[==========[                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                if next(v347) then pursuitLease:Release("Interrupted") else pursuitLease:MarkComplete() end
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            task.delay(5, function() --[[ Line: 1489 ]]
                                                -- upvalues: v351 (ref)
                                                if v351 then
                                                    v351:Disconnect();
                                                    v351 = nil;
                                                end;
                                            end);]==========],after=[==========[                                            if not next(v347) then pursuitLease:MarkComplete(); if v351 then v351:Disconnect(); v351 = nil end end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");]==========],after=[==========[                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");
                                local pursuitLease = v310.Cache and v310.Cache.FBMPursuitLease
                                if pursuitLease then pursuitLease:Release("Completed") end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                            task.wait(v356);
                            v310.AbilitiesDisabled = false;]==========],after=[==========[                            task.wait(v356);
                            if not v310.Rig or not v310.Rig.Parent or not v310.Rig.PrimaryPart then
                                local lease = v310.Cache and v310.Cache.FBMPursuitLease
                                if lease then lease:Release("Interrupted") end
                                return
                            end
                            v310.AbilitiesDisabled = false;]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");]==========],after=[==========[                                            if not pursuitLease.Active or not v310.Rig or not v310.Rig.Parent or not v310.Rig.PrimaryPart then return end
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[Util:CreateSpeedMultiplier(u650.Rig, 0.01, "Stimpy", GolemFissure.Windup + GolemFissure.Endlag - 0.1, true);]==========],after=[==========[local fbmUnearthingNoSelfSlow = true]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[		local root, humanoid = rig.PrimaryPart, rig:FindFirstChildOfClass("Humanoid")]==========],after=[==========[        local grabLease = require(game.ReplicatedStorage.Modules.GrabOwnership).Acquire(rig, victim, "Azure", 45)
        if not grabLease then u77:sv_MissGrab(actor); return end
		local root, humanoid = rig.PrimaryPart, rig:FindFirstChildOfClass("Humanoid")]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[return not cleaned and not actor.Destroyed and alive(rig) and alive(victim)]==========],after=[==========[return not cleaned and grabLease.Active and not actor.Destroyed and alive(rig) and alive(victim)]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[			cleaned = true
			for _, connection in connections do connection:Disconnect() end]==========],after=[==========[			cleaned = true
            grabLease:Release("Completed")
			for _, connection in connections do connection:Disconnect() end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[		actor.State.GrabbingFlag = true
		actor.State.ThrowRequest = nil]==========],after=[==========[        grabLease:OnRelease(cleanup)
		actor.State.GrabbingFlag = true
		actor.State.ThrowRequest = nil]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);]==========],after=[==========[local SixerBalance = require(game.ReplicatedStorage.Modules.SixerBalance);
local GrabOwnership = require(game.ReplicatedStorage.Modules.GrabOwnership);]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                    if v332 then
                                        return;
                                    elseif not v10:GetEntityType(v333) then]==========],after=[==========[                                    if v332 then
                                        return;
                                    elseif not GrabOwnership.CanEnter(v310.Rig, v333, "DemonicPursuit") then
                                        return;
                                    elseif not v10:GetEntityType(v333) then]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;]==========],after=[==========[                                        local pursuitLease = GrabOwnership.BeginPursuit(v310, v333)
                                        if not pursuitLease then return end
                                        if v322 then
                                            v322:Cancel();
                                        end;
                                        v332 = v333;]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                        v346:Play(0.05);]==========],after=[==========[                                        pursuitLease.VictimTrack = v346
                                        v346:Play(0.05);]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            for v352, v353 in pairs(v347) do]==========],after=[==========[                                            if not pursuitLease.Active then
                                                if v351 then v351:Disconnect(); v351 = nil end
                                                return
                                            end
                                            for v352, v353 in pairs(v347) do]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;]==========],after=[==========[                                            if (not v332 or not v332.Parent or not v310.Cache.PursuitCutscene.IsPlaying) and v351 then
                                                if next(v347) then pursuitLease:Release("Interrupted") else pursuitLease:MarkComplete() end
                                                v351:Disconnect();
                                                v351 = nil;
                                            end;]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            task.delay(5, function() --[[ Line: 1489 ]]
                                                -- upvalues: v351 (ref)
                                                if v351 then
                                                    v351:Disconnect();
                                                    v351 = nil;
                                                end;
                                            end);]==========],after=[==========[                                            if not next(v347) then pursuitLease:MarkComplete(); if v351 then v351:Disconnect(); v351 = nil end end]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");]==========],after=[==========[                                v10:RemoveInvincible(v310.Rig, "DemonicPursuit");
                                local pursuitLease = v310.Cache and v310.Cache.FBMPursuitLease
                                if pursuitLease then pursuitLease:Release("Completed") end]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                            task.wait(v356);
                            v310.AbilitiesDisabled = false;]==========],after=[==========[                            task.wait(v356);
                            if not v310.Rig or not v310.Rig.Parent or not v310.Rig.PrimaryPart then
                                local lease = v310.Cache and v310.Cache.FBMPursuitLease
                                if lease then lease:Release("Interrupted") end
                                return
                            end
                            v310.AbilitiesDisabled = false;]==========]},
{path=[==========[ServerStorage/Assets/Killers/Sixer/Behavior]==========],before=[==========[                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");]==========],after=[==========[                                            if not pursuitLease.Active or not v310.Rig or not v310.Rig.Parent or not v310.Rig.PrimaryPart then return end
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEmit");
                                            v310.Behavior.EmitVFX(v310, "SoftRoarEnable");]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[Util:CreateSpeedMultiplier(p173.Rig, 0.01, "Stimpy", GolemFissure.Windup + GolemFissure.Endlag - 0.1, true)]==========],after=[==========[local fbmUnearthingNoSelfSlow = true]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[		p64.State.GrabbingFlag = true

		local Grab = p64.Config.Grab]==========],after=[==========[        if not require(game.ReplicatedStorage.Modules.GrabOwnership).CanEnter(p64.Rig, p65, "Azure") then return end
		p64.State.GrabbingFlag = true

		local Grab = p64.Config.Grab]==========]},
{path=[==========[ReplicatedStorage/Modules/Statuses]==========],before=[==========[	if not v14 or not v14.Parent then return end]==========],after=[==========[    local statusHumanoid = v14 and v14:FindFirstChildOfClass("Humanoid")
    if not v14 or not v14.Parent or v14:HasTag("Ghost") or not statusHumanoid or statusHumanoid.Health <= 0 then return end]==========]},
{path=[==========[ReplicatedStorage/Modules/Statuses]==========],before=[==========[					if not v69.Parent or not v72.Character.Parent or v72.TimePast >= v72.TimeRequired then]==========],after=[==========[                    local character = v72.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if not v69.Parent or not character or not character.Parent or character:HasTag("Ghost") or not humanoid or humanoid.Health <= 0 or (v69:IsA("Player") and v69.Character ~= character) or v72.TimePast >= v72.TimeRequired then]==========]},
{path=[==========[ReplicatedStorage/Modules/StatusEffects/Resistance]==========],before=[==========[			require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p2.Character, 1, "ResistanceStatus", 0)]==========],after=[==========[            local folder = p2.Character:FindFirstChild("ResistanceMultipliers")
            local multiplier = folder and folder:FindFirstChild("ResistanceStatus")
            if multiplier then multiplier:Destroy() end]==========]},
{path=[==========[ReplicatedStorage/Modules/StatusEffects/Vulnerable]==========],before=[==========[			require(game.ReplicatedStorage.Modules.Util):CreateResistanceMultiplier(p2.Character, 1, "VulnerableStatus", 0)]==========],after=[==========[            local folder = p2.Character:FindFirstChild("ResistanceMultipliers")
            local multiplier = folder and folder:FindFirstChild("VulnerableStatus")
            if multiplier then multiplier:Destroy() end]==========]},
{path=[==========[ReplicatedStorage/Modules/StatusEffects/Hemmorhage]==========],before=[==========[not Util:IsAlive(p5.Character) or not p5.Character:IsDescendantOf(workspace.Players.Survivors)]==========],after=[==========[not Util:IsAlive(p5.Character) or p5.Character:HasTag("Ghost") or (p5.Character.Parent ~= workspace.Players.Survivors and p5.Character.Parent ~= workspace.Players.Killers)]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]==========],before=[==========[                clone.Execute.Title.TextColor3 = Color3.fromRGB(255, 70, 70)]==========],after=[==========[                clone.Execute.ImageTransparency = 1
                clone.Execute.BackgroundTransparency = 1
                clone.Execute.BorderSizePixel = 0
                clone.Execute.Title.TextColor3 = Color3.fromRGB(255, 48, 60)
                if clone.Execute.Title.TextScaled then
                    local size = clone.Execute.Title.Size
                    clone.Execute.Title.Size = UDim2.new(size.X.Scale * 1.12, size.X.Offset * 1.12, size.Y.Scale * 1.12, size.Y.Offset * 1.12)
                else clone.Execute.Title.TextSize += 2 end]==========]}
}
local modules={
{path=[==========[ReplicatedStorage/Modules/GrabOwnership]==========],source=[==========[if not game:GetService("RunService"):IsServer() then return {} end
local Players = game:GetService("Players")
local Util = require(game.ReplicatedStorage.Modules.Util)
local Guard = {}
local busy = setmetatable({}, {__mode = "k"})
local serial = 0
local function alive(rig)
    local humanoid = rig and rig:FindFirstChildOfClass("Humanoid")
    return rig and rig:IsDescendantOf(workspace) and rig.PrimaryPart and humanoid and humanoid.Health > 0 and not rig:HasTag("Ghost")
end
local function reserved(rig, ownPursuit)
    if not alive(rig) or rig.PrimaryPart.Anchored or busy[rig] or rig:GetAttribute("AzureGrabbed") or rig:GetAttribute("BeingExecuted") then return true end
    if not ownPursuit and rig:GetAttribute("PursuitState") then return true end
    local actor = Util:GetActor(rig)
    return actor and actor.State and actor.State.GrabbingFlag == true or false
end
function Guard.CanEnter(owner, victim, kind)
    return owner ~= victim and not reserved(owner, kind == "DemonicPursuit") and not reserved(victim, false)
end
function Guard.Acquire(owner, victim, kind, timeout)
    if not Guard.CanEnter(owner, victim, kind) then return nil end
    serial += 1
    local token = tostring(serial)
    local lease = {Active = true, Owner = owner, Victim = victim, Kind = kind, Connections = {}}
    busy[owner], busy[victim] = lease, lease
    owner:SetAttribute("FBMGrabToken", token)
    victim:SetAttribute("FBMGrabToken", token)
    function lease:Release(reason)
        if not self.Active then return end
        self.Active = false
        self.Reason = reason
        for _, link in self.Connections do link:Disconnect() end
        table.clear(self.Connections)
        for _, rig in {owner, victim} do
            if busy[rig] == self then busy[rig] = nil end
            if rig:GetAttribute("FBMGrabToken") == token then rig:SetAttribute("FBMGrabToken", nil) end
        end
        if self.Callback then
            local ok, err = pcall(self.Callback, reason)
            if not ok then warn("[Grab cleanup] " .. tostring(err)) end
        end
    end
    function lease:MarkComplete()
        if not self.Active or self.VictimReleased then return end
        self.VictimReleased = true
        if busy[victim] == self then busy[victim] = nil end
        if victim:GetAttribute("FBMGrabToken") == token then victim:SetAttribute("FBMGrabToken", nil) end
    end
    function lease:OnRelease(callback)
        self.Callback = callback
        if not self.Active then callback(self.Reason) end
    end
    for _, rig in {owner, victim} do
        local function abort(reason) if rig == owner or not lease.VictimReleased then lease:Release(reason) end end
        table.insert(lease.Connections, rig.Destroying:Connect(function() abort("Removed") end))
        table.insert(lease.Connections, rig.AncestryChanged:Connect(function() if not rig:IsDescendantOf(workspace) then abort("Removed") end end))
        table.insert(lease.Connections, rig:FindFirstChildOfClass("Humanoid").Died:Connect(function() abort("Died") end))
        local player = Players:GetPlayerFromCharacter(rig)
        if player then
            table.insert(lease.Connections, player.CharacterRemoving:Connect(function(character) if character == rig then abort("Character changed") end end))
            table.insert(lease.Connections, Players.PlayerRemoving:Connect(function(departing) if departing == player then abort("Disconnected") end end))
        end
    end
    task.delay(timeout or 30, function() lease:Release("Timed out") end)
    return lease
end
function Guard.BeginPursuit(actor, victim)
    local rig = actor.Rig
    local lease = Guard.Acquire(rig, victim, "DemonicPursuit", 8)
    if not lease then return nil end
    local humanoid = victim:FindFirstChildOfClass("Humanoid")
    local platformStand = humanoid.PlatformStand
    actor.Cache = actor.Cache or {}
    actor.Cache.FBMPursuitLease = lease
    lease:OnRelease(function(reason)
        if actor.Cache and actor.Cache.FBMPursuitLease == lease then actor.Cache.FBMPursuitLease = nil end
        local function attempt(fn) local ok, err = pcall(fn);if not ok then warn("[Pursuit cleanup] " .. tostring(err)) end end
        if reason ~= "Completed" then
            if not lease.VictimReleased then
                attempt(function() Util:ToggleAnchored(victim, "DemonicPursuit", false) end)
                attempt(function() Util:RemoveStackableAttribute(victim, "NoItems", "DemonicPursuit") end)
                if humanoid.Parent and not victim:GetAttribute("Ragdolling") then humanoid.PlatformStand = platformStand end
            end
            attempt(function() Util:ToggleAnchored(rig, "DemonicPursuit", false) end)
            attempt(function() Util:RemoveInvincible(rig, "DemonicPursuit") end)
            if rig.Parent then rig:SetAttribute("PursuitState", nil) end
            if actor.Cache and actor.Cache.PursuitCutscene then attempt(function() actor.Cache.PursuitCutscene:Stop(0) end) end
            actor.AbilitiesDisabled = false
            local multipliers = rig:FindFirstChild("SpeedMultipliers")
            if multipliers then
                for _, name in {"666Pursuit", "666PursuitStart"} do local value = multipliers:FindFirstChild(name);if value then value:Destroy() end end
            end
            if not lease.VictimReleased and lease.VictimTrack then attempt(function() lease.VictimTrack:Stop(0) end) end
        end
    end)
    return lease
end
return Guard
]==========]},
{path=[==========[ServerScriptService/Server/Systems/Core/CombatCollisions]==========],source=[==========[local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local Util = require(game.ReplicatedStorage.Modules.Util)
local Collisions = {}
local links = {}
local rigs = {}
local function disconnect(list) for _, link in list do link:Disconnect() end end
function Collisions.Destroy()
    disconnect(links);table.clear(links)
    for _, state in rigs do disconnect(state.links) end
    table.clear(rigs)
end
local function bind(rig, role)
    if not rig:IsA("Model") or rigs[rig] or rig:HasTag("Ghost") then return end
    local state = {links = {}, parent = rig.Parent, configured = setmetatable({}, {__mode = "k"})}
    rigs[rig] = state
    local function part(part)
        if not part:IsA("BasePart") or state.configured[part] or rig:HasTag("Ghost") then return end
        if part.Parent ~= rig and part ~= rig.PrimaryPart then return end
        if part.Name == "CollisionHitbox" then
            part.CollisionGroup = role
            part.CanCollide = true
            part.CanQuery = true
        elseif part.Name == "QueryHitbox" then
            part.CollisionGroup = role
            part.CanCollide = false
            part.CanQuery = true
        elseif part == rig.PrimaryPart then part.CollisionGroup = role
        else return end
        state.configured[part] = true
    end
    table.insert(state.links, rig.DescendantAdded:Connect(part))
    table.insert(state.links, rig.AncestryChanged:Connect(function()
        if rig.Parent ~= state.parent then disconnect(state.links);rigs[rig] = nil end
    end))
    task.spawn(function()
        local root = rig.PrimaryPart or rig:FindFirstChild("HumanoidRootPart") or rig:WaitForChild("HumanoidRootPart", 10)
        local humanoid = rig:WaitForChild("Humanoid", 10)
        if not root or not humanoid or not rigs[rig] or rig:HasTag("Ghost") then return end
        if not rig.PrimaryPart then rig.PrimaryPart = root end
        if not rig:FindFirstChild("CollisionHitbox") or not rig:FindFirstChild("QueryHitbox") then
            local actor = Util:GetActor(rig)
            Util:AddHitboxes(actor or rig, role)
        end
        for _, item in rig:GetDescendants() do part(item) end
    end)
end
function Collisions.Start()
    if not RunService:IsServer() then return end
    Collisions.Destroy()
    for _, role in {"Survivors", "Killers"} do
        if not PhysicsService:IsCollisionGroupRegistered(role) then PhysicsService:RegisterCollisionGroup(role) end
    end
    for _, first in {"Survivors", "Killers"} do
        for _, second in {"Survivors", "Killers"} do PhysicsService:CollisionGroupSetCollidable(first, second, true) end
    end
    local folder = workspace:WaitForChild("Players")
    for _, role in {"Survivors", "Killers"} do
        local group = folder:WaitForChild(role)
        table.insert(links, group.ChildAdded:Connect(function(rig) bind(rig, role) end))
        for _, rig in group:GetChildren() do bind(rig, role) end
    end
end
return Collisions
]==========]}
}
local original,pending={},{}
for _,change in changes do
 local object=find(change.path)
 assert(object and object:IsA("ModuleScript"),"Missing "..change.path..". Nothing changed.")
 original[object]=original[object]or object.Source
 local source=pending[object]or object.Source:gsub("\r\n","\n")
 if not source:find(change.after,1,true)then
  local a,b=source:find(change.before,1,true)
  assert(a and not source:find(change.before,b+1,true),"Unsupported source block: "..change.path..". Nothing changed; send that module source.")
  source=source:sub(1,a-1)..change.after..source:sub(b+1)
 end
 pending[object]=source
end
local changed=false
for object,source in pending do if object.Source~=source then changed=true end end
for _,entry in modules do
 local parentPath,name=entry.path:match("^(.*)/([^/]+)$")
 entry.parent=find(parentPath);entry.name=name;entry.object=find(entry.path)
 assert(entry.parent,"Missing "..parentPath..". Nothing changed.")
 if entry.object then
  assert(entry.object:IsA("ModuleScript"),"Expected module: "..entry.path)
  original[entry.object]=entry.object.Source;pending[entry.object]=entry.source
  if entry.object.Source~=entry.source then changed=true end
 else changed=true end
end
if not changed then print("Combined FBM fix is already installed.");return end
local backup=Instance.new("Folder");backup.Name="FBMCombatFoundationBackup_"..os.time()
for object,source in original do
 local record=Instance.new("StringValue");record.Name=object:GetFullName();record.Value=source;record.Parent=backup
 local ref=Instance.new("ObjectValue");ref.Name="Target";ref.Value=object;ref.Parent=record
 local installed=Instance.new("StringValue");installed.Name="Installed";installed.Value=pending[object];installed.Parent=record
end
local created={}
local ok,err=pcall(function()
 for _,entry in modules do if not entry.object then
  local object=Instance.new("ModuleScript");object.Name=entry.name;table.insert(created,object);object.Source=entry.source;object.Parent=entry.parent
  local ref=Instance.new("ObjectValue");ref.Name="Created";ref.Value=object;ref.Parent=backup
 end end
 for object,source in pending do object.Source=source end
end)
if not ok then
 for object,source in original do pcall(function()object.Source=source end)end
 for _,object in created do object:Destroy()end
 backup:Destroy();error("Combined fix rolled back: "..tostring(err))
end
backup.Parent=game:GetService("ServerStorage")
print("Combined FBM fix installed. Start a fresh Play session. Backup: ServerStorage/"..backup.Name)

end
local originals={};for path,object in targets do originals[path]=object.Source end
failAt=writes+2;assert(not pcall(apply));failAt=nil
for path,object in targets do assert(object.Source==originals[path])end
apply();local installed={}
for path,object in targets do assert(object.Source:find("uploaded animation edits stay intact",1,true));installed[path]=object.Source end
assert(not targets["ReplicatedStorage/Assets/Killers/Azure/Behavior"].Source:find("Value = Vector3.new(-2.5, 1, 0)",1,true),"Preserve latest camera repair")
apply();for path,object in targets do assert(object.Source==installed[path])end
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local backup
for _,item in game.ServerStorage:GetChildren()do if item.Name:match("^FBMCombatFoundationBackup_")and(not backup or item.Name>backup.Name)then backup=item end end
assert(backup,"No combined-fix backup found.")
for _,record in backup:GetChildren()do if record:IsA("StringValue")then assert(record.Target.Value and record.Target.Value.Source==record.Installed.Value,"A patched source changed later; restore manually to preserve newer edits.")end end
for _,record in backup:GetChildren()do
 if record:IsA("StringValue")then record.Target.Value.Source=record.Value
 elseif record:IsA("ObjectValue")and record.Value then record.Value:Destroy()end
end
backup:Destroy();print("Combined FBM fix restored. Restart Play.")

for path,object in targets do assert(object.Source==originals[path])end
local object=targets["ReplicatedStorage/Modules/Statuses"];object.Source="unsupported"
local before=writes;assert(not pcall(apply)and writes==before)
print("PASS combined installer: latest camera/custom edits preserved, atomic rollback, idempotence, restore, no-write preflight")
