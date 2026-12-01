if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Bypass = SoundService:FindFirstChild("Bypass")
if not Bypass then Bypass = Instance.new("SoundGroup"); Bypass.Name = "Bypass"; Bypass.Parent = SoundService end
assert(Bypass:IsA("SoundGroup"), "SoundService.Bypass must be a SoundGroup")
local DataHandler = require(ReplicatedStorage.Modules.DataHandler)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Network = require(ReplicatedStorage.Modules.Network)
local screen = ReplicatedStorage.Systems.Character.QualityOfLife.DeathScreen
local Choice = require(screen.DeathChoice)
local player = Players.LocalPlayer
local Flow = {}
local watched
local deathConnection
local generation = 0
local black
local choice
local music
local vignette
local muted = {}
local ambientMuted = {}
local activeCharacter
local firstStarted = false
local handled = setmetatable({}, {__mode = "k"})
local pendingFirst = setmetatable({}, {__mode = "k"})

local function enabled()
    local settings = DataHandler:ReadPath("Settings")
    local value = settings and settings:FindFirstChild("DeathScreenEnabled", true)
    return not (value and value:IsA("BoolValue") and value.Value == false)
end

local function removeBlack()
    if black then black:Destroy(); black = nil end
    if music then music:Destroy(); music = nil end
    if vignette then vignette:Destroy(); vignette = nil end
    for _, effect in muted do effect:Destroy() end
    table.clear(muted)
    for sound, volume in ambientMuted do if sound.Parent and sound.Volume == 0 then sound.Volume = volume end end
    table.clear(ambientMuted)
end

function Flow:Stop()
    generation += 1
    if choice then choice:Stop(); choice = nil end
    removeBlack()
    Choice.ReleaseHud()
    activeCharacter = nil
    firstStarted = false
end

local function openEyes()
    if not black then return end
    local gui = black
    black = nil
    local frame = gui:FindFirstChild("Frame")
    if frame then frame.Visible = false end
    for _, edge in {0, 1} do
        local eyelid = Instance.new("Frame")
        eyelid.BackgroundColor3 = Color3.new(0, 0, 0)
        eyelid.AnchorPoint = Vector2.new(.5, edge)
        eyelid.Position = UDim2.fromScale(.5, edge)
        eyelid.Size = UDim2.fromScale(1, .5)
        eyelid.Parent = gui
        TweenService:Create(eyelid, TweenInfo.new(.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1, 0)}):Play()
    end
    game:GetService("Debris"):AddItem(gui, .35)
end

function Flow:Finish()
    if not activeCharacter then self:Stop(); return end
    openEyes()
    local character = player.Character
    local ghost = character and character:HasTag("Ghost")
    if music then
        music:SetAttribute("DeloadOnDeath", false)
        if not ghost then
            music.TimePosition = 4.84
            music.SoundGroup = SoundService:FindFirstChild("Soundtrack")
        end
        music = nil
    end
    self:Stop()
    local settings = DataHandler:ReadPath("Settings")
    local epilepsy = settings and settings:FindFirstChild("EpilepsyMode", true)
    if not (epilepsy and epilepsy.Value == true) then
        local flash = Instance.new("ColorCorrectionEffect", game:GetService("Lighting"))
        flash.TintColor = Color3.new(1, 1, 1)
        flash.Brightness = .5
        flash.Contrast = .1
        flash.Saturation = 0
        game:GetService("Debris"):AddItem(flash, 2)
        TweenService:Create(flash, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Brightness = 0, Contrast = 0}):Play()
        Sounds:Play("rbxassetid://87154692307900", {Volume = 1, Looped = false, Parent = player})
    end
end

function Flow:First(character)
    if firstStarted or activeCharacter ~= character or not enabled() then return end
    firstStarted = true
    local token = generation
    task.spawn(function()
        while generation == token and activeCharacter == character and not black do task.wait() end
        if generation ~= token or activeCharacter ~= character or player:GetAttribute("DeathChoice") ~= true then return end
        local ok, result = pcall(Choice.Start, character, music)
        if not ok then
            warn("[Death screen] Choice scene failed: " .. tostring(result))
            Network:FireServerConnection("DeathChoice", "REMOTE_EVENT", "Lobby")
            Flow:Stop()
            return
        end
        choice = result
        task.wait(choice.Quick and 0 or Choice.Config.ScreenTime)
        if generation ~= token or not choice then return end
        openEyes()
        choice:ShowScene()
    end)
end

function Flow:OnDeath(character)
    if handled[character] or character:HasTag("Ghost") then return end
    if character ~= watched and character ~= player.Character then return end
    handled[character] = true
    self:Stop()
    if not enabled() then return end
    activeCharacter = character
    black = screen.Resources.DeathUI:Clone()
    black.ResetOnSpawn = false
    black.Enabled = true
    black.Parent = player.PlayerGui
    if character.Parent and character.Parent.Name == "Survivors" then Choice.FreezeHud() end
    local token = generation
    task.spawn(function()
        task.wait(.25)
        if token ~= generation or activeCharacter ~= character then return end
        if not black then return end
        local image = black.Frame:FindFirstChild("DeathImage")
        local customImage = player:GetAttribute("DeathImage")
        if image and type(customImage) == "string" then image.Image = customImage; image.Visible = true end
        vignette = screen.Resources.DeathVignette:Clone()
        vignette.ResetOnSpawn = false
        vignette.Parent = player.PlayerGui
        local map = workspace:FindFirstChild("Map")
        local ingame = map and map:FindFirstChild("Ingame")
        if ingame then
            for _, sound in ingame:GetDescendants() do
                if sound:IsA("Sound") and not sound.SoundGroup and sound.Volume > 0 then ambientMuted[sound] = sound.Volume; sound.Volume = 0 end
            end
        end
        local sound = Sounds:PlayTheme("deathLobby", {Volume = .7, Priority = 1.2, Looped = true, SoundGroup = Bypass})
        if sound then
            music = sound
            sound:SetAttribute("DeloadOnDeath", true)
            sound:SetAttribute("FBDeathTheme", true)
        end
        for _, descendant in SoundService:GetDescendants() do
            if descendant:IsA("SoundGroup") and descendant.Name ~= "Bypass" then
                local effect = screen.Resources.SoundGroupMuter:Clone()
                effect.Parent = descendant
                table.insert(muted, effect)
            end
        end
        if pendingFirst[character] or player:GetAttribute("DeathChoice") == true then self:First(character) else Choice.ReleaseHud() end
    end)
    if pendingFirst[character] or player:GetAttribute("DeathChoice") == true then self:First(character) end
end

function Flow:Watch(character)
    if character == watched then return end
    if deathConnection then deathConnection:Disconnect(); deathConnection = nil end
    watched = character
    if activeCharacter and character ~= activeCharacter then
        local role = character and character.Parent and character.Parent.Name
        if character and firstStarted and (player:GetAttribute("DeathChoice") == true or choice) and role ~= "Survivors" and role ~= "Killers" and not character:HasTag("Ghost") then
        else
            self:Finish()
        end
    end
    if not character then return end
    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 10)
        if not humanoid or character ~= watched then return end
        deathConnection = humanoid.Died:Connect(function() Flow:OnDeath(character) end)
        if humanoid.Health <= 0 then Flow:OnDeath(character) end
    end)
end

function Flow.Start()
    if Flow.started then return end
    Flow.started = true
    Network:SetConnection("FBFirstDeath", "REMOTE_EVENT", function(character)
        if typeof(character) ~= "Instance" or not character:IsA("Model") then return end
        pendingFirst[character] = true
        Flow:OnDeath(character)
        if activeCharacter == character then Flow:First(character) end
    end)
    Network:SetConnection("FBDeathChoiceResult", "REMOTE_EVENT", function() Flow:Finish() end)
    player:GetAttributeChangedSignal("DeathChoice"):Connect(function()
        if player:GetAttribute("DeathChoice") == true and activeCharacter then Flow:First(activeCharacter) end
    end)
    player.CharacterAdded:Connect(function(character) Flow:Watch(character) end)
    local settings = DataHandler:ReadPath("Settings")
    local toggle = settings and settings:FindFirstChild("DeathScreenEnabled", true)
    if toggle and toggle:IsA("BoolValue") then
        toggle.Changed:Connect(function()
            if toggle.Value == false then
                if player:GetAttribute("DeathChoice") == true then Network:FireServerConnection("DeathChoice", "REMOTE_EVENT", "Lobby") end
                Flow:Stop()
            end
        end)
    end
    Flow:Watch(player.Character)
end

return Flow
