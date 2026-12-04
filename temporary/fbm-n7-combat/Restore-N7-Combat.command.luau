assert(not game:GetService("RunService"):IsRunning(), "Stop Play before restoring.")
local backup
for _,folder in ipairs(game:GetService("ServerStorage"):GetChildren()) do
 if folder.Name:match("^N7CombatBackup_") and (not backup or folder.Name>backup.Name) then backup=folder end
end
assert(backup,"No n7 combat backup found.")
local added=backup:FindFirstChild("CreatedHelper")
if added and added.Value then
 local helper=added.Value
 local rules=helper:FindFirstChild("Rules")
 assert(added:FindFirstChild("InstalledHelper") and added:FindFirstChild("InstalledRules") and helper.Source==added.InstalledHelper.Value and rules and rules.Source==added.InstalledRules.Value,"Clone helper changed after installation. Nothing restored.")
end
local changes={}
for _,saved in ipairs(backup:GetChildren()) do
 if saved:IsA("ModuleScript") then
  local target=saved:FindFirstChild("Target")
  local installed=saved:FindFirstChild("InstalledSource")
  assert(target and target.Value and installed and target.Value.Source==installed.Value,"Sources changed after installation. Restore stopped without changes.")
  table.insert(changes,{target=target.Value,source=saved.Source,current=installed.Value})
 end
end
local ok,err=pcall(function()for _,change in ipairs(changes)do change.target.Source=change.source end end)
if not ok then
 for _,change in ipairs(changes)do pcall(function()change.target.Source=change.current end)end
 error("Restore rolled back: "..tostring(err))
end
local added=backup:FindFirstChild("CreatedHelper")
if added and added.Value then added.Value:Destroy()end
backup.Name="Restored_"..backup.Name
print("n7 combat patch restored. Restart Play.")
