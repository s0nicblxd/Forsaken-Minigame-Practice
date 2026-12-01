local RunService = game:GetService("RunService")
assert(RunService:IsRunning() and RunService:IsClient(), "Run this in the CLIENT Command Bar during Play.")
local player = game.Players.LocalPlayer
local character = player.Character
local data = player:FindFirstChild("PlayerData")
local settings = data and data:FindFirstChild("Settings")
local keys = settings and settings:FindFirstChild("Keybinds")
local bind = keys and keys:FindFirstChild("Emote")
local initializer = require(game.ReplicatedStorage.Initializer)
local emotes = initializer.CharacterSystems and initializer.CharacterSystems.Emotes
local menu = emotes and emotes.EmoteMenu
print("[Emote wheel] Role:", character and character.Parent and character.Parent.Name, "Ghost:", character and character:HasTag("Ghost"), "Bound key:", bind and bind.Value)
print("[Emote wheel] Module loaded:", emotes ~= nil, "Input connected:", emotes and emotes.KeybindConnection and emotes.KeybindConnection.Connected, "Menu:", menu and menu.FrameHolder and menu.FrameHolder.Parent, "Visible:", menu and menu.CurrentlyVisible)
print("[Emote wheel] UsingAnimations:", character and character:GetAttribute("UsingAnimations"), "Selected:", emotes and emotes.CurrentEmoteIndex, "GamepadDisabled:", workspace:GetAttribute("GamepadDisabled"))
print("[Emote wheel] Read-only check complete; nothing changed.")
