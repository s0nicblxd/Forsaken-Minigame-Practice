-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local u1 = {
    puzzleDone = true,
    puzzlesDone = true,
    lineErase = true,
    lineDraw = true,
    lineConnect = true,
    dragBegin = true,
    dragEnd = true,
    error = true,
    tick = true,
    generatorEnter = true,
    generatorLeave = true,
    wireMatch = true,
    lockHit = true,
    lockBreak = true,
    gearTurn = true
};
local u2 = false;
local v3 = {};

local function isFixing() -- Line: 21
    -- upvalues: Players (copy)
    local Character = Players.LocalPlayer.Character;

    if Character then
        Character = Character:FindFirstChildOfClass("Humanoid");
    end;

    if Character then
        Character = Character.SeatPart;
    end;

    local v4;

    if Character == nil then
        v4 = false;
    else
        v4 = Character:FindFirstAncestor("Generator") ~= nil;
    end;

    return v4;
end;

local function isObservantSound(p5: userdata) -- Line: 30
    local Parent = p5.Parent;
    local v6;

    if Parent == nil then
        v6 = false;
    else
        v6 = string.find(Parent.Name, "NoliWarning", 1, true) ~= nil;
    end;

    return v6;
end;

local function isGeneratorSound(p7: userdata) -- Line: 37
    -- upvalues: u1 (copy), Players (copy)
    local Parent = p7.Parent;
    local v8;

    if Parent == nil then
        v8 = false;
    else
        v8 = string.find(Parent.Name, "NoliWarning", 1, true) ~= nil;
    end;

    if v8 then
        return false;
    end;

    if p7:FindFirstAncestor("Generator") then
        return true;
    end;

    local v9;

    if u1[p7.Name] == true and p7.Parent == workspace:FindFirstChild("Sounds") then
        local Character = Players.LocalPlayer.Character;

        if Character then
            Character = Character:FindFirstChildOfClass("Humanoid");
        end;

        if Character then
            Character = Character.SeatPart;
        end;

        if Character == nil then
            v9 = false;
        else
            v9 = Character:FindFirstAncestor("Generator") ~= nil;
        end;
    else
        v9 = false;
    end;

    return v9;
end;

local function mute(p10: userdata) -- Line: 48
    if p10:GetAttribute("MutedFromVolume") ~= nil then
        return;
    end;

    p10:SetAttribute("MutedFromVolume", p10.Volume);
    p10.Volume = 0;
end;

local function unmute(p11: userdata) -- Line: 55
    local Attribute = p11:GetAttribute("MutedFromVolume");

    if Attribute == nil then
        return;
    end;

    p11.Volume = Attribute;
    p11:SetAttribute("MutedFromVolume", nil);
end;

workspace.DescendantAdded:Connect(function(p12) -- Line: 67
    -- upvalues: u2 (ref), u1 (copy), Players (copy)
    if u2 and p12:IsA("Sound") then
        local Parent = p12.Parent;
        local v13;

        if Parent == nil then
            v13 = false;
        else
            v13 = string.find(Parent.Name, "NoliWarning", 1, true) ~= nil;
        end;

        local v14;

        if v13 then
            v14 = false;
        elseif p12:FindFirstAncestor("Generator") then
            v14 = true;
        elseif u1[p12.Name] == true and p12.Parent == workspace:FindFirstChild("Sounds") then
            local Character = Players.LocalPlayer.Character;

            if Character then
                Character = Character:FindFirstChildOfClass("Humanoid");
            end;

            if Character then
                Character = Character.SeatPart;
            end;

            if Character == nil then
                v14 = false;
            else
                v14 = Character:FindFirstAncestor("Generator") ~= nil;
            end;
        else
            v14 = false;
        end;

        if v14 then
            if p12:GetAttribute("MutedFromVolume") ~= nil then
                return;
            end;

            p12:SetAttribute("MutedFromVolume", p12.Volume);
            p12.Volume = 0;
        end;
    end;
end);

function v3.Updated(p15, p16) -- Line: 74
    -- upvalues: u2 (ref)
    u2 = p16 == true;

    for _, descendant in workspace:GetDescendants() do
        if descendant:IsA("Sound") then
            local v17;

            if u2 and descendant:FindFirstAncestor("Generator") then
                local Parent = descendant.Parent;
                local v18;

                if Parent == nil then
                    v18 = false;
                else
                    v18 = string.find(Parent.Name, "NoliWarning", 1, true) ~= nil;
                end;

                if v18 then
                    if not u2 then
                        v17 = descendant:GetAttribute("MutedFromVolume");

                        if v17 ~= nil then
                            descendant.Volume = v17;
                            descendant:SetAttribute("MutedFromVolume", nil);
                        end;
                    end;
                elseif descendant:GetAttribute("MutedFromVolume") == nil then
                    descendant:SetAttribute("MutedFromVolume", descendant.Volume);
                    descendant.Volume = 0;
                end;
            elseif not u2 then
                v17 = descendant:GetAttribute("MutedFromVolume");

                if v17 ~= nil then
                    descendant.Volume = v17;
                    descendant:SetAttribute("MutedFromVolume", nil);
                end;
            end;
        end;
    end;
end;

return v3;