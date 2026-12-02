assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local backup
for _,object in game.ServerStorage:GetChildren()do
 if object.Name:match("^AzureGrabCameraBackup_")and(not backup or object.Name>backup.Name)then backup=object end
end
assert(backup,"No Azure grab camera backup found.")
for _,record in backup:GetChildren()do assert(record.Target.Value and record.Target.Value.Source==record.Installed.Value,"Behavior changed later; restore the camera offset manually to preserve newer edits.")end
for _,record in backup:GetChildren()do record.Target.Value.Source=record.Value end
backup:Destroy();print("Azure grab camera fix restored.")
