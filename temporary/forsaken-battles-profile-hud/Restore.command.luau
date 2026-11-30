assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local backup
for _,item in game.ServerStorage:GetChildren()do if item.Name:match("^ProfileHUDBackup_")and(not backup or item.Name>backup.Name)then backup=item end end
assert(backup,"No profile/HUD backup found.")
for _,name in {"Catalog","CounterSize"}do local saved=backup[name];assert(saved.Target.Value.Source==saved.Installed.Value,"Later Source edits detected; preserve those before restoring.")end
local template=backup.DataTemplate.Value
local modules=game.ReplicatedStorage.Modules
modules.PlayerList:Destroy();game.ReplicatedStorage.Systems.Character.Game.PlayerInfoDisplay:Destroy();template.Settings:Destroy();template.Profile:Destroy()
for _,original in backup.Originals:GetChildren()do original.Parent=backup[original.Name.."Parent"].Value end
for _,name in {"Catalog","CounterSize"}do local saved=backup[name];saved.Target.Value.Source=saved.Value end
if backup.AddedSupport.Value then backup.AddedSupport.Value:Destroy()end
backup:Destroy();print("Previous player list/profile/HUD restored. Save and restart Play.")
