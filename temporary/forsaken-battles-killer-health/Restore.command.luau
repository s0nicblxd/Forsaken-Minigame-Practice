assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local backup
for _,item in game:GetService("ServerStorage"):GetChildren()do
 if item.Name:match("^Killer150HPBackup_")and(not backup or item.Name>backup.Name)then backup=item end
end
assert(backup,"No killer HP backup found.")
for _,saved in backup:GetChildren()do
 if saved:IsA("StringValue")and saved:FindFirstChild("Target")and saved.Target.Value then saved.Target.Value.Source=saved.Value end
end
backup:Destroy()
print("Previous killer HP Sources restored. Save and restart Play.")
