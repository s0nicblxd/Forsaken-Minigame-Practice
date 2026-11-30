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
