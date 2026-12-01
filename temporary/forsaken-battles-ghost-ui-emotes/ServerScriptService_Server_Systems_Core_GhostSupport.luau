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
