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