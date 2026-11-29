assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local backup
for _,item in game.ServerStorage:GetChildren()do if item.Name:match("^ThanksgivingSettingsBackup_")and(not backup or item.Name>backup.Name)then backup=item end end
assert(backup,"No Settings backup found.")
for _,saved in backup:GetChildren()do if saved:IsA("StringValue")and saved:FindFirstChild("Target")then assert(saved.Target.Value.Source==saved.Installed.Value,"Source changed after installation; preserve those edits before restoring.")end end
local menuParent=backup.MenuParent.Value;local templateParent=backup.TemplateParent.Value
menuParent.Settings:Destroy();templateParent.Settings:Destroy()
for _,original in backup.Originals:GetChildren()do original.Parent=original:IsA("ModuleScript")and menuParent or templateParent end
for _,saved in backup:GetChildren()do
 if saved:IsA("StringValue")and saved:FindFirstChild("Target")then saved.Target.Value.Source=saved.Value
 elseif saved:IsA("ObjectValue")and saved.Name:match("^Added")and saved.Value then saved.Value:Destroy()end
end
backup:Destroy();print("Previous Settings restored. Save and restart Play.")
