assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing the first-time warning.")
local storage = game:GetService("ServerStorage")
local function find(path)
    local value = game
    for segment in path:gmatch("[^/]+") do value = value and value:FindFirstChild(segment) end
    assert(value, "Missing " .. path .. ". Nothing changed.")
    return value
end
local ui = find("ReplicatedStorage/Systems/Player/UI")
local loading = find("ReplicatedFirst/Loading")
local template = find("ServerScriptService/Server/Systems/Data/PlayerData/Template")
local misc = template:FindFirstChild("Misc")
assert(misc and misc:IsA("Folder"), "PlayerData template Misc folder is missing. Nothing changed.")
local existingFlag = misc:FindFirstChild("HasDoneWarning")
assert(not existingFlag or existingFlag:IsA("BoolValue"), "HasDoneWarning must be a BoolValue. Nothing changed.")
local oldClient = ui:FindFirstChild("WarningScreenClient")
local oldServer = game.ServerScriptService:FindFirstChild("WarningScreenServer")
local existingRemote = game.ReplicatedStorage:FindFirstChild("FBSensitivityWarning")
assert(not existingRemote or existingRemote:IsA("RemoteFunction"), "FBSensitivityWarning must be a RemoteFunction. Nothing changed.")
local call = "require(ReplicatedStorage.Systems.Player.UI.WarningScreenClient):CreateRoot()"
if oldClient and oldServer and existingRemote and existingFlag and oldClient:GetAttribute("FBWarningVersion") == 1 and loading.Source:find(call, 1, true) then
    print("First-time warning is already installed.")
    return
end
local bundle = storage:FindFirstChild("FirstWarningPort") or workspace:FindFirstChild("FirstWarningPort")
assert(bundle, "Import FirstWarningPort.rbxmx into ServerStorage first. Nothing changed.")
local client = bundle:FindFirstChild("WarningScreenClient")
local server = bundle:FindFirstChild("WarningScreenServer")
assert(client and client:IsA("ModuleScript") and client:FindFirstChild("PhotosensitivityWarning"), "Imported warning UI is incomplete. Nothing changed.")
assert(server and server:IsA("Script"), "Imported warning server script is missing. Nothing changed.")
local source = loading.Source:gsub("\r\n", "\n")
local before = "DataHandler:Get()\n\ntargetProgress = 0.95"
local after = "DataHandler:Get()\n\nupdateStatus(\"Awaiting player to acknowledge warning screen...\")\n" .. call .. "\n\ntargetProgress = 0.95"
local installed = source
if not source:find(call, 1, true) then
    local first, last = source:find(before, 1, true)
    assert(first and not source:find(before, last + 1, true), "Loading profile handoff differs from the supplied build. Nothing changed; send the current ReplicatedFirst.Loading source.")
    installed = source:sub(1, first - 1) .. after .. source:sub(last + 1)
end
local backup = Instance.new("Folder")
backup.Name = "FirstWarningBackup_" .. tostring(os.time())
local loadingBefore = Instance.new("StringValue")
loadingBefore.Name = "LoadingBefore"
loadingBefore.Value = loading.Source
loadingBefore.Parent = backup
local loadingAfter = Instance.new("StringValue")
loadingAfter.Name = "LoadingAfter"
loadingAfter.Value = installed
loadingAfter.Parent = backup
local objects = Instance.new("Folder")
objects.Name = "Previous"
objects.Parent = backup
local created = Instance.new("Folder")
created.Name = "Created"
created.Parent = backup
local moves = {}
local function archive(object)
    if not object then return end
    local record = Instance.new("Folder")
    record.Name = object.Name
    record.Parent = objects
    local parent = Instance.new("ObjectValue")
    parent.Name = "OriginalParent"
    parent.Value = object.Parent
    parent.Parent = record
    table.insert(moves, {object = object, parent = object.Parent})
    object.Parent = record
end
local newObjects = {}
local function add(object, parent)
    table.insert(newObjects, object)
    local reference = Instance.new("ObjectValue")
    reference.Name = object.Name
    reference.Value = object
    reference.Parent = created
    object.Parent = parent
end
local ok, err = pcall(function()
    archive(oldClient)
    archive(oldServer)
    local nextClient = client:Clone()
    nextClient:SetAttribute("FBWarningVersion", 1)
    add(nextClient, ui)
    if not existingFlag then
        local flag = Instance.new("BoolValue")
        flag.Name = "HasDoneWarning"
        flag.Value = false
        add(flag, misc)
    end
    if not existingRemote then
        local remote = Instance.new("RemoteFunction")
        remote.Name = "FBSensitivityWarning"
        add(remote, game.ReplicatedStorage)
    end
    loading.Source = installed
    add(server:Clone(), game.ServerScriptService)
end)
if not ok then
    pcall(function() loading.Source = loadingBefore.Value end)
    for _, object in newObjects do object:Destroy() end
    for _, move in moves do move.object.Parent = move.parent end
    backup:Destroy()
    error("First warning install rolled back: " .. tostring(err))
end
backup.Parent = storage
print("Native first-time warning installed. Start a fresh Play session. Backup: ServerStorage/" .. backup.Name)
