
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

local LocalPlayer=player;local other=fixture("Other")
local Util={ConvertToAbbreviation=function(_,value)return value end}
local function showStat(p35: table, p36: userdata) -- Line: 248
    -- upvalues: Util (copy), LocalPlayer (copy)
    local statName = p36.Name == "TotalKills" and "Kills" or p36.Name;
    local v37 = p35.Stats[statName];

    if not (v37 and p36:IsA("ValueBase")) then
        return;
    end;

    local Value = p36.Value;
    local v38;

    if typeof(Value) == "number" then
        v38 = tostring(Util:ConvertToAbbreviation(Value));
    else
        v38 = tostring(Value);
    end;

    if p36.Name == "Money" then
        v38 = `${v38}`;
    end;

    v37.Text = v38;

    if statName == "Kills" and (p35.Player ~= LocalPlayer and typeof(Value) == "number") then
        p35.Gui.LayoutOrder = p35.Order - math.floor(Value) * 1000;
    end;
end;


local row={Stats={Kills={},Money={}},Player=other,Gui={},Order=1}
showStat(row,data.Stats.General.TotalKills);assert(row.Stats.Kills.Text=="7"and row.Gui.LayoutOrder==-6999)
local money=Instance.new("NumberValue");money.Name="Money";money.Value=123;showStat(row,money);assert(row.Stats.Money.Text=="$123")
data.Stats.General.TotalKills.Value=12;showStat(row,data.Stats.General.TotalKills);assert(row.Stats.Kills.Text=="12")
local color={};function color:Lerp()return self end
local ColorSequence={new=function(value)return {Keypoints={{Value=value}}}end}
local NumberSequence={new=function(value)return value end}
local NumberSequenceKeypoint={new=function(t,value)return {Time=t,Value=value}end}
local Enum={EasingStyle={Quad=1},EasingDirection={Out=1}}
local TweenService={GetValue=function(_,alpha)return 1-(1-alpha)^2 end}
local UDim2={fromScale=function(x,y)return {X={Scale=x},Y={Scale=y}}end}
local fillGradient={};local backgroundGradient={}
local fill={FindFirstChildOfClass=function()return fillGradient end}
local drain={FindFirstChild=function(_,name)return name=="Fill"and fill end,FindFirstChildOfClass=function()return backgroundGradient end}
local Stamina={Parent=true,FindFirstChild=function()return drain end}
local u10={};local u56=1;local u57=0;local u58=false;local u59=0;local u60=0;local u66=0
local u61={Idle={DrainImage={Color3=ColorSequence.new(color)},Background={Color3=ColorSequence.new(color),Transparency=1}},Running={DrainImage={Color3=ColorSequence.new(color)},Background={Color3=ColorSequence.new(color),Transparency=.35}}}
local RunService={UnbindFromRenderStep=function()end}
    local function renderStaminaRecovery(p67: number) -- Line: 472
        -- upvalues: Stamina (copy), RunService (ref), u10 (copy), u57 (ref), u56 (ref), u58 (ref), u66 (ref), u60 (ref), TweenService (ref), u61 (copy)
        if not (Stamina and Stamina.Parent) then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed stamina bar.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local Drain = Stamina:FindFirstChild("Drain");

        if not Drain then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed background.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local Fill = Drain:FindFirstChild("Fill");

        if not Fill then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed drain image.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        if not u10 then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed center drain image.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local v68 = Fill:FindFirstChildOfClass("UIGradient");

        if not v68 then
            v68 = Instance.new("UIGradient");
            v68.Name = "TransparencyGradient";
            v68.Parent = Fill;
        end;

        local v69 = Drain:FindFirstChildOfClass("UIGradient");

        if not v69 then
            v69 = Instance.new("UIGradient");
            v69.Name = "BackgroundGradient";
            v69.Parent = Drain;
        end;

        u57 = u57 + (u56 - u57) * math.min(p67 * 16, 1);

        if u57 <= 0.001 then
            v68.Transparency = NumberSequence.new(1);

            return;
        end;

        if u58 then
            u66 = u66 + p67;
            u60 = (math.sin(u66 * 3.141592653589793 / 0.75 - 1.5707963267948966) + 1) / 2;
        else
            u60 = math.max(u60 - p67 / 0.75, 0);
            u66 = 0;
        end;

        local Value = TweenService:GetValue(u60, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
        local Idle = u61.Idle;
        local Running = u61.Running;
        v68.Color = ColorSequence.new(Idle.DrainImage.Color3.Keypoints[1].Value:Lerp(Running.DrainImage.Color3.Keypoints[1].Value, Value));
        v69.Color = ColorSequence.new(Idle.Background.Color3.Keypoints[1].Value:Lerp(Running.Background.Color3.Keypoints[1].Value, Value));
        Drain.ImageTransparency = math.lerp(Idle.Background.Transparency, Running.Background.Transparency, Value);
        local Value2 = TweenService:GetValue(math.clamp(u57 / 1, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
        local v70 = Value2 < 0.01 and 0 or Value2;
        local math_clamp_ret = math.clamp(v70, 0, 0.999);
        u10.Size = UDim2.fromScale(v70 / 5, 0.005);
        local NumberSequence_new_ret = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(math_clamp_ret, 0),
            NumberSequenceKeypoint.new(math_clamp_ret, 1),
            NumberSequenceKeypoint.new(1, 1)
        });
        v68.Transparency = NumberSequence_new_ret;
        v69.Transparency = NumberSequence_new_ret;
    end;


renderStaminaRecovery(1)
assert(u10.Size.X.Scale==.2 and u10.Size.Y.Scale==.005,"center recovery width differs from native /5 geometry")
assert(fillGradient.Transparency[2].Time==.999)
u56=0;renderStaminaRecovery(1);assert(fillGradient.Transparency==1)
print("PASS native UI renderer functions: real TotalKills/money formatting and kill ordering, changed kill value, native center recovery width and expired recovery transparency")

local LocalPlayer=player;local Character=child(player,"Character","Model");local backpack=child(player,"Backpack","Backpack")
child(Character,"Sword","Tool");child(backpack,"Medkit","Tool");child(Character,"Part","Part")
local shown;local function __setIndicator(value)shown=value end
local u74={Amount={}}
        local function refreshHeldItems()
            local count = LocalPlayer:GetAttribute("Gears");
            if type(count) ~= "number" then
                count = 0;
                for _, container in {LocalPlayer:FindFirstChildOfClass("Backpack"), Character} do
                    if container then for _, tool in container:GetChildren() do if tool:IsA("Tool") then count += 1; end; end; end;
                end;
            end;
            __setIndicator(count > 0);
            u74.Amount.Text = tostring(math.max(0, math.floor(count)));
        end;
refreshHeldItems();assert(shown and u74.Amount.Text=="2")
player:SetAttribute("Gears",3);refreshHeldItems();assert(u74.Amount.Text=="3")
player:SetAttribute("Gears",0);refreshHeldItems();assert(not shown and u74.Amount.Text=="0")
print("PASS native held-item indicator: existing Gears attribute and legacy Backpack/Character Tool fallback")
