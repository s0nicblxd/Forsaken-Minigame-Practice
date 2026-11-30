assert(not game:GetService("RunService"):IsRunning(), "Stop Play mode first.")
local storage = game:GetService("ServerStorage")
local bundle = storage:FindFirstChild("GhostDeathTitlePortV2") or workspace:FindFirstChild("GhostDeathTitlePortV2")
assert(bundle, "Import GhostDeathTitlePortV2.rbxmx into ServerStorage first.")
local function find(path)
    local object = game
    for name in path:gmatch("[^/]+") do object = object:FindFirstChild(name); assert(object, "Missing " .. path .. ". Nothing changed.") end
    return object
end
local modules = find("ReplicatedStorage/Modules")
local playerGame = find("ReplicatedStorage/Systems/Player/Game")
local quality = find("ReplicatedStorage/Systems/Character/QualityOfLife")
local core = find("ServerScriptService/Server/Systems/Core")
local loading = find("ReplicatedFirst/Loading")
local catalog = find("ReplicatedStorage/Modules/SettingsCatalog")
local template = find("ServerScriptService/Server/Systems/Data/PlayerData/Template")
local hitboxes = find("ReplicatedStorage/Modules/Hitboxes")
find("Workspace/Players/Spectating")
local replacements = {
    {name = "Ghosts", destination = playerGame},
    {name = "GhostPolicy", destination = modules},
    {name = "GhostSupport", destination = core},
    {name = "DeathFlow", destination = playerGame},
    {name = "DeathLifecycle", destination = core},
    {name = "DeathScreen", destination = quality},
    {name = "TitleScreen", destination = loading},
}
local complete = true
for _, entry in replacements do
    local imported = bundle:FindFirstChild(entry.name)
    assert(imported and imported:IsA("ModuleScript"), "Incomplete bundle: " .. entry.name)
    entry.old = entry.destination:FindFirstChild(entry.name)
    assert(not entry.old or entry.old:IsA("ModuleScript") or entry.name == "DeathScreen" and entry.old:IsA("Folder"), "Unsupported " .. entry.name .. " type. Nothing changed.")
    complete = complete and entry.old ~= nil and entry.old:IsA("ModuleScript") and entry.old.Source == imported.Source and entry.old:GetAttribute("FBDeathTitleVersion") == 2
end
assert(bundle:FindFirstChild("SettingsCatalog") and bundle:FindFirstChild("Loading"), "Incomplete bundle")
if complete and loading.Source == bundle.Loading.Source and catalog.Source == bundle.SettingsCatalog.Source then print("Ghost/death/title port already installed."); return end
local originalLoading = bundle.Loading:FindFirstChild("ExpectedSource") and bundle.Loading.ExpectedSource.Value
local originalCatalog = bundle.SettingsCatalog:FindFirstChild("ExpectedSource") and bundle.SettingsCatalog.ExpectedSource.Value
assert(type(originalLoading) == "string" and type(originalCatalog) == "string", "Bundle preflight data missing.")
local function sameSource(a, b) return a:gsub("\r\n", "\n") == b:gsub("\r\n", "\n") end
assert(sameSource(loading.Source, originalLoading) or sameSource(loading.Source, bundle.Loading.Source), "Loading has edits newer than the supplied place. Nothing changed; supply its current Source.")
assert(sameSource(catalog.Source, originalCatalog) or sameSource(catalog.Source, bundle.SettingsCatalog.Source), "SettingsCatalog has edits newer than the supplied place. Nothing changed; supply its current Source.")
local before = hitboxes.Source
local after = before
if not before:find('not victimHumanoid.Parent:HasTag("Ghost")', 1, true) then
    local needle = "if victimHumanoid and not (victimHumanoid.Health <= 0)"
    local first, last = before:find(needle, 1, true)
    assert(first and not before:find(needle, last + 1, true), "Unrecognized Hitboxes filter. Nothing changed.")
    after = 'local FBGhostHitboxFilterV1 = true\n' .. before:sub(1, first - 1)
        .. 'if victimHumanoid and not victimHumanoid.Parent:HasTag("Ghost") and not (victimHumanoid.Health <= 0)' .. before:sub(last + 1)
end
local oldSettings = assert(template:FindFirstChild("Settings"), "Settings template missing")
local newSettings = oldSettings:Clone()
require(bundle.SettingsCatalog).Apply(newSettings)
for _, entry in replacements do
    entry.new = bundle[entry.name]:Clone()
    entry.new:SetAttribute("FBDeathTitleVersion", 2)
    entry.new:SetAttribute("NoInitializing", entry.name == "GhostPolicy")
end
local writes = {
    {name = "Hitboxes", target = hitboxes, before = before, after = after},
    {name = "Loading", target = loading, before = loading.Source, after = bundle.Loading.Source},
    {name = "SettingsCatalog", target = catalog, before = catalog.Source, after = bundle.SettingsCatalog.Source},
}
local backup = Instance.new("Folder")
backup.Name = "GhostDeathTitleBackup_" .. os.time()
local originals = Instance.new("Folder")
originals.Name = "Originals"
originals.Parent = backup
local function reference(parent, name, target)
    local value = Instance.new("ObjectValue"); value.Name = name; value.Value = target; value.Parent = parent
end
for _, entry in replacements do
    local record = Instance.new("Folder"); record.Name = entry.name; record.Parent = backup
    reference(record, "Destination", entry.destination)
    reference(record, "Installed", entry.new)
    if entry.old then reference(record, "Original", entry.old) end
end
local settingsRecord = Instance.new("Folder"); settingsRecord.Name = "SettingsTemplate"; settingsRecord.Parent = backup
reference(settingsRecord, "Destination", template); reference(settingsRecord, "Original", oldSettings); reference(settingsRecord, "Installed", newSettings)
local sources = Instance.new("Folder"); sources.Name = "Sources"; sources.Parent = backup
for _, write in writes do
    local record = Instance.new("StringValue"); record.Name = write.name; record.Value = write.before; record.Parent = sources
    reference(record, "Target", write.target)
    local installed = Instance.new("StringValue"); installed.Name = "Installed"; installed.Value = write.after; installed.Parent = record
end
backup.Parent = storage
local ok, err = xpcall(function()
    for _, write in writes do write.target.Source = write.after end
    for _, entry in replacements do
        if entry.old then entry.old.Parent = originals end
        entry.new.Parent = entry.destination
    end
    oldSettings.Parent = originals
    newSettings.Parent = template
end, debug.traceback)
if not ok then
    for _, entry in replacements do entry.new:Destroy(); if entry.old then entry.old.Parent = entry.destination end end
    newSettings:Destroy(); oldSettings.Parent = template
    local restored = true
    for _, write in writes do if not pcall(function() write.target.Source = write.before end) then restored = false end end
    if restored then backup:Destroy() end
    error("Ghost/death/title install rolled back: " .. tostring(err) .. (restored and "" or " | Source backup retained; restoration needs checking."))
end
print("Ghosts, first-death choices, every-death black screen and rotating title installed. Save and restart Play. Backup: " .. backup:GetFullName())
