assert(not game:GetService("RunService"):IsRunning(), "Stop Play first.")
local latest
for _, child in game.ServerStorage:GetChildren() do
    if child.Name:match("^FirstWarningBackup_") and (not latest or child.Name > latest.Name) then latest = child end
end
assert(latest, "No first-warning backup found.")
local loading = game.ReplicatedFirst.Loading
assert(loading.Source == latest.LoadingAfter.Value, "Loading changed after installation; restore its warning hook manually to preserve newer edits.")
loading.Source = latest.LoadingBefore.Value
for _, reference in latest.Created:GetChildren() do
    if reference.Value then reference.Value:Destroy() end
end
for _, record in latest.Previous:GetChildren() do
    for _, object in record:GetChildren() do
        if object.Name ~= "OriginalParent" then object.Parent = record.OriginalParent.Value end
    end
end
latest:Destroy()
print("First-time warning port restored. Saved player acknowledgements were not erased.")
