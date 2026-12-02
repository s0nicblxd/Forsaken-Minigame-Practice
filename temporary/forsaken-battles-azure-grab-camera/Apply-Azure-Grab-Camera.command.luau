assert(not game:GetService("RunService"):IsRunning(),"Stop Play before applying the Azure camera fix.")
local edits={
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[TweenService:Create(u378, TweenInfo.new(0.3), {
				Value = Vector3.new(-2.5, 1, 0)
			}):Play();]==========],after=[==========[TweenService:Create(u378, TweenInfo.new(0.3), {
				Value = Vector3.new(2.5, 1, 0)
			}):Play();]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],before=[==========[TweenService:Create(v769, TweenInfo.new(0.3), {
				Value = Vector3.new(-2.5, 1, 0)
			}):Play()]==========],after=[==========[TweenService:Create(v769, TweenInfo.new(0.3), {
				Value = Vector3.new(2.5, 1, 0)
			}):Play()]==========]}
}
local pending={}
for _,edit in edits do
 local object=game
 for segment in edit.path:gmatch("[^/]+")do object=object and object:FindFirstChild(segment)end
 assert(object and object:IsA("ModuleScript"),"Missing "..edit.path..". Nothing changed.")
 local source=object.Source:gsub("\r\n","\n")
 if not source:find(edit.after,1,true)then
  local a,b=source:find(edit.before,1,true)
  assert(a and not source:find(edit.before,b+1,true),"Grab camera block differs: "..edit.path..". Nothing changed.")
  table.insert(pending,{object=object,before=object.Source,after=source:sub(1,a-1)..edit.after..source:sub(b+1)})
 end
end
if #pending==0 then print("Azure connected-grab camera is already fixed.");return end
local backup=Instance.new("Folder");backup.Name="AzureGrabCameraBackup_"..os.time()
for _,change in pending do
 local record=Instance.new("StringValue");record.Name=change.object:GetFullName();record.Value=change.before;record.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=record
 local installed=Instance.new("StringValue");installed.Name="Installed";installed.Value=change.after;installed.Parent=record
end
local ok,err=pcall(function()for _,change in pending do change.object.Source=change.after end end)
if not ok then
 for _,change in pending do pcall(function()change.object.Source=change.before end)end
 backup:Destroy();error("Camera fix rolled back: "..tostring(err))
end
backup.Parent=game:GetService("ServerStorage")
print("Azure connected-grab camera side corrected. Restart Play. Backup: ServerStorage/"..backup.Name)
