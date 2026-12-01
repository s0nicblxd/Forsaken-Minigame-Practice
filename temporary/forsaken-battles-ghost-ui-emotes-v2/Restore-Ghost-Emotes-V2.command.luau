assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local latest
for _,item in game.ServerStorage:GetChildren()do if item.Name:match("^GhostEmoteV2Backup_")and(not latest or item.Name>latest.Name)then latest=item end end
assert(latest,"No V2 backup found.")
for _,record in latest:GetChildren()do if record:IsA("StringValue")then assert(record.Target.Value and record.Target.Value.Source==record.Installed.Value,"A source changed after installation; restore manually to preserve newer edits.")end end
for _,record in latest:GetChildren()do
 if record:IsA("StringValue")then record.Target.Value.Source=record.Value
 elseif record:IsA("ObjectValue")and record.Value then record.Value:Destroy()end
end
latest:Destroy();print("Ghost emote repair V2 restored.")
