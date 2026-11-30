assert(not game:GetService("RunService"):IsRunning(), "Stop Play mode first.")
local storage = game:GetService("ServerStorage")
local bundle = storage:FindFirstChild("GhostPort") or workspace:FindFirstChild("GhostPort")
assert(bundle, "Import GhostPort.rbxmx into ServerStorage first.")
local function find(path)
    local object = game
    for name in path:gmatch("[^/]+") do
        object = object:FindFirstChild(name)
        assert(object, "Missing " .. path .. ". Nothing changed.")
    end
    return object
end
local modules = find("ReplicatedStorage/Modules")
local playerGame = find("ReplicatedStorage/Systems/Player/Game")
local deathScreen = find("ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen")
local core = find("ServerScriptService/Server/Systems/Core")
local hitboxes = find("ReplicatedStorage/Modules/Hitboxes")
find("ReplicatedStorage/Modules/Device")
find("ReplicatedStorage/Modules/Spectating")
find("ReplicatedStorage/Modules/SettingsCatalog")
find("ReplicatedStorage/Systems/Player/UI/CustomBackpack/Backpack")
find("ReplicatedStorage/Systems/Player/Networks/ActorNetwork/ButtonPath")
find("ReplicatedStorage/Assets/UI/AbilityIcon")
find("Workspace/Players/Spectating")
local targets = {
    {name = "Ghosts", parent = playerGame},
    {name = "DeathChoice", parent = deathScreen},
    {name = "GhostSupport", parent = core},
    {name = "GhostPolicy", parent = modules},
}
local allInstalled = hitboxes.Source:find("FBGhostHitboxFilterV1", 1, true) ~= nil
for _, target in targets do
    local imported = bundle:FindFirstChild(target.name)
    assert(imported and imported:IsA("ModuleScript"), "Incomplete GhostPort: " .. target.name)
    target.old = target.parent:FindFirstChild(target.name)
    if target.old then assert(target.old:IsA("ModuleScript"), "Unsupported " .. target.name .. " type. Nothing changed.") end
    allInstalled = allInstalled and target.old ~= nil and target.old.Source == imported.Source
end
if allInstalled then print("Ghost port already installed. Start a fresh Play session."); return end
assert(not core:FindFirstChild("GhostSupport"), "A GhostSupport already exists. Restore the previous Ghost port before replacing it.")
assert(not modules:FindFirstChild("GhostPolicy"), "A GhostPolicy already exists. Nothing changed.")
local before = hitboxes.Source
assert(not before:find("FBGhostHitboxFilterV1", 1, true), "Ghost hitbox patch already exists without its matching modules. Nothing changed.")
local needle = "if victimHumanoid and not (victimHumanoid.Health <= 0)"
local startAt, endAt = before:find(needle, 1, true)
assert(startAt and not before:find(needle, endAt + 1, true), "Unrecognized Hitboxes victim filter. Nothing changed; supply the current Hitboxes Source.")
local replacement = 'if victimHumanoid and not victimHumanoid.Parent:HasTag("Ghost") and not (victimHumanoid.Health <= 0)'
local after = 'local FBGhostHitboxFilterV1 = true\n' .. before:sub(1, startAt - 1) .. replacement .. before:sub(endAt + 1)
for _, target in targets do
    target.new = bundle[target.name]:Clone()
    target.new:SetAttribute("FBGhostPortVersion", 1)
end
targets[2].new:SetAttribute("NoInitializing", true)
targets[4].new:SetAttribute("NoInitializing", true)
local backup = Instance.new("Folder")
backup.Name = "GhostPortBackup_" .. os.time()
local originals = Instance.new("Folder")
originals.Name = "Originals"
originals.Parent = backup
local source = Instance.new("StringValue")
source.Name = "HitboxesSource"
source.Value = before
source.Parent = backup
local installed = Instance.new("StringValue")
installed.Name = "InstalledSource"
installed.Value = after
installed.Parent = source
local reference = Instance.new("ObjectValue")
reference.Name = "Target"
reference.Value = hitboxes
reference.Parent = source
for _, target in targets do
    local entry = Instance.new("Folder")
    entry.Name = target.name
    entry.Parent = backup
    for name, object in {Destination = target.parent, Original = target.old, Installed = target.new} do
        local value = Instance.new("ObjectValue")
        value.Name = name
        value.Value = object
        value.Parent = entry
    end
end
backup.Parent = storage
local ok, err = xpcall(function()
    hitboxes.Source = after
    for _, target in targets do
        if target.old then target.old.Parent = originals end
        target.new.Parent = target.parent
    end
end, debug.traceback)
if not ok then
    for _, target in targets do
        target.new:Destroy()
        if target.old then target.old.Parent = target.parent end
    end
    local restored, restoreError = pcall(function() hitboxes.Source = before end)
    if restored then backup:Destroy() end
    error("Ghost install rolled back: " .. tostring(err) .. (restored and "" or " | Hitboxes restore failed; backup retained: " .. tostring(restoreError)))
end
print("Ghost port installed. Save and start a fresh Play session. Backup: " .. backup:GetFullName())
