assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local storage=game:GetService("ServerStorage")
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object and object:FindFirstChild(name)end
 return object
end
local changes={}
local function digest(source)
 source=source:gsub("\r\n","\n")
 local hash=5381
 for i=1,#source do hash=(hash*33+source:byte(i))%4294967296 end
 return tostring(#source)..":"..string.format("%.0f",hash)
end
local function add(path,after,accepted)
 local target=assert(find(path),"Missing "..path..". Apply the Ghost/death/title port first.")
 local supported=false
 local fingerprint=digest(target.Source)
 for _,value in accepted do if fingerprint==value then supported=true end end
 assert(supported,"Source has unsupported newer edits: "..path..". Nothing changed.")
 local replacement=type(after)=="function"and after(target.Source)or after
 table.insert(changes,{path=path,target=target,before=target.Source,after=replacement})
end
local cameraFactory=[==========[
function t1.CreateCameraOffset(_, subject, offset, tag, duration)
    local character = subject and (subject:IsA("Model") and subject or subject.Character)
    local folder = character and character:FindFirstChild("CameraOffsetMultipliers")
    if character and not folder then folder=Instance.new("Folder");folder.Name="CameraOffsetMultipliers";folder.Parent=character end
    local name = tostring(tag or "Untagged")
    local previous = folder and folder:FindFirstChild(name)
    if previous then previous:Destroy() end
    local value = Instance.new("Vector3Value")
    value.Name = name
    value.Value = offset or Vector3.zero
    value.Parent = folder
    if duration then game:GetService("Debris"):AddItem(value, duration) end
    return value
end
]==========]
local oldTint=[==========[
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    else
                        CombatUIRepairs.ReducedRageTint(v116);
                    end;
]==========]
local newTint=[==========[
                    if not v11:GetSettingValue("EpilepsyMode") then
                        local parent = workspace.CurrentCamera or game.Lighting;
                        local previous = parent:FindFirstChild("SlasherEvil");
                        if previous then previous:Destroy(); end;
                        local l_ColorCorrectionEffect_0 = Instance.new("ColorCorrectionEffect");
                        l_ColorCorrectionEffect_0.Parent = workspace.CurrentCamera or game.Lighting;
                        l_ColorCorrectionEffect_0.Name = "SlasherEvil";
                        l_ColorCorrectionEffect_0.Brightness = 0;
                        l_ColorCorrectionEffect_0.Contrast = 0;
                        l_ColorCorrectionEffect_0.Saturation = 0;
                        l_ColorCorrectionEffect_0.TintColor = Color3.fromRGB(255, 255, 255);
                        l_ColorCorrectionEffect_0.Enabled = true;
                        l_Debris_0:AddItem(l_ColorCorrectionEffect_0, 4);
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            TintColor = Color3.new(1, 0.894118, 0.894118)
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Contrast = 0.05
                        }):Play();
                        l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Saturation = 0.1
                        }):Play();
                        task.delay(0.45, function() --[[ Line: 594 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            if not l_ColorCorrectionEffect_0.Parent then return end;
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                TintColor = Color3.new(1, 0.6, 0.6)
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0.25
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0.5
                            }):Play();
                        end);
                        task.delay(0.55, function() --[[ Line: 601 ]]
                            -- upvalues: l_TweenService_0 (ref), l_ColorCorrectionEffect_0 (copy)
                            if not l_ColorCorrectionEffect_0.Parent then return end;
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Contrast = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Saturation = 0
                            }):Play();
                            l_TweenService_0:Create(l_ColorCorrectionEffect_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                                TintColor = Color3.new(1, 1, 1)
                            }):Play();
                        end);
                    else
                        CombatUIRepairs.ReducedRageTint(v116);
                    end;
]==========]
local function repairUtil(source)
 source=source:gsub("\r\n","\n")
 if source:find(cameraFactory,1,true)then return source end
 local first=assert(source:find("function t1.CreateCameraOffset(",1,true))
 local last=assert(source:find("function t1.ApplyUnsafeTouched(",first,true))
 return source:sub(1,first-1)..cameraFactory..source:sub(last)
end
local function repairSlasher(source)
 source=source:gsub("\r\n","\n")
 if source:find(newTint,1,true)then return source end
 local first,last=source:find(oldTint,1,true)
 assert(first,"Native Slasher tint block missing")
 source=source:sub(1,first-1)..source:sub(last+1)
 local place=assert(source:find("                    v116.Animations.EnragedStart:Play(0.025);",1,true))
 return source:sub(1,place-1)..newTint..source:sub(place)
end
add([==========[
ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]==========],[==========[
local t1 = {}
local hiddenCommands = {ForceNextMap=true,ForceNextGamemode=true,ForceNextKiller=true,ForceRoundEnd=true,ForceIntermissionEnd=true,ToggleMapVoting=true,MaxKillerCap=true}
local lockedCommands = {ToggleTimer=true,ToggleFriendlyFire=true}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getGroupRank()

	local LocalPlayer = Players.LocalPlayer

	if game:GetService("RunService"):IsStudio() then
		return 255
	end

	if workspace:GetAttribute("Testing") then
		return 255
	end

	if LocalPlayer.UserId <= 0 then
		return 255
	end

	if game.CreatorType == Enum.CreatorType.User and LocalPlayer.UserId == game.CreatorId then
		return 255
	end

	local rank = LocalPlayer:GetAttribute("Rank")
    if type(rank) == "number" then return rank end
    local n1 = 0

	if game.CreatorType == Enum.CreatorType.Group then
		pcall(function()

			n1 = LocalPlayer:GetRankInGroup(game.CreatorId)
		end)
	end

	return n1
end
local function checkVIPOwner()

	local LocalPlayer = Players.LocalPlayer

	return workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
end

function t1.Start(_)

	local Initializer = require(ReplicatedStorage.Initializer)
	local Network = require(ReplicatedStorage.Modules.Network)

	t1.ModMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("ModPanel", script.ModScreen)

	local Contents = t1.ModMenu.Menu.ModContainer.Contents
	local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations)
	local Templates = ReplicatedStorage.Systems.Player.UI.Menus.Settings.Templates
	local Templates2 = script.Templates

	task.spawn(function()

		local LocalPlayer = Players.LocalPlayer
		local v18 = workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
		local v19 = getGroupRank()

		local function createCommandUI(p2)

			if hiddenCommands[p2.Name] then return end
			if p2.RequiredRank and ((not v18 or not p2.AllowedInVIP) and (GroupRankTranslations[p2.RequiredRank] or (tonumber(p2.RequiredRank) or 255)) > v19) then
				return
			end

			local clone = Templates2.Command:Clone()

			clone.Title.Visible = p2.Title ~= nil and p2.Title ~= false
			clone.Title.Text = tostring(p2.Title)
			clone.LayoutOrder = tonumber(p2.LayoutOrder) or 0
			clone.ZIndex = 1
			clone.Parent = Contents

            clone.Name = p2.Name or "Command"
            if lockedCommands[p2.Name] then
                clone.Title.Text = p2.Name == "ToggleTimer" and "Disable Timer" or "Friendly Fire"
                clone.Execute.Visible = true
                clone.Execute.Active = false
                clone.Execute.Selectable = false
                clone.Execute.AutoButtonColor = false
                clone.Execute.Title.Text = "Not your decision."
                clone.Execute.Title.TextColor3 = Color3.fromRGB(255, 70, 70)
                return
            end
			if p2.DisplayedAttribute then
				clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				workspace:GetAttributeChangedSignal((tostring(p2.DisplayedAttribute))):Connect(function()

					clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				end)
			end

			local t2 = {}
			local t3 = {}

			local function resetParamsToDefault()

				for k, v in pairs(p2.Parameters or {}) do
					t2[k] = v.DefaultValue
				end

				for _, v in pairs(t3) do
					v.Value = v.DefaultValue
					v:OnUpdate()
				end
			end

			resetParamsToDefault()

			for k, v in pairs(p2.Parameters or {}) do
				local v33 = Templates2:FindFirstChild(`{ tostring(v.Type) }Parameter`)

				if v33 then
					local clone2 = v33:Clone()

					clone2.LayoutOrder = k + 10
					clone2.Title.Visible = v.Title ~= nil and v.Title ~= false
					clone2.Title.Text = tostring(v.Title)
					clone2.Parent = clone

					local v35 = ({
						Textbox = "String"
					})[v.Type] or v.Type

					if v35 then
						local v36 = Instance.new(`{ v35 }Value`)

						v36.Value = v.DefaultValue or v36.Value
						v36.Parent = clone2

						for k2, v2 in pairs(v.Metadata or {}) do
							local v39 = v2
							local SharedModeratorCommands = require(ReplicatedStorage.Modules.Misc.SharedModeratorCommands)

							v36:SetAttribute(k2, typeof(v39) == "function" and v39() or (typeof(v39) == "string" and (not not SharedModeratorCommands[v39] and SharedModeratorCommands[v39]()) or v39))
						end

						if tostring(v.Title):find("Player") then
							local function updateOptions()

								local v51 = v.Metadata and (not not v.Metadata.AllPlayersOptionDisabled and {}) or { "All" }

								for _, player in pairs(Players:GetPlayers()) do
									table.insert(v51, player.Name)
								end

								local v54 = table.concat(v51, "|")

								v36:SetAttribute("Options", v54)
							end

							updateOptions()
							Players.PlayerAdded:Connect(updateOptions)
							Players.PlayerRemoving:Connect(updateOptions)
						end

						local v42 = Templates:FindFirstChild((tostring(v.Type)))

						if v42 then
							local v43 = require(v42):CreateSettingUI(v36, clone2, function(p3)

								t2[k] = p3

								if not p2.Executable then
									require(ReplicatedStorage.Modules.Network):FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))

									if p2.ResetOnExecution then
										resetParamsToDefault()
									end
								end
							end)

							v43:OnUpdate()
							v43.DefaultValue = v.DefaultValue
							table.insert(t3, v43)
						end
					end
				end
			end

			local Sounds = require(ReplicatedStorage.Modules.Sounds)

			clone.Execute.Visible = p2.Executable == true
			clone.Execute.Title.Text = p2.ExecuteTitle or "Execute"
			clone.Execute.Activated:Connect(function()

				Network:FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))
				Sounds:Play("switch")

				if p2.ResetOnExecution then
					resetParamsToDefault()
				end
			end)
			clone.Execute.MouseEnter:Connect(function()

				Sounds:Play("hover")
			end)
			clone.Execute.MouseLeave:Connect(function()

				Sounds:Play("hoverEnd")
			end)
		end

		local v21 = Network:FireServerConnection("GetCommandData", "REMOTE_FUNCTION")

		for _, v in pairs(type(v21) == "table" and v21 or {}) do
            local ok, err = pcall(createCommandUI, v)
            if not ok then warn("Command panel row failed: " .. tostring(err)) end
        end

		if v18 or v19 >= (GroupRankTranslations.Moderator or 200) then
			require(ReplicatedStorage.Modules.CombatUIRepairs).CommandButton(t1.ModMenu)
			UserInputService.InputBegan:Connect(function(input, gameProcessed)

				if gameProcessed then
					return
				end

				if input.KeyCode == Enum.KeyCode.M or input.KeyCode == Enum.KeyCode.ButtonStart then
					t1.ModMenu:ToggleMenu()
				end
			end)
		end
	end)
end

return t1

]==========],{"7511:602213041","7124:3616502885"})
add([==========[
ReplicatedStorage/Systems/Player/UI/Menus/Achievements]==========],[==========[
if not game:GetService("RunService"):IsClient() then return {} end
local Achievements = {}
function Achievements.Start()
    if Achievements.AchievementsMenu then return end
    local template = script.AchievementsScreen:Clone()
    local container = template.AchievementsContainer
    for _, object in container:GetChildren() do
        if object:IsA("GuiObject") then object.Visible = object.Name == "MainTitle" end
    end
    local header = container:FindFirstChild("MainTitle")
    local title = header and header:FindFirstChild("Title")
    if title then title.Text = "Achievements" end
    local placeholder = Instance.new("Frame")
    placeholder.Name = "ComingSoon"
    placeholder.BackgroundTransparency = 1
    placeholder.Size = UDim2.fromScale(1, .75)
    placeholder.Position = UDim2.fromScale(0, .2)
    placeholder.Parent = container
    local text = Instance.new("TextLabel")
    text.Name = "Title"
    text.BackgroundTransparency = 1
    text.AnchorPoint = Vector2.new(.5, .5)
    text.Position = UDim2.fromScale(.5, .42)
    text.Size = UDim2.fromScale(.85, .2)
    text.Text = "COMING SOON"
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextScaled = true
    text.TextWrapped = true
    if title then text.FontFace = title.FontFace else text.Font = Enum.Font.SourceSans end
    text.Parent = placeholder
    local limit = Instance.new("UITextSizeConstraint")
    limit.MinTextSize = 18
    limit.MaxTextSize = 40
    limit.Parent = text
    local description = text:Clone()
    description.Name = "Description"
    description.Text = "Achievements are coming soon."
    description.TextColor3 = Color3.fromRGB(185, 185, 185)
    description.Position = UDim2.fromScale(.5, .59)
    description.Size = UDim2.fromScale(.85, .1)
    description.UITextSizeConstraint.MaxTextSize = 22
    description.Parent = placeholder
    Achievements.AchievementsMenu = require(game.ReplicatedStorage.Initializer).PlayerSystems.SidebarHandler:CreateSidebarMenu("Achievements", template)
    template:Destroy()
end
return Achievements
]==========],{"7368:3394381171","2042:2759148621"})
add([==========[
ReplicatedStorage/Systems/Player/UI/Menus/Quests]==========],[==========[
local Quests = {__isHidden = true, __questsButton = nil, __basementState = false}
function Quests:__clearQuestsButton()
    if self.__questsButton then self.__questsButton:destroy(); self.__questsButton = nil end
end
function Quests:__generateQuestsButton() self:__clearQuestsButton() end
function Quests:__updateQuestsButtonVisibility() self:__clearQuestsButton() end
function Quests:SetHideState() self.__isHidden = true; self:__clearQuestsButton() end
function Quests:Start() self:__clearQuestsButton() end
function Quests:Destroy() self:__clearQuestsButton() end
return Quests
]==========],{"2727:1601817049","581:3272088817"})
add([==========[
ReplicatedFirst/Loading/TitleScreen]==========],[==========[


local u1 = {
    IsFinished = false
};
local TweenService = game:GetService("TweenService");
local RunService = game:GetService("RunService");
local UserInputService = game:GetService("UserInputService");
local LocalPlayer = game.Players.LocalPlayer;
local orbitCenter, orbitHeight, orbitRadius
local function orbitFrame(elapsed)
    if not orbitCenter then
    local mapRoot = workspace:FindFirstChild("Map")
    local ingame = mapRoot and mapRoot:FindFirstChild("Ingame")
    local map = ingame and ingame:FindFirstChild("Map")
    assert(map and map:IsA("Model"), "Title orbit requires Workspace.Map.Ingame.Map")
    local bounds, size = map:GetBoundingBox()
    local focus = map:FindFirstChild("FBTitleFocus", true)
    local center = focus and focus:IsA("BasePart") and focus.Position or bounds.Position
    local elevation = math.max(210, math.max(size.X, size.Z) * .3 + 10)
    local height = bounds.Position.Y + size.Y * .5 + elevation
    local radius = math.max(100, math.max(size.X, size.Z) * .55)
    orbitCenter, orbitHeight, orbitRadius = center, height, radius
    end
    local angle = elapsed * .035
    local position = Vector3.new(orbitCenter.X + math.cos(angle) * orbitRadius, orbitHeight, orbitCenter.Z + math.sin(angle) * orbitRadius)
    return CFrame.lookAt(position, orbitCenter)
end
u1.GetOrbitFrame = orbitFrame
local CFrame2
local function lerp(a,b,t) return a+(b-a)*t end
local restore
function u1.Stop(_, preserveOutro)
    u1.IsFinished = true
    if restore then local finish=restore;restore=nil;finish(preserveOutro) end
end

local Util = require(game.ReplicatedStorage.Modules.Util);

function u1.Init(p2)

    if u1.Started then return end
    u1.Started = true
    if Util:GetSettingValue("SkipTitle") then u1.IsFinished=true;return end
    local character = LocalPlayer.Character
    local role = character and character.Parent and character.Parent.Name
    if character and (character:HasTag("Ghost") or role=="Survivors" or role=="Killers") then u1.IsFinished=true;return end
    CFrame2 = orbitFrame(0)
    local camera = workspace.CurrentCamera
    local savedCamera = {Type=camera.CameraType,Fov=camera.FieldOfView,Subject=camera.CameraSubject}
    local savedMouse = {Behavior=UserInputService.MouseBehavior,Icon=UserInputService.MouseIconEnabled}
    local savedUI = {}
    local links = {}
    local controls
    local wasEnabled
    local ok,result = pcall(function()return require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule",2)):GetControls()end)
    if ok then controls=result;wasEnabled=controls.controlsEnabled~=false;controls:Disable()end
    LocalPlayer:SetAttribute("FBTitleActive",true)
    local SettingValue = Util:GetSettingValue("EpilepsyMode");
    game.Players.LocalPlayer:GetMouse();
    local u3 = script.TitleUI:Clone();
    u3.Parent = LocalPlayer:WaitForChild("PlayerGui");
    u3.ResetOnSpawn=false
    local muters={}
    restore=function(preserveOutro)
        for _,name in {"TitleNoise","MoveCameraTitle","MoveTitleImage"}do RunService:UnbindFromRenderStep(name)end
        for _,link in links do link:Disconnect()end
        for _,effect in muters do effect:Destroy()end
        for gui,enabled in savedUI do if gui.Parent then gui.Enabled=enabled end end
        if controls and wasEnabled then controls:Enable()end
        UserInputService.MouseBehavior=savedMouse.Behavior
        UserInputService.MouseIconEnabled=savedMouse.Icon
        LocalPlayer:SetAttribute("FBTitleActive",nil)
        local current=workspace.CurrentCamera
        if current then
            current.CameraType=savedCamera.Type
            current.FieldOfView=savedCamera.Fov
            current.CameraSubject=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")or savedCamera.Subject
        end
        if not preserveOutro then u3:Destroy()end
    end
    table.insert(links,LocalPlayer.CharacterAdded:Connect(function()u1:Stop()end))
    for _,name in {"MainUI","TemporaryUI"}do local gui=LocalPlayer.PlayerGui:FindFirstChild(name);if gui then savedUI[gui]=gui.Enabled end end
    local TitleScreen = u3.TitleScreen;
    local Title = TitleScreen.Title;
    local PressToContinue = TitleScreen.PressToContinue;
    local u4 = { TitleScreen.NoiseRed, TitleScreen.NoiseBlack };
    local Frame = Instance.new("Frame");
    Frame.Size = UDim2.new(2, 0, 2, 0);
    Frame.Position = UDim2.new(0.5, 0, 0.5, 0);
    Frame.AnchorPoint = Vector2.new(0.5, 0.5);
    Frame.BackgroundColor3 = Color3.new(0, 0, 0);
    Frame.ZIndex = 2;
    Frame.Parent = TitleScreen;
    u1.CoverReady = true
    if u1.OnCoverReady then u1.OnCoverReady() end

    local function getMouseCoords()

        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();

        return MouseLocation.X / ViewportSize.X, MouseLocation.Y / ViewportSize.Y;
    end;

    local function enableNoise()

        local Random_new_ret = Random.new();
        local u5 = 0;
        RunService:BindToRenderStep("TitleNoise", 1, function()

            if (SettingValue and 0.5 or 0.008333333333333333) < os.clock() - u5 then
                for _, v in u4 do
                    v.Position = UDim2.fromScale(Random_new_ret:NextNumber(-0.5, 0.5), Random_new_ret:NextNumber(-0.5, 0.5));
                end;

                u5 = os.clock();
            end;
        end);
    end;

    local function fadeInTitle()

        local Position = Title.Position;
        PressToContinue.TextTransparency = 1;
        PressToContinue.Visible = true;
        Title.ImageTransparency = 1;
        Title.Visible = true;
        TweenService:Create(Title, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            ImageTransparency = 0
        }):Play();
        TweenService:Create(PressToContinue, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            TextTransparency = 0
        }):Play();
        TweenService:Create(PressToContinue.UIStroke, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            Transparency = 0.625
        }):Play();
        local Random_new_ret = Random.new();
        local os_clock_ret = os.clock();
        local u6 = Random_new_ret:NextNumber(2.8, 6.6);
        local u7 = Random_new_ret:NextNumber(2.8, 6.6);
        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();
        local u8 = MouseLocation.X / ViewportSize.X;
        local u9 = MouseLocation.Y / ViewportSize.Y;
        RunService:BindToRenderStep("MoveTitleImage", 1, function(p10)

            local v11 = (os.clock() - os_clock_ret) / 1.5;
            local v12 = 1 - TweenService:GetValue(math.clamp(v11, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
            local v13 = Position.Y.Scale + v12 * 0.1;
            local ViewportSize2 = workspace.CurrentCamera.ViewportSize;
            local MouseLocation2 = UserInputService:GetMouseLocation();
            local v14 = MouseLocation2.Y / ViewportSize2.Y;
            local v15 = 1 - 0.09999999999999998 ^ p10;
            local math_lerp_ret = lerp(u8, MouseLocation2.X / ViewportSize2.X, v15);
            local math_lerp_ret2 = lerp(u9, v14, v15);
            local v16 = os.clock() / u6;
            local v17 = math.sin(v16) / 205;
            local v18 = os.clock() / u7;
            local v19 = math.cos(v18) / 205;
            Title.Position = UDim2.new(Position.X.Scale + v17 + math_lerp_ret / 99, Position.X.Offset, v13 + v19 + math_lerp_ret2 / 99, Position.Y.Offset);
            u8 = math_lerp_ret;
            u9 = math_lerp_ret2;
        end);
    end;

    local function fadeFromBlack()

        local v20 = TweenService:Create(Frame, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            BackgroundColor3 = Color3.new(1, 1, 1)
        });
        local u21 = TweenService:Create(Frame, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1
        });

        if not SettingValue then
            v20:Play();
        end;

        task.delay(0.12, function()

            u21:Play();
        end);
    end;

    local function bindCamera()

        local u22 = CFrame2;
        local workspace_CurrentCamera = workspace.CurrentCamera;
        workspace_CurrentCamera.CameraType = Enum.CameraType.Scriptable;
        local os_clock_ret = os.clock();
        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();
        local u23 = MouseLocation.X / ViewportSize.X;
        local u24 = MouseLocation.Y / ViewportSize.Y;
        RunService:BindToRenderStep("MoveCameraTitle", Enum.RenderPriority.Camera.Value + 10, function(p25)

            local v26 = os.clock() - os_clock_ret;
            u22 = orbitFrame(v26);
            local v27 = 1 - 0.09999999999999998 ^ p25;
            local ViewportSize2 = workspace.CurrentCamera.ViewportSize;
            local MouseLocation2 = UserInputService:GetMouseLocation();
            local v28 = MouseLocation2.Y / ViewportSize2.Y;
            local math_lerp_ret = lerp(u23, MouseLocation2.X / ViewportSize2.X, v27);
            local math_lerp_ret2 = lerp(u24, v28, v27);
            local v29 = math_lerp_ret / 17;
            local v30 = TweenService:GetValue(math.clamp(1 - v26 / 4, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.In) * 9;
            workspace_CurrentCamera.CFrame = u22 * CFrame.Angles(-(math_lerp_ret2 / 17), -v29, v29 / 3) + Vector3.new(0, -v30, 0);
            u23 = math_lerp_ret;
            u24 = math_lerp_ret2;
        end);
    end;

    local function enterTheThing()

        local workspace_CurrentCamera = workspace.CurrentCamera;
        local TweenInfo_new_ret = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In);
        local Sound = Instance.new("Sound", Frame);
        Sound.SoundId = "rbxassetid://8028069841";
        Sound.Looped = true;
        Sound:Play();
        Sound.Volume = 0;
        game.Debris:AddItem(Sound, 1.2);
        game.TweenService:Create(Sound, TweenInfo_new_ret, {
            Volume = SettingValue and 0.1 or 0.2
        }):Play();

        for _, v in u4 do
            game.TweenService:Create(v, TweenInfo_new_ret, {
                ImageTransparency = SettingValue and 0.8 or 0.1
            }):Play();
        end;

        task.wait(1.2);
        if u1.IsFinished then return end;
        local v31 = muters;

        for _, descendant in game.SoundService:GetDescendants() do
            if descendant:IsA("SoundGroup") then
                local v32 = script.SoundGroupMuter:Clone();
                v32.Parent = descendant;
                table.insert(v31, v32);
            end;
        end;

        Frame.BackgroundTransparency = 0;
        Frame.BackgroundColor3 = Color3.new(0, 0, 0);
        RunService:UnbindFromRenderStep("TitleNoise");
        RunService:UnbindFromRenderStep("MoveCameraTitle");
        RunService:UnbindFromRenderStep("MoveTitleImage");

        for _, v in u4 do
            v:Destroy();
        end;

        Title:Destroy();
        PressToContinue:Destroy();
        LocalPlayer.PlayerGui.MainUI.Enabled = true;
        LocalPlayer.PlayerGui.TemporaryUI.Enabled = true;
        task.wait(1.9);
        if u1.IsFinished then return end;
        task.wait(0.1);

        if not SettingValue then
            local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting);
            ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1);
            ColorCorrectionEffect.Brightness = 0.5;
            ColorCorrectionEffect.Contrast = 0.1;
            ColorCorrectionEffect.Saturation = 0;
            game.Debris:AddItem(ColorCorrectionEffect, 2);
            TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Brightness = 0,
                Contrast = 0
            }):Play();
            local Sound2 = Instance.new("Sound", LocalPlayer);
            Sound2.SoundId = "rbxassetid://87154692307900";
            Sound2.Looped = false;
            Sound2.Volume = 1;
            Sound2:Play();
            Sound2.Ended:Once(function()

                Sound2:Destroy();
            end);
        end;

        for _, v in v31 do
            v:Destroy();
        end;

        workspace_CurrentCamera.CameraType = Enum.CameraType.Custom;
        local v33 = SettingValue and 0.75 or 0.35;
        local TweenInfo_new_ret2 = TweenInfo.new(v33, Enum.EasingStyle.Sine, Enum.EasingDirection.Out);

        if SettingValue then
            TweenService:Create(Frame, TweenInfo_new_ret2, {
                BackgroundTransparency = 1
            }):Play();
        else
            Frame.Visible = false;

            for _, v in { 0, 1 } do
                local Frame2 = Instance.new("Frame");
                Frame2.BackgroundColor3 = Color3.fromRGB(0, 0, 0);
                Frame2.AnchorPoint = Vector2.new(0.5, v);
                Frame2.Position = UDim2.fromScale(0.5, v);
                Frame2.Size = UDim2.fromScale(1, 0.5);
                Frame2.Parent = u3;
                TweenService:Create(Frame2, TweenInfo_new_ret2, {
                    Size = UDim2.fromScale(1, 0)
                }):Play();
            end;
        end;

        game.Debris:AddItem(u3, v33);
        u1.IsFinished = true;
        u1:Stop(true);
    end;

    LocalPlayer.PlayerGui.MainUI.Enabled = false;
    LocalPlayer.PlayerGui.TemporaryUI.Enabled = false;
    local Random_new_ret = Random.new();
    local u34 = 0;
    RunService:BindToRenderStep("TitleNoise", 1, function()

        if (SettingValue and 0.5 or 0.008333333333333333) < os.clock() - u34 then
            for _, v in u4 do
                v.Position = UDim2.fromScale(Random_new_ret:NextNumber(-0.5, 0.5), Random_new_ret:NextNumber(-0.5, 0.5));
            end;

            u34 = os.clock();
        end;
    end);
    bindCamera();
    task.wait(0.5);
    if u1.IsFinished then return end;
    fadeFromBlack();
    task.wait(1.5);
    if u1.IsFinished then return end;
    fadeInTitle();
    task.wait(1);
    if u1.IsFinished then return end;
    local u35 = true;
    local u36 = nil;
    u36 = UserInputService.InputBegan:Connect(function()

        if u35 then
            u36:Disconnect();
            u35 = false;
            enterTheThing();
        end;
    end);
    table.insert(links,u36);
end;

return u1;
]==========],{"6378:4067474609","14463:2674173208","14538:1850781537"})
add([==========[
ReplicatedFirst/Loading]==========],[==========[
--!strict
--!optimize 2

--// services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local FastData: any = require(ReplicatedStorage:WaitForChild("CoreLoader"):WaitForChild("FastData")) -- this is the new module i added, uhm it comes from O(1), expect to see it literally everywhere on the engine since it's so much usable

local localPlayer = Players.LocalPlayer
local loadingGui = script:WaitForChild("LoadingGui")
local mainFrame = loadingGui:WaitForChild("LoadingScreen"):WaitForChild("Main")

local percentLabel = mainFrame:WaitForChild("Percent") :: TextLabel
local infoLabel = mainFrame:WaitForChild("Information") :: TextLabel
local warningLabel = mainFrame:FindFirstChild("Warning") :: TextLabel?
local background = mainFrame:WaitForChild("Background") :: ImageLabel
local gradient = mainFrame:WaitForChild("Gradient") :: UIGradient
local skipButton = mainFrame:FindFirstChild("Skip") :: TextButton?

local barTrack = mainFrame:FindFirstChild("ProgressBarTrack")
local barFill = barTrack and barTrack:FindFirstChild("ProgressBarFill") :: Frame?
local runnerIcon = barFill and barFill:FindFirstChild("RunnerIcon") :: ImageLabel?

loadingGui.Parent = localPlayer:WaitForChild("PlayerGui")
mainFrame.BackgroundColor3 = Color3.new(0, 0, 0)
mainFrame.BackgroundTransparency = 0
task.spawn(function()
    pcall(function()
        local title = script:WaitForChild("TitleScreen", 5)
        if title then
            game:GetService("ContentProvider"):PreloadAsync({title.TitleUI, "rbxassetid://8028069841", "rbxassetid://87154692307900"})
        end
    end)
end)
background.ImageTransparency = 1

if skipButton then
	skipButton.Visible = false
end

local imageArrayModule = ReplicatedFirst:WaitForChild("Loading"):FindFirstChild("ImageArray")
if imageArrayModule then
	local images: any = require(imageArrayModule)
	if type(images) == "table" and #images > 0 then
		background.Image = images[math.random(1, #images)]
	end
end

TweenService:Create(background, TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
	ImageTransparency = 0
}):Play()

local loadingFinished: boolean = false
local currentProgress: number = 0
local targetProgress: number = 0
local runnerTimeCounter: number = 0

local renderConnection: RBXScriptConnection
renderConnection = RunService.RenderStepped:Connect(function(deltaTime: number)
	if loadingFinished then
		return
	end

	currentProgress = currentProgress + (targetProgress - currentProgress) * (deltaTime * 10)
	if math.abs(targetProgress - currentProgress) < 0.001 then
		currentProgress = targetProgress
	end

	local displayPercent = math.clamp(currentProgress, 0, 1) * 100 + 0.5
	percentLabel.Text = string.format("%d%%", math.floor(displayPercent))

	if barFill then
		barFill.Size = UDim2.fromScale(math.clamp(currentProgress, 0, 1), 1)
	end

	if runnerIcon and runnerIcon.Parent then
		runnerTimeCounter = runnerTimeCounter + (deltaTime * 7.5)
		local bobbing = math.sin(runnerTimeCounter) * 3
		runnerIcon.Rotation = math.sin(runnerTimeCounter / 2) * 3
		runnerIcon.Position = UDim2.new(1, 0, 0.5, -18 + bobbing)
	end
end)

local currentStatus: string = ""
local statusTimerThread: thread? = nil

local function updateStatus(text: string)
	if statusTimerThread then
		task.cancel(statusTimerThread)
	end
	currentStatus = text
	infoLabel.Text = text

	statusTimerThread = task.spawn(function()
		local elapsed = 0
		while true do
			elapsed = elapsed + task.wait(0.1)
			infoLabel.Text = string.format("%s (%.1fs)", currentStatus, elapsed)
		end
	end)
end

targetProgress = 0.2
updateStatus("Awaiting game environment to load...")
if not game:IsLoaded() then
	game.Loaded:Wait()
end

targetProgress = 0.3
local DataHandlerRS = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("DataHandler") :: ModuleScript
local DataHandler: any = (require :: any)(DataHandlerRS)

targetProgress = 0.4
updateStatus("Awaiting server to load...")
while workspace:GetAttribute("ServerLoaded") ~= true do
	task.wait(0.1)
end

targetProgress = 0.7
updateStatus("Retrieving player profile...")
DataHandler:Get()

targetProgress = 0.95
updateStatus("Starting game systems...")
local InitializerRS = ReplicatedStorage:WaitForChild("Initializer") :: ModuleScript
local Initializer: any = (require :: any)(InitializerRS)
Initializer:Initialize()

if not Initializer.Loaded then
	repeat task.wait(0.1) until Initializer.Loaded
end

updateStatus("Finalizing setup...")
task.wait(0.15)

targetProgress = 1
loadingFinished = true

if barFill then barFill.Size = UDim2.fromScale(1, 1) end
percentLabel.Text = "100%"

if statusTimerThread then
	task.cancel(statusTimerThread)
end

if renderConnection then
	renderConnection:Disconnect()
end


local outroTweenInfo = TweenInfo.new(.666)
for _, element in {percentLabel, infoLabel, warningLabel, skipButton, barTrack, barFill, runnerIcon} do
    if element then
        local goals = {BackgroundTransparency = 1}
        if element:IsA("TextLabel") or element:IsA("TextButton") then goals.TextTransparency = 1 end
        if element:IsA("ImageLabel") or element:IsA("ImageButton") then goals.ImageTransparency = 1 end
        if element:IsA("TextLabel") or element:IsA("TextButton") or element:IsA("ImageLabel") or element:IsA("ImageButton") or element:IsA("Frame") then
            TweenService:Create(element, outroTweenInfo, goals):Play()
        end
    end
end
local stroke = percentLabel:FindFirstChild("UIStroke")
if stroke then
    TweenService:Create(stroke, outroTweenInfo, {Transparency = 1}):Play()
    TweenService:Create(stroke, TweenInfo.new(2), {Thickness = 20}):Play()
end
TweenService:Create(percentLabel, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
TweenService:Create(gradient, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromScale(1, 1.15)}):Play()
local title
local titleOk, titleError = pcall(function()
    title = require(script.TitleScreen)
    title.OnCoverReady = function() loadingGui.Enabled = false end
    title:Init()
    while not title.IsFinished do RunService.Heartbeat:Wait() end
end)
if not titleOk then
    if title then pcall(function() title:Stop() end) end
    warn("[Title screen] " .. tostring(titleError))
end
if title then title.OnCoverReady = nil end
if loadingGui.Enabled then
    TweenService:Create(background, outroTweenInfo, {ImageTransparency = 1}):Play()
    local finalTween = TweenService:Create(mainFrame, TweenInfo.new(.75), {BackgroundTransparency = 1})
    finalTween:Play()
    finalTween.Completed:Wait()
end
FastData.DeepWipe({gui = loadingGui, threads = {statusTimerThread}})
if loadingGui and loadingGui.Parent then loadingGui:Destroy() end
]==========],{"6168:3678960700","6391:333707100","6909:1957546704"})
add([==========[
ReplicatedStorage/Modules/Util]==========],repairUtil,{"72112:4064486919","72385:4265889361"})
add([==========[
ReplicatedStorage/Assets/Killers/Slasher/Behavior]==========],repairSlasher,{"46508:330590646","46931:2819785751"})
add([==========[
ServerStorage/Assets/Killers/Slasher/Behavior]==========],repairSlasher,{"46392:1672056154","46815:1400698683"})
local supportSource=[==========[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Cleanup = {}
local links = {}
local playerLinks = {}
local started = false
local function force(name)
    if workspace:GetAttribute(name) ~= true then workspace:SetAttribute(name, true) end
end
function Cleanup.Normalize(data)
    local equipped = data:FindFirstChild("Equipped")
    local killer = equipped and equipped:FindFirstChild("Killer")
    if killer and killer:IsA("StringValue") and killer.Value == "Jason" then killer.Value = "Slasher" end
end
local function added(player)
    task.spawn(function()
        local data = player:WaitForChild("PlayerData", 60)
        if not data or player.Parent ~= Players then return end
        Cleanup.Normalize(data)
        local list = {}
        playerLinks[player] = list
        local bound = {}
        local function watch(value)
            if value.Name == "Killer" and value:IsA("StringValue") and value.Parent and value.Parent.Name == "Equipped" and not bound[value] then
                bound[value] = true
                table.insert(list, value.Changed:Connect(function() Cleanup.Normalize(data) end))
            end
        end
        for _, value in data:GetDescendants() do watch(value) end
        table.insert(list, data.DescendantAdded:Connect(function(value) watch(value); Cleanup.Normalize(data) end))
    end)
end
function Cleanup.Start()
    if started or not RunService:IsServer() then return end
    started = true
    for _, name in {"NoTimer", "FriendlyFire"} do
        force(name)
        table.insert(links, workspace:GetAttributeChangedSignal(name):Connect(function() force(name) end))
    end
    table.insert(links, Players.PlayerAdded:Connect(added))
    table.insert(links, Players.PlayerRemoving:Connect(function(player)
        for _, link in playerLinks[player] or {} do link:Disconnect() end
        playerLinks[player] = nil
    end))
    for _, player in Players:GetPlayers() do added(player) end
end
function Cleanup.Destroy()
    for _, link in links do link:Disconnect() end
    for _, list in playerLinks do for _, link in list do link:Disconnect() end end
    table.clear(links)
    table.clear(playerLinks)
    started = false
end
return Cleanup
]==========]
local cameraSource=[==========[
if not game:GetService("RunService"):IsClient() then return {} end
local RunService = game:GetService("RunService")
local Offsets = {}
local connection
local humanoid
local active = false
function Offsets.Destroy()
    if connection then connection:Disconnect(); connection = nil end
    if active and humanoid and humanoid.Parent then humanoid.CameraOffset = Vector3.zero end
    active = false
    humanoid = nil
end
function Offsets.Start()
    Offsets.Destroy()
    local player = game:GetService("Players").LocalPlayer
    local character = player.Character
    if not character then return end
    humanoid = character:FindFirstChildOfClass("Humanoid")
    connection = RunService.RenderStepped:Connect(function()
        if player.Character ~= character or not character.Parent then Offsets.Destroy(); return end
        humanoid = humanoid and humanoid.Parent and humanoid or character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        local folder = character:FindFirstChild("CameraOffsetMultipliers")
        local total = Vector3.zero
        local any = false
        for _, value in folder and folder:GetChildren() or {} do
            if value:IsA("Vector3Value") then total += value.Value; any = true end
        end
        if any then
            active = true
            humanoid.CameraOffset = total
        elseif active then
            active = false
            humanoid.CameraOffset = Vector3.zero
        end
    end)
end
return Offsets
]==========]
local core=assert(find("ServerScriptService/Server/Systems/Core"),"Core systems missing")
local support=core:FindFirstChild("PrebalanceCleanup")
assert(not support or support.Source==supportSource,"PrebalanceCleanup has unsupported edits. Nothing changed.")
local cameraParent=assert(find("ReplicatedStorage/Systems/Character/Game"),"Character systems missing")
local camera=cameraParent:FindFirstChild("AzureCameraOffsets")
assert(not camera or camera.Source==cameraSource,"AzureCameraOffsets has unsupported edits. Nothing changed.")
assert(find("ReplicatedStorage/Assets/Killers/Slasher"),"Slasher is required as the fallback for saved Jason equipment.")
local removals={}
for _,path in {
 "ReplicatedStorage/Assets/Killers/Jason","ServerStorage/Assets/Killers/Jason",
 "ReplicatedStorage/Assets/Skins/Killers/Jason","ServerStorage/Assets/Skins/Killers/Jason",
 "ServerStorage/Assets/Rigs/Killers/Jason",
 "ServerScriptService/Server/Systems/Data/PlayerData/Template/Favorites/Skins/Jason",
}do local object=find(path);if object then table.insert(removals,{path=path,target=object,destination=object.Parent})end end
local complete=support~=nil and camera~=nil and #removals==0
for _,item in changes do complete=complete and item.before==item.after end
if complete then print("Prebalance cleanup already installed.");return end
local backup=Instance.new("Folder");backup.Name="PrebalanceCleanupBackup_"..os.time()
local function ref(parent,name,value)local object=Instance.new("ObjectValue");object.Name=name;object.Value=value;object.Parent=parent end
local sources=Instance.new("Folder");sources.Name="Sources";sources.Parent=backup
for i,item in changes do
 local record=Instance.new("StringValue");record.Name="Source_"..i;record.Value=item.before;record.Parent=sources
 ref(record,"Target",item.target)
 local after=Instance.new("StringValue");after.Name="Installed";after.Value=item.after;after.Parent=record
end
local assets=Instance.new("Folder");assets.Name="Assets";assets.Parent=backup
for i,item in removals do
 local record=Instance.new("Folder");record.Name="Asset_"..i;record.Parent=assets
 ref(record,"OriginalParent",item.destination);ref(record,"Target",item.target)
 item.record=record
end
local newSupport
if not support then newSupport=Instance.new("ModuleScript");newSupport.Name="PrebalanceCleanup";newSupport.Source=supportSource end
if newSupport then ref(backup,"AddedSupport",newSupport)end
local newCamera
if not camera then newCamera=Instance.new("ModuleScript");newCamera.Name="AzureCameraOffsets";newCamera.Source=cameraSource end
if newCamera then ref(backup,"AddedCamera",newCamera)end
backup.Parent=storage
local ok,err=xpcall(function()
 for _,item in changes do item.target.Source=item.after end
 for _,item in removals do item.target.Parent=item.record end
 if newSupport then newSupport.Parent=core end
 if newCamera then newCamera.Parent=cameraParent end
end,debug.traceback)
if not ok then
 local restored=true
 for _,item in changes do if not pcall(function()item.target.Source=item.before end)then restored=false end end
 for _,item in removals do item.target.Parent=item.destination end
 if newSupport then newSupport:Destroy()end
 if newCamera then newCamera:Destroy()end
 if restored then backup:Destroy()end
 error("Cleanup install rolled back: "..tostring(err)..(restored and ""or" | Source backup retained."))
end
print("Cleanup installed. Save and restart Play. Backup: "..backup:GetFullName())
