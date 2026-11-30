if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Title = {IsFinished = false}
local cleanup

local function skip()
    local settings = DataHandler:ReadPath("Settings")
    local option = settings and settings:FindFirstChild("SkipTitle", true)
    return option and option:IsA("BoolValue") and option.Value == true
end

function Title:Stop()
    if cleanup then local finish = cleanup; cleanup = nil; finish() end
    self.IsFinished = true
end

function Title:Init()
    if self.started then return end
    self.started = true
    if skip() then self.IsFinished = true; return end
    local player = Players.LocalPlayer
    local character = player.Character
    if character and character.Parent and (character.Parent.Name == "Survivors" or character.Parent.Name == "Killers" or character:HasTag("Ghost")) then self.IsFinished = true; return end
    local mapRoot = workspace:FindFirstChild("Map")
    local ingame = mapRoot and mapRoot:FindFirstChild("Ingame")
    local map = ingame and ingame:FindFirstChild("Map")
    if not map or not map:IsA("Model") then warn("[Title screen] Arena model missing; continuing to lobby."); self.IsFinished = true; return end
    local bounds, size = map:GetBoundingBox()
    local focus = map:FindFirstChild("FBTitleFocus", true)
    local center = focus and focus:IsA("BasePart") and focus.Position or bounds.Position
    local radius = math.clamp(math.max(size.X, size.Z) * .45, 30, 180)
    local height = math.clamp(size.Y * .25 + 12, 18, 60)
    local camera = workspace.CurrentCamera
    if not camera then self.IsFinished = true; return end
    local savedCamera = {Type = camera.CameraType, Subject = camera.CameraSubject, Fov = camera.FieldOfView}
    local savedMouse = {Behavior = UserInputService.MouseBehavior, Icon = UserInputService.MouseIconEnabled}
    local gui = script.TitleUI:Clone()
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 2000
    gui.Enabled = true
    gui.Parent = player:WaitForChild("PlayerGui")
    local frame = gui.TitleScreen
    local image = frame.Title
    local prompt = frame.PressToContinue
    local clickable = Instance.new("TextButton")
    clickable.Name = "Continue"
    clickable.Text = ""
    clickable.BackgroundTransparency = 1
    clickable.Size = UDim2.fromScale(1, 1)
    clickable.ZIndex = 50
    clickable.Parent = frame
    prompt.Visible = true
    image.Visible = true
    prompt.TextTransparency = 1
    image.ImageTransparency = 1
    local hidden = {}
    local links = {}
    local controls
    local controlsWereEnabled
    local ok, result = pcall(function() return require(player.PlayerScripts:WaitForChild("PlayerModule", 2)):GetControls() end)
    if ok then controls = result; controlsWereEnabled = controls.controlsEnabled ~= false; controls:Disable() end
    for _, name in {"MainUI", "TemporaryUI"} do
        local object = player.PlayerGui:FindFirstChild(name)
        if object and object:IsA("ScreenGui") then hidden[object] = object.Enabled; object.Enabled = false end
    end
    player:SetAttribute("FBTitleActive", true)
    local started = os.clock()
    local finished = false
    cleanup = function()
        if finished then return end
        finished = true
        RunService:UnbindFromRenderStep("FBTitleOrbit")
        for _, connection in links do connection:Disconnect() end
        for object, wasEnabled in hidden do if object.Parent then object.Enabled = wasEnabled end end
        player:SetAttribute("FBTitleActive", nil)
        if controls and controlsWereEnabled then controls:Enable() end
        UserInputService.MouseBehavior = savedMouse.Behavior
        UserInputService.MouseIconEnabled = savedMouse.Icon
        local currentCamera = workspace.CurrentCamera
        if currentCamera then
            currentCamera.CameraType = savedCamera.Type
            currentCamera.FieldOfView = savedCamera.Fov
            local current = player.Character
            currentCamera.CameraSubject = current and current:FindFirstChildOfClass("Humanoid") or savedCamera.Subject
        end
        gui:Destroy()
    end
    local function finish()
        if os.clock() - started < .5 then return end
        Title:Stop()
    end
    table.insert(links, clickable.Activated:Connect(finish))
    table.insert(links, player.CharacterAdded:Connect(function() Title:Stop() end))
    table.insert(links, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then return end
        if input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.Gamepad1 then finish() end
    end))
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {workspace:FindFirstChild("Players") or map, camera}
    params.RespectCanCollide = true
    RunService:BindToRenderStep("FBTitleOrbit", Enum.RenderPriority.Camera.Value + 10, function()
        local current = workspace.CurrentCamera
        if not current or finished then return end
        local angle = (os.clock() - started) * .035
        local position = center + Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
        local ray = workspace:Raycast(center, position - center, params)
        if ray then position = ray.Position + ray.Normal * 2 end
        if (position - center).Magnitude < 1 then position = center + Vector3.new(0, 20, 5) end
        current.CameraType = Enum.CameraType.Scriptable
        current.CFrame = CFrame.lookAt(position, center)
        current.FieldOfView = 70
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    end)
    TweenService:Create(image, TweenInfo.new(1.2), {ImageTransparency = 0}):Play()
    TweenService:Create(prompt, TweenInfo.new(1.2), {TextTransparency = 0}):Play()
    while not self.IsFinished do RunService.Heartbeat:Wait() end
end

return Title
