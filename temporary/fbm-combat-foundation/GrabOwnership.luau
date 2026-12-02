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
