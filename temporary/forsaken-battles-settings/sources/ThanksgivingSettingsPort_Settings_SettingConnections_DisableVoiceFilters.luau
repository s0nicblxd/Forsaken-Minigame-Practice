-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local u1 = false;
local u2 = {};

local function voiceOwner(p3: userdata) -- Line: 31
    -- upvalues: Players (copy)
    if not p3:IsA("AudioEmitter") or p3.Name ~= "Emitter" then
        return nil;
    end;

    local v4 = p3:FindFirstAncestorOfClass("Model");

    if not (v4 and (p3.Parent and p3.Parent.Parent == v4)) then
        return nil;
    end;

    if v4 then
        v4 = Players:GetPlayerFromCharacter(v4);
    end;

    if v4 and v4 ~= Players.LocalPlayer then
        return v4;
    end;

    return nil;
end;

local function bypass(u5: userdata) -- Line: 50
    -- upvalues: voiceOwner (copy), u2 (copy)
    local v6 = voiceOwner(u5);

    if v6 then
        v6 = v6:FindFirstChild("AudioDeviceInput");
    end;

    if not v6 or u2[u5] then
        return;
    end;

    local AudioEmitter = Instance.new("AudioEmitter");
    AudioEmitter.Name = "UnfilteredEmitter";
    AudioEmitter.AudioInteractionGroup = "Player";
    AudioEmitter:SetDistanceAttenuation(u5:GetDistanceAttenuation());
    AudioEmitter.Parent = u5.Parent;
    local Wire = Instance.new("Wire");
    Wire.SourceInstance = v6;
    Wire.TargetInstance = AudioEmitter;
    Wire.Parent = AudioEmitter;
    u5.AudioInteractionGroup = "FilteredVoice";
    u2[u5] = AudioEmitter;
    local u7 = {};
    table.insert(u7, u5.Destroying:Once(function() -- Line: 74, Name: drop
        -- upvalues: u7 (copy), u2 (ref), u5 (copy), AudioEmitter (copy)
        for _, v in u7 do
            v:Disconnect();
        end;

        if u2[u5] == AudioEmitter then
            u2[u5] = nil;
        end;

        AudioEmitter:Destroy();
    end));
    table.insert(u7, u5.AncestryChanged:Connect(function() -- Line: 84
        -- upvalues: u5 (copy), u7 (copy), u2 (ref), AudioEmitter (copy)
        if not u5:IsDescendantOf(game) then
            for _, v in u7 do
                v:Disconnect();
            end;

            if u2[u5] == AudioEmitter then
                u2[u5] = nil;
            end;

            AudioEmitter:Destroy();
        end;
    end));
end;

local function watchCharacter(p8: userdata) -- Line: 124
    -- upvalues: u1 (ref), voiceOwner (copy), bypass (copy)
    p8.DescendantAdded:Connect(function(p9) -- Line: 125
        -- upvalues: u1 (ref), voiceOwner (ref), bypass (ref)
        if u1 and voiceOwner(p9) then
            bypass(p9);
        end;
    end);
end;

local function watchPlayer(p10: userdata) -- Line: 132
    -- upvalues: Players (copy), u1 (ref), voiceOwner (copy), bypass (copy), watchCharacter (copy)
    if p10 == Players.LocalPlayer then
        return;
    end;

    if p10.Character then
        p10.Character.DescendantAdded:Connect(function(p11) -- Line: 125
            -- upvalues: u1 (ref), voiceOwner (ref), bypass (ref)
            if u1 and voiceOwner(p11) then
                bypass(p11);
            end;
        end);
    end;

    p10.CharacterAdded:Connect(watchCharacter);
end;

local function eachEmitter(p12: (...any) -> ...any) -- Line: 104
    -- upvalues: Players (copy), voiceOwner (copy)
    for _, v in Players:GetPlayers() do
        local Character = v.Character;

        if v ~= Players.LocalPlayer and Character then
            for _, descendant in Character:GetDescendants() do
                if voiceOwner(descendant) then
                    p12(descendant);
                end;
            end;
        end;
    end;
end;

local function restore(p13: userdata) -- Line: 93
    -- upvalues: u2 (copy)
    local v14 = u2[p13];
    u2[p13] = nil;

    if v14 then
        v14:Destroy();
    end;

    p13.AudioInteractionGroup = "Player";
end;

local v15 = {};

for _, v in Players:GetPlayers() do
    if v ~= Players.LocalPlayer then
        if v.Character then
            v.Character.DescendantAdded:Connect(function(p16) -- Line: 125
                -- upvalues: u1 (ref), voiceOwner (copy), bypass (copy)
                if u1 and voiceOwner(p16) then
                    bypass(p16);
                end;
            end);
        end;

        v.CharacterAdded:Connect(watchCharacter);
    end;
end;

Players.PlayerAdded:Connect(watchPlayer);

function v15.Updated(p17: table, p18: boolean) -- Line: 148
    -- upvalues: u1 (ref), eachEmitter (copy), bypass (copy), restore (copy)
    u1 = p18 == true;
    local v19;

    if u1 then
        v19 = bypass;
    else
        v19 = restore;
    end;

    eachEmitter(v19);
end;

return v15;