if not game:GetService("RunService"):IsClient() then return {} end
local RunService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local Offsets = {}
local connection
local humanoid
local active = false
local bound = false
local binding = "FBAzureCameraOffsets"
local function reset()
    if active and humanoid and humanoid.Parent then humanoid.CameraOffset = Vector3.zero end
    humanoid = nil
    active = false
end
function Offsets.Destroy()
    if bound then RunService:UnbindFromRenderStep(binding); bound = false end
    if connection then connection:Disconnect(); connection = nil end
    reset()
end
function Offsets.Start()
    Offsets.Destroy()
    connection = player.CharacterAdded:Connect(reset)
    bound = true
    RunService:BindToRenderStep(binding, Enum.RenderPriority.Camera.Value - 1, function()
        local character = player.Character
        local current = character and character.Parent and character:FindFirstChildOfClass("Humanoid")
        if current ~= humanoid then reset(); humanoid = current end
        if not humanoid then return end
        local folder = character:FindFirstChild("CameraOffsetMultipliers")
        local total = Vector3.zero
        local any = false
        local golemOffset = false
        for _, value in folder and folder:GetChildren() or {} do
            if value:IsA("Vector3Value") then
                total += value.Value
                any = true
                if value.Name == "Golem" then golemOffset = true end
            end
        end
        if character:GetAttribute("FBAzureGolemActive") and not golemOffset then
            total += Vector3.new(0, 4, 0)
            any = true
        end
        if any then active = true; humanoid.CameraOffset = total
        elseif active then active = false; humanoid.CameraOffset = Vector3.zero end
    end)
end
return Offsets
