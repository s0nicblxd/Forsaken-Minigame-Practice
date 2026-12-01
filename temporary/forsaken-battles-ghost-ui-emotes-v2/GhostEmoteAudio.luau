if not game:GetService("RunService"):IsClient() then return {} end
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
