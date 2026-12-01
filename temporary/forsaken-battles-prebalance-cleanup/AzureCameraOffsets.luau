if not game:GetService("RunService"):IsClient() then return {} end
local RunService = game:GetService("RunService")
local Offsets = {}
local connection
local humanoid
local active = false
function Offsets.Destroy()
    if connection then connection:Disconnect(); connection = nil end
    if active and humanoid and humanoid.Parent then humanoid.CameraOffset = Vector3.zero end
    active = false
    humanoid = nil
end
function Offsets.Start()
    Offsets.Destroy()
    local player = game:GetService("Players").LocalPlayer
    local character = player.Character
    if not character then return end
    humanoid = character:FindFirstChildOfClass("Humanoid")
    connection = RunService.RenderStepped:Connect(function()
        if player.Character ~= character or not character.Parent then Offsets.Destroy(); return end
        humanoid = humanoid and humanoid.Parent and humanoid or character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        local folder = character:FindFirstChild("CameraOffsetMultipliers")
        local total = Vector3.zero
        local any = false
        for _, value in folder and folder:GetChildren() or {} do
            if value:IsA("Vector3Value") then total += value.Value; any = true end
        end
        if any then
            active = true
            humanoid.CameraOffset = total
        elseif active then
            active = false
            humanoid.CameraOffset = Vector3.zero
        end
    end)
end
return Offsets
