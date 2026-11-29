local Statuses = require(game.ReplicatedStorage.Modules.Statuses)
local Balance = {}
function Balance.PursuitDamage(config, heldTime, hunting, humanoid)
    local damage = 30
    for _, tier in config.PursuitDamageTiers or {{0.75, 30}, {1, 35}, {1.25, 40}} do
        if heldTime >= tier[1] then damage = tier[2] end
    end
    if hunting then
        damage += config.PursuitHuntBonusDamage or 5
        if humanoid then
            local hardDamage = math.clamp(humanoid:GetAttribute("HardDamage") or 0, 0, humanoid.MaxHealth)
            damage += math.floor(hardDamage * (config.PursuitHardDamageBonus or 0.15))
        end
    end
    return damage
end
function Balance.EviscerateRecovery(actor, hit)
    local status = table.clone(actor.Config.EviscerateSlowness)
    if hit then status.Duration *= 0.5 end
    Statuses:ApplyStatus(actor.Rig, "Slowness", status)
end
function Balance.OrbSpeed(config, distance)
    local speed = config.BloodOrbAttractionSpeed or 70
    return math.clamp((config.BloodOrbAttractRange - distance) / config.BloodOrbAttractRange * speed, 0, speed)
end
function Balance.RemainingEndlag(duration, started, now)
    return math.max(0, duration - (started and math.max(0, now - started) or 0))
end
function Balance.NormalizeCollision(rig)
    local function resize(part)
        if part.Name == "CollisionHitbox" and part:IsA("BasePart") then
            part.Size = Vector3.new(2.5, part.Size.Y, 2.5)
        end
    end
    local part = rig:FindFirstChild("CollisionHitbox")
    if part then resize(part); return end
    local added, destroying
    added = rig.ChildAdded:Connect(function(child)
        if child.Name == "CollisionHitbox" then
            resize(child)
            added:Disconnect()
            destroying:Disconnect()
        end
    end)
    destroying = rig.Destroying:Connect(function() added:Disconnect(); destroying:Disconnect() end)
end
return Balance
