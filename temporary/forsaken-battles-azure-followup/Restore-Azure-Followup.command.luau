assert(not game:GetService("RunService"):IsRunning(), "Stop Play first.")
local latest
for _, child in game.ServerStorage:GetChildren() do
    if child.Name:match("^AzureFollowupBackup_") and (not latest or child.Name > latest.Name) then latest = child end
end
assert(latest, "No Azure follow-up backup found.")
for _, entry in latest:GetChildren() do
    local target = entry:FindFirstChild("Target")
    if target and target.Value then target.Value.Source = entry.Value end
end
latest:Destroy()
print("Azure follow-up restored.")
