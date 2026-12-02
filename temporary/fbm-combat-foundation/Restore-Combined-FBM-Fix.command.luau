assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local backup
for _,item in game.ServerStorage:GetChildren()do if item.Name:match("^FBMCombatFoundationBackup_")and(not backup or item.Name>backup.Name)then backup=item end end
assert(backup,"No combined-fix backup found.")
for _,record in backup:GetChildren()do if record:IsA("StringValue")then assert(record.Target.Value and record.Target.Value.Source==record.Installed.Value,"A patched source changed later; restore manually to preserve newer edits.")end end
for _,record in backup:GetChildren()do
 if record:IsA("StringValue")then record.Target.Value.Source=record.Value
 elseif record:IsA("ObjectValue")and record.Value then record.Value:Destroy()end
end
backup:Destroy();print("Combined FBM fix restored. Restart Play.")
