if not game:GetService("RunService"):IsClient() then return {} end
local Flow = require(game.ReplicatedStorage.Systems.Player.Game.DeathFlow)
local Screen = {__currentDeathEffectQueue = {}}
function Screen:SetDeathEffect(name, parameters, duration)
    self.__currentDeathEffectQueue[name] = {parameters, duration, os.clock()}
end
function Screen.Start()
    Flow:Watch(game.Players.LocalPlayer.Character)
end
function Screen.Destroy()
end
return Screen
