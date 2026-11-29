local RunService=game:GetService("RunService")
local UI={}
local attached=setmetatable({},{__mode="k"})
function UI.Attach(character)
 assert(RunService:IsClient(),"Clone lifespan UI is client-only")
 if attached[character]then return attached[character]end
 local player=game:GetService("Players").LocalPlayer
 local connections={}
 local alive=true
 local layer,bar,fill,label,screen
 local function destroyLayer()
  if layer then layer:Destroy()end
  layer,bar,fill,label,screen=nil,nil,nil,nil,nil
 end
 local function cleanup()
  if not alive then return end
  alive=false;attached[character]=nil
  for _,connection in connections do connection:Disconnect()end
  destroyLayer()
 end
 local function visible(object)
  while object and object~=player.PlayerGui do
   if object:IsA("GuiObject")and object.Visible==false then return false end
   if object:IsA("ScreenGui")and object.Enabled==false then return false end
   object=object.Parent
  end
  return object==player.PlayerGui
 end
 local function render()
  if not alive then return end
  if not character.Parent then cleanup();return end
  local deadline=character:GetAttribute("N7CloneEndsAt")
  local duration=character:GetAttribute("N7CloneDuration")
  local remaining=type(deadline)=="number"and math.max(0,deadline-workspace:GetServerTimeNow())or 0
  if remaining<=0 or type(duration)~="number"or duration<=0 then if bar then bar.Visible=false end;return end
  local gui=player:FindFirstChild("PlayerGui")
  local main=gui and gui:FindFirstChild("MainUI")
  local container=main and main:FindFirstChild("AbilityContainer",true)
  local button=container and container:FindFirstChild("Clone")
  local root=button
  while root and not root:IsA("ScreenGui")do root=root.Parent end
  if not button or not root or not visible(button)then if bar then bar.Visible=false end;return end
  if not layer or not layer.Parent or not bar or not bar.Parent or screen~=root then
   destroyLayer();screen=root
   layer=Instance.new("Frame");layer.Name="N7CloneLifetimeOverlay";layer.BackgroundTransparency=1;layer.BorderSizePixel=0;layer.Size=UDim2.fromScale(1,1);layer.Active=false;layer.ZIndex=10000;layer.Parent=root
   bar=Instance.new("Frame");bar.Name="CloneDurationTracker";bar.BackgroundTransparency=1;bar.AnchorPoint=Vector2.new(0,1);bar.ZIndex=10001;bar.Parent=layer
   local track=Instance.new("Frame");track.Name="LifespanBar";track.BorderSizePixel=0;track.BackgroundColor3=Color3.fromRGB(35,35,35);track.Position=UDim2.fromScale(0,.72);track.Size=UDim2.fromScale(1,.28);track.ZIndex=10001;track.Parent=bar
   fill=Instance.new("Frame");fill.Name="Fill";fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(240,240,240);fill.Size=UDim2.fromScale(1,1);fill.ZIndex=10002;fill.Parent=track
   label=Instance.new("TextLabel");label.Name="Remaining";label.BackgroundTransparency=1;label.Size=UDim2.fromScale(1,.72);label.Font=Enum.Font.GothamBold;label.TextSize=13;label.TextColor3=Color3.new(1,1,1);label.TextStrokeTransparency=.2;label.ZIndex=10003;label.Parent=bar
  end
  local origin=layer.AbsolutePosition;local size=layer.AbsoluteSize
  local position=button.AbsolutePosition;local buttonSize=button.AbsoluteSize
  if size.X<=0 or size.Y<=0 or buttonSize.X<=0 then bar.Visible=false;return end
  bar.Position=UDim2.fromScale((position.X-origin.X)/size.X,(position.Y-origin.Y-4)/size.Y)
  bar.Size=UDim2.fromScale(buttonSize.X/size.X,22/size.Y)
  fill.Size=UDim2.fromScale(math.clamp(remaining/duration,0,1),1)
  label.Text=string.format("%.1fs",remaining);bar.Visible=true
 end
 attached[character]=cleanup
 table.insert(connections,RunService.RenderStepped:Connect(render))
 table.insert(connections,character:GetAttributeChangedSignal("N7CloneEndsAt"):Connect(render))
 table.insert(connections,character:GetAttributeChangedSignal("N7CloneDuration"):Connect(render))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,character.AncestryChanged:Connect(function(_,parent)if not parent then cleanup()end end))
 local hum=character:FindFirstChildOfClass("Humanoid")
 if hum then
  table.insert(connections,hum.Died:Connect(cleanup))
  table.insert(connections,hum.HealthChanged:Connect(function(health)if health<=0 then cleanup()end end))
  if hum.Health<=0 then cleanup();return cleanup end
 end
 render()
 return cleanup
end
return UI
