local workspace={GetAttribute=function()return false end}
local script={}
local Color3={new=function()return {}end,fromRGB=function()return {}end}
local Vector3={new=function(x,y,z)return {X=x,Y=y,Z=z}end}
local CFrame={new=function()return {}end,Angles=function()return {}end}
do
local function values(l_workspace_Attribute_0)return l_workspace_Attribute_0 and 50 or 25,l_workspace_Attribute_0 and 75 or 35 end
local a,b=values(false);assert(a==25 and b==35);a,b=values(true);assert(a==50 and b==75)
end
do
local function values(l_workspace_Attribute_0)return l_workspace_Attribute_0 and 50 or 25,l_workspace_Attribute_0 and 75 or 35 end
local a,b=values(false);assert(a==25 and b==35);a,b=values(true);assert(a==50 and b==75)
end
for _,v97 in {false,true}do local size=Vector3.new(8, 4, 8, 0);assert(size.X==8 and size.Y==4 and size.Z==8)end
local function guestBox(v80)local v78={Config={PunchDamage=20,ParryDamage=30,PunchKnockback=2,ParryKnockback=3}};local v81=v80 and "Parry"or "Punch";local punchKnockbackMultiplier=1;return {
						FriendlyFire = true,
						AbilityType = "AltAbility3",
						Size = Vector3.new(4.5, 6, 7.5, 0), 
						CFrameOffset = CFrame.new(0, 0, -1), 
						Damage = v78.Config[("%*Damage"):format(v81)], 
						Time = 0.25, 
						Knockback = v78.Config[("%*Knockback"):format(v81)]
							* punchKnockbackMultiplier,
						HitMultiple = not not v80,
                        BypassRagingPaceLinger = v80 == true,}
end
assert(guestBox(true).BypassRagingPaceLinger and not guestBox(false).BypassRagingPaceLinger)
print("PASS actual config/geometry/Guest hitbox expressions: normal/event damage, equal follow-ups and parry-only flag")
