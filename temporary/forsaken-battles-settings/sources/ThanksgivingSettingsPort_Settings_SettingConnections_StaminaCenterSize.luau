local Players = game:GetService("Players")
local amount = 1
local connected
local function resize(object)
 if object.Name~="CenterStaminaCounter" or not object:IsA("GuiObject") then return end
 local scale=object:FindFirstChild("SettingsCounterScale")
 if not scale then scale=Instance.new("UIScale");scale.Name="SettingsCounterScale";scale.Parent=object end
 scale.Scale=amount
end
return {Updated=function(_,value)
 amount=math.clamp((tonumber(value)or 100)/100,.25,2)
 local gui=Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
 if not gui then return end
 if not connected then connected=gui.DescendantAdded:Connect(resize)end
 for _,object in gui:GetDescendants()do resize(object)end
end}
