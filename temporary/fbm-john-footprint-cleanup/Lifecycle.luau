
local fbmFootprintCreated = v1.Created
local fbmFootprintDestroyed = v1.Destroyed
local fbmFootprintCallback = v1.Abilities.DigitalFootprint.Callback
local function fbmClearFootprints(actor)
    local state = actor.FBMFootprints
    if not state or state.closed then return end
    state.closed = true
    for _, connection in ipairs(state.connections) do connection:Disconnect() end
    table.clear(state.connections)
    for shadow in pairs(state.shadows) do
        if shadow.Parent then shadow:Destroy() end
    end
    table.clear(state.shadows)
    for folder in pairs(state.folders) do
        if folder.Parent and #folder:GetChildren() == 0 then folder:Destroy() end
    end
    table.clear(state.folders)
end
v1.Created = function(self, actor, ...)
    if game:GetService("RunService"):IsServer() then
        local rig = actor.Rig
        local state = {closed = false, connections = {}, shadows = {}, folders = {}}
        actor.FBMFootprints = state
        local function clear() fbmClearFootprints(actor) end
        local humanoid = rig:FindFirstChildOfClass("Humanoid")
        if humanoid then table.insert(state.connections, humanoid.Died:Connect(clear)) end
        table.insert(state.connections, rig.Destroying:Connect(clear))
        table.insert(state.connections, rig.AncestryChanged:Connect(function()
            if not rig:IsDescendantOf(workspace) then clear() end
        end))
        table.insert(state.connections, game:GetService("Players").PlayerRemoving:Connect(function(player)
            if player == actor.Player then clear() end
        end))
    end
    return fbmFootprintCreated(self, actor, ...)
end
v1.Abilities.DigitalFootprint.Callback = function(actor, ...)
    if not game:GetService("RunService"):IsServer() then return fbmFootprintCallback(actor, ...) end
    local state = actor.FBMFootprints
    local humanoid = actor.Rig and actor.Rig:FindFirstChildOfClass("Humanoid")
    if not state or state.closed or not humanoid or humanoid.Health <= 0 then return end
    local shadow = fbmFootprintCallback(actor, ...)
    if typeof(shadow) == "Instance" then
        state.shadows[shadow] = true
        if shadow.Parent then state.folders[shadow.Parent] = true end
        if state.closed then shadow:Destroy() end
    end
    return shadow
end
v1.Destroyed = function(self, actor, ...)
    if game:GetService("RunService"):IsServer() then fbmClearFootprints(actor) end
    return fbmFootprintDestroyed(self, actor, ...)
end
