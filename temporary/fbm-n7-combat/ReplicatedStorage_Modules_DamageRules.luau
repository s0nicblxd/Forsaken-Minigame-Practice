-- Both damage routes call this once, before victim resistance is applied.
local DamageRules={}
function DamageRules.ScaleDamage(source,damage)
 if not source then return damage end
 if source:IsA("Player") then source=source.Character end
 if not source then return damage end
 local reduction=tonumber(source:GetAttribute("WeaknessNerf")) or 0
 return damage*math.clamp(1-reduction/100,0,1)
end
local fbmN7ScaleDamage = DamageRules.ScaleDamage
function DamageRules.ScaleDamage(source, damage, target)
    local result = fbmN7ScaleDamage(source, damage)
    if source and source:IsA("Player") then source = source.Character end
    if target and target:IsA("Humanoid") then target = target.Parent end
    local players = workspace:FindFirstChild("Players")
    local survivors = players and players:FindFirstChild("Survivors")
    if target and target:GetAttribute("N7CombatClone") and survivors and source and source.Parent == survivors then return result * 2 end
    return result
end
return DamageRules
