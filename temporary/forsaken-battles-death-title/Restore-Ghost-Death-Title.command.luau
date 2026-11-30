assert(not game:GetService("RunService"):IsRunning(), "Stop Play mode first.")
local backup
for _, item in game.ServerStorage:GetChildren() do
    if item.Name:match("^GhostDeathTitleBackup_") and (not backup or item.Name > backup.Name) then backup = item end
end
assert(backup, "No Ghost/death/title backup found")
for _, record in backup.Sources:GetChildren() do
    assert(record.Target.Value and record.Target.Value.Source == record.Installed.Value, "Later " .. record.Name .. " edits exist; preserve them before restoring.")
end
for _, name in {"Ghosts", "GhostPolicy", "GhostSupport", "DeathFlow", "DeathLifecycle", "DeathScreen", "TitleScreen", "SettingsTemplate"} do
    local record = backup[name]
    assert(record.Installed.Value and record.Installed.Value.Parent == record.Destination.Value, "Installed " .. name .. " was moved or deleted.")
end
for _, record in backup.Sources:GetChildren() do record.Target.Value.Source = record.Value end
for _, name in {"Ghosts", "GhostPolicy", "GhostSupport", "DeathFlow", "DeathLifecycle", "DeathScreen", "TitleScreen", "SettingsTemplate"} do
    local record = backup[name]
    record.Installed.Value:Destroy()
    local original = record:FindFirstChild("Original")
    if original and original.Value then original.Value.Parent = record.Destination.Value end
end
backup:Destroy()
print("Previous Ghost/death/title systems restored. Save and restart Play.")
