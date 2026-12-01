assert(not game:GetService("RunService"):IsRunning(), "Stop Play first.")
local latest
for _, object in game.ServerStorage:GetChildren() do
    if object.Name:match("^InventoryStatusBackup_") and (not latest or object.Name > latest.Name) then latest = object end
end
assert(latest, "No Inventory status backup found.")
local target = latest.Target.Value
assert(target and target.Source == latest.Installed.Value, "Inventory changed after this repair; restore the tooltip changes manually to preserve newer edits.")
target.Source = latest.Value
latest:Destroy()
print("Inventory status fix restored.")
