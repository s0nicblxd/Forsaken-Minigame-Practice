local tweenInfo = TweenInfo.new(1)
local t1 = {
	Data = {
		Duration = 10,
		MaxLevel = 3,
		Stackable = false,
		Description = "Applies a pink tint to your screen with high contrast & disorients your screen if inflicted with Subspaced II or greater.\nEvery level of this status intensifies the effect, capping at Subspaced III.\nAlso makes you unable to hear chase & terror radius themes."
	}
}
local t2 = {
	[1] = {
		Default = {
			Brightness = 0.275,
			Contrast = 1,
			Saturation = -0.25
		},
		Epilepsy = {
			Brightness = 0.25,
			Contrast = 1,
			Saturation = -0.25
		}
	},
	[2] = {
		Default = {
			Brightness = 0.55,
			Contrast = 0.8,
			Saturation = -0.5
		},
		Epilepsy = {
			Brightness = 0.15,
			Contrast = 0.9,
			Saturation = -0.5
		}
	},
	[3] = {
		Default = {
			Brightness = 0.825,
			Contrast = 0.6,
			Saturation = -0.75
		},
		Epilepsy = {
			Brightness = 0.05,
			Contrast = 0.8,
			Saturation = -0.75
		}
	}
}

local function toggleChaseThemes(p1) -- line: 52
	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", not p1)
		end
	end
end

function t1.Applied(p2) -- line: 62
	-- upvalues: t2 (copy), tweenInfo (copy)
	if game["Run Service"]:IsClient() and (not p2.Blur or not p2.ColorCorrection) then
		if not p2.Blur or not p2.ColorCorrection then
			for _, child in pairs(game.Lighting:GetChildren()) do
				if child.ClassName:find("Effect") and not child:GetAttribute("originalVal") and not child.Name:find("SubspaceVFX") then
					child:SetAttribute("originalVal", child.Enabled)
					child.Enabled = false
				end
			end

			p2.Blur = Instance.new("BlurEffect")
			p2.Blur.Name = "SubspaceVFXBlur"
			p2.Blur.Size = 0
			p2.Blur.Parent = game.Lighting
			p2.ColorCorrection = Instance.new("ColorCorrectionEffect")
			p2.ColorCorrection.Name = "SubspaceVFXColorCorrection"
			p2.ColorCorrection:SetAttribute("IgnoredByInjuredSaturation", true)
			p2.ColorCorrection.Parent = game.Lighting
		end

		local SettingValue = require(game.ReplicatedStorage.Modules.Util):GetSettingValue("EpilepsyMode")
		local v11 = not SettingValue and "Default" or "Epilepsy"
		local v12 = t2[p2.Level] or t2[3]
		local v13 = v12[v11] or v12.Default

		p2.__highlights = {}
		p2.__connections = {}
		table.insert(p2.__connections, workspace.DescendantAdded:Connect(function(descendant) -- line: 91
			-- upvalues: p2 (copy)
			if descendant:IsA("Highlight") then
				p2.__highlights[descendant] = {
					Fill = descendant.FillTransparency,
					Outline = descendant.OutlineTransparency
				}
				descendant.FillTransparency = 1
				descendant.OutlineTransparency = 1
			end
		end))

		for _, descendant in (workspace:GetDescendants()) do
			if descendant:IsA("Highlight") then
				p2.__highlights[descendant] = {
					Fill = descendant.FillTransparency,
					Outline = descendant.OutlineTransparency
				}
				game.TweenService:Create(descendant, tweenInfo, {
					FillTransparency = 1,
					OutlineTransparency = 1
				}):Play()
			end
		end

		game.TweenService:Create(p2.Blur, TweenInfo.new(0.5), {
			Size = SettingValue and 2.5 * p2.Level or 4 * p2.Level
		}):Play()
		game.TweenService:Create(p2.ColorCorrection, TweenInfo.new(0.25), {
			Brightness = v13.Brightness,
			Contrast = v13.Contrast,
			Saturation = v13.Saturation,
			TintColor = Color3.new(1, 0.6, 1)
		}):Play()

		if p2.Level > 1 then
			local u16 = math.clamp(p2.Level * 80, 85, not SettingValue and 500 or 250)
			local Unit = Vector3.new(math.random(-40, 40), math.random(-20, 20), math.random(-0, 0)).Unit

			task.spawn(function() -- line: 119
				-- upvalues: p2 (copy), Unit (copy), u16 (ref)
				local n1 = 0.016

				while p2.Blur and p2.Blur.Parent do
					local CurrentCamera = workspace.CurrentCamera

					CurrentCamera.CFrame = CurrentCamera.CFrame * CFrame.Angles(math.rad(Unit.X * u16 * n1), math.rad(Unit.Y * u16 * n1), (math.rad(Unit.Z * u16 * n1)))
					u16 -= u16 * n1 * 1.25
					n1 = task.wait()
				end
			end)
		end
	end

	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", true)
		end
	end
end
function t1.Removed(p3) -- line: 133
	-- upvalues: tweenInfo (copy)
	if game["Run Service"]:IsServer() then
		return
	end

	for _, v in pairs({
		p3.Blur,
		p3.ColorCorrection
	}) do
		if v:IsA("BlurEffect") then
			game.TweenService:Create(v, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = 0
			}):Play()
		elseif v:IsA("ColorCorrectionEffect") then
			game.TweenService:Create(v, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Brightness = 0,
				Contrast = 0,
				Saturation = 0,
				TintColor = Color3.new(1, 1, 1)
			}):Play()
		end

		game.Debris:AddItem(v, 1)
	end

	for _, child in pairs(game.Lighting:GetChildren()) do
		if child:GetAttribute("originalVal") then
			child.Enabled = child:GetAttribute("originalVal")
			child:SetAttribute("originalVal", nil)
		end
	end

	for v24, v25 in p3.__highlights or {} do
		if v24 and v24.Parent then
			game.TweenService:Create(v24, tweenInfo, {
				FillTransparency = v25.Fill,
				OutlineTransparency = v25.Outline
			}):Play()
			p3.__highlights[v24] = nil
		end
	end

	for _, v27 in p3.__connections or {} do
		v27:Disconnect()
	end

	p3.Blur = nil
	p3.ColorCorrection = nil

	if game["Run Service"]:IsClient() then
		local Character = game.Players.LocalPlayer.Character

		if Character then
			Character:SetAttribute("MuteChaseThemes", false)
		end
	end
end

return t1

