
local writes=0
local failAt=nil
local function copy(t)local out={};for k,v in pairs(t)do out[k]=v end;return out end
local Methods={}
local mt={}
function mt.__index(self,k)
 if Methods[k]then return Methods[k] end
 if k=="Parent"then return self._parent end
 local value=self._props[k]
 if value~=nil then return value end
 return self:FindFirstChild(k)
end
function mt.__newindex(self,k,v)
 if k=="Parent"then
  if self._parent then local old=self._parent._children;local i=table.find(old,self);if i then table.remove(old,i)end end
  rawset(self,"_parent",v);if v then table.insert(v._children,self)end
 else
  if k=="Source"then writes+=1;if failAt==writes then error("Injected Source write failure")end end
  self._props[k]=v
 end
end
local Instance={}
function Instance.new(class,parent)
 local self=setmetatable({_props={ClassName=class,Name=class},_children={},_attrs={}},mt)
 if parent then self.Parent=parent end
 return self
end
function Methods:IsA(class)
 return self.ClassName==class or class=="LuaSourceContainer"and(self.ClassName=="Script"or self.ClassName=="ModuleScript"or self.ClassName=="LocalScript")or class=="BasePart"and(self.ClassName=="Part"or self.ClassName=="MeshPart")
end
function Methods:FindFirstChild(name,recursive)
 for _,child in ipairs(self._children)do if child.Name==name then return child end end
 if recursive then for _,child in ipairs(self._children)do local found=child:FindFirstChild(name,true);if found then return found end end end
end
function Methods:FindFirstChildOfClass(class)for _,child in ipairs(self._children)do if child:IsA(class)then return child end end end
function Methods:GetChildren()return table.clone(self._children)end
function Methods:GetDescendants()local out={};for _,child in ipairs(self._children)do table.insert(out,child);for _,desc in ipairs(child:GetDescendants())do table.insert(out,desc)end end;return out end
function Methods:SetAttribute(k,v)self._attrs[k]=v end
function Methods:GetAttribute(k)return self._attrs[k]end
function Methods:Clone()
 local object=Instance.new(self.ClassName);object._props=copy(self._props);object._attrs=copy(self._attrs)
 for _,child in ipairs(self._children)do child:Clone().Parent=object end
 return object
end
function Methods:Destroy()self.Parent=nil;self.Destroyed=true;for _,child in ipairs(self:GetChildren())do child:Destroy()end end
function Methods:GetFullName()return (self.Parent and self.Parent:GetFullName().."."or "")..self.Name end
local game,workspace
local function child(parent,name,class)local o=Instance.new(class or "Folder");o.Name=name;o.Parent=parent;return o end
local function fresh()
 writes=0;failAt=nil
 game=Instance.new("DataModel");workspace=child(game,"Workspace","Workspace")
 local rep=child(game,"ReplicatedStorage");local assets=child(rep,"Assets");local survivors=child(assets,"Survivors")
 local modules=child(rep,"Modules");local statuses=child(modules,"StatusEffects");local misc=child(modules,"Misc")
 for _,name in {"Actors","Util","Statuses","Network","Sounds"}do child(modules,name,"ModuleScript")end
 for _,name in {"Maid","Trove"}do child(misc,name,"ModuleScript")end
 child(game,"ServerStorage")
 function game:GetService(name)
  if name=="RunService"then return {IsStudio=function()return true end,IsRunning=function()return false end}end
  if name=="ChangeHistoryService"then return {SetWaypoint=function()end}end
  return self:FindFirstChild(name)
 end
 return survivors,statuses
end

local nativeTypeof=typeof
local function typeof(value)if type(value)=="table"and value._cf then return "CFrame"end;if type(value)=="table"and value._props then return "Instance"end;return nativeTypeof(value)end
local function signal()
 local entries={}
 return {Connect=function(_,callback)
  local object={Active=true};function object:Disconnect()self.Active=false end
  table.insert(entries,{object,callback});return object
 end,Fire=function(_,...)
  for _,entry in table.clone(entries)do if entry[1].Active then entry[2](...)end end
 end,Count=function()local n=0;for _,entry in entries do if entry[1].Active then n+=1 end end;return n end}
end




local function put(path,class)
 local object=game;local parts=string.split(path,"/")
 for i,name in parts do object=object:FindFirstChild(name)or child(object,name,i==#parts and(class or "Folder")or "Folder")end
 return object
end
local originals={}
local function setup()
 fresh();originals={}
 put("ServerScriptService/Server/Systems/Core")
 put("ReplicatedStorage/Systems/Character/Game")
 for _,path in {"ReplicatedStorage/Assets/Killers/Jason","ReplicatedStorage/Assets/Skins/Killers/Jason","ServerStorage/Assets/Killers/Jason","ServerStorage/Assets/Skins/Killers/Jason"}do originals[path]=put(path)end
 put("ReplicatedStorage/Assets/Killers/Slasher")
 local commands=put("ServerScriptService/Server/Modules/Commands")
 for _,name in {"ForceNextMap","ForceNextGamemode","ForceNextKiller","ForceRoundEnd","ForceIntermissionEnd","ToggleMapVoting","MaxKillerCap","ToggleTimer","ToggleFriendlyFire"}do
  local object=child(commands,name,"ModuleScript");object.Source="original command "..name
 end
 for _,path in {"ReplicatedStorage/Systems/Player/Game/DeathFlow","ServerScriptService/Server/Systems/Core/DeathLifecycle"}do local object=put(path,"ModuleScript");object.Source="death choices stay"end
 local object=put([==========[
ReplicatedStorage/Systems/Player/UI/Menus/ModPanel]==========],"ModuleScript");object.Source=[==========[
local t1 = {}
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getGroupRank() -- line: 9
	-- upvalues: Players (copy)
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
		pcall(function() -- line: 20
			-- upvalues: n1 (ref), LocalPlayer (copy)
			n1 = LocalPlayer:GetRankInGroup(game.CreatorId)
		end)
	end

	return n1
end
local function checkVIPOwner() -- line: 28
	-- upvalues: Players (copy)
	local LocalPlayer = Players.LocalPlayer

	return workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
end

function t1.Start(_) -- line: 34
	-- upvalues: ReplicatedStorage (copy), t1 (copy), Players (copy), getGroupRank (copy), UserInputService (copy)
	local Initializer = require(ReplicatedStorage.Initializer)
	local Network = require(ReplicatedStorage.Modules.Network)

	t1.ModMenu = Initializer.PlayerSystems.SidebarHandler:CreateSidebarMenu("ModPanel", script.ModScreen)

	local Contents = t1.ModMenu.Menu.ModContainer.Contents
	local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations)
	local Templates = ReplicatedStorage.Systems.Player.UI.Menus.Settings.Templates
	local Templates2 = script.Templates

	task.spawn(function() -- line: 51
		-- upvalues: Players (copy), getGroupRank (copy), GroupRankTranslations (copy), Templates2 (copy), Contents (copy), ReplicatedStorage (copy), Templates (copy), Network (copy), t1 (copy), UserInputService (copy)
		local LocalPlayer = Players.LocalPlayer
		local v18 = workspace:GetAttribute("Testing") == true or workspace:GetAttribute("ServerOwnerID") == LocalPlayer.UserId
		local v19 = getGroupRank()

		local function createCommandUI(p2) -- line: 57
			-- upvalues: v18 (copy), GroupRankTranslations (copy), v19 (copy), Templates2 (copy), Contents (copy), ReplicatedStorage (copy), Players (copy), Templates (copy), Network (copy)
			if p2.RequiredRank and ((not v18 or not p2.AllowedInVIP) and (GroupRankTranslations[p2.RequiredRank] or (tonumber(p2.RequiredRank) or 255)) > v19) then
				return
			end

			local clone = Templates2.Command:Clone()

			clone.Title.Visible = p2.Title ~= nil and p2.Title ~= false
			clone.Title.Text = tostring(p2.Title)
			clone.LayoutOrder = tonumber(p2.LayoutOrder) or 0
			clone.ZIndex = 1
			clone.Parent = Contents

			if p2.DisplayedAttribute then
				clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				workspace:GetAttributeChangedSignal((tostring(p2.DisplayedAttribute))):Connect(function() -- line: 79
					-- upvalues: clone (copy), p2 (copy)
					clone.Title.Text = `{ tostring(p2.Title) } (Currently: { tostring(workspace:GetAttribute(p2.DisplayedAttribute) or (p2.DisplayedAttributeDefault or "false")) })`
				end)
			end

			local t2 = {}
			local t3 = {}

			local function resetParamsToDefault() -- line: 86
				-- upvalues: p2 (copy), t2 (copy), t3 (copy)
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
							local function updateOptions() -- line: 127
								-- upvalues: v (copy), Players (copy), v36 (copy)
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
							local v43 = require(v42):CreateSettingUI(v36, clone2, function(p3) -- line: 147
								-- upvalues: t2 (copy), k (copy), p2 (copy), ReplicatedStorage (copy), p2 (copy), resetParamsToDefault (copy)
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
			clone.Execute.Activated:Connect(function() -- line: 162
				-- upvalues: Network (copy), p2 (copy), t2 (copy), Sounds (copy), p2 (copy), resetParamsToDefault (copy)
				Network:FireServerConnection("ExecuteCommand", "REMOTE_EVENT", p2.Name, unpack(t2))
				Sounds:Play("switch")

				if p2.ResetOnExecution then
					resetParamsToDefault()
				end
			end)
			clone.Execute.MouseEnter:Connect(function() -- line: 167
				-- upvalues: Sounds (copy)
				Sounds:Play("hover")
			end)
			clone.Execute.MouseLeave:Connect(function() -- line: 168
				-- upvalues: Sounds (copy)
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
			UserInputService.InputBegan:Connect(function(input, gameProcessed) -- line: 197
				-- upvalues: t1 (copy)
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

]==========]
 local object=put([==========[
ReplicatedStorage/Systems/Player/UI/Menus/Achievements]==========],"ModuleScript");object.Source=[==========[
local t1 = {}
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)

function t1.Start(_) -- line: 5
	-- upvalues: DataHandler (copy), t1 (copy)
	task.spawn(function() -- line: 7
		-- upvalues: DataHandler (copy), t1 (copy)
		local LocalPlayer = game.Players.LocalPlayer
		local Achievements = DataHandler:Get():WaitForChild("Achievements")
		local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
		local Util = require(game.ReplicatedStorage.Modules.Util)

		t1.AchievementsMenu = require(game.ReplicatedStorage.Initializer).PlayerSystems.SidebarHandler:CreateSidebarMenu("Achievements", script.AchievementsScreen)

		local AchievementsContainer = t1.AchievementsMenu.Menu.AchievementsContainer
		local Contents = AchievementsContainer.Contents
		local Templates = script.Templates
		local n1 = 0
		local n2 = 0
		local n3 = 0

		local function updateAchievementHeader() -- line: 28
			-- upvalues: AchievementsContainer (copy), n1 (ref), n3 (ref), n2 (ref)
			AchievementsContainer.MainTitle.Title.Text = `Achievements -- { n1 }/{ n3 }{ n2 > 0 and ` (+{ n1 })` or "" } Unlocked`
		end

		local u15 = nil

		local function createTab(p2, p3) -- line: 34
			-- upvalues: AchievementsContainer (copy), u15 (ref), Contents (copy)
			local clone = script.Templates.TabButton:Clone()

			clone.Name = p2
			clone.LayoutOrder = p3
			clone.Inverted.ImageTransparency = p2 ~= "All" and 1 or 0
			clone.Title.TextColor3 = p2 == "All" and Color3.new() or Color3.new(1, 1, 1)
			clone.Title.Text = p2
			clone.Parent = AchievementsContainer.Tabs
			clone.MouseButton1Click:Connect(function() -- line: 45
				-- upvalues: u15 (ref), clone (copy), Contents (copy), p2 (copy)
				if u15 then
					game.TweenService:Create(u15.Inverted, TweenInfo.new(0.3), {
						ImageTransparency = 1
					}):Play()
					game.TweenService:Create(u15.Title, TweenInfo.new(0.3), {
						TextColor3 = Color3.new(1, 1, 1)
					}):Play()
				end

				u15 = clone
				game.TweenService:Create(clone.Inverted, TweenInfo.new(0.3), {
					ImageTransparency = 0
				}):Play()
				game.TweenService:Create(clone.Title, TweenInfo.new(0.3), {
					TextColor3 = Color3.new()
				}):Play()

				for _, child in pairs(Contents:GetChildren()) do
					if child:IsA("GuiObject") then
						child.Visible = p2 == "All" or child:GetAttribute("BranchName") == p2
					end
				end
			end)

			return clone
		end

		u15 = createTab("All", 0)

		local Achievements2 = require(game.ReplicatedStorage.Modules.Schematics.Achievements)

		for k, v in pairs(Achievements2) do
			local k2 = Achievements:WaitForChild(k, 5)

			if k2 then
				local v21 = (tonumber(v.LayoutOrder) or 1) * 1000
				local clone = Templates.Seperator:Clone()

				clone.Name = k
				clone.LayoutOrder = v21
				clone.Title.Text = v.Title or k
				clone.Parent = Contents
				clone:SetAttribute("BranchName", k)
				createTab(k, v21).Title.Text = clone.Title.Text

				for k3, v2 in pairs(v.Achievements or {}) do
					local k3_2 = k2:WaitForChild(k3, 5)

					if k3_2 then
						local clone2 = Templates.Achievement:Clone()

						clone2.Name = k3
						clone2.LayoutOrder = v21 + (tonumber(v2.LayoutOrder) or 1)
						clone2.Title.Text = v2.Title or k3
						clone2.Description.Text = tostring(v2.Description)
						clone2.Icon.Image = tostring(v2.Icon)
						clone2.Visible = v2.Hidden
						clone2.Parent = Contents
						clone2:SetAttribute("BranchName", k)
						n3 += 1

						if v2.RewardType then
							if v2.RewardType == "Currency" then
								clone2.RewardOverlay.RewardTitle.Text = `+ { v2.Amount and tostring(Util:ToCommas(v2.Amount)) or "???" }$`
							elseif v2.RewardType == "Emote" or v2.RewardType == "Skin" then
								local t2 = {}

								for _, v3 in pairs(v2.Emotes or {}) do
									table.insert(t2, `{ v3:gsub("(%l)(%u)", "%1 %2") } (Emote)`)
								end

								for _, v4 in pairs(v2.Skins or {}) do
									table.insert(t2, `{ v4:gsub("(%l)(%u)", "%1 %2") } (Skin)`)
								end

								if v2.Skin then
									table.insert(t2, `{ v2.Skin:gsub("(%l)(%u)", "%1 %2") } (Skin)`)
								end

								if v2.Emote then
									table.insert(t2, `{ v2.Emote:gsub("(%l)(%u)", "%1 %2") } (Emote)`)
								end

								clone2.RewardOverlay.RewardTitle.Text = table.concat(t2, " + ")
							end

							clone2.MouseEnter:Connect(function() -- line: 120
								-- upvalues: Sounds (copy), clone2 (copy)
								Sounds:Play("hover")
								clone2.RewardOverlay.Visible = true
							end)
							clone2.MouseLeave:Connect(function() -- line: 121
								-- upvalues: Sounds (copy), clone2 (copy)
								Sounds:Play("hoverEnd")
								clone2.RewardOverlay.Visible = false
							end)
						else
							clone2.RewardOverlay:Destroy()
						end

						local function markAsCompleted() -- line: 127
							-- upvalues: clone2 (copy), v2 (copy), n2 (ref), n1 (ref), AchievementsContainer (copy), n3 (ref)
							local IncompleteOverlay = clone2:FindFirstChild("IncompleteOverlay")

							if IncompleteOverlay then
								IncompleteOverlay:Destroy()

								if v2.Hidden then
									clone2.Visible = true
									n2 += 1
								else
									n1 += 1
								end

								AchievementsContainer.MainTitle.Title.Text = `Achievements -- { n1 }/{ n3 }{ n2 > 0 and ` (+{ n1 })` or "" } Unlocked`
							end
						end
						local function updateProgress() -- line: 137
							-- upvalues: k3_2 (copy), clone2 (copy), v2 (copy), n2 (ref), n1 (ref), AchievementsContainer (copy), n3 (ref), LocalPlayer (copy)
							if k3_2:IsA("BoolValue") then
								clone2.Progress.Visible = false
								clone2.ProgressBar.Visible = false

								if k3_2.Value then
									local IncompleteOverlay = clone2:FindFirstChild("IncompleteOverlay")

									if IncompleteOverlay then
										IncompleteOverlay:Destroy()

										if v2.Hidden then
											clone2.Visible = true
											n2 += 1
										else
											n1 += 1
										end

										AchievementsContainer.MainTitle.Title.Text = `Achievements -- { n1 }/{ n3 }{ n2 > 0 and ` (+{ n1 })` or "" } Unlocked`

										return
									end
								end
							elseif k3_2:IsA("IntValue") and v2.Requirement then
								local v39 = typeof(v2.Requirement) == "function" and v2.Requirement(LocalPlayer) or v2.Requirement
								local v40 = math.clamp(k3_2.Value / v39, 0, 1)
								local v41 = if v40 ~= 0 then 1 / v40 else 0

								clone2.ProgressBar.Clipping.Size = UDim2.fromScale(v40, 1)
								clone2.ProgressBar.Clipping.Top.Size = UDim2.fromScale(v41, 1)
								clone2.Progress.Text = `{ math.round((math.clamp(k3_2.Value, 0, v39))) }/{ math.round(v39) }`

								if v39 <= k3_2.Value then
									local IncompleteOverlay = clone2:FindFirstChild("IncompleteOverlay")

									if IncompleteOverlay then
										IncompleteOverlay:Destroy()

										if v2.Hidden then
											clone2.Visible = true
											n2 += 1
										else
											n1 += 1
										end

										AchievementsContainer.MainTitle.Title.Text = `Achievements -- { n1 }/{ n3 }{ n2 > 0 and ` (+{ n1 })` or "" } Unlocked`
									end
								end
							end
						end

						k3_2:GetPropertyChangedSignal("Value"):Connect(updateProgress)
						updateProgress()
						task.wait()
					end
				end
			end
		end

		AchievementsContainer.MainTitle.Title.Text = `Achievements -- { n1 }/{ n3 }{ n2 > 0 and ` (+{ n1 })` or "" } Unlocked`
	end)
end

return t1
]==========]
 local object=put([==========[
ReplicatedStorage/Systems/Player/UI/Menus/Quests]==========],"ModuleScript");object.Source=[==========[
local ReplicatedStorage = game:GetService("ReplicatedStorage")

game:GetService("TweenService")

local Players = game:GetService("Players")

require(ReplicatedStorage.Modules.Misc.Trove)
require(ReplicatedStorage.Packages.tree)
require(ReplicatedStorage.Modules.Network)

local Icon = require(ReplicatedStorage.Modules.Icon)
local Sounds = require(ReplicatedStorage.Modules.Sounds)
local Basement = require(ReplicatedStorage.Assets.LocationPOI.POIs.Basement)
local Lighting = require(ReplicatedStorage.Modules.Schematics.Lighting)
local cFrame = CFrame.new(-3540.639, -391.125, 304.59)
local BasementEntrance = workspace.Map.POIs.BasementEntrance

return {
	__isHidden = false,
	__questsButton = nil,
	__basementState = true,
	__generateQuestsButton = function(p1) -- line: 25
		-- upvalues: Players (copy), Icon (copy), Basement (copy), Lighting (copy), BasementEntrance (copy), ReplicatedStorage (copy), Sounds (copy), cFrame (copy)
		p1:__clearQuestsButton()

		local LocalPlayer = Players.LocalPlayer
		local v11 = Icon.new()

		v11:setLabel("Quests")
		v11:align("Right")
		v11:setOrder(1)
		v11:bindEvent("toggled", function() -- line: 34
			-- upvalues: p1 (copy), LocalPlayer (copy), Basement (copy), Lighting (copy), BasementEntrance (copy), ReplicatedStorage (copy), Sounds (copy), cFrame (copy)
			if p1.__isHidden then
				return
			end

			local Character = LocalPlayer.Character

			if Character then
				Basement:CreateLocation()
				Lighting:SetCustomLighting(BasementEntrance.Basement.Dialog.Lighting)

				local LobbyTheme = require(ReplicatedStorage.Systems.Character.Miscellaneous.LobbyTheme):GetLobbyTheme()

				Sounds:StopTheme(LobbyTheme, 1.5)
				Sounds:PlayTheme("janeBasement")
				Character:PivotTo(cFrame)
			end

			Sounds:Play("select")
		end)
		p1.__questsButton = v11
	end,
	__clearQuestsButton = function(t1: {[any]: any}, _: boolean) -- line: 58
		if t1.__questsButton ~= nil then
			t1.__questsButton:destroy()
			t1.__questsButton = nil
		end
	end,
	__updateQuestsButtonVisibility = function(p2) -- line: 65
		if (p2.__basementState and not p2.__isHidden) == true then
			p2:__generateQuestsButton()

			return
		end

		p2:__clearQuestsButton()
	end,
	Start = function(p3) -- line: 74
		-- upvalues: Basement (copy)
		if p3.__questsButton then
			return
		end

		if workspace:GetAttribute("Testing") then
			return
		end

		p3:__generateQuestsButton()
		p3.__basementState = true
		Basement.__onStateChanged:Connect(function(b2: boolean) -- line: 87
			-- upvalues: p3 (copy)
			p3.__basementState = b2
			p3:__updateQuestsButtonVisibility()
		end)
	end,
	SetHideState = function(t2: {[any]: any}, b3: boolean) -- line: 95
		t2.__isHidden = b3
		t2:__updateQuestsButtonVisibility()
	end
}

]==========]
 local object=put([==========[
ReplicatedFirst/Loading/TitleScreen]==========],"ModuleScript");object.Source=[==========[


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
]==========]
 local object=put([==========[
ReplicatedFirst/Loading]==========],"ModuleScript");object.Source=[==========[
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

local outroTweenInfo = TweenInfo.new(0.666)
local elementsToFade: {any} = {percentLabel, infoLabel, warningLabel, skipButton, barTrack, barFill, runnerIcon}

for _, element in ipairs(elementsToFade) do
	if element then
		local goals: {[string]: any} = {}
		if element:IsA("TextLabel") or element:IsA("TextButton") then
			goals.TextTransparency = 1
			goals.BackgroundTransparency = 1
		elseif element:IsA("ImageLabel") or element:IsA("ImageButton") then
			goals.ImageTransparency = 1
			goals.BackgroundTransparency = 1
		elseif element:IsA("Frame") then
			goals.BackgroundTransparency = 1
		end

		if next(goals) then
			TweenService:Create(element, outroTweenInfo, goals):Play()
		end
	end
end

local stroke = percentLabel:FindFirstChild("UIStroke") :: UIStroke?
if stroke then
	TweenService:Create(stroke, outroTweenInfo, {Transparency = 1}):Play()
	TweenService:Create(stroke, TweenInfo.new(2), {Thickness = 20}):Play()
end

task.wait(1)

TweenService:Create(percentLabel, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
TweenService:Create(gradient, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromScale(1, 1.15)}):Play()

task.wait(0.5)

TweenService:Create(background, outroTweenInfo, {ImageTransparency = 1}):Play()
local finalTween = TweenService:Create(mainFrame, TweenInfo.new(0.75), {BackgroundTransparency = 1})
finalTween:Play()
finalTween.Completed:Wait()

local itemsToWipe = {
	gui = loadingGui,
	threads = {statusTimerThread}
}
FastData.DeepWipe(itemsToWipe)

if loadingGui and loadingGui.Parent then
	loadingGui:Destroy()
end]==========]
 local object=put([==========[
ReplicatedStorage/Modules/Util]==========],"ModuleScript");object.Source=[==========[
local t1 = {}
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local Janitor = require(game.ReplicatedStorage.Modules.Misc.Janitor) -- maid sucks
local v11 = RunService:IsClient()
local v12 = RunService:IsServer()
local Initializer = require(game.ReplicatedStorage.Initializer)
local Network = require(game.ReplicatedStorage.Modules.Network)
local Sounds = require(game.ReplicatedStorage.Modules.Sounds)
local spawn = task.spawn
local floor = math.floor
local sqrt = math.sqrt
local t2 = {
	Head = true,
	Torso = true,
	["Left Arm"] = true,
	["Left Leg"] = true,
	["Right Arm"] = true,
	["Right Leg"] = true
}

PhysicalProperties.new(0.01, 0, 0, 0, 0)

local physicalProperties = PhysicalProperties.new(0.7, 0.15, 0, 2, 2)

t1.KillerDistanceVector = Vector3.new(1, 4, 1)

function t1.RecursiveDestroy(_: {[any]: any}, t4: {[any]: any}) -- line: 43
	-- upvalues: t1 (copy)
	for _, v in pairs(t4) do
		if typeof(v) == "table" then
			t1:RecursiveDestroy(v)
		elseif typeof(v) == "Instance" then
			v:Destroy()
		end
	end
end
function t1.Lerp(_, p2, p3, p4) -- line: 53
	return p2 + (p3 - p2) * p4
end
function t1.SerializeVector(_: {[any]: any}, vector3: Vector3) -- line: 57
	local buf = buffer.create(12)
	local t6 = {
		vector3.X,
		vector3.Y,
		vector3.Z
	}

	for i, v in ipairs(t6) do
		buffer.writef32(buf, 4 * (i - 1), v)
	end

	return buf
end
function t1.DeserializeVector(_: {[any]: any}, p5: buffer) -- line: 70
	local function get(p6) -- line: 71
		-- upvalues: p5 (copy)
		return (buffer.readf32(p5, 4 * (p6 - 1)))
	end

	return (vector.create(buffer.readf32(p5, 0), buffer.readf32(p5, 4), (buffer.readf32(p5, 8))))
end
function t1.GetLocalTranslator(_) -- line: 78
	-- upvalues: Players (copy), LocalizationService (copy)
	local LocalPlayer = Players.LocalPlayer

	if not LocalPlayer then
		warn(`[{ script:GetFullName() }]: No local player found, returning...`)

		return
	end

	local ok, result = pcall(function() -- line: 85
		-- upvalues: LocalizationService (copy), LocalPlayer (copy)
		return LocalizationService:GetTranslatorForPlayer(LocalPlayer)
	end)

	if not ok then
		warn(`[{ script:GetFullName() }]: Failed to get translator for player: { LocalPlayer }, got: { result }`)

		return
	end

	return result
end
function t1.AddHitboxes(_: {[any]: any}, p8, s1: string) -- line: 97
	-- upvalues: physicalProperties (copy)
	local v55 = typeof(p8) == "table" and p8.Config or {}
	local v56 = typeof(p8) == "table" and p8.Rig or p8
	local t9 = {}

	assert(v56 and v56:IsA("Model"), "character must be a model")

	for _, v in ipairs({
		"CollisionHitbox",
		"QueryHitbox"
	}) do
		while v56:FindFirstChild(v) do
			v56[v]:Destroy()
		end
	end

	local clone = (((if not v55 then nil else (if not v55.Instances then v55.CollisionHitbox else v55.Instances.CollisionHitbox))) or game.ReplicatedStorage.Assets.Instances.CollisionHitbox):Clone()
	local v61 = clone:GetAttribute("CFrameOffset") or CFrame.new(0, 0.5, 0)

	clone.CFrame = v56.PrimaryPart.CFrame * v61
	clone.Name = "CollisionHitbox"

	local clone2 = (((if not v55 then nil else (if not v55.Instances then v55.QueryHitbox else v55.Instances.QueryHitbox))) or game.ReplicatedStorage.Assets.Instances.QueryHitbox):Clone()
	local v63 = clone:GetAttribute("CFrameOffset") or CFrame.new(0, -0.25, 0)

	clone2.CFrame = v56.PrimaryPart.CFrame * v63
	clone2.Name = "QueryHitbox"
	clone2.CanQuery = true
	clone2:SetAttribute("CFOffset", v63)

	local v64 = v56:HasTag("Replicating") and game.Players:GetPlayerFromCharacter(v56)

	for _, v in pairs({
		clone,
		clone2
	}) do
		local v67 = v == clone2 and v64
		local WeldConstraint = Instance.new("WeldConstraint")

		WeldConstraint.Enabled = not v67
		WeldConstraint.Name = "CollisionConnector"
		WeldConstraint.Parent = v
		WeldConstraint.Part1 = v
		WeldConstraint.Part0 = v56.PrimaryPart
		v.CollisionGroup = s1
		v.CustomPhysicalProperties = physicalProperties
		v.Anchored = v67
		v.Parent = v56
		t9[v.Name] = v
	end

	return t9
end
function t1.FixCharacter(_: {[any]: any}, p9, s2: string) -- line: 149
	-- upvalues: t2 (copy), physicalProperties (copy)
	local v72 = s2 or "Survivors"
	local t11 = {}

	for _, descendant in ipairs(p9:GetDescendants()) do
		if not descendant:GetAttribute("Hitbox") and descendant:IsA("BasePart") and descendant.CollisionGroup ~= "Ragdolls" then
			local v76 = (t2[descendant.Name] or p9:GetAttribute("CustomRig")) and p9 == descendant.Parent

			if v76 then
				table.insert(t11, descendant)
			end

			descendant.Anchored = false
			descendant.Massless = not v76 and descendant ~= p9.PrimaryPart

			if descendant ~= p9.PrimaryPart then
				descendant.CanCollide = false
				descendant.CanQuery = v76 or false
				descendant.CanTouch = v76 or false
				descendant.CollisionGroup = "None"

				if p9 ~= descendant.Parent then
					descendant.RootPriority = -2
				end
			else
				descendant.CanCollide = true
				descendant.CanQuery = true
				descendant.CanTouch = true
				descendant.CustomPhysicalProperties = physicalProperties
				descendant.CollisionGroup = v72
			end
		end
	end

	local v77 = 3.5 / #t11

	for _, v in ipairs(t11) do
		v.CustomPhysicalProperties = PhysicalProperties.new(v77, physicalProperties.Friction, physicalProperties.Elasticity, physicalProperties.FrictionWeight, physicalProperties.ElasticityWeight)
	end
end
function t1.GetEntityType(_: {[any]: any}, p10) -- line: 201
	local EntityType = p10:GetAttribute("EntityType")

	if EntityType then
		return EntityType == "Humanoid", EntityType
	end

	if p10:IsDescendantOf(workspace.Players) or p10:HasTag("SimulateSurvivor") then
		return true, "Humanoid"
	end

	if p10:GetAttribute("OwnerName") then
		return false, "Building"
	end

	return false, "Entity"
end
function t1.SnapToAxis(_: {[any]: any}, vector3: Vector3) -- line: 218
	local v85 = math.abs(vector3.X)
	local v86 = math.abs(vector3.Y)
	local v87 = math.abs(vector3.Z)

	if v86 < v85 and v87 < v85 then
		return (Vector3.new(math.sign(vector3.X), 0, 0))
	end

	if v85 < v86 and v87 < v86 then
		return (Vector3.new(0, math.sign(vector3.Y), 0))
	end

	return (Vector3.new(0, 0, (math.sign(vector3.Z))))
end
function t1.IsPlayerKiller(_: {[any]: any}, p11) -- line: 232
	local Character = p11.Character

	return Character and (Character.Parent and Character.Parent.Name == "Killers")
end
function t1.GetDistanceFromGround(_: {[any]: any}, p12) -- line: 237
	local Humanoid = p12:FindFirstChildOfClass("Humanoid")
	local v94 = p12 and p12.PrimaryPart
	local v95 = Humanoid and Humanoid.HipHeight or 2

	local function absVector(p13, p14, p15) -- line: 243
		return (Vector3.new(math.abs(p13), math.abs(p14), (math.abs(p15))))
	end

	for _, v98 in {
		p12:FindFirstChild("Left Leg"),
		p12:FindFirstChild("Right Leg")
	} do
		if v98:IsA("Model") then
			v95 = math.max(v98:GetExtentsSize().Y, v95)
		elseif v98:IsA("BasePart") then
			local v99 = v98.CFrame:VectorToWorldSpace(v98.Size)
			local Z = v99.Z
			local Y = v99.Y
			local X = v99.X
			local vector3 = Vector3.new(math.abs(Z), math.abs(Y), (math.abs(X)))
			local v104 = v98.CFrame:VectorToObjectSpace(vector3)
			local X2 = v104.X
			local Y2 = v104.Y
			local Z2 = v104.Z

			v95 = math.max(Vector3.new(math.abs(X2), math.abs(Y2), (math.abs(Z2))).Y, v95)
		end
	end

	if v94 then
		v95 += v94.Size.Y / 2
	end

	return (math.clamp(v95, 2, 10))
end
function t1.IsAlive(_, p17) -- line: 268
	return p17 and (typeof(p17) == "Instance" and (p17.Parent and (p17.PrimaryPart and (p17:FindFirstChild("Humanoid") and p17.Humanoid.Health > 0))))
end
function t1.EmitParticlesFromAttachment(_: {[any]: any}, p18) -- line: 273
	for _, child in pairs(p18:GetChildren()) do
		if child:IsA("ParticleEmitter") then
			child:Emit(child:GetAttribute("EmitCount") or 1)
		end
	end
end
function t1.RemoveInstancesFromTableOfInstances(_: {[any]: any}, t18: {[any]: any}, t19: {[any]: any}) -- line: 281
	for k, v in pairs(t18) do
		if t19[v.Name] or t19[v.ClassName] then
			table.remove(t18, k)
		end
	end

	return t18
end
function t1.DoFOVBop(_: {[any]: any}, p19, n1: number, n2: number, p20) -- line: 291
	-- upvalues: t1 (copy), HttpService (copy), TweenService (copy)
	local v124 = t1:CreateFOVMultiplier(p19, n1, HttpService:GenerateGUID(false))
	local tween = TweenService:Create(v124, p20, {
		Value = n2
	})

	tween:Play()
	tween.Completed:Once(function(_) -- line: 297
		-- upvalues: v124 (copy)
		v124:Destroy()
	end)
end
function t1.LoadAnimationFromID(_: {[any]: any}, p22, s3: string, b1: boolean) -- line: 303
	if not p22 then
		warn(debug.traceback("no rig found while loading animation from ID!"))

		return
	end

	if not s3 then
		warn(debug.traceback("no ID found while loading animation onto rig!"))

		return
	end

	if typeof(s3) ~= "string" then
		return
	end

	if s3 == "rbxassetid://0" then
		warn(`[Util :: LoadAnimationFromID]: Invalid ID { s3 } for rig { p22.Name }!`)

		return
	end

	local Animator = p22:FindFirstChild("Animator", true)

	while not Animator do
		task.wait()
		Animator = p22:FindFirstChild("Animator", true)
	end

	local s3_2 = p22:FindFirstChild(s3)

	if s3_2 then
		return Animator:LoadAnimation(s3_2)
	end

	local Animation = Instance.new("Animation")

	Animation.Name = s3
	Animation.AnimationId = s3
	Animation.Parent = p22

	local track = Animator:LoadAnimation(Animation)
	local n3 = 0

	if b1 and track.Length <= 0 then
		repeat
			n3 += task.wait()
		until track.Length > 0 or n3 >= 25
	end

	return track
end
function t1.PlayDummyCutsceneAnimations(_: {[any]: any}, p23, p24, s4: string) -- line: 341
	-- upvalues: t1 (copy)
	local KillerCutsceneBackground = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5)
	local t23 = {}

	if KillerCutsceneBackground then
		local Dummies = KillerCutsceneBackground:FindFirstChild("Dummies")

		if not Dummies then
			return
		end

		for _, child in ipairs(Dummies:GetChildren()) do
			if p23.Config.Animations[s4][child.Name .. "Rig"] then
				local v144 = t1:LoadAnimationFromID(child, p23.Config.Animations[s4][child.Name .. "Rig"])

				v144.Looped = false
				v144:Play()
				v144.Stopped:Once(function() -- line: 354
					-- upvalues: child (copy), v144 (copy)
					for _, child2 in ipairs(child:GetChildren()) do
						if child2:IsA("BasePart") then
							child2.Anchored = true
						end
					end

					v144:Play()
					v144.TimePosition = v144.Length
					v144:AdjustSpeed(0)
				end)
				game.Debris:AddItem(v144, p24 + 3)
				t23[child] = v144
			end
		end
	end

	return t23
end
function t1.GetRandomFriendLocal(_) -- line: 374
	-- upvalues: Players (copy)
	assert(game:GetService("RunService"):IsClient(), "GetRandomFriendLocal() can only be called on the client context!")

	local ok, result = pcall(function() -- line: 377
		-- upvalues: Players (copy)
		return Players:GetFriendsAsync(Players.LocalPlayer.UserId)
	end)

	if not ok then
		warn(`[{ script.Name }:GetFirstFriendLocal()]: Failed to get friends list for local player: { result }`)

		return nil
	end

	local CurrentPage = result:GetCurrentPage()

	return CurrentPage and CurrentPage[math.random(#CurrentPage)]
end
function t1.ApplyDamage(_: {[any]: any}, p26, n4: number, n5: number?, damageSource: Instance?) -- line: 391
	-- upvalues: t1 (copy)
	local AchievementUtil = require(game.ReplicatedStorage.Modules.AchievementUtil)
	local Actors = require(game.ReplicatedStorage.Modules.Actors)
	local Humanoid = p26:FindFirstChild("Humanoid")
	local num = tonumber(n4)
	if num and damageSource then num = require(game.ReplicatedStorage.Modules.DamageRules).ScaleDamage(damageSource, num) end

	if not num or (not Humanoid or not (Humanoid.Health > 0)) then
		return
	end

	if p26:GetAttribute("Invincible") then
		return
	end

	local ResistanceMultipliers = p26:FindFirstChild("ResistanceMultipliers")
	local n6 = 0

	for _, v in pairs(ResistanceMultipliers and ResistanceMultipliers:GetChildren() or {}) do
		n6 += v.Value
	end

	local v161 = num * (1 - math.min(n6, 100) / 100)
	local v162 = Actors.CurrentActors[game.Players:GetPlayerFromCharacter(p26)]

	if v162 and v162.Behavior and v162.Behavior.OnHit then
		local t25 = {
			TimePast = 0
		}

		v162.Behavior:OnHit(v162, t25, v161)

		if t25.TimePast ~= 0 then
			return
		end
	end

	local v164 = Humanoid:GetAttribute("Overheal") or 0
	local v165 = p26:GetAttribute("ShatterpointHP") or 0
	local _ = Humanoid.Health + v164 + v165
	local v167 = if Humanoid.Health > 0 then p26:GetAttribute("DusekkarProtected") and game.Players:FindFirstChild(p26:GetAttribute("DusekkarProtected")) else p26:GetAttribute("DusekkarProtected") and game.Players:FindFirstChild(p26:GetAttribute("DusekkarProtected"))
	local v168 = math.max(0, v164 - v161)

	if v168 < (Humanoid:GetAttribute("OverhealDecayMin") or 0) then
		Humanoid:SetAttribute("OverhealDecayMin", v168 > 0 and v168 or nil)
	end

	local v169 = v161 - v164

	if v169 > 0 and v165 > 0 then
		local v170 = v169 * (p26:GetAttribute("ShatterpointResistance") or 1)

		if v170 > 0 then
			local Actor = t1:GetActor(p26)

			if Actor and Actor.Behavior and Actor.Behavior.sv_DamageCrystalHP then
				Actor.Behavior:sv_DamageCrystalHP(Actor, v170)
			else
				p26:SetAttribute("ShatterpointHP", (math.max(0, v165 - v170)))
			end

			local v172 = v170 - v165

			v169 = not (v172 > 0) and 0 or v172
		end
	end

	local v173 = math.clamp(v169, 0, Humanoid.Health - (n5 or 0))

	if Humanoid.Health - v173 <= 0 and v167 then
		local Character = v167.Character

		Actors:IncrementActorStats(v167, {
			Action = "Prevented the death of a Survivor",
			Money = 10,
			EXP = 30,
			KillerChance = 1
		})
		p26:SetAttribute("DusekkarProtected", nil)
		Character:SetAttribute("Protecting", nil)
		AchievementUtil:IncrementAchievementProgress(v167, "DusekkarUbercharge")

		return
	end

	if Humanoid:GetAttribute("Overheal") then
		Humanoid:SetAttribute("Overheal", v168 > 0 and v168 or nil)
	end

	Humanoid.Health = Humanoid.Health - v173

	if Humanoid.Health <= 0 then
		Humanoid:SetAttribute("Overheal", nil)
		Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
	end

	if Humanoid.Health <= 0 and tostring(p26.Parent) == "Survivors" then
		local RoundManager = game.ServerScriptService.Server.Systems.Core.RoundManager
		local lib = require(RoundManager)

		require(RoundManager.Configuration)

		if lib.CurrentSession and lib.CurrentSession.TimePast then
			local CurrentSession = lib.CurrentSession

			CurrentSession.TimePast = CurrentSession.TimePast - (tonumber(lib.CurrentSession.Gamemode and lib.CurrentSession.Gamemode.TimeAddedOnKill) or 20)
		end

		local str = tostring(p26:GetAttribute("RecentAttacker"))
		local v179 = tonumber(p26:GetAttribute("RecentAttackerTime")) or 0
		local str2 = game.Players:FindFirstChild(str)

		if str2 and v179 + 12.5 >= os.clock() then
			require(game.ReplicatedStorage.Modules.Stats):UpdatePlayerStat(str2, "Kills", "Add", 1)

			local Actor = t1:GetActor(str2)

			if Actor and Actor.Behavior and Actor.Behavior.OnKill then
				local ok, result = pcall(function() -- line: 514
					-- upvalues: Actor (copy), p26 (copy)
					return Actor.Behavior.OnKill(Actor, p26)
				end)

				if not ok then
					warn(`[{ script }/CreateHitbox]: Failed to call .OnKill() due to: { result }`)
				end
			end

			Actors:IncrementActorStats(str2, {
				Action = "Killed a Survivor through damage over time",
				Money = 15,
				EXP = 45
			})
		end
	end
end
function t1.Heal(_: {[any]: any}, p27, n7: number, _) -- line: 540
	local v188 = p27:GetAttribute("HardDamage") or 0

	if p27.Health > p27.MaxHealth - v188 then
		return false
	end

	p27.Health = math.clamp(p27.Health + n7, 0, p27.MaxHealth - v188)

	return true
end

t1.SpeedCaps = {}

function t1.SetSpeedCap(_: {[any]: any}, p29, s5: string, n8: number?, n9: number?) -- line: 553
	-- upvalues: t1 (copy)
	if game["Run Service"]:IsClient() then
		return
	end

	if not s5 then
		return
	end

	local v194 = p29 and (p29:IsA("Model") and p29 or p29.Character)

	if not v194 then
		return
	end

	if n8 then
		if not t1.SpeedCaps[v194] then
			t1.SpeedCaps[v194] = {}
		end

		t1.SpeedCaps[v194][s5] = {
			Value = n8,
			ID = math.random(0, 1000000)
		}

		return
	end

	if t1.SpeedCaps[v194] then
		if tonumber(n9) then
			local ID = t1.SpeedCaps[v194].ID

			task.delay(n9, function() -- line: 572
				-- upvalues: t1 (copy), v194 (copy), ID (copy), s5 (copy)
				if t1.SpeedCaps[v194] and t1.SpeedCaps[v194].ID == ID then
					t1.SpeedCaps[v194][s5] = nil
				end
			end)

			return
		end

		t1.SpeedCaps[v194][s5] = nil
	end
end

local t28 = {}
local t29 = {}

function t1.GiveStackableAttribute(_: {[any]: any}, p30, s6: string, s7: string, n10: number?) -- line: 589
	-- upvalues: t1 (copy), t28 (copy)
	if not p30 then
		return
	end

	if typeof(p30) == "Model" and (not p30 or not t1:IsAlive(p30)) then
		return
	end

	local v201 = s7 or "Default"
	local v202 = t28[p30]

	if not v202 then
		v202 = {}
		t28[p30] = v202
		p30.Destroying:Once(function() -- line: 601
			-- upvalues: t28 (copy), p30 (copy)
			table.clear(t28[p30] or {})
			t28[p30] = nil
		end)
	end

	local u203 = v202[s6]

	if not u203 then
		u203 = {}
		v202[s6] = u203
	end

	local v204 = not p30:GetAttribute(s6) and 0 or (typeof(p30:GetAttribute(s6)) ~= "number" and 1 or p30:GetAttribute(s6))
	local v205 = u203[v201]

	if v205 then
		if typeof(v205) == "thread" then
			pcall(task.cancel, v205)
		end

		v204 -= 1
	end

	u203[v201] = nil
	p30:SetAttribute(s6, v204 + 1)

	if n10 then
		u203[v201] = task.delay(n10, function() -- line: 633
			-- upvalues: t1 (copy), p30 (copy), t28 (copy), u203 (ref), v201 (copy), s6 (copy)
			if not t1:IsAlive(p30) then
				return
			end

			if not t28[p30] then
				return
			end

			u203[v201] = nil

			if not next(u203) then
				p30:SetAttribute(s6, nil)

				return
			end

			local v650 = not p30:GetAttribute(s6) and 0 or (typeof(p30:GetAttribute(s6)) ~= "number" and 1 or p30:GetAttribute(s6))

			p30:SetAttribute(s6, v650 - 1)
		end)
	else
		u203[v201] = true
	end
end
function t1.RemoveStackableAttribute(_: {[any]: any}, p31, s8: string, s9: string?) -- line: 651
	-- upvalues: t1 (copy), t28 (copy)
	if not p31 then
		return
	end

	if typeof(p31) == "Model" and (not p31 or not t1:IsAlive(p31)) then
		return
	end

	local v210 = t28[p31]

	if not v210 then
		return
	end

	local v211 = v210[s8]

	if not v211 then
		return
	end

	if not s9 then
		for k, v in pairs(v211) do
			if typeof(v) == "thread" then
				pcall(task.cancel, v)
			end

			v211[k] = nil
		end

		table.clear(v211 or {})
		p31:SetAttribute(s8, nil)

		return
	end

	local v214 = v211[s9]

	if not v214 then
		return
	end

	if typeof(v214) == "thread" then
		pcall(task.cancel, v214)
	end

	v211[s9] = nil

	if not next(v211) then
		p31:SetAttribute(s8, nil)

		return
	end

	p31:SetAttribute(s8, (not p31:GetAttribute(s8) and 0 or (typeof(p31:GetAttribute(s8)) ~= "number" and 1 or p31:GetAttribute(s8))) - 1)
end
function t1.GiveStackableProperty(_: {[any]: any}, p32, s10: string, s11: string) -- line: 695
	-- upvalues: t29 (copy)
	local v219 = s11 or "Default"
	local v220 = t29[p32]

	if not v220 then
		v220 = {}
		t29[p32] = v220
		p32.Destroying:Once(function() -- line: 704
			-- upvalues: t29 (copy), p32 (copy)
			table.clear(t29[p32] or {})
			t29[p32] = nil
		end)
	end

	local v221 = v220[s10]

	if not v221 then
		v221 = {}
		v220[s10] = v221
	end

	p32[s10] = true
	v221[v219] = true
end
function t1.RemoveStackableProperty(_: {[any]: any}, p33, s12: string, s13: string?) -- line: 723
	-- upvalues: t29 (copy)
	if not p33 then
		warn("no instance")

		return
	end

	local v226 = t29[p33]

	if not v226 then
		warn(`[{ script }]: property cache was never created for character { p33 } (caller: { debug.info(2, "s") }:{ debug.info(2, "l") })`)

		return
	end

	local v227 = v226[s12]

	if not v227 then
		warn(`[{ script }]: '{ s12 }' property cache was never created for { p33 } (caller: { debug.info(2, "s") }:{ debug.info(2, "l") })`)

		return
	end

	if not s13 then
		for k, _ in pairs(v227) do
			v227[k] = nil
		end

		table.clear(v227 or {})
		p33[s12] = false

		return
	end

	if not v227[s13] then
		warn(s12, "not applied with reason", s13)

		return
	end

	v227[s13] = nil

	if not next(v227) then
		p33[s12] = false

		return
	end

	warn("reasons for property", s12, "still present, not removing", v227)
end
function t1.GiveInvincible(_: {[any]: any}, p34, s14: string, n11: number?) -- line: 774
	-- upvalues: t1 (copy)
	if typeof(p34) ~= "Instance" then
		warn("Attempted to make a non-instance invincible")

		return
	end

	local v234 = p34:IsA("Model") and p34.PrimaryPart

	if v234 and not v234:FindFirstChild("InvincibleFX") then
		game.ReplicatedStorage.Assets.UI.InvincibleVFX.InvincibleFX:Clone().Parent = v234
	end

	t1:GiveStackableAttribute(p34, "Invincible", s14)

	if n11 then
		task.delay(n11, function() -- line: 790
			-- upvalues: t1 (copy), p34 (copy), s14 (copy)
			t1:RemoveInvincible(p34, s14)
		end)
	end
end
function t1.RemoveInvincible(_: {[any]: any}, p35, s15: string) -- line: 796
	-- upvalues: t1 (copy)
	if typeof(p35) ~= "Instance" then
		warn("Attempted to make a non-instance not invincible")

		return
	end

	t1:RemoveStackableAttribute(p35, "Invincible", s15)

	if not p35:GetAttribute("Invincible") then
		local v238 = p35:IsA("Model") and p35.PrimaryPart

		if v238 then
			local InvincibleFX = v238:FindFirstChild("InvincibleFX")

			if InvincibleFX then
				InvincibleFX.Name = "Destroying"
				InvincibleFX.Main.Enabled = false
				game.Debris:AddItem(InvincibleFX, 0.6)
			end
		end
	end
end
function t1.ToggleAnchored(_: {[any]: any}, p36, s16: string?, b2: boolean) -- line: 818
	-- upvalues: t1 (copy)
	local v244 = p36 and (p36:IsA("Model") and p36.PrimaryPart)

	if not v244 then
		return
	end

	if b2 then
		t1:GiveStackableProperty(v244, "Anchored", s16)

		return
	end

	t1:RemoveStackableProperty(v244, "Anchored", s16)
end
function t1.CreateValueMultiplier(_: {[any]: any}, p37, s17: string, n12: number, s18: string, n13: number?, b3: boolean?) -- line: 831
	-- upvalues: TweenService (copy), Debris (copy)
	local v252 = p37 and (p37:IsA("Model") and p37 or p37.Character)
	local v253 = v252 and v252:FindFirstChild(`{ s17 }Multipliers`)
	local v254 = v253 and v253:FindFirstChild((tostring(s18)))
	local NumberValue = Instance.new("NumberValue")

	NumberValue.Value = n12 or 1
	NumberValue.Name = s18 or `{ s17 }Multiplier`
	NumberValue:SetAttribute("Tick", os.clock())
	NumberValue:SetAttribute("Duration", n13)
	NumberValue.Parent = v253

	if n13 then
		if b3 then
			task.delay(n13 - 0.3, function() -- line: 841
				-- upvalues: TweenService (copy), NumberValue (copy)
				TweenService:Create(NumberValue, TweenInfo.new(0.3), {
					Value = 1
				}):Play()
			end)
		end

		Debris:AddItem(NumberValue, n13)
	end

	if v254 then
		v254:Destroy()
	end

	return NumberValue
end
function t1.CreateSpeedMultiplier(_: {[any]: any}, p38, n14: number, s19: string, n15: number?, b4: boolean?) -- line: 855
	-- upvalues: t1 (copy)
	return t1:CreateValueMultiplier(p38, "Speed", n14, s19, n15, b4)
end
function t1.CreateFOVMultiplier(_: {[any]: any}, p39, n16: number, s20: string, n17: number, b5: boolean) -- line: 860
	-- upvalues: t1 (copy)
	return t1:CreateValueMultiplier(p39, "FOV", n16, s20, n17, b5)
end
function t1.CreateResistanceMultiplier(_: {[any]: any}, p40, n18: number, s21: string, n19: number, b6: boolean) -- line: 865
	-- upvalues: t1 (copy)
	return t1:CreateValueMultiplier(p40, "Resistance", n18, s21, n19, b6)
end
function t1.GetSettingValue(_, p42, p43) -- line: 870
	-- upvalues: v11 (copy), DataHandler (copy)
	if v11 then
		local v277 = if not p43 then DataHandler:ReadPath("Settings"):FindFirstChild(p42, true) else DataHandler:ReadPathFrom(p43, "Settings"):FindFirstChild(p42, true)

		return v277 and v277.Value or nil
	end

	local p42_2 = DataHandler:ReadPathFrom(p43, "Settings"):FindFirstChild(p42, true)

	return p42_2 and p42_2.Value or nil
end
function t1.ApplyOverheal(_: {[any]: any}, p44, n20: number, b7: boolean?) -- line: 886
	local v283 = p44 and (p44:IsA("Model") and p44 or p44.Character)
	local v284 = v283 and v283:FindFirstChild("Humanoid")

	if not v284 then
		return
	end

	if not tonumber(n20) then
		return
	end

	if n20 <= 0 then
		v284:SetAttribute("Overheal", nil)
		v284:SetAttribute("DrainingID", nil)

		return
	end

	if b7 then
		v284:SetAttribute("Overheal", (v284:GetAttribute("Overheal") or 0) + n20)
	else
		v284:SetAttribute("Overheal", n20)
	end

	if b7 then
		local v285 = math.random(-10000000, 10000000)

		v284:SetAttribute("DrainingID", v285)
		task.spawn(function() -- line: 912
			-- upvalues: v284 (copy), v285 (copy)
			while v284.Parent and v284.Health > 0 and v285 == v284:GetAttribute("DrainingID") do
				local v651 = v284:GetAttribute("OverhealDecayMin") or 0
				local elapsed = task.wait()
				local Overheal = v284:GetAttribute("Overheal")

				if not Overheal then
					break
				end

				local v654 = math.clamp(Overheal - 2 * elapsed, v651, 1e999)

				if v654 <= v651 then
					v284:SetAttribute("Overheal", v651 > 0 and v651 or nil)

					break
				end

				v284:SetAttribute("Overheal", v654)
			end

			if v285 == v284:GetAttribute("DrainingID") then
				local v655 = v284:GetAttribute("OverhealDecayMin") or 0

				v284:SetAttribute("Overheal", v655 > 0 and v655 or nil)
				v284:SetAttribute("DrainingID", nil)
			end
		end)
	end
end
function t1.GetPlayerMousePosition(_: {[any]: any}, p45, ...) -- line: 942
	-- upvalues: v12 (copy), Network (copy), v11 (copy)
	if v12 then
		return (Network:FireClientConnection(p45, "GetMousePosition", "REMOTE_FUNCTION", ...))
	end

	if v11 then
		return require(game.ReplicatedStorage.Systems.Player.Miscellaneous.GetPlayerMousePosition):GetMousePos(...)
	end
end
function t1.GetPlayerCameraCFrame(_: {[any]: any}, p46, ...) -- line: 953
	-- upvalues: v12 (copy), Network (copy), v11 (copy)
	if v12 then
		return (Network:FireClientConnection(p46, "GetCameraCFrame", "REMOTE_FUNCTION", ...))
	end

	if v11 then
		return require(game.ReplicatedStorage.Systems.Player.Miscellaneous.GetPlayerMousePosition):GetCameraCFrame(...)
	end
end
function t1.GetActor(_: {[any]: any}, p47) -- line: 963
	if typeof(p47) ~= "Instance" then return nil end
	local actors = require(game.ReplicatedStorage.Modules.Actors).CurrentActors
	local rig = p47:IsA("Model") and p47 or p47:IsA("Player") and p47.Character
	if not rig then return nil end
	local key = p47:IsA("Model") and (game.Players:GetPlayerFromCharacter(p47) or p47) or p47
	local actor = actors[key]
	if actor then return actor end
	for _, candidate in pairs(actors) do
		if candidate.Rig == rig then return candidate end
	end
end
function t1.SetUpCutscene(_: {[any]: any}, p48, p49, cFrame: CFrame?, s22: string) -- line: 973
	-- upvalues: t1 (copy)
	local v297 = t1:GetActor(p48) or p48
	local v298 = t1:GetActor(p49) or p49
	local v299 = s22 or "Cutscene"
	local PrimaryPart = p49.PrimaryPart
	local PrimaryPart2 = p48.PrimaryPart
	local v302 = typeof(v297) == "table" and v297:GetPivot().Position or PrimaryPart2.Position
	local v303 = typeof(v298) == "table" and v298:GetPivot().Position or PrimaryPart.Position
	local cFrame2 = CFrame.new(v302, (Vector3.new(v303.X, v302.Y, v303.Z)))

	if cFrame2 ~= cFrame2 then
		cFrame2 = PrimaryPart2.CFrame
	end

	v297:PivotTo(cFrame2)
	v298:PivotTo(PrimaryPart2.CFrame * (cFrame or CFrame.new()))
	p48.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	p49.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	t1:ToggleAnchored(p48, v299, true)
	t1:ToggleAnchored(p49, v299, true)
	t1:GiveStackableAttribute(p49, "NoItems", v299, 7)
end
function t1.RagdollLaunch(_: {[any]: any}, p50, p51, vector3: Vector3, n21: number) -- line: 1001
	local raycastParams = RaycastParams.new()

	raycastParams.FilterDescendantsInstances = workspace.Players:GetDescendants()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local v311 = p50.Rig.PrimaryPart.Size.X / 2
	local v312 = typeof(p50) == "table" and p50:GetPivot().Position or p50.PrimaryPart.Position
	local Magnitude = vector3.Magnitude
	local v314 = Magnitude / 10
	local raycastResult = workspace:Raycast(p51.PrimaryPart.Position, vector3.Unit * v314, raycastParams)
	local v316 = raycastResult and raycastResult.Distance or v314
	local v317 = vector3 * game.TweenService:GetValue(v316 / v314, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	p51:SetPrimaryPartCFrame(CFrame.new(v312 + vector3.Unit * v311))
	p51.PrimaryPart.AssemblyLinearVelocity = v317

	local Ragdolls = require(game.ReplicatedStorage.Modules.Ragdolls)

	Ragdolls.AddProfile(p51, {
		Velocity = v317
	})
	Ragdolls.EnableRagdoll(p51, n21 or math.clamp(Magnitude / 80, 0.5, 5))
end
function t1.SelectRandomKillers(_: {[any]: any}, t48: {[any]: any}, p52) -- line: 1027
	-- upvalues: t1 (copy)
	local t49 = {}
	local t50 = {}

	for _, v in pairs(t48) do
		local v326 = v.Instance and v.Instance:FindFirstChild("PlayerData")
		local v327 = v326 and v326:FindFirstChild("Stats")
		local v328 = v327 and v327:FindFirstChild("KillerChance", true)

		if v328 then
			v.KillerChance = v328
			table.insert(t50, v)
		end
	end

	local v331 = workspace:GetAttribute("ServerType") == "VIP"

	if v331 then
		t1:ShuffleTable(t50)
	else
		table.sort(t50, function(p53, p54) -- line: 1054
			return p53.KillerChance.Value > p54.KillerChance.Value
		end)
	end

	local v332 = math.clamp(#t48 - 1, not workspace:GetAttribute("ForcedKiller") and 0 or 1, 1e999)

	if v332 >= 1 then
		for _ = 1, math.clamp(p52, 1, v332) do
			local v334 = nil
			local v335 = nil
			local ForcedKiller = workspace:GetAttribute("ForcedKiller")

			workspace:SetAttribute("ForcedKiller", nil)

			if ForcedKiller then
				for k, v in pairs(t50) do
					if ForcedKiller == tostring(v.Instance) then
						v334 = v
						v335 = k
					end
				end
			end

			if not v334 then
				v334 = t50[1]
				v335 = 1
			end

			if v334 and v335 then
				if not v331 then
					v334.KillerChance.Value = 1
				end

				table.insert(t49, v334)
				table.remove(t50, v335)
			end
		end
	end

	if not v331 then
		for _, v in pairs(t50) do
			t1:AddToPlayerStat(v.Instance, "KillerChance", 1)
		end
	end

	return t49, t50
end
function t1.PreloadAssets(_: {[any]: any}, t52: {[any]: any}, p55: ((...any) -> ...any)?) -- line: 1129
	-- upvalues: v11 (copy)
	task.spawn(function() -- line: 1133
		-- upvalues: v11 (copy), t52 (copy), p55 (copy)
		local t53 = {}

		local function fetchAssets(p56) -- line: 1135
			-- upvalues: fetchAssets (copy), v11 (copy), t53 (ref)
			for k, v in pairs(p56) do
				if typeof(v) == "table" then
					fetchAssets(v)
				elseif typeof(v) == "string" and v:find("rbxassetid://") then
					if k == "Sounds" and v11 then
						local Sound = Instance.new("Sound")

						Sound.Parent = workspace:FindFirstChild("Sounds")
						Sound.SoundId = v
						Sound.Volume = 0
						Sound:Play()
						game.Debris:AddItem(Sound, 1)
					end

					table.insert(t53, v)
				end
			end
		end

		fetchAssets(t52)
		game.ContentProvider:PreloadAsync(t53, p55)
		table.clear(t53)
		t53 = nil
	end)
end
function t1.ToggleLockForAbilityIcon(_, p58, p59, p60) -- line: 1161
	local AbilityContainer = game.Players.LocalPlayer.PlayerGui.MainUI:FindFirstChild("AbilityContainer")
	local v349 = AbilityContainer and AbilityContainer:FindFirstChild((tostring(p58)))

	if not v349 then
		return
	end

	local function setAbilityIconTitleTransparencies(p61) -- line: 1169
		-- upvalues: v349 (copy)
		local Clipping = v349:FindFirstChild("Clipping")
		local CooldownTime = v349:FindFirstChild("CooldownTime")

		if Clipping then
			Clipping.Visible = p61
		end

		if CooldownTime then
			CooldownTime.Visible = p61
		end
	end

	if p60 and not v349:FindFirstChild(p59) then
		local clone = script.AbilityLock:Clone()

		clone.Name = p59
		clone.Parent = v349

		local Clipping = v349:FindFirstChild("Clipping")
		local CooldownTime = v349:FindFirstChild("CooldownTime")

		if Clipping then
			Clipping.Visible = false
		end

		if CooldownTime then
			CooldownTime.Visible = false

			return
		end
	elseif not p60 then
		local Clipping = v349:FindFirstChild("Clipping")
		local CooldownTime = v349:FindFirstChild("CooldownTime")

		if Clipping then
			Clipping.Visible = true
		end

		if CooldownTime then
			CooldownTime.Visible = true
		end

		local p59_2 = v349:FindFirstChild(p59)

		if p59_2 then
			p59_2:Destroy()
		end
	end
end
function t1.ToggleLocksForAbilityIcons(_, p63, p64) -- line: 1196
	-- upvalues: t1 (copy)
	local AbilityContainer = game.Players.LocalPlayer.PlayerGui.MainUI:FindFirstChild("AbilityContainer")
	local v361 = AbilityContainer and AbilityContainer:GetChildren() or {}

	for _, v in pairs(v361) do
		if v:IsA("GuiObject") then
			t1:ToggleLockForAbilityIcon(v.Name, p63, p64)
		end
	end
end

local ScreenGui = nil

function t1.CreateDisplayUI(_: {[any]: any}, t55: {[any]: any}) -- line: 1210
	-- upvalues: ScreenGui (ref), TweenService (copy), Debris (copy)
	if not ScreenGui then
		ScreenGui = Instance.new("ScreenGui")
		ScreenGui.Name = "KillerIntroUI"
		ScreenGui.DisplayOrder = 10
		ScreenGui.ResetOnSpawn = false
		ScreenGui.Parent = game.Players.LocalPlayer.PlayerGui
	end

	local t56 = {}
	local KillerDisplays = game.ReplicatedStorage.Assets.UI.KillerDisplays
	local clone = KillerDisplays.KillerDisplayBackground:Clone()

	clone.Parent = ScreenGui
	clone.ImageTransparency = 1
	clone.Title.TextTransparency = 1
	clone.Title.Text = not (#t55 > 1) and "This round's killer is..." or "This round's killers are..."
	TweenService:Create(clone, TweenInfo.new(0.2), {
		ImageTransparency = 0
	}):Play()
	TweenService:Create(clone.Title, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {
		TextTransparency = 0
	}):Play()
	table.insert(t56, clone)
	table.insert(t56, clone.Title)
	task.delay(0.65, function() -- line: 1233
		-- upvalues: t55 (copy), KillerDisplays (copy), clone (copy), TweenService (copy), t56 (copy)
		for k, v in pairs(t55) do
			local clone3 = KillerDisplays.Display:Clone()

			clone3.Parent = clone.Displays
			clone3.LayoutOrder = k
			clone3.KillerName.Text = v.KillerName
			clone3.PlayerName.Text = `({ v.PlayerName })`
			clone3.KillerName.TextTransparency = 1
			clone3.PlayerName.TextTransparency = 1
			TweenService:Create(clone3.KillerName, TweenInfo.new(0.2), {
				TextTransparency = 0
			}):Play()
			TweenService:Create(clone3.PlayerName, TweenInfo.new(0.2), {
				TextTransparency = 0.6
			}):Play()
			table.insert(t56, clone3.KillerName)
			table.insert(t56, clone3.PlayerName)

			if k ~= #t55 then
				local clone4 = KillerDisplays.Separator:Clone()

				clone4.Parent = clone.Displays
				clone4.LayoutOrder = k
				clone4.TextTransparency = 1
				TweenService:Create(clone4, TweenInfo.new(0.2), {
					TextTransparency = 0
				}):Play()
				table.insert(t56, clone4)
			end
		end
	end)
	task.delay(5, function() -- line: 1259
		-- upvalues: t56 (copy), Debris (copy), TweenService (copy)
		for _, v in pairs(t56) do
			Debris:AddItem(v, 0.5)

			if v:IsA("TextLabel") then
				TweenService:Create(v, TweenInfo.new(0.5), {
					TextTransparency = 1
				}):Play()
			elseif v:IsA("ImageLabel") then
				TweenService:Create(v, TweenInfo.new(0.5), {
					ImageTransparency = 1
				}):Play()
			end
		end
	end)
end

local u24 = nil

function t1.CreateTooltip(_, p66) -- line: 1274
	-- upvalues: u24 (ref), Sounds (copy), UserInputService (copy)
	local LocalPlayer = game.Players.LocalPlayer

	if u24 and (u24.Title.Text ~= tostring(p66) or not u24.Parent) then
		if u24.Parent then
			game.TweenService:Create(u24.Title, TweenInfo.new(0.15), {
				TextSize = 0,
				TextTransparency = 1
			}):Play()
			game.TweenService:Create(u24.Background, TweenInfo.new(0.15), {
				ImageTransparency = 1,
				Size = UDim2.fromScale()
			}):Play()
			game.Debris:AddItem(u24, 0.15)
			Sounds:Play("hoverEnd")
		end

		u24 = nil
	elseif not u24 and p66 then
		local v372 = UserInputService:GetMouseLocation() - game.GuiService:GetGuiInset()

		u24 = script.Tooltip:Clone()
		u24.Title.Text = p66
		u24.Title.Position = UDim2.fromOffset(v372.X, v372.Y + -28)
		u24.Background.Position = UDim2.fromOffset(v372.X, v372.Y + -28 - u24.Title.AbsoluteSize.Y / 2)
		u24.Background.Size = UDim2.fromOffset(u24.Title.AbsoluteSize.X + 64, u24.Title.AbsoluteSize.Y + 50)
		u24.Parent = LocalPlayer.PlayerGui:FindFirstChild("MainUI")
		Sounds:Play("hover")
		task.spawn(function() -- line: 1297
			-- upvalues: u24 (ref), UserInputService (copy)
			while u24 and u24.Parent do
				local v669 = UserInputService:GetMouseLocation() - game.GuiService:GetGuiInset()

				u24.Title.Position = UDim2.fromOffset(v669.X, v669.Y + -28)
				u24.Background.Position = UDim2.fromOffset(v669.X, v669.Y + -28 - u24.Title.AbsoluteSize.Y / 2)
				u24.Background.Size = UDim2.fromOffset(u24.Title.AbsoluteSize.X + 64, u24.Title.AbsoluteSize.Y + 50)
				task.wait()
			end
		end)
	end

	return u24
end
function t1.AddToPlayerStat(_: {[any]: any}, p67, s23: string, n22: number, b8: boolean?) -- line: 1311
    if s23 == "KillerChance" then return end
	-- upvalues: DataHandler (copy), t1 (copy)
	if workspace:GetAttribute("ServerType") == "VIP" and b8 ~= true then
		return
	end

	local v378 = typeof(p67) == "Instance" and DataHandler:Get(p67, 1)
	local v379 = v378 and v378.Stats:FindFirstChild(tostring(s23), true)

	if v379 and v379:IsA("NumberValue") then
		if s23 == "KillerChance" and not b8 and v378.Settings.Game.MaliceDisabled.Value then
			return
		end

		if s23 == "Money" or s23 == "KillerChance" or s23 == "EXPBoostTime" then
			if typeof(p67) == "Instance" and p67:IsA("Player") then
				game.AnalyticsService:LogEconomyEvent(p67, Enum.AnalyticsEconomyFlowType.Source, s23, tonumber(n22) or 0, v379.Value + (tonumber(n22) or 0), Enum.AnalyticsEconomyTransactionType.Gameplay.Name)
			end
		end

		v379.Value = v379.Value + (tonumber(n22) or 0)

		if s23 == "Money" then
			t1:AddToPlayerStat(p67, "NetWorth", n22)
		end
	end
end
function t1.CopyTable(_: {[any]: any}, p68, t59: {[any]: any}?) -- line: 1356
	-- upvalues: t1 (copy)
	if typeof(p68) ~= "table" then
		return p68
	end

	local v383 = t59 or {}
	local v384 = v383[p68]

	if v384 then
		return v384
	end

	local t60 = {}

	v383[p68] = t60

	for k, v in next, p68 do
		t60[k] = t1:CopyTable(v, v383)
	end

	return t60
end
function t1.JoinTables(_, ...) -- line: 1379
	local t61 = {}

	for _, v in ipairs(table.pack(...)) do
		for _, v2 in pairs(v) do
			table.insert(t61, v2)
		end
	end

	return t61
end
function t1.MergeTables(_: {[any]: any}, t63: {[any]: any}, t64: {[any]: any}, t65: {[any]: any}) -- line: 1392
	-- upvalues: t1 (copy)
	if not t64 then
		return t63
	end

	local t66 = {
		Voicelines = true,
		Emotes = true,
		TerrorRadiusThemes = true
	}
	local t67 = {}

	for k, v in pairs(t63 or {}) do
		if typeof(v) == "table" and typeof(t64[k]) == "table" then
			t67[k] = t1:MergeTables(v, t64[k], t65)
		else
			t67[k] = v
		end
	end

	for k, v in pairs(t64 or {}) do
		if typeof(v) == "table" and typeof(t63[k]) == "table" and not t66[k] then
			t67[k] = t1:MergeTables(t63[k], v, t65)
		elseif not table.find(t65 or {}, k) then
			t67[k] = v
		end
	end

	return t67
end
function t1.ShuffleTable(_: {[any]: any}, t69: {[any]: any}) -- line: 1425
	for i = #t69, 1, -1 do
		local v407 = math.random(i)
		local v408 = t69[i]

		t69[i] = t69[v407]
		t69[v407] = v408
	end

	return t69
end
function t1.ToCommas(_: {[any]: any}, n23: number) -- line: 1437
	return tostring(n23):reverse():gsub("%d%d%d", "%1,"):reverse():gsub("^,", "")
end
function t1.ConvertToAbbreviation(_, p71) -- line: 1447
	local function formatNumber(p72) -- line: 1448
		if p72 % 1 == 0 then
			return string.format("%.0f", p72)
		end

		if p72 * 10 % 1 == 0 then
			return string.format("%.1f", p72)
		end

		return string.format("%.2f", p72)
	end

	if p71 >= 1000000000000000 then
		return formatNumber(p71 / 1000000000000000) .. "Q+"
	end

	if p71 >= 1000000000000 then
		return formatNumber(p71 / 1000000000000) .. "T+"
	end

	if p71 >= 1000000000 then
		return formatNumber(p71 / 1000000000) .. "B+"
	end

	if p71 >= 1000000 then
		return formatNumber(p71 / 1000000) .. "M+"
	end

	if p71 >= 1000 then
		return formatNumber(p71 / 1000) .. "K+"
	end

	return formatNumber(p71)
end
function t1.CalculateLevelFromEXP(_: {[any]: any}, n24: number) -- line: 1474
	-- upvalues: sqrt (copy), floor (copy)
	local v416 = floor((sqrt(n24 * 20 + 11225) + -95) / 10)

	if v416 == 1 then
		return v416, n24, 100
	end

	return v416, n24 - (v416 * 5 * v416 + v416 * 95 - 110), v416 * 10 + 100
end
function t1.FormatTime(_: {[any]: any}, n25: number, s24: string) -- line: 1490
	-- upvalues: Initializer (copy)
	if not n25 then
		Initializer.Debug("can't format time due to seconds being nil!")

		return ""
	end

	if not s24 then
		Initializer.Debug("can't format time due to formatType being nil!")

		return ""
	end

	local v420 = math.floor(n25 / 86400)
	local v421 = math.floor(n25 % 86400 / 3600)
	local v422 = math.floor(n25 % 3600 / 60)
	local v423 = math.floor(n25 % 60)
	local s25 = ""

	if s24 == "Clock" then
		if v420 > 0 then
			return (string.format("%d:%02d:%02d:%02d", v420, v421, v422, v423))
		end

		if v421 > 0 then
			return (string.format("%02d:%02d:%02d", v421, v422, v423))
		end

		return (string.format("%02d:%02d", v422, v423))
	end

	if s24 == "String" then
		if v420 > 0 then
			s25 = `{ s25 }{ v420 }{ v420 ~= 1 and " days" or " day" }`
		end

		if v421 > 0 then
			if s25 ~= "" then
				s25 = `{ s25 }{ not (v420 > 0 and v422 > 0) and not (v423 > 0) and " and " or ", " }`
			end

			s25 = `{ s25 }{ v421 }{ v421 ~= 1 and " hours" or " hour" }`
		end

		if v422 > 0 then
			if s25 ~= "" then
				s25 = `{ s25 }{ (not (v420 > 0) and not (v421 > 0) or not (v423 > 0)) and " and " or ", " }`
			end

			s25 = `{ s25 }{ v422 }{ v422 ~= 1 and " minutes" or " minute" }`
		end

		if v423 > 0 then
			if s25 ~= "" then
				s25 = `{ s25 }{ not (v420 > 0) and (not (v421 > 0) and not (v422 > 0)) and "" or " and " }`
			end

			s25 = `{ s25 }{ v423 }{ v423 ~= 1 and " seconds" or " second" }`
		end
	end

	return s25
end
function t1.IntToRoman(_: {[any]: any}, n26: number) -- line: 1541
	if not tonumber(n26) then
		return "IDK"
	end

	local v427 = math.round((tonumber(n26)))
	local s26 = ""

	for _, v in pairs({
		{
			1000,
			"M"
		},
		{
			900,
			"CM"
		},
		{
			500,
			"D"
		},
		{
			400,
			"CD"
		},
		{
			100,
			"C"
		},
		{
			90,
			"XC"
		},
		{
			50,
			"L"
		},
		{
			40,
			"XL"
		},
		{
			10,
			"X"
		},
		{
			9,
			"IX"
		},
		{
			5,
			"V"
		},
		{
			4,
			"IV"
		},
		{
			1,
			"I"
		}
	}) do
		while v427 >= v[1] do
			s26 ..= v[2]
			v427 -= v[1]
		end
	end

	return s26
end
function t1.ApplyCameraShake(_: {[any]: any}, n27: number, n28: number) -- line: 1574
	-- upvalues: DataHandler (copy)
	local _ = game.Players.LocalPlayer

	if not DataHandler:Get().Settings.Customization.ScreenShakeEnabled.Value then
		return
	end

	local timestamp = os.clock()
	local u436 = nil

	u436 = game:GetService("RunService").RenderStepped:Connect(function() -- line: 1584
		-- upvalues: timestamp (copy), n28 (copy), n27 (copy), u436 (ref)
		local v671 = math.clamp((os.clock() - timestamp) / n28, 0, 1)
		local v672 = n27 * (1 - v671)
		local vector3 = Vector3.new((math.random() - 0.5) * 2 * v672, (math.random() - 0.5) * 2 * v672, (math.random() - 0.5) * 2 * v672)
		local CurrentCamera = workspace.CurrentCamera

		CurrentCamera.CFrame = CurrentCamera.CFrame * CFrame.new(vector3)

		if v671 >= 1 then
			u436:Disconnect()
			u436 = nil

			return
		end
	end)
end
function t1.ApplyCameraShakeTo(_: {[any]: any}, p73, n29: number, n30: number) -- line: 1612
	-- upvalues: v12 (copy), Network (copy)
	if not v12 then
		return
	end

	Network:FireClientConnection(p73, "ShakeCamera", "REMOTE_EVENT", n29, n30)
end
function t1.RemoveCyclicReferences(_, p75, p76) -- line: 1617
	-- upvalues: t1 (copy)
	local v444 = p76 or {}
	local t76 = {}

	for k in pairs(p75) do
		if not table.find(v444, p75[k]) then
			if typeof(p75[k]) ~= "table" then
				t76[k] = p75[k]
			else
				table.insert(v444, p75[k])
				t76[k] = p75[k]

				local v447 = t1:RemoveCyclicReferences(p75[k], v444)

				for k2 in pairs(t76[k]) do
					if not v447[k2] then
						t76[k][k2] = nil
					end
				end
			end
		end
	end

	return t76
end
function t1.IsOnScreen(_: {[any]: any}, p77, b9: boolean) -- line: 1641
	-- upvalues: t2 (copy)
	if typeof(p77) ~= "Instance" then
		return
	end

	os.clock()

	local Character = game.Players.LocalPlayer.Character
	local v453 = false
	local GetPlayerMousePosition = require(game.ReplicatedStorage.Systems.Player.Miscellaneous.GetPlayerMousePosition)
	local t78 = {}

	table.insert(t78, p77)
	table.insert(t78, Character)
	table.insert(t78, workspace.CurrentCamera)

	for k, _ in pairs(GetPlayerMousePosition.TransparentParts) do
		table.insert(t78, k)
	end

	local function checkForVisibility(p78) -- line: 1662
		-- upvalues: t78 (copy)
		local _, v677 = workspace.CurrentCamera:WorldToViewportPoint(p78.Position)

		if v677 and #workspace.CurrentCamera:GetPartsObscuringTarget({
			workspace.CurrentCamera.CFrame.Position,
			p78.Position
		}, t78) == 0 then
			return true
		end
	end

	if p77:IsA("Model") then
		local Humanoid = p77:FindFirstChild("Humanoid")

		for _, child in pairs(p77:GetChildren()) do
			if child:IsA("BasePart") and (Humanoid and (p77 == child.Parent and t2[child.Name]) or child.Transparency ~= 1 or b9) then
				v453 = checkForVisibility(child)

				if v453 then
					return v453
				end
			end
		end

		return v453
	end

	if p77:IsA("BasePart") and (p77.Transparency ~= 1 or b9) then
		v453 = checkForVisibility(p77)
	end

	return v453
end
function t1.CreateProgressBar(_: {[any]: any}, s27: string, n31: number) -- line: 1693
	local u465 = s27 or "Performing Action"
	local u466 = tonumber(n31) or 5
	local LocalPlayer = game.Players.LocalPlayer
	local clone = game.ReplicatedStorage.Assets.UI.ProgressBar:Clone()

	clone.Title.Text = `{ u465 }.`
	clone.Parent = LocalPlayer.PlayerGui:FindFirstChild("TemporaryUI")
	game.Debris:AddItem(clone, u466)
	task.spawn(function() -- line: 1703
		-- upvalues: clone (copy), u466 (ref), u465 (ref)
		local n32 = 0
		local n33 = 0
		local n34 = 0

		while clone.Parent do
			local v681 = n32 / u466
			local v682 = if v681 ~= 0 then 1 / v681 else 0

			clone.Bar.Clipping.Size = UDim2.fromScale(v681, 1)
			clone.Bar.Clipping.Top.Size = UDim2.fromScale(v682, 1)

			if n33 >= 0.3 then
				n33 = 0
				n34 += 1
				clone.Title.Text = `{ u465 }{ string.rep(".", n34 % 3 + 1) }`
			end

			local dt = game["Run Service"].Heartbeat:Wait()

			n32 = math.clamp(n32 + dt, 0, u466)
			n33 += dt
		end
	end)

	return clone
end

local ScreenGui2 = nil
local Frame = nil

function t1.FadeIn(_: {[any]: any}, t81: {[any]: any}) -- line: 1736
	-- upvalues: Frame (ref), Initializer (copy), ScreenGui2 (ref), TweenService (copy)
	if not t81 then
		t81 = {}
	end

	if Frame and Frame.Parent then
		Initializer.Debug("FadeIn cancelled b/c there's already a fade that exists!")

		return
	end

	if not ScreenGui2 then
		ScreenGui2 = Instance.new("ScreenGui")
		ScreenGui2.Name = "FadeUI"
		ScreenGui2.IgnoreGuiInset = true
		ScreenGui2.ResetOnSpawn = false
		ScreenGui2.DisplayOrder = 10
		ScreenGui2.Parent = Initializer.Player.PlayerGui
	end

	Frame = Instance.new("Frame")
	Frame.Name = "Fade"
	Frame.BackgroundTransparency = t81.StartTransparency or 1
	Frame.BackgroundColor3 = t81.Color or Color3.new()
	Frame.Size = UDim2.fromScale(1, 1)
	Frame.Parent = ScreenGui2

	if t81.InstantTween then
		Frame.BackgroundTransparency = t81.EndTransparency or 0

		return
	end

	local tween = TweenService:Create(Frame, t81.TweenInfo or TweenInfo.new(t81.Time or 0.325, Enum.EasingStyle.Linear), {
		BackgroundTransparency = t81.EndTransparency or 0
	})

	tween:Play()

	if t81.Yield then
		tween.Completed:Wait()
	end
end
function t1.FadeOut(_: {[any]: any}, t83: {[any]: any}) -- line: 1774
	-- upvalues: Frame (ref), Initializer (copy), ScreenGui2 (ref), TweenService (copy), Debris (copy)
	if not t83 then
		t83 = {}
	end

	if not Frame then
		Initializer.Debug("FadeOut cancelled b/c there's no fade that exists!")

		return
	end

	if not ScreenGui2 then
		Initializer.Debug("FadeOut called before ever calling FadeIn!")

		return
	end

	local tween = TweenService:Create(Frame, t83.TweenInfo or TweenInfo.new(t83.Time or 0.325, Enum.EasingStyle.Linear), {
		BackgroundTransparency = t83.Transparency or 1
	})

	tween:Play()
	Debris:AddItem(Frame, tween.TweenInfo.Time)

	if t83.Yield then
		tween.Completed:Wait()
	end

	Frame = nil
end
function t1.CreateWarning(_: {[any]: any}, s28: string, s29: string, p79) -- line: 1796
	local LocalPlayer = game.Players.LocalPlayer
	local s28_2 = LocalPlayer.PlayerGui.TemporaryUI:FindFirstChild(s28)

	if s28_2 then
		s28_2:Destroy()
	end

	local clone = (p79 or game.ReplicatedStorage.Assets.UI.Warning):Clone()

	clone.Name = s28
	clone.Title.Text = tostring(s29)
	clone.Parent = LocalPlayer.PlayerGui.TemporaryUI
	task.delay(3, function() -- line: 1809
		-- upvalues: clone (copy)
		if clone.Parent then
			if clone:GetAttribute("InstantDeletion") then
				clone:Destroy()

				return
			end

			game.Debris:AddItem(clone, 1)
			game.TweenService:Create(clone, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				BackgroundTransparency = 1
			}):Play()
			game.TweenService:Create(clone.Title, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				TextTransparency = 1,
				TextStrokeTransparency = 1,
				BackgroundTransparency = 1
			}):Play()
		end
	end)
end
function t1.DisplayBubble(_: {[any]: any}, p80, s30: string) -- line: 1823
	-- upvalues: Network (copy)
	if not p80 then
		return
	end

	if game["Run Service"]:IsServer() then
		Network:FireAllClientConnection("DisplayBubble", "REMOTE_EVENT", p80, s30)

		return
	end

	game.TextChatService:DisplayBubble(p80, s30)
end
function t1.ToggleControls(_: {[any]: any}, b10: boolean) -- line: 1833
	-- upvalues: Initializer (copy)
	local Controls = require(Initializer.Player.PlayerScripts:WaitForChild("PlayerModule")):GetControls()

	if not b10 then
		Controls:Disable()

		return
	end

	Controls:Enable()
end
function t1.ToggleResetButton(_, p82) -- line: 1845
	task.spawn(function() -- line: 1846
		-- upvalues: p82 (copy)
		game:GetService("StarterGui"):SetCore("ResetButtonCallback", p82)
	end)
end
function t1.ToggleSprinting(_, p84, p85, p86) -- line: 1853
	-- upvalues: Network (copy)
	Network:FireConnection("DisableSprinting", p84, not p85)

	if p86 then
		task.delay(p86, function() -- line: 1856
			-- upvalues: Network (copy), p84 (copy), p85 (copy)
			Network:FireConnection("DisableSprinting", p84, p85)
		end)
	end
end
function t1.CreateMoneyDisplay(_, p88) -- line: 1863
	-- upvalues: t1 (copy), DataHandler (copy), Sounds (copy), Initializer (copy)
	local NumberValue = Instance.new("NumberValue")

	NumberValue:GetPropertyChangedSignal("Value"):Connect(function() -- line: 1866
		-- upvalues: NumberValue (copy), t1 (copy), p88 (copy)
		local v684 = math.round(NumberValue.Value)
		local v685 = t1:ToCommas(v684)

		p88.CurrentBalance.Text = `{ v685 }$ `
	end)

	local Money = DataHandler:Get():WaitForChild("Stats"):FindFirstChild("Money", true)

	Money:GetPropertyChangedSignal("Value"):Connect(function() -- line: 1875
		-- upvalues: NumberValue (copy), Money (copy), p88 (copy)
		game.TweenService:Create(NumberValue, TweenInfo.new(1), {
			Value = Money.Value
		}):Play()
		p88.CurrentBalance.TextSize = p88.CurrentBalance.AbsoluteSize.Y
	end)
	NumberValue.Value = Money.Value
	p88.CurrentBalance.Text = `{ t1:ToCommas((math.round(NumberValue.Value))) }$ `
	p88.CurrentBalance.TextSize = p88.CurrentBalance.AbsoluteSize.Y
	p88.BuyMore.MouseEnter:Connect(function() -- line: 1886
		-- upvalues: Sounds (copy)
		Sounds:Play("hover")
	end)
	p88.BuyMore.MouseLeave:Connect(function() -- line: 1887
		-- upvalues: Sounds (copy)
		Sounds:Play("hoverEnd")
	end)
	p88.BuyMore.MouseButton1Click:Connect(function() -- line: 1888
		-- upvalues: Initializer (copy)
		local Shop = Initializer.PlayerSystems.Shop

		Initializer.PlayerSystems.SidebarHandler.SidebarMenus.Shop:ToggleMenu(true)
		Shop:SwitchTab("Robux")
	end)
end
function t1.ApplyVelocity(_: {[any]: any}, p89, n35: number, b11: boolean, n36: number?) -- line: 1897
	-- upvalues: Players (copy), Maid (copy), RunService (copy)
	if p89 and p89:IsA("Model") then
		p89 = p89.PrimaryPart
	end

	if not p89 then
		return nil
	end

	local AssemblyMass = p89.AssemblyMass

	for _, descendant in (p89.Parent:GetDescendants()) do
		if descendant:IsA("BasePart") and not descendant.Massless and descendant ~= p89 then
			AssemblyMass += descendant.AssemblyMass
		end
	end

	local Actors = require(game.ReplicatedStorage.Modules.Actors)
	local player = Players:GetPlayerFromCharacter(p89.Parent)
	local v509 = player and Actors.CurrentActors[player]
	local u510 = v509 and (not not v509.GetPivot and v509:GetPivot()) or p89.CFrame
	local LinearVelocity = Instance.new("LinearVelocity")

	LinearVelocity.MaxForce = AssemblyMass * 350
	LinearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
	LinearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
	LinearVelocity.LineDirection = Vector3.new(u510.LookVector.X, 0, u510.LookVector.Z)
	LinearVelocity.LineVelocity = n35 or 0
	LinearVelocity.Attachment0 = p89:FindFirstChild("RootAttachment") or p89:FindFirstChildOfClass("Attachment")
	LinearVelocity.Parent = p89

	local v512 = Janitor.new()

	if b11 then
		task.spawn(function() -- line: 1924
			-- upvalues: v512 (copy), RunService (copy), LinearVelocity (copy), p89 (ref), u510 (ref), v509 (copy), n36 (copy)
			v512:Add(RunService.Heartbeat:Connect(function(_: number) -- line: 1925
				-- upvalues: LinearVelocity (copy), p89 (ref), v512 (copy), u510 (ref), v509 (copy), n36 (copy)
				if not LinearVelocity.Active or not p89.Parent then
					v512:Destroy()
				end

				u510 = v509 and (not not v509.GetPivot and v509:GetPivot()) or p89.CFrame
				LinearVelocity.LineDirection = LinearVelocity.LineDirection:Lerp(Vector3.new(u510.LookVector.X, 0, u510.LookVector.Z), n36 or 0)
			end))
		end)
	end

	return LinearVelocity, v512
end

local tweenInfo = TweenInfo.new(0.25)
local t88 = {}
local t89 = {}

function t1.RevealPlayerAura(_: {[any]: any}, p90, n38: number, color3: Color3, n39: number?, t91: {[any]: any}) -- line: 1944
	-- upvalues: t1 (copy), t88 (copy), DataHandler (copy), Network (copy), Debris (copy), TweenService (copy), tweenInfo (copy), t89 (copy)
	local v519 = n39 or -1
	local v520 = nil
	if typeof(p90) == "Instance" then
		v520 = (p90:IsA("Player") and p90.Character or p90)
	end
	local v521 = v520 and game.Players:GetPlayerFromCharacter(v520)
	local LocalPlayer = game.Players.LocalPlayer
	local Character = LocalPlayer.Character

	if v520 and Character and (not v520:GetAttribute("Undetectable") or tostring(v520.Parent) == tostring(Character.Parent) or #t1:GetAliveSurvivorCharacters() <= 1) then
		local t92 = {
			Killers = Color3.new(1, 0, 0),
			Survivors = Color3.new(1, 0.75, 0),
			Spectating = Color3.new(1, 1, 1)
		}
		local v525 = v520:FindFirstChild("PlayerAura") or t88[v520]

		if v525 then
			return
		end

		local v526 = color3 or (t92[tostring(v520.Parent)] or (t92[tostring(v520)] or t92.Spectating))
		local AltHighlightsValue = DataHandler:Get().Settings.Game.AltHighlights.Value

		if v521 then
			Network:FireServerConnection("RevealedAura", "REMOTE_EVENT", v521, n38)
		end

		local clone

		if AltHighlightsValue then
			if v520:IsA("Model") and not v520.PrimaryPart then
				return
			end

			clone = game.ReplicatedStorage.Assets.UI.Highlight:Clone()
			clone.Name = "PlayerAura"
			clone.Adornee = v520:FindFirstChild("Head") or (v520:IsA("Model") and v520.PrimaryPart or v520)
			clone.Container.ImageColor3 = v526
			clone.Parent = LocalPlayer.PlayerGui.TemporaryUI
			t88[v520] = clone

			local ViewportFrame = clone.Container.ViewportFrame
			local v530 = if not v520:IsA("Model") then ViewportFrame.PartCenter.CFrame else ViewportFrame.ModelCenter.CFrame
			local Archivable = v520.Archivable

			v520.Archivable = true

			local clone5 = v520:Clone()

			v520.Archivable = Archivable

			if not clone5 then
				warn("i don't even know how this happens dude")

				return
			end

			if v520:IsA("Model") then
				clone5:SetPrimaryPartCFrame(v530)
			else
				clone5.CFrame = v530
			end

			clone5.Parent = ViewportFrame

			local t93 = {
				ViewportFrame,
				ViewportFrame.Parent
			}

			Debris:AddItem(clone, tonumber(n38) or 10)

			if not v525 then
				for _, v in pairs(t93) do
					TweenService:Create(v, TweenInfo.new(1), {
						ImageTransparency = 0
					}):Play()
				end
			else
				for _, v in pairs(t93) do
					v.ImageTransparency = 0
				end
			end

			if n38 ~= "inf" then
				local v538 = tonumber(n38) or 10

				task.delay(v538 - 1, function() -- line: 2044
					-- upvalues: clone (ref), t88 (copy), v520 (copy), t93 (copy), TweenService (copy)
					if not clone or not clone.Parent then
						return
					end

					clone.Name = "goodbai"

					if t88[v520] == clone then
						t88[v520] = nil
					end

					for _, v in pairs(t93) do
						TweenService:Create(v, TweenInfo.new(1), {
							ImageTransparency = 1
						}):Play()
					end
				end)
			end

			local v539 = clone.Adornee and (clone.Adornee:IsA("Model") and clone.Adornee.PrimaryPart or clone.Adornee:IsA("BasePart") and clone.Adornee)

			if v539 and v519 > 0 then
				if v519 < (v539.Position - Character.PrimaryPart.Position).Magnitude then
					for _, v in pairs(t93) do
						v.ImageTransparency = 1
					end
				end

				local v542 = nil

				while task.wait(0.5) and clone and clone.Parent do
					local v543 = v519 < (v539.Position - Character.PrimaryPart.Position).Magnitude

					if v542 ~= v543 then
						v542 = v543

						for _, v in pairs(t93) do
							game.TweenService:Create(v, tweenInfo, {
								ImageTransparency = not v543 and 0 or 1
							}):Play()
						end
					end
				end
			end
		else
			local t94 = {}

			if v525 and t89[v525] then
				t94 = t1:CopyTable(t89[v525])
				table.clear(t89[v525])
				t89[v525] = nil
			end

			for _, child in ipairs(v520:GetChildren()) do
				if child:IsA("Highlight") and child.Name ~= "PlayerAura" then
					child.Parent = nil
					table.insert(t94, child)
				end
			end

			clone = Instance.new("Highlight")
			clone.Name = "PlayerAura"
			clone.FillColor = v526
			clone.OutlineColor = v526
			clone.Parent = v520

			for v549, v550 in t91 or {} do
				clone[v549] = v550
			end

			if n38 ~= "inf" then
				local num = tonumber(n38)

				Debris:AddItem(clone, num or 10)
			end

			t89[clone] = t94

			local connection = v520.ChildAdded:Connect(function(child) -- line: 2122
				-- upvalues: clone (ref), t94 (ref)
				if not clone or not clone.Parent then
					return
				end

				if child.ClassName == "Highlight" and child.Name ~= "PlayerAura" then
					table.insert(t94, child)
				end
			end)

			if not v525 then
				local FillTransparency = clone.FillTransparency
				local OutlineTransparency = clone.OutlineTransparency

				clone.FillTransparency = 1
				clone.OutlineTransparency = 1
				TweenService:Create(clone, TweenInfo.new(1), {
					FillTransparency = FillTransparency,
					OutlineTransparency = OutlineTransparency
				}):Play()
			end

			if n38 ~= "inf" then
				local v555 = tonumber(n38) or 10

				task.delay(v555 - 1, function() -- line: 2143
					-- upvalues: connection (copy), clone (ref), v520 (copy), t94 (ref), t89 (copy), TweenService (copy)
					connection:Disconnect()

					if clone and clone.Parent then
						if v520 and v520.Parent then
							for _, v in pairs(t94) do
								if (v or v.Parent) and v.Name == "PlayerAura" then
									v.Parent = v520
								end
							end
						else
							for _, v in pairs(t94) do
								v:Destroy()
							end
						end

						table.clear(t94)
						t89[clone] = nil
						clone.Name = "goodbai"
						TweenService:Create(clone, TweenInfo.new(1), {
							FillTransparency = 1,
							OutlineTransparency = 1
						}):Play()
					end
				end)
			end

			local v556 = clone.Parent and (clone.Parent:IsA("Model") and clone.Parent.PrimaryPart or clone.Parent:IsA("BasePart") and clone.Parent)

			if v556 and v519 > 0 then
				if v519 < (v556.Position - Character.PrimaryPart.Position).Magnitude then
					clone.FillTransparency = 1
					clone.OutlineTransparency = 1
				end

				local v557 = nil

				while task.wait(0.5) and clone and clone.Parent do
					local v558 = v519 < (v556.Position - Character.PrimaryPart.Position).Magnitude

					if v557 ~= v558 then
						v557 = v558
						game.TweenService:Create(clone, tweenInfo, {
							FillTransparency = not v558 and 0.5 or 1,
							OutlineTransparency = not v558 and 0 or 1
						}):Play()
					end
				end
			end
		end
	end
end
function t1.BezierBoneTracking(_: {[any]: any}, rootPart, bones: {any}, startPoint: Vector3, controlPoint: Vector3, endPoint: Vector3, initialAlpha: number?, duration: number?)
	local self = {}
	self.StartPoint = startPoint
	self.ControlPoint = controlPoint
	self.EndPoint = endPoint
	self.Alpha = initialAlpha or 0
	self.Time = initialAlpha or 0
	self.Duration = duration or 1
	self._destroyed = false

	local numBones = #bones

	local function bezierPoint(t: number, p0: Vector3, p1: Vector3, p2: Vector3)
		local a = p0:Lerp(p1, t)
		local b = p1:Lerp(p2, t)
		return a:Lerp(b, t)
	end

	self._connection = RunService.Heartbeat:Connect(function()
		if self._destroyed then
			return
		end

		local alpha = self.Alpha or self.Time or 0
		if alpha <= 0 or numBones == 0 then
			return
		end

		for i, bone in ipairs(bones) do
			if bone and bone.Parent then
				local t = (i / numBones) * alpha
				local worldPos = bezierPoint(t, self.StartPoint, self.ControlPoint, self.EndPoint)

				local parent = bone.Parent
				local parentCFrame = (parent:IsA("Bone") and parent.TransformedWorldCFrame) or parent.CFrame
				local localCFrame = parentCFrame:ToObjectSpace(CFrame.new(worldPos))

				bone.Transform = localCFrame
			end
		end
	end)

	function self.Destroy(s)
		s._destroyed = true
		if s._connection then
			s._connection:Disconnect()
			s._connection = nil
		end
	end

	return self
end
function t1.CreateCameraOffset(_: {[any]: any}, rig, offset: Vector3, tag: string?, weight: number?)
	local value = Instance.new("Vector3Value")
	value.Name = "CameraOffset_" .. tostring(tag or "Untagged")
	value.Value = offset or Vector3.new()

	local camFolder = workspace:FindFirstChild("CameraOffsets")
	if not camFolder then
		camFolder = Instance.new("Folder")
		camFolder.Name = "CameraOffsets"
		camFolder.Parent = workspace
	end
	value.Parent = camFolder

	return value
end
function t1.ApplyUnsafeTouched(_: {[any]: any}, p91, b12: boolean?, p92: ((...any) -> ...any), n40: number) -- line: 2194
	assert(typeof(p91) == "Instance", "Bad instance, must be BasePart.")
	assert(type(p92) == "function", "Bad callback, must be function.")

	local _ = b12 or false
	local u565 = n40 or p91.Size.Magnitude * 2
	local u566 = nil
	local t96 = {
		Disconnect = function() -- line: 2203
			-- upvalues: u566 (ref)
			if u566 then
				u566:Disconnect()
				u566 = nil
			end
		end
	}

	p91.CanTouch = true
	u566 = p91.Touched:Connect(function(part) -- line: 2212
		-- upvalues: p91 (copy), u565 (ref), p92 (copy), t96 (copy)
		if (part.Position - p91.Position).Magnitude > u565 then
			return
		end

		p92(t96, part)
	end)

	return t96
end
function t1.GetAliveSurvivorCharacters(_) -- line: 2227
	-- upvalues: t1 (copy)
	local t97 = {}

	for _, child in workspace.Players.Survivors:GetChildren() do
		if t1:IsAlive(child) then
			table.insert(t97, child)
		end
	end

	return t97
end
function t1.ApplyOnTouched(_: {[any]: any}, p94, b13: boolean?, p95: ((...any) -> ...any)) -- line: 2242
	assert(typeof(p94) == "Instance", "Bad instance, must be BasePart.")
	assert(type(p95) == "function", "Bad callback, must be function.")

	local u576 = b13 or false
	local connection = nil

	connection = p94.Touched:Connect(function(part) -- line: 2248
		-- upvalues: p94 (copy), connection (ref), p95 (copy), u576 (ref)
		if not p94 or not p94.Parent then
			connection:Disconnect()

			return
		end

		p95(connection, part)

		if u576 and connection then
			connection:Disconnect()
		end
	end)

	return connection
end
function t1.RevealPlayerAuraTo(_: {[any]: any}, p96, p97, n41: number, color3: Color3?, n42: number?) -- line: 2298
	-- upvalues: Network (copy)
	if p96 and p96:IsA("Model") then
		p96 = game.Players:GetPlayerFromCharacter(p96)
	end

	Network:FireClientConnection(p96, "RevealPlayerAura", "REMOTE_EVENT", p97, n41, color3, n42)
end
function t1.RemovePlayerAuraFrom(_: {[any]: any}, p98, p99) -- line: 2309
	-- upvalues: v12 (copy), Network (copy), v11 (copy), t89 (copy), Debris (copy), TweenService (copy), t88 (copy)
	if not p98 then
		return
	end

	if v12 then
		if p99 then
			Network:FireClientConnection(p99, "RemovePlayerAura", "REMOTE_EVENT", p98)

			return
		end

		Network:FireAllClientConnection("RemovePlayerAura", "REMOTE_EVENT", p98)

		return
	end

	if v11 then
		local v587 = p98:IsA("Player") and p98.Character or p98
		local Character = game.Players.LocalPlayer.Character

		if v587 then
			local PlayerAura = v587:FindFirstChild("PlayerAura")

			if PlayerAura and tostring(Character.Parent) ~= tostring(v587.Parent) then
				local t101 = {}

				if t89[PlayerAura] then
					if v587 and v587.Parent then
						for _, v in pairs(t101) do
							if v or v.Parent then
								v.Parent = v587
							end
						end
					else
						for _, v in pairs(t101) do
							v:Destroy()
						end
					end

					table.clear(t89[PlayerAura])
					t89[PlayerAura] = nil
				end

				PlayerAura.Name = "goodbai"
				Debris:AddItem(PlayerAura, 1)
				TweenService:Create(PlayerAura, TweenInfo.new(1), {
					FillTransparency = 1,
					OutlineTransparency = 1
				}):Play()

				return
			end

			if t88[v587] then
				t88[v587]:Destroy()
				t88[v587] = nil
			end
		end
	end
end
function t1.GetClosestPlayerFromPosition(_: {[any]: any}, vector3: Vector3, t103: {[any]: any}) -- line: 2358
	-- upvalues: t1 (copy)
	local v598 = t103 or {}

	v598.MaxDistance = v598.MaxDistance or 9999
	v598.PlayerSelection = v598.PlayerSelection or "Survivors"
	v598.VerticalMultiplier = v598.VerticalMultiplier or 1

	local v599 = v598.IncludedSelection or {}

	for _, child in pairs(workspace.Players:GetChildren()) do
		if (v598.PlayerSelection == "All" or child.Name == v598.PlayerSelection) and child.Name ~= "Spectating" then
			for _, child3 in pairs(child:GetChildren()) do
				if not child3:GetAttribute("Undetectable") or v598.OverrideUndetectable or #t1:GetAliveSurvivorCharacters() <= 1 then
					table.insert(v599, child3)
				end
			end
		end
	end

	local t104 = {}

	for _, v in pairs(v599) do
		if t1:IsAlive(v) then
			local Actor = t1:GetActor(v)
			local Magnitude = (((Actor and (not not Actor.GetPivot and Actor:GetPivot()) or v.PrimaryPart.CFrame).Position - vector3) * Vector3.new(1, v598.VerticalMultiplier, 1)).Magnitude

			if Magnitude and not (Magnitude > (tonumber(v598.MaxDistance) or 999)) then
				table.insert(t104, {
					Player = v,
					Distance = Magnitude
				})
			end
		end
	end

	table.sort(t104, function(p100, p101) -- line: 2390
		return p100.Distance < p101.Distance
	end)

	if v598.ReturnTable then
		return t104
	end

	local v609 = t104[1]

	if v609 then
		return v609.Player, v609.Distance
	end
end
function t1.GetPlayerRootLookVector(_: {[any]: any}, p102) -- line: 2404
	-- upvalues: v11 (copy), Network (copy)
	if v11 or not p102 then
		return
	end

	os.clock()

	local t106 = {}
	local v613 = Network:FireClientConnection(p102, "GetLocalPosData", "REMOTE_FUNCTION")

	if v613 then
		v613:gsub("[%d%.%-e]+", function(p103) -- line: 2412
			-- upvalues: t106 (copy)
			table.insert(t106, (tonumber(p103)))
		end)
		v613 = Vector3.new(t106[4], t106[5], t106[6])
	end

	return v613 or p102.Character and (p102.Character.PrimaryPart and p102.Character.PrimaryPart.CFrame.LookVector)
end
function t1.OnPlayingStateChanged(p104: ((...any) -> ...any)) -- line: 2422
	local LocalPlayer = game.Players.LocalPlayer
	local v616 = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

	task.spawn(p104, (tostring(v616.Parent)))
	v616:GetPropertyChangedSignal("Parent"):Connect(function() -- line: 2426
		-- upvalues: p104 (copy), v616 (copy)
		p104((tostring(v616.Parent)))
	end)
end

local t107 = {}

function t1.OnPlayerAdded(p105: ((...any) -> ...any)) -- line: 2433
	-- upvalues: Players (copy), spawn (copy), t107 (copy)
	for _, player in (Players:GetPlayers()) do
		spawn(p105, player)
	end

	table.insert(t107, p105)
end

Players.PlayerAdded:Connect(function(player) -- line: 2441
	-- upvalues: t107 (copy), spawn (copy)
	for _, v622 in t107 do
		spawn(v622, player)
	end
end)

function t1.OnCharacterAdded(p106: ((...any) -> ...any)) -- line: 2447
	-- upvalues: t1 (copy)
	t1.OnPlayerAdded(function(p107) -- line: 2448
		-- upvalues: p106 (copy)
		if p107.Character then
			p106(p107.Character, p107)
		end

		p107.CharacterAdded:Connect(function() -- line: 2452
			-- upvalues: p106 (copy), p107 (copy)
			p106(p107.Character, p107)
		end)
	end)
end
function t1.ValueBaseToTable(_: {[any]: any}, p108) -- line: 2458
	local t109 = {}

	local function recurse(p109, p110) -- line: 2461
		-- upvalues: recurse (copy)
		for _, child in pairs(p109:GetChildren()) do
			local childName = child.Name

			if child:IsA("Folder") then
				p110[childName] = {}
				recurse(child, p110[childName])
			else
				p110[childName] = child.Value
			end
		end
	end

	recurse(p108, t109)

	return t109
end
function t1.ValueTableToBase(_: {[any]: any}, t111: {[any]: any}, p111, b14: boolean?) -- line: 2477
	local t112 = {
		number = "IntValue",
		boolean = "BoolValue",
		string = "StringValue"
	}
	local n43 = 0

	local function recurse(p112, p113) -- line: 2486
		-- upvalues: recurse (copy), t112 (copy), b14 (copy), n43 (ref)
		local t113 = {}

		for _, child in (p113:GetChildren()) do
			t113[child.Name] = child
		end

		for k, v in pairs(p112) do
			if k == "NonInstanced" then
				continue
			end

			if typeof(v) == "table" then
				local v712 = t113[k]

				if not v712 then
					v712 = Instance.new("Folder")
					v712.Name = k
					v712.Parent = p113
				end

				recurse(v, v712)

				continue
			end

			local v713 = t113[k]

			if not v713 then
				local v714 = t112[typeof(v)]

				if not v714 then
					warn(`[Util:ValueTableToBase | LOG]: { v714 } is not a valid datatype for { v }`)

					continue
				end

				v713 = Instance.new(v714)
				v713.Name = k
			end

			v713.Value = v
			v713.Parent = p113

			if b14 then
				n43 += 1

				if n43 >= 3 then
					n43 = 0
					task.wait()
				end
			end
		end
	end

	recurse(t111, p111)
end
function t1.EmitParticles(_, p115) -- line: 2534
	if typeof(p115) == "Instance" then
		p115 = p115:GetDescendants()
	end

	for _, v in ipairs(p115) do
		if v:IsA("ParticleEmitter") then
			local EmitCount = v:GetAttribute("EmitCount")
			local EmitDelay = v:GetAttribute("EmitDelay")
			local v641 = v:GetAttribute("EmitDuration") or (v:GetAttribute("Toggle") or not EmitCount)

			local function f() -- line: 2544
				-- upvalues: v641 (copy), v (copy), EmitCount (copy)
				if v641 then
					v.Enabled = true

					if typeof(v641) == "number" then
						task.delay(v641, function() -- line: 2549
							-- upvalues: v (copy)
							if v then
								v.Enabled = false
							end
						end)

						return
					end
				else
					v:Emit(EmitCount)
				end
			end

			if EmitDelay then
				task.delay(EmitDelay, f)
			else
				f()
			end
		end
	end
end

function t1.RoundNumber(_, value, places)
 local scale = 10 ^ (places or 0)
 return math.round(value * scale) / scale
end

return table.freeze(t1)

]==========]
 local object=put([==========[
ReplicatedStorage/Assets/Killers/Slasher/Behavior]==========],"ModuleScript");object.Source=[==========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);
local CombatUIRepairs = require(l_ReplicatedStorage_0.Modules.CombatUIRepairs);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            SlasherSupport.EndRage(v54);
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
						v70.AbilityType = "MainAbility";
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
						v81.AbilityType = "AltAbility1";
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
									AbilityType = "AltAbility2",
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            local targetHumanoid = v101 and v101:FindFirstChildOfClass("Humanoid");
                                            local targetRoot = v101 and v101.PrimaryPart;
                                            if not v101 or not v101.Parent or not targetHumanoid or not targetRoot then return end;
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    if v98 then
                                                        v98:Play(0.05);
                                                        v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    end;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if targetHumanoid.Health <= 0 then
                                                        for _, v107 in ((workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame") and workspace.Map.Ingame:GetChildren()) or {}) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - targetRoot.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent and v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        SlasherSupport.StartRage(v116);
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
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
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};]==========]
 local object=put([==========[
ServerStorage/Assets/Killers/Slasher/Behavior]==========],"ModuleScript");object.Source=[==========[
-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local l_Debris_0 = game:GetService("Debris");
local _ = game:GetService("Lighting");
local v7 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v8 = require(l_ReplicatedStorage_0.Modules.Actors);
local v9 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local v10 = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);
local CombatUIRepairs = require(l_ReplicatedStorage_0.Modules.CombatUIRepairs);
local v12 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v13 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v14 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v15 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v16 = require(l_ReplicatedStorage_0.Modules.Network);
local v17 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local _ = math.random;
local l_insert_0 = table.insert;
local l_sort_0 = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local l_close_0 = coroutine.close;
local v25 = l_RunService_0:IsClient();
local v26 = l_RunService_0:IsServer();
local v27 = l_RunService_0:IsStudio();
local v28 = TweenInfo.new(1);
local v29 = Random.new();
local v30 = TweenInfo.new(0.2);
local v31 = v25 and l_Players_0.LocalPlayer;
local v32 = v25 and workspace.CurrentCamera;
local function _(v33) --[[ Line: 42 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v27 (copy)
    if v27 then
        warn((("[Slasher]: %*"):format(v33)));
    end;
end;
local function v40(v35, v36, ...) --[[ Line: 56 ]] --[[ Name: __pcallMethod ]]
    -- upvalues: v27 (copy)
    assert(v35, "bad moduleInfo, must be a table");
    local l_status_0, l_result_0 = pcall(function(...) --[[ Line: 59 ]]
        -- upvalues: v35 (copy), v36 (copy)
        if v35[v36] then
            return v35[v36](...);
        else
            return;
        end;
    end, ...);
    if not l_status_0 then
        local v39 = ("Failed to call :%*() due to: %*"):format(v36, l_result_0);
        if v27 then
            warn((("[Slasher]: %*"):format(v39)));
        end;
    end;
    return l_status_0, l_result_0;
end;
local function _(v41, v42, v43) --[[ Line: 72 ]] --[[ Name: __getEnragedStat ]]
    return v41.State.isEnraged and v41.Config[("Enraged%*%*"):format(v42, v43)] or v41.Config[("%*%*"):format(v42, v43)];
end;
local _ = function(v45) --[[ Line: 79 ]] --[[ Name: __getDictionaryIndexes ]]
    -- upvalues: l_insert_0 (copy)
    local v46 = {};
    for v47, _ in pairs(v45) do
        l_insert_0(v46, v47);
    end;
    return v46;
end;
local function v53(v50, v51, v52) --[[ Line: 90 ]] --[[ Name: __playSound ]]
    -- upvalues: v7 (copy), v29 (copy)
    assert(v50.Config.Sounds[v51], "bad soundName, does not exist");
    return v7:Play(v50.Config.Sounds[v51], {
        Parent = v50.Rig.PrimaryPart, 
        PlaybackSpeed = v29:NextNumber(0.975, 1.025), 
        Looped = v52 or false, 
        Volume = 0.25
    });
end;
local function v60(v54) --[[ Line: 104 ]] --[[ Name: __resetEnragedState ]]
    -- upvalues: v26 (copy), v11 (copy), v7 (copy), v40 (copy), v16 (copy), v25 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), v12 (copy)
    local l_Rig_0 = v54.Rig;
    if v54.State.isEnraged and l_Rig_0 and l_Rig_0.Parent then
        v54.State.isEnraged = false;
        if v26 then
            SlasherSupport.EndRage(v54);
            v54:ChangeExpression("Default");
            local l_EnragedSFX_0 = v54.Instances.EnragedSFX;
            if l_EnragedSFX_0 then
                l_EnragedSFX_0:Destroy();
                v54.Instances.EnragedSFX = nil;
            end;
            v7:Play(v54.Config.Sounds.EnragedEnd, {
                Parent = v54.Rig.PrimaryPart
            });
            for _, v58 in v54.Instances.EnragedVisuals do
                v58.Enabled = false;
            end;
            v40(v54.Behavior, "EnragedEnd", v54.Behavior, v54);
            v16:FireClientConnection(v54.Player, ("%*EnrageStateAsync"):format(v54.Player.Name), "REMOTE_EVENT");
            return;
        elseif v25 then
            v54.AnimationType = nil;
            v54.MovementAnimSpeed = nil;
            v16:FireConnection("DisableSprinting", "ENRAGED", false);
            if v54.Meta.TargetedPlayer then
                v11:RevealPlayerAura(v54.TargetedPlayer, v54.Config.EnragedAuraLingerTime);
                v54.Meta.TargetedPlayer = nil;
            end;
            if v54.Instances.SpeedModifier then
                l_TweenService_0:Create(v54.Instances.SpeedModifier, v28, {
                    Value = 1
                }):Play();
                l_Debris_0:AddItem(v54.Instances.SpeedModifier, 1);
            end;
            local l_v11_SpeedMultiplier_0 = v11:CreateSpeedMultiplier(v54.Rig, 0.001, "Pacified");
            l_TweenService_0:Create(l_v11_SpeedMultiplier_0, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Value = 1
            }):Play();
            l_Debris_0:AddItem(l_v11_SpeedMultiplier_0, 1);
            v12.StaminaCap = nil;
        end;
    end;
end;
return {
    Abilities = {
        Slash = {
            LayoutOrder = 1, 
            Icon = "rbxassetid://97183429269286", 
            KeybindType = "MainAbility", 
            Cooldown = function(v61, v62) --[[ Line: 174 ]] --[[ Name: Cooldown ]]
                return v61.State.isEnraged and v61.Config[("Enraged%*Cooldown"):format(v62)] or v61.Config[("%*Cooldown"):format(v62)];
            end, 
            Callback = function(v63) --[[ Line: 175 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v11 (copy), l_TweenService_0 (copy), v28 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v13 (copy), v15 (copy), v40 (copy), v25 (copy)
                if v26 then
                    local l_Rig_1 = v63.Rig;
                    v63.AbilitiesDisabled = true;
                    v53(v63, "Swing");
                    local _ = v63.State.isEnraged;
                    if not v63.State.isEnraged or not v63.Config.EnragedSlashDamage then
                        local _ = v63.Config.SlashDamage;
                    end;
                    l_delay_0(0.075, function() --[[ Line: 187 ]]
                        -- upvalues: v63 (copy), v11 (ref), l_Rig_1 (copy), l_TweenService_0 (ref), v28 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        if v63.State.isEnraged then
                            local v67 = v11:ApplyVelocity(l_Rig_1.PrimaryPart, v63.Config.EnragedSlashLungeForce);
                            l_TweenService_0:Create(v67, v28, {
                                LineVelocity = v67.LineVelocity / 100
                            }):Play();
                            l_Debris_0:AddItem(v67, 0.6);
                        end;
                        l_wait_0(0.5);
                        v60(v63);
                        l_wait_0(0.275);
                        v63.AbilitiesDisabled = false;
                    end);
                    l_delay_0(v63.Config.SlashWindup, function() --[[ Line: 205 ]]
                        -- upvalues: v13 (ref), v63 (copy), v11 (ref), v15 (ref), v40 (ref), v53 (ref)
                        local l_v13_0 = v13;
                        local l_Player_0 = v63.Player;
                        local v70 = {
                            Size = Vector3.new(4.5, 6, 7.5, 0), 
                            CFrameOffset = CFrame.new(0, 0, -1.75)
                        };
                        local l_v63_0 = v63;
                        v70.Damage = l_v63_0.State.isEnraged and l_v63_0.Config.EnragedSlashDamage or l_v63_0.Config.SlashDamage;
                        v70.Time = v63.Config.SlashLinger;
                        v70.Knockback = 2;
                        v70.HitMultiple = true;
                        v70.ExecuteOnKill = true;
                        v70.Connections = {
                            Hit = function(v72, v73) --[[ Line: 217 ]] --[[ Name: Hit ]]
                                -- upvalues: v11 (ref), v15 (ref), v40 (ref), v63 (ref), v53 (ref)
                                v11:CreateSpeedMultiplier(v72, 1.5, "HitSpeedBonus", 1.25);
                                v15:ApplyStatus(v72, "Bleeding", {
                                    Level = 1, 
                                    Duration = 5
                                });
                                if v73 then
                                    v40(v63.Behavior, "OnSlashHit", v63.Behavior, v72);
                                    v53(v63, "Hit");
                                end;
                            end
                        };
                        l_v13_0 = l_v13_0:CreateHitbox(l_Player_0, v70);
                    end);
                    return;
                elseif v25 then
                    v63.Animations.Slash:Play(0.025);
                    if v63.State.isEnraged then
                        v63.Animations.EnragedSlash:Play(0.025);
                        return;
                    else
                        return;
                    end;
                else
                    return;
                end;
            end
        }, 
        Behead = {
            LayoutOrder = 2, 
            Icon = "rbxassetid://115283980500353", 
            KeybindType = "AltAbility1", 
            Cooldown = function(v74, v75) --[[ Line: 244 ]] --[[ Name: Cooldown ]]
                return v74.State.isEnraged and v74.Config[("Enraged%*Cooldown"):format(v75)] or v74.Config[("%*Cooldown"):format(v75)];
            end, 
            Callback = function(v76) --[[ Line: 245 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_delay_0 (copy), v13 (copy), v17 (copy), v8 (copy), v11 (copy), v15 (copy), v60 (copy), l_wait_0 (copy), v25 (copy), l_TweenService_0 (copy), l_Debris_0 (copy)
                if v26 then
                    local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);
                    v76.AbilitiesDisabled = true;
                    v53(v76, "Swing");
                    local v78 = false;
                    l_delay_0(v76.Config.BeheadWindup, function() --[[ Line: 256 ]]
                        -- upvalues: v13 (ref), v76 (copy), v78 (ref), v17 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref), l_wait_0 (ref), l_Rig_2 (copy)
                        local l_v13_1 = v13;
                        local l_Player_1 = v76.Player;
                        local v81 = {
                            Size = Vector3.new(8, 2, 7, 0), 
                            CFrameOffset = CFrame.new(0, 0, -2)
                        };
                        local l_v76_0 = v76;
                        v81.Damage = l_v76_0.State.isEnraged and l_v76_0.Config.EnragedBeheadDamage or l_v76_0.Config.BeheadDamage;
                        v81.Time = v76.Config.BeheadLinger;
                        v81.Knockback = 2;
                        v81.HitMultiple = true;
                        v81.DeathProfile = {
                            KillEffects = {
                                Decapitate = true
                            }
                        };
                        v81.Connections = {
                            Hit = function(v83, v84) --[[ Line: 268 ]] --[[ Name: Hit ]]
                                -- upvalues: v78 (ref), v17 (ref), v76 (ref), v8 (ref), v11 (ref), v15 (ref), v53 (ref), v60 (ref)
                                local l_Humanoid_0 = v83:FindFirstChildOfClass("Humanoid");
                                if l_Humanoid_0 and l_Humanoid_0.Health <= 0 then
                                    v78 = true;
                                    v17:IncrementAchievementProgress(v76.Player, "JasonBrutality");
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Killed a Survivor with Behead", 
                                            RewardType = "DifficultKillerAction"
                                        });
                                    end;
                                else
                                    v11:CreateSpeedMultiplier(v83, 1.5, "HitSpeedBonus", 0.9);
                                    v15:ApplyStatus(v83, "Helpless", {
                                        Level = 1, 
                                        Duration = 8
                                    });
                                    if v83.Parent.Name == "Survivors" then
                                        v8:IncrementActorStats(v76.Player, {
                                            Action = "Landed Behead hit", 
                                            RewardType = "EasyKillerAction"
                                        });
                                    end;
                                end;
                                if v84 then
                                    v53(v76, "Hit");
                                    v60(v76);
                                end;
                            end
                        };
                        l_v13_1:CreateHitbox(l_Player_1, v81);
                        l_wait_0(0.2);
                        v60(v76);
                        if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness", {
                                Level = 1, 
                                Duration = 2
                            });
                        end;
                        l_wait_0(1.1);
                        v76.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    if v25 then
                        v76.Animations.Behead:Play(0.025);
                        local l_v11_SpeedMultiplier_1 = v11:CreateSpeedMultiplier(v76.Rig, 1, "BeheadAbility");
                        l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.125), {
                            Value = v76.State.isEnraged and v76.Config.EnragedBeheadLunge or v76.Config.BeheadLunge
                        }):Play();
                        l_delay_0(0.4, function() --[[ Line: 331 ]]
                            -- upvalues: l_TweenService_0 (ref), l_v11_SpeedMultiplier_1 (copy), l_wait_0 (ref), l_Debris_0 (ref)
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 0.2
                            }):Play();
                            l_wait_0(0.6);
                            l_TweenService_0:Create(l_v11_SpeedMultiplier_1, TweenInfo.new(0.3), {
                                Value = 1
                            }):Play();
                            l_Debris_0:AddItem(l_v11_SpeedMultiplier_1, 0.3);
                        end);
                    end;
                    return;
                end;
            end
        }, 
        GashingWound = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://96900331272883", 
            KeybindType = "AltAbility2", 
            Cooldown = function(v87, v88) --[[ Line: 347 ]] --[[ Name: Cooldown ]]
                return v87.State.isEnraged and v87.Config[("Enraged%*Cooldown"):format(v88)] or v87.Config[("%*Cooldown"):format(v88)];
            end, 
            Callback = function(v89) --[[ Line: 348 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), v53 (copy), l_insert_0 (copy), l_sort_0 (copy), l_delay_0 (copy), v13 (copy), v11 (copy), v9 (copy), v40 (copy), v7 (copy), v17 (copy), v8 (copy), v16 (copy), l_wait_0 (copy), v60 (copy), l_TweenService_0 (copy), v30 (copy)
                if v26 then
                    v89.AbilitiesDisabled = true;
                    v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);
                    v53(v89, "GashingWoundSwing");
                    local v90 = v89.State.isEnraged and v89.Config.EnragedGashingWoundDamage or v89.Config.GashingWoundDamage;
                    local v91 = v89.Config.GashingWoundHitData();
                    local v92 = {};
                    for v93, _ in pairs(v91) do
                        l_insert_0(v92, v93);
                    end;
                    local l_v92_0 = v92;
                    l_sort_0(l_v92_0);
                    v92 = l_v92_0[1] + 0.166;
                    local _ = os.clock();
                    local v97 = nil;
                    local v98 = nil;
                    for v99, v100 in v91 do
                        l_delay_0(v99, function() --[[ Line: 365 ]]
                            -- upvalues: v99 (copy), v92 (copy), v97 (ref), v13 (ref), v89 (copy), v90 (copy), v100 (copy), v53 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                            if v92 <= v99 and not v97 then
                                return;
                            else
                                v13:CreateHitbox(v89.Player, {
                                    Size = Vector3.new(8, 4, 8, 0), 
                                    CFrame = v97 and v97.PrimaryPart and v97.PrimaryPart.CFrame * CFrame.new(0, 0, -1) or nil, 
                                    CFrameOffset = not v97 and CFrame.new(0, 0, -2.25) or nil, 
                                    Damage = v90 / v100.DamageDivisor, 
                                    Time = v100.Time, 
                                    Knockback = 0, 
                                    HitMultiple = true, 
                                    Connections = {
                                        Hit = function(v101, v102) --[[ Line: 379 ]] --[[ Name: Hit ]]
                                            -- upvalues: v53 (ref), v89 (ref), v99 (ref), v97 (ref), v11 (ref), v9 (ref), v40 (ref), v98 (ref), v7 (ref), v17 (ref), v8 (ref)
                                            local targetHumanoid = v101 and v101:FindFirstChildOfClass("Humanoid");
                                            local targetRoot = v101 and v101.PrimaryPart;
                                            if not v101 or not v101.Parent or not targetHumanoid or not targetRoot then return end;
                                            if v102 then
                                                v53(v89, "Hit");
                                            end;
                                            if v99 <= 0.5 and not v97 then
                                                local l_v11_EntityType_0, _ = v11:GetEntityType(v101);
                                                if not l_v11_EntityType_0 then
                                                    return;
                                                else
                                                    v9.AddProfile(v101, {
                                                        AnchorDelay = true, 
                                                        Velocity = v89.Rig.PrimaryPart.CFrame.LookVector * 70, 
                                                        Applied = os.clock() + 10
                                                    });
                                                    v97 = v101;
                                                    v40(v89.Behavior, "GashingWoundStart", v89.Behavior, v89);
                                                    v11:SetUpCutscene(v89.Rig, v101, v89.Config.GashingWoundCutsceneOffset or CFrame.identity, "Gashing");
                                                    v11:GiveInvincible(v89.Rig, "Gashing");
                                                    local l_GashingWound_0 = v89.Cache.GashingWound;
                                                    l_GashingWound_0:Play(0);
                                                    l_GashingWound_0.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    v98 = v11:LoadAnimationFromID(v101, v89.Config.Animations.GashingWound.PlayerRig, true);
                                                    if v98 then
                                                        v98:Play(0.05);
                                                        v98.TimePosition = v89.Cache.GashingWoundStart.TimePosition;
                                                    end;
                                                    v89.Cache.GashingWoundStart:Stop(0);
                                                    v7:PlayVoiceline(v89, "GashingWoundHit", {
                                                        Priority = 2
                                                    });
                                                    if targetHumanoid.Health <= 0 then
                                                        for _, v107 in ((workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Ingame") and workspace.Map.Ingame:GetChildren()) or {}) do
                                                            if v107:IsA("Model") and (v107.Name == "SubspaceTripmine" or string.match(v107.Name, "TaphTripmine")) then
                                                                local v108 = v107.PrimaryPart or v107:FindFirstChildWhichIsA("BasePart");
                                                                if v108 and (v108.Position - targetRoot.Position).Magnitude <= 20 then
                                                                    v17:IncrementAchievementProgress(v89.Player, "JasonFool");
                                                                    break;
                                                                end;
                                                            end;
                                                        end;
                                                    end;
                                                    if v101.Parent and v101.Parent.Name == "Survivors" then
                                                        v8:IncrementActorStats(v89.Player, {
                                                            Action = "Landed Gashing Wound hit", 
                                                            RewardType = "RegularKillerAction"
                                                        });
                                                    end;
                                                end;
                                            end;
                                        end
                                    }
                                });
                                return;
                            end;
                        end);
                    end;
                    l_delay_0(v92, function() --[[ Line: 441 ]]
                        -- upvalues: v97 (ref), v53 (ref), v89 (copy), v11 (ref), v16 (ref), l_wait_0 (ref), v98 (ref), v9 (ref), v60 (ref), v40 (ref)
                        local v109 = v97 and 4.25 or 0.5;
                        if v97 then
                            v53(v89, "GashingWoundHit");
                        else
                            v11:RemoveInvincible(v89.Rig, "Gashing");
                            v53(v89, "GashingWoundMiss");
                        end;
                        v16:FireClientConnection(v89.Player, ("%*GashingWoundStateAsync"):format(v89.Player.Name), "REMOTE_EVENT", v97 and "HIT" or "NONE");
                        l_wait_0(v109 - 1.75);
                        if v98 then
                            v98:Stop(0);
                        end;
                        v11:ToggleAnchored(v97, "Gashing", false);
                        if v11:IsAlive(v97) then
                            l_wait_0();
                            local v110 = RaycastParams.new();
                            v110.FilterDescendantsInstances = workspace.Players:GetDescendants();
                            v110.FilterType = Enum.RaycastFilterType.Exclude;
                            local v111 = workspace:Raycast(v89.Rig.PrimaryPart.Position, v89.Rig.PrimaryPart.CFrame.LookVector * 100, v110);
                            local v112 = v111 and math.min(v111.Distance, 3) or 3;
                            if v112 < 3 then
                                v112 = -(v97.PrimaryPart.Size.Z / 2) - (3 - v112) * 2;
                            end;
                            local v113 = v89.Rig.PrimaryPart.CFrame * CFrame.new(0, 2, -3);
                            v97:PivotTo(v113);
                            local v114 = v89.Rig.PrimaryPart.CFrame.LookVector * (v112 / 3 * 75) + Vector3.new(0, 25, 0, 0);
                            v9.EnableRagdoll(v97, 1.25);
                            if v97.PrimaryPart then
                                v97.PrimaryPart.AssemblyLinearVelocity = v114;
                            end;
                        end;
                        l_wait_0(1);
                        v60(v89);
                        v40(v89.Behavior, "GashingWoundEnd", v89.Behavior, v89);
                        if v89.Rig and v89.Rig.PrimaryPart then
                            v11:ToggleAnchored(v89.Rig, "Gashing", false);
                        end;
                        l_wait_0(0.5);
                        SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);
                        v11:RemoveInvincible(v89.Rig, "Gashing");
                    end);
                    return;
                else
                    local l_v11_SpeedMultiplier_2 = v11:CreateSpeedMultiplier(v89.Rig, 1, "BeheadAbility");
                    l_TweenService_0:Create(l_v11_SpeedMultiplier_2, v30, {
                        Value = 0.001
                    }):Play();
                    v89.Instances.GashingWoundSlowness = l_v11_SpeedMultiplier_2;
                    return;
                end;
            end
        }, 
        RagingPace = {
            LayoutOrder = 3, 
            Icon = "rbxassetid://86530225037587", 
            KeybindType = "AltAbility3", 
            Callback = function(v116) --[[ Line: 515 ]] --[[ Name: Callback ]]
                -- upvalues: v26 (copy), l_delay_0 (copy), v11 (copy), v40 (copy), v53 (copy), l_Debris_0 (copy), l_wait_0 (copy), v60 (copy), v16 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v12 (copy)
                if v26 then
                    v116.AbilitiesDisabled = true;
                    l_delay_0(v116.Config.EnragedStartup, function() --[[ Line: 522 ]]
                        -- upvalues: v116 (copy), v11 (ref), v40 (ref), v53 (ref), l_Debris_0 (ref), l_wait_0 (ref), v60 (ref)
                        v116:ChangeExpression("Enraged");
                        v116.State.isEnraged = true;
                        SlasherSupport.StartRage(v116);
                        v40(v116.Behavior, "EnragedReveal", v116.Behavior, v116);
                        v116.Instances.EnragedSFX = v53(v116, "EnragedStart", false);
                        l_Debris_0:AddItem(v116.Instances.EnragedSFX, v116.Config.EnragedTime);
                        for _, v118 in v116.Instances.EnragedVisuals do
                            v118.Enabled = true;
                        end;
                        l_wait_0(v116.Config.EnragedTime - v116.Config.EnragedStartup);
                        v60(v116);
                    end);
                    l_delay_0(1, function() --[[ Line: 542 ]]
                        -- upvalues: v116 (copy)
                        v116.AbilitiesDisabled = false;
                    end);
                    return;
                else
                    v116.Animations.EnragedStart:Play(0.025);
                    v116.AnimationType = "Enraged";
                    v116.MovementAnimSpeed = 1.425;
                    v116.State.isEnraged = true;
                    v16:FireConnection("DisableSprinting", "ENRAGED", true);
                    local l_v11_FOVMultiplier_0 = v11:CreateFOVMultiplier(v116.Player, 1, "RagingZoom");
                    l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0), {
                        Value = 0.925
                    }):Play();
                    v116.Instances.SpeedModifier = v11:CreateSpeedMultiplier(v116.Rig, 1, "ENRAGED");
                    l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Value = 0.1
                    }):Play();
                    l_delay_0(0.5, function() --[[ Line: 560 ]]
                        -- upvalues: l_TweenService_0 (ref), v116 (copy)
                        l_TweenService_0:Create(v116.Instances.SpeedModifier, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Value = v116.Config.EnragedSpeed / v116.Config.Speed
                        }):Play();
                    end);
                    local l_v11_ClosestPlayerFromPosition_0 = v11:GetClosestPlayerFromPosition(v116.Rig.PrimaryPart.Position);
                    if l_v11_ClosestPlayerFromPosition_0 then
                        v116.Meta.TargetedPlayer = l_v11_ClosestPlayerFromPosition_0;
                        v11:RevealPlayerAura(l_v11_ClosestPlayerFromPosition_0, v116.Config.EnragedTime + 2);
                    end;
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
                    l_delay_0(0.5, function() --[[ Line: 609 ]]
                        -- upvalues: l_TweenService_0 (ref), l_v11_FOVMultiplier_0 (copy)
                        l_TweenService_0:Create(l_v11_FOVMultiplier_0, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0), {
                            Value = 1
                        }):Play();
                    end);
                    l_delay_0(1, function() --[[ Line: 612 ]]
                        -- upvalues: l_Debris_0 (ref), l_v11_FOVMultiplier_0 (copy), l_RunService_0 (ref), v116 (copy), v12 (ref)
                        l_Debris_0:AddItem(l_v11_FOVMultiplier_0, 1);
                        local v122 = os.clock();
                        local v123 = nil;
                        v123 = l_RunService_0.Heartbeat:Connect(function(_) --[[ Line: 616 ]]
                            -- upvalues: v122 (copy), v116 (ref), v12 (ref), v123 (ref)
                            local v125 = math.clamp((os.clock() - v122) / v116.Config.EnragedStaminaCapLerpTime, 0, 1);
                            v12.StaminaCap = v116.Config.MaxStamina + (v116.Config.EnragedStaminaCap - v116.Config.MaxStamina) * v125;
                            if not v116.State.isEnraged then
                                v123:Disconnect();
                                v123 = nil;
                                v12.StaminaCap = v116.Config.MaxStamina;
                            end;
                        end);
                        v116.Maid:Add(v123);
                    end);
                    return;
                end;
            end
        }
    }, 
    Created = function(_, v127) --[[ Line: 635 ]] --[[ Name: Created ]]
        -- upvalues: v14 (copy), l_insert_0 (copy), v26 (copy), v17 (copy), l_spawn_0 (copy), v11 (copy), v16 (copy), v27 (copy), v60 (copy), l_delay_0 (copy), l_TweenService_0 (copy), v30 (copy), l_Debris_0 (copy)
        v127.Maid = v14.new();
        v127.Meta = {};
        v127.Instances = {};
        v127.State = {};
        v127.NetworkConnections = {};
        v127.ConnectionDictionary = {};
        v127.State.isEnraged = false;
        local v128 = {};
        for _, v130 in (v127.Rig:GetDescendants()) do
            if v130.Name == "RagingPace" then
                l_insert_0(v128, v130);
            end;
        end;
        v127.Instances.EnragedVisuals = v128;
        if v26 then
            if workspace:GetAttribute("JasonSpecialDay") then
                v17:IncrementAchievementProgress(v127.Player, "JasonSpecialDay");
            end;
            l_spawn_0(function() --[[ Line: 665 ]]
                -- upvalues: v127 (copy), v11 (ref)
                v127.Cache.GashingWoundStart = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWoundStart);
                v127.Cache.GashingWound = v11:LoadAnimationFromID(v127.Rig, v127.Config.Animations.GashingWound.KillerRig);
            end);
            return;
        else
            l_insert_0(v127.NetworkConnections, {
                ("%*EnrageStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*EnrageStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function() --[[ Line: 673 ]]
                -- upvalues: v27 (ref), v60 (ref), v127 (copy)
                if v27 then
                    warn("[Slasher]: EnrageStateAsync was called, resetting enraged state!");
                end;
                v60(v127);
            end);
            l_insert_0(v127.NetworkConnections, {
                ("%*GashingWoundStateAsync"):format(v127.Player.Name), 
                "REMOTE_EVENT"
            });
            v16:SetConnection(("%*GashingWoundStateAsync"):format(v127.Player.Name), "REMOTE_EVENT", function(v131) --[[ Line: 679 ]]
                -- upvalues: v27 (ref), v127 (copy), l_delay_0 (ref), l_TweenService_0 (ref), v30 (ref), l_Debris_0 (ref)
                local v132 = ("GashingWoundStateAsync was called, new state: %*"):format(v131);
                if v27 then
                    warn((("[Slasher]: %*"):format(v132)));
                end;
                v132 = v127.Instances.GashingWoundSlowness;
                l_delay_0(v131 == "HIT" and 4.75 or 1, function() --[[ Line: 683 ]]
                    -- upvalues: l_TweenService_0 (ref), v132 (copy), v30 (ref), l_Debris_0 (ref)
                    l_TweenService_0:Create(v132, v30, {
                        Value = 1
                    }):Play();
                    l_Debris_0:AddItem(v132, 0.2);
                end);
            end);
            return;
        end;
    end, 
    Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;
        -- upvalues: v26 (copy), v27 (copy), v16 (copy)
        v134.Maid:Destroy();
        local v135 = ("%* | Destroyed Maid!"):format(v26 and "SERVER" or "CLIENT");
        if v27 then
            warn((("[Slasher]: %*"):format(v135)));
        end;
        for v136, v137 in v134.ConnectionDictionary do
            local v138 = ("%* | Disconnected connection: %*"):format(v26 and "SERVER" or "CLIENT", v137);
            if v27 then
                warn((("[Slasher]: %*"):format(v138)));
            end;
            v137:Disconnect();
            v134.ConnectionDictionary[v136] = nil;
        end;
        for v139, v140 in v134.NetworkConnections do
            local v141 = ("%* | Disconnected network connection: %*/%*"):format(v26 and "SERVER" or "CLIENT", v140[2], v140[1]);
            if v27 then
                warn((("[Slasher]: %*"):format(v141)));
            end;
            v16:RemoveConnection(v140[1], v140[2]);
            v134.NetworkConnections[v139] = nil;
        end;
        for _, v143 in v134.Instances do
            if typeof(v143) == "table" then
                for _, v145 in v143 do
                    if v145 and v145.Parent then
                        local v146 = ("%* | Removed instance reference: %*"):format(v26 and "SERVER" or "CLIENT", v145);
                        if v27 then
                            warn((("[Slasher]: %*"):format(v146)));
                        end;
                        v145:Destroy();
                    end;
                end;
            else
                v143:Destroy();
            end;
        end;
    end, 
    OnIntroduction = function(_, _, v149, v150) --[[ Line: 721 ]] --[[ Name: OnIntroduction ]]
        -- upvalues: v11 (copy), v31 (copy), l_delay_0 (copy), l_TweenService_0 (copy)
        local v151 = script.IntroWideDoor:Clone();
        v151:PivotTo(v149.PrimaryPart.CFrame);
        v151.Parent = v149;
        for _, v153 in (v151.Joints:GetChildren()) do
            v153.Part1 = v151.Parts:FindFirstChild(v153.Name, true);
            v153.Part0 = v149.PrimaryPart;
        end;
        local l_v11_FOVMultiplier_1 = v11:CreateFOVMultiplier(v31, 0.4, "JasonIntroScene", v150);
        l_delay_0(0.78, function() --[[ Line: 732 ]]
            -- upvalues: l_v11_FOVMultiplier_1 (copy), l_TweenService_0 (ref)
            l_v11_FOVMultiplier_1.Value = 0.35;
            l_TweenService_0:Create(l_v11_FOVMultiplier_1, TweenInfo.new(2.5, Enum.EasingStyle.Back), {
                Value = 0.45
            }):Play();
        end);
    end, 
    OnVictory = function(_, v156, v157, _, _) --[[ Line: 738 ]] --[[ Name: OnVictory ]]
        -- upvalues: v31 (copy), l_spawn_0 (copy), v32 (copy), l_wait_0 (copy), l_TweenService_0 (copy), l_close_0 (copy), v10 (copy)
        if v156 == "Start" then
            local l_PlayerGui_0 = v31.PlayerGui;
            local l_ScreenGui_0 = Instance.new("ScreenGui");
            l_ScreenGui_0.Name = "JasonOutroOverlay";
            l_ScreenGui_0.ResetOnSpawn = false;
            l_ScreenGui_0.IgnoreGuiInset = true;
            l_ScreenGui_0.Parent = l_PlayerGui_0;
            v157.Meta.StartThread = l_spawn_0(function() --[[ Line: 748 ]]
                -- upvalues: v32 (ref), v31 (ref), l_wait_0 (ref), l_TweenService_0 (ref)
                v32.FieldOfView = 35;
                v31:SetAttribute("FOVMultipliersDisabled", true);
                l_wait_0(1.53);
                local l_ColorCorrectionEffect_1 = Instance.new("ColorCorrectionEffect");
                l_ColorCorrectionEffect_1.Name = "JasonOutroCCEffect";
                l_ColorCorrectionEffect_1.Parent = game.Lighting;
                local l_BlurEffect_0 = Instance.new("BlurEffect");
                l_BlurEffect_0.Name = "JasonOutroBlurEffect";
                l_BlurEffect_0.Parent = game.Lighting;
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.42), {
                    FieldOfView = 46
                }):Play();
                l_wait_0(0.42);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    TintColor = Color3.fromRGB(190, 0, 3), 
                    Brightness = 0.4, 
                    Contrast = 0.2, 
                    Saturation = 0.5
                }):Play();
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
                    Size = 30
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.17);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 2
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 35
                }):Play();
                l_wait_0(0.35);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 105, 105), 
                    Brightness = 0, 
                    Contrast = 0, 
                    Saturation = 0
                }):Play();
                l_wait_0(0.61);
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(0.125), {
                    TintColor = Color3.fromRGB(255, 226, 226)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(0.15), {
                    FieldOfView = 32
                }):Play();
                l_wait_0(0.29);
                l_TweenService_0:Create(l_BlurEffect_0, TweenInfo.new(0.125), {
                    Size = 1
                }):Play();
                l_TweenService_0:Create(l_ColorCorrectionEffect_1, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    TintColor = Color3.fromRGB(255, 255, 255)
                }):Play();
                l_TweenService_0:Create(v32, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    FieldOfView = 55
                }):Play();
            end);
            return;
        else
            if v156 == "End" then
                local l_JasonOutroOverlay_0 = v31.PlayerGui:FindFirstChild("JasonOutroOverlay");
                if l_JasonOutroOverlay_0 then
                    l_JasonOutroOverlay_0:Destroy();
                end;
                v31:SetAttribute("FOVMultipliersDisabled", nil);
                if v157 and v157.Meta.StartThread then
                    l_close_0(v157.Meta.StartThread);
                end;
                v10:SetAsCurrentLighting();
            end;
            return;
        end;
    end, 
    OnExecutionClientAsync = function(_, v166, _) --[[ Line: 802 ]] --[[ Name: OnExecutionClientAsync ]]
        v166.Animations.Slash:Stop(0);
        v166.Animations.EnragedSlash:Stop(0);
    end, 
    OnExecution = function(_, v169, v170) --[[ Line: 807 ]] --[[ Name: OnExecution ]]
        -- upvalues: l_delay_0 (copy), v9 (copy)
        if not v169.Rig then
            return;
        else
            local v171 = v170.Name == "Guest1337";
            local v172 = (v171 and -v169.Rig.PrimaryPart.CFrame.RightVector or v169.Rig.PrimaryPart.CFrame.LookVector) * 100;
            local v173 = v171 and 4.6 or 1.125;
            l_delay_0(v173, function() --[[ Line: 817 ]]
                -- upvalues: v9 (ref), v170 (copy), v172 (copy), v171 (copy)
                v9.AddProfile(v170, {
                    Velocity = v172, 
                    KillEffects = if v171 then {
                        Decapitate = true
                    } else nil
                });
                local l_Humanoid_1 = v170:FindFirstChildOfClass("Humanoid");
                if l_Humanoid_1 then
                    l_Humanoid_1.BreakJointsOnDeath = false;
                    l_Humanoid_1.Health = 0;
                end;
            end);
            return;
        end;
    end
};]==========]
end
local function install()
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

end
local function restore()
assert(not game:GetService("RunService"):IsRunning(), "Stop Play first.")
local backup
for _, item in game.ServerStorage:GetChildren() do
    if item.Name:match("^PrebalanceCleanupBackup_") and (not backup or item.Name > backup.Name) then backup = item end
end
assert(backup, "No prebalance cleanup backup found.")
for _, record in backup.Sources:GetChildren() do
    assert(record.Target.Value and record.Target.Value.Source == record.Installed.Value, "Later Source edits exist; preserve them before restoring.")
end
for _, record in backup.Assets:GetChildren() do
    local target = record.Target.Value
    local destination = record.OriginalParent.Value
    assert(target and target.Parent == record and destination, "Archived asset moved or missing.")
    assert(not destination:FindFirstChild(target.Name), "Another asset already occupies " .. target.Name .. "; preserve it before restoring.")
end
for _, record in backup.Sources:GetChildren() do record.Target.Value.Source = record.Value end
for _, record in backup.Assets:GetChildren() do record.Target.Value.Parent = record.OriginalParent.Value end
for _, name in {"AddedSupport", "AddedCamera"} do
    local added = backup:FindFirstChild(name)
    if added and added.Value then added.Value:Destroy() end
end
backup:Destroy()
print("Previous menus, title handoff, camera/tint code and Jason assets restored. Save and restart Play.")

end
setup();install()
assert(not game.ReplicatedStorage.Assets.Killers:FindFirstChild("Jason"))
assert(not game.ServerStorage.Assets.Killers:FindFirstChild("Jason"))
assert(game.ReplicatedStorage.Systems.Player.Game.DeathFlow.Source=="death choices stay")
assert(game.ServerScriptService.Server.Systems.Core.DeathLifecycle.Source=="death choices stay")
for _,command in game.ServerScriptService.Server.Modules.Commands:GetChildren()do assert(command.Source=="original command "..command.Name)end
assert(game.ReplicatedStorage.Systems.Character.Game.AzureCameraOffsets)
local count=#game.ServerStorage:GetChildren();install();assert(#game.ServerStorage:GetChildren()==count)
restore();assert(game.ReplicatedStorage.Assets.Killers.Jason==originals["ReplicatedStorage/Assets/Killers/Jason"])
assert(not game.ReplicatedStorage.Systems.Character.Game:FindFirstChild("AzureCameraOffsets"))
for fail=1,8 do
 setup();local panel=game.ReplicatedStorage.Systems.Player.UI.Menus.ModPanel;local before=panel.Source
 failAt=writes+2+fail
 assert(not pcall(install));assert(panel.Source==before)
 assert(game.ReplicatedStorage.Assets.Killers.Jason==originals["ReplicatedStorage/Assets/Killers/Jason"])
 assert(not game.ServerScriptService.Server.Systems.Core:FindFirstChild("PrebalanceCleanup"))
end
setup();game.ReplicatedStorage.Systems.Player.UI.Menus.ModPanel.Source="new custom edits"
assert(not pcall(install));assert(game.ReplicatedStorage.Assets.Killers.Jason)
setup();install();game.ReplicatedStorage.Modules.Util.Source..="\nlocal later=true";assert(not pcall(restore))
print("PASS installer: Jason archived/restored, command scripts and death choices retained, idempotence, eight write-failure rollbacks, unsupported/newer edit protection")
