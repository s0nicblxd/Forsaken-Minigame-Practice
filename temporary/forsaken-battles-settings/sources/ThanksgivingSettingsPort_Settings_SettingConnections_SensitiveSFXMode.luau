-- Decompiled with Potassium's decompiler.

local ReplicatedStorage = game:GetService("ReplicatedStorage");
local u1 = { { "Killers", "c00lkidd", "WhimsicalC00l" }, { "Survivors", "Taph", "PlushTaph" }, { "Survivors", "Dusekkar", "PlushDusekkar" }, { "Survivors", "TwoTime", "PlushTwoTime" }, { "Survivors", "Chance", "PlushyChance" }, { "Survivors", "JaneDoe", "FlowJaneDoe" }, { "Killers", "JohnDoe", "GasharpoonJohnDoe" }, { "Killers", "Slasher", "CerealKillerSlasher" }, { "Killers", "Sixer", "ToonGuest666" }, { "Killers", "1x1x1x1", "Toon1x1x1x1" }, { "Killers", "JohnDoe", "ToonJohnDoe" }, { "Survivors", "Shedletsky", "ToonShedletsky" }, { "Survivors", "Guest1337", "ToonGuest" } };
local u2 = { { "Killers", "Noli", "Explosion" }, { "Survivors", "Veeronica", "SprayWiping" }, { "Survivors", "Veeronica", "VandalismWipe" }, { "Killers", "Sixer", "BloodHunt" } };
local u3 = { "Theme", "Ambience", "^Amb", "Introduction", "Victory" };
local u4 = false;
local u5 = false;
local u6 = false;
local u7 = setmetatable({}, {
    __mode = "k"
});
local u8 = {};
local u9 = {};
local u10 = false;
local v11 = {};

local function digits(p12) -- Line: 55
    if p12 == nil then
        return nil;
    end;

    return tostring(p12):match("%d+");
end;

local function isIdTable(p13) -- Line: 61
    local v14;

    if type(p13) == "table" then
        v14 = (p13.ID ~= nil or p13.Id ~= nil) and true or p13.SoundId ~= nil;
    else
        v14 = false;
    end;

    return v14;
end;

local function flatten(p15: any, p16: table) -- Line: 65
    -- upvalues: flatten (copy)
    if typeof(p15) == "string" then
        table.insert(p16, p15);

        return p16;
    end;

    if typeof(p15) == "Instance" and p15:IsA("Sound") then
        table.insert(p16, p15.SoundId);

        return p16;
    end;

    if typeof(p15) == "number" then
        local v17 = `rbxassetid://{p15}`;
        table.insert(p16, v17);

        return p16;
    end;

    local v18;

    if type(p15) == "table" then
        v18 = (p15.ID ~= nil or p15.Id ~= nil) and true or p15.SoundId ~= nil;
    else
        v18 = false;
    end;

    if v18 then
        flatten(p15.ID or (p15.Id or p15.SoundId), p16);

        return p16;
    end;

    if type(p15) == "table" then
        if #p15 > 0 then
            for _, v in ipairs(p15) do
                flatten(v, p16);
            end;

            return p16;
        end;

        local v19 = {};

        for i in p15 do
            local v20 = tostring(i);
            table.insert(v19, v20);
        end;

        table.sort(v19);

        for _, v in ipairs(v19) do
            flatten(p15[v] or p15[tonumber(v)], p16);
        end;
    end;

    return p16;
end;

local function pairSounds(p21, p22) -- Line: 96
    -- upvalues: pairSounds (copy), flatten (copy), u8 (copy)
    local v23;

    if type(p21) == "table" then
        local v24;

        if type(p21) == "table" then
            v24 = (p21.ID ~= nil or p21.Id ~= nil) and true or p21.SoundId ~= nil;
        else
            v24 = false;
        end;

        v23 = not v24 and #p21 == 0;
    else
        v23 = false;
    end;

    local v25;

    if type(p22) == "table" then
        local v26;

        if type(p22) == "table" then
            v26 = (p22.ID ~= nil or p22.Id ~= nil) and true or p22.SoundId ~= nil;
        else
            v26 = false;
        end;

        v25 = not v26 and #p22 == 0;
    else
        v25 = false;
    end;

    if v23 and v25 then
        for i, v in p21 do
            pairSounds(v, p22[i]);
        end;

        return;
    end;

    local v27 = flatten(p21, {});
    local v28 = flatten(p22, {});

    for i, v in ipairs(v27) do
        local v29;

        if v == nil then
            v29 = nil;
        else
            v29 = tostring(v):match("%d+");
        end;

        local v30 = v28[i] or v28[1];

        if v29 and v30 then
            local v31;

            if v30 == nil then
                v31 = nil;
            else
                v31 = tostring(v30):match("%d+");
            end;

            if v31 ~= v29 then
                u8[v29] = v30;
            end;
        end;
    end;
end;

local function isMusicKey(p32: string) -- Line: 118
    -- upvalues: u3 (copy)
    for _, v in ipairs(u3) do
        if string.find(p32, v) then
            return true;
        end;
    end;

    return false;
end;

local function readSounds(p33: userdata?) -- Line: 128
    if not (p33 and p33:IsA("ModuleScript")) then
        return nil;
    end;

    local success, result = pcall(require, p33);

    if success and (type(result) == "table" and type(result.Sounds) == "table") then
        return result.Sounds;
    end;

    return nil;
end;

local function build() -- Line: 136
    -- upvalues: u5 (ref), u6 (ref), ReplicatedStorage (copy), u1 (copy), isMusicKey (copy), pairSounds (copy), u2 (copy), flatten (copy), u9 (copy)
    if u5 or u6 then
        return;
    end;

    u6 = true;
    local Assets = ReplicatedStorage:WaitForChild("Assets", 10);
    local v34;

    if Assets then
        v34 = Assets:WaitForChild("Skins", 10);
    else
        v34 = Assets;
    end;

    if not v34 then
        u6 = false;

        return;
    end;

    u5 = true;

    for _, v in ipairs(u1) do
        local v35 = v[1];
        local v36 = v[2];
        local v37 = v[3];
        local v38 = v34:FindFirstChild(v35);
        local v39 = v38 and v38:FindFirstChild(v36) and v38[v36]:FindFirstChild(v37);
        local v40 = Assets:FindFirstChild(v35) and Assets[v35]:FindFirstChild(v36);

        if v39 then
            v39 = v39:FindFirstChild("Config");
        end;

        local v41;

        if v39 and v39:IsA("ModuleScript") then
            local success, result = pcall(require, v39);

            if success and (type(result) == "table" and type(result.Sounds) == "table") then
                v41 = result.Sounds;
            else
                v41 = nil;
            end;
        else
            v41 = nil;
        end;

        if v40 then
            v40 = v40:FindFirstChild("Config");
        end;

        local v42;

        if v40 and v40:IsA("ModuleScript") then
            local success, result = pcall(require, v40);

            if success and (type(result) == "table" and type(result.Sounds) == "table") then
                v42 = result.Sounds;
            else
                v42 = nil;
            end;
        else
            v42 = nil;
        end;

        if v41 and v42 then
            for i, v2 in v41 do
                if type(i) == "string" and not isMusicKey(i) then
                    pairSounds(v2, v42[i]);
                end;
            end;
        end;
    end;

    for _, v in ipairs(u2) do
        local v43 = Assets:FindFirstChild(v[1]) and Assets[v[1]]:FindFirstChild(v[2]);

        if v43 then
            v43 = v43:FindFirstChild("Config");
        end;

        local v44;

        if v43 and v43:IsA("ModuleScript") then
            local success, result = pcall(require, v43);

            if success and (type(result) == "table" and type(result.Sounds) == "table") then
                v44 = result.Sounds;
            else
                v44 = nil;
            end;
        else
            v44 = nil;
        end;

        if v44 then
            v44 = v44[v[3]];
        end;

        for _, v2 in ipairs((flatten(v44, {}))) do
            local v45;

            if v2 == nil then
                v45 = nil;
            else
                v45 = tostring(v2):match("%d+");
            end;

            if v45 then
                u9[v45] = true;
            end;
        end;
    end;
end;

local function handleSound(p46: userdata) -- Line: 181
    -- upvalues: u4 (ref), u8 (copy), u9 (copy), u7 (copy)
    if not u4 then
        return;
    end;

    local SoundId = p46.SoundId;
    local v47;

    if SoundId == nil then
        v47 = nil;
    else
        v47 = tostring(SoundId):match("%d+");
    end;

    local v48;

    if v47 then
        v48 = u8[v47];
    else
        v48 = v47;
    end;

    local v49 = v47 and u9[v47];

    if not v49 then
        if v48 then
            local v50;

            if v48 == nil then
                v50 = nil;
            else
                v50 = tostring(v48):match("%d+");
            end;

            v49 = u9[v50 or ""];
        else
            v49 = v48;
        end;
    end;

    if not (v48 or (v49 or u7[p46])) then
        return;
    end;

    local v51 = u7[p46];

    if not v51 then
        v51 = {
            Id = p46.SoundId,
            Volume = p46.Volume
        };
        u7[p46] = v51;
    end;

    if v48 then
        local IsPlaying = p46.IsPlaying;
        v51.Id = p46.SoundId;
        p46.SoundId = v48;

        if IsPlaying then
            p46:Play();
        end;
    end;

    if not v49 or p46:GetAttribute("SensitiveTurnedDown") then
        if not v49 and p46:GetAttribute("SensitiveTurnedDown") then
            p46:SetAttribute("SensitiveTurnedDown", nil);
            p46.Volume = v51.Volume;
        end;

        return;
    end;

    p46:SetAttribute("SensitiveTurnedDown", true);
    v51.Volume = p46.Volume;
    p46.Volume = p46.Volume * 0.3;
end;

local function restoreAll() -- Line: 218
    -- upvalues: u7 (copy), u8 (copy)
    for i, v in u7 do
        if i.Parent then
            if i:GetAttribute("SensitiveTurnedDown") then
                i:SetAttribute("SensitiveTurnedDown", nil);
                i.Volume = v.Volume;
            end;

            local Id = v.Id;
            local v52;

            if Id == nil then
                v52 = nil;
            else
                v52 = tostring(Id):match("%d+");
            end;

            if u8[v52 or ""] and i.SoundId ~= v.Id then
                local IsPlaying = i.IsPlaying;
                i.SoundId = v.Id;

                if IsPlaying then
                    i:Play();
                end;
            end;
        end;
    end;

    table.clear(u7);
end;

local function watchSound(u53: userdata) -- Line: 239
    -- upvalues: handleSound (copy)
    if u53.ClassName ~= "Sound" then
        return;
    end;

    handleSound(u53);
    u53:GetPropertyChangedSignal("SoundId"):Connect(function() -- Line: 243
        -- upvalues: handleSound (ref), u53 (copy)
        handleSound(u53);
    end);
end;

local function startWatching() -- Line: 249
    -- upvalues: u10 (ref), watchSound (copy), handleSound (copy)
    if u10 then
        return;
    end;

    u10 = true;
    game.DescendantAdded:Connect(watchSound);

    for _, v in ipairs({ workspace, game:GetService("SoundService"), game:GetService("Players").LocalPlayer }) do
        for _, descendant in ipairs(v:GetDescendants()) do
            if descendant.ClassName == "Sound" then
                handleSound(descendant);
                descendant:GetPropertyChangedSignal("SoundId"):Connect(function() -- Line: 243
                    -- upvalues: handleSound (ref), descendant (copy)
                    handleSound(descendant);
                end);
            end;
        end;
    end;
end;

function v11.Updated(p54, p55) -- Line: 265
    -- upvalues: u4 (ref), restoreAll (copy), build (copy), startWatching (copy)
    local v56 = u4;
    u4 = p55 == true;

    if v56 and not u4 then
        restoreAll();
    end;

    if u4 then
        task.spawn(function() -- Line: 272
            -- upvalues: build (ref), startWatching (ref)
            build();
            startWatching();
        end);
    end;
end;

return v11;