local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

game:GetService("CollectionService")

local TweenService = game:GetService("TweenService")
local Util = require(ReplicatedStorage.Modules.Util)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Network = require(ReplicatedStorage.Modules.Network)
local Actors = require(ReplicatedStorage.Modules.Actors)
local v8 = RunService:IsServer()
local v9 = RunService:IsClient()
local t1 = {
	Order = 5,
	AbilityName = nil,
	RequestTitle = "Request Healing",
	NotificationTitle = "PLAYERNAME is bleeding and wants help!"
}
local t2 = {
	SoundId = "rbxassetid://7740696902"
}
local t3 = {
	SoundId = "rbxassetid://1489909826",
	Looped = true
}
local _ = {
	Healer = "rbxassetid://77885332459085",
	Victim = "rbxassetid://104000070312797"
}

local function updateBar(p1, p2, p3) -- line: 31
	-- upvalues: TweenService (copy)
	local v19 = math.clamp(p2, 0, p3) / p3
	local v20 = if v19 ~= 0 then 1 / v19 else 0

	TweenService:Create(p1.Clipping, TweenInfo.new(0.15), {
		Size = UDim2.fromScale(v19, 1)
	}):Play()
	TweenService:Create(p1.Clipping.Top, TweenInfo.new(0.15), {
		Size = UDim2.fromScale(v20, 1)
	}):Play()
end
local function hasTruthy(t4: {[any]: any}) -- line: 42
	if not t4 then
		return false
	end

	for _, v in pairs(t4) do
		if v then
			return true
		end
	end

	return false
end

return {
	Data = {
		Duration = 1e999,
		MaxLevel = 3,
		Description = "Slowly makes health unhealable.\nEffect can only be reversed by teammates.\nStacks will increase rate of effect."
	},
	Applied = function(p4) -- line: 62
		-- upvalues: Actors (copy), v8 (copy), ReplicatedStorage (copy), Util (copy), Network (copy), Sounds (copy), t3 (copy), RunService (copy), t1 (copy), v9 (copy)
		local Player = p4.Player
		local v26 = if not p4.Player:IsA("Model") then Player and Player.Character else p4.Player
		local v27 = if not p4.Player:IsA("Player") then nil else Actors.CurrentActors[Player]

		p4.ConnectionName = `{ not Player and "Unknown" or Player.Name }HemmorhageRequest`

		if v8 then
			if p4.Activated2 then
				v26:SetAttribute("HemmorhageProgress", 0)

				return
			end

			local Statuses = require(ReplicatedStorage.Modules.Statuses)
			local _ = p4.Data.Killer

			v26:SetAttribute("HemmorhageDecay", nil)
			v26:SetAttribute("HemmorhageProgress", 0)

			if v26.PrimaryPart and v26.PrimaryPart:FindFirstChild("HemmorhagePrompt") then
				return
			end

			p4.Particles = {}

			local v30 = v26:FindFirstChild("Torso") or v26.PrimaryPart

			for _, child in pairs(script.Particles:GetChildren()) do
				local clone = child:Clone()

				clone.Enabled = true
				clone.Parent = v30
				table.insert(p4.Particles, clone)
			end

			local t5 = {}

			p4.Healed = false
			p4.Healing = false

			local function attemptHeal(p5) -- line: 97
				-- upvalues: Player (copy), p4 (copy), Statuses (copy), v26 (copy), Util (copy), t5 (ref), Network (copy), Sounds (copy), t3 (copy), RunService (copy), Actors (copy)
				if not Player or not Player:IsA("Player") then
					p4.Healed = true
					Statuses:RemoveStatus(v26, "Hemmorhage")

					return "this person wasn't a player so we've just gone ahead and removed it automatically ok yeah"
				end

				if not p4 or p4.Healed or p4.Healing then
					return "Error"
				end

				if p5 == Player then
					return "You can't heal yourself."
				end

				if not Util:IsAlive(p5.Character) or p5.Character:HasTag("Ghost") or (p5.Character.Parent ~= workspace.Players.Survivors and p5.Character.Parent ~= workspace.Players.Killers) then
					return "You're dead bruh"
				end

				if os.clock() - (t5[p5] or 0) > 15 then
					return "They haven't asked you yet."
				end

				if p4.Healed then
					return "They are fully healed already."
				end

				if p4.Healing then
					return "They are already being healed."
				end

				local v68 = v26
				local Humanoid = v68:FindFirstChild("Humanoid")
				local Actor = Util:GetActor(v68)
				local v71 = Player
				local Character = p5.Character
				local Humanoid2 = Character:FindFirstChild("Humanoid")
				local Actor2 = Util:GetActor(Character)
				local player = game.Players:GetPlayerFromCharacter(Character)

				local function getDistance() -- line: 138
					-- upvalues: Actor (copy), Actor2 (copy)
					if not Actor or (not Actor2 or not Actor.GetPivot or not Actor2.GetPivot) then
						return 999
					end

					return (Actor2:GetPivot().Position - Actor:GetPivot().Position).Magnitude
				end

				if not Humanoid or not Humanoid2 then
					return "This guy is dead."
				end

				if not Actor or not Actor2 then
					return "This person doesn't know what he's doing."
				end

				if ((if not not Actor and (not not Actor2 and (not not Actor.GetPivot and Actor2.GetPivot)) then (Actor2:GetPivot().Position - Actor:GetPivot().Position).Magnitude else 999)) > 9 then
					return "Get closer."
				end

				if not Actor.AbilitiesDisabled then
					local DisabledAbilities = Actor.DisabledAbilities
					local g86 = nil
					local v83 = nil
					local g91 = nil
					local v88 = nil
					local g96 = nil
					local v93 = nil
					local v78, g81

					if not DisabledAbilities then
						v78 = false
					else
						g81 = nil
						v78 = nil

						for _, v in pairs(DisabledAbilities) do
							if v then
								v78 = true
								g81 = true
							end

							if g81 then
								break
							end
						end

						if not g81 then
							v78 = false
						end
					end

					g81 = false

					if not v78 then
						local AbilityDisablers = Actor.AbilityDisablers

						if not AbilityDisablers then
							v83 = false
						else
							for _, v in pairs(AbilityDisablers) do
								if v then
									v83 = true
									g86 = true
								end

								if g86 then
									break
								end
							end

							if not g86 then
								v83 = false
							end
						end

						g86 = false

						if not v83 and not v68.PrimaryPart.Anchored then
							if not Actor2.AbilitiesDisabled then
								local DisabledAbilities2 = Actor2.DisabledAbilities

								if not DisabledAbilities2 then
									v88 = false
								else
									for _, v in pairs(DisabledAbilities2) do
										if v then
											v88 = true
											g91 = true
										end

										if g91 then
											break
										end
									end

									if not g91 then
										v88 = false
									end
								end

								g91 = false

								if not v88 then
									local AbilityDisablers2 = Actor2.AbilityDisablers

									if not AbilityDisablers2 then
										v93 = false
									else
										for _, v in pairs(AbilityDisablers2) do
											if v then
												v93 = true
												g96 = true
											end

											if g96 then
												break
											end
										end

										if not g96 then
											v93 = false
										end
									end

									g96 = false

									if not v93 and not Character.PrimaryPart.Anchored then
										local v97 = CFrame.new(0, 0, -3) * CFrame.Angles(0, 3.141592653589793, 0)
										local Pivot = Actor2:GetPivot()
										local Pivot2 = Actor:GetPivot()
										local cFrame = CFrame.new(Pivot.Position, (Vector3.new(Pivot2.Position.X, Pivot.Y, Pivot2.Position.Z)))

										if cFrame ~= cFrame then
											return "Something went wrong."
										end

										local raycastParams = RaycastParams.new()

										raycastParams.CollisionGroup = "Survivors"
										raycastParams.RespectCanCollide = true
										raycastParams.FilterType = Enum.RaycastFilterType.Exclude
										raycastParams.FilterDescendantsInstances = { workspace.Players }

										if workspace:Spherecast(Pivot.Position, 2, (cFrame * v97).Position - Pivot.Position, raycastParams) then
											return "There is something in the way."
										end

										if not workspace:Raycast((cFrame * v97).Position, Vector3.new(0, -5, 0), raycastParams) then
											return "They will fall. Move to flat ground."
										end

										Network:FireAllClientConnection("ShowHemmorhagePrompt", "REMOTE_EVENT", false, v26, p4.ConnectionName)
										task.spawn(function() -- line: 194
											-- upvalues: Util (copy), v68 (copy), Character (copy), Actor (copy), cFrame (copy), v97 (copy), Actor2 (copy), t5 (ref), p4 (copy), v26 (copy), v71 (copy), Sounds (copy), t3 (copy), Humanoid (copy), Humanoid2 (copy), Network (copy), player (copy), RunService (copy), Actors (copy), Statuses (copy), Player (copy)
											Util:ToggleAnchored(v68, "Hemmorhage", true)
											Util:ToggleAnchored(Character, "Hemmorhage", true)
											Util:GiveStackableAttribute(v68, "NoItems", "Hemmorhage")
											Util:GiveStackableAttribute(Character, "NoItems", "Hemmorhage")
											Actor:PivotTo(cFrame * v97)
											Actor2:PivotTo(cFrame)
											Actor:DisableAbilities("HealedHemmorhage", true)
											Actor2:DisableAbilities("HealingHemmorhage", true)
											t5 = {}
											p4.HealingConnections = {}
											p4.Healing = true

											local u132 = true
											local _ = os.clock
											local HemmorhageProgress = v26:GetAttribute("HemmorhageProgress")
											local n1 = 0
											local v136 = `{ v71.Name }HemmorhageCancel`
											local v137 = Sounds:Play(t3, {
												Parent = v68.PrimaryPart
											})
											local Health = Humanoid.Health

											p4.HealingConnections.HealthChangedVictim = Humanoid.HealthChanged:Connect(function(n2: number) -- line: 220
												-- upvalues: Health (ref), u132 (ref)
												if n2 < Health then
													u132 = false
												end

												Health = n2
											end)

											local Health2 = Humanoid2.Health

											p4.HealingConnections.HealthChangedVictim = Humanoid2.HealthChanged:Connect(function(n3: number) -- line: 228
												-- upvalues: Health2 (ref), u132 (ref)
												if n3 < Health2 then
													u132 = false
												end

												Health2 = n3
											end)
											Network:SetConnection(v136, "REMOTE_EVENT", function(p6) -- line: 235
												-- upvalues: v71 (copy), player (copy), u132 (ref)
												if p6 == v71 or p6 == player then
													u132 = false
												end
											end)
											Network:FireClientConnection(v71, "HemmorhageHealStart", "REMOTE_EVENT", v71, player)
											Network:FireClientConnection(player, "HemmorhageHealStart", "REMOTE_EVENT", v71, player)

											local g140 = nil

											repeat
												if not u132 or not Util:IsAlive(v68) or not Util:IsAlive(Character) or not (((if not not Actor and (not not Actor2 and (not not Actor.GetPivot and Actor2.GetPivot)) then (Actor2:GetPivot().Position - Actor:GetPivot().Position).Magnitude else 999)) < 6) or p4.Healed then
													g140 = true
												end

												if g140 then
													break
												end

												local v141 = n1 * 100 / 8
												local HemmorhageProgress2 = v26:GetAttribute("HemmorhageProgress")

												v26:SetAttribute("HemmorhageProgress", HemmorhageProgress2 + v141)
												n1 = RunService.PostSimulation:Wait()
												HemmorhageProgress = (not p4 or not v26) and 1e999 or v26:GetAttribute("HemmorhageProgress")

												if p4.Healed then
													g140 = true
												end

												if g140 then
													break
												end
											until HemmorhageProgress >= 100

											if not g140 then
												if not g140 then
													Actors:IncrementActorStats(player, {
														Action = "Healed a Hemmorhaged Survivor",
														Money = 10,
														EXP = 30
													})
												end
											end

											g140 = false

											if Actor then
												Actor:DisableAbilities("HealedHemmorhage", false)
											end

											if Actor2 then
												Actor2:DisableAbilities("HealingHemmorhage", false)
											end

											Network:RemoveConnection(v136, "REMOTE_EVENT")

											if v71 then
												Network:FireClientConnection(v71, "HemmorhageHealStop", "REMOTE_EVENT", v71, player)
											end

											if player then
												Network:FireClientConnection(player, "HemmorhageHealStop", "REMOTE_EVENT", v71, player)
											end

											if v137 then
												v137:Destroy()
											end

											Util:RemoveStackableAttribute(v68, "Airborne", "HemmorHeal")
											Util:RemoveStackableAttribute(Character, "Airborne", "HemmorHeal")
											Util:RemoveStackableAttribute(v68, "NoItems", "Hemmorhage")
											Util:RemoveStackableAttribute(Character, "NoItems", "Hemmorhage")
											Util:ToggleAnchored(v68, "Hemmorhage", false)
											Util:ToggleAnchored(Character, "Hemmorhage", false)

											for _, v in pairs(p4.HealingConnections) do
												v:Disconnect()
											end

											p4.HealingConnections = nil
											p4.Healing = false

											if not p4.Healed and HemmorhageProgress >= 100 then
												p4.Healed = true
												Statuses:RemoveStatus(Player, "Hemmorhage")
												Actors:CreateChatInteraction(v71, "Thanks/HemmorhageAsk", Actor2)
											end
										end)

										return nil
									end
								end
							end

							return "You seem occupied with something."
						end
					end
				end

				return "They seem occupied with something."
			end

			Network:SetConnection(p4.ConnectionName, "REMOTE_EVENT", function(p7) -- line: 314
				-- upvalues: attemptHeal (copy), Network (copy)
				local v103 = attemptHeal(p7)

				if v103 then
					Network:FireClientConnection(p7, "HemmorhageDisplayWarning", "REMOTE_EVENT", v103)
				end
			end)

			if v27 then
				v27.Config.Requesting = v27.Config.Requesting or {}
				v27.Config.Requesting.HemmorhageAsk = Util:CopyTable(t1)

				function v27.Config.Requesting.HemmorhageAsk.Callback(p8, p9) -- line: 326
					-- upvalues: p4 (copy), t5 (ref), Network (copy), v26 (copy)
					game.Players:GetPlayerFromCharacter(p8)

					local player = game.Players:GetPlayerFromCharacter(p9)

					if p4.Healing then
						return
					end

					t5[player] = os.clock()
					Network:FireClientConnection(player, "ShowHemmorhagePrompt", "REMOTE_EVENT", true, v26, p4.ConnectionName)
				end
			end

			for _, player in ipairs(game.Players:GetPlayers()) do
				if player ~= Player then
					Network:FireClientConnection(player, "ReplicateHemmorhageRequest", "REMOTE_EVENT", Player, true)
				end
			end
		elseif v9 and v27 and not p4.Activated2 then
			local SurvivorRequests = require(ReplicatedStorage.Systems.Character.Game.SurvivorRequests)

			if v27 then
				v27.Cache = v27.Cache or {}

				if not v27.Cache.HemmorhageTutorialNode then
					local v39 = Player:GetAttribute("Device") ~= "Mobile" and "clicking" or "tapping"

					Util:CreateWarning("HemmorhageWarn", `You are Hemmorhaged! Use a Medkit or request another Survivor to remove it by { v39 } on them!`)
				end

				v27.Cache.HemmorhageTutorialNode = true
			end

			v27.Config.Requesting = v27.Config.Requesting or {}
			v27.Config.Requesting.HemmorhageAsk = Util:CopyTable(t1)
			SurvivorRequests:UpdateAll()
		end

		p4.Activated2 = true
	end,
	Removed = function(p10) -- line: 372
		-- upvalues: Actors (copy), v8 (copy), Util (copy), Sounds (copy), t2 (copy), Network (copy), v9 (copy), ReplicatedStorage (copy)
		local Player = p10.Player
		local v42 = if not p10.Player:IsA("Model") then Player and Player.Character else p10.Player
		local v43 = if not p10.Player:IsA("Player") then nil else Actors.CurrentActors[Player]

		if v8 then
			require(game.ReplicatedStorage.Modules.Statuses)

			local v44 = v42 and v42:FindFirstChild("Humanoid")

			p10.Healed = true

			if p10.Particles then
				for _, v in ipairs(p10.Particles) do
					v:Destroy()
				end
			end

			if Util:IsAlive(v42) then
				Sounds:Play(t2, {
					Parent = v42.PrimaryPart
				})
			end

			if v42 and v44 then
				local n4 = 0

				task.spawn(function() -- line: 398
					-- upvalues: v42 (copy), Util (copy), n4 (ref), v44 (copy)
					v42:SetAttribute("HemmorhageDecay", true)

					while Util:IsAlive(v42) and v42:GetAttribute("HemmorhageDecay") do
						while n4 >= 0.4 do
							local v107 = v44:GetAttribute("HardDamage") or 0

							v44:SetAttribute("HardDamage", (math.max(0, v107 - 1)))
							n4 -= 0.4
						end

						if v44:GetAttribute("HardDamage") and v44:GetAttribute("HardDamage") <= 0 then
							v44:SetAttribute("HardDamage", 0)

							break
						end

						n4 += task.wait()
					end

					if v42 then
						v42:SetAttribute("HemmorhageDecay", nil)
					end
				end)
				v42:SetAttribute("HemmorhageProgress", nil)
			end

			Network:RemoveConnection(p10.ConnectionName, "REMOTE_EVENT")

			if v43 and v43.Config then
				v43.Config.Requesting = v43.Config.Requesting or {}
				v43.Config.Requesting.HemmorhageAsk = nil
			end

			for _, player in ipairs(game.Players:GetPlayers()) do
				if player ~= Player then
					Network:FireClientConnection(player, "ReplicateHemmorhageRequest", "REMOTE_EVENT", Player, false)
				end
			end

			return
		end

		if v9 then
			local SurvivorRequests = require(ReplicatedStorage.Systems.Character.Game.SurvivorRequests)

			if v43 then
				v43.Config.Requesting = v43.Config.Requesting or {}
				v43.Config.Requesting.HemmorhageAsk = nil
				SurvivorRequests:UpdateAll()
			end
		end
	end,
	Heartbeat = function(p11, p12) -- line: 448
		-- upvalues: v8 (copy), Util (copy)
		local Player = p11.Player
		local v54 = if not p11.Player:IsA("Model") then Player and Player.Character else p11.Player

		if v8 then
			if not p11.BloodCounter then
				p11.BloodCounter = 0
			end

			if not p11.OrbCounter then
				p11.OrbCounter = 0
			end

			p11.BloodCounter = p11.BloodCounter + p12

			local Humanoid = v54:FindFirstChild("Humanoid")

			if not Util:IsAlive(v54) then
				p11.Healed = true
				require(game.ReplicatedStorage.Modules.Statuses):RemoveStatus(v54, "Hemmorhage")

				return
			end

			local Killer = p11.Data.Killer

			if not Killer then
				return
			end

			local PrimaryPart = v54.PrimaryPart
			local v58 = Killer and (Killer.Rig and Killer.PrimaryPart)
			local Magnitude = vector.create(PrimaryPart.AssemblyLinearVelocity.X, 0, PrimaryPart.AssemblyLinearVelocity.Z).Magnitude

			if not v58 or not (PrimaryPart.Position - v58.Position).Magnitude then
			end

			local v60 = Killer and (Killer.Chases and Killer.Chases[v54])
			local v61 = Magnitude > (v54:GetAttribute("BaseSpeed") or 16) + 2
			local v62 = if not v60 then not v61 and 1 or 1.25 else 0.5

			p11.OrbCounter = p11.OrbCounter + p12 * v62

			if p11.BloodCounter >= 0.8 / (0.5 + p11.Data.Level / 2) then
				local v63 = Humanoid:GetAttribute("HardDamage") or 0

				if v63 + 1 >= Humanoid.MaxHealth - 1 then
					Humanoid:SetAttribute("HardDamage", Humanoid.MaxHealth - 1)
				else
					Humanoid:SetAttribute("HardDamage", v63 + 1)
				end

				p11.BloodCounter = 0
			end

			if p11.OrbCounter >= 8 / (0.33 + p11.Data.Level / 3) and Killer and Killer.Rig and Killer.Rig.PrimaryPart then
				if Killer and Killer.Behavior and Killer.Behavior.SpawnBloodOrb then
					Killer.Behavior.SpawnBloodOrb(Killer, PrimaryPart.Position, v54)
				end

				p11.OrbCounter = 0
			end
		end
	end,
	Init = function(_) -- line: 512
		-- upvalues: v8 (copy), v9 (copy), Network (copy), Util (copy), RunService (copy), updateBar (copy), Actors (copy), t1 (copy)
		if v8 then
			return
		end

		if v9 then
			local LocalPlayer = game.Players.LocalPlayer
			local t6 = {}

			Network:SetConnection("HemmorhageHealStart", "REMOTE_EVENT", function(p14, _) -- line: 519
				-- upvalues: LocalPlayer (copy), Util (copy), RunService (copy), updateBar (copy), Network (copy), t6 (copy)
				local ControlModule = require(game.Players.LocalPlayer.PlayerScripts.PlayerModule.ControlModule)
				local v111 = p14 ~= LocalPlayer and "rbxassetid://77885332459085" or "rbxassetid://104000070312797"
				local v112 = Util:LoadAnimationFromID(LocalPlayer.Character, v111, false)
				local t7 = {}
				local elapsed = os.clock()
				local u115 = false
				local clone = game.ReplicatedStorage.Assets.UI.ProgressBar:Clone()

				clone.Title.Text = "Healing"
				clone.Parent = LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI")

				local function getAttribute() -- line: 531
					-- upvalues: p14 (copy)
					return p14 and (not not p14.Character and p14.Character:GetAttribute("HemmorhageProgress")) or 0
				end

				v112:Play()
				table.insert(t7, RunService.PreRender:Connect(function(_) -- line: 537
					-- upvalues: clone (copy), updateBar (copy), p14 (copy), elapsed (copy), u115 (ref), ControlModule (copy), Network (copy)
					if not clone or not clone:FindFirstChild("Bar") then
						return
					end

					updateBar(clone.Bar, p14 and (not not p14.Character and p14.Character:GetAttribute("HemmorhageProgress")) or 0, 100)

					if os.clock() - elapsed > 0.4 and not u115 and workspace.CurrentCamera.CFrame:VectorToWorldSpace(ControlModule:GetMoveVector()) ~= Vector3.new(0, 0, 0) then
						u115 = true
						Network:FireServerConnection(`{ p14.Name }HemmorhageCancel`, "REMOTE_EVENT")
					end
				end))
				t6[p14.Character] = {
					Animation = v112,
					Connections = t7,
					UI = clone
				}
			end)
			Network:SetConnection("HemmorhageHealStop", "REMOTE_EVENT", function(p17, _) -- line: 558
				-- upvalues: t6 (copy)
				local v120 = t6[p17.Character]

				if v120 then
					v120.Animation:Stop()

					if v120.UI then
						v120.UI:Destroy()
					end

					for _, v in pairs(v120.Connections) do
						v:Disconnect()
					end
				end
			end)
			Network:SetConnection("ReplicateHemmorhageRequest", "REMOTE_EVENT", function(p19, b1: boolean) -- line: 573
				-- upvalues: Actors (copy), Util (copy), t1 (copy)
				local v125 = Actors.CurrentActors[p19]

				if not v125 then
					return
				end

				if b1 then
					v125.Config.Requesting = v125.Config.Requesting or {}
					v125.Config.Requesting.HemmorhageAsk = Util:CopyTable(t1)

					return
				end

				if v125.Config.Requesting then
					v125.Config.Requesting.HemmorhageAsk = nil
				end
			end)
			Network:SetConnection("ShowHemmorhagePrompt", "REMOTE_EVENT", function(p20, p21, s1: string) -- line: 584
				-- upvalues: Util (copy), Network (copy)
				if not Util:IsAlive(p21) then
					return
				end

				local HemmorhagePrompt = p21.PrimaryPart:FindFirstChild("HemmorhagePrompt")

				if HemmorhagePrompt then
					HemmorhagePrompt:Destroy()
				end

				if p20 then
					local clone = script.Prompt:Clone()

					clone.Parent = p21.PrimaryPart
					clone.Name = "HemmorhagePrompt"
					game.Debris:AddItem(clone, 13)
					clone.Triggered:Connect(function() -- line: 599
						-- upvalues: Network (copy), s1 (copy)
						Network:FireServerConnection(s1, "REMOTE_EVENT")
					end)
				end
			end)
			Network:SetConnection("HemmorhageDisplayWarning", "REMOTE_EVENT", function(p22) -- line: 604
				-- upvalues: Util (copy)
				Util:CreateWarning("HemmorhageWarning", p22)
			end)
		end
	end
}

