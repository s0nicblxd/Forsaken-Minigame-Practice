assert(not game:GetService("RunService"):IsRunning(), "Stop Play before applying ghost UI/emote fixes.")
local function find(path)
 local object=game
 for segment in path:gmatch("[^/]+") do object=object and object:FindFirstChild(segment) end
 return object
end
local edits={
{path=[==========[ReplicatedStorage/Systems/Player/UI/SidebarHandler]==========],old=[==========[	t3.MenusHidden = not b3]==========],new=[==========[    local character = game.Players.LocalPlayer.Character
    if character and character:HasTag("Ghost") then b3 = true end
	t3.MenusHidden = not b3]==========]},
{path=[==========[ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]==========],old=[==========[if v97 == workspace.Players.Spectating and not v98 then]==========],new=[==========[if v97 == workspace.Players.Spectating or v98 then]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/UI/Menus/Inventory]==========],old=[==========[tostring(LocalPlayer.Character.Parent) == "Spectating"]==========],new=[==========[(tostring(LocalPlayer.Character.Parent) == "Spectating" or LocalPlayer.Character:HasTag("Ghost"))]==========]},
{path=[==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========],old=[==========[	t1.__emoteDeferedTask = nil
	Network:SetConnection(]==========],new=[==========[    t1:__stopDeferedEmoteLoadTasks()
    t1.CurrentEmoteIndex = nil
	t1.__emoteDeferedTask = nil
	Network:SetConnection(]==========]},
{path=[==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========],old=[==========[		local s3_2 = game.ReplicatedStorage.Assets.Emotes:FindFirstChild(s3)]==========],new=[==========[        if t8 and t8.Character and t8.Character:HasTag("Ghost") then
            local viewer = game.Players.LocalPlayer.Character
            if not viewer or not viewer:HasTag("Ghost") then return end
        end
        if not b2 and t8 and t8.Player == game.Players.LocalPlayer then
            t1.CurrentEmoteIndex = nil
            if t1.EmoteIcon then t1.EmoteIcon:setLabel("Emote") end
        end
		local s3_2 = game.ReplicatedStorage.Assets.Emotes:FindFirstChild(s3)]==========]},
{path=[==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========],old=[==========[		if t8 then
			local Humanoid = t8.Character:]==========],new=[==========[		if t8 and t8.Character then
			local Humanoid = t8.Character:]==========]},
{path=[==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========],old=[==========[Network:FireServerConnection("StopEmote","REMOTE_EVENT",t1.CurrentEmoteIndex[1],t1.CurrentEmoteIndex[2])]==========],new=[==========[Network:FireServerConnection("StopEmote","REMOTE_EVENT",t1.CurrentEmoteIndex[1],t1.CurrentEmoteIndex[2])
                t1.CurrentEmoteIndex = nil
                if t1.EmoteIcon then t1.EmoteIcon:setLabel("Emote") end]==========]},
{path=[==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========],old=[==========[	if t1.DeviceConnection then
		t1.DeviceConnection:Disconnect()
	end
end

return t1]==========],new=[==========[    t1:__stopDeferedEmoteLoadTasks()
    t1.CurrentEmoteIndex = nil
    if t1.KeybindConnection then t1.KeybindConnection:Disconnect(); t1.KeybindConnection = nil end
    if t1.DeviceConnection then t1.DeviceConnection:Disconnect(); t1.DeviceConnection = nil end
    if t1.EmoteIcon then t1.EmoteIcon:Destroy(); t1.EmoteIcon = nil end
end

return t1]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[module.StopEmote = function(Player: Player, ForceStop)
	local Character = Player.Character ]==========],new=[==========[local Players = game:GetService("Players")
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

local function stopCharacterEmote(Player: Player, Character, ForceStop)]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[	local Actor : Types.Actor = Actors.CurrentActors[Player]
	Character:SetAttribute]==========],new=[==========[	module.CurrentEmotes[Character] = nil
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	Character:SetAttribute]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[		if Emote.Config.DestroyedServer then]==========],new=[==========[		if Emote.Config.DestroyedServer and not (Emote.Data and Emote.Data.FBGhostEmote) then]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[	Network:FireAllClientConnection("ReplicateEmoteData", "REMOTE_EVENT", false, Emote.Name, Emote.Data)]==========],new=[==========[    replicate(false, Emote.Name, Emote.Data)
    if Emote.Data and Emote.Data.FBGhostEmote then recipients("Stop", Character) end]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)]==========],new=[==========[module.StopEmote = function(Player, ForceStop) return stopCharacterEmote(Player, Player.Character, ForceStop) end

module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[		local emoteData = {Character = Character, Player = Player, SFXProperties = SoundProperties}]==========],new=[==========[        local isGhost = ghost(Character)
        if isGhost then SoundProperties.Parent = Character.PrimaryPart end
		local emoteData = {Character = Character, Player = Player, SFXProperties = SoundProperties, FBGhostEmote = isGhost}]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[		if CreatedFunction then
			CreatedFunction(emoteData)]==========],new=[==========[		if CreatedFunction and not isGhost then
			CreatedFunction(emoteData)]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[		Network:FireAllClientConnection("ReplicateEmoteData", "REMOTE_EVENT", true, EmoteName, emoteData)]==========],new=[==========[		replicate(true, EmoteName, emoteData)]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[					local otherEmote = module.CurrentEmotes[char]]==========],new=[==========[					if ghost(char) ~= isGhost then continue end
					local otherEmote = module.CurrentEmotes[char]]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[		local NewSound = Sounds:Play(SFX, SoundProperties)]==========],new=[==========[		local NewSound = not isGhost and Sounds:Play(SFX, SoundProperties) or nil]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[		NewAnim.Priority = Enum.AnimationPriority.Action4]==========],new=[==========[        if not NewAnim then
            if multiplier then multiplier:Destroy() end
            replicate(false, EmoteName, emoteData)
            return
        end
		NewAnim.Priority = Enum.AnimationPriority.Action4]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[			Janitor = _janitor
		}]==========],new=[==========[            Janitor = _janitor,
            GhostAudio = isGhost and {id = SFX, properties = SoundProperties, position = timePositionAudio or 0, started = workspace:GetServerTimeNow()} or nil
		}
        if isGhost then
            local audio = module.CurrentEmotes[Character].GhostAudio
            recipients("Play", Character, audio.id, audio.properties, audio.position, audio.started)
        end]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[	elseif EmoteType == "Voicelines" then]==========],new=[==========[	elseif EmoteType == "Voicelines" then
        if ghost(Character) then return end]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[	Network:SetConnection('PlayEmote', 'REMOTE_EVENT', module.PlayEmote)]==========],new=[==========[    local function bind(player)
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
	Network:SetConnection('PlayEmote', 'REMOTE_EVENT', module.PlayEmote)]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[if true then
				module.StopEmote(Player, true)]==========],new=[==========[if module.CurrentEmotes[Character] and module.CurrentEmotes[Character].Data == emoteData then
                stopCharacterEmote(Player, Character, true)]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/Game/Ghosts]==========],old=[==========[    GhostAmbience = true]==========],new=[==========[    GhostAmbience = true,
    FBGhostEmotes = true]==========]},
{path=[==========[ServerScriptService/Server/Systems/Core/GhostSupport]==========],old=[==========[        old.Archivable = true
        ghost = old:Clone()]==========],new=[==========[        local handler = require(ServerScriptService.Server.Miscellaneous.Other.EmoteHandler)
        handler.StopEmote(player, true)
        old:SetAttribute("UsingAnimations", nil)
        old.Archivable = true
        ghost = old:Clone()
        ghost:SetAttribute("UsingAnimations", nil)]==========]}
}
local sources={}
local originals={}
for _, edit in edits do
 local object=find(edit.path)
 assert(object and object:IsA("ModuleScript"), "Missing "..edit.path..". Nothing changed.")
 originals[object]=originals[object] or object.Source
 local source=sources[object] or object.Source:gsub("\r\n","\n")
 if source:find(edit.new,1,true) then
 else
  local first,last=source:find(edit.old,1,true)
  assert(first and not source:find(edit.old,last+1,true), "Unsupported source fragment: "..edit.path..". Nothing changed; send that module source.")
  source=source:sub(1,first-1)..edit.new..source:sub(last+1)
 end
 sources[object]=source
end
local parent=find("ReplicatedStorage/Systems/Player/Game")
assert(parent,"Player/Game folder missing. Nothing changed.")
local audio=parent:FindFirstChild("GhostEmoteAudio")
local audioSource=[==========[if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local Network = require(game.ReplicatedStorage.Modules.Network)
local Audio = {}
local sounds = {}
local links = {}
local group
local function ghost(character)
    return character and character:HasTag("Ghost")
end
local function stop(character)
    local record = sounds[character]
    sounds[character] = nil
    if record then
        record.connection:Disconnect()
        record.sound:Destroy()
    end
end
local function clear()
    local characters = {}
    for character in sounds do table.insert(characters, character) end
    for _, character in characters do stop(character) end
end
function Audio.Handle(action, character, id, properties, position, started)
    if action == "Stop" then stop(character); return end
    if action ~= "Play" or not ghost(Players.LocalPlayer.Character) or not ghost(character) or not character.PrimaryPart then return end
    stop(character)
    if type(id) ~= "string" or id == "" or id == "rbxassetid://0" then return end
    local sound = Instance.new("Sound")
    sound.Name = "GhostEmoteSFX"
    sound.SoundId = id
    for _, key in {"Volume", "PlaybackSpeed", "Looped", "RollOffMode", "RollOffMaxDistance", "RollOffMinDistance", "SoundGroup"} do
        if properties and properties[key] ~= nil then sound[key] = properties[key] end
    end
    sound.SoundGroup = group or sound.SoundGroup
    sound.Parent = character.PrimaryPart
    local record = {sound = sound}
    record.connection = character.AncestryChanged:Connect(function()
        if not character.Parent then stop(character) end
    end)
    sounds[character] = record
    sound.Ended:Connect(function() if sounds[character] == record then stop(character) end end)
    local elapsed = type(started) == "number" and math.max(0, workspace:GetServerTimeNow() - started) or 0
    sound.TimePosition = (position or 0) + elapsed * sound.PlaybackSpeed
    sound:Play()
end
function Audio.Start()
    Audio.Destroy()
    local service = game:GetService("SoundService")
    group = Instance.new("SoundGroup")
    group.Name = "FBGhostEmotes"
    group.Parent = service
    local source = service:FindFirstChild("Emotes") or service:FindFirstChild("Soundtrack")
    local function volume() if group then group.Volume = source and source.Volume or 1 end end
    volume()
    if source then table.insert(links, source:GetPropertyChangedSignal("Volume"):Connect(volume)) end
    Network:SetConnection("GhostEmoteAudio", "REMOTE_EVENT", Audio.Handle)
    table.insert(links, Players.LocalPlayer.CharacterAdded:Connect(clear))
    table.insert(links, game:GetService("CollectionService"):GetInstanceRemovedSignal("Ghost"):Connect(function(character)
        if character == Players.LocalPlayer.Character then clear() else stop(character) end
    end))
end
function Audio.Destroy()
    for _, connection in links do connection:Disconnect() end
    table.clear(links)
    clear()
    if group then group:Destroy(); group = nil end
end
return Audio
]==========]
if audio then assert(audio:IsA("ModuleScript"), "GhostEmoteAudio must be a ModuleScript. Nothing changed.");originals[audio]=audio.Source;sources[audio]=audioSource end
local changed=not audio
for object,source in sources do if object.Source~=source then changed=true end end
if not changed then print("Ghost UI/emote fix is already applied.");return end
local backup=Instance.new("Folder")
backup.Name="GhostUIEmoteBackup_"..tostring(os.time())
local function reference(parent,name,value)local object=Instance.new("ObjectValue");object.Name=name;object.Value=value;object.Parent=parent;return object end
for object,source in originals do
 local record=Instance.new("StringValue");record.Name=object:GetFullName();record.Value=source;record.Parent=backup
 reference(record,"Target",object)
 local installed=Instance.new("StringValue");installed.Name="Installed";installed.Value=sources[object];installed.Parent=record
end
local newAudio
local ok,err=pcall(function()
 if not audio then newAudio=Instance.new("ModuleScript");newAudio.Name="GhostEmoteAudio";newAudio.Source=audioSource;newAudio.Parent=parent;reference(backup,"CreatedAudio",newAudio)end
 for object,source in sources do object.Source=source end
end)
if not ok then
 for object,source in originals do pcall(function()object.Source=source end)end
 if newAudio then newAudio:Destroy()end
 backup:Destroy()
 error("Ghost UI/emote fix rolled back: "..tostring(err))
end
backup.Parent=game:GetService("ServerStorage")
print("Ghost UI/emote fix applied. Restart Play. Backup: ServerStorage/"..backup.Name)
