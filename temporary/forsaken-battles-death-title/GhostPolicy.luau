local Policy = {}

function Policy.IsGhost(character)
    return typeof(character) == "Instance" and character:IsA("Model") and character:HasTag("Ghost")
end

function Policy.IsLiving(character)
    if typeof(character) ~= "Instance" or not character:IsA("Model") or Policy.IsGhost(character) then return false end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    return character.Parent ~= nil and character.PrimaryPart ~= nil and humanoid ~= nil and humanoid.Health > 0
end

function Policy.CanJoin(player, actors, spectatorFolder)
    local character = player.Character
    return player:GetAttribute("Loaded") == true and not actors[player] and spectatorFolder ~= nil
        and Policy.IsLiving(character) and character.Parent == spectatorFolder
end

function Policy.ValidTarget(ghost, target, action, config, playerFolders)
    if not Policy.IsGhost(ghost) or not ghost.PrimaryPart or not Policy.IsLiving(target) then return false end
    local role = target.Parent
    local survivors = playerFolders:FindFirstChild("Survivors")
    local killers = playerFolders:FindFirstChild("Killers")
    if role ~= survivors and (action ~= "Haunt" or role ~= killers) then return false end
    local range = action == "Haunt" and config.HauntRange or action == "Cheer" and config.CheerRange
    if not range then return false end
    return (target.PrimaryPart.Position - ghost.PrimaryPart.Position).Magnitude <= range
end

function Policy.Ready(state, action, now, config)
    local duration = action == "Haunt" and config.HauntCooldown or action == "Cheer" and config.CheerCooldown
    return type(duration) == "number" and now >= (state[action] or -math.huge) + duration
end

return Policy
