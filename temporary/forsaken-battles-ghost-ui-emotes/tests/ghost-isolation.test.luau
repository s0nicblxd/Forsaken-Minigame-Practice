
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
local Policy=(function()
local Policy = {}

function Policy.IsGhost(character)
    return typeof(character) == "Instance" and character:IsA("Model") and character:HasTag("Ghost")
end

function Policy.IsLiving(character)
    if typeof(character) ~= "Instance" or not character:IsA("Model") or Policy.IsGhost(character) then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    return character.Parent ~= nil and character.PrimaryPart ~= nil and humanoid ~= nil and humanoid.Health > 0
end

function Policy.CanJoin(player, actors, spectatorFolder)
    local character = player.Character
    return player:GetAttribute("Loaded") == true and not actors[player] and spectatorFolder ~= nil
        and Policy.IsLiving(character) and character.Parent == spectatorFolder
end

function Policy.ValidTarget(ghost, target, action, config, playerFolders)
    if not Policy.IsGhost(ghost) or not ghost.PrimaryPart or not Policy.IsLiving(target) then return false end
    local role = target.Parent
    local survivors = playerFolders:FindFirstChild("Survivors")
    local killers = playerFolders:FindFirstChild("Killers")
    if role ~= survivors and (action ~= "Haunt" or role ~= killers) then return false end
    local range = action == "Haunt" and config.HauntRange or action == "Cheer" and config.CheerRange
    if not range then return false end
    return (target.PrimaryPart.Position - ghost.PrimaryPart.Position).Magnitude <= range
end

function Policy.Ready(state, action, now, config)
    local duration = action == "Haunt" and config.HauntCooldown or action == "Cheer" and config.CheerCooldown
    return type(duration) == "number" and now >= (state[action] or -math.huge) + duration
end

return Policy

end)()
modules[put("ReplicatedStorage/Modules/GhostPolicy","ModuleScript")]=Policy
modules[put("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen/DeathChoice/Config","ModuleScript")]=Config
modules[put("ServerScriptService/Server/Miscellaneous/Other/EmoteHandler","ModuleScript")]={StopEmote=function(player)player.Character:SetAttribute("UsingAnimations",nil)end}
local Support=(function()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local Network = require(ReplicatedStorage.Modules.Network)
local Actors = require(ReplicatedStorage.Modules.Actors)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Config = require(ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen.DeathChoice.Config)
local Policy = require(ReplicatedStorage.Modules.GhostPolicy)
local Support = {Version = 1}
local states = {}
local switching = {}
local readyAt = {}
local connections = {}
local playerConnections = {}
local ghostFolder
local running = false
local GROUP = "FBGhosts"
local GHOST_HEALTH = 1000000
local originalCreateActor
local createActorWrapper
local originalApplyStatus
local applyStatusWrapper
local spawnController
local originalTrySpawn
local trySpawnWrapper

local function disconnect(list)
    for _, connection in list do connection:Disconnect() end
    table.clear(list)
end

local function folders()
    local root = workspace:FindFirstChild("Players")
    return root, root and root:FindFirstChild("Spectating")
end

local function syncGroups()
    if not PhysicsService:IsCollisionGroupRegistered(GROUP) then PhysicsService:RegisterCollisionGroup(GROUP) end
    for _, group in PhysicsService:GetRegisteredCollisionGroups() do
        local name = group.name
        local actorGroup = name == GROUP or name == "Players" or name == "Survivors" or name == "Killers"
            or name == "Ragdolls" or name == "Ragdoll" or name == "Hitboxes" or name == "Projectiles"
        PhysicsService:CollisionGroupSetCollidable(GROUP, name, not actorGroup)
    end
end

local function rootHeight(rig)
    local humanoid = rig:FindFirstChildOfClass("Humanoid")
    local root = rig.PrimaryPart
    local height = humanoid.HipHeight + root.Size.Y * .5
    local leg = rig:FindFirstChild("Left Leg")
    if humanoid.RigType == Enum.HumanoidRigType.R6 and leg and leg:IsA("BasePart") then height += leg.Size.Y end
    return height + .2
end

function Support:Destination(rig)
    local driver = ServerScriptService:FindFirstChild("CombatSpawnPads")
    local controller = driver and driver:FindFirstChild("Controller")
    if controller then
        local destination = require(controller).Destination("Survivor")
        if destination then return CFrame.new(destination.position + Vector3.new(0, rootHeight(rig), 0)) * destination.rotation end
    end
    local map = workspace:FindFirstChild("Map")
    local ingame = map and map:FindFirstChild("Ingame")
    local arena = ingame and ingame:FindFirstChild("Map")
    local spawns = arena and arena:FindFirstChild("SpawnPoints")
    local survivors = spawns and spawns:FindFirstChild("Survivors")
    if not survivors then return nil end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {workspace.Players, spawns}
    params.RespectCanCollide = true
    params.CollisionGroup = GROUP
    local candidates = {}
    for _, marker in survivors:GetDescendants() do
        if marker:IsA("BasePart") then table.insert(candidates, marker) end
    end
    while #candidates > 0 do
        local marker = table.remove(candidates, math.random(#candidates))
        local floor = workspace:Raycast(marker.Position + Vector3.new(0, 3, 0), Vector3.new(0, -512, 0), params)
        if floor and floor.Normal.Y > .5 then
            return CFrame.new(floor.Position + Vector3.new(0, rootHeight(rig), 0)) * marker.CFrame.Rotation
        end
    end
    return nil
end

local function clearState(player, restore)
    local state = states[player]
    if not state then return end
    states[player] = nil
    disconnect(state.connections)
    local rig = state.rig
    if restore and rig.Parent then
        for part, saved in state.parts do
            if part.Parent then
                part.CanCollide = saved.CanCollide
                part.CanTouch = saved.CanTouch
                part.CanQuery = saved.CanQuery
                part.CollisionGroup = saved.CollisionGroup
            end
        end
        local humanoid = rig:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.MaxHealth = state.maxHealth
            humanoid.Health = math.min(state.maxHealth, state.health)
            humanoid.WalkSpeed = state.walkSpeed
            humanoid:SetAttribute("BaseSpeed", state.baseSpeed)
            humanoid.DisplayDistanceType = state.displayDistanceType
        end
        rig:SetAttribute("Invincible", state.invincible)
        rig:SetAttribute("FootstepsMuted", state.footstepsMuted)
        rig:SetAttribute("Team", state.team)
    end
    if state.forceField then state.forceField:Destroy() end
    rig:SetAttribute("FBGhost", nil)
    rig:SetAttribute("GhostHauntReadyAt", nil)
    rig:SetAttribute("GhostCheerReadyAt", nil)
    rig:RemoveTag(Config.GhostTag)
    player:SetAttribute("FBGhost", nil)
    player:SetAttribute(Config.Attribute, nil)
end

function Support:PrepareCharacterSwitch(player)
    local state = states[player]
    if not state then return end
    local rig = state.rig
    clearState(player, true)
    local _, spectating = folders()
    if player.Character == rig and rig.Parent == ghostFolder and spectating then rig.Parent = spectating end
end

local function cooldown(player)
    readyAt[player] = os.clock() + Config.SwitchCooldown
    player:SetAttribute(Config.SwitchAttribute, workspace:GetServerTimeNow() + Config.SwitchCooldown)
end

function Support:Join(player)
    local _, spectating = folders()
    if switching[player] or os.clock() < (readyAt[player] or 0) or states[player]
        or not Policy.CanJoin(player, Actors.CurrentActors, spectating) then return false end
    switching[player] = true
    local old = player.Character
    local oldArchivable = old.Archivable
    local ghost
    local ok, result = xpcall(function()
        local handler = require(ServerScriptService.Server.Miscellaneous.Other.EmoteHandler)
        handler.StopEmote(player, true)
        old:SetAttribute("UsingAnimations", nil)
        old.Archivable = true
        ghost = old:Clone()
        ghost:SetAttribute("UsingAnimations", nil)
        old.Archivable = oldArchivable
        assert(ghost, "Could not clone the lobby avatar")
        ghost.Name = player.Name
        for _, item in ghost:GetDescendants() do
            if item:IsA("LuaSourceContainer") or item:IsA("Tool") or item:IsA("ForceField") then item:Destroy() end
        end
        for _, tag in ghost:GetTags() do ghost:RemoveTag(tag) end
        ghost.PrimaryPart = ghost:FindFirstChild("HumanoidRootPart") or ghost.PrimaryPart
        local humanoid = assert(ghost:FindFirstChildOfClass("Humanoid"), "Avatar has no Humanoid")
        assert(ghost.PrimaryPart, "Avatar has no root")
        local destination = self:Destination(ghost)
        assert(destination, "No usable survivor spawn. Check Map/Ingame/Map/SpawnPoints/Survivors.")
        local state = {
            rig = ghost, connections = {}, parts = {}, safe = destination,
            maxHealth = humanoid.MaxHealth, health = humanoid.Health, walkSpeed = humanoid.WalkSpeed,
            baseSpeed = humanoid:GetAttribute("BaseSpeed"), displayDistanceType = humanoid.DisplayDistanceType,
            invincible = ghost:GetAttribute("Invincible"), footstepsMuted = ghost:GetAttribute("FootstepsMuted"), team = ghost:GetAttribute("Team"),
        }
        local function partAdded(part)
            if not part:IsA("BasePart") or state.parts[part] then return end
            state.parts[part] = {CanCollide = part.CanCollide, CanTouch = part.CanTouch, CanQuery = part.CanQuery, CollisionGroup = part.CollisionGroup}
            part.CollisionGroup = GROUP
            part.CanCollide = part.Name == "Torso" or part.Name == "UpperTorso"
            part.CanTouch = false
            part.CanQuery = false
            part.Anchored = false
        end
        for _, part in ghost:GetDescendants() do partAdded(part) end
        for _, name in {"SpeedMultipliers", "FOVMultipliers", "ResistanceMultipliers", "SpeedCapMultipliers"} do
            local folder = ghost:FindFirstChild(name)
            if not folder then folder = Instance.new("Folder"); folder.Name = name; folder.Parent = ghost end
            folder:ClearAllChildren()
        end
        if not humanoid:FindFirstChildOfClass("Animator") then Instance.new("Animator", humanoid) end
        humanoid.MaxHealth = GHOST_HEALTH
        humanoid.Health = GHOST_HEALTH
        humanoid:SetAttribute("BaseSpeed", 16)
        humanoid.WalkSpeed = 16
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        ghost:SetAttribute("Team", "Ghosts")
        ghost:SetAttribute("Invincible", true)
        ghost:SetAttribute("FootstepsMuted", true)
        ghost:SetAttribute("FBGhost", true)
        local forceField = Instance.new("ForceField")
        forceField.Name = "FBGhostProtection"
        forceField.Visible = false
        forceField.Parent = ghost
        state.forceField = forceField
        ghost:PivotTo(destination)
        ghost:AddTag(Config.GhostTag)
        states[player] = state
        table.insert(state.connections, ghost.DescendantAdded:Connect(partAdded))
        table.insert(state.connections, ghost.AncestryChanged:Connect(function()
            if states[player] == state and ghost.Parent ~= ghostFolder then
                self:PrepareCharacterSwitch(player)
            end
        end))
        table.insert(state.connections, humanoid.HealthChanged:Connect(function(health)
            if states[player] == state and health < GHOST_HEALTH then humanoid.Health = GHOST_HEALTH end
        end))
        if player.Parent ~= Players or player.Character ~= old or Actors.CurrentActors[player] then error("Character changed during Ghost join") end
        ghost.Parent = ghostFolder
        player:SetAttribute("FBGhost", true)
        player.Character = ghost
        ghost.PrimaryPart:SetNetworkOwner(player)
        old:Destroy()
        cooldown(player)
        return true
    end, debug.traceback)
    switching[player] = nil
    if not ok then
        if old.Parent then old.Archivable = oldArchivable end
        clearState(player, true)
        if ghost then
            if player.Character == ghost and old.Parent then player.Character = old end
            ghost:Destroy()
        end
        warn("[Ghosts] Join failed: " .. tostring(result))
        return false
    end
    return result
end

function Support:Leave(player)
    if switching[player] or not states[player] or os.clock() < (readyAt[player] or 0) then return false end
    switching[player] = true
    local old = states[player].rig
    local ok, err = pcall(function() player:LoadCharacterAsync() end)
    if ok then
        clearState(player, true)
        if old.Parent then old:Destroy() end
        cooldown(player)
    else
        warn("[Ghosts] Return to Lobby failed: " .. tostring(err))
    end
    switching[player] = nil
    return ok
end

function Support:Ability(player, action, target, line)
    if action == "Leave" then return self:Leave(player) end
    local state = states[player]
    local root = folders()
    if not state or switching[player] or player.Character ~= state.rig or not root
        or state.rig.Parent ~= ghostFolder or not Policy.IsGhost(state.rig) then return false end
    local now = os.clock()
    if not Policy.Ready(state, action, now, Config) or not Policy.ValidTarget(state.rig, target, action, Config, root) then return false end
    local recipient = Players:GetPlayerFromCharacter(target)
    if not recipient then return false end
    if action == "Cheer" and (type(line) ~= "number" or line ~= line or line % 1 ~= 0 or not Config.CheerLines[line]) then return false end
    state[action] = now
    state.rig:SetAttribute("Ghost" .. action .. "ReadyAt", workspace:GetServerTimeNow() + Config[action .. "Cooldown"])
    if action == "Haunt" then
        Network:FireClientConnection(recipient, Config.HauntRemote, "REMOTE_EVENT", state.rig)
    else
        Network:FireClientConnection(recipient, Config.CheerRemote, "REMOTE_EVENT", player.Name, line)
    end
    return true
end

local function bindPlayer(player)
    if playerConnections[player] then return end
    local list = {}
    playerConnections[player] = list
    table.insert(list, player.CharacterAdded:Connect(function(character)
        local state = states[player]
        if state and state.rig ~= character then
            local previous = state.rig
            clearState(player, true)
            if previous.Parent then previous:Destroy() end
        end
    end))
end

function Support.Start()
    if running or not RunService:IsServer() then return end
    local root = assert(folders(), "Workspace.Players is missing")
    ghostFolder = root:FindFirstChild("Ghosts")
    if not ghostFolder then ghostFolder = Instance.new("Folder"); ghostFolder.Name = "Ghosts"; ghostFolder.Parent = root end
    syncGroups()
    running = true
    originalCreateActor = Actors.CreateActor
    createActorWrapper = function(self, player, ...)
        if states[player] then Support:PrepareCharacterSwitch(player) end
        return originalCreateActor(self, player, ...)
    end
    Actors.CreateActor = createActorWrapper
    originalApplyStatus = Statuses.ApplyStatus
    applyStatusWrapper = function(self, subject, ...)
        local character = typeof(subject) == "Instance" and subject:IsA("Player") and subject.Character or subject
        if Policy.IsGhost(character) then return end
        return originalApplyStatus(self, subject, ...)
    end
    Statuses.ApplyStatus = applyStatusWrapper
    local pads = ServerScriptService:FindFirstChild("CombatSpawnPads")
    local controllerModule = pads and pads:FindFirstChild("Controller")
    if controllerModule then
        spawnController = require(controllerModule)
        originalTrySpawn = spawnController.TrySpawn
        trySpawnWrapper = function(player, ...)
            if Policy.IsGhost(player.Character) then return false end
            return originalTrySpawn(player, ...)
        end
        spawnController.TrySpawn = trySpawnWrapper
    end
    Network:SetConnection(Config.Remote, "REMOTE_EVENT", function(player, action)
        if action == "Join" then
            Support:Join(player)
        elseif action == "Ghost" or action == "Lobby" then
            local lifecycle = script.Parent:FindFirstChild("DeathLifecycle")
            if lifecycle then require(lifecycle):Choose(player, action) end
        end
    end)
    Network:SetConnection(Config.AbilityRemote, "REMOTE_EVENT", function(player, action, target, line)
        Support:Ability(player, action, target, line)
    end)
    table.insert(connections, Players.PlayerAdded:Connect(bindPlayer))
    table.insert(connections, Players.PlayerRemoving:Connect(function(player)
        local state = states[player]
        clearState(player, false)
        if state and state.rig.Parent then state.rig:Destroy() end
        if playerConnections[player] then disconnect(playerConnections[player]); playerConnections[player] = nil end
        readyAt[player] = nil
        switching[player] = nil
    end))
    for _, player in Players:GetPlayers() do bindPlayer(player) end
    local elapsed = 0
    local groupElapsed = 0
    table.insert(connections, RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        groupElapsed += dt
        if groupElapsed >= 5 then groupElapsed = 0; syncGroups() end
        if elapsed < .25 then return end
        elapsed = 0
        for player, state in states do
            local rig = state.rig
            if player.Character ~= rig or rig.Parent ~= ghostFolder or Actors.CurrentActors[player] or not Policy.IsGhost(rig) then
                Support:PrepareCharacterSwitch(player)
                continue
            end
            local rootPart = rig.PrimaryPart
            if rootPart and rootPart.Position.Y < workspace.FallenPartsDestroyHeight + Config.VoidMargin then
                local destination = Support:Destination(rig)
                if destination then
                    rig:PivotTo(destination)
                    rootPart.AssemblyLinearVelocity = Vector3.zero
                    rootPart.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end
    end))
    workspace:SetAttribute(Config.JoinAttribute, true)
end

function Support.Destroy()
    running = false
    workspace:SetAttribute(Config.JoinAttribute, false)
    disconnect(connections)
    for player, list in playerConnections do disconnect(list); playerConnections[player] = nil end
    local players = {}
    for player in states do table.insert(players, player) end
    for _, player in players do Support:PrepareCharacterSwitch(player) end
    Network:RemoveConnection(Config.Remote, "REMOTE_EVENT")
    Network:RemoveConnection(Config.AbilityRemote, "REMOTE_EVENT")
    if Actors.CreateActor == createActorWrapper then Actors.CreateActor = originalCreateActor end
    if Statuses.ApplyStatus == applyStatusWrapper then Statuses.ApplyStatus = originalApplyStatus end
    if spawnController and spawnController.TrySpawn == trySpawnWrapper then spawnController.TrySpawn = originalTrySpawn end
    table.clear(readyAt)
    table.clear(switching)
end

return Support

end)()
local destination={Position=vec(0,5,0)}
function Support:Destination()return destination end
local sender=player("GhostPlayer");local survivor=player("SurvivorPlayer");survivor.Character.Parent=workspace.Players.Survivors
local killer=player("KillerPlayer");killer.Character.Parent=workspace.Players.Killers
local originalCreate=Actors.CreateActor;local originalStatus=Statuses.ApplyStatus
Support.Start();Support.Start()
assert(workspace:GetAttribute("GhostJoinOpen"));assert(collisions.Default and collisions.InvisibleWalls and not collisions.Players and not collisions.Survivors and not collisions.Killers)
assert(not Support:Join(survivor));assert(not Support:Join(killer))
local old=sender.Character
assert(Support:Join(sender));local ghost=sender.Character
assert(ghost~=old and ghost.Parent==workspace.Players.Ghosts and ghost:HasTag("Ghost"))
assert(ghost.LastPivot==destination and ghost.Torso.CanCollide and not ghost.HumanoidRootPart.CanCollide)
assert(ghost.Torso.CollisionGroup=="FBGhosts"and not ghost.Torso.CanTouch)
assert(Actors.CurrentActors[sender]==nil)
assert(not controller.TrySpawn(sender,"Killer"));assert(spawnCalls==0)
assert(controller.TrySpawn(survivor,"Killer")and spawnCalls==1)
assert(not Support:Join(sender));assert(not Support:Leave(sender))
assert(Statuses:ApplyStatus(ghost,"Stunned")==nil and applied==0)
assert(Statuses:ApplyStatus(sender,"Stunned")==nil and applied==0)
assert(Statuses:ApplyStatus(survivor.Character,"Stunned")=="applied"and applied==1)
assert(not Support:Ability(survivor,"Haunt",killer.Character))
assert(not Support:Ability(sender,"Unknown",killer.Character))
assert(not Support:Ability(sender,"Cheer",killer.Character,1))
assert(not Support:Ability(sender,"Cheer",survivor.Character,0))
assert(not Support:Ability(sender,"Cheer",survivor.Character,0/0))
assert(not Support:Ability(sender,"Cheer",survivor.Character,1.5))
assert(not Support:Ability(sender,"Cheer",survivor.Character,"1"))
assert(Support:Ability(sender,"Haunt",killer.Character))
assert(#sent==1 and sent[1].player==killer and sent[1].args[1]==ghost)
assert(not Support:Ability(sender,"Haunt",killer.Character))
assert(Support:Ability(sender,"Cheer",survivor.Character,3))
assert(#sent==2 and sent[2].player==survivor and sent[2].args[1]==sender.Name and sent[2].args[2]==3)
assert(not Support:Ability(sender,"Cheer",survivor.Character,1))
now+=31
survivor.Character.PrimaryPart.Position=vec(200,0,0)
assert(not Support:Ability(sender,"Cheer",survivor.Character,1))
survivor.Character.PrimaryPart.Position=vec(0,0,0)
assert(Support:Ability(sender,"Cheer",survivor.Character,1))
ghost.HumanoidRootPart.Position=vec(0,-480,0);heartbeat:Fire(.3);assert(ghost.LastPivot==destination and ghost.HumanoidRootPart.Position.Y==5)
assert(Support:Leave(sender));assert(sender.Character~=ghost and sender.Character.Parent==workspace.Players.Spectating)
assert(not ghost.Parent and not sender:GetAttribute("FBGhost"))
now+=3;assert(Support:Join(sender));ghost=sender.Character
Actors:CreateActor(sender,"Killer")
assert(creates==1 and not ghost:HasTag("Ghost")and ghost.Parent==workspace.Players.Spectating)
assert(ghost.Humanoid.MaxHealth==100 and ghost.Torso.CollisionGroup=="Players"and ghost.Torso.CanTouch)
assert(not ghost:FindFirstChild("FBGhostProtection"))
now+=3;assert(Support:Join(sender));ghost=sender.Character
local adminRig=rig("Replacement",workspace.Players.Survivors);sender.Character=adminRig
assert(not ghost.Parent and not sender:GetAttribute("FBGhost"));assert(not adminRig:HasTag("Ghost"))
local failing=player("NoSpawn");players.PlayerAdded:Fire(failing)
function Support:Destination()return nil end
local original=failing.Character
assert(not Support:Join(failing));assert(failing.Character==original and original.Parent and original.Archivable==false)
assert(#warnings==1)
function Support:Destination()return destination end
assert(Support:Join(failing));local departed=failing.Character
players.PlayerRemoving:Fire(failing);assert(not departed.Parent and not failing:GetAttribute("FBGhost"))
Support.Destroy();assert(Actors.CreateActor==originalCreate and Statuses.ApplyStatus==originalStatus)
assert(controller.TrySpawn==originalSpawn)
assert(not workspace:GetAttribute("GhostJoinOpen")and not callbacks.GhostAbility and heartbeat:Count()==0)
print("PASS server: join eligibility/spawn, wall groups, no combat actor, target/type/range/cooldowns, targeted Haunt/Cheer, status immunity, leave/void recovery, admin switch, missing-spawn rollback, disconnect and wrapper cleanup")
