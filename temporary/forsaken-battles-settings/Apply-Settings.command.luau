assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local storage=game:GetService("ServerStorage")
local bundle=storage:FindFirstChild("ThanksgivingSettingsPort")or workspace:FindFirstChild("ThanksgivingSettingsPort")
assert(bundle,"Import ThanksgivingSettingsPort.rbxmx into ServerStorage first.")
local function find(path)local object=game;for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end;return object end
local changes={{path=[========[
ServerScriptService/Server/Miscellaneous/Other/MiscConnections]========],before=[========[
	Network:SetConnection("UpdateSettings", "REMOTE_EVENT", function(Player: Player, Setting: ValueBase, Value: any)
		local plrData = Player:FindFirstChild("PlayerData")
		if not Setting or typeof(Setting) ~= "Instance" or not plrData or not plrData:IsAncestorOf(Setting) then return end

		if Value == nil then
			local templateSettings = ServerScriptService.Server.Systems.Data.PlayerData.Template.Settings
			local defaultVal = ServerUtil:FindFirstChildOfCondition(templateSettings, function(child) 
				return child.Name == Setting.Name and child:IsA("ValueBase") 
			end, true)

			if not defaultVal then 
				warn(`[UpdateSettings] A default value has not been found for {Setting.Name}!`) 
				return 
			end
			Value = defaultVal.Value
		else
			if type(Value) ~= type(Setting.Value) then 
				warn(`[UpdateSettings] Expected value to be a {type(Setting.Value)}, instead got {type(Value)}`) 
				return 
			end

			local optionsStr = Setting:GetAttribute("Options")
			if optionsStr and not table.find(string.split(optionsStr, "|"), tostring(Value)) then 
				warn(`[UpdateSettings] Value is not a valid option of {Setting.Name}`) 
				return 
			end

			local minVal, maxVal = Setting:GetAttribute("MinValue"), Setting:GetAttribute("MaxValue")
			if minVal and maxVal and (type(Value) == "number") then
				if Value < minVal or Value > maxVal then
					warn(`[UpdateSettings] Value {Value} is not within allowed range of setting {Setting.Name}`)
					return
				end
			end

			if Setting.Parent and Setting.Parent.Name == "Keybinds" then
				local isValidKey = pcall(function() return Enum.KeyCode[Value] end)
				local isValidInput = pcall(function() return Enum.UserInputType[Value] end)

				if not (isValidKey or isValidInput) then
					warn(`[UpdateSettings] Not a valid input object`) 
					return 
				end
			end
		end

		Setting.Value = Value
	end)
]========],after=[========[
	Network:SetConnection("UpdateSettings", "REMOTE_EVENT", function(Player, Setting, Value)
        return require(game.ReplicatedStorage.Modules.SettingsCatalog).Update(Player, Setting, Value, ServerScriptService.Server.Systems.Data.PlayerData.Template.Settings)
    end)
]========]},{path=[========[
ServerScriptService/Server/Systems/Data/PlayerData]========],before=[========[
safecall(ApplyDataToFolder, Data, PlayerData)]========],after=[========[
safecall(ApplyDataToFolder, Data, PlayerData)
        require(game.ReplicatedStorage.Modules.SettingsCatalog).Normalize(PlayerData.Settings, script.Template.Settings)]========]},{path=[========[
ReplicatedStorage/Modules/Spectating]========],before=[========[
local v69 = v68 and v68[input.KeyCode]]========],after=[========[
local settings = game.Players.LocalPlayer:FindFirstChild("PlayerData")
            settings = settings and settings:FindFirstChild("Settings")
            local v69 = require(game.ReplicatedStorage.Modules.SettingsCatalog).SpectateDirection(settings, input.KeyCode.Name, v68 and v68[input.KeyCode])]========]},{path=[========[
ReplicatedStorage/Systems/Character/QualityOfLife/DirectionalMovement]========],before=[========[
local function UpdateNeckDirection()]========],after=[========[
local function UpdateNeckDirection()
            local data = LocalPlayer:FindFirstChild("PlayerData")
            local settings = data and data:FindFirstChild("Settings")
            local noHead = settings and settings:FindFirstChild("NoHeadMovement", true)
            if noHead and noHead.Value then t5.NeckLook = CFrame.identity; Neck.C0 = t4.Neck; return end]========]},{path=[========[
ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay]========],before=[========[
if not (v83 > (tonumber(u43) or 0)) and v83 > 50 and v83 % 3 ~= 1 then]========],after=[========[
if Util:GetSettingValue("StaminaCountByOne") ~= true and not (v83 > (tonumber(u43) or 0)) and v83 > 50 and v83 % 3 ~= 1 then]========]}}
local modules=game.ReplicatedStorage.Modules
local menuParent=find("ReplicatedStorage/Systems/Player/UI/Menus")
local previous=menuParent:FindFirstChild("Settings")
local template=find("ServerScriptService/Server/Systems/Data/PlayerData/Template/Settings")
assert(previous and previous:IsA("ModuleScript"),"Existing Settings module missing.")
for _,name in {"Settings","SettingsCatalog","SettingsColorPalette"}do assert(bundle:FindFirstChild(name),"Missing imported "..name)end
for _,change in changes do
 change.object=find(change.path);change.original=change.object.Source
 if change.original:find(change.after,1,true)then change.result=change.original
 else
  local first,last=change.original:find(change.before,1,true)
  assert(first and not change.original:find(change.before,last+1,true),"Unsupported Source: "..change.path..". Nothing changed; send its current Source.")
  change.result=change.original:sub(1,first-1)..change.after..change.original:sub(last+1)
 end
end
for _,name in {"SettingsCatalog","SettingsColorPalette"}do
 local existing=modules:FindFirstChild(name)
 assert(not existing or existing:IsA("ModuleScript")and existing.Source==bundle[name].Source,"Different existing "..name..". Nothing changed.")
end
if previous:GetAttribute("FBSettingsPortVersion")==1 then print("Settings menu already installed.");return end
local Catalog=require(bundle.SettingsCatalog)
local stagedTemplate=template:Clone()
Catalog.Apply(stagedTemplate)
local replacement=bundle.Settings:Clone()
replacement:SetAttribute("FBSettingsPortVersion",1)
-- Preserve working custom connections where the donor handler is unchanged.
local oldConnections=previous:FindFirstChild("SettingConnections")
local newConnections=replacement:FindFirstChild("SettingConnections")
local donorHandlers={Brightness=true,Contrast=true,Saturation=true,Exposure=true,UIScale=true,ColorblindFilter=true,SoundIndicators=true,SoundIndicatorBrightness=true,SeeThroughAccessories=true,ZoomToggle=true,DropItem=true,["DropItem~Console"]=true,AmbienceVolume=true,DisableVoiceFilters=true,SensitiveSFXMode=true,ShowPing=true,StaminaCenterSize=true,LargeKillerTransparent=true,LowDetailMode=true}
if oldConnections and newConnections then
 for _,child in oldConnections:GetChildren()do
  if child:IsA("ModuleScript")and not donorHandlers[child.Name]then
   local donor=newConnections:FindFirstChild(child.Name);if donor then donor:Destroy()end
   child:Clone().Parent=newConnections
  end
 end
end
local backup=Instance.new("Folder");backup.Name="ThanksgivingSettingsBackup_"..os.time();backup.Parent=storage
local menuTarget=Instance.new("ObjectValue");menuTarget.Name="MenuParent";menuTarget.Value=menuParent;menuTarget.Parent=backup
local templateTarget=Instance.new("ObjectValue");templateTarget.Name="TemplateParent";templateTarget.Value=template.Parent;templateTarget.Parent=backup
local originals=Instance.new("Folder");originals.Name="Originals";originals.Parent=backup
for i,change in changes do
 local saved=Instance.new("StringValue");saved.Name="Source"..i;saved.Value=change.original;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
 local installed=Instance.new("StringValue");installed.Name="Installed";installed.Value=change.result;installed.Parent=saved
end
local added={}
local templateParent=template.Parent
local ok,err=pcall(function()
 for _,name in {"SettingsCatalog","SettingsColorPalette"}do
  if not modules:FindFirstChild(name)then local helper=bundle[name]:Clone();helper.Parent=modules;table.insert(added,helper)end
 end
 previous.Parent=originals;template.Parent=originals
 replacement.Parent=menuParent;stagedTemplate.Parent=templateParent
 for _,change in changes do change.object.Source=change.result end
end)
if not ok then
 for _,change in changes do pcall(function()change.object.Source=change.original end)end
 replacement:Destroy();stagedTemplate:Destroy();previous.Parent=menuParent;template.Parent=templateParent
 for _,helper in added do helper:Destroy()end
 backup:Destroy();error("Settings install rolled back: "..tostring(err))
end
for i,helper in added do local saved=Instance.new("ObjectValue");saved.Name="Added"..i;saved.Value=helper;saved.Parent=backup end
print("Settings UI, catalog, saving and resets installed. Save and start a fresh playtest. Backup: "..backup:GetFullName())
