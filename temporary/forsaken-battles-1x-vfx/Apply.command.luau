assert(not game:GetService("RunService"):IsRunning(), "Stop Play mode first.")
local template = workspace:FindFirstChild("OneXMassInfectionVFX")
assert(template and template:IsA("Model"), "Import OneXMassInfectionVFX.rbxm into Workspace first.")
assert(template.PrimaryPart and template.PrimaryPart.Name == "Root", "Imported effect is missing its Root PrimaryPart.")
for _, object in template:GetDescendants() do
    assert(not object:IsA("LuaSourceContainer"), "Unexpected script in imported effect. Nothing changed.")
end
local plans = {}
for _, storage in {game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")} do
    local assets = storage:FindFirstChild("Assets")
    local killers = assets and assets:FindFirstChild("Killers")
    local killer = killers and killers:FindFirstChild("1x1x1x1")
    local config = killer and killer:FindFirstChild("Config")
    local old = config and config:FindFirstChild("Shockwave")
    assert(old and old:IsA("Model"), "Missing " .. storage.Name .. "/Assets/Killers/1x1x1x1/Config/Shockwave. Nothing changed.")
    if old:GetAttribute("FBMassInfectionVFXVersion") ~= 1 then
        table.insert(plans, {config = config, old = old, storage = storage.Name})
    end
end
if #plans == 0 then print("Mass Infection visuals already installed."); return end
local backup = Instance.new("Folder")
backup.Name = "OneXVisualBackup_" .. game:GetService("HttpService"):GenerateGUID(false)
local ok, err = pcall(function()
    for _, plan in plans do
        plan.new = template:Clone()
        plan.new.Name = "Shockwave"
        plan.new:SetAttribute("FBMassInfectionVFXVersion", 1)
        local entry = Instance.new("Folder")
        entry.Name = plan.storage
        entry.Parent = backup
        local target = Instance.new("ObjectValue")
        target.Name = "Target"
        target.Value = plan.config
        target.Parent = entry
        plan.entry = entry
    end
    backup.Parent = game:GetService("ServerStorage")
    for _, plan in plans do
        plan.old.Parent = plan.entry
        plan.new.Parent = plan.config
    end
end)
if not ok then
    for _, plan in plans do
        if plan.new then plan.new:Destroy() end
        if plan.old.Parent ~= plan.config then plan.old.Parent = plan.config end
    end
    backup:Destroy()
    error("Visual install rolled back: " .. tostring(err))
end
print("New Mass Infection visuals installed. Delete the imported Workspace model, save, and start a fresh playtest. Backup: " .. backup.Name)
