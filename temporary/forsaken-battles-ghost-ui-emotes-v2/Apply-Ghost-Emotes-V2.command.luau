assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local function find(path)local object=game;for name in path:gmatch("[^/]+")do object=object and object:FindFirstChild(name)end;return object end
local edits={
{path=[==========[ReplicatedStorage/Systems/Character/Game/Emotes]==========],old=[==========[local GroupRankTranslations = require(game.ReplicatedStorage.Modules.Schematics.GroupRankTranslations)

game:GetService("MarketplaceService")

local t1 = {}
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Network = require(game.ReplicatedStorage.Modules.Network)
local ControlModule = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))

function t1.__createDeferedEmoteLoadTask(t2: {[any]: any}, s1: string, s2: string) -- line: 20
	-- upvalues: t1 (copy)
	t2:__stopDeferedEmoteLoadTasks()
	t1.__emoteDeferedTask = task.delay(0.175, function() -- line: 22
		-- upvalues: t1 (copy), s1 (copy), s2 (copy)
		t1:ToggleEmoteMenu()
		t1.CurrentEmoteIndex = {
			s1,
			s2
		}

		if s1 and s2 then
			if t1.EmoteIcon then
				t1.EmoteIcon:setLabel("Stop Emote")
			end

			require(game.ReplicatedStorage.Modules.Network):FireServerConnection("PlayEmote", "REMOTE_EVENT", s1, s2)
			t1.__emoteDeferedTask = nil
		end
	end)
end
function t1.__stopDeferedEmoteLoadTasks(_) -- line: 38
	-- upvalues: t1 (copy)
	if t1.__emoteDeferedTask ~= nil then
		task.cancel(t1.__emoteDeferedTask)
		t1.__emoteDeferedTask = nil
		t1.CurrentEmoteIndex = nil
	end
end
function t1.ToggleEmoteMenu(_) -- line: 47
	-- upvalues: t1 (copy)
	if t1.EmoteMenu and t1.EmoteMenu.FrameHolder:FindFirstChild("RadialMenu") then
		t1.EmoteMenu.CurrentlyVisible = not t1.EmoteMenu.CurrentlyVisible

		if t1.EmoteMenu.TogglingThread then
			task.cancel(t1.EmoteMenu.TogglingThread)
		end

		if t1.EmoteMenu.CurrentlyVisible then
			game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
				Size = UDim2.fromScale(0.5, 0.5)
			}):Play()
			game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
				Size = 12
			}):Play()
			t1.EmoteMenu.FrameHolder.Visible = true

			return
		end

		game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
			Size = UDim2.fromScale()
		}):Play()
		game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
			Size = 0
		}):Play()
		t1.EmoteMenu.TogglingThread = task.delay(0.15, function() -- line: 61
			-- upvalues: t1 (copy)
			t1.EmoteMenu.FrameHolder.Visible = false
		end)
	end
end
function t1.GetPlayerEmotes(_) -- line: 68
	-- upvalues: DataHandler (copy), GroupRankTranslations (copy)
	local Util = require(game.ReplicatedStorage.Modules.Util)
	local LocalPlayer = game.Players.LocalPlayer
	local v15 = DataHandler:Get()
	local parts = string.split(v15.Equipped.Emotes.Value, "|")
	local parts2 = string.split(v15.Equipped.ExtraEmotes.Value, "|")

	local function getLengthOfDict(p4) -- line: 76
		local n1 = 0

		for _, _ in pairs(p4) do
			n1 += 1
		end

		return n1
	end

	local t3 = {
		Animations = {},
		AnimationsExtra = {},
		Voicelines = {}
	}
	local ok, result = pcall(function() -- line: 91
		-- upvalues: LocalPlayer (copy)
		return LocalPlayer:GetRankInGroup(33548380)
	end)
	local v22 = ok and result or 0

	if not LocalPlayer.Character:GetAttribute("CustomRig") and (LocalPlayer.Character.Parent ~= workspace.Players.Killers or workspace:GetAttribute("ServerType") == "VIP" or v22 >= GroupRankTranslations.Tester) then
		local Emotes = game.ReplicatedStorage.Assets.Emotes

		for _, v in pairs(parts) do
			local v2 = Emotes:FindFirstChild(v)
			local v27 = v2 and Util:CopyTable(require(v2))

			if v27 and (v27.AssetID or v27.AssetIDs) then
				v27.RealAssetName = v2.Name
				table.insert(t3.Animations, v27)
			else
				table.insert(t3.Animations, "nil")
			end
		end

		if LocalPlayer:GetAttribute("ExtraEmotes") then
			for _, v in pairs(parts2) do
				local v3 = Emotes:FindFirstChild(v)
				local v31 = v3 and Util:CopyTable(require(v3))

				if v31 and (v31.AssetID or v31.AssetIDs) then
					v31.RealAssetName = v3.Name
					table.insert(t3.AnimationsExtra, v31)
				else
					table.insert(t3.AnimationsExtra, "nil")
				end
			end
		end
	end

	if LocalPlayer.Character.Parent ~= workspace.Players.Spectating then
		local timestamp = os.clock()
		local Actors = require(game.ReplicatedStorage.Modules.Actors)

		if not Actors.CurrentActors[LocalPlayer] then
			repeat
				task.wait()
			until Actors.CurrentActors[LocalPlayer] or os.clock() >= timestamp + 5
		end

		if Actors.CurrentActors[LocalPlayer] then
			local Emotes = Actors.CurrentActors[LocalPlayer].Config.Emotes

			if Emotes then
				for k, v in pairs(Emotes) do
					for k2, v4 in pairs(v) do
						if t3[k] then
							v4.RealAssetName = k2
							table.insert(t3[k], v4)
						else
							warn(debug.traceback(`emote type of { k } doesn't exist`))
						end
					end
				end
			end
		end
	end

	local Animations = t3.Animations
	local n2 = 0

	for _, _ in pairs(Animations) do
		n2 += 1
	end

	local v47

	if not (n2 > 0) then
		local AnimationsExtra = t3.AnimationsExtra
		local n3 = 0

		for _, _ in pairs(AnimationsExtra) do
			n3 += 1
		end

		if not (n3 > 0) then
			v47 = false

			local Voicelines = t3.Voicelines
			local n4 = 0

			for _, _ in pairs(Voicelines) do
				n4 += 1
			end

			if not (n4 > 0) then
				return v47
			end
		end
	end

	v47 = t3

	return v47
end
function t1.BuildMenu(p5) -- line: 150
	-- upvalues: t1 (copy), Sounds (copy)
	local RadialMenu = require(script.RadialMenu)
	local LocalPlayer = game.Players.LocalPlayer
	local v55 = LocalPlayer:GetAttribute("ExtraEmotes") == true
	local TemporaryUI = LocalPlayer.PlayerGui:WaitForChild("TemporaryUI", 15)

	if not TemporaryUI then
		return
	end

	local PlayerEmotes = t1:GetPlayerEmotes()

	if not PlayerEmotes then
		return
	end

	local EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")

	while EmoteMenuHolder do
		EmoteMenuHolder.Name = "byebye"
		EmoteMenuHolder:Destroy()
		EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")
	end

	local clone = script.EmoteMenuHolder:Clone()

	clone.Visible = false
	clone.Size = UDim2.fromScale(0, 0)
	clone.Parent = TemporaryUI

	local t4 = {}

	for _, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseEnter:Connect(function() -- line: 179
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hover")
			t4[v.Name] = true
		end)
		v.MouseLeave:Connect(function() -- line: 183
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hoverEnd")
			t4[v.Name] = nil
		end)
	end

	local function isOnButton() -- line: 190
		-- upvalues: clone (copy), t4 (copy)
		for _, v in pairs({
			clone.Last,
			clone.Next
		}) do
			if v == game.GuiService.SelectedObject then
				return true
			end
		end

		return t4.Last or t4.Next
	end

	local n5 = 0
	local t5 = {}
	local t6 = {
		Animations = 1,
		AnimationsExtra = 2,
		Voicelines = 3
	}
	local t7 = {
		AnimationsExtra = "Emotes 2",
		Animations = not v55 and "Emotes" or "Emotes 1"
	}
	local n6 = 1

	for k, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseButton1Click:Connect(function() -- line: 217
			-- upvalues: Sounds (copy), n6 (ref), k (copy), n5 (ref), t6 (copy), t5 (copy), clone (copy), t7 (copy)
			Sounds:Play("switch")
			n6 += k ~= 1 and 1 or -1

			local v92 = n6 % n5 + 1

			for k3, v5 in pairs(t6) do
				if t5[k3] then
					if v92 == v5 then
						clone.EmoteType.Text = t7[k3] or k3
						t5[k3].Frame.Visible = true
					else
						t5[k3].Frame.Visible = false
					end
				end
			end
		end)
	end

	for k, v in pairs(PlayerEmotes) do
		if not (#v <= 0) then
			local v73 = RadialMenu.new(#v, 0.5, 0)

			v73.Frame.Name = "RadialMenu"
			v73.Frame.Visible = false
			v73.Frame.Parent = clone
			v73.FrameHolder = clone
			t5[k] = v73
			v73:SetDialProps({
				ImageTransparency = 0,
				ImageColor3 = Color3.new(1, 1, 1)
			})

			for k4, v6 in pairs(v) do
				if v6.RenderImage then
					local clone2 = script.Templates.RenderHolder:Clone()

					clone2.Asset.Image = v6.RenderImage
					clone2.Parent = v73:GetAttachment(k4)
				elseif v6.DisplayName then
					local clone3 = script.Templates.TitleHolder:Clone()

					clone3.Text = v6.DisplayName
					clone3.Parent = v73:GetAttachment(k4)
				end
			end

			v73.Clicked:Connect(function(p6) -- line: 268
				-- upvalues: v73 (copy), clone (copy), t1 (copy), isOnButton (copy), Sounds (copy), v (copy), p5 (copy), k (copy)
				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and t1.EmoteMenu.CurrentlyVisible and not isOnButton()) then
					Sounds:Play("select")

					local v96 = v[p6].RealAssetName or v[p6].DisplayName

					p5:__createDeferedEmoteLoadTask(k, v96)
				end
			end)
			v73.Hover:Connect(function(p7, p8) -- line: 277
				-- upvalues: v (copy), v73 (copy), clone (copy), Sounds (copy)
				local _ = v[p7]
				local v100 = v[p8]

				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and v100) then
					Sounds:Play("hover")

					local v101 = not v100.RenderImage and (not not v100.DisplayName and v100.Description) or (v100.DisplayName or "")

					if v101 ~= "" then
						clone.EmoteDescription.Title.Text = v101

						if clone.EmoteDescription.ImageTransparency >= 0.5 then
							game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
								ImageTransparency = 0
							}):Play()
							game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
								TextTransparency = 0
							}):Play()

							return
						end
					elseif clone.EmoteDescription.ImageTransparency <= 0.5 then
						game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
							ImageTransparency = 1
						}):Play()
						game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
							TextTransparency = 1
						}):Play()

						return
					end
				else
					local v102 = if not v100 or v100.RenderImage then nil else v100.Description or v100.DisplayName

					clone.EmoteDescription.Title.Text = tostring(v102)
					clone.EmoteDescription.ImageTransparency = not v102 and 1 or 0
					clone.EmoteDescription.Title.TextTransparency = not v102 and 1 or 0
				end
			end)
			clone.AncestryChanged:Connect(function(_, parent) -- line: 304
				-- upvalues: v73 (copy)
				if not parent then
					v73:Destroy()
				end
			end)
		end
	end

	for i, v in ipairs({
		"Animations",
		"AnimationsExtra",
		"Voicelines"
	}) do
		if t5[v] then
			clone.EmoteType.Text = t7[v] or v
			t5[v].Frame.Visible = true
			n6 = i - 1

			break
		end
	end

	for _, _ in pairs(t5) do
		n5 += 1
	end

	if n5 <= 1 then
		clone.Last.Visible = false
		clone.Next.Visible = false
	end

	t1.EmoteMenu = {
		FrameHolder = clone,
		RadialDials = t5
	}
end
function t1.Start(p10) -- line: 340
	-- upvalues: t1 (copy), Network (copy), DataHandler (copy), ControlModule (copy)
	t1.__emoteDeferedTask = nil
	Network:SetConnection("SetEmoteProximityStateAsync", "UREMOTE_EVENT", function(p11, b1: boolean) -- line: 343
		if p11 and typeof(p11) == "Instance" then
			p11.Enabled = b1
		end
	end)
	Network:SetConnection("ReplicateEmoteData", "REMOTE_EVENT", function(b2: boolean, s3: string, t8: {[any]: any}) -- line: 349
		local s3_2 = game.ReplicatedStorage.Assets.Emotes:FindFirstChild(s3)
		local ok, result = pcall(function() -- line: 351
			-- upvalues: s3_2 (copy)
			return s3_2 and require(s3_2)
		end)

		if not ok or not result then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to get emote module: { s3 }`)

			return
		end

		if t8 then
			local Humanoid = t8.Character:FindFirstChildOfClass("Humanoid")
			local v114 = Humanoid and Humanoid:FindFirstChild("Animator")

			if v114 then
				for _, v116 in (v114:GetPlayingAnimationTracks()) do
					if v116.Animation.AnimationId == result.AssetID then
						t8.Emote = v116

						break
					end
				end
			end
		end

		local ok2, result2 = pcall(function() -- line: 373
			-- upvalues: result (copy), b2 (copy), t8 (copy)
			local v129 = result[not b2 and "Destroyed" or "Created"]

			if v129 then
				return v129(t8)
			end
		end)

		if not ok2 then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to call .{ not b2 and "Destroyed" or "Created" }() on emote module: { s3 } due to: { result2 }`)
		end
	end)

	if not t1.Blur then
		t1.Blur = Instance.new("BlurEffect")
		t1.Blur.Name = "EmoteBlur"
		t1.Blur.Size = 0
		t1.Blur.Parent = game.Lighting
	end

	game.TweenService:Create(t1.Blur, TweenInfo.new(0.3), {
		Size = 0
	}):Play()

	if t1.KeybindConnection then
		t1.KeybindConnection:Disconnect()
		t1.KeybindConnection = nil
	end

	local Device = require(game.ReplicatedStorage.Modules.Device)

	local function setupEmoteButton() -- line: 403
		-- upvalues: t1 (copy), Device (copy), p10 (copy)
		if t1.EmoteIcon then
			t1.EmoteIcon:Destroy()
		end

		if Device:GetPlayerDevice() == "Mobile" then
			t1.EmoteIcon = require(game.ReplicatedStorage.Modules.Icon).new()
			t1.EmoteIcon:setOrder(10)
			t1.EmoteIcon:oneClick(true)
			t1.EmoteIcon:setLabel("Emote")
			t1.EmoteIcon:bindEvent("deselected", function() -- line: 414
				-- upvalues: t1 (copy), p10 (copy)
				local Character = t1.Character
				local Humanoid = Character:FindFirstChild("Humanoid")

				p10:__stopDeferedEmoteLoadTasks()

				if Character:GetAttribute("UsingAnimations") and Humanoid then
					if t1.CurrentEmoteIndex then
						require(game.ReplicatedStorage.Modules.Network):FireServerConnection("StopEmote", "REMOTE_EVENT", t1.CurrentEmoteIndex[1], t1.CurrentEmoteIndex[2])
						t1.EmoteIcon:setLabel("Emote")
						t1.CurrentEmoteIndex = nil

						return
					end
				else
					t1:ToggleEmoteMenu()
				end
			end)
		end
	end

	t1.DeviceConnection = Device.Changed:Connect(setupEmoteButton)
	setupEmoteButton()
	t1:BuildMenu()

	if not t1.EmoteMenu then
		return
	end

	t1.KeybindConnection = game.UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 440
		-- upvalues: DataHandler (copy), t1 (copy)
		if workspace:GetAttribute("GamepadDisabled") then
			return
		end

		if gameProcessed then
			return
		end

		local _ = game.Players.LocalPlayer
		local Keybinds = DataHandler:Get().Settings.Keybinds
		local t9 = {
			Keybinds.Emote.Value,
			Keybinds["Emote~Console"].Value
		}

		if table.find(t9, input.KeyCode.Name) or table.find(t9, input.UserInputType.Name) then
            if t1.CurrentEmoteIndex and t1.CurrentEmoteIndex[1]then
                Network:FireServerConnection("StopEmote","REMOTE_EVENT",t1.CurrentEmoteIndex[1],t1.CurrentEmoteIndex[2])
            else t1:ToggleEmoteMenu()end
		end
	end)
	Network:SetConnection("EmoteAutoWalk", "REMOTE_EVENT", function(p12) -- line: 457
		-- upvalues: ControlModule (copy)
		if p12 then
			local Character = game.Players.LocalPlayer.Character
			local v126 = Character and Character:WaitForChild("Humanoid", 1)
			local v127 = Character and Character:FindFirstChild("HumanoidRootPart")
			local u128 = v127 and (v127.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit

			if v126 then
				game["Run Service"]:BindToRenderStep("EmoteAutoWalk", Enum.RenderPriority.Character.Value + 1, function(_) -- line: 469
					-- upvalues: v127 (copy), v126 (copy), ControlModule (copy), u128 (ref)
					if not v127 or (not v126 or v126:GetState() == Enum.HumanoidStateType.Dead) then
						game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
					end

					local v133 = workspace.CurrentCamera.CFrame:VectorToWorldSpace(ControlModule:GetMoveVector())

					if (v133 - u128).Magnitude > 0 and v133 ~= Vector3.new(0, 0, 0) then
						u128 = Vector3.new(v133.X, 0, v133.Z).Unit
					end

					v126:Move(u128)
				end)
			end

			return
		end

		game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
	end)
	t1.Character = game.Players.LocalPlayer.Character
	t1.EmoteMenu.CurrentlyVisible = false
end
function t1.Destroy(_) -- line: 497
	-- upvalues: t1 (copy)
	if t1.DeviceConnection then
		t1.DeviceConnection:Disconnect()
	end
end

return t1

]==========],new=[==========[local GroupRankTranslations = require(game.ReplicatedStorage.Modules.Schematics.GroupRankTranslations)

game:GetService("MarketplaceService")

local t1 = {}
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Network = require(game.ReplicatedStorage.Modules.Network)
local ControlModule = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts").PlayerModule:WaitForChild("ControlModule"))

function t1.__createDeferedEmoteLoadTask(t2: {[any]: any}, s1: string, s2: string) -- line: 20
	-- upvalues: t1 (copy)
	t2:__stopDeferedEmoteLoadTasks()
	t1.__emoteDeferedTask = task.delay(0.175, function() -- line: 22
		-- upvalues: t1 (copy), s1 (copy), s2 (copy)
		t1:ToggleEmoteMenu()
		t1.CurrentEmoteIndex = {
			s1,
			s2
		}

		if s1 and s2 then
			if t1.EmoteIcon then
				t1.EmoteIcon:setLabel("Stop Emote")
			end

			require(game.ReplicatedStorage.Modules.Network):FireServerConnection("PlayEmote", "REMOTE_EVENT", s1, s2)
			t1.__emoteDeferedTask = nil
		end
	end)
end
function t1.__stopDeferedEmoteLoadTasks(_) -- line: 38
	-- upvalues: t1 (copy)
	if t1.__emoteDeferedTask ~= nil then
		task.cancel(t1.__emoteDeferedTask)
		t1.__emoteDeferedTask = nil
		t1.CurrentEmoteIndex = nil
	end
end
function t1.ToggleEmoteMenu(_) -- line: 47
	-- upvalues: t1 (copy)
	if t1.EmoteMenu and t1.EmoteMenu.FrameHolder:FindFirstChild("RadialMenu") then
		t1.EmoteMenu.CurrentlyVisible = not t1.EmoteMenu.CurrentlyVisible

		if t1.EmoteMenu.TogglingThread then
			task.cancel(t1.EmoteMenu.TogglingThread)
		end

		if t1.EmoteMenu.CurrentlyVisible then
			game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
				Size = UDim2.fromScale(0.5, 0.5)
			}):Play()
			game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
				Size = 12
			}):Play()
			t1.EmoteMenu.FrameHolder.Visible = true

			return
		end

		game.TweenService:Create(t1.EmoteMenu.FrameHolder, TweenInfo.new(0.15), {
			Size = UDim2.fromScale()
		}):Play()
		game.TweenService:Create(t1.Blur, TweenInfo.new(0.15), {
			Size = 0
		}):Play()
		t1.EmoteMenu.TogglingThread = task.delay(0.15, function() -- line: 61
			-- upvalues: t1 (copy)
			t1.EmoteMenu.FrameHolder.Visible = false
		end)
	end
end
function t1.GetPlayerEmotes(_) -- line: 68
	-- upvalues: DataHandler (copy), GroupRankTranslations (copy)
	local Util = require(game.ReplicatedStorage.Modules.Util)
	local LocalPlayer = game.Players.LocalPlayer
	local v15 = DataHandler:Get()
	local parts = string.split(v15.Equipped.Emotes.Value, "|")
	local parts2 = string.split(v15.Equipped.ExtraEmotes.Value, "|")

	local function getLengthOfDict(p4) -- line: 76
		local n1 = 0

		for _, _ in pairs(p4) do
			n1 += 1
		end

		return n1
	end

	local t3 = {
		Animations = {},
		AnimationsExtra = {},
		Voicelines = {}
	}
	local ok, result = pcall(function() -- line: 91
		-- upvalues: LocalPlayer (copy)
		return LocalPlayer:GetRankInGroup(33548380)
	end)
	local v22 = ok and result or 0

	if (not LocalPlayer.Character:GetAttribute("CustomRig") or LocalPlayer.Character:HasTag("Ghost")) and (LocalPlayer.Character.Parent ~= workspace.Players.Killers or workspace:GetAttribute("ServerType") == "VIP" or v22 >= GroupRankTranslations.Tester) then
		local Emotes = game.ReplicatedStorage.Assets.Emotes

		for _, v in pairs(parts) do
			local v2 = Emotes:FindFirstChild(v)
			local v27 = v2 and Util:CopyTable(require(v2))

			if v27 and (v27.AssetID or v27.AssetIDs) then
				v27.RealAssetName = v2.Name
				table.insert(t3.Animations, v27)
			else
				table.insert(t3.Animations, "nil")
			end
		end

		if LocalPlayer:GetAttribute("ExtraEmotes") then
			for _, v in pairs(parts2) do
				local v3 = Emotes:FindFirstChild(v)
				local v31 = v3 and Util:CopyTable(require(v3))

				if v31 and (v31.AssetID or v31.AssetIDs) then
					v31.RealAssetName = v3.Name
					table.insert(t3.AnimationsExtra, v31)
				else
					table.insert(t3.AnimationsExtra, "nil")
				end
			end
		end
	end

	if LocalPlayer.Character.Parent ~= workspace.Players.Spectating and not LocalPlayer.Character:HasTag("Ghost") then
		local timestamp = os.clock()
		local Actors = require(game.ReplicatedStorage.Modules.Actors)

		if not Actors.CurrentActors[LocalPlayer] then
			repeat
				task.wait()
			until Actors.CurrentActors[LocalPlayer] or os.clock() >= timestamp + 5
		end

		if Actors.CurrentActors[LocalPlayer] then
			local Emotes = Actors.CurrentActors[LocalPlayer].Config.Emotes

			if Emotes then
				for k, v in pairs(Emotes) do
					for k2, v4 in pairs(v) do
						if t3[k] then
							v4.RealAssetName = k2
							table.insert(t3[k], v4)
						else
							warn(debug.traceback(`emote type of { k } doesn't exist`))
						end
					end
				end
			end
		end
	end

	local Animations = t3.Animations
	local n2 = 0

	for _, _ in pairs(Animations) do
		n2 += 1
	end

	local v47

	if not (n2 > 0) then
		local AnimationsExtra = t3.AnimationsExtra
		local n3 = 0

		for _, _ in pairs(AnimationsExtra) do
			n3 += 1
		end

		if not (n3 > 0) then
			v47 = false

			local Voicelines = t3.Voicelines
			local n4 = 0

			for _, _ in pairs(Voicelines) do
				n4 += 1
			end

			if not (n4 > 0) then
				return v47
			end
		end
	end

	v47 = t3

	return v47
end
function t1.BuildMenu(p5) -- line: 150
	-- upvalues: t1 (copy), Sounds (copy)
	local RadialMenu = require(script.RadialMenu)
	local LocalPlayer = game.Players.LocalPlayer
	local v55 = LocalPlayer:GetAttribute("ExtraEmotes") == true
	local TemporaryUI = LocalPlayer.PlayerGui:WaitForChild("TemporaryUI", 15)

	if not TemporaryUI then
		return
	end

	local PlayerEmotes = t1:GetPlayerEmotes()

	if not PlayerEmotes then
		return
	end

	local EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")

	while EmoteMenuHolder do
		EmoteMenuHolder.Name = "byebye"
		EmoteMenuHolder:Destroy()
		EmoteMenuHolder = TemporaryUI:FindFirstChild("EmoteMenuHolder")
	end

	local clone = script.EmoteMenuHolder:Clone()

	clone.Visible = false
	clone.Size = UDim2.fromScale(0, 0)
	clone.Parent = TemporaryUI

	local t4 = {}

	for _, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseEnter:Connect(function() -- line: 179
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hover")
			t4[v.Name] = true
		end)
		v.MouseLeave:Connect(function() -- line: 183
			-- upvalues: Sounds (copy), t4 (copy), v (copy)
			Sounds:Play("hoverEnd")
			t4[v.Name] = nil
		end)
	end

	local function isOnButton() -- line: 190
		-- upvalues: clone (copy), t4 (copy)
		for _, v in pairs({
			clone.Last,
			clone.Next
		}) do
			if v == game.GuiService.SelectedObject then
				return true
			end
		end

		return t4.Last or t4.Next
	end

	local n5 = 0
	local t5 = {}
	local t6 = {
		Animations = 1,
		AnimationsExtra = 2,
		Voicelines = 3
	}
	local t7 = {
		AnimationsExtra = "Emotes 2",
		Animations = not v55 and "Emotes" or "Emotes 1"
	}
	local n6 = 1

	for k, v in pairs({
		clone.Last,
		clone.Next
	}) do
		v.MouseButton1Click:Connect(function() -- line: 217
			-- upvalues: Sounds (copy), n6 (ref), k (copy), n5 (ref), t6 (copy), t5 (copy), clone (copy), t7 (copy)
			Sounds:Play("switch")
			n6 += k ~= 1 and 1 or -1

			local v92 = n6 % n5 + 1

			for k3, v5 in pairs(t6) do
				if t5[k3] then
					if v92 == v5 then
						clone.EmoteType.Text = t7[k3] or k3
						t5[k3].Frame.Visible = true
					else
						t5[k3].Frame.Visible = false
					end
				end
			end
		end)
	end

	for k, v in pairs(PlayerEmotes) do
		if not (#v <= 0) then
			local v73 = RadialMenu.new(#v, 0.5, 0)

			v73.Frame.Name = "RadialMenu"
			v73.Frame.Visible = false
			v73.Frame.Parent = clone
			v73.FrameHolder = clone
			t5[k] = v73
			v73:SetDialProps({
				ImageTransparency = 0,
				ImageColor3 = Color3.new(1, 1, 1)
			})

			for k4, v6 in pairs(v) do
				if v6.RenderImage then
					local clone2 = script.Templates.RenderHolder:Clone()

					clone2.Asset.Image = v6.RenderImage
					clone2.Parent = v73:GetAttachment(k4)
				elseif v6.DisplayName then
					local clone3 = script.Templates.TitleHolder:Clone()

					clone3.Text = v6.DisplayName
					clone3.Parent = v73:GetAttachment(k4)
				end
			end

			v73.Clicked:Connect(function(p6) -- line: 268
				-- upvalues: v73 (copy), clone (copy), t1 (copy), isOnButton (copy), Sounds (copy), v (copy), p5 (copy), k (copy)
				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and t1.EmoteMenu.CurrentlyVisible and not isOnButton()) then
					Sounds:Play("select")

					local v96 = v[p6].RealAssetName or v[p6].DisplayName

					p5:__createDeferedEmoteLoadTask(k, v96)
				end
			end)
			v73.Hover:Connect(function(p7, p8) -- line: 277
				-- upvalues: v (copy), v73 (copy), clone (copy), Sounds (copy)
				local _ = v[p7]
				local v100 = v[p8]

				if v73.Frame.Visible and (clone.Size.X.Scale >= 0.4 and v100) then
					Sounds:Play("hover")

					local v101 = not v100.RenderImage and (not not v100.DisplayName and v100.Description) or (v100.DisplayName or "")

					if v101 ~= "" then
						clone.EmoteDescription.Title.Text = v101

						if clone.EmoteDescription.ImageTransparency >= 0.5 then
							game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
								ImageTransparency = 0
							}):Play()
							game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
								TextTransparency = 0
							}):Play()

							return
						end
					elseif clone.EmoteDescription.ImageTransparency <= 0.5 then
						game.TweenService:Create(clone.EmoteDescription, TweenInfo.new(0.1), {
							ImageTransparency = 1
						}):Play()
						game.TweenService:Create(clone.EmoteDescription.Title, TweenInfo.new(0.1), {
							TextTransparency = 1
						}):Play()

						return
					end
				else
					local v102 = if not v100 or v100.RenderImage then nil else v100.Description or v100.DisplayName

					clone.EmoteDescription.Title.Text = tostring(v102)
					clone.EmoteDescription.ImageTransparency = not v102 and 1 or 0
					clone.EmoteDescription.Title.TextTransparency = not v102 and 1 or 0
				end
			end)
			clone.AncestryChanged:Connect(function(_, parent) -- line: 304
				-- upvalues: v73 (copy)
				if not parent then
					v73:Destroy()
				end
			end)
		end
	end

	for i, v in ipairs({
		"Animations",
		"AnimationsExtra",
		"Voicelines"
	}) do
		if t5[v] then
			clone.EmoteType.Text = t7[v] or v
			t5[v].Frame.Visible = true
			n6 = i - 1

			break
		end
	end

	for _, _ in pairs(t5) do
		n5 += 1
	end

	if n5 <= 1 then
		clone.Last.Visible = false
		clone.Next.Visible = false
	end

	t1.EmoteMenu = {
		FrameHolder = clone,
		RadialDials = t5
	}
end
function t1.Start(p10) -- line: 340
	-- upvalues: t1 (copy), Network (copy), DataHandler (copy), ControlModule (copy)
    t1:__stopDeferedEmoteLoadTasks()
    t1.CurrentEmoteIndex = nil
    t1.Character = game.Players.LocalPlayer.Character
	t1.__emoteDeferedTask = nil
	Network:SetConnection("SetEmoteProximityStateAsync", "UREMOTE_EVENT", function(p11, b1: boolean) -- line: 343
		if p11 and typeof(p11) == "Instance" then
			p11.Enabled = b1
		end
	end)
	Network:SetConnection("ReplicateEmoteData", "REMOTE_EVENT", function(b2: boolean, s3: string, t8: {[any]: any}) -- line: 349
        if not b2 and t8 and t8.Player == game.Players.LocalPlayer then
            t1.CurrentEmoteIndex = nil
            if t1.EmoteIcon then t1.EmoteIcon:setLabel("Emote") end
        end
		local s3_2 = game.ReplicatedStorage.Assets.Emotes:FindFirstChild(s3)
		local ok, result = pcall(function() -- line: 351
			-- upvalues: s3_2 (copy)
			return s3_2 and require(s3_2)
		end)

		if not ok or not result then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to get emote module: { s3 }`)

			return
		end

		if t8 and t8.Character then
			local Humanoid = t8.Character:FindFirstChildOfClass("Humanoid")
			local v114 = Humanoid and Humanoid:FindFirstChild("Animator")

			if v114 then
				for _, v116 in (v114:GetPlayingAnimationTracks()) do
					if v116.Animation.AnimationId == result.AssetID then
						t8.Emote = v116

						break
					end
				end
			end
		end

		local ok2, result2 = pcall(function() -- line: 373
			-- upvalues: result (copy), b2 (copy), t8 (copy)
			local v129 = result[not b2 and "Destroyed" or "Created"]

			if v129 then
				return v129(t8)
			end
		end)

		if not ok2 then
			warn(`[{ script } :: Network :: ReplicateEmoteData]: Failed to call .{ not b2 and "Destroyed" or "Created" }() on emote module: { s3 } due to: { result2 }`)
		end
	end)

	if not t1.Blur then
		t1.Blur = Instance.new("BlurEffect")
		t1.Blur.Name = "EmoteBlur"
		t1.Blur.Size = 0
		t1.Blur.Parent = game.Lighting
	end

	game.TweenService:Create(t1.Blur, TweenInfo.new(0.3), {
		Size = 0
	}):Play()

	if t1.KeybindConnection then
		t1.KeybindConnection:Disconnect()
		t1.KeybindConnection = nil
	end

	local Device = require(game.ReplicatedStorage.Modules.Device)

	local function setupEmoteButton() -- line: 403
		-- upvalues: t1 (copy), Device (copy), p10 (copy)
		if t1.EmoteIcon then
			t1.EmoteIcon:Destroy()
		end

		if Device:GetPlayerDevice() == "Mobile" then
			t1.EmoteIcon = require(game.ReplicatedStorage.Modules.Icon).new()
			t1.EmoteIcon:setOrder(10)
			t1.EmoteIcon:oneClick(true)
			t1.EmoteIcon:setLabel("Emote")
			t1.EmoteIcon:bindEvent("deselected", function() -- line: 414
				-- upvalues: t1 (copy), p10 (copy)
                local Character = game.Players.LocalPlayer.Character
                local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

				p10:__stopDeferedEmoteLoadTasks()

                if Character and Character:GetAttribute("UsingAnimations") and Humanoid then
                    Network:FireServerConnection("StopEmote", "REMOTE_EVENT")
                    t1.EmoteIcon:setLabel("Emote")
                    t1.CurrentEmoteIndex = nil
                else
                    t1.CurrentEmoteIndex = nil
                    if not t1.EmoteMenu or not t1.EmoteMenu.FrameHolder.Parent then t1:BuildMenu() end
                    t1:ToggleEmoteMenu()
                end
			end)
		end
	end

	t1.DeviceConnection = Device.Changed:Connect(setupEmoteButton)
	setupEmoteButton()
	t1:BuildMenu()

	t1.KeybindConnection = game.UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 440
		-- upvalues: DataHandler (copy), t1 (copy)
		if workspace:GetAttribute("GamepadDisabled") then
			return
		end

		if gameProcessed then
			return
		end

		local _ = game.Players.LocalPlayer
		local Keybinds = DataHandler:Get().Settings.Keybinds
		local t9 = {
			Keybinds.Emote.Value,
			Keybinds["Emote~Console"].Value
		}

		if table.find(t9, input.KeyCode.Name) or table.find(t9, input.UserInputType.Name) then
            local character = game.Players.LocalPlayer.Character
            if character and character:GetAttribute("UsingAnimations") then
                Network:FireServerConnection("StopEmote", "REMOTE_EVENT")
                t1.CurrentEmoteIndex = nil
                if t1.EmoteIcon then t1.EmoteIcon:setLabel("Emote") end
            else
                t1.CurrentEmoteIndex = nil
                if not t1.EmoteMenu or not t1.EmoteMenu.FrameHolder.Parent then t1:BuildMenu() end
                t1:ToggleEmoteMenu()
            end
		end
	end)
	Network:SetConnection("EmoteAutoWalk", "REMOTE_EVENT", function(p12) -- line: 457
		-- upvalues: ControlModule (copy)
		if p12 then
			local Character = game.Players.LocalPlayer.Character
			local v126 = Character and Character:WaitForChild("Humanoid", 1)
			local v127 = Character and Character:FindFirstChild("HumanoidRootPart")
			local u128 = v127 and (v127.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit

			if v126 then
				game["Run Service"]:BindToRenderStep("EmoteAutoWalk", Enum.RenderPriority.Character.Value + 1, function(_) -- line: 469
					-- upvalues: v127 (copy), v126 (copy), ControlModule (copy), u128 (ref)
					if not v127 or (not v126 or v126:GetState() == Enum.HumanoidStateType.Dead) then
						game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
					end

					local v133 = workspace.CurrentCamera.CFrame:VectorToWorldSpace(ControlModule:GetMoveVector())

					if (v133 - u128).Magnitude > 0 and v133 ~= Vector3.new(0, 0, 0) then
						u128 = Vector3.new(v133.X, 0, v133.Z).Unit
					end

					v126:Move(u128)
				end)
			end

			return
		end

		game["Run Service"]:UnbindFromRenderStep("EmoteAutoWalk")
	end)
	t1.Character = game.Players.LocalPlayer.Character
	if t1.EmoteMenu then t1.EmoteMenu.CurrentlyVisible = false end
end
function t1.Destroy(_) -- line: 497
	-- upvalues: t1 (copy)
    t1:__stopDeferedEmoteLoadTasks()
    t1.CurrentEmoteIndex = nil
    if t1.KeybindConnection then t1.KeybindConnection:Disconnect(); t1.KeybindConnection = nil end
	if t1.DeviceConnection then
		t1.DeviceConnection:Disconnect()
	end
end

return t1

]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)]==========],new=[==========[module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)
    if Player.Character and Player.Character:HasTag("Ghost") then return require(script.Parent.GhostEmoteHandler).PlayEmote(Player, EmoteType, EmoteName) end]==========]},
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/EmoteHandler]==========],old=[==========[module.StopEmote = function(Player: Player, ForceStop)]==========],new=[==========[module.StopEmote = function(Player: Player, ForceStop)
    if Player.Character and Player.Character:HasTag("Ghost") then return require(script.Parent.GhostEmoteHandler).StopEmote(Player, ForceStop) end]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/UI/SidebarHandler]==========],old=[==========[	t3.MenusHidden = not b3]==========],new=[==========[    local character = game.Players.LocalPlayer.Character
    if character and character:HasTag("Ghost") then b3 = true end
	t3.MenusHidden = not b3]==========]},
{path=[==========[ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]==========],old=[==========[if v97 == workspace.Players.Spectating and not v98 then]==========],new=[==========[if v97 == workspace.Players.Spectating or v98 then]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/UI/Menus/Inventory]==========],old=[==========[tostring(LocalPlayer.Character.Parent) == "Spectating"]==========],new=[==========[(tostring(LocalPlayer.Character.Parent) == "Spectating" or LocalPlayer.Character:HasTag("Ghost"))]==========]},
{path=[==========[ServerScriptService/Server/Systems/Core/GhostSupport]==========],old=[==========[        old.Archivable = true
        ghost = old:Clone()]==========],new=[==========[        require(ServerScriptService.Server.Miscellaneous.Other.EmoteHandler).StopEmote(player, true)
        old:SetAttribute("UsingAnimations", nil)
        old.Archivable = true
        ghost = old:Clone()
        ghost:SetAttribute("UsingAnimations", nil)]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/Game/Ghosts]==========],old=[==========[    GhostAmbience = true]==========],new=[==========[    GhostAmbience = true,
    FBGhostEmotes = true]==========]}
}
local modules={
{path=[==========[ServerScriptService/Server/Miscellaneous/Other/GhostEmoteHandler]==========],source=[==========[local module = {
	CurrentEmotes = {}
}

local Network = require(game:GetService("ReplicatedStorage").Modules.Network)
local Util = require(game.ReplicatedStorage.Modules.Util)
local Actors = require(game.ReplicatedStorage.Modules.Actors)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local Types = require(game.ReplicatedStorage.GlobalTypes)
local Janitor = require(game.ReplicatedStorage.Modules.Misc.Janitor)

local Emotes = game.ReplicatedStorage.Assets:FindFirstChild('Emotes');
local EmoteSyncRadius = 10
local defaultEmote = {
	DisplayName = "Wave",
	Description = "haiii :D :D",
	Credits = "Made By: ROBLOX",
	RenderImage = "rbxassetid://132063131763271",
	Price = 50,
	AssetID = "rbxassetid://128777973",
	SFX = "rbxassetid://154865749"
}

local Players = game:GetService("Players")
local function ghost(character) return character and character:HasTag("Ghost") end
local function recipients(action, character, id, properties, position, started)
    for _, recipient in Players:GetPlayers() do
        if ghost(recipient.Character) then
            Network:FireClientConnection(recipient, "GhostEmoteAudio", "REMOTE_EVENT", action, character, id, properties, position, started)
        end
    end
end
local function replicate(started, name, data)
    if data and data.FBGhostEmote then
        for _, recipient in Players:GetPlayers() do
            if ghost(recipient.Character) then Network:FireClientConnection(recipient, "ReplicateEmoteData", "REMOTE_EVENT", started, name, data) end
        end
    else Network:FireAllClientConnection("ReplicateEmoteData", "REMOTE_EVENT", started, name, data) end
end

local function stopCharacterEmote(Player: Player, Character, ForceStop)
	if not Character then 
		return
	end
	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	if not Humanoid then
		return
	end
	local Emote = module.CurrentEmotes[Character]
	if not Emote then
		return
	end
	if Emote.Config and Emote.Config.Uncancellable and (not ForceStop) then
		return
	end
	module.CurrentEmotes[Character] = nil
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	Character:SetAttribute("UsingAnimations", nil)
	if Actor then
		Actor:ChangeExpression("Happy", 0)
		Actor:DisableAbilities("Emoting", false)
	end

	if Character:FindFirstChild("SpeedMultipliers") and Character.SpeedMultipliers:FindFirstChild("Emoting") then
		Character.SpeedMultipliers.Emoting:Destroy()
	end
	if Emote.Janitor then Emote.Janitor:Destroy() end
	task.spawn(function()
		repeat task.wait() until Humanoid.Parent == nil or Humanoid.Jump == false
		if Emote.JumpPower then
			Humanoid.JumpPower = Emote.JumpPower
		end
		if Emote.JumpHeight then
			Humanoid.JumpHeight = Emote.JumpHeight
		end
	end)
	if Emote.Config and Emote.Config.AutoWalk then
		Network:FireClientConnection(Player, "EmoteAutoWalk", "REMOTE_EVENT", false)
	end
	if Emote.Config then
		if Emote.Config.DestroyedServer and not (Emote.Data and Emote.Data.FBGhostEmote) then
			Emote.Config.DestroyedServer(Emote.Data)
		end
	end
    replicate(false, Emote.Name, Emote.Data)
    if Emote.Data and Emote.Data.FBGhostEmote then recipients("Stop", Character) end
	
	if Emote.Animation then Emote.Animation:Stop(0) end
	if Emote.Sound then Emote.Sound:Destroy() end
	
	module.CurrentEmotes[Character] = nil
end

module.StopEmote = function(Player, ForceStop) return stopCharacterEmote(Player, Player.Character, ForceStop) end

module.PlayEmote = function(Player: Player, EmoteType, EmoteName: string)
	local Actor : Types.Actor = Actors.CurrentActors[Player]
	if not EmoteName then
		return
	end
	local Class = Actor and Actor.Config and Actor.Config.Class or "Survivalist"
	
	local FoundEmote = Emotes:FindFirstChild(EmoteName)
	local RequiredEmote
	if Actor and Actor.Config and Actor.Config.Emotes then
		RequiredEmote = EmoteType == "Voicelines" and Actor.Config.Emotes.Voicelines and Actor.Config.Emotes.Voicelines[EmoteName] or Actor.Config.Emotes.Animations and Actor.Config.Emotes.Animations[EmoteName] or Actor.Config.Emotes[EmoteName] or game.ReplicatedStorage.Assets.Emotes:FindFirstChild(EmoteName) and require(game.ReplicatedStorage.Assets.Emotes:FindFirstChild(EmoteName)) or defaultEmote
	end
	
	if not RequiredEmote then
		if not FoundEmote then
			return
		end
		RequiredEmote = require(FoundEmote);
	end
	
	if not RequiredEmote then
		return
	end
	
	local Character : Model = Actor and Actor.Rig or Player.Character 
	if not Character then 
		return
	end
	
	if module.CurrentEmotes[Character] then return end
	
	local Humanoid = Character:FindFirstChildOfClass('Humanoid')
	if not Humanoid then 
		return
	end
	
	local CreatedFunction = RequiredEmote.CreatedServer
	if EmoteType == "Animations" then
		local timePositionAudio
		local timePositionAnim
		module.StopEmote(Player, true)
		task.wait()
		
		local SFX = typeof(RequiredEmote.SFX) == 'table' and (RequiredEmote.SFX[1] and RequiredEmote.SFX[math.random(1, #RequiredEmote.SFX)] or RequiredEmote.SFX[Class]) or RequiredEmote.SFX or ""
		local AnimID = typeof(RequiredEmote.AssetID) == 'table' and (RequiredEmote.AssetID[1] and RequiredEmote.AssetID[math.random(1, #RequiredEmote.AssetID)] or RequiredEmote.AssetID[Class]) or RequiredEmote.AssetID or ""
		
		local SoundProperties = {
			SoundGroup = game.SoundService.Soundtrack,
			RollOffMaxDistance = 18,
			Volume = 0.5,
			Parent = Character.PrimaryPart,
			Name = "PlayerEmoteSFX",
			RollOffMinDistance = 12
		}
		if RequiredEmote.SFXProperties then 
			for Index, Value in RequiredEmote.SFXProperties do 
				SoundProperties[Index] = Value
			end
		end
		
		local walkSpeed = Actor and Actor.Speed or 12
		local Speed = RequiredEmote.Speed and RequiredEmote.Speed/walkSpeed or 0
		
        local isGhost = ghost(Character)
        if isGhost then SoundProperties.Parent = Character.PrimaryPart end
		local emoteData = {Character = Character, Player = Player, SFXProperties = SoundProperties, FBGhostEmote = isGhost}
		if CreatedFunction and not isGhost then
			CreatedFunction(emoteData)
		end
		replicate(true, EmoteName, emoteData)
		
		local multiplier = Util:CreateSpeedMultiplier(Player, Speed, "Emoting")
		if (not Player:FindFirstChild("PlayerData")) or (Player.PlayerData:FindFirstChild("Settings") and Player.PlayerData.Settings:FindFirstChild("EmoteSyncing", true) and Player.PlayerData.Settings:FindFirstChild("EmoteSyncing", true).Value == true and (RequiredEmote.SyncAnim or RequiredEmote.SyncMusic)) then
			local closeCharacters = {}
			for _, p in pairs(game.Players:GetPlayers()) do local v = p.Character and p.Character:FindFirstChildOfClass('Humanoid') if not v then continue end
				if v:IsA("Humanoid") and v.Health > 0 and v.Parent:IsA("Model") and v.Parent.PrimaryPart and (v.Parent.PrimaryPart.Position-Character.PrimaryPart.Position).Magnitude <= EmoteSyncRadius then
					table.insert(closeCharacters, {Player = v.Parent, Distance = (v.Parent.PrimaryPart.Position-Character.PrimaryPart.Position).Magnitude})
				end
			end
			table.sort(closeCharacters, function(a, b)
				return a.Distance <= b.Distance
			end)
			if closeCharacters then
				for _, plr in ipairs(closeCharacters) do
					local char : Model = plr.Player
					if char == Character then
						continue
					end
					if not char then
						continue
					end
					local targetPlayer = game.Players:GetPlayerFromCharacter(char)
					if targetPlayer and targetPlayer:FindFirstChild("PlayerData") and targetPlayer.PlayerData:FindFirstChild("Settings") and targetPlayer.PlayerData.Settings:FindFirstChild("EmoteSyncing", true) and targetPlayer.PlayerData.Settings:FindFirstChild("EmoteSyncing", true).Value == false then
						continue
					end
					if ghost(char) ~= isGhost then continue end
					local otherEmote = module.CurrentEmotes[char]
					if otherEmote and otherEmote.Name == EmoteName then
						if otherEmote.Animation and RequiredEmote.SyncAnim then
							timePositionAnim = otherEmote.Animation.TimePosition
						end
						if otherEmote.Sound and (RequiredEmote.SyncAnim or RequiredEmote.SyncMusic) then
							timePositionAudio = otherEmote.Sound.TimePosition
						end
						break
					end
				end
			end
		end
		
		local NewSound = not isGhost and Sounds:Play(SFX, SoundProperties) or nil
		local NewAnim : AnimationTrack = Util:LoadAnimationFromID(Character:FindFirstChildOfClass("Humanoid"), AnimID)
        if not NewAnim then
            if multiplier then multiplier:Destroy() end
            replicate(false, EmoteName, emoteData)
            return
        end
		NewAnim.Priority = Enum.AnimationPriority.Action4
		NewAnim:Play(0)
		
		if timePositionAnim then
			NewAnim.TimePosition = timePositionAnim
		end
		if timePositionAudio and NewSound then
			NewSound.TimePosition = timePositionAudio
		end
		
		if Actor then
			Actor:ChangeExpression("Happy")
		end
		
		local _janitor = Janitor.new()
		local stoppedConnection
		_janitor:Add(NewAnim.Stopped:Connect(function()
			task.wait()
			if module.CurrentEmotes[Character] and module.CurrentEmotes[Character].Data == emoteData then
                stopCharacterEmote(Player, Character, true)
			end
		end))
		
		Humanoid.Parent:SetAttribute("UsingAnimations", true)
		if Actor then
			Actor:DisableAbilities("Emoting", true)
		end
		
		task.wait()
		
		local oldJumpPower = Humanoid.JumpPower
		local oldJumpHeight = Humanoid.JumpHeight
		Humanoid.JumpPower = 0
		Humanoid.JumpHeight = 0
		
		local jumpConnection
		_janitor:Add(Humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
			if true then
				module.StopEmote(Player)
			end
		end))
		
		local previousHealth = Humanoid.Health
		local healthConnection
		_janitor:Add(Humanoid.HealthChanged:Connect(function(health)
			if health < previousHealth then
				module.StopEmote(Player, true)
			else
				previousHealth = health
			end
		end))
		
		if NewSound then
			NewSound.Stopped:Connect(function()
				NewSound:Destroy()
			end)
		end

		if RequiredEmote.AutoWalk then
			Network:FireClientConnection(Player, "EmoteAutoWalk", "REMOTE_EVENT", true)
		end

		module.CurrentEmotes[Character] = {
			Name = EmoteName,
			Config = RequiredEmote,
			Data = emoteData,
			JumpPower = oldJumpPower,
			JumpHeight = oldJumpHeight,
			Animation = NewAnim,
			Sound = NewSound,
            Janitor = _janitor,
            GhostAudio = isGhost and {id = SFX, properties = SoundProperties, position = timePositionAudio or 0, started = workspace:GetServerTimeNow()} or nil
		}
        if isGhost then
            local audio = module.CurrentEmotes[Character].GhostAudio
            recipients("Play", Character, audio.id, audio.properties, audio.position, audio.started)
        end
		
	elseif EmoteType == "Voicelines" then
        if ghost(Character) then return end
		local Voiceline = RequiredEmote.Voiceline
		require(game.ReplicatedStorage.Modules.Sounds):PlayVoiceline(Actor, Voiceline, {
			Priority = 50
		})

		if CreatedFunction then
			CreatedFunction({Character = Character})
		end
	else
		warn("[EMOTEHANDLER] "..tostring(EmoteType).." is not a valid emote type.")
	end
end

module.Start = function()
    local function bind(player)
        player.CharacterRemoving:Connect(function(character) stopCharacterEmote(player, character, true) end)
    end
    Players.PlayerAdded:Connect(bind)
    for _, player in Players:GetPlayers() do bind(player) end
    game:GetService("CollectionService"):GetInstanceAddedSignal("Ghost"):Connect(function(character)
        task.delay(.25, function()
            local player = Players:GetPlayerFromCharacter(character)
            if not player or not ghost(player.Character) then return end
            for rig, emote in module.CurrentEmotes do
                local audio = emote.GhostAudio
                if ghost(rig) and audio then
                    Network:FireClientConnection(player, "GhostEmoteAudio", "REMOTE_EVENT", "Play", rig, audio.id, audio.properties, audio.position, audio.started)
                end
            end
        end)
    end)
end

return module]==========]},
{path=[==========[ReplicatedStorage/Systems/Player/Game/GhostEmoteAudio]==========],source=[==========[if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players")
local Network = require(game.ReplicatedStorage.Modules.Network)
local Audio = {}
local sounds = {}
local links = {}
local group
local function ghost(character)
    return character and character:HasTag("Ghost")
end
local function stop(character)
    local record = sounds[character]
    sounds[character] = nil
    if record then
        record.connection:Disconnect()
        record.sound:Destroy()
    end
end
local function clear()
    local characters = {}
    for character in sounds do table.insert(characters, character) end
    for _, character in characters do stop(character) end
end
function Audio.Handle(action, character, id, properties, position, started)
    if action == "Stop" then stop(character); return end
    if action ~= "Play" or not ghost(Players.LocalPlayer.Character) or not ghost(character) or not character.PrimaryPart then return end
    stop(character)
    if type(id) ~= "string" or id == "" or id == "rbxassetid://0" then return end
    local sound = Instance.new("Sound")
    sound.Name = "GhostEmoteSFX"
    sound.SoundId = id
    for _, key in {"Volume", "PlaybackSpeed", "Looped", "RollOffMode", "RollOffMaxDistance", "RollOffMinDistance", "SoundGroup"} do
        if properties and properties[key] ~= nil then sound[key] = properties[key] end
    end
    sound.SoundGroup = group or sound.SoundGroup
    sound.Parent = character.PrimaryPart
    local record = {sound = sound}
    record.connection = character.AncestryChanged:Connect(function()
        if not character.Parent then stop(character) end
    end)
    sounds[character] = record
    sound.Ended:Connect(function() if sounds[character] == record then stop(character) end end)
    local elapsed = type(started) == "number" and math.max(0, workspace:GetServerTimeNow() - started) or 0
    sound.TimePosition = (position or 0) + elapsed * sound.PlaybackSpeed
    sound:Play()
end
function Audio.Start()
    Audio.Destroy()
    local service = game:GetService("SoundService")
    group = Instance.new("SoundGroup")
    group.Name = "FBGhostEmotes"
    group.Parent = service
    local source = service:FindFirstChild("Emotes") or service:FindFirstChild("Soundtrack")
    local function volume() if group then group.Volume = source and source.Volume or 1 end end
    volume()
    if source then table.insert(links, source:GetPropertyChangedSignal("Volume"):Connect(volume)) end
    Network:SetConnection("GhostEmoteAudio", "REMOTE_EVENT", Audio.Handle)
    table.insert(links, Players.LocalPlayer.CharacterAdded:Connect(clear))
    table.insert(links, game:GetService("CollectionService"):GetInstanceRemovedSignal("Ghost"):Connect(function(character)
        if character == Players.LocalPlayer.Character then clear() else stop(character) end
    end))
end
function Audio.Destroy()
    for _, connection in links do connection:Disconnect() end
    table.clear(links)
    clear()
    if group then group:Destroy(); group = nil end
end
return Audio
]==========]}
}
local sources,originals={},{}
for _,edit in edits do
 local object=find(edit.path)
 assert(object and object:IsA("ModuleScript"),"Missing "..edit.path..". Nothing changed.")
 originals[object]=originals[object]or object.Source
 local source=sources[object]or object.Source:gsub("\r\n","\n")
 if not source:find(edit.new,1,true)then
  local a,b=source:find(edit.old,1,true)
  assert(a and not source:find(edit.old,b+1,true),"Source differs from FBMprebalancing: "..edit.path..". Nothing changed. Restore the older Ghost UI/Emotes patch first.")
  source=source:sub(1,a-1)..edit.new..source:sub(b+1)
 end
 sources[object]=source
end
local changed=false
for object,source in sources do if object.Source~=source then changed=true end end
for _,entry in modules do
 local parentPath,name=entry.path:match("^(.*)/([^/]+)$")
 entry.parent=find(parentPath);entry.name=name;entry.object=find(entry.path)
 assert(entry.parent,"Missing "..parentPath..". Nothing changed.")
 if entry.object then
  assert(entry.object:IsA("ModuleScript"),"Expected module at "..entry.path)
  originals[entry.object]=entry.object.Source;sources[entry.object]=entry.source
  if entry.object.Source~=entry.source then changed=true end
 else changed=true end
end
if not changed then print("Ghost emote repair V2 already installed.");return end
local backup=Instance.new("Folder");backup.Name="GhostEmoteV2Backup_"..os.time()
for object,source in originals do
 local record=Instance.new("StringValue");record.Name=object:GetFullName();record.Value=source;record.Parent=backup
 local ref=Instance.new("ObjectValue");ref.Name="Target";ref.Value=object;ref.Parent=record
 local after=Instance.new("StringValue");after.Name="Installed";after.Value=sources[object];after.Parent=record
end
local created={}
local ok,err=pcall(function()
 for _,entry in modules do if not entry.object then
  local object=Instance.new("ModuleScript");object.Name=entry.name;table.insert(created,object);object.Source=entry.source;object.Parent=entry.parent
  local ref=Instance.new("ObjectValue");ref.Name="Created";ref.Value=object;ref.Parent=backup
 end end
 for object,source in sources do object.Source=source end
end)
if not ok then
 for object,source in originals do pcall(function()object.Source=source end)end
 for _,object in created do object:Destroy()end
 backup:Destroy();error("Rolled back: "..tostring(err))
end
backup.Parent=game:GetService("ServerStorage")
print("Ghost emote repair V2 installed. Restart Play. Backup: ServerStorage/"..backup.Name)
