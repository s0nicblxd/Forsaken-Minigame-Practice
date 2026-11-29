local SoundService = game:GetService("SoundService")
local soundtrack = SoundService:FindFirstChild("Soundtrack")
if not soundtrack then
 soundtrack = Instance.new("SoundGroup"); soundtrack.Name = "Soundtrack"; soundtrack.Parent = SoundService
end
local group = soundtrack:FindFirstChild("Ambience")
if not group then group = Instance.new("SoundGroup"); group.Name = "Ambience"; group.Parent = soundtrack end
local function route(object)
 if object:IsA("Sound") and (object.Name:lower()=="ambience" or object.Name:lower()=="mapambience") then object.SoundGroup = group end
end
for _,object in workspace:GetDescendants() do route(object) end
workspace.DescendantAdded:Connect(route)
return {Updated=function(_,value)group.Volume=math.clamp(tonumber(value) or 100,0,200)/100 end}
