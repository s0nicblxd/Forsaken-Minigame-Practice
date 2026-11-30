local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local ServerStorage=game:GetService("ServerStorage")
local Network=require(ReplicatedStorage.Modules.Network)
local Showcase=require(ReplicatedStorage.Modules.PlayerList.Profile.Showcase)
local Support={Version=1}
local images={}
local rate=setmetatable({},{__mode="k"})
local links={}
local function value(parent,name,default)
 local object=parent:FindFirstChild(name)
 if not object then object=Instance.new("StringValue");object.Name=name;object.Value=default;object.Parent=parent end
 return object
end
function Support.ValidPicks(player,picks)
 if type(picks)~="table"then return false end
 local seen={}
 for key in pairs(picks)do if type(key)~="number"or key%1~=0 or key<1 or key>3 then return false end end
 for i=1,3 do
  local item=picks[i]
  if type(item)~="string"or #item>160 then return false end
  if item~=Showcase.Empty then
   if seen[item]or not Showcase:CanPick(player,item)then return false end
   seen[item]=true
  end
 end
 return true
end
function Support.ValidBackground(background)
 return type(background)=="string"and #background<=128 and(background==""or background=="Lobby"or images[background]~=nil)
end
local function profile(player)
 local data=player:FindFirstChild("PlayerData")
 return data and data:FindFirstChild("Profile")
end
local function allowed(player,name)
 local now=os.clock();local state=rate[player]
 if not state then state={};rate[player]=state end
 if state[name]and now-state[name]<.2 then return false end
 state[name]=now;return true
end
function Support.SetPicks(player,picks)
 if not Support.ValidPicks(player,picks)then return false end
 local folder=profile(player)
 if not folder or not allowed(player,"showcase")then return false end
 for i=1,3 do value(folder,"Showcase"..i,Showcase.Empty).Value=picks[i]end
 return true
end
function Support.SetBackground(player,background)
 if not Support.ValidBackground(background)then return false end
 local folder=profile(player)
 if not folder or not allowed(player,"background")then return false end
 value(folder,"Background","").Value=background=="Lobby"and""or background
 return true
end
function Support.EnsureData(data)
 local folder=data:FindFirstChild("Profile")
 if not folder then folder=Instance.new("Folder");folder.Name="Profile";folder.Parent=data end
 local defaults={"Stat:TimePlayed","Stat:SurvivorKills","Stat:KillerKills"}
 for i=1,3 do value(folder,"Showcase"..i,defaults[i])end
 value(folder,"Background","")
 return folder
end
local function loadImages()
 images={}
 local seen={}
 for _,storage in {ReplicatedStorage,ServerStorage}do
  local assets=storage:FindFirstChild("Assets");local maps=assets and assets:FindFirstChild("Maps")
  if maps then for _,map in maps:GetChildren()do
   if not seen[map.Name]then
    local module=map:FindFirstChild("Config")
    if module and module:IsA("ModuleScript")then
     local ok,config=pcall(require,module)
     local image=ok and type(config)=="table"and(config.RenderImage or config.Image or config.render_image)
     if type(image)=="string"and #image<=256 and image:match("^rbxassetid://%d+$")then images[map.Name]=image;seen[map.Name]=true end
    end
   end
  end end
 end
end
local function hook(player)
 task.spawn(function()
  local data=player:WaitForChild("PlayerData",60)
  if not data or player.Parent~=Players then return end
  Support.EnsureData(data)
  local connections={};links[player]=connections
  local settings=data:FindFirstChild("Settings")
  for _,name in {"HideSurvivorLevel","HideKillerLevel"}do
   local setting=settings and settings:FindFirstChild(name,true)
   if setting then
    local function update()player:SetAttribute(name,setting.Value==true)end
    update();table.insert(connections,setting.Changed:Connect(update))
   end
  end
  local afk=settings and settings:FindFirstChild("AFK",true)
  if afk then
   local function update()Network:FireAllClientConnection("FBProfileAFKChanged","REMOTE_EVENT",player,afk.Value==true)end
   update();table.insert(connections,afk.Changed:Connect(update))
  end
 end)
end
function Support.Start()
 if Support.Running then return end
 Support.Running=true;loadImages()
 Network:SetConnection("FBProfileShowcase","REMOTE_EVENT",function(player,picks)return Support.SetPicks(player,picks)end)
 Network:SetConnection("FBProfileBackground","REMOTE_EVENT",function(player,background)return Support.SetBackground(player,background)end)
 Network:SetConnection("FBProfileImages","REMOTE_FUNCTION",function()
  local result={};for name,image in images do result[name]={render_image=image}end;return result
 end)
 Network:SetConnection("FBProfileMapNames","REMOTE_FUNCTION",function()
  local names={};for name in images do table.insert(names,name)end;table.sort(names);return names
 end)
 Network:SetConnection("FBProfileAFK","REMOTE_FUNCTION",function()
  local result={};for _,player in Players:GetPlayers()do
   local data=player:FindFirstChild("PlayerData");local setting=data and data:FindFirstChild("Settings");setting=setting and setting:FindFirstChild("AFK",true)
   if setting and setting.Value then result[player.Name]=true end
  end;return result
 end)
 Players.PlayerAdded:Connect(hook)
 Players.PlayerRemoving:Connect(function(player)
  for _,connection in links[player]or{}do connection:Disconnect()end
  links[player]=nil;rate[player]=nil
 end)
 for _,player in Players:GetPlayers()do hook(player)end
end
return Support
