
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

local anchors={};local attrs={}
function Util:ToggleAnchored(rig,reason,value)
 anchors[rig]=anchors[rig]or {};anchors[rig][reason]=value and true or nil
 rig.PrimaryPart.Anchored=next(anchors[rig])~=nil
end
function Util:RemoveStackableAttribute(rig,key,reason)
 attrs[rig]=attrs[rig]or {};attrs[rig][reason]=nil
 rig:SetAttribute(key,next(attrs[rig])~=nil)
end
function Util:RemoveInvincible(rig,key)rig:SetAttribute("Invincible",nil)end
local Guard=(function()
if not game:GetService("RunService"):IsServer() then return {} end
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

end)()
local function locked()
 owner:SetAttribute("PursuitState","Lunging")
 local lease=Guard.BeginPursuit(actor,victim);assert(lease)
 Util:ToggleAnchored(owner,"DemonicPursuit",true);Util:ToggleAnchored(victim,"DemonicPursuit",true)
 attrs[victim]={DemonicPursuit=true,OtherOwner=true};victim:SetAttribute("NoItems",true)
 owner:SetAttribute("Invincible",true)
 return lease
end
local lease=locked()
assert(not Guard.CanEnter(owner,victim,"Azure"),"Cannot overlap grabs")
assert(not Guard.CanEnter(victim,owner,"Azure"),"Cannot capture active Sixer")
players.PlayerRemoving:Fire(player)
assert(not lease.Active and not victim.PrimaryPart.Anchored and not owner.PrimaryPart.Anchored)
assert(victim:GetAttribute("NoItems"),"Preserve another system's NoItems lock")
assert(not owner:GetAttribute("PursuitState")and not owner:GetAttribute("Invincible")and actor.AbilitiesDisabled==false)
assert(not victim:GetAttribute("FBMGrabToken"))
owner:SetAttribute("PursuitState","Charging");assert(not Guard.CanEnter(victim,owner,"Azure"));owner:SetAttribute("PursuitState",nil)
lease=locked();victim.Humanoid.Health=0;victim.Humanoid.Died:Fire();assert(not lease.Active and not owner.PrimaryPart.Anchored);victim.Humanoid.Health=100
lease=locked();victimPlayer.CharacterRemoving:Fire(victim);assert(not lease.Active and not victim.PrimaryPart.Anchored)
lease=locked();advance(8.1);assert(not lease.Active and not victim.PrimaryPart.Anchored)
lease=Guard.Acquire(owner,victim,"Azure",20);assert(lease)
lease:Release("Completed")
local fresh=Guard.Acquire(owner,victim,"Azure",30);assert(fresh)
advance(20.1);assert(fresh.Active and victim:GetAttribute("FBMGrabToken"),"Old watchdog cannot release a newer lease")
fresh:Release("Completed")
owner.PrimaryPart.Anchored=true;assert(not Guard.CanEnter(victim,owner,"Azure"));owner.PrimaryPart.Anchored=false
local completeLease=locked()
Util:ToggleAnchored(victim,"DemonicPursuit",false)
completeLease:MarkComplete()
assert(not Guard.CanEnter(victim,owner,"Azure"),"Sixer stays reserved during endlag")
local third=rig("Another Azure",workspace.Players.Killers);third.Destroying=signal()
local nextLease=Guard.Acquire(third,victim,"Azure",20);assert(nextLease,"Released victim can enter a new grab")
victim.Humanoid.PlatformStand=true
players.PlayerRemoving:Fire(player)
assert(not completeLease.Active and nextLease.Active and victim.Humanoid.PlatformStand==true,"Old Sixer cleanup must not alter a newer Azure grab")
nextLease:Release("Completed");victim.Humanoid.PlatformStand=false
victim:AddTag("Ghost");assert(not Guard.CanEnter(owner,victim,"Azure"));victim:RemoveTag("Ghost")
victim:SetAttribute("AzureGrabbed",true);assert(not Guard.CanEnter(owner,victim,"DemonicPursuit"));victim:SetAttribute("AzureGrabbed",nil)
print("PASS grabs: exclusive ownership, disconnect/death/reset/watchdog release, independent locks, charge/endlag protection, old-token isolation, ghost/vine exclusion")
