assert(not game:GetService("RunService"):IsRunning(), "Stop Play first.")
local latest
for _, child in game.ServerStorage:GetChildren()do
 if child.Name:match("^GhostUIEmoteBackup_")and(not latest or child.Name>latest.Name)then latest=child end
end
assert(latest,"No ghost UI/emote backup found.")
for _, record in latest:GetChildren()do
 if record:IsA("StringValue")then assert(record.Target.Value and record.Target.Value.Source==record.Installed.Value,"A patched source changed later; restore manually to preserve newer edits.")end
end
for _, record in latest:GetChildren()do
 if record:IsA("StringValue")then record.Target.Value.Source=record.Value end
end
local created=latest:FindFirstChild("CreatedAudio")
if created and created.Value then created.Value:Destroy()end
latest:Destroy()
print("Ghost UI/emote fixes restored.")
