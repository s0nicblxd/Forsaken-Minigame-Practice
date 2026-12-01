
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

local task={spawn=function(fn,...)return fn(...)end}
function Methods:GetServerTimeNow()return now end
function Methods:WaitForChild(name)return self:FindFirstChild(name)end
local construct=Instance.new
function Instance.new(class,parent)local value=construct(class,parent);value.Died=signal();return value end
local script=put("ServerScriptService/Server/Systems/Core/DeathLifecycle","ModuleScript")
local joined=0
local joinSucceeds=true
modules[put("ServerScriptService/Server/Systems/Core/GhostSupport","ModuleScript")]={Join=function(_,player)
 assert(player.Character.Parent.Name=="Spectating")
 joined+=1;return joinSucceeds
end}
local Lifecycle=(function()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Network = require(ReplicatedStorage.Modules.Network)
local Lifecycle = {Version = 1}
local sessions = {}
local links = {}
local running = false

local function setting(player, name, fallback)
    local data = player:FindFirstChild("PlayerData")
    local settings = data and data:FindFirstChild("Settings")
    local value = settings and settings:FindFirstChild(name, true)
    return value and value:IsA("BoolValue") and value.Value or (not value and fallback)
end

local function clear(player, state)
    state.pending = false
    state.deadline = nil
    player:SetAttribute("DeathChoice", nil)
    player:SetAttribute("DeathChoiceDeadline", nil)
end

function Lifecycle:ObserveDeath(player, character)
    local state = sessions[player]
    if not state or player.Character ~= character or character:HasTag("Ghost") or state.lastDeath == character then return false end
    local parent = character.Parent
    if (not parent or (parent.Name ~= "Survivors" and parent.Name ~= "Killers")) and state.playableCharacter ~= character then return false end
    state.lastDeath = character
    if state.seen then return false end
    state.seen = true
    if not setting(player, "DeathScreenEnabled", true) then return false end
    state.pending = true
    state.deadline = workspace:GetServerTimeNow() + 60
    player:SetAttribute("DeathChoiceDeadline", state.deadline)
    player:SetAttribute("DeathChoice", true)
    Network:FireClientConnection(player, "FBFirstDeath", "REMOTE_EVENT", character)
    return true
end

function Lifecycle:Choose(player, choice)
    local state = sessions[player]
    if not state or not state.pending or state.busy or (choice ~= "Ghost" and choice ~= "Lobby") then return false end
    local character = player.Character
    if character and character ~= state.lastDeath then
        local parent = character.Parent
        if character:HasTag("Ghost") or not parent or parent.Name ~= "Spectating" then clear(player, state); return false end
    end
    state.busy = true
    local ok, result = xpcall(function()
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or character == state.lastDeath or not humanoid or humanoid.Health <= 0 then
            player:LoadCharacterAsync()
        end
        if player.Parent ~= Players then return false end
        local current = player.Character
        if not current or not current.Parent or current.Parent.Name ~= "Spectating" then return false end
        clear(player, state)
        if choice == "Ghost" then
            local support = require(script.Parent.GhostSupport)
            if not support:Join(player) then
                Network:FireClientConnection(player, "FBDeathChoiceResult", "REMOTE_EVENT", "Lobby")
                return false
            end
        end
        Network:FireClientConnection(player, "FBDeathChoiceResult", "REMOTE_EVENT", choice)
        return true
    end, debug.traceback)
    state.busy = false
    if not ok then
        warn("[Death screen] Choice failed: " .. tostring(result))
        return false
    end
    return result
end

local function added(player)
    if sessions[player] then return end
    local state = {seen = false, pending = false, connections = {}}
    sessions[player] = state
    local function characterAdded(character)
        local role = character.Parent and character.Parent.Name
        state.playableCharacter = (role == "Survivors" or role == "Killers") and character or nil
        if state.deathConnection then state.deathConnection:Disconnect(); state.deathConnection = nil end
        if state.pending and character ~= state.lastDeath then
            local parent = character.Parent
            if character:HasTag("Ghost") or (parent and (parent.Name == "Survivors" or parent.Name == "Killers")) then clear(player, state) end
        end
        task.spawn(function()
            local hum = character:WaitForChild("Humanoid", 10)
            if not hum or player.Character ~= character then return end
            state.deathConnection = hum.Died:Connect(function() Lifecycle:ObserveDeath(player, character) end)
            if hum.Health <= 0 then Lifecycle:ObserveDeath(player, character) end
        end)
    end
    table.insert(state.connections, player.CharacterAdded:Connect(characterAdded))
    if player.Character then characterAdded(player.Character) end
end

function Lifecycle.Start()
    if running or not RunService:IsServer() then return end
    running = true
    table.insert(links, Players.PlayerAdded:Connect(added))
    table.insert(links, Players.PlayerRemoving:Connect(function(player)
        local state = sessions[player]
        if state then
            if state.deathConnection then state.deathConnection:Disconnect() end
            for _, connection in state.connections do connection:Disconnect() end
        end
        sessions[player] = nil
    end))
    for _, player in Players:GetPlayers() do added(player) end
    table.insert(links, RunService.Heartbeat:Connect(function()
        for player, state in sessions do
            if state.pending and state.deadline and workspace:GetServerTimeNow() >= state.deadline then Lifecycle:Choose(player, "Lobby") end
        end
    end))
end

function Lifecycle.Destroy()
    running = false
    for _, connection in links do connection:Disconnect() end
    table.clear(links)
    for player, state in sessions do
        clear(player, state)
        if state.deathConnection then state.deathConnection:Disconnect() end
        for _, connection in state.connections do connection:Disconnect() end
    end
    table.clear(sessions)
end

return Lifecycle

end)()
local first=player("First")
first.Character.Parent=workspace.Players.Survivors
Lifecycle.Start();Lifecycle.Start()
assert(not Lifecycle:Choose(first,"Ghost"))
first.Character.Humanoid.Health=0;first.Character.Humanoid.Died:Fire()
assert(first:GetAttribute("DeathChoice")==true and #sent==1 and sent[1].name=="FBFirstDeath")
assert(not Lifecycle:ObserveDeath(first,first.Character))
assert(not Lifecycle:Choose(first,"not-a-choice"))
local dead=first.Character
first:LoadCharacterAsync()
assert(first:GetAttribute("DeathChoice")==true)
assert(Lifecycle:Choose(first,"Ghost")and joined==1)
assert(not first:GetAttribute("DeathChoice")and sent[#sent].name=="FBDeathChoiceResult")
assert(not Lifecycle:Choose(first,"Ghost")and joined==1)
first.Character.Parent=workspace.Players.Killers
first.Character.Humanoid.Health=0;first.Character.Humanoid.Died:Fire()
assert(not first:GetAttribute("DeathChoice"))
local second=player("Second");players.PlayerAdded:Fire(second);second.Character.Parent=workspace.Players.Killers
second.Character.Humanoid.Health=0;second.Character.Humanoid.Died:Fire()
assert(second:GetAttribute("DeathChoice"));assert(Lifecycle:Choose(second,"Lobby"))
assert(second.Character.Parent==workspace.Players.Spectating and not second:GetAttribute("DeathChoice"))
local disabled=player("Disabled");local pd=child(disabled,"PlayerData");local settings=child(pd,"Settings")
local setting=child(settings,"DeathScreenEnabled","BoolValue");setting.Value=false
players.PlayerAdded:Fire(disabled);disabled.Character.Parent=workspace.Players.Survivors
disabled.Character.Humanoid.Health=0;disabled.Character.Humanoid.Died:Fire()
assert(not disabled:GetAttribute("DeathChoice"))
disabled:LoadCharacterAsync();setting.Value=true;disabled.Character.Parent=workspace.Players.Survivors
disabled.Character.Humanoid.Health=0;disabled.Character.Humanoid.Died:Fire();assert(not disabled:GetAttribute("DeathChoice"))
local timeout=player("Timeout");players.PlayerAdded:Fire(timeout);timeout.Character.Parent=workspace.Players.Survivors
timeout.Character.Humanoid.Health=0;timeout.Character.Humanoid.Died:Fire();assert(timeout:GetAttribute("DeathChoice"))
now+=61;heartbeat:Fire(.5);assert(not timeout:GetAttribute("DeathChoice")and timeout.Character.Parent==workspace.Players.Spectating)
local admin=player("AdminSwitch");players.PlayerAdded:Fire(admin);admin.Character.Parent=workspace.Players.Survivors
admin.Character.Humanoid.Health=0;admin.Character.Humanoid.Died:Fire()
admin.Character=rig("NewKiller",workspace.Players.Killers)
assert(not admin:GetAttribute("DeathChoice"));assert(not Lifecycle:Choose(admin,"Ghost"))
local ghost=player("Ghost");players.PlayerAdded:Fire(ghost);ghost.Character:AddTag("Ghost");ghost.Character.Humanoid.Died:Fire()
assert(not ghost:GetAttribute("DeathChoice"))
local rag=player("Ragdoll");rag.Character.Parent=workspace.Players.Killers;players.PlayerAdded:Fire(rag)
rag.Character.Parent=put("Workspace/Ragdolls");rag.Character.Humanoid.Health=0;rag.Character.Humanoid.Died:Fire()
assert(rag:GetAttribute("DeathChoice"));assert(Lifecycle:Choose(rag,"Lobby"))
local lobbyReset=player("LobbyReset");players.PlayerAdded:Fire(lobbyReset)
lobbyReset.Character.Humanoid.Health=0;lobbyReset.Character.Humanoid.Died:Fire()
assert(not lobbyReset:GetAttribute("DeathChoice"))
lobbyReset:LoadCharacterAsync();lobbyReset.Character.Parent=workspace.Players.Survivors
lobbyReset.Character.Humanoid.Health=0;lobbyReset.Character.Humanoid.Died:Fire()
assert(lobbyReset:GetAttribute("DeathChoice"),"Lobby reset consumed first playable-death choice")
assert(Lifecycle:Choose(lobbyReset,"Lobby"))
lobbyReset.Character.Parent=workspace.Players.Killers;lobbyReset.Character.Humanoid.Health=0;lobbyReset.Character.Humanoid.Died:Fire()
assert(not lobbyReset:GetAttribute("DeathChoice"),"Second playable death offered Ghost again")
players.PlayerRemoving:Fire(first);Lifecycle.Destroy();assert(heartbeat:Count()==0)
print("PASS server death lifecycle: one offer/session, both roles, natural lobby respawn, validated choices, disabled setting, timeout, admin switch, Ghost exclusion and cleanup")
