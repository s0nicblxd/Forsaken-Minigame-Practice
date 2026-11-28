assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Killers/Slasher/Behavior]========],edits={{[========[
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);]========],[========[
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);
local CombatUIRepairs = require(l_ReplicatedStorage_0.Modules.CombatUIRepairs);]========]},{[========[
                                            if v102 then
                                                v53(v89, "Hit");]========],[========[
                                            local targetHumanoid = v101 and v101:FindFirstChildOfClass("Humanoid");
                                            local targetRoot = v101 and v101.PrimaryPart;
                                            if not v101 or not v101.Parent or not targetHumanoid or not targetRoot then return end;
                                            if v102 then
                                                v53(v89, "Hit");]========]},{[========[
if v101.Humanoid.Health <= 0 then]========],[========[
if targetHumanoid.Health <= 0 then]========]},{[========[
(workspace.Map.Ingame:GetChildren())]========],[========[
((workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame") and workspace.Map.Ingame:GetChildren()) or {})]========]},{[========[
(v108.Position - v101.HumanoidRootPart.Position).Magnitude]========],[========[
(v108.Position - targetRoot.Position).Magnitude]========]},{[========[
if v101.Parent.Name == "Survivors" then]========],[========[
if v101.Parent and v101.Parent.Name == "Survivors" then]========]},{[========[
                                                    v98:Play(0.05);
                                                    v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;]========],[========[
                                                    if v98 then
                                                        v98:Play(0.05);
                                                        v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    end;]========]},{[========[
                        end);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]]========],[========[
                        end);
                    else
                        CombatUIRepairs.ReducedRageTint(v116);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Slasher/Behavior]========],edits={{[========[
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);]========],[========[
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);
local CombatUIRepairs = require(l_ReplicatedStorage_0.Modules.CombatUIRepairs);]========]},{[========[
                                            if v102 then
                                                v53(v89, "Hit");]========],[========[
                                            local targetHumanoid = v101 and v101:FindFirstChildOfClass("Humanoid");
                                            local targetRoot = v101 and v101.PrimaryPart;
                                            if not v101 or not v101.Parent or not targetHumanoid or not targetRoot then return end;
                                            if v102 then
                                                v53(v89, "Hit");]========]},{[========[
if v101.Humanoid.Health <= 0 then]========],[========[
if targetHumanoid.Health <= 0 then]========]},{[========[
(workspace.Map.Ingame:GetChildren())]========],[========[
((workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame") and workspace.Map.Ingame:GetChildren()) or {})]========]},{[========[
(v108.Position - v101.HumanoidRootPart.Position).Magnitude]========],[========[
(v108.Position - targetRoot.Position).Magnitude]========]},{[========[
if v101.Parent.Name == "Survivors" then]========],[========[
if v101.Parent and v101.Parent.Name == "Survivors" then]========]},{[========[
                                                    v98:Play(0.05);
                                                    v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;]========],[========[
                                                    if v98 then
                                                        v98:Play(0.05);
                                                        v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    end;]========]},{[========[
                        end);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]]========],[========[
                        end);
                    else
                        CombatUIRepairs.ReducedRageTint(v116);
                    end;
                    l_delay_0(0.5, function() --[[ Line: 609 ]]]========]}}},
{path=[========[
ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]========],edits={{[========[
			local Icon = require(ReplicatedStorage.Modules.Icon)

			require(ReplicatedStorage.Modules.Device)

			local v25 = Icon.new()

			v25:setOrder(1)
			v25:oneClick(true)
			v25:setLabel("Command Panel")
			v25:bindEvent("deselected", function() -- line: 192
				-- upvalues: t1 (copy)
				t1.ModMenu:ToggleMenu()
			end)
]========],[========[
			require(ReplicatedStorage.Modules.CombatUIRepairs).CommandButton(t1.ModMenu)
]========]}}}}
local helperSource=[========[
local RunService=game:GetService("RunService")
local Repair={}
function Repair.CommandButton(menu)
 assert(RunService:IsClient(),"Command button is client-only")
 local player=game:GetService("Players").LocalPlayer
 local parent=player:WaitForChild("PlayerGui")
 local old=parent:FindFirstChild("FBCommandPanelButton")
 if old then old:Destroy()end
 local gui=Instance.new("ScreenGui")
 gui.Name="FBCommandPanelButton";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=10010;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local button=Instance.new("TextButton")
 button.Name="CommandPanel";button.Position=UDim2.fromOffset(166,8);button.Size=UDim2.fromOffset(142,44)
 button.BackgroundColor3=Color3.fromRGB(28,28,28);button.BorderSizePixel=0;button.Text="Command Panel";button.TextColor3=Color3.new(1,1,1)
 button.TextSize=14;button.Font=Enum.Font.GothamBold;button.AutoButtonColor=true;button.Active=true;button.Selectable=true
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,22);corner.Parent=button
 button.Parent=gui
 button.Activated:Connect(function()menu:ToggleMenu()end)
 gui.Parent=parent
 return gui
end
function Repair.ReducedRageTint(actor)
 if not RunService:IsClient()then return end
 local instances=actor.Instances
 local old=instances.ReducedRageTint
 if old then old:Destroy()end
 local effect=Instance.new("ColorCorrectionEffect")
 effect.Name="SlasherReducedRageTint";effect.TintColor=Color3.new(1,1,1);effect.Contrast=0;effect.Saturation=0;effect.Brightness=0;effect.Enabled=true
 effect.Parent=workspace.CurrentCamera or game:GetService("Lighting");instances.ReducedRageTint=effect
 local tween=game:GetService("TweenService")
 tween:Create(effect,TweenInfo.new(.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TintColor=Color3.fromRGB(255,220,220)}):Play()
 task.delay(1.25,function()
  if effect.Parent then tween:Create(effect,TweenInfo.new(.75,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TintColor=Color3.new(1,1,1)}):Play()end
 end)
 game:GetService("Debris"):AddItem(effect,2.1)
 return effect
end
return Repair
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("CombatUIRepairs")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different CombatUIRepairs helper exists. Nothing changed.")
local planned={}
for _,change in changes do
 change.object=find(change.path);change.before=change.object.Source
 local source=change.before
 for _,edit in change.edits do
  if not source:find(edit[2],1,true)then
   local first,last=source:find(edit[1],1,true)
   assert(first and not source:find(edit[1],last+1,true),"Unsupported or ambiguous Source: "..change.path..". Nothing changed; send its current Source.")
   source=source:sub(1,first-1)..edit[2]..source:sub(last+1)
  end
 end
 change.after=source
 if source~=change.before then table.insert(planned,change)end
end
if #planned==0 and existing then print("Slasher and menu repairs already installed.");return end
local backup=Instance.new("Folder");backup.Name="SlasherRepairBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="CombatUIRepairs";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Slasher target handling, command button and reduced-effects rage tint repaired. Save and restart Play. Backup: "..backup:GetFullName())
