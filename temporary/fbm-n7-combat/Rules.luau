local Rules = {}
Rules.Modes = {"Closest", "Defend", "Custom"}
Rules.Health = 30
Rules.Speed = 24
Rules.Damage = 10
Rules.Cooldown = 1.8
Rules.Windup = .25
Rules.Linger = .3
Rules.AttackRange = 5
Rules.EngageRange = 16
Rules.LeashRange = 24
function Rules.Lifetime(count, custom)
    local penalty = math.min(.4, math.max(0, count - 1) * .1)
    return (custom and 5 or 10) * (1 - penalty)
end
function Rules.Deadline(previous, proposed)
    return previous and math.min(previous, proposed) or proposed
end
function Rules.CanDamageTarget(owner, victim)
    return victim ~= owner and victim ~= nil
end
function Rules.AnimationSpeed(nativeWindup)
    return math.max(.01, tonumber(nativeWindup) or .1) / Rules.Windup
end
function Rules.Choose(mode, current, candidates, ownerPosition, clonePosition)
    if mode == "Custom" then
        for _, rig in ipairs(candidates) do if rig == current then return rig end end
        return nil
    end
    if mode == "Defend" and current then
        for _, rig in ipairs(candidates) do
            if rig == current and (rig.PrimaryPart.Position - ownerPosition).Magnitude <= Rules.LeashRange then return rig end
        end
    end
    local nearest, distance
    for _, rig in ipairs(candidates) do
        local ownerDistance = (rig.PrimaryPart.Position - ownerPosition).Magnitude
        local targetDistance = (rig.PrimaryPart.Position - clonePosition).Magnitude
        if (mode ~= "Defend" or ownerDistance <= Rules.EngageRange) and (not distance or targetDistance < distance) then
            nearest, distance = rig, targetDistance
        end
    end
    return nearest
end
return Rules
