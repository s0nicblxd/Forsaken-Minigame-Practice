local RunService = game:GetService("RunService")
assert(not RunService:IsRunning(), "Stop Play before applying the Azure fixes.")
local ServerStorage = game:GetService("ServerStorage")
local function find(path)
    local value = game
    for segment in path:gmatch("[^/]+") do value = value and value:FindFirstChild(segment) end
    return value
end
local edits = {
{path=[==========[ReplicatedStorage/Systems/Character/QualityOfLife/DeathScreen]==========],old=[==========[if not game:GetService("RunService"):IsClient() then return {} end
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
    if character.Parent and character.Parent.Name == "Survivors" then Choice.FreezeHud() end
    local token = generation
    task.spawn(function()
        task.wait(.25)
        if token ~= generation or activeCharacter ~= character then return end
        black = screen.Resources.DeathUI:Clone()
        black.ResetOnSpawn = false
        black.Enabled = true
        black.Parent = player.PlayerGui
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
]==========],new=[==========[if not game:GetService("RunService"):IsClient() then return {} end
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
]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],old=[==========[		p154.State.ControllingGolem = p155;]==========],new=[==========[		p154.State.ControllingGolem = p155;
        p154.Rig:SetAttribute("FBAzureGolemActive", true)
        p154.Rig:SetAttribute("FBAzureGolemTransition", true)
        local transitionRig = p154.Rig
        local transitionToken = (transitionRig:GetAttribute("FBAzureTransitionToken") or 0) + 1
        transitionRig:SetAttribute("FBAzureTransitionToken", transitionToken)
        local function hideGolemShield(effect)
            if effect:IsA("ForceField") and transitionRig:GetAttribute("FBAzureGolemActive") and not transitionRig:GetAttribute("FBAzureGolemTransition") then
                if effect:GetAttribute("FBAzureShieldVisible") == nil then effect:SetAttribute("FBAzureShieldVisible", effect.Visible) end
                effect.Visible = false
            end
        end
        if p154.State.GolemShieldConnection then p154.State.GolemShieldConnection:Disconnect() end
        p154.State.GolemShieldConnection = transitionRig.DescendantAdded:Connect(hideGolemShield)
        p154.Maid:Add(p154.State.GolemShieldConnection)
        task.delay(5, function()
            if transitionRig.Parent and transitionRig:GetAttribute("FBAzureTransitionToken") == transitionToken then
                transitionRig:SetAttribute("FBAzureGolemTransition", false)
                for _, effect in transitionRig:GetDescendants() do hideGolemShield(effect) end
            end
        end)]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior]==========],old=[==========[		Util:GiveInvincible(p171.Rig, "GolemSwitch_" .. tostring(os.clock()), p171.Config.Golem.InvulnOnSwitch);]==========],new=[==========[		Util:GiveInvincible(p171.Rig, "GolemSwitch_" .. tostring(os.clock()), p171.Config.Golem.InvulnOnSwitch);
        p171.Rig:SetAttribute("FBAzureTransitionToken", (p171.Rig:GetAttribute("FBAzureTransitionToken") or 0) + 1)
        p171.Rig:SetAttribute("FBAzureGolemTransition", true)
        p171.Rig:SetAttribute("FBAzureGolemActive", false)
        if p171.State.GolemShieldConnection then p171.State.GolemShieldConnection:Disconnect(); p171.State.GolemShieldConnection = nil end
        for _, effect in p171.Rig:GetDescendants() do
            if effect:IsA("ForceField") and effect:GetAttribute("FBAzureShieldVisible") ~= nil then
                effect.Visible = effect:GetAttribute("FBAzureShieldVisible")
                effect:SetAttribute("FBAzureShieldVisible", nil)
            end
        end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[	local Highlight = t10.Highlight

	Highlight.LineThickness = Highlight.LineThickness * 2
	game.TweenService:Create(t10.Highlight, TweenInfo.new(n7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		LineThickness = 0.001
	}):Play()]==========],new=[==========[    t10 = t10 or {}
    local Highlight = t10.Highlight
    if Highlight and Highlight.Parent then
        Highlight.LineThickness *= 2
        game.TweenService:Create(Highlight, TweenInfo.new(n7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {LineThickness = 0.001}):Play()
    end]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[while t10.Part and t10.Part.Parent do]==========],new=[==========[while t10.Part and t10.Part.Parent and t10.Highlight and t10.Highlight.Parent do]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[	v53.Changed:Connect(function(property: string)]==========],new=[==========[	if v53 then
	v53.Changed:Connect(function(property: string)]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[	v52:Add(v53)
]==========],new=[==========[	v52:Add(v53)
	end
]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[            if not u17 then]==========],new=[==========[            if not u17 or not u17.Parent or not u17.PrimaryPart or not u5.Root or not u5.Root.Parent then]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[if not u5 or (not u5.Owner or u5.IsHolding) then]==========],new=[==========[if not u5 or not u5.Root or not u5.Root.Parent or (not u5.Owner or u5.IsHolding) then]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[                            u5:GiveCharacterAtropa(u25, u6.AtropaOnHit or 1);]==========],new=[==========[                            local victimHumanoid = u25 and u25:FindFirstChildOfClass("Humanoid")
                            if not victimHumanoid or victimHumanoid.Health <= 0 or not u25.PrimaryPart then return end
                            u5:GiveCharacterAtropa(u25, u6.AtropaOnHit or 1);]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[while task.wait() and (u11 and (u11.Parent and Util:IsAlive(u25))) do]==========],new=[==========[while task.wait() and u11 and u11.Parent and u25.PrimaryPart and u5.Root and u5.Root.Parent and Util:IsAlive(u25) do]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[local Health = u25.Humanoid.Health;]==========],new=[==========[local Health = victimHumanoid.Health;]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[u14 = u25.Humanoid.HealthChanged:Connect(function()]==========],new=[==========[u14 = victimHumanoid.HealthChanged:Connect(function()]==========]},
{path=[==========[ReplicatedStorage/Assets/Killers/Azure/Behavior/sv_AzureConstruct/sv_Vine]==========],old=[==========[if u25.Humanoid.Health <= Health - u6.DamageToRelease then]==========],new=[==========[if victimHumanoid.Health <= Health - u6.DamageToRelease then]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],old=[==========[		p59.State.ControllingGolem = p60]==========],new=[==========[		p59.State.ControllingGolem = p60
        p59.Rig:SetAttribute("FBAzureGolemActive", true)
        p59.Rig:SetAttribute("FBAzureGolemTransition", true)
        local transitionRig = p59.Rig
        local transitionToken = (transitionRig:GetAttribute("FBAzureTransitionToken") or 0) + 1
        transitionRig:SetAttribute("FBAzureTransitionToken", transitionToken)
        local function hideGolemShield(effect)
            if effect:IsA("ForceField") and transitionRig:GetAttribute("FBAzureGolemActive") and not transitionRig:GetAttribute("FBAzureGolemTransition") then
                if effect:GetAttribute("FBAzureShieldVisible") == nil then effect:SetAttribute("FBAzureShieldVisible", effect.Visible) end
                effect.Visible = false
            end
        end
        if p59.State.GolemShieldConnection then p59.State.GolemShieldConnection:Disconnect() end
        p59.State.GolemShieldConnection = transitionRig.DescendantAdded:Connect(hideGolemShield)
        p59.Maid:Add(p59.State.GolemShieldConnection)
        task.delay(5, function()
            if transitionRig.Parent and transitionRig:GetAttribute("FBAzureTransitionToken") == transitionToken then
                transitionRig:SetAttribute("FBAzureGolemTransition", false)
                for _, effect in transitionRig:GetDescendants() do hideGolemShield(effect) end
            end
        end)]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Behavior]==========],old=[==========[		Util:GiveInvincible(p62.Rig, "GolemSwitch", p62.Config.Golem.InvulnOnSwitch)]==========],new=[==========[		Util:GiveInvincible(p62.Rig, "GolemSwitch", p62.Config.Golem.InvulnOnSwitch)
        p62.Rig:SetAttribute("FBAzureTransitionToken", (p62.Rig:GetAttribute("FBAzureTransitionToken") or 0) + 1)
        p62.Rig:SetAttribute("FBAzureGolemTransition", true)
        p62.Rig:SetAttribute("FBAzureGolemActive", false)
        if p62.State.GolemShieldConnection then p62.State.GolemShieldConnection:Disconnect(); p62.State.GolemShieldConnection = nil end
        for _, effect in p62.Rig:GetDescendants() do
            if effect:IsA("ForceField") and effect:GetAttribute("FBAzureShieldVisible") ~= nil then
                effect.Visible = effect:GetAttribute("FBAzureShieldVisible")
                effect:SetAttribute("FBAzureShieldVisible", nil)
            end
        end]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[	local Highlight = t10.Highlight

	Highlight.LineThickness = Highlight.LineThickness * 2
	game.TweenService:Create(t10.Highlight, TweenInfo.new(n5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		LineThickness = 0.001
	}):Play()]==========],new=[==========[    t10 = t10 or {}
    local Highlight = t10.Highlight
    if Highlight and Highlight.Parent then
        Highlight.LineThickness *= 2
        game.TweenService:Create(Highlight, TweenInfo.new(n5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {LineThickness = 0.001}):Play()
    end]==========]},
{path=[==========[ServerStorage/Assets/Killers/Azure/Config/cl_ObjectBehavior/cl_Vine]==========],old=[==========[while t10.Part and t10.Part.Parent do]==========],new=[==========[while t10.Part and t10.Part.Parent and t10.Highlight and t10.Highlight.Parent do]==========]}
}
local CAMERA_SOURCE = [==========[if not game:GetService("RunService"):IsClient() then return {} end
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
]==========]
local pending = {}
local originals = {}
for _, edit in edits do
    local object = find(edit.path)
    assert(object and object:IsA("ModuleScript"), "Missing " .. edit.path .. ". Nothing changed.")
    local source = pending[object] or object.Source
    originals[object] = originals[object] or object.Source
    local start, finish = source:find(edit.old, 1, true)
    if source:find(edit.new, 1, true) then
    elseif start then
        assert(not source:find(edit.old, finish + 1, true), "Ambiguous patch: " .. edit.path .. ". Nothing changed.")
        pending[object] = source:sub(1, start - 1) .. edit.new .. source:sub(finish + 1)
    else
        assert(source:find(edit.new, 1, true), "Unrecognized source: " .. edit.path .. ". Nothing changed.")
    end
end
local camera = find("ReplicatedStorage/Systems/Character/Game/AzureCameraOffsets")
assert(camera and camera:IsA("ModuleScript"), "Apply Prebalance Cleanup first. Nothing changed.")
originals[camera] = camera.Source
pending[camera] = CAMERA_SOURCE
local changed = false
for object, source in pending do if object.Source ~= source then changed = true; break end end
if not changed then print("Azure follow-up is already applied."); return end
local backup = Instance.new("Folder")
backup.Name = "AzureFollowupBackup_" .. tostring(os.time())
for object, source in originals do
    local entry = Instance.new("StringValue")
    entry.Name = object:GetFullName()
    entry.Value = source
    local target = Instance.new("ObjectValue")
    target.Name = "Target"
    target.Value = object
    target.Parent = entry
    entry.Parent = backup
end
backup.Parent = ServerStorage
local ok, err = pcall(function()
    for object, source in pending do object.Source = source end
end)
if not ok then
    for object, source in originals do pcall(function() object.Source = source end) end
    error("Rolled back Azure fixes: " .. tostring(err))
end
print("Azure follow-up applied. Original sources saved in ServerStorage/" .. backup.Name .. ". Start a fresh Play session.")
