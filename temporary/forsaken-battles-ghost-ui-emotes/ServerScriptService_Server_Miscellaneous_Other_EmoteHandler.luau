local module = {
	CurrentEmotes = {}
}

local Network = require(game:GetService("ReplicatedStorage").Modules.Network)
local Util = require(game.ReplicatedStorage.Modules.Util)
local Actors = require(game.ReplicatedStorage.Modules.Actors)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Types = require(game.ReplicatedStorage.GlobalTypes)
local Janitor = require(game.ReplicatedStorage.Modules.Misc.Janitor)

local Emotes = game.ReplicatedStorage.Assets:FindFirstChild('Emotes');
local EmoteSyncRadius = 10
local defaultEmote = {
	DisplayName = "Wave",
	Description = "haiii :D :D",
	Credits = "Made By: ROBLOX",
	RenderImage = "rbxassetid://132063131763271",
	Price = 50,
	AssetID = "rbxassetid://128777973",
	SFX = "rbxassetid://154865749"
}

local Players = game:GetService("Players")
local function ghost(character) return character and character:HasTag("Ghost") end
local function recipients(action, character, id, properties, position, started)
    for _, recipient in Players:GetPlayers() do
        if ghost(recipient.Character) then
            Network:FireClientConnection(recipient, "GhostEmoteAudio", "REMOTE_EVENT", action, character, id, properties, position, started)
        end
    end
end
local function replicate(started, name, data)
    if data and data.FBGhostEmote then
        for _, recipient in Players:GetPlayers() do
            if ghost(recipient.Character) then Network:FireClientConnection(recipient, "ReplicateEmoteData", "REMOTE_EVENT", started, name, data) end
        end
    else Network:FireAllClientConnection("ReplicateEmoteData", "REMOTE_EVENT", started, name, data) end
end

local function stopCharacterEmote(Player: Player, Character, ForceStop)
	if not Character then 
		return
	end
	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	if not Humanoid then
		return
	end
	local Emote = module.CurrentEmotes[Character]
	if not Emote then
		return
	end
	if Emote.Config and Emote.Config.Uncancellable and (not ForceStop) then
		return
	end
	module.CurrentEmotes[Character] = nil
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	Character:SetAttribute("UsingAnimations", nil)
	if Actor then
		Actor:ChangeExpression("Happy", 0)
		Actor:DisableAbilities("Emoting", false)
	end

	if Character:FindFirstChild("SpeedMultipliers") and Character.SpeedMultipliers:FindFirstChild("Emoting") then
		Character.SpeedMultipliers.Emoting:Destroy()
	end
	if Emote.Janitor then Emote.Janitor:Destroy() end
	task.spawn(function()
		repeat task.wait() until Humanoid.Parent == nil or Humanoid.Jump == false
		if Emote.JumpPower then
			Humanoid.JumpPower = Emote.JumpPower
		end
		if Emote.JumpHeight then
			Humanoid.JumpHeight = Emote.JumpHeight
		end
	end)
	if Emote.Config and Emote.Config.AutoWalk then
		Network:FireClientConnection(Player, "EmoteAutoWalk", "REMOTE_EVENT", false)
	end
	if Emote.Config then
		if Emote.Config.DestroyedServer and not (Emote.Data and Emote.Data.FBGhostEmote) then
			Emote.Config.DestroyedServer(Emote.Data)
		end
	end
    replicate(false, Emote.Name, Emote.Data)
    if Emote.Data and Emote.Data.FBGhostEmote then recipients("Stop", Character) end
	
	if Emote.Animation then Emote.Animation:Stop(0) end
	if Emote.Sound then Emote.Sound:Destroy() end
	
	module.CurrentEmotes[Character] = nil
end

module.StopEmote = function(Player, ForceStop) return stopCharacterEmote(Player, Player.Character, ForceStop) end

module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	if not EmoteName then
		return
	end
	local Class = Actor and Actor.Config and Actor.Config.Class or "Survivalist"
	
	local FoundEmote = Emotes:FindFirstChild(EmoteName)
	local RequiredEmote
	if Actor and Actor.Config and Actor.Config.Emotes then
		RequiredEmote = EmoteType == "Voicelines" and Actor.Config.Emotes.Voicelines and Actor.Config.Emotes.Voicelines[EmoteName] or Actor.Config.Emotes.Animations and Actor.Config.Emotes.Animations[EmoteName] or Actor.Config.Emotes[EmoteName] or game.ReplicatedStorage.Assets.Emotes:FindFirstChild(EmoteName) and require(game.ReplicatedStorage.Assets.Emotes:FindFirstChild(EmoteName)) or defaultEmote
	end
	
	if not RequiredEmote then
		if not FoundEmote then
			return
		end
		RequiredEmote = require(FoundEmote);
	end
	
	if not RequiredEmote then
		return
	end
	
	local Character : Model = Actor and Actor.Rig or Player.Character 
	if not Character then 
		return
	end
	
	if module.CurrentEmotes[Character] then return end
	
	local Humanoid = Character:FindFirstChildOfClass('Humanoid')
	if not Humanoid then 
		return
	end
	
	local CreatedFunction = RequiredEmote.CreatedServer
	if EmoteType == "Animations" then
		local timePositionAudio
		local timePositionAnim
		module.StopEmote(Player, true)
		task.wait()
		
		local SFX = typeof(RequiredEmote.SFX) == 'table' and (RequiredEmote.SFX[1] and RequiredEmote.SFX[math.random(1, #RequiredEmote.SFX)] or RequiredEmote.SFX[Class]) or RequiredEmote.SFX or ""
		local AnimID = typeof(RequiredEmote.AssetID) == 'table' and (RequiredEmote.AssetID[1] and RequiredEmote.AssetID[math.random(1, #RequiredEmote.AssetID)] or RequiredEmote.AssetID[Class]) or RequiredEmote.AssetID or ""
		
		local SoundProperties = {
			SoundGroup = game.SoundService.Soundtrack,
			RollOffMaxDistance = 18,
			Volume = 0.5,
			Parent = Character.PrimaryPart,
			Name = "PlayerEmoteSFX",
			RollOffMinDistance = 12
		}
		if RequiredEmote.SFXProperties then 
			for Index, Value in RequiredEmote.SFXProperties do 
				SoundProperties[Index] = Value
			end
		end
		
		local walkSpeed = Actor and Actor.Speed or 12
		local Speed = RequiredEmote.Speed and RequiredEmote.Speed/walkSpeed or 0
		
        local isGhost = ghost(Character)
        if isGhost then SoundProperties.Parent = Character.PrimaryPart end
		local emoteData = {Character = Character, Player = Player, SFXProperties = SoundProperties, FBGhostEmote = isGhost}
		if CreatedFunction and not isGhost then
			CreatedFunction(emoteData)
		end
		replicate(true, EmoteName, emoteData)
		
		local multiplier = Util:CreateSpeedMultiplier(Player, Speed, "Emoting")
		if (not Player:FindFirstChild("PlayerData")) or (Player.PlayerData:FindFirstChild("Settings") and Player.PlayerData.Settings:FindFirstChild("EmoteSyncing", true) and Player.PlayerData.Settings:FindFirstChild("EmoteSyncing", true).Value == true and (RequiredEmote.SyncAnim or RequiredEmote.SyncMusic)) then
			local closeCharacters = {}
			for _, p in pairs(game.Players:GetPlayers()) do local v = p.Character and p.Character:FindFirstChildOfClass('Humanoid') if not v then continue end
				if v:IsA("Humanoid") and v.Health > 0 and v.Parent:IsA("Model") and v.Parent.PrimaryPart and (v.Parent.PrimaryPart.Position-Character.PrimaryPart.Position).Magnitude <= EmoteSyncRadius then
					table.insert(closeCharacters, {Player = v.Parent, Distance = (v.Parent.PrimaryPart.Position-Character.PrimaryPart.Position).Magnitude})
				end
			end
			table.sort(closeCharacters, function(a, b)
				return a.Distance <= b.Distance
			end)
			if closeCharacters then
				for _, plr in ipairs(closeCharacters) do
					local char : Model = plr.Player
					if char == Character then
						continue
					end
					if not char then
						continue
					end
					local targetPlayer = game.Players:GetPlayerFromCharacter(char)
					if targetPlayer and targetPlayer:FindFirstChild("PlayerData") and targetPlayer.PlayerData:FindFirstChild("Settings") and targetPlayer.PlayerData.Settings:FindFirstChild("EmoteSyncing", true) and targetPlayer.PlayerData.Settings:FindFirstChild("EmoteSyncing", true).Value == false then
						continue
					end
					if ghost(char) ~= isGhost then continue end
					local otherEmote = module.CurrentEmotes[char]
					if otherEmote and otherEmote.Name == EmoteName then
						if otherEmote.Animation and RequiredEmote.SyncAnim then
							timePositionAnim = otherEmote.Animation.TimePosition
						end
						if otherEmote.Sound and (RequiredEmote.SyncAnim or RequiredEmote.SyncMusic) then
							timePositionAudio = otherEmote.Sound.TimePosition
						end
						break
					end
				end
			end
		end
		
		local NewSound = not isGhost and Sounds:Play(SFX, SoundProperties) or nil
		local NewAnim : AnimationTrack = Util:LoadAnimationFromID(Character:FindFirstChildOfClass("Humanoid"), AnimID)
        if not NewAnim then
            if multiplier then multiplier:Destroy() end
            replicate(false, EmoteName, emoteData)
            return
        end
		NewAnim.Priority = Enum.AnimationPriority.Action4
		NewAnim:Play(0)
		
		if timePositionAnim then
			NewAnim.TimePosition = timePositionAnim
		end
		if timePositionAudio and NewSound then
			NewSound.TimePosition = timePositionAudio
		end
		
		if Actor then
			Actor:ChangeExpression("Happy")
		end
		
		local _janitor = Janitor.new()
		local stoppedConnection
		_janitor:Add(NewAnim.Stopped:Connect(function()
			task.wait()
			if module.CurrentEmotes[Character] and module.CurrentEmotes[Character].Data == emoteData then
                stopCharacterEmote(Player, Character, true)
			end
		end))
		
		Humanoid.Parent:SetAttribute("UsingAnimations", true)
		if Actor then
			Actor:DisableAbilities("Emoting", true)
		end
		
		task.wait()
		
		local oldJumpPower = Humanoid.JumpPower
		local oldJumpHeight = Humanoid.JumpHeight
		Humanoid.JumpPower = 0
		Humanoid.JumpHeight = 0
		
		local jumpConnection
		_janitor:Add(Humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
			if true then
				module.StopEmote(Player)
			end
		end))
		
		local previousHealth = Humanoid.Health
		local healthConnection
		_janitor:Add(Humanoid.HealthChanged:Connect(function(health)
			if health < previousHealth then
				module.StopEmote(Player, true)
			else
				previousHealth = health
			end
		end))
		
		if NewSound then
			NewSound.Stopped:Connect(function()
				NewSound:Destroy()
			end)
		end

		if RequiredEmote.AutoWalk then
			Network:FireClientConnection(Player, "EmoteAutoWalk", "REMOTE_EVENT", true)
		end

		module.CurrentEmotes[Character] = {
			Name = EmoteName,
			Config = RequiredEmote,
			Data = emoteData,
			JumpPower = oldJumpPower,
			JumpHeight = oldJumpHeight,
			Animation = NewAnim,
			Sound = NewSound,
            Janitor = _janitor,
            GhostAudio = isGhost and {id = SFX, properties = SoundProperties, position = timePositionAudio or 0, started = workspace:GetServerTimeNow()} or nil
		}
        if isGhost then
            local audio = module.CurrentEmotes[Character].GhostAudio
            recipients("Play", Character, audio.id, audio.properties, audio.position, audio.started)
        end
		
	elseif EmoteType == "Voicelines" then
        if ghost(Character) then return end
		local Voiceline = RequiredEmote.Voiceline
		require(game.ReplicatedStorage.Modules.Sounds):PlayVoiceline(Actor, Voiceline, {
			Priority = 50
		})

		if CreatedFunction then
			CreatedFunction({Character = Character})
		end
	else
		warn("[EMOTEHANDLER] "..tostring(EmoteType).." is not a valid emote type.")
	end
end

module.Start = function()
    local function bind(player)
        player.CharacterRemoving:Connect(function(character) stopCharacterEmote(player, character, true) end)
    end
    Players.PlayerAdded:Connect(bind)
    for _, player in Players:GetPlayers() do bind(player) end
    game:GetService("CollectionService"):GetInstanceAddedSignal("Ghost"):Connect(function(character)
        task.delay(.25, function()
            local player = Players:GetPlayerFromCharacter(character)
            if not player or not ghost(player.Character) then return end
            for rig, emote in module.CurrentEmotes do
                local audio = emote.GhostAudio
                if ghost(rig) and audio then
                    Network:FireClientConnection(player, "GhostEmoteAudio", "REMOTE_EVENT", "Play", rig, audio.id, audio.properties, audio.position, audio.started)
                end
            end
        end)
    end)
	Network:SetConnection('PlayEmote', 'REMOTE_EVENT', module.PlayEmote)
	Network:SetConnection('StopEmote', 'REMOTE_EVENT', module.StopEmote)
end

return module