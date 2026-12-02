assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing.")
local changes = {}
local edits = {
{[========[v6:ApplyUnsafeTouched(v63, false, function(_, v66)]========],[========[if not v63.Parent or (v51.FBMFootprints and v51.FBMFootprints.closed) then return end;
                    v6:ApplyUnsafeTouched(v63, false, function(_, v66)]========]},
{[========[v55 = v55 + game["Run Service"].Heartbeat:Wait();
                        for v69]========],[========[v55 = v55 + game["Run Service"].Heartbeat:Wait();
                        if not v63.Parent or not v51.Rig.Parent or not v51.Rig.PrimaryPart or (v51.FBMFootprints and v51.FBMFootprints.closed) then break end;
                        for v69]========]},
}
local lifecycle = [========[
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
]========]
for _, service in ipairs({game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")}) do
    local assets = service:FindFirstChild("Assets")
    local killers = assets and assets:FindFirstChild("Killers")
    local john = killers and killers:FindFirstChild("JohnDoe")
    local behavior = john and john:FindFirstChild("Behavior")
    if behavior and behavior:IsA("ModuleScript") then
        local original = behavior.Source
        if not original:find("local fbmFootprintCreated = v1.Created", 1, true) then
            local source = original:gsub("\r\n", "\n")
            for _, edit in ipairs(edits) do
                local first, last = source:find(edit[1], 1, true)
                assert(first and not source:find(edit[1], last + 1, true), "Unrecognized John Footprint source: " .. behavior:GetFullName() .. ". Nothing changed.")
                source = source:sub(1, first - 1) .. edit[2] .. source:sub(last + 1)
            end
            local first, last = source:find("return v1;?%s*$")
            assert(first, "Missing John module return. Nothing changed.")
            source = source:sub(1, first - 1) .. lifecycle .. "\nreturn v1;\n"
            table.insert(changes, {target = behavior, original = original, source = source})
        end
    end
end
if #changes == 0 then print("John Footprint cleanup already installed, or no John Behavior found. Nothing changed."); return end
local backup = Instance.new("Folder")
backup.Name = "JohnFootprintBackup_" .. tostring(os.time())
backup.Parent = game:GetService("ServerStorage")
local ok, err = pcall(function()
    for index, change in ipairs(changes) do
        local saved = Instance.new("ModuleScript")
        saved.Name = "Behavior" .. index
        saved.Source = change.original
        saved.Parent = backup
        local target = Instance.new("ObjectValue")
        target.Name = "OriginalTarget"
        target.Value = change.target
        target.Parent = saved
        change.target.Source = change.source
    end
end)
if not ok then
    for _, change in ipairs(changes) do pcall(function() change.target.Source = change.original end) end
    error("Installation rolled back: " .. tostring(err))
end
print("John Footprint cleanup installed. Start a fresh Play session. Backup: " .. backup:GetFullName())
