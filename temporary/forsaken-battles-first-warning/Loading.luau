--!strict
--!optimize 2

--// services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local FastData: any = require(ReplicatedStorage:WaitForChild("CoreLoader"):WaitForChild("FastData")) -- this is the new module i added, uhm it comes from O(1), expect to see it literally everywhere on the engine since it's so much usable

local localPlayer = Players.LocalPlayer
local loadingGui = script:WaitForChild("LoadingGui")
local mainFrame = loadingGui:WaitForChild("LoadingScreen"):WaitForChild("Main")

local percentLabel = mainFrame:WaitForChild("Percent") :: TextLabel
local infoLabel = mainFrame:WaitForChild("Information") :: TextLabel
local warningLabel = mainFrame:FindFirstChild("Warning") :: TextLabel?
local background = mainFrame:WaitForChild("Background") :: ImageLabel
local gradient = mainFrame:WaitForChild("Gradient") :: UIGradient
local skipButton = mainFrame:FindFirstChild("Skip") :: TextButton?

local barTrack = mainFrame:FindFirstChild("ProgressBarTrack")
local barFill = barTrack and barTrack:FindFirstChild("ProgressBarFill") :: Frame?
local runnerIcon = barFill and barFill:FindFirstChild("RunnerIcon") :: ImageLabel?

loadingGui.Parent = localPlayer:WaitForChild("PlayerGui")
mainFrame.BackgroundColor3 = Color3.new(0, 0, 0)
mainFrame.BackgroundTransparency = 0
task.spawn(function()
    pcall(function()
        local title = script:WaitForChild("TitleScreen", 5)
        if title then
            game:GetService("ContentProvider"):PreloadAsync({title.TitleUI, "rbxassetid://8028069841", "rbxassetid://87154692307900"})
        end
    end)
end)
background.ImageTransparency = 1

if skipButton then
	skipButton.Visible = false
end

local imageArrayModule = ReplicatedFirst:WaitForChild("Loading"):FindFirstChild("ImageArray")
if imageArrayModule then
	local images: any = require(imageArrayModule)
	if type(images) == "table" and #images > 0 then
		background.Image = images[math.random(1, #images)]
	end
end

TweenService:Create(background, TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
	ImageTransparency = 0
}):Play()

local loadingFinished: boolean = false
local currentProgress: number = 0
local targetProgress: number = 0
local runnerTimeCounter: number = 0

local renderConnection: RBXScriptConnection
renderConnection = RunService.RenderStepped:Connect(function(deltaTime: number)
	if loadingFinished then
		return
	end

	currentProgress = currentProgress + (targetProgress - currentProgress) * (deltaTime * 10)
	if math.abs(targetProgress - currentProgress) < 0.001 then
		currentProgress = targetProgress
	end

	local displayPercent = math.clamp(currentProgress, 0, 1) * 100 + 0.5
	percentLabel.Text = string.format("%d%%", math.floor(displayPercent))

	if barFill then
		barFill.Size = UDim2.fromScale(math.clamp(currentProgress, 0, 1), 1)
	end

	if runnerIcon and runnerIcon.Parent then
		runnerTimeCounter = runnerTimeCounter + (deltaTime * 7.5)
		local bobbing = math.sin(runnerTimeCounter) * 3
		runnerIcon.Rotation = math.sin(runnerTimeCounter / 2) * 3
		runnerIcon.Position = UDim2.new(1, 0, 0.5, -18 + bobbing)
	end
end)

local currentStatus: string = ""
local statusTimerThread: thread? = nil

local function updateStatus(text: string)
	if statusTimerThread then
		task.cancel(statusTimerThread)
	end
	currentStatus = text
	infoLabel.Text = text

	statusTimerThread = task.spawn(function()
		local elapsed = 0
		while true do
			elapsed = elapsed + task.wait(0.1)
			infoLabel.Text = string.format("%s (%.1fs)", currentStatus, elapsed)
		end
	end)
end

targetProgress = 0.2
updateStatus("Awaiting game environment to load...")
if not game:IsLoaded() then
	game.Loaded:Wait()
end

targetProgress = 0.3
local DataHandlerRS = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("DataHandler") :: ModuleScript
local DataHandler: any = (require :: any)(DataHandlerRS)

targetProgress = 0.4
updateStatus("Awaiting server to load...")
while workspace:GetAttribute("ServerLoaded") ~= true do
	task.wait(0.1)
end

targetProgress = 0.7
updateStatus("Retrieving player profile...")
DataHandler:Get()

updateStatus("Awaiting player to acknowledge warning screen...")
require(ReplicatedStorage.Systems.Player.UI.WarningScreenClient):CreateRoot()

targetProgress = 0.95
updateStatus("Starting game systems...")
local InitializerRS = ReplicatedStorage:WaitForChild("Initializer") :: ModuleScript
local Initializer: any = (require :: any)(InitializerRS)
Initializer:Initialize()

if not Initializer.Loaded then
	repeat task.wait(0.1) until Initializer.Loaded
end

updateStatus("Finalizing setup...")
task.wait(0.15)

targetProgress = 1
loadingFinished = true

if barFill then barFill.Size = UDim2.fromScale(1, 1) end
percentLabel.Text = "100%"

if statusTimerThread then
	task.cancel(statusTimerThread)
end

if renderConnection then
	renderConnection:Disconnect()
end


local outroTweenInfo = TweenInfo.new(.666)
for _, element in {percentLabel, infoLabel, warningLabel, skipButton, barTrack, barFill, runnerIcon} do
    if element then
        local goals = {BackgroundTransparency = 1}
        if element:IsA("TextLabel") or element:IsA("TextButton") then goals.TextTransparency = 1 end
        if element:IsA("ImageLabel") or element:IsA("ImageButton") then goals.ImageTransparency = 1 end
        if element:IsA("TextLabel") or element:IsA("TextButton") or element:IsA("ImageLabel") or element:IsA("ImageButton") or element:IsA("Frame") then
            TweenService:Create(element, outroTweenInfo, goals):Play()
        end
    end
end
local stroke = percentLabel:FindFirstChild("UIStroke")
if stroke then
    TweenService:Create(stroke, outroTweenInfo, {Transparency = 1}):Play()
    TweenService:Create(stroke, TweenInfo.new(2), {Thickness = 20}):Play()
end
TweenService:Create(percentLabel, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
TweenService:Create(gradient, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromScale(1, 1.15)}):Play()
local title
local titleOk, titleError = pcall(function()
    title = require(script.TitleScreen)
    title.OnCoverReady = function() loadingGui.Enabled = false end
    title:Init()
    while not title.IsFinished do RunService.Heartbeat:Wait() end
end)
if not titleOk then
    if title then pcall(function() title:Stop() end) end
    warn("[Title screen] " .. tostring(titleError))
end
if title then title.OnCoverReady = nil end
if loadingGui.Enabled then
    TweenService:Create(background, outroTweenInfo, {ImageTransparency = 1}):Play()
    local finalTween = TweenService:Create(mainFrame, TweenInfo.new(.75), {BackgroundTransparency = 1})
    finalTween:Play()
    finalTween.Completed:Wait()
end
FastData.DeepWipe({gui = loadingGui, threads = {statusTimerThread}})
if loadingGui and loadingGui.Parent then loadingGui:Destroy() end
