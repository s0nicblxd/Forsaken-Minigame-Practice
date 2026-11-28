local t1 = {
	Data = {
		Duration = 10,
		MaxLevel = 5,
		Stackable = false,
		Description = "Gives the user overheal at the cost of being 45% slower.\n40 overheal is added for every level of this status.\nIf the overheal reaches 0 while still in effect, then the effect is forcibly cancelled.\nUser cannot be inflicted with Bleeding, Burning, Poisoned, Regeneration, Speed, or Vulnerable while in effect."
	}
}
local t2 = {
	"Bleeding",
	"Burning",
	"Poisoned",
	"Regeneration",
	"Speed",
	"Vulnerable",
	"Corrupted"
}
local _ = {
	Head = true,
	Torso = true,
	LeftArm = true,
	RightArm = true,
	LeftLeg = true,
	RightLeg = true
}
local Util = require(game.ReplicatedStorage.Modules.Util)
local Statuses = require(game.ReplicatedStorage.Modules.Statuses)
local NoobSupport = require(game.ReplicatedStorage.Modules.NoobSupport)

function t1.Applied(p1) -- line: 36
	-- upvalues: t2 (copy), Statuses (copy), Util (copy)
	if game["Run Service"]:IsServer() and not p1.LimbData then
        NoobSupport.PriorityOn(p1)
		for _, v in pairs(t2) do
			Statuses:RemoveStatus(p1.Player, v)
			p1.Character:SetAttribute(`{ v }Disabled`, true)
		end

		Util:ApplyOverheal(p1.Player, p1.Level * 40, true)

		if p1.Character.PrimaryPart then
			require(game.ReplicatedStorage.Modules.Sounds):Play("rbxassetid://11450310", {
				Parent = p1.Character.PrimaryPart
			})
		end

		p1.LimbData = {}
		p1.ClothingData = {}

		for _, descendant in pairs(p1.Character:GetDescendants()) do
			if descendant:IsA("BasePart") then
				local v11 = descendant.Name == "Handle"

				p1.LimbData[descendant] = {
					Color = descendant.Color,
					Material = descendant.Material,
					TextureId = v11 and (not not descendant:FindFirstChildOfClass("SpecialMesh") and descendant:FindFirstChildOfClass("SpecialMesh").TextureId) or nil,
					MeshTextureID = descendant:IsA("MeshPart") and descendant.TextureID or nil
				}
				descendant.Color = Color3.fromRGB(99, 95, 98)
				descendant.Material = Enum.Material.Slate

				if v11 and descendant:FindFirstChildOfClass("SpecialMesh") then
					descendant:FindFirstChildOfClass("SpecialMesh").TextureId = ""
				end

				if descendant:IsA("MeshPart") then
					descendant.TextureID = ""
				end
			elseif descendant:IsA("Pants") then
				p1.ClothingData[descendant] = {
					PantsTemplate = descendant.PantsTemplate
				}
				descendant.PantsTemplate = ""
			elseif descendant:IsA("Shirt") then
				p1.ClothingData[descendant] = {
					ShirtTemplate = descendant.ShirtTemplate
				}
				descendant.ShirtTemplate = ""
			elseif descendant:IsA("Decal") then
				p1.ClothingData[descendant] = {
					DecalId = descendant.Texture
				}
				descendant.Texture = ""
			end
		end

		if p1.Data.OnStart then
			task.spawn(p1.Data.OnStart)
		end

		local Humanoid = p1.Character:FindFirstChild("Humanoid")

		if Humanoid then
            p1.NoobLastOverheal = Humanoid:GetAttribute("Overheal") or 0
			p1.OverhealConnection = Humanoid:GetAttributeChangedSignal("Overheal"):Connect(function() -- line: 98
				-- upvalues: Humanoid (copy), p1 (copy), Statuses (copy)
				local Overheal = Humanoid:GetAttribute("Overheal")
                local lost = (p1.NoobLastOverheal or 0) - (Overheal or 0)
                p1.NoobLastOverheal = Overheal or 0
                if p1.NoobActor and lost >= (p1.NoobActor.Config.SlateskinHitSoundThreshold or 6) then NoobSupport.Sound(p1.NoobActor, "SlateskinHit") end

				if not Overheal or Overheal <= 0 then
					p1.NoobBroken = true
                    p1.Cancelled = true
					Statuses:RemoveStatus(p1.Player, "Slateskin")
				end
			end)

			return
		end
	elseif game["Run Service"]:IsClient() then
		local Util2 = require(game.ReplicatedStorage.Modules.Util)

		if not p1.SpeedMultiplier then
			p1.SpeedMultiplier = Util2:CreateSpeedMultiplier(p1.Player, 1, "SlateskinStatus")
		end

		if not p1.FOVMultiplier then
			p1.FOVMultiplier = Util2:CreateFOVMultiplier(p1.Player, 1, "SlateskinStatus")
		end

		local v14 = not p1.Data.Instant and 0.3 or 0

		game.TweenService:Create(p1.SpeedMultiplier, TweenInfo.new(v14), {
			Value = 0.55
		}):Play()
		game.TweenService:Create(p1.FOVMultiplier, TweenInfo.new(v14), {
			Value = 0.85
		}):Play()
	end
end
function t1.Removed(p2) -- line: 120
	-- upvalues: Util (copy), t2 (copy)
	if p2.OverhealConnection then
		p2.OverhealConnection:Disconnect()
		p2.OverhealConnection = nil
	end

	if game["Run Service"]:IsServer() then
        NoobSupport.SlateRemoved(p2)
		Util:ApplyOverheal(p2.Player, 0)

		for k, v in pairs(p2.LimbData or {}) do
			if v.TextureId and k:FindFirstChildOfClass("SpecialMesh") then
				k:FindFirstChildOfClass("SpecialMesh").TextureId = v.TextureId
			end

			if v.MeshTextureID and k:IsA("MeshPart") then
				k.TextureID = v.MeshTextureID
			end

			k.Color = v.Color
			k.Material = v.Material
		end

		for v18, v19 in p2.ClothingData or {} do
			if v18:IsA("Pants") then
				v18.PantsTemplate = v19.PantsTemplate
			elseif v18:IsA("Shirt") then
				v18.ShirtTemplate = v19.ShirtTemplate
			elseif v18:IsA("Decal") then
				v18.Texture = v19.DecalId
			end
		end

		if p2.Data.OnEnd then
			task.spawn(p2.Data.OnEnd)
		end

		for _, v in pairs(t2) do
			p2.Character:SetAttribute(`{ v }Disabled`, nil)
		end

		return
	end

	if game["Run Service"]:IsClient() then
		for _, v in pairs({
			p2.SpeedMultiplier,
			p2.FOVMultiplier
		}) do
			game.TweenService:Create(v, TweenInfo.new(1), {
				Value = 1
			}):Play()
			game.Debris:AddItem(v, 1)
		end

		p2.SpeedMultiplier = nil
		p2.FOVMultiplier = nil
	end
end

return t1

