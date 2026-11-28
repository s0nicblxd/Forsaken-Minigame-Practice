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
