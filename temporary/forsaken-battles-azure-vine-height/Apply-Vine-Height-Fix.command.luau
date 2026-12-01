assert(not game:GetService("RunService"):IsRunning(), "Stop Play before applying the vine fix.")
local anchor = "local HitboxLength = u6.HitboxLength;"
local replacement = anchor .. '\n    local HitboxHeight = if type(u6.HitboxHeight) == "number" and u6.HitboxHeight > 0 then u6.HitboxHeight else 2;'
local pending = {}
for _, storage in {game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")} do
    local assets = storage:FindFirstChild("Assets")
    local killers = assets and assets:FindFirstChild("Killers")
    local azure = killers and killers:FindFirstChild("Azure")
    local behavior = azure and azure:FindFirstChild("Behavior")
    local constructs = behavior and behavior:FindFirstChild("sv_AzureConstruct")
    local vine = constructs and constructs:FindFirstChild("sv_Vine")
    assert(vine and vine:IsA("ModuleScript"), "Missing " .. storage.Name .. "/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine. Nothing changed.")
    local source = vine.Source
    if source:find(replacement, 1, true) then
    elseif source:find("u6.HitboxHeight", 1, true) then
        local start, finish = source:find(anchor, 1, true)
        assert(start and not source:find(anchor, finish + 1, true), "Unrecognized vine source in " .. storage.Name .. ". Nothing changed.")
        local count
        source, count = source:gsub("u6%.HitboxHeight", "HitboxHeight")
        assert(count == 4, "Unexpected height references in " .. storage.Name .. ". Nothing changed.")
        start, finish = source:find(anchor, 1, true)
        pending[vine] = {before = vine.Source, after = source:sub(1, start - 1) .. replacement .. source:sub(finish + 1)}
    else
        assert(source:find("Vector3.new(p4.HitboxWidth, 2, HitboxLength)", 1, true), "Unrecognized vine source in " .. storage.Name .. ". Nothing changed.")
    end
end
if not next(pending) then print("Vine height is already fixed."); return end
local backup = Instance.new("Folder")
backup.Name = "AzureVineHeightBackup_" .. tostring(os.time())
for target, change in pending do
    local source = Instance.new("StringValue")
    source.Name = target:GetFullName()
    source.Value = change.before
    local reference = Instance.new("ObjectValue")
    reference.Name = "Target"
    reference.Value = target
    reference.Parent = source
    source.Parent = backup
end
backup.Parent = game:GetService("ServerStorage")
local ok, err = pcall(function()
    for target, change in pending do target.Source = change.after end
end)
if not ok then
    for target, change in pending do pcall(function() target.Source = change.before end) end
    error("Vine height fix rolled back: " .. tostring(err))
end
print("Azure vine height fixed. Stop and restart Play. Backup: ServerStorage/" .. backup.Name)
