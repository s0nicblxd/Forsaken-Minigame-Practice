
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


local originalIsA=Methods.IsA
function Methods:IsA(class)return class=="ValueBase"and self.ClassName:match("Value$")~=nil or originalIsA(self,class)end
function Methods:IsDescendantOf(parent)local object=self.Parent;while object do if object==parent then return true end;object=object.Parent end;return false end
function Methods:GetAttributes()return table.clone(self._attrs)end
local Enum={KeyCode={},UserInputType={}}
for _,name in {"LeftShift","LeftAlt","F","Backspace","G","Z","Q","E","R","T","ButtonA","ButtonB"}do Enum.KeyCode[name]={Name=name}end
Enum.UserInputType.MouseButton1={Name="MouseButton1"}
local function typeof(value)return type(value)=="table"and value._props and "Instance"or type(value)end
fresh()

local now=100;local realTime=os.time;local os={clock=function()return now end,time=realTime}
local function signal()
 local entries={}
 return {Connect=function(_,fn)local entry={active=true};function entry:Disconnect()self.active=false end;table.insert(entries,{entry,fn});return entry end,
 Fire=function(_,...)for _,entry in entries do if entry[1].active then entry[2](...)end end end}
end
function Methods:WaitForChild(name)return self:FindFirstChild(name)end
local newInstance=Instance.new
function Instance.new(class,parent)local object=newInstance(class,parent);object.Changed=signal();return object end
local function require(module)return module._module or module end
local task={spawn=function(fn,...)return fn(...)end}
local players=child(game,"Players");players.PlayerAdded=signal();players.PlayerRemoving=signal()
function players:GetPlayers()return self:GetChildren()end
local rep=game.ReplicatedStorage
rep.Modules.DataHandler={Get=function(_,player)return player:FindFirstChild("PlayerData")end}
rep.Modules.Schematics={Achievements={General={LayoutOrder=1,Achievements={Earned={Title="Earned badge",Description="Completed",Icon="rbxassetid://123"},Locked={Title="Locked"},Progress={Title="Progress",Requirement=10}}}},GroupRankTranslations={Developer=250}}
local events={};local broadcasts={}
rep.Modules.Network={SetConnection=function(_,name,kind,fn)events[name]=fn end,FireAllClientConnection=function(_,...)table.insert(broadcasts,{...})end}
local Showcase=(function()
-- Decompiled with Potassium's decompiler.

local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local Achievements = require(ReplicatedStorage.Modules.Schematics.Achievements);
local DataHandler = require(ReplicatedStorage.Modules.DataHandler);
local GroupRankTranslations = require(ReplicatedStorage.Modules.Schematics.GroupRankTranslations);
local u1 = {
    Slots = 3,
    Empty = "None",
    StatIcon = "rbxassetid://85028537352780",
    AchievementIcon = "rbxassetid://72098417941304",
    Stats = {{Name="TimePlayed",Folder="General",Title="Time Played",IsTime=true,Pinned=true},{Name="InGameTime",Folder="General",Title="In-Game Time",IsTime=true,Pinned=false},{Name="TotalKills",Folder="General",Title="Total Kills",IsTime=false,Pinned=false},{Name="TotalDeaths",Folder="General",Title="Total Deaths",IsTime=false,Pinned=false},{Name="SurvivorKills",Folder="SurvivorStats",Title="Survivor Kills",IsTime=false,Pinned=true},{Name="SurvivorDeaths",Folder="SurvivorStats",Title="Survivor Deaths",IsTime=false,Pinned=false},{Name="BestSurvivorTime",Folder="SurvivorStats",Title="Best Survivor Time",IsTime=true,Pinned=false},{Name="BestSurvivorKillstreak",Folder="SurvivorStats",Title="Best Survivor Killstreak",IsTime=false,Pinned=false},{Name="KillerKills",Folder="KillerStats",Title="Killer Kills",IsTime=false,Pinned=true},{Name="KillerDeaths",Folder="KillerStats",Title="Killer Deaths",IsTime=false,Pinned=false},{Name="BestKillerTime",Folder="KillerStats",Title="Best Killer Time",IsTime=true,Pinned=false},{Name="BestKillerKillstreak",Folder="KillerStats",Title="Best Killer Killstreak",IsTime=false,Pinned=false}},
    DevBackgrounds = {}
};

local function formatTime(p2: number) -- Line: 69
    local v3 = p2 // 86400;
    local v4 = p2 % 86400 // 3600;
    local v5 = p2 % 3600 // 60;

    if v3 > 0 then
        return `{v3}d {v4}h {v5}m`;
    end;

    if v4 > 0 then
        return `{v4}h {v5}m`;
    end;

    return `{v5}m`;
end;

local function withCommas(p6: number) -- Line: 84
    local string_gsub = string.gsub;
    local string_reverse = string.reverse;
    local math_floor_ret = math.floor(p6);
    local v7 = string_gsub(string_reverse((tostring(math_floor_ret))), "(%d%d%d)", "%1,");

    return string.gsub(string.reverse(v7), "^,", "");
end;

local function getStat(p8: string) -- Line: 91
    -- upvalues: u1 (copy)
    for _, v in u1.Stats do
        if v.Name == p8 then
            return v;
        end;
    end;

    return nil;
end;

local function isFinished(p9: userdata, p10: userdata, p11: any) -- Line: 102
    if p10:IsA("BoolValue") then
        return p10.Value;
    end;

    if not p10:IsA("IntValue") then
        return false;
    end;

    local Requirement = p11.Requirement;

    if typeof(Requirement) == "function" then
        local v12;
        v12, Requirement = pcall(Requirement, p9, p10.Value);

        if not v12 then
            Requirement = nil;
        end;
    end;

    local v13;

    if typeof(Requirement) == "number" then
        v13 = Requirement <= p10.Value;
    else
        v13 = false;
    end;

    return v13;
end;

local function findAchievement(p14: string) -- Line: 119
    -- upvalues: Achievements (copy)
    for i, v in Achievements do
        local v15 = v.Achievements and v.Achievements[p14];

        if v15 then
            return v15, i, v;
        end;
    end;

    return nil, nil, nil;
end;

local function statOption(p16: userdata, p17: table, p18: number) -- Line: 130
    -- upvalues: DataHandler (copy), withCommas (copy), u1 (copy)
    local v19 = DataHandler:Get(p16, 0);

    if v19 then
        v19 = v19:FindFirstChild("Stats");
    end;

    if v19 then
        v19 = v19:FindFirstChild(p17.Folder);
    end;

    if v19 then
        v19 = v19:FindFirstChild(p17.Name);
    end;

    if not (v19 and (v19:IsA("NumberValue") or v19:IsA("IntValue"))) then
        return nil;
    end;

    local v20 = {
        Section = "Stats",
        Id = `Stat:{p17.Name}`,
        Title = p17.Title
    };
    local v21;

    if p17.IsTime then
        local Value = v19.Value;
        local v22 = Value // 86400;
        local v23 = Value % 86400 // 3600;
        local v24 = Value % 3600 // 60;

        if v22 > 0 then
            v21 = `{v22}d {v23}h {v24}m`;
        elseif v23 > 0 then
            v21 = `{v23}h {v24}m`;
        else
            v21 = `{v24}m`;
        end;
    else
        v21 = withCommas(v19.Value);
    end;

    v20.Description = v21;
    v20.Icon = u1.StatIcon;
    v20.Order = p18;
    v20.Pinned = p17.Pinned == true;

    return v20;
end;

local function achievementOption(p25: userdata, p26: string) -- Line: 151
    -- upvalues: Achievements (copy), DataHandler (copy), isFinished (copy), u1 (copy)
    local v28, v27, v29 = findAchievement(p26);
    local v30 = DataHandler:Get(p25, 0);

    if v30 then
        v30 = v30:FindFirstChild("Achievements");
    end;

    if v30 then
        if v27 then
            v27 = v30:FindFirstChild(v27);
        end;
    else
        v27 = v30;
    end;

    if v27 then
        v27 = v27:FindFirstChild(p26);
    end;

    if not (v28 and (v27 and isFinished(p25, v27, v28))) then
        return nil;
    end;

    local v31 = {
        Section = "Achievements",
        Pinned = false,
        Id = `Achievement:{p26}`,
        Title = tostring(v28.Title or p26),
        Description = tostring(v28.Description or "")
    };
    local v32;

    if typeof(v28.Icon) == "string" and v28.Icon ~= "" then
        v32 = v28.Icon;
    else
        v32 = u1.AchievementIcon;
    end;

    v31.Icon = v32;
    v31.Order = (tonumber(v29.LayoutOrder) or 0) * 1000 + (tonumber(v28.LayoutOrder) or 0);

    return v31;
end;

function u1.GetOption(p33: table, p34: userdata, p35: string) -- Line: 178
    -- upvalues: u1 (copy), statOption (copy), achievementOption (copy)
    local string_match_ret, v36 = string.match(p35, "^(%a+):(.+)$");

    if string_match_ret ~= "Stat" or not v36 then
        if string_match_ret == "Achievement" and v36 then
            return achievementOption(p34, v36);
        end;

        return nil;
    end;

    local v37 = nil;

    for _, v in u1.Stats do
        if v.Name == v36 then
            v37 = v;
            break;
        end;
    end;

    if v37 then
        return statOption(p34, v37, 0);
    end;

    return nil;
end;

function u1.GetOptions(p38: table, p39: userdata) -- Line: 191
    -- upvalues: u1 (copy), statOption (copy), DataHandler (copy), achievementOption (copy)
    local v40 = {};

    for i, v in u1.Stats do
        local v41 = statOption(p39, v, i);

        if v41 then
            table.insert(v40, v41);
        end;
    end;

    local v42 = DataHandler:Get(p39, 0);

    if v42 then
        v42 = v42:FindFirstChild("Achievements");
    end;

    for _, v in not v42 and {} or v42:GetChildren() do
        for _, child in v:GetChildren() do
            local v43 = achievementOption(p39, child.Name);

            if v43 then
                table.insert(v40, v43);
            end;
        end;
    end;

    table.sort(v40, function(p44: table, p45: table) -- Line: 211
        if p44.Section ~= p45.Section then
            return p44.Section == "Stats";
        end;

        if p44.Order == p45.Order then
            return p44.Title < p45.Title;
        end;

        return p44.Order < p45.Order;
    end);

    return v40;
end;

function u1.CanPick(p46: table, p47: userdata, p48: string) -- Line: 222
    -- upvalues: u1 (copy)
    return u1:GetOption(p47, p48) ~= nil;
end;

function u1.GetSaved(p49: table, p50: userdata) -- Line: 228
    -- upvalues: DataHandler (copy), u1 (copy)
    local v51 = DataHandler:Get(p50, 0);

    if v51 then
        v51 = v51:FindFirstChild("Profile");
    end;

    local v52 = {};

    for i = 1, u1.Slots do
        local v53;

        if v51 then
            v53 = v51:FindFirstChild((`Showcase{i}`));
        else
            v53 = v51;
        end;

        v52[i] = not (v53 and v53:IsA("StringValue")) and "" or v53.Value;
        local _ = i;
    end;

    return v52;
end;

function u1.GetShown(p54: table, p55: userdata) -- Line: 241
    -- upvalues: u1 (copy)
    local Saved = u1:GetSaved(p55);
    local v56 = {};
    local v57 = {};

    for i = 1, u1.Slots do
        local v58 = Saved[i];
        local v59;

        if v56[v58] or not u1:CanPick(p55, v58) then
            v59 = nil;
        else
            v59 = u1:GetOption(p55, v58);
        end;

        if v59 then
            v56[v59.Id] = true;
        end;

        v57[i] = v59;
        local _ = i;
    end;

    return v57;
end;

function u1.IsDev() return false end;

return u1;
end)()
rep.Modules.PlayerList={Profile={Showcase={_module=Showcase}}}
local Support=(function()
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

end)()
local function fixture(name)
 local player=child(players,name,"Player");player.UserId=10;local data=child(player,"PlayerData");local stats=child(data,"Stats")
 local settings=child(data,"Settings");local privacy=child(settings,"Privacy");local general=child(settings,"Game")
 for _,key in {"HideSurvivorLevel","HideKillerLevel"}do local value=child(privacy,key,"BoolValue");value.Value=false end
 local afk=child(general,"AFK","BoolValue");afk.Value=false
 for _,group in {"General","SurvivorStats","KillerStats"}do child(stats,group)end
 for _,entry in Showcase.Stats do local value=child(stats[entry.Folder],entry.Name,"NumberValue");value.Value=entry.Name=="TimePlayed"and 3660 or 7 end
 local achievements=child(data,"Achievements");local group=child(achievements,"General")
 local earned=child(group,"Earned","BoolValue");earned.Value=true
 local locked=child(group,"Locked","BoolValue");locked.Value=false
 local progress=child(group,"Progress","IntValue");progress.Value=9
 Support.EnsureData(data)
 return player,data
end
local player,data=fixture("Tester")

local SettingsCatalog=(function()
local Catalog = {}
Catalog.Version = 1
Catalog.Entries = {{["category"]="Keybinds",["section"]="GENERAL",["key"]="Sprinting",["title"]="Sprint Keybind",["default"]="LeftShift",["description"]="",["kind"]="Keybind",["order"]=1},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ShiftLock",["title"]="Shift Lock Keybind",["default"]="LeftAlt",["description"]="",["kind"]="Keybind",["order"]=2},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Interact",["title"]="Interact Keybind",["default"]="F",["description"]="",["kind"]="Keybind",["order"]=3},{["category"]="Keybinds",["section"]="GENERAL",["key"]="DropItem",["title"]="Drop Item Keybind",["default"]="Backspace",["description"]="",["kind"]="Keybind",["order"]=4},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Emote",["title"]="Emote Keybind",["default"]="G",["description"]="",["kind"]="Keybind",["order"]=5},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ZoomToggle",["title"]="Zoom In Keybind",["default"]="Z",["description"]="",["kind"]="Keybind",["order"]=6},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="MainAbility",["title"]="Main Ability Keybind",["default"]="MouseButton1",["description"]="",["kind"]="Keybind",["order"]=7},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility1",["title"]="Alt Ability 1 Keybind",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=8},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility2",["title"]="Alt Ability 2 Keybind",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=9},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility3",["title"]="Alt Ability 3 Keybind",["default"]="R",["description"]="",["kind"]="Keybind",["order"]=10},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility4",["title"]="Alt Ability 4 Keybind",["default"]="T",["description"]="",["kind"]="Keybind",["order"]=11},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectateNext",["title"]="Spectate Next",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=12},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectatePrevious",["title"]="Spectate Previous",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=13},{["category"]="Game",["section"]="GENERAL",["key"]="AFK",["title"]="AFK Mode",["default"]=false,["description"]="Marks you as AFK.",["kind"]="Bool",["order"]=14},{["category"]="Game",["section"]="GENERAL",["key"]="VIPTitleEnabled",["title"]="VIP Title Enabled",["default"]=true,["description"]="Whether your free VIP title appears in chat.",["kind"]="Bool",["order"]=15},{["category"]="Game",["section"]="DISPLAY",["key"]="FieldOfView",["title"]="Field Of View",["default"]=70,["description"]="",["kind"]="Number",["order"]=16,["min"]=50,["max"]=120,["step"]=1,["suffix"]="°"},{["category"]="Game",["section"]="DISPLAY",["key"]="Brightness",["title"]="Brightness",["default"]=0,["description"]="",["kind"]="Number",["order"]=17,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Contrast",["title"]="Contrast",["default"]=0,["description"]="",["kind"]="Number",["order"]=18,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Saturation",["title"]="Saturation",["default"]=0,["description"]="",["kind"]="Number",["order"]=19,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Exposure",["title"]="Exposure",["default"]=0,["description"]="",["kind"]="Number",["order"]=20,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="AltHighlights",["title"]="Display Auras Without Highlights",["default"]=false,["description"]="",["kind"]="Bool",["order"]=21},{["category"]="Game",["section"]="DISPLAY",["key"]="LargeKillerTransparent",["title"]="Large Killer Transparent",["default"]=false,["description"]="",["kind"]="Bool",["order"]=22},{["category"]="Game",["section"]="GAMEPLAY",["key"]="TwoTimeLungeIndicator",["title"]="Two Time Lunge Indicator",["default"]=true,["description"]="",["kind"]="Bool",["order"]=23},{["category"]="Game",["section"]="GAMEPLAY",["key"]="SpecialKillerProperties",["title"]="Special Killer Properties",["default"]=true,["description"]="",["kind"]="Bool",["order"]=24},{["category"]="Game",["section"]="GAMEPLAY",["key"]="BloodhookKeysVisuals",["title"]="Bloodhook Minigame Key Icons",["default"]="Letters",["description"]="",["kind"]="String",["order"]=25,["options"]={"Letters","Arrows"},["feature"]="BloodhookIcons"},{["category"]="Game",["section"]="CONTROLS",["key"]="NewConsoleEmoteWheel",["title"]="New Console Emote Wheel",["default"]=false,["description"]="",["kind"]="Bool",["order"]=26,["feature"]="ConsoleWheel"},{["category"]="Audio",["section"]="VOLUME",["key"]="MusicVolume",["title"]="Music Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=27,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="AmbienceVolume",["title"]="Ambience Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=28,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="EmoteVolume",["title"]="Emote Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=29,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="SFXVolume",["title"]="SFX Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=30,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="VoicelineVolume",["title"]="Voiceline Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=31,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="SOUNDS",["key"]="DisableVoiceFilters",["title"]="Disable Voice Filters",["default"]=false,["description"]="",["kind"]="Bool",["order"]=32},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="HearChaseInSpectate",["title"]="Spectate Chase Themes",["default"]=true,["description"]="",["kind"]="Bool",["order"]=33,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ResumeKillerChaseMusic",["title"]="Resume Killer Chase Music",["default"]=false,["description"]="",["kind"]="Bool",["order"]=34,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ChaseResumeTime",["title"]="Chase Theme Resume Time",["default"]=7,["description"]="",["kind"]="Number",["order"]=35,["min"]=0,["max"]=30,["step"]=1,["suffix"]="s",["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ContinuousChaseTheme",["title"]="Keep Playing Chase Theme",["default"]=false,["description"]="",["kind"]="Bool",["order"]=36,["feature"]="ChaseThemes"},{["category"]="Accessibility",["section"]="VISUALS",["key"]="LowDetailMode",["title"]="Low Detail Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=37},{["category"]="Accessibility",["section"]="VISUALS",["key"]="EpilepsyMode",["title"]="Epilepsy Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=38},{["category"]="Accessibility",["section"]="VISUALS",["key"]="ColorblindFilter",["title"]="Colorblind Filter",["default"]="Off",["description"]="",["kind"]="String",["order"]=39,["options"]={"Off","Protanopia","Deuteranopia","Tritanopia","Achromatopsia"}},{["category"]="Accessibility",["section"]="VISUALS",["key"]="HeartbeatVisual",["title"]="Heartbeat Visual",["default"]=true,["description"]="",["kind"]="Bool",["order"]=40},{["category"]="Accessibility",["section"]="VISUALS",["key"]="SeeThroughAccessories",["title"]="See-Through Killer Accessories",["default"]=false,["description"]="",["kind"]="Bool",["order"]=41},{["category"]="Accessibility",["section"]="VISUALS",["key"]="GhostEffects",["title"]="Ghost Screen Effects",["default"]=true,["description"]="",["kind"]="Bool",["order"]=42,["feature"]="Ghosts"},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveMusicMode",["title"]="Sensitive Music Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=43},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveSFXMode",["title"]="Sensitive SFX Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=44},{["category"]="Accessibility",["section"]="SOUND",["key"]="HeartbeatSound",["title"]="Heartbeat Sound",["default"]=true,["description"]="",["kind"]="Bool",["order"]=45},{["category"]="Accessibility",["section"]="SOUND",["key"]="SoundIndicators",["title"]="Sound Indicators",["default"]=false,["description"]="",["kind"]="Bool",["order"]=46},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="Haptics",["title"]="Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=47,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsStrength",["title"]="Vibration Strength",["default"]=100,["description"]="",["kind"]="Number",["order"]=48,["min"]=0,["max"]=100,["step"]=1,["suffix"]="%",["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsCombat",["title"]="Combat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=49,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsHeartbeat",["title"]="Heartbeat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=50,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsEvents",["title"]="Event Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=51,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsUIClick",["title"]="Button Taps",["default"]=true,["description"]="",["kind"]="Bool",["order"]=52,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsSimple",["title"]="Simple Vibration",["default"]=false,["description"]="",["kind"]="Bool",["order"]=53,["feature"]="Haptics"},{["category"]="Optimization",["section"]="EFFECTS",["key"]="RagdollLimit",["title"]="Ragdoll Limit",["default"]=15,["description"]="",["kind"]="Number",["order"]=54,["min"]=0,["max"]=50,["step"]=1,["suffix"]=""},{["category"]="Optimization",["section"]="EFFECTS",["key"]="VFXEnabled",["title"]="Particles Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=55},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheEnabled",["title"]="Smart Sound Cache (Memory Efficiency)",["default"]=true,["description"]="",["kind"]="Bool",["order"]=56},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheTime",["title"]="Smart Sound Cache Time",["default"]=300,["description"]="",["kind"]="Number",["order"]=57,["min"]=30,["max"]=300,["step"]=1,["suffix"]="s"},{["category"]="Optimization",["section"]="LOADING",["key"]="PreloadAllEnabled",["title"]="Preload All Assets (HEAVY)",["default"]=false,["description"]="",["kind"]="Bool",["order"]=58},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteCameraSubject",["title"]="Emote Camera",["default"]="Head",["description"]="",["kind"]="String",["order"]=59,["options"]={"Head","Torso","None"}},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteSyncing",["title"]="Emote Syncing",["default"]=true,["description"]="",["kind"]="Bool",["order"]=60},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteVFXDisabled",["title"]="Emote VFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=61},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteSFXDisabled",["title"]="Emote SFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=62},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteHandsDisabled",["title"]="Emote Hands Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=63},{["category"]="Emote",["section"]="EFFECTS",["key"]="PlayerEmotesAffected",["title"]="Personal Emotes Affected",["default"]=true,["description"]="",["kind"]="Bool",["order"]=64},{["category"]="Customization",["section"]="INTERFACE",["key"]="UIScale",["title"]="UI Scale",["default"]=100,["description"]="",["kind"]="Number",["order"]=65,["min"]=70,["max"]=130,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoEnabled",["title"]="Survivor UI Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=66},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoDisplayType",["title"]="Survivor UI Display Type",["default"]="Side",["description"]="",["kind"]="String",["order"]=67,["options"]={"Side","Stacked","Icons"}},{["category"]="Customization",["section"]="INTERFACE",["key"]="DeathScreenEnabled",["title"]="Death Screen Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=68},{["category"]="Customization",["section"]="INTERFACE",["key"]="EXPCashNotifsDisabled",["title"]="Disable EXP + Cash Notifs",["default"]=false,["description"]="",["kind"]="Bool",["order"]=69},{["category"]="Customization",["section"]="INTERFACE",["key"]="MapHeader",["title"]="Map Header",["default"]=true,["description"]="",["kind"]="Bool",["order"]=70},{["category"]="Customization",["section"]="INTERFACE",["key"]="DisplayExtraLevel",["title"]="Display Extra Levels",["default"]=false,["description"]="",["kind"]="Bool",["order"]=71},{["category"]="Customization",["section"]="INTERFACE",["key"]="ShowPing",["title"]="Show Ping",["default"]=false,["description"]="",["kind"]="Bool",["order"]=72},{["category"]="Customization",["section"]="INTERFACE",["key"]="InventorySkinRenders",["title"]="Skin Renders In Inventory",["default"]=false,["description"]="",["kind"]="Bool",["order"]=73,["feature"]="InventoryRenders"},{["category"]="Customization",["section"]="INTERFACE",["key"]="PlayerInfoLayout",["title"]="Player Info Layout",["default"]="Auto",["description"]="",["kind"]="String",["order"]=74,["options"]={"Auto","Desktop","Mobile"},["feature"]="ProfileLayout"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterStaminaCounter",["title"]="Center Stamina Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=75},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCountByOne",["title"]="Stamina Counter Counts By 1",["default"]=false,["description"]="",["kind"]="Bool",["order"]=76},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCenterSize",["title"]="Stamina UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=77,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterHealthCounter",["title"]="Center Health Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=78,["feature"]="HealthCounter"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="HealthCenterSize",["title"]="Health UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=79,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%",["feature"]="HealthCounter"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="DynamicCamSway",["title"]="Camera Sway Amount",["default"]=0,["description"]="",["kind"]="Number",["order"]=80,["min"]=0,["max"]=10,["step"]=0.1,["suffix"]="°"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeEnabled",["title"]="Screen Shaking Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=81},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeOnLow",["title"]="Shake Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=82},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenDesaturation",["title"]="Desaturate Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=83},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="InjuredVignette",["title"]="Vignette When Damaged",["default"]=true,["description"]="",["kind"]="Bool",["order"]=84},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ChaseEffectsDisabled",["title"]="Chase Effects Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=85},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairEnabled",["title"]="Crosshair Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=86},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairID",["title"]="Crosshair ID",["default"]="8360620314",["description"]="",["kind"]="Textbox",["order"]=87},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitboxEffectsEnabled",["title"]="Hit Effects Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=88},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitmarkersEnabled",["title"]="Hitmarkers Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=89},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="AccumulatedHitmarkers",["title"]="Accumulated Hitmarkers",["default"]=false,["description"]="",["kind"]="Bool",["order"]=90},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundsEnabled",["title"]="Hitsounds Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=91},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundID",["title"]="Hitsound ID",["default"]="18350903398",["description"]="",["kind"]="Textbox",["order"]=92},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="KillsoundID",["title"]="Killsound ID",["default"]="1053865439",["description"]="",["kind"]="Textbox",["order"]=93},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagsEnabled",["title"]="Nametags Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=94},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDistance",["title"]="Nametag Viewing Distance",["default"]=30,["description"]="",["kind"]="Number",["order"]=95,["min"]=0,["max"]=100,["step"]=1,["suffix"]=""},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDisplayType",["title"]="Nametag Display Type",["default"]="On Hover",["description"]="",["kind"]="String",["order"]=96,["options"]={"On Hover","Distance Dependent"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagHealthType",["title"]="Health Display Type",["default"]="Health",["description"]="",["kind"]="String",["order"]=97,["options"]={"Percentage","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle1",["title"]="Nametag Display Title 1",["default"]="Survivor Name",["description"]="",["kind"]="String",["order"]=98,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle2",["title"]="Nametag Display Title 2",["default"]="Username",["description"]="",["kind"]="String",["order"]=99,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle3",["title"]="Nametag Display Title 3",["default"]="Health",["description"]="",["kind"]="String",["order"]=100,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="KillerSurvivorHealth",["title"]="Survivor Health As Killer",["default"]=false,["description"]="",["kind"]="Bool",["order"]=101,["feature"]="KillerHealthTags"},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideSurvivorLevel",["title"]="Hide Survivor Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=102},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideKillerLevel",["title"]="Hide Killer Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=103},{["category"]="Advanced",["section"]="DEBUG",["key"]="DebugMode",["title"]="Dev Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=104},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowHitboxes",["title"]="Visible Attack Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=105},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowPlayerHitboxes",["title"]="Visible Collision Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=106},{["category"]="Advanced",["section"]="EXTRAS",["key"]="RagdollSillies",["title"]="Funnier Ragdolls",["default"]=false,["description"]="",["kind"]="Bool",["order"]=107},{["category"]="Advanced",["section"]="EXTRAS",["key"]="NoHeadMovement",["title"]="No Head Movement",["default"]=false,["description"]="",["kind"]="Bool",["order"]=108}}

Catalog.Categories = {Keybinds="Keybinds", Game="Game", Audio="Audio", Accessibility="Accessibility", Optimization="Optimization", Emote="Emotes", Customization="Customization", Privacy="Privacy", Advanced="Advanced / Dev"}
local categoryOrder = {"Keybinds","Game","Audio","Accessibility","Optimization","Emote","Customization","Privacy","Advanced"}
local deferred = {Ghosts=true,Haptics=true,ConsoleWheel=true,InventoryRenders=true,ChaseThemes=true,KillerHealthTags=true,BloodhookIcons=true}
local classes = {Bool="BoolValue", Number="NumberValue", String="StringValue", Keybind="StringValue", Textbox="StringValue"}
-- FBProfileHUD catalog additions
for _,entry in {
 {category="Customization",section="INTERFACE",key="PlayerListStyle",title="Player List Style",default="Minimalist",description="Choose the classic or minimalist player list.",kind="String",options={"Classic","Minimalist"},order=74.5},
}do table.insert(Catalog.Entries,entry)end
local byKey = {}
for _,entry in Catalog.Entries do byKey[entry.key] = entry end
function Catalog.Entry(name) return byKey[name] end
local function setting(root,key)
 local found
 for _,value in root:GetDescendants() do
  if value:IsA("ValueBase") and value.Name==key then
   assert(not found,"Duplicate setting name: "..key)
   found=value
  end
 end
 return found
end
function Catalog.Valid(value,definition)
 if type(value)~=type(definition.Value) then return false end
 if type(value)=="number" then
  if value~=value or math.abs(value)==math.huge then return false end
  local min,max=definition:GetAttribute("MinValue"),definition:GetAttribute("MaxValue")
  if min and value<min or max and value>max then return false end
 elseif type(value)=="string" then
  if #value>256 then return false end
  local options=definition:GetAttribute("Options")
  if options and options~="" and not table.find(string.split(options,"|"),value) then return false end
  if definition:GetAttribute("TemplateType")=="Keybind" then
   local valid=false
   for _,enum in {Enum.KeyCode,Enum.UserInputType} do
    local ok,item=pcall(function()return enum[value]end)
    if ok and item and item.Name==value and value~="Unknown" then valid=true end
   end
   if not valid then return false end
   local console=definition.Name:find("~Console$",1)==nil and definition.Name:find("Console$",1)==nil
   local controller=value:match("^Button")or value:match("^DPad")or value:match("^Thumbstick")
   if console and controller or not console and not controller then return false end
  end
 end
 return true
end
local function metadata(value,entry,default)
 value:SetAttribute("DisplayTitle",entry.title)
 local base=value:GetAttribute("FBSettingsBaseDescription")
 if base==nil then base=value:GetAttribute("DisplayDescription")or entry.title;value:SetAttribute("FBSettingsBaseDescription",base)end
 value:SetAttribute("DisplayDescription",entry.description~=""and entry.description or base)
 value:SetAttribute("LayoutOrder",entry.order)
 value:SetAttribute("Subsection",entry.section)
 value:SetAttribute("TemplateType",entry.kind)
 value:SetAttribute("DefaultValue",default)
 value:SetAttribute("FBSettingsManaged",true)
 if entry.options then value:SetAttribute("Options",table.concat(entry.options,"|")) end
 if entry.min then
  if value:GetAttribute("MinValue")==nil then value:SetAttribute("MinValue",entry.min)end
  if value:GetAttribute("MaxValue")==nil then value:SetAttribute("MaxValue",entry.max)end
  if value:GetAttribute("Step")==nil then value:SetAttribute("Step",entry.step)end
  if value:GetAttribute("PostDisplayTitle")==nil then value:SetAttribute("PostDisplayTitle",entry.suffix)end
 end
 if entry.kind=="Keybind"then value:SetAttribute("DeviceRestriction",entry.key:find("Console$")and"Console"or"PC")end
 if entry.feature then
  value:SetAttribute("FBSettingsFeature",entry.feature)
  if deferred[entry.feature]then value:SetAttribute("DisplayDescription",(value:GetAttribute("DisplayDescription")or entry.title).." — preference saved for the separate "..entry.feature.." feature port.")end
 end
end
function Catalog.Apply(template)
 for _,value in template:GetDescendants()do
  if value:IsA("ValueBase")then
   value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil);value:SetAttribute("FBSettingsManaged",nil)
  elseif value:IsA("Folder")then value:SetAttribute("DisplayTitle",nil)end
 end
 for i,key in categoryOrder do
  local folder=template:FindFirstChild(key)
  if not folder then folder=Instance.new("Folder");folder.Name=key;folder.Parent=template end
  folder:SetAttribute("DisplayTitle",Catalog.Categories[key]);folder:SetAttribute("LayoutOrder",i)
 end
 for _,entry in Catalog.Entries do
  local value=setting(template,entry.key)
  if not value then
   value=Instance.new(classes[entry.kind]);value.Name=entry.key;value.Value=entry.default;value.Parent=template[entry.category]
  end
  assert(value.ClassName==classes[entry.kind],"Unsupported setting type: "..entry.key)
  local default=value:GetAttribute("DefaultValue")
  if default==nil then default=value.Value end
  metadata(value,entry,default)
  -- Preserve the native defaults and valid custom preferences for existing settings.
  if not Catalog.Valid(default,value)then default=entry.default;value:SetAttribute("DefaultValue",default)end
  if not Catalog.Valid(value.Value,value)then value.Value=default end
 end
 -- Keep working console bindings even though the screenshots were captured on PC.
 for _,value in template.Keybinds:GetDescendants()do
  if value:IsA("StringValue")and value.Name:find("Console$")then
   local base=value.Name:gsub("~?Console$","")
   local entry=byKey[base]
   if entry then local copy=table.clone(entry);copy.key=value.Name;copy.order+=0.1;metadata(value,copy,value:GetAttribute("DefaultValue")or value.Value)end
  end
 end
 template:SetAttribute("FBSettingsVersion",Catalog.Version)
end
function Catalog.Normalize(settings,template)
 for _,value in settings:GetDescendants()do
  if value:IsA("ValueBase")then
   local default=setting(template,value.Name)
   if default and default:GetAttribute("FBSettingsManaged")then
    for key,attribute in default:GetAttributes()do value:SetAttribute(key,attribute)end
    if not Catalog.Valid(value.Value,default)then value.Value=default:GetAttribute("DefaultValue")end
   else value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil)end
  end
 end
end
function Catalog.SpectateDirection(settings,key,fallback)
 if not settings then return fallback end
 local bindings=settings:FindFirstChild("Keybinds")
 if not bindings then return fallback end
 local present=false
 local controller=key:match("^Button")or key:match("^DPad")or key:match("^Thumbstick")
 for _,entry in {{"SpectateNext",1},{"SpectatePrevious",-1},{"SpectateNextConsole",1},{"SpectatePreviousConsole",-1},{"SpectateNext~Console",1},{"SpectatePrevious~Console",-1}}do
  local value=bindings:FindFirstChild(entry[1])
  if value and ((entry[1]:find("Console$")~=nil)==(controller~=nil))then present=true;if value.Value==key then return entry[2]end end
 end
 return not present and fallback or nil
end
function Catalog.Update(player,value,requested,template)
 local data=player:FindFirstChild("PlayerData")
 local settings=data and data:FindFirstChild("Settings")
 if typeof(value)~="Instance"or not value:IsA("ValueBase")or not settings or not value:IsDescendantOf(settings)then return false end
 local definition=setting(template,value.Name)
 if not definition or not definition:GetAttribute("FBSettingsManaged")or definition.ClassName~=value.ClassName then return false end
 if requested==nil then requested=definition:GetAttribute("DefaultValue")end
 if not Catalog.Valid(requested,definition)then return false end
 value.Value=requested
 return true
end
return Catalog

end)()
local oldCatalogSource=[========[
local Catalog = {}
Catalog.Version = 1
Catalog.Entries = {{["category"]="Keybinds",["section"]="GENERAL",["key"]="Sprinting",["title"]="Sprint Keybind",["default"]="LeftShift",["description"]="",["kind"]="Keybind",["order"]=1},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ShiftLock",["title"]="Shift Lock Keybind",["default"]="LeftAlt",["description"]="",["kind"]="Keybind",["order"]=2},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Interact",["title"]="Interact Keybind",["default"]="F",["description"]="",["kind"]="Keybind",["order"]=3},{["category"]="Keybinds",["section"]="GENERAL",["key"]="DropItem",["title"]="Drop Item Keybind",["default"]="Backspace",["description"]="",["kind"]="Keybind",["order"]=4},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Emote",["title"]="Emote Keybind",["default"]="G",["description"]="",["kind"]="Keybind",["order"]=5},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ZoomToggle",["title"]="Zoom In Keybind",["default"]="Z",["description"]="",["kind"]="Keybind",["order"]=6},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="MainAbility",["title"]="Main Ability Keybind",["default"]="MouseButton1",["description"]="",["kind"]="Keybind",["order"]=7},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility1",["title"]="Alt Ability 1 Keybind",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=8},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility2",["title"]="Alt Ability 2 Keybind",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=9},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility3",["title"]="Alt Ability 3 Keybind",["default"]="R",["description"]="",["kind"]="Keybind",["order"]=10},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility4",["title"]="Alt Ability 4 Keybind",["default"]="T",["description"]="",["kind"]="Keybind",["order"]=11},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectateNext",["title"]="Spectate Next",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=12},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectatePrevious",["title"]="Spectate Previous",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=13},{["category"]="Game",["section"]="GENERAL",["key"]="AFK",["title"]="AFK Mode",["default"]=false,["description"]="Marks you as AFK.",["kind"]="Bool",["order"]=14},{["category"]="Game",["section"]="GENERAL",["key"]="VIPTitleEnabled",["title"]="VIP Title Enabled",["default"]=true,["description"]="Whether your free VIP title appears in chat.",["kind"]="Bool",["order"]=15},{["category"]="Game",["section"]="DISPLAY",["key"]="FieldOfView",["title"]="Field Of View",["default"]=70,["description"]="",["kind"]="Number",["order"]=16,["min"]=50,["max"]=120,["step"]=1,["suffix"]="°"},{["category"]="Game",["section"]="DISPLAY",["key"]="Brightness",["title"]="Brightness",["default"]=0,["description"]="",["kind"]="Number",["order"]=17,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Contrast",["title"]="Contrast",["default"]=0,["description"]="",["kind"]="Number",["order"]=18,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Saturation",["title"]="Saturation",["default"]=0,["description"]="",["kind"]="Number",["order"]=19,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Exposure",["title"]="Exposure",["default"]=0,["description"]="",["kind"]="Number",["order"]=20,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="AltHighlights",["title"]="Display Auras Without Highlights",["default"]=false,["description"]="",["kind"]="Bool",["order"]=21},{["category"]="Game",["section"]="DISPLAY",["key"]="LargeKillerTransparent",["title"]="Large Killer Transparent",["default"]=false,["description"]="",["kind"]="Bool",["order"]=22},{["category"]="Game",["section"]="GAMEPLAY",["key"]="TwoTimeLungeIndicator",["title"]="Two Time Lunge Indicator",["default"]=true,["description"]="",["kind"]="Bool",["order"]=23},{["category"]="Game",["section"]="GAMEPLAY",["key"]="SpecialKillerProperties",["title"]="Special Killer Properties",["default"]=true,["description"]="",["kind"]="Bool",["order"]=24},{["category"]="Game",["section"]="GAMEPLAY",["key"]="BloodhookKeysVisuals",["title"]="Bloodhook Minigame Key Icons",["default"]="Letters",["description"]="",["kind"]="String",["order"]=25,["options"]={"Letters","Arrows"},["feature"]="BloodhookIcons"},{["category"]="Game",["section"]="CONTROLS",["key"]="NewConsoleEmoteWheel",["title"]="New Console Emote Wheel",["default"]=false,["description"]="",["kind"]="Bool",["order"]=26,["feature"]="ConsoleWheel"},{["category"]="Audio",["section"]="VOLUME",["key"]="MusicVolume",["title"]="Music Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=27,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="AmbienceVolume",["title"]="Ambience Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=28,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="EmoteVolume",["title"]="Emote Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=29,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="SFXVolume",["title"]="SFX Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=30,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="VoicelineVolume",["title"]="Voiceline Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=31,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="SOUNDS",["key"]="DisableVoiceFilters",["title"]="Disable Voice Filters",["default"]=false,["description"]="",["kind"]="Bool",["order"]=32},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="HearChaseInSpectate",["title"]="Spectate Chase Themes",["default"]=true,["description"]="",["kind"]="Bool",["order"]=33,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ResumeKillerChaseMusic",["title"]="Resume Killer Chase Music",["default"]=false,["description"]="",["kind"]="Bool",["order"]=34,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ChaseResumeTime",["title"]="Chase Theme Resume Time",["default"]=7,["description"]="",["kind"]="Number",["order"]=35,["min"]=0,["max"]=30,["step"]=1,["suffix"]="s",["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ContinuousChaseTheme",["title"]="Keep Playing Chase Theme",["default"]=false,["description"]="",["kind"]="Bool",["order"]=36,["feature"]="ChaseThemes"},{["category"]="Accessibility",["section"]="VISUALS",["key"]="LowDetailMode",["title"]="Low Detail Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=37},{["category"]="Accessibility",["section"]="VISUALS",["key"]="EpilepsyMode",["title"]="Epilepsy Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=38},{["category"]="Accessibility",["section"]="VISUALS",["key"]="ColorblindFilter",["title"]="Colorblind Filter",["default"]="Off",["description"]="",["kind"]="String",["order"]=39,["options"]={"Off","Protanopia","Deuteranopia","Tritanopia","Achromatopsia"}},{["category"]="Accessibility",["section"]="VISUALS",["key"]="HeartbeatVisual",["title"]="Heartbeat Visual",["default"]=true,["description"]="",["kind"]="Bool",["order"]=40},{["category"]="Accessibility",["section"]="VISUALS",["key"]="SeeThroughAccessories",["title"]="See-Through Killer Accessories",["default"]=false,["description"]="",["kind"]="Bool",["order"]=41},{["category"]="Accessibility",["section"]="VISUALS",["key"]="GhostEffects",["title"]="Ghost Screen Effects",["default"]=true,["description"]="",["kind"]="Bool",["order"]=42,["feature"]="Ghosts"},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveMusicMode",["title"]="Sensitive Music Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=43},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveSFXMode",["title"]="Sensitive SFX Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=44},{["category"]="Accessibility",["section"]="SOUND",["key"]="HeartbeatSound",["title"]="Heartbeat Sound",["default"]=true,["description"]="",["kind"]="Bool",["order"]=45},{["category"]="Accessibility",["section"]="SOUND",["key"]="SoundIndicators",["title"]="Sound Indicators",["default"]=false,["description"]="",["kind"]="Bool",["order"]=46},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="Haptics",["title"]="Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=47,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsStrength",["title"]="Vibration Strength",["default"]=100,["description"]="",["kind"]="Number",["order"]=48,["min"]=0,["max"]=100,["step"]=1,["suffix"]="%",["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsCombat",["title"]="Combat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=49,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsHeartbeat",["title"]="Heartbeat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=50,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsEvents",["title"]="Event Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=51,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsUIClick",["title"]="Button Taps",["default"]=true,["description"]="",["kind"]="Bool",["order"]=52,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsSimple",["title"]="Simple Vibration",["default"]=false,["description"]="",["kind"]="Bool",["order"]=53,["feature"]="Haptics"},{["category"]="Optimization",["section"]="EFFECTS",["key"]="RagdollLimit",["title"]="Ragdoll Limit",["default"]=15,["description"]="",["kind"]="Number",["order"]=54,["min"]=0,["max"]=50,["step"]=1,["suffix"]=""},{["category"]="Optimization",["section"]="EFFECTS",["key"]="VFXEnabled",["title"]="Particles Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=55},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheEnabled",["title"]="Smart Sound Cache (Memory Efficiency)",["default"]=true,["description"]="",["kind"]="Bool",["order"]=56},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheTime",["title"]="Smart Sound Cache Time",["default"]=300,["description"]="",["kind"]="Number",["order"]=57,["min"]=30,["max"]=300,["step"]=1,["suffix"]="s"},{["category"]="Optimization",["section"]="LOADING",["key"]="PreloadAllEnabled",["title"]="Preload All Assets (HEAVY)",["default"]=false,["description"]="",["kind"]="Bool",["order"]=58},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteCameraSubject",["title"]="Emote Camera",["default"]="Head",["description"]="",["kind"]="String",["order"]=59,["options"]={"Head","Torso","None"}},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteSyncing",["title"]="Emote Syncing",["default"]=true,["description"]="",["kind"]="Bool",["order"]=60},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteVFXDisabled",["title"]="Emote VFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=61},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteSFXDisabled",["title"]="Emote SFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=62},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteHandsDisabled",["title"]="Emote Hands Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=63},{["category"]="Emote",["section"]="EFFECTS",["key"]="PlayerEmotesAffected",["title"]="Personal Emotes Affected",["default"]=true,["description"]="",["kind"]="Bool",["order"]=64},{["category"]="Customization",["section"]="INTERFACE",["key"]="UIScale",["title"]="UI Scale",["default"]=100,["description"]="",["kind"]="Number",["order"]=65,["min"]=70,["max"]=130,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoEnabled",["title"]="Survivor UI Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=66},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoDisplayType",["title"]="Survivor UI Display Type",["default"]="Side",["description"]="",["kind"]="String",["order"]=67,["options"]={"Side","Stacked","Icons"}},{["category"]="Customization",["section"]="INTERFACE",["key"]="DeathScreenEnabled",["title"]="Death Screen Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=68},{["category"]="Customization",["section"]="INTERFACE",["key"]="EXPCashNotifsDisabled",["title"]="Disable EXP + Cash Notifs",["default"]=false,["description"]="",["kind"]="Bool",["order"]=69},{["category"]="Customization",["section"]="INTERFACE",["key"]="MapHeader",["title"]="Map Header",["default"]=true,["description"]="",["kind"]="Bool",["order"]=70},{["category"]="Customization",["section"]="INTERFACE",["key"]="DisplayExtraLevel",["title"]="Display Extra Levels",["default"]=false,["description"]="",["kind"]="Bool",["order"]=71},{["category"]="Customization",["section"]="INTERFACE",["key"]="ShowPing",["title"]="Show Ping",["default"]=false,["description"]="",["kind"]="Bool",["order"]=72},{["category"]="Customization",["section"]="INTERFACE",["key"]="InventorySkinRenders",["title"]="Skin Renders In Inventory",["default"]=false,["description"]="",["kind"]="Bool",["order"]=73,["feature"]="InventoryRenders"},{["category"]="Customization",["section"]="INTERFACE",["key"]="PlayerInfoLayout",["title"]="Player Info Layout",["default"]="Auto",["description"]="",["kind"]="String",["order"]=74,["options"]={"Auto","Desktop","Mobile"},["feature"]="ProfileLayout"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterStaminaCounter",["title"]="Center Stamina Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=75},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCountByOne",["title"]="Stamina Counter Counts By 1",["default"]=false,["description"]="",["kind"]="Bool",["order"]=76},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCenterSize",["title"]="Stamina UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=77,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterHealthCounter",["title"]="Center Health Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=78,["feature"]="HealthCounter"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="HealthCenterSize",["title"]="Health UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=79,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%",["feature"]="HealthCounter"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="DynamicCamSway",["title"]="Camera Sway Amount",["default"]=0,["description"]="",["kind"]="Number",["order"]=80,["min"]=0,["max"]=10,["step"]=0.1,["suffix"]="°"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeEnabled",["title"]="Screen Shaking Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=81},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeOnLow",["title"]="Shake Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=82},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenDesaturation",["title"]="Desaturate Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=83},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="InjuredVignette",["title"]="Vignette When Damaged",["default"]=true,["description"]="",["kind"]="Bool",["order"]=84},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ChaseEffectsDisabled",["title"]="Chase Effects Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=85},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairEnabled",["title"]="Crosshair Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=86},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairID",["title"]="Crosshair ID",["default"]="8360620314",["description"]="",["kind"]="Textbox",["order"]=87},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitboxEffectsEnabled",["title"]="Hit Effects Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=88},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitmarkersEnabled",["title"]="Hitmarkers Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=89},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="AccumulatedHitmarkers",["title"]="Accumulated Hitmarkers",["default"]=false,["description"]="",["kind"]="Bool",["order"]=90},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundsEnabled",["title"]="Hitsounds Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=91},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundID",["title"]="Hitsound ID",["default"]="18350903398",["description"]="",["kind"]="Textbox",["order"]=92},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="KillsoundID",["title"]="Killsound ID",["default"]="1053865439",["description"]="",["kind"]="Textbox",["order"]=93},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagsEnabled",["title"]="Nametags Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=94},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDistance",["title"]="Nametag Viewing Distance",["default"]=30,["description"]="",["kind"]="Number",["order"]=95,["min"]=0,["max"]=100,["step"]=1,["suffix"]=""},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDisplayType",["title"]="Nametag Display Type",["default"]="On Hover",["description"]="",["kind"]="String",["order"]=96,["options"]={"On Hover","Distance Dependent"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagHealthType",["title"]="Health Display Type",["default"]="Health",["description"]="",["kind"]="String",["order"]=97,["options"]={"Percentage","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle1",["title"]="Nametag Display Title 1",["default"]="Survivor Name",["description"]="",["kind"]="String",["order"]=98,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle2",["title"]="Nametag Display Title 2",["default"]="Username",["description"]="",["kind"]="String",["order"]=99,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle3",["title"]="Nametag Display Title 3",["default"]="Health",["description"]="",["kind"]="String",["order"]=100,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="KillerSurvivorHealth",["title"]="Survivor Health As Killer",["default"]=false,["description"]="",["kind"]="Bool",["order"]=101,["feature"]="KillerHealthTags"},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideSurvivorLevel",["title"]="Hide Survivor Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=102},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideKillerLevel",["title"]="Hide Killer Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=103},{["category"]="Advanced",["section"]="DEBUG",["key"]="DebugMode",["title"]="Dev Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=104},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowHitboxes",["title"]="Visible Attack Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=105},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowPlayerHitboxes",["title"]="Visible Collision Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=106},{["category"]="Advanced",["section"]="EXTRAS",["key"]="RagdollSillies",["title"]="Funnier Ragdolls",["default"]=false,["description"]="",["kind"]="Bool",["order"]=107},{["category"]="Advanced",["section"]="EXTRAS",["key"]="NoHeadMovement",["title"]="No Head Movement",["default"]=false,["description"]="",["kind"]="Bool",["order"]=108}}

Catalog.Categories = {Keybinds="Keybinds", Game="Game", Audio="Audio", Accessibility="Accessibility", Optimization="Optimization", Emote="Emotes", Customization="Customization", Privacy="Privacy", Advanced="Advanced / Dev"}
local categoryOrder = {"Keybinds","Game","Audio","Accessibility","Optimization","Emote","Customization","Privacy","Advanced"}
local deferred = {Ghosts=true,Haptics=true,ConsoleWheel=true,InventoryRenders=true,ProfileLayout=true,HealthCounter=true,ChaseThemes=true,KillerHealthTags=true,BloodhookIcons=true}
local classes = {Bool="BoolValue", Number="NumberValue", String="StringValue", Keybind="StringValue", Textbox="StringValue"}
local byKey = {}
for _,entry in Catalog.Entries do byKey[entry.key] = entry end
function Catalog.Entry(name) return byKey[name] end
local function setting(root,key)
 local found
 for _,value in root:GetDescendants() do
  if value:IsA("ValueBase") and value.Name==key then
   assert(not found,"Duplicate setting name: "..key)
   found=value
  end
 end
 return found
end
function Catalog.Valid(value,definition)
 if type(value)~=type(definition.Value) then return false end
 if type(value)=="number" then
  if value~=value or math.abs(value)==math.huge then return false end
  local min,max=definition:GetAttribute("MinValue"),definition:GetAttribute("MaxValue")
  if min and value<min or max and value>max then return false end
 elseif type(value)=="string" then
  if #value>256 then return false end
  local options=definition:GetAttribute("Options")
  if options and options~="" and not table.find(string.split(options,"|"),value) then return false end
  if definition:GetAttribute("TemplateType")=="Keybind" then
   local valid=false
   for _,enum in {Enum.KeyCode,Enum.UserInputType} do
    local ok,item=pcall(function()return enum[value]end)
    if ok and item and item.Name==value and value~="Unknown" then valid=true end
   end
   if not valid then return false end
   local console=definition.Name:find("~Console$",1)==nil and definition.Name:find("Console$",1)==nil
   local controller=value:match("^Button")or value:match("^DPad")or value:match("^Thumbstick")
   if console and controller or not console and not controller then return false end
  end
 end
 return true
end
local function metadata(value,entry,default)
 value:SetAttribute("DisplayTitle",entry.title)
 local base=value:GetAttribute("FBSettingsBaseDescription")
 if base==nil then base=value:GetAttribute("DisplayDescription")or entry.title;value:SetAttribute("FBSettingsBaseDescription",base)end
 value:SetAttribute("DisplayDescription",entry.description~=""and entry.description or base)
 value:SetAttribute("LayoutOrder",entry.order)
 value:SetAttribute("Subsection",entry.section)
 value:SetAttribute("TemplateType",entry.kind)
 value:SetAttribute("DefaultValue",default)
 value:SetAttribute("FBSettingsManaged",true)
 if entry.options then value:SetAttribute("Options",table.concat(entry.options,"|")) end
 if entry.min then
  if value:GetAttribute("MinValue")==nil then value:SetAttribute("MinValue",entry.min)end
  if value:GetAttribute("MaxValue")==nil then value:SetAttribute("MaxValue",entry.max)end
  if value:GetAttribute("Step")==nil then value:SetAttribute("Step",entry.step)end
  if value:GetAttribute("PostDisplayTitle")==nil then value:SetAttribute("PostDisplayTitle",entry.suffix)end
 end
 if entry.kind=="Keybind"then value:SetAttribute("DeviceRestriction",entry.key:find("Console$")and"Console"or"PC")end
 if entry.feature then
  value:SetAttribute("FBSettingsFeature",entry.feature)
  if deferred[entry.feature]then value:SetAttribute("DisplayDescription",(value:GetAttribute("DisplayDescription")or entry.title).." — preference saved for the separate "..entry.feature.." feature port.")end
 end
end
function Catalog.Apply(template)
 for _,value in template:GetDescendants()do
  if value:IsA("ValueBase")then
   value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil);value:SetAttribute("FBSettingsManaged",nil)
  elseif value:IsA("Folder")then value:SetAttribute("DisplayTitle",nil)end
 end
 for i,key in categoryOrder do
  local folder=template:FindFirstChild(key)
  if not folder then folder=Instance.new("Folder");folder.Name=key;folder.Parent=template end
  folder:SetAttribute("DisplayTitle",Catalog.Categories[key]);folder:SetAttribute("LayoutOrder",i)
 end
 for _,entry in Catalog.Entries do
  local value=setting(template,entry.key)
  if not value then
   value=Instance.new(classes[entry.kind]);value.Name=entry.key;value.Value=entry.default;value.Parent=template[entry.category]
  end
  assert(value.ClassName==classes[entry.kind],"Unsupported setting type: "..entry.key)
  local default=value:GetAttribute("DefaultValue")
  if default==nil then default=value.Value end
  metadata(value,entry,default)
  -- Preserve the native defaults and valid custom preferences for existing settings.
  if not Catalog.Valid(default,value)then default=entry.default;value:SetAttribute("DefaultValue",default)end
  if not Catalog.Valid(value.Value,value)then value.Value=default end
 end
 -- Keep working console bindings even though the screenshots were captured on PC.
 for _,value in template.Keybinds:GetDescendants()do
  if value:IsA("StringValue")and value.Name:find("Console$")then
   local base=value.Name:gsub("~?Console$","")
   local entry=byKey[base]
   if entry then local copy=table.clone(entry);copy.key=value.Name;copy.order+=0.1;metadata(value,copy,value:GetAttribute("DefaultValue")or value.Value)end
  end
 end
 template:SetAttribute("FBSettingsVersion",Catalog.Version)
end
function Catalog.Normalize(settings,template)
 for _,value in settings:GetDescendants()do
  if value:IsA("ValueBase")then
   local default=setting(template,value.Name)
   if default and default:GetAttribute("FBSettingsManaged")then
    for key,attribute in default:GetAttributes()do value:SetAttribute(key,attribute)end
    if not Catalog.Valid(value.Value,default)then value.Value=default:GetAttribute("DefaultValue")end
   else value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil)end
  end
 end
end
function Catalog.SpectateDirection(settings,key,fallback)
 if not settings then return fallback end
 local bindings=settings:FindFirstChild("Keybinds")
 if not bindings then return fallback end
 local present=false
 local controller=key:match("^Button")or key:match("^DPad")or key:match("^Thumbstick")
 for _,entry in {{"SpectateNext",1},{"SpectatePrevious",-1},{"SpectateNextConsole",1},{"SpectatePreviousConsole",-1},{"SpectateNext~Console",1},{"SpectatePrevious~Console",-1}}do
  local value=bindings:FindFirstChild(entry[1])
  if value and ((entry[1]:find("Console$")~=nil)==(controller~=nil))then present=true;if value.Value==key then return entry[2]end end
 end
 return not present and fallback or nil
end
function Catalog.Update(player,value,requested,template)
 local data=player:FindFirstChild("PlayerData")
 local settings=data and data:FindFirstChild("Settings")
 if typeof(value)~="Instance"or not value:IsA("ValueBase")or not settings or not value:IsDescendantOf(settings)then return false end
 local definition=setting(template,value.Name)
 if not definition or not definition:GetAttribute("FBSettingsManaged")or definition.ClassName~=value.ClassName then return false end
 if requested==nil then requested=definition:GetAttribute("DefaultValue")end
 if not Catalog.Valid(requested,definition)then return false end
 value.Value=requested
 return true
end
return Catalog
]========]
local newCatalogSource=[========[
local Catalog = {}
Catalog.Version = 1
Catalog.Entries = {{["category"]="Keybinds",["section"]="GENERAL",["key"]="Sprinting",["title"]="Sprint Keybind",["default"]="LeftShift",["description"]="",["kind"]="Keybind",["order"]=1},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ShiftLock",["title"]="Shift Lock Keybind",["default"]="LeftAlt",["description"]="",["kind"]="Keybind",["order"]=2},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Interact",["title"]="Interact Keybind",["default"]="F",["description"]="",["kind"]="Keybind",["order"]=3},{["category"]="Keybinds",["section"]="GENERAL",["key"]="DropItem",["title"]="Drop Item Keybind",["default"]="Backspace",["description"]="",["kind"]="Keybind",["order"]=4},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Emote",["title"]="Emote Keybind",["default"]="G",["description"]="",["kind"]="Keybind",["order"]=5},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ZoomToggle",["title"]="Zoom In Keybind",["default"]="Z",["description"]="",["kind"]="Keybind",["order"]=6},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="MainAbility",["title"]="Main Ability Keybind",["default"]="MouseButton1",["description"]="",["kind"]="Keybind",["order"]=7},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility1",["title"]="Alt Ability 1 Keybind",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=8},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility2",["title"]="Alt Ability 2 Keybind",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=9},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility3",["title"]="Alt Ability 3 Keybind",["default"]="R",["description"]="",["kind"]="Keybind",["order"]=10},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility4",["title"]="Alt Ability 4 Keybind",["default"]="T",["description"]="",["kind"]="Keybind",["order"]=11},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectateNext",["title"]="Spectate Next",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=12},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectatePrevious",["title"]="Spectate Previous",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=13},{["category"]="Game",["section"]="GENERAL",["key"]="AFK",["title"]="AFK Mode",["default"]=false,["description"]="Marks you as AFK.",["kind"]="Bool",["order"]=14},{["category"]="Game",["section"]="GENERAL",["key"]="VIPTitleEnabled",["title"]="VIP Title Enabled",["default"]=true,["description"]="Whether your free VIP title appears in chat.",["kind"]="Bool",["order"]=15},{["category"]="Game",["section"]="DISPLAY",["key"]="FieldOfView",["title"]="Field Of View",["default"]=70,["description"]="",["kind"]="Number",["order"]=16,["min"]=50,["max"]=120,["step"]=1,["suffix"]="°"},{["category"]="Game",["section"]="DISPLAY",["key"]="Brightness",["title"]="Brightness",["default"]=0,["description"]="",["kind"]="Number",["order"]=17,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Contrast",["title"]="Contrast",["default"]=0,["description"]="",["kind"]="Number",["order"]=18,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Saturation",["title"]="Saturation",["default"]=0,["description"]="",["kind"]="Number",["order"]=19,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Exposure",["title"]="Exposure",["default"]=0,["description"]="",["kind"]="Number",["order"]=20,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="AltHighlights",["title"]="Display Auras Without Highlights",["default"]=false,["description"]="",["kind"]="Bool",["order"]=21},{["category"]="Game",["section"]="DISPLAY",["key"]="LargeKillerTransparent",["title"]="Large Killer Transparent",["default"]=false,["description"]="",["kind"]="Bool",["order"]=22},{["category"]="Game",["section"]="GAMEPLAY",["key"]="TwoTimeLungeIndicator",["title"]="Two Time Lunge Indicator",["default"]=true,["description"]="",["kind"]="Bool",["order"]=23},{["category"]="Game",["section"]="GAMEPLAY",["key"]="SpecialKillerProperties",["title"]="Special Killer Properties",["default"]=true,["description"]="",["kind"]="Bool",["order"]=24},{["category"]="Game",["section"]="GAMEPLAY",["key"]="BloodhookKeysVisuals",["title"]="Bloodhook Minigame Key Icons",["default"]="Letters",["description"]="",["kind"]="String",["order"]=25,["options"]={"Letters","Arrows"},["feature"]="BloodhookIcons"},{["category"]="Game",["section"]="CONTROLS",["key"]="NewConsoleEmoteWheel",["title"]="New Console Emote Wheel",["default"]=false,["description"]="",["kind"]="Bool",["order"]=26,["feature"]="ConsoleWheel"},{["category"]="Audio",["section"]="VOLUME",["key"]="MusicVolume",["title"]="Music Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=27,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="AmbienceVolume",["title"]="Ambience Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=28,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="EmoteVolume",["title"]="Emote Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=29,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="SFXVolume",["title"]="SFX Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=30,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="VoicelineVolume",["title"]="Voiceline Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=31,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="SOUNDS",["key"]="DisableVoiceFilters",["title"]="Disable Voice Filters",["default"]=false,["description"]="",["kind"]="Bool",["order"]=32},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="HearChaseInSpectate",["title"]="Spectate Chase Themes",["default"]=true,["description"]="",["kind"]="Bool",["order"]=33,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ResumeKillerChaseMusic",["title"]="Resume Killer Chase Music",["default"]=false,["description"]="",["kind"]="Bool",["order"]=34,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ChaseResumeTime",["title"]="Chase Theme Resume Time",["default"]=7,["description"]="",["kind"]="Number",["order"]=35,["min"]=0,["max"]=30,["step"]=1,["suffix"]="s",["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ContinuousChaseTheme",["title"]="Keep Playing Chase Theme",["default"]=false,["description"]="",["kind"]="Bool",["order"]=36,["feature"]="ChaseThemes"},{["category"]="Accessibility",["section"]="VISUALS",["key"]="LowDetailMode",["title"]="Low Detail Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=37},{["category"]="Accessibility",["section"]="VISUALS",["key"]="EpilepsyMode",["title"]="Epilepsy Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=38},{["category"]="Accessibility",["section"]="VISUALS",["key"]="ColorblindFilter",["title"]="Colorblind Filter",["default"]="Off",["description"]="",["kind"]="String",["order"]=39,["options"]={"Off","Protanopia","Deuteranopia","Tritanopia","Achromatopsia"}},{["category"]="Accessibility",["section"]="VISUALS",["key"]="HeartbeatVisual",["title"]="Heartbeat Visual",["default"]=true,["description"]="",["kind"]="Bool",["order"]=40},{["category"]="Accessibility",["section"]="VISUALS",["key"]="SeeThroughAccessories",["title"]="See-Through Killer Accessories",["default"]=false,["description"]="",["kind"]="Bool",["order"]=41},{["category"]="Accessibility",["section"]="VISUALS",["key"]="GhostEffects",["title"]="Ghost Screen Effects",["default"]=true,["description"]="",["kind"]="Bool",["order"]=42,["feature"]="Ghosts"},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveMusicMode",["title"]="Sensitive Music Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=43},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveSFXMode",["title"]="Sensitive SFX Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=44},{["category"]="Accessibility",["section"]="SOUND",["key"]="HeartbeatSound",["title"]="Heartbeat Sound",["default"]=true,["description"]="",["kind"]="Bool",["order"]=45},{["category"]="Accessibility",["section"]="SOUND",["key"]="SoundIndicators",["title"]="Sound Indicators",["default"]=false,["description"]="",["kind"]="Bool",["order"]=46},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="Haptics",["title"]="Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=47,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsStrength",["title"]="Vibration Strength",["default"]=100,["description"]="",["kind"]="Number",["order"]=48,["min"]=0,["max"]=100,["step"]=1,["suffix"]="%",["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsCombat",["title"]="Combat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=49,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsHeartbeat",["title"]="Heartbeat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=50,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsEvents",["title"]="Event Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=51,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsUIClick",["title"]="Button Taps",["default"]=true,["description"]="",["kind"]="Bool",["order"]=52,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsSimple",["title"]="Simple Vibration",["default"]=false,["description"]="",["kind"]="Bool",["order"]=53,["feature"]="Haptics"},{["category"]="Optimization",["section"]="EFFECTS",["key"]="RagdollLimit",["title"]="Ragdoll Limit",["default"]=15,["description"]="",["kind"]="Number",["order"]=54,["min"]=0,["max"]=50,["step"]=1,["suffix"]=""},{["category"]="Optimization",["section"]="EFFECTS",["key"]="VFXEnabled",["title"]="Particles Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=55},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheEnabled",["title"]="Smart Sound Cache (Memory Efficiency)",["default"]=true,["description"]="",["kind"]="Bool",["order"]=56},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheTime",["title"]="Smart Sound Cache Time",["default"]=300,["description"]="",["kind"]="Number",["order"]=57,["min"]=30,["max"]=300,["step"]=1,["suffix"]="s"},{["category"]="Optimization",["section"]="LOADING",["key"]="PreloadAllEnabled",["title"]="Preload All Assets (HEAVY)",["default"]=false,["description"]="",["kind"]="Bool",["order"]=58},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteCameraSubject",["title"]="Emote Camera",["default"]="Head",["description"]="",["kind"]="String",["order"]=59,["options"]={"Head","Torso","None"}},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteSyncing",["title"]="Emote Syncing",["default"]=true,["description"]="",["kind"]="Bool",["order"]=60},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteVFXDisabled",["title"]="Emote VFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=61},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteSFXDisabled",["title"]="Emote SFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=62},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteHandsDisabled",["title"]="Emote Hands Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=63},{["category"]="Emote",["section"]="EFFECTS",["key"]="PlayerEmotesAffected",["title"]="Personal Emotes Affected",["default"]=true,["description"]="",["kind"]="Bool",["order"]=64},{["category"]="Customization",["section"]="INTERFACE",["key"]="UIScale",["title"]="UI Scale",["default"]=100,["description"]="",["kind"]="Number",["order"]=65,["min"]=70,["max"]=130,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoEnabled",["title"]="Survivor UI Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=66},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoDisplayType",["title"]="Survivor UI Display Type",["default"]="Side",["description"]="",["kind"]="String",["order"]=67,["options"]={"Side","Stacked","Icons"}},{["category"]="Customization",["section"]="INTERFACE",["key"]="DeathScreenEnabled",["title"]="Death Screen Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=68},{["category"]="Customization",["section"]="INTERFACE",["key"]="EXPCashNotifsDisabled",["title"]="Disable EXP + Cash Notifs",["default"]=false,["description"]="",["kind"]="Bool",["order"]=69},{["category"]="Customization",["section"]="INTERFACE",["key"]="MapHeader",["title"]="Map Header",["default"]=true,["description"]="",["kind"]="Bool",["order"]=70},{["category"]="Customization",["section"]="INTERFACE",["key"]="DisplayExtraLevel",["title"]="Display Extra Levels",["default"]=false,["description"]="",["kind"]="Bool",["order"]=71},{["category"]="Customization",["section"]="INTERFACE",["key"]="ShowPing",["title"]="Show Ping",["default"]=false,["description"]="",["kind"]="Bool",["order"]=72},{["category"]="Customization",["section"]="INTERFACE",["key"]="InventorySkinRenders",["title"]="Skin Renders In Inventory",["default"]=false,["description"]="",["kind"]="Bool",["order"]=73,["feature"]="InventoryRenders"},{["category"]="Customization",["section"]="INTERFACE",["key"]="PlayerInfoLayout",["title"]="Player Info Layout",["default"]="Auto",["description"]="",["kind"]="String",["order"]=74,["options"]={"Auto","Desktop","Mobile"},["feature"]="ProfileLayout"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterStaminaCounter",["title"]="Center Stamina Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=75},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCountByOne",["title"]="Stamina Counter Counts By 1",["default"]=false,["description"]="",["kind"]="Bool",["order"]=76},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCenterSize",["title"]="Stamina UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=77,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterHealthCounter",["title"]="Center Health Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=78,["feature"]="HealthCounter"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="HealthCenterSize",["title"]="Health UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=79,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%",["feature"]="HealthCounter"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="DynamicCamSway",["title"]="Camera Sway Amount",["default"]=0,["description"]="",["kind"]="Number",["order"]=80,["min"]=0,["max"]=10,["step"]=0.1,["suffix"]="°"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeEnabled",["title"]="Screen Shaking Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=81},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeOnLow",["title"]="Shake Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=82},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenDesaturation",["title"]="Desaturate Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=83},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="InjuredVignette",["title"]="Vignette When Damaged",["default"]=true,["description"]="",["kind"]="Bool",["order"]=84},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ChaseEffectsDisabled",["title"]="Chase Effects Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=85},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairEnabled",["title"]="Crosshair Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=86},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairID",["title"]="Crosshair ID",["default"]="8360620314",["description"]="",["kind"]="Textbox",["order"]=87},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitboxEffectsEnabled",["title"]="Hit Effects Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=88},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitmarkersEnabled",["title"]="Hitmarkers Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=89},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="AccumulatedHitmarkers",["title"]="Accumulated Hitmarkers",["default"]=false,["description"]="",["kind"]="Bool",["order"]=90},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundsEnabled",["title"]="Hitsounds Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=91},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundID",["title"]="Hitsound ID",["default"]="18350903398",["description"]="",["kind"]="Textbox",["order"]=92},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="KillsoundID",["title"]="Killsound ID",["default"]="1053865439",["description"]="",["kind"]="Textbox",["order"]=93},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagsEnabled",["title"]="Nametags Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=94},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDistance",["title"]="Nametag Viewing Distance",["default"]=30,["description"]="",["kind"]="Number",["order"]=95,["min"]=0,["max"]=100,["step"]=1,["suffix"]=""},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDisplayType",["title"]="Nametag Display Type",["default"]="On Hover",["description"]="",["kind"]="String",["order"]=96,["options"]={"On Hover","Distance Dependent"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagHealthType",["title"]="Health Display Type",["default"]="Health",["description"]="",["kind"]="String",["order"]=97,["options"]={"Percentage","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle1",["title"]="Nametag Display Title 1",["default"]="Survivor Name",["description"]="",["kind"]="String",["order"]=98,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle2",["title"]="Nametag Display Title 2",["default"]="Username",["description"]="",["kind"]="String",["order"]=99,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle3",["title"]="Nametag Display Title 3",["default"]="Health",["description"]="",["kind"]="String",["order"]=100,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="KillerSurvivorHealth",["title"]="Survivor Health As Killer",["default"]=false,["description"]="",["kind"]="Bool",["order"]=101,["feature"]="KillerHealthTags"},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideSurvivorLevel",["title"]="Hide Survivor Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=102},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideKillerLevel",["title"]="Hide Killer Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=103},{["category"]="Advanced",["section"]="DEBUG",["key"]="DebugMode",["title"]="Dev Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=104},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowHitboxes",["title"]="Visible Attack Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=105},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowPlayerHitboxes",["title"]="Visible Collision Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=106},{["category"]="Advanced",["section"]="EXTRAS",["key"]="RagdollSillies",["title"]="Funnier Ragdolls",["default"]=false,["description"]="",["kind"]="Bool",["order"]=107},{["category"]="Advanced",["section"]="EXTRAS",["key"]="NoHeadMovement",["title"]="No Head Movement",["default"]=false,["description"]="",["kind"]="Bool",["order"]=108}}

Catalog.Categories = {Keybinds="Keybinds", Game="Game", Audio="Audio", Accessibility="Accessibility", Optimization="Optimization", Emote="Emotes", Customization="Customization", Privacy="Privacy", Advanced="Advanced / Dev"}
local categoryOrder = {"Keybinds","Game","Audio","Accessibility","Optimization","Emote","Customization","Privacy","Advanced"}
local deferred = {Ghosts=true,Haptics=true,ConsoleWheel=true,InventoryRenders=true,ChaseThemes=true,KillerHealthTags=true,BloodhookIcons=true}
local classes = {Bool="BoolValue", Number="NumberValue", String="StringValue", Keybind="StringValue", Textbox="StringValue"}
-- FBProfileHUD catalog additions
for _,entry in {
 {category="Customization",section="INTERFACE",key="PlayerListStyle",title="Player List Style",default="Minimalist",description="Choose the classic or minimalist player list.",kind="String",options={"Classic","Minimalist"},order=74.5},
}do table.insert(Catalog.Entries,entry)end
local byKey = {}
for _,entry in Catalog.Entries do byKey[entry.key] = entry end
function Catalog.Entry(name) return byKey[name] end
local function setting(root,key)
 local found
 for _,value in root:GetDescendants() do
  if value:IsA("ValueBase") and value.Name==key then
   assert(not found,"Duplicate setting name: "..key)
   found=value
  end
 end
 return found
end
function Catalog.Valid(value,definition)
 if type(value)~=type(definition.Value) then return false end
 if type(value)=="number" then
  if value~=value or math.abs(value)==math.huge then return false end
  local min,max=definition:GetAttribute("MinValue"),definition:GetAttribute("MaxValue")
  if min and value<min or max and value>max then return false end
 elseif type(value)=="string" then
  if #value>256 then return false end
  local options=definition:GetAttribute("Options")
  if options and options~="" and not table.find(string.split(options,"|"),value) then return false end
  if definition:GetAttribute("TemplateType")=="Keybind" then
   local valid=false
   for _,enum in {Enum.KeyCode,Enum.UserInputType} do
    local ok,item=pcall(function()return enum[value]end)
    if ok and item and item.Name==value and value~="Unknown" then valid=true end
   end
   if not valid then return false end
   local console=definition.Name:find("~Console$",1)==nil and definition.Name:find("Console$",1)==nil
   local controller=value:match("^Button")or value:match("^DPad")or value:match("^Thumbstick")
   if console and controller or not console and not controller then return false end
  end
 end
 return true
end
local function metadata(value,entry,default)
 value:SetAttribute("DisplayTitle",entry.title)
 local base=value:GetAttribute("FBSettingsBaseDescription")
 if base==nil then base=value:GetAttribute("DisplayDescription")or entry.title;value:SetAttribute("FBSettingsBaseDescription",base)end
 value:SetAttribute("DisplayDescription",entry.description~=""and entry.description or base)
 value:SetAttribute("LayoutOrder",entry.order)
 value:SetAttribute("Subsection",entry.section)
 value:SetAttribute("TemplateType",entry.kind)
 value:SetAttribute("DefaultValue",default)
 value:SetAttribute("FBSettingsManaged",true)
 if entry.options then value:SetAttribute("Options",table.concat(entry.options,"|")) end
 if entry.min then
  if value:GetAttribute("MinValue")==nil then value:SetAttribute("MinValue",entry.min)end
  if value:GetAttribute("MaxValue")==nil then value:SetAttribute("MaxValue",entry.max)end
  if value:GetAttribute("Step")==nil then value:SetAttribute("Step",entry.step)end
  if value:GetAttribute("PostDisplayTitle")==nil then value:SetAttribute("PostDisplayTitle",entry.suffix)end
 end
 if entry.kind=="Keybind"then value:SetAttribute("DeviceRestriction",entry.key:find("Console$")and"Console"or"PC")end
 if entry.feature then
  value:SetAttribute("FBSettingsFeature",entry.feature)
  if deferred[entry.feature]then value:SetAttribute("DisplayDescription",(value:GetAttribute("DisplayDescription")or entry.title).." — preference saved for the separate "..entry.feature.." feature port.")end
 end
end
function Catalog.Apply(template)
 for _,value in template:GetDescendants()do
  if value:IsA("ValueBase")then
   value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil);value:SetAttribute("FBSettingsManaged",nil)
  elseif value:IsA("Folder")then value:SetAttribute("DisplayTitle",nil)end
 end
 for i,key in categoryOrder do
  local folder=template:FindFirstChild(key)
  if not folder then folder=Instance.new("Folder");folder.Name=key;folder.Parent=template end
  folder:SetAttribute("DisplayTitle",Catalog.Categories[key]);folder:SetAttribute("LayoutOrder",i)
 end
 for _,entry in Catalog.Entries do
  local value=setting(template,entry.key)
  if not value then
   value=Instance.new(classes[entry.kind]);value.Name=entry.key;value.Value=entry.default;value.Parent=template[entry.category]
  end
  assert(value.ClassName==classes[entry.kind],"Unsupported setting type: "..entry.key)
  local default=value:GetAttribute("DefaultValue")
  if default==nil then default=value.Value end
  metadata(value,entry,default)
  -- Preserve the native defaults and valid custom preferences for existing settings.
  if not Catalog.Valid(default,value)then default=entry.default;value:SetAttribute("DefaultValue",default)end
  if not Catalog.Valid(value.Value,value)then value.Value=default end
 end
 -- Keep working console bindings even though the screenshots were captured on PC.
 for _,value in template.Keybinds:GetDescendants()do
  if value:IsA("StringValue")and value.Name:find("Console$")then
   local base=value.Name:gsub("~?Console$","")
   local entry=byKey[base]
   if entry then local copy=table.clone(entry);copy.key=value.Name;copy.order+=0.1;metadata(value,copy,value:GetAttribute("DefaultValue")or value.Value)end
  end
 end
 template:SetAttribute("FBSettingsVersion",Catalog.Version)
end
function Catalog.Normalize(settings,template)
 for _,value in settings:GetDescendants()do
  if value:IsA("ValueBase")then
   local default=setting(template,value.Name)
   if default and default:GetAttribute("FBSettingsManaged")then
    for key,attribute in default:GetAttributes()do value:SetAttribute(key,attribute)end
    if not Catalog.Valid(value.Value,default)then value.Value=default:GetAttribute("DefaultValue")end
   else value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil)end
  end
 end
end
function Catalog.SpectateDirection(settings,key,fallback)
 if not settings then return fallback end
 local bindings=settings:FindFirstChild("Keybinds")
 if not bindings then return fallback end
 local present=false
 local controller=key:match("^Button")or key:match("^DPad")or key:match("^Thumbstick")
 for _,entry in {{"SpectateNext",1},{"SpectatePrevious",-1},{"SpectateNextConsole",1},{"SpectatePreviousConsole",-1},{"SpectateNext~Console",1},{"SpectatePrevious~Console",-1}}do
  local value=bindings:FindFirstChild(entry[1])
  if value and ((entry[1]:find("Console$")~=nil)==(controller~=nil))then present=true;if value.Value==key then return entry[2]end end
 end
 return not present and fallback or nil
end
function Catalog.Update(player,value,requested,template)
 local data=player:FindFirstChild("PlayerData")
 local settings=data and data:FindFirstChild("Settings")
 if typeof(value)~="Instance"or not value:IsA("ValueBase")or not settings or not value:IsDescendantOf(settings)then return false end
 local definition=setting(template,value.Name)
 if not definition or not definition:GetAttribute("FBSettingsManaged")or definition.ClassName~=value.ClassName then return false end
 if requested==nil then requested=definition:GetAttribute("DefaultValue")end
 if not Catalog.Valid(requested,definition)then return false end
 value.Value=requested
 return true
end
return Catalog
]========]
local function find(path)local object=game;for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,path)end;return object end
local function put(path,class)local object=game;for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name)or child(object,name)end;if class then object.ClassName=class end;return object end
local function setup()
 fresh()
 local catalog=put("ReplicatedStorage/Modules/SettingsCatalog","ModuleScript");catalog.Source=oldCatalogSource
 local list=put("ReplicatedStorage/Modules/PlayerList","ModuleScript");list.Source="old player list"
 local hud=put("ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay","ModuleScript");hud.Source="old HUD"
 local size=put("ReplicatedStorage/Systems/Player/UI/Menus/Settings/SettingConnections/StaminaCenterSize","ModuleScript");size.Source="old size handler"
 local template=put("ServerScriptService/Server/Systems/Data/PlayerData/Template");child(template,"Settings");child(template,"Stats")
 local bundle=child(game.ServerStorage,"ProfileHUDPort")
 for _,name in {"PlayerList","PlayerInfoDisplay","ProfileSupport","SettingsCatalog"}do
  local object=child(bundle,name,"ModuleScript");object.Source=name=="SettingsCatalog"and newCatalogSource or "new "..name
  if name=="SettingsCatalog"then object._module=SettingsCatalog end
 end
 return template
end
local function install()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local storage=game:GetService("ServerStorage")
local bundle=storage:FindFirstChild("ProfileHUDPort")or workspace:FindFirstChild("ProfileHUDPort")
assert(bundle,"Import ProfileHUDPort.rbxmx into ServerStorage first.")
local function find(path)local object=game;for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end;return object end
for _,name in {"PlayerList","PlayerInfoDisplay","ProfileSupport","SettingsCatalog"}do assert(bundle:FindFirstChild(name),"Incomplete import: "..name)end
local modules=game.ReplicatedStorage.Modules
local previousList=modules:FindFirstChild("PlayerList")
local hudParent=find("ReplicatedStorage/Systems/Character/Game")
local previousHUD=hudParent:FindFirstChild("PlayerInfoDisplay")
local template=find("ServerScriptService/Server/Systems/Data/PlayerData/Template")
local dataSystems=find("ServerScriptService/Server/Systems/Data")
local catalog=modules:FindFirstChild("SettingsCatalog")
assert(previousList and previousList:IsA("ModuleScript")and previousHUD and previousHUD:IsA("ModuleScript"),"Player list/HUD missing.")
assert(catalog,"Apply the Settings rebuild first.")
local support=dataSystems:FindFirstChild("ProfileSupport")
if previousList:GetAttribute("FBProfileHUDVersion")==1 and previousHUD:GetAttribute("FBProfileHUDVersion")==1 and support then print("Profile/HUD port already installed.");return end
assert(not support,"Another ProfileSupport already exists. Nothing changed.")
assert(catalog.Source==[========[
local Catalog = {}
Catalog.Version = 1
Catalog.Entries = {{["category"]="Keybinds",["section"]="GENERAL",["key"]="Sprinting",["title"]="Sprint Keybind",["default"]="LeftShift",["description"]="",["kind"]="Keybind",["order"]=1},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ShiftLock",["title"]="Shift Lock Keybind",["default"]="LeftAlt",["description"]="",["kind"]="Keybind",["order"]=2},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Interact",["title"]="Interact Keybind",["default"]="F",["description"]="",["kind"]="Keybind",["order"]=3},{["category"]="Keybinds",["section"]="GENERAL",["key"]="DropItem",["title"]="Drop Item Keybind",["default"]="Backspace",["description"]="",["kind"]="Keybind",["order"]=4},{["category"]="Keybinds",["section"]="GENERAL",["key"]="Emote",["title"]="Emote Keybind",["default"]="G",["description"]="",["kind"]="Keybind",["order"]=5},{["category"]="Keybinds",["section"]="GENERAL",["key"]="ZoomToggle",["title"]="Zoom In Keybind",["default"]="Z",["description"]="",["kind"]="Keybind",["order"]=6},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="MainAbility",["title"]="Main Ability Keybind",["default"]="MouseButton1",["description"]="",["kind"]="Keybind",["order"]=7},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility1",["title"]="Alt Ability 1 Keybind",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=8},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility2",["title"]="Alt Ability 2 Keybind",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=9},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility3",["title"]="Alt Ability 3 Keybind",["default"]="R",["description"]="",["kind"]="Keybind",["order"]=10},{["category"]="Keybinds",["section"]="ABILITIES",["key"]="AltAbility4",["title"]="Alt Ability 4 Keybind",["default"]="T",["description"]="",["kind"]="Keybind",["order"]=11},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectateNext",["title"]="Spectate Next",["default"]="E",["description"]="",["kind"]="Keybind",["order"]=12},{["category"]="Keybinds",["section"]="SPECTATING",["key"]="SpectatePrevious",["title"]="Spectate Previous",["default"]="Q",["description"]="",["kind"]="Keybind",["order"]=13},{["category"]="Game",["section"]="GENERAL",["key"]="AFK",["title"]="AFK Mode",["default"]=false,["description"]="Marks you as AFK.",["kind"]="Bool",["order"]=14},{["category"]="Game",["section"]="GENERAL",["key"]="VIPTitleEnabled",["title"]="VIP Title Enabled",["default"]=true,["description"]="Whether your free VIP title appears in chat.",["kind"]="Bool",["order"]=15},{["category"]="Game",["section"]="DISPLAY",["key"]="FieldOfView",["title"]="Field Of View",["default"]=70,["description"]="",["kind"]="Number",["order"]=16,["min"]=50,["max"]=120,["step"]=1,["suffix"]="°"},{["category"]="Game",["section"]="DISPLAY",["key"]="Brightness",["title"]="Brightness",["default"]=0,["description"]="",["kind"]="Number",["order"]=17,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Contrast",["title"]="Contrast",["default"]=0,["description"]="",["kind"]="Number",["order"]=18,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Saturation",["title"]="Saturation",["default"]=0,["description"]="",["kind"]="Number",["order"]=19,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="Exposure",["title"]="Exposure",["default"]=0,["description"]="",["kind"]="Number",["order"]=20,["min"]=-50,["max"]=50,["step"]=1,["suffix"]="%"},{["category"]="Game",["section"]="DISPLAY",["key"]="AltHighlights",["title"]="Display Auras Without Highlights",["default"]=false,["description"]="",["kind"]="Bool",["order"]=21},{["category"]="Game",["section"]="DISPLAY",["key"]="LargeKillerTransparent",["title"]="Large Killer Transparent",["default"]=false,["description"]="",["kind"]="Bool",["order"]=22},{["category"]="Game",["section"]="GAMEPLAY",["key"]="TwoTimeLungeIndicator",["title"]="Two Time Lunge Indicator",["default"]=true,["description"]="",["kind"]="Bool",["order"]=23},{["category"]="Game",["section"]="GAMEPLAY",["key"]="SpecialKillerProperties",["title"]="Special Killer Properties",["default"]=true,["description"]="",["kind"]="Bool",["order"]=24},{["category"]="Game",["section"]="GAMEPLAY",["key"]="BloodhookKeysVisuals",["title"]="Bloodhook Minigame Key Icons",["default"]="Letters",["description"]="",["kind"]="String",["order"]=25,["options"]={"Letters","Arrows"},["feature"]="BloodhookIcons"},{["category"]="Game",["section"]="CONTROLS",["key"]="NewConsoleEmoteWheel",["title"]="New Console Emote Wheel",["default"]=false,["description"]="",["kind"]="Bool",["order"]=26,["feature"]="ConsoleWheel"},{["category"]="Audio",["section"]="VOLUME",["key"]="MusicVolume",["title"]="Music Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=27,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="AmbienceVolume",["title"]="Ambience Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=28,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="EmoteVolume",["title"]="Emote Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=29,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="SFXVolume",["title"]="SFX Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=30,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="VOLUME",["key"]="VoicelineVolume",["title"]="Voiceline Volume",["default"]=100,["description"]="",["kind"]="Number",["order"]=31,["min"]=0,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Audio",["section"]="SOUNDS",["key"]="DisableVoiceFilters",["title"]="Disable Voice Filters",["default"]=false,["description"]="",["kind"]="Bool",["order"]=32},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="HearChaseInSpectate",["title"]="Spectate Chase Themes",["default"]=true,["description"]="",["kind"]="Bool",["order"]=33,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ResumeKillerChaseMusic",["title"]="Resume Killer Chase Music",["default"]=false,["description"]="",["kind"]="Bool",["order"]=34,["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ChaseResumeTime",["title"]="Chase Theme Resume Time",["default"]=7,["description"]="",["kind"]="Number",["order"]=35,["min"]=0,["max"]=30,["step"]=1,["suffix"]="s",["feature"]="ChaseThemes"},{["category"]="Audio",["section"]="CHASE THEMES",["key"]="ContinuousChaseTheme",["title"]="Keep Playing Chase Theme",["default"]=false,["description"]="",["kind"]="Bool",["order"]=36,["feature"]="ChaseThemes"},{["category"]="Accessibility",["section"]="VISUALS",["key"]="LowDetailMode",["title"]="Low Detail Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=37},{["category"]="Accessibility",["section"]="VISUALS",["key"]="EpilepsyMode",["title"]="Epilepsy Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=38},{["category"]="Accessibility",["section"]="VISUALS",["key"]="ColorblindFilter",["title"]="Colorblind Filter",["default"]="Off",["description"]="",["kind"]="String",["order"]=39,["options"]={"Off","Protanopia","Deuteranopia","Tritanopia","Achromatopsia"}},{["category"]="Accessibility",["section"]="VISUALS",["key"]="HeartbeatVisual",["title"]="Heartbeat Visual",["default"]=true,["description"]="",["kind"]="Bool",["order"]=40},{["category"]="Accessibility",["section"]="VISUALS",["key"]="SeeThroughAccessories",["title"]="See-Through Killer Accessories",["default"]=false,["description"]="",["kind"]="Bool",["order"]=41},{["category"]="Accessibility",["section"]="VISUALS",["key"]="GhostEffects",["title"]="Ghost Screen Effects",["default"]=true,["description"]="",["kind"]="Bool",["order"]=42,["feature"]="Ghosts"},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveMusicMode",["title"]="Sensitive Music Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=43},{["category"]="Accessibility",["section"]="SOUND",["key"]="SensitiveSFXMode",["title"]="Sensitive SFX Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=44},{["category"]="Accessibility",["section"]="SOUND",["key"]="HeartbeatSound",["title"]="Heartbeat Sound",["default"]=true,["description"]="",["kind"]="Bool",["order"]=45},{["category"]="Accessibility",["section"]="SOUND",["key"]="SoundIndicators",["title"]="Sound Indicators",["default"]=false,["description"]="",["kind"]="Bool",["order"]=46},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="Haptics",["title"]="Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=47,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsStrength",["title"]="Vibration Strength",["default"]=100,["description"]="",["kind"]="Number",["order"]=48,["min"]=0,["max"]=100,["step"]=1,["suffix"]="%",["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsCombat",["title"]="Combat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=49,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsHeartbeat",["title"]="Heartbeat Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=50,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsEvents",["title"]="Event Vibration",["default"]=true,["description"]="",["kind"]="Bool",["order"]=51,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsUIClick",["title"]="Button Taps",["default"]=true,["description"]="",["kind"]="Bool",["order"]=52,["feature"]="Haptics"},{["category"]="Accessibility",["section"]="HAPTICS",["key"]="HapticsSimple",["title"]="Simple Vibration",["default"]=false,["description"]="",["kind"]="Bool",["order"]=53,["feature"]="Haptics"},{["category"]="Optimization",["section"]="EFFECTS",["key"]="RagdollLimit",["title"]="Ragdoll Limit",["default"]=15,["description"]="",["kind"]="Number",["order"]=54,["min"]=0,["max"]=50,["step"]=1,["suffix"]=""},{["category"]="Optimization",["section"]="EFFECTS",["key"]="VFXEnabled",["title"]="Particles Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=55},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheEnabled",["title"]="Smart Sound Cache (Memory Efficiency)",["default"]=true,["description"]="",["kind"]="Bool",["order"]=56},{["category"]="Optimization",["section"]="LOADING",["key"]="SmartCacheTime",["title"]="Smart Sound Cache Time",["default"]=300,["description"]="",["kind"]="Number",["order"]=57,["min"]=30,["max"]=300,["step"]=1,["suffix"]="s"},{["category"]="Optimization",["section"]="LOADING",["key"]="PreloadAllEnabled",["title"]="Preload All Assets (HEAVY)",["default"]=false,["description"]="",["kind"]="Bool",["order"]=58},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteCameraSubject",["title"]="Emote Camera",["default"]="Head",["description"]="",["kind"]="String",["order"]=59,["options"]={"Head","Torso","None"}},{["category"]="Emote",["section"]="GENERAL",["key"]="EmoteSyncing",["title"]="Emote Syncing",["default"]=true,["description"]="",["kind"]="Bool",["order"]=60},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteVFXDisabled",["title"]="Emote VFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=61},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteSFXDisabled",["title"]="Emote SFX Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=62},{["category"]="Emote",["section"]="EFFECTS",["key"]="EmoteHandsDisabled",["title"]="Emote Hands Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=63},{["category"]="Emote",["section"]="EFFECTS",["key"]="PlayerEmotesAffected",["title"]="Personal Emotes Affected",["default"]=true,["description"]="",["kind"]="Bool",["order"]=64},{["category"]="Customization",["section"]="INTERFACE",["key"]="UIScale",["title"]="UI Scale",["default"]=100,["description"]="",["kind"]="Number",["order"]=65,["min"]=70,["max"]=130,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoEnabled",["title"]="Survivor UI Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=66},{["category"]="Customization",["section"]="INTERFACE",["key"]="SurvivorInfoDisplayType",["title"]="Survivor UI Display Type",["default"]="Side",["description"]="",["kind"]="String",["order"]=67,["options"]={"Side","Stacked","Icons"}},{["category"]="Customization",["section"]="INTERFACE",["key"]="DeathScreenEnabled",["title"]="Death Screen Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=68},{["category"]="Customization",["section"]="INTERFACE",["key"]="EXPCashNotifsDisabled",["title"]="Disable EXP + Cash Notifs",["default"]=false,["description"]="",["kind"]="Bool",["order"]=69},{["category"]="Customization",["section"]="INTERFACE",["key"]="MapHeader",["title"]="Map Header",["default"]=true,["description"]="",["kind"]="Bool",["order"]=70},{["category"]="Customization",["section"]="INTERFACE",["key"]="DisplayExtraLevel",["title"]="Display Extra Levels",["default"]=false,["description"]="",["kind"]="Bool",["order"]=71},{["category"]="Customization",["section"]="INTERFACE",["key"]="ShowPing",["title"]="Show Ping",["default"]=false,["description"]="",["kind"]="Bool",["order"]=72},{["category"]="Customization",["section"]="INTERFACE",["key"]="InventorySkinRenders",["title"]="Skin Renders In Inventory",["default"]=false,["description"]="",["kind"]="Bool",["order"]=73,["feature"]="InventoryRenders"},{["category"]="Customization",["section"]="INTERFACE",["key"]="PlayerInfoLayout",["title"]="Player Info Layout",["default"]="Auto",["description"]="",["kind"]="String",["order"]=74,["options"]={"Auto","Desktop","Mobile"},["feature"]="ProfileLayout"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterStaminaCounter",["title"]="Center Stamina Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=75},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCountByOne",["title"]="Stamina Counter Counts By 1",["default"]=false,["description"]="",["kind"]="Bool",["order"]=76},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="StaminaCenterSize",["title"]="Stamina UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=77,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="CenterHealthCounter",["title"]="Center Health Counter",["default"]=false,["description"]="",["kind"]="Bool",["order"]=78,["feature"]="HealthCounter"},{["category"]="Customization",["section"]="STAMINA & HEALTH",["key"]="HealthCenterSize",["title"]="Health UI Size",["default"]=100,["description"]="",["kind"]="Number",["order"]=79,["min"]=25,["max"]=200,["step"]=1,["suffix"]="%",["feature"]="HealthCounter"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="DynamicCamSway",["title"]="Camera Sway Amount",["default"]=0,["description"]="",["kind"]="Number",["order"]=80,["min"]=0,["max"]=10,["step"]=0.1,["suffix"]="°"},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeEnabled",["title"]="Screen Shaking Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=81},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenShakeOnLow",["title"]="Shake Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=82},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ScreenDesaturation",["title"]="Desaturate Screen When Low",["default"]=true,["description"]="",["kind"]="Bool",["order"]=83},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="InjuredVignette",["title"]="Vignette When Damaged",["default"]=true,["description"]="",["kind"]="Bool",["order"]=84},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="ChaseEffectsDisabled",["title"]="Chase Effects Disabled",["default"]=false,["description"]="",["kind"]="Bool",["order"]=85},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairEnabled",["title"]="Crosshair Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=86},{["category"]="Customization",["section"]="CAMERA & SCREEN",["key"]="CrosshairID",["title"]="Crosshair ID",["default"]="8360620314",["description"]="",["kind"]="Textbox",["order"]=87},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitboxEffectsEnabled",["title"]="Hit Effects Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=88},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitmarkersEnabled",["title"]="Hitmarkers Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=89},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="AccumulatedHitmarkers",["title"]="Accumulated Hitmarkers",["default"]=false,["description"]="",["kind"]="Bool",["order"]=90},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundsEnabled",["title"]="Hitsounds Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=91},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="HitsoundID",["title"]="Hitsound ID",["default"]="18350903398",["description"]="",["kind"]="Textbox",["order"]=92},{["category"]="Customization",["section"]="HIT EFFECTS",["key"]="KillsoundID",["title"]="Killsound ID",["default"]="1053865439",["description"]="",["kind"]="Textbox",["order"]=93},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagsEnabled",["title"]="Nametags Enabled",["default"]=true,["description"]="",["kind"]="Bool",["order"]=94},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDistance",["title"]="Nametag Viewing Distance",["default"]=30,["description"]="",["kind"]="Number",["order"]=95,["min"]=0,["max"]=100,["step"]=1,["suffix"]=""},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagDisplayType",["title"]="Nametag Display Type",["default"]="On Hover",["description"]="",["kind"]="String",["order"]=96,["options"]={"On Hover","Distance Dependent"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagHealthType",["title"]="Health Display Type",["default"]="Health",["description"]="",["kind"]="String",["order"]=97,["options"]={"Percentage","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle1",["title"]="Nametag Display Title 1",["default"]="Survivor Name",["description"]="",["kind"]="String",["order"]=98,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle2",["title"]="Nametag Display Title 2",["default"]="Username",["description"]="",["kind"]="String",["order"]=99,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="NametagTitle3",["title"]="Nametag Display Title 3",["default"]="Health",["description"]="",["kind"]="String",["order"]=100,["options"]={"Survivor Name","Username","Health"}},{["category"]="Customization",["section"]="NAMETAGS",["key"]="KillerSurvivorHealth",["title"]="Survivor Health As Killer",["default"]=false,["description"]="",["kind"]="Bool",["order"]=101,["feature"]="KillerHealthTags"},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideSurvivorLevel",["title"]="Hide Survivor Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=102},{["category"]="Privacy",["section"]="PROFILE",["key"]="HideKillerLevel",["title"]="Hide Killer Level",["default"]=false,["description"]="",["kind"]="Bool",["order"]=103},{["category"]="Advanced",["section"]="DEBUG",["key"]="DebugMode",["title"]="Dev Mode",["default"]=false,["description"]="",["kind"]="Bool",["order"]=104},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowHitboxes",["title"]="Visible Attack Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=105},{["category"]="Advanced",["section"]="DEBUG",["key"]="ShowPlayerHitboxes",["title"]="Visible Collision Hitboxes",["default"]=false,["description"]="",["kind"]="Bool",["order"]=106},{["category"]="Advanced",["section"]="EXTRAS",["key"]="RagdollSillies",["title"]="Funnier Ragdolls",["default"]=false,["description"]="",["kind"]="Bool",["order"]=107},{["category"]="Advanced",["section"]="EXTRAS",["key"]="NoHeadMovement",["title"]="No Head Movement",["default"]=false,["description"]="",["kind"]="Bool",["order"]=108}}

Catalog.Categories = {Keybinds="Keybinds", Game="Game", Audio="Audio", Accessibility="Accessibility", Optimization="Optimization", Emote="Emotes", Customization="Customization", Privacy="Privacy", Advanced="Advanced / Dev"}
local categoryOrder = {"Keybinds","Game","Audio","Accessibility","Optimization","Emote","Customization","Privacy","Advanced"}
local deferred = {Ghosts=true,Haptics=true,ConsoleWheel=true,InventoryRenders=true,ProfileLayout=true,HealthCounter=true,ChaseThemes=true,KillerHealthTags=true,BloodhookIcons=true}
local classes = {Bool="BoolValue", Number="NumberValue", String="StringValue", Keybind="StringValue", Textbox="StringValue"}
local byKey = {}
for _,entry in Catalog.Entries do byKey[entry.key] = entry end
function Catalog.Entry(name) return byKey[name] end
local function setting(root,key)
 local found
 for _,value in root:GetDescendants() do
  if value:IsA("ValueBase") and value.Name==key then
   assert(not found,"Duplicate setting name: "..key)
   found=value
  end
 end
 return found
end
function Catalog.Valid(value,definition)
 if type(value)~=type(definition.Value) then return false end
 if type(value)=="number" then
  if value~=value or math.abs(value)==math.huge then return false end
  local min,max=definition:GetAttribute("MinValue"),definition:GetAttribute("MaxValue")
  if min and value<min or max and value>max then return false end
 elseif type(value)=="string" then
  if #value>256 then return false end
  local options=definition:GetAttribute("Options")
  if options and options~="" and not table.find(string.split(options,"|"),value) then return false end
  if definition:GetAttribute("TemplateType")=="Keybind" then
   local valid=false
   for _,enum in {Enum.KeyCode,Enum.UserInputType} do
    local ok,item=pcall(function()return enum[value]end)
    if ok and item and item.Name==value and value~="Unknown" then valid=true end
   end
   if not valid then return false end
   local console=definition.Name:find("~Console$",1)==nil and definition.Name:find("Console$",1)==nil
   local controller=value:match("^Button")or value:match("^DPad")or value:match("^Thumbstick")
   if console and controller or not console and not controller then return false end
  end
 end
 return true
end
local function metadata(value,entry,default)
 value:SetAttribute("DisplayTitle",entry.title)
 local base=value:GetAttribute("FBSettingsBaseDescription")
 if base==nil then base=value:GetAttribute("DisplayDescription")or entry.title;value:SetAttribute("FBSettingsBaseDescription",base)end
 value:SetAttribute("DisplayDescription",entry.description~=""and entry.description or base)
 value:SetAttribute("LayoutOrder",entry.order)
 value:SetAttribute("Subsection",entry.section)
 value:SetAttribute("TemplateType",entry.kind)
 value:SetAttribute("DefaultValue",default)
 value:SetAttribute("FBSettingsManaged",true)
 if entry.options then value:SetAttribute("Options",table.concat(entry.options,"|")) end
 if entry.min then
  if value:GetAttribute("MinValue")==nil then value:SetAttribute("MinValue",entry.min)end
  if value:GetAttribute("MaxValue")==nil then value:SetAttribute("MaxValue",entry.max)end
  if value:GetAttribute("Step")==nil then value:SetAttribute("Step",entry.step)end
  if value:GetAttribute("PostDisplayTitle")==nil then value:SetAttribute("PostDisplayTitle",entry.suffix)end
 end
 if entry.kind=="Keybind"then value:SetAttribute("DeviceRestriction",entry.key:find("Console$")and"Console"or"PC")end
 if entry.feature then
  value:SetAttribute("FBSettingsFeature",entry.feature)
  if deferred[entry.feature]then value:SetAttribute("DisplayDescription",(value:GetAttribute("DisplayDescription")or entry.title).." — preference saved for the separate "..entry.feature.." feature port.")end
 end
end
function Catalog.Apply(template)
 for _,value in template:GetDescendants()do
  if value:IsA("ValueBase")then
   value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil);value:SetAttribute("FBSettingsManaged",nil)
  elseif value:IsA("Folder")then value:SetAttribute("DisplayTitle",nil)end
 end
 for i,key in categoryOrder do
  local folder=template:FindFirstChild(key)
  if not folder then folder=Instance.new("Folder");folder.Name=key;folder.Parent=template end
  folder:SetAttribute("DisplayTitle",Catalog.Categories[key]);folder:SetAttribute("LayoutOrder",i)
 end
 for _,entry in Catalog.Entries do
  local value=setting(template,entry.key)
  if not value then
   value=Instance.new(classes[entry.kind]);value.Name=entry.key;value.Value=entry.default;value.Parent=template[entry.category]
  end
  assert(value.ClassName==classes[entry.kind],"Unsupported setting type: "..entry.key)
  local default=value:GetAttribute("DefaultValue")
  if default==nil then default=value.Value end
  metadata(value,entry,default)
  -- Preserve the native defaults and valid custom preferences for existing settings.
  if not Catalog.Valid(default,value)then default=entry.default;value:SetAttribute("DefaultValue",default)end
  if not Catalog.Valid(value.Value,value)then value.Value=default end
 end
 -- Keep working console bindings even though the screenshots were captured on PC.
 for _,value in template.Keybinds:GetDescendants()do
  if value:IsA("StringValue")and value.Name:find("Console$")then
   local base=value.Name:gsub("~?Console$","")
   local entry=byKey[base]
   if entry then local copy=table.clone(entry);copy.key=value.Name;copy.order+=0.1;metadata(value,copy,value:GetAttribute("DefaultValue")or value.Value)end
  end
 end
 template:SetAttribute("FBSettingsVersion",Catalog.Version)
end
function Catalog.Normalize(settings,template)
 for _,value in settings:GetDescendants()do
  if value:IsA("ValueBase")then
   local default=setting(template,value.Name)
   if default and default:GetAttribute("FBSettingsManaged")then
    for key,attribute in default:GetAttributes()do value:SetAttribute(key,attribute)end
    if not Catalog.Valid(value.Value,default)then value.Value=default:GetAttribute("DefaultValue")end
   else value:SetAttribute("DisplayTitle",nil);value:SetAttribute("LayoutOrder",nil)end
  end
 end
end
function Catalog.SpectateDirection(settings,key,fallback)
 if not settings then return fallback end
 local bindings=settings:FindFirstChild("Keybinds")
 if not bindings then return fallback end
 local present=false
 local controller=key:match("^Button")or key:match("^DPad")or key:match("^Thumbstick")
 for _,entry in {{"SpectateNext",1},{"SpectatePrevious",-1},{"SpectateNextConsole",1},{"SpectatePreviousConsole",-1},{"SpectateNext~Console",1},{"SpectatePrevious~Console",-1}}do
  local value=bindings:FindFirstChild(entry[1])
  if value and ((entry[1]:find("Console$")~=nil)==(controller~=nil))then present=true;if value.Value==key then return entry[2]end end
 end
 return not present and fallback or nil
end
function Catalog.Update(player,value,requested,template)
 local data=player:FindFirstChild("PlayerData")
 local settings=data and data:FindFirstChild("Settings")
 if typeof(value)~="Instance"or not value:IsA("ValueBase")or not settings or not value:IsDescendantOf(settings)then return false end
 local definition=setting(template,value.Name)
 if not definition or not definition:GetAttribute("FBSettingsManaged")or definition.ClassName~=value.ClassName then return false end
 if requested==nil then requested=definition:GetAttribute("DefaultValue")end
 if not Catalog.Valid(requested,definition)then return false end
 value.Value=requested
 return true
end
return Catalog
]========]or catalog.Source==bundle.SettingsCatalog.Source,"SettingsCatalog has unsupported edits. Nothing changed; send its current Source.")
assert(template:FindFirstChild("Settings")and template:FindFirstChild("Stats"),"Settings and combat stats templates required.")
local profile=template:FindFirstChild("Profile")
assert(not profile or profile:IsA("Folder"),"Existing Profile has unsupported type.")
local newList=bundle.PlayerList:Clone();local newHUD=bundle.PlayerInfoDisplay:Clone();local newSupport=bundle.ProfileSupport:Clone()
local newSettings=template.Settings:Clone();local newProfile=profile and profile:Clone()or Instance.new("Folder");newProfile.Name="Profile"
require(bundle.SettingsCatalog).Apply(newSettings)
for i,default in {"Stat:TimePlayed","Stat:SurvivorKills","Stat:KillerKills"}do
 local field=newProfile:FindFirstChild("Showcase"..i)
 if not field then field=Instance.new("StringValue");field.Name="Showcase"..i;field.Value=default;field.Parent=newProfile end
 assert(field:IsA("StringValue"),"Unsupported showcase slot type.")
end
local background=newProfile:FindFirstChild("Background")
if not background then background=Instance.new("StringValue");background.Name="Background";background.Value="";background.Parent=newProfile end
assert(background:IsA("StringValue"),"Unsupported profile background type.")
newList:SetAttribute("FBProfileHUDVersion",1);newHUD:SetAttribute("FBProfileHUDVersion",1)
local size=find("ReplicatedStorage/Systems/Player/UI/Menus/Settings/SettingConnections/StaminaCenterSize")
local backup=Instance.new("Folder");backup.Name="ProfileHUDBackup_"..os.time()
local originals=Instance.new("Folder");originals.Name="Originals";originals.Parent=backup
local oldSettings=template.Settings
for name,object in {PlayerList=previousList,PlayerInfoDisplay=previousHUD,Settings=oldSettings,Profile=profile}do
 local target=Instance.new("ObjectValue");target.Name=name.."Parent";target.Value=object.Parent;target.Parent=backup
end
for name,object in {Catalog=catalog,CounterSize=size}do
 local saved=Instance.new("StringValue");saved.Name=name;saved.Value=object.Source;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=object;target.Parent=saved
end
backup.Parent=storage
local sizeSource="return {Updated=function()end}"
local ok,err=pcall(function()
 previousList.Parent=originals;previousHUD.Parent=originals;oldSettings.Parent=originals
 if profile then profile.Parent=originals end
 newList.Parent=modules;newHUD.Parent=hudParent;newSettings.Parent=template;newProfile.Parent=template
 catalog.Source=bundle.SettingsCatalog.Source;size.Source=sizeSource;newSupport.Parent=dataSystems
end)
if not ok then
 newList:Destroy();newHUD:Destroy();newSettings:Destroy();newProfile:Destroy();newSupport:Destroy()
 previousList.Parent=modules;previousHUD.Parent=hudParent;oldSettings.Parent=template;if profile then profile.Parent=template end
 pcall(function()catalog.Source=backup.Catalog.Value end);pcall(function()size.Source=backup.CounterSize.Value end)
 backup:Destroy();error("Profile/HUD install rolled back: "..tostring(err))
end
for name,source in {Catalog=catalog.Source,CounterSize=size.Source}do local installed=Instance.new("StringValue");installed.Name="Installed";installed.Value=source;installed.Parent=backup[name]end
local added=Instance.new("ObjectValue");added.Name="AddedSupport";added.Value=newSupport;added.Parent=backup
local profileTarget=Instance.new("ObjectValue");profileTarget.Name="DataTemplate";profileTarget.Value=template;profileTarget.Parent=backup
print("Player list, profiles/showcases and side HUD installed. Save and restart Play. Backup: "..backup:GetFullName())

end
local template=setup();install()
assert(game.ReplicatedStorage.Modules.PlayerList:GetAttribute("FBProfileHUDVersion")==1)
assert(template.Profile.Showcase1.Value=="Stat:TimePlayed"and template.Profile.Showcase2.Value=="Stat:SurvivorKills"and template.Profile.Showcase3.Value=="Stat:KillerKills")
assert(template.Settings.Customization.PlayerListStyle:GetAttribute("Options")=="Classic|Minimalist")
assert(template.Settings.Customization.PlayerInfoLayout:GetAttribute("DisplayDescription"):find("feature port",1,true)==nil)
install()
setup();game.ReplicatedStorage.Modules.SettingsCatalog.Source="edited";local previous=writes
assert(not pcall(install)and writes==previous and game.ReplicatedStorage.Modules.PlayerList.Source=="old player list")
setup();failAt=writes+2;assert(not pcall(install));failAt=nil
assert(game.ReplicatedStorage.Modules.PlayerList.Source=="old player list"and find("ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay").Source=="old HUD")
assert(not find("ServerScriptService/Server/Systems/Data"):FindFirstChild("ProfileSupport"))
local template=setup();install()
local function restore()
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first.")
local backup
for _,item in game.ServerStorage:GetChildren()do if item.Name:match("^ProfileHUDBackup_")and(not backup or item.Name>backup.Name)then backup=item end end
assert(backup,"No profile/HUD backup found.")
for _,name in {"Catalog","CounterSize"}do local saved=backup[name];assert(saved.Target.Value.Source==saved.Installed.Value,"Later Source edits detected; preserve those before restoring.")end
local template=backup.DataTemplate.Value
local modules=game.ReplicatedStorage.Modules
modules.PlayerList:Destroy();game.ReplicatedStorage.Systems.Character.Game.PlayerInfoDisplay:Destroy();template.Settings:Destroy();template.Profile:Destroy()
for _,original in backup.Originals:GetChildren()do original.Parent=backup[original.Name.."Parent"].Value end
for _,name in {"Catalog","CounterSize"}do local saved=backup[name];saved.Target.Value.Source=saved.Value end
if backup.AddedSupport.Value then backup.AddedSupport.Value:Destroy()end
backup:Destroy();print("Previous player list/profile/HUD restored. Save and restart Play.")

end
restore()
assert(game.ReplicatedStorage.Modules.PlayerList.Source=="old player list"and find("ReplicatedStorage/Systems/Character/Game/PlayerInfoDisplay").Source=="old HUD")
assert(game.ReplicatedStorage.Modules.SettingsCatalog.Source==oldCatalogSource and not template:FindFirstChild("Profile"))
print("PASS profile/HUD installer: settings integration, default showcases, idempotence, Source preflight, injected-write rollback and restoration")
