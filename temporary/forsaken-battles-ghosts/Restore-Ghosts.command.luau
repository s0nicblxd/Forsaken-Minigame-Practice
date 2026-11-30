assert(not game:GetService("RunService"):IsRunning(), "Stop Play mode first.")
local backup
for _, item in game.ServerStorage:GetChildren() do
    if item.Name:match("^GhostPortBackup_") and (not backup or item.Name > backup.Name) then backup = item end
end
assert(backup, "No Ghost port backup found.")
local saved = backup.HitboxesSource
assert(saved.Target.Value and saved.Target.Value.Source == saved.InstalledSource.Value,
    "Hitboxes has later edits. Preserve those before restoring.")
for _, name in {"Ghosts", "DeathChoice", "GhostSupport", "GhostPolicy"} do
    local entry = backup[name]
    local installed = entry:FindFirstChild("Installed")
    assert(installed and installed.Value and installed.Value.Parent == entry.Destination.Value, "Installed " .. name .. " moved or is missing.")
end
saved.Target.Value.Source = saved.Value
for _, name in {"Ghosts", "DeathChoice", "GhostSupport", "GhostPolicy"} do
    local entry = backup[name]
    entry.Installed.Value:Destroy()
    local original = entry:FindFirstChild("Original")
    if original and original.Value then original.Value.Parent = entry.Destination.Value end
end
backup:Destroy()
print("Previous Ghost modules and Hitboxes restored. Save and restart Play.")
