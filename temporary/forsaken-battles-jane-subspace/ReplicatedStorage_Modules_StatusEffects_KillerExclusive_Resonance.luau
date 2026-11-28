local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Util = require(ReplicatedStorage.Modules.Util)
local Statuses = require(ReplicatedStorage.Modules.Statuses)
local Actors = require(ReplicatedStorage.Modules.Actors)
local t1 = {
	Data = {
		Duration = 40,
		MaxLevel = 3,
		Stackable = false,
		Description = "Increases stun duration for Jane's Hatchet depending on level.\nWears off once stunned.",
		StunDurations = {
			[1] = 2.25,
            [2] = 3.25,
            [3] = 4.25
		}
	}
}

function t1.Applied(p1) -- line: 24
	-- upvalues: RunService (copy), Debris (copy), Actors (copy), t1 (copy), Util (copy), Statuses (copy)
	if RunService:IsServer() then
		if p1.BellParticles then
			for _, v in pairs(p1.BellParticles) do
				v.Enabled = false
				Debris:AddItem(v, 1.75)
			end

			p1.BellParticles = nil
		end

		p1.BellParticles = {}

		local PrimaryPart = p1.Character.PrimaryPart

		if PrimaryPart and p1.Level == 3 then
			local clone = script.ParticleHolder.Level3.Glow:Clone()

			clone.Parent = PrimaryPart
			table.insert(p1.BellParticles, clone)
		end

		local v13 = script.ParticleHolder:FindFirstChild(`Level{ p1.Level }`)

		for _, child in pairs(p1.Character:GetChildren()) do
			if child:IsA("BasePart") and v13 then
				for _, child2 in (v13:GetChildren()) do
					if not child2:GetAttribute("RootPart") then
						local clone = child2:Clone()

						clone.Parent = child
						table.insert(p1.BellParticles, clone)
					end
				end
			end
		end

		local Applier = p1.Data.Applier
		local v20 = Applier and Actors.CurrentActors[Applier]

		if v20 and v20.ActorName == "JaneDoe" then
			if v20.Behavior and v20.Behavior.sv_ToggleCrystalEnabled then
				v20.Behavior:sv_ToggleCrystalEnabled(v20, "AntiStack", false)
			else
				warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
			end
		end

		p1.Appliers = p1.Appliers or {}
		table.insert(p1.Appliers, Applier)

		if t1.Data.MaxLevel == p1.Level then
			for _, child in (workspace.Players.Killers:GetChildren()) do
				if child == p1.Character or not Util:IsAlive(child) then
					continue
				end

				local v23 = Statuses:PlayerHasStatus(child, "Resonance")

				if not v23 or v23.Level ~= t1.Data.MaxLevel then
					return
				end
			end

			if true then
				for _, v in pairs(Actors.CurrentActors) do
					if v.ActorName == "JaneDoe" then
						if v.Behavior and v.Behavior.sv_ToggleCrystalEnabled then
							v.Behavior:sv_ToggleCrystalEnabled(v, "GlobalCrystalDisable", false)
						else
							warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
						end
					end
				end
			end
		end
	end
end
function t1.Removed(p2) -- line: 109
	-- upvalues: RunService (copy), Actors (copy)
	if RunService:IsServer() then
		for _, v in ipairs(p2.Appliers) do
			local v29 = v and Actors.CurrentActors[v]

			if v29 and v29.ActorName == "JaneDoe" then
				if v29.Behavior and v29.Behavior.sv_ToggleCrystalEnabled then
					v29.Behavior:sv_ToggleCrystalEnabled(v29, "AntiStack", true)
				else
					warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
				end
			end
		end

		for _, v in pairs(Actors.CurrentActors) do
			if v.ActorName == "JaneDoe" then
				if v.Behavior and v.Behavior.sv_ToggleCrystalEnabled then
					v.Behavior:sv_ToggleCrystalEnabled(v, "GlobalCrystalDisable", true)
				else
					warn("StatusEffects/Resonance: Could not find toggle function for Crystal!")
				end
			end
		end
	end

	if p2.BellParticles then
		for _, v in pairs(p2.BellParticles) do
			v.Enabled = false
			game.Debris:AddItem(v, 1.75)
		end

		p2.BellParticles = nil
	end
end

return t1

