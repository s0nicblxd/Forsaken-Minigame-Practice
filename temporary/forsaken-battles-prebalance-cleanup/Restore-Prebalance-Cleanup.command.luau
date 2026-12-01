assert(not game:GetService("RunService"):IsRunning(), "Stop Play first.")
local backup
for _, item in game.ServerStorage:GetChildren() do
    if item.Name:match("^PrebalanceCleanupBackup_") and (not backup or item.Name > backup.Name) then backup = item end
end
assert(backup, "No prebalance cleanup backup found.")
for _, record in backup.Sources:GetChildren() do
    assert(record.Target.Value and record.Target.Value.Source == record.Installed.Value, "Later Source edits exist; preserve them before restoring.")
end
for _, record in backup.Assets:GetChildren() do
    local target = record.Target.Value
    local destination = record.OriginalParent.Value
    assert(target and target.Parent == record and destination, "Archived asset moved or missing.")
    assert(not destination:FindFirstChild(target.Name), "Another asset already occupies " .. target.Name .. "; preserve it before restoring.")
end
for _, record in backup.Sources:GetChildren() do record.Target.Value.Source = record.Value end
for _, record in backup.Assets:GetChildren() do record.Target.Value.Parent = record.OriginalParent.Value end
for _, name in {"AddedSupport", "AddedCamera"} do
    local added = backup:FindFirstChild(name)
    if added and added.Value then added.Value:Destroy() end
end
backup:Destroy()
print("Previous menus, title handoff, camera/tint code and Jason assets restored. Save and restart Play.")
