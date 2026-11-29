-- Decompiled with Potassium's decompiler.

local CollectionService = game:GetService("CollectionService");
local Players = game:GetService("Players");
local RunService = game:GetService("RunService");
local LocalPlayer = Players.LocalPlayer;
local u1 = false;
local u2 = {};
local u3 = 0.8;
local u4 = nil;
local v5 = {};

local function isFadeable(p6: userdata) -- Line: 28
    return p6:IsA("BasePart") or p6:IsA("Decal");
end;

local function readAmount() -- Line: 34
    local success, result = pcall(function() -- Line: 35
        local SeeThroughAccessoriesAmount = require(game.ReplicatedStorage.Modules.DataHandler):ReadPath("Settings"):FindFirstChild("SeeThroughAccessoriesAmount", true);

        if SeeThroughAccessoriesAmount then
            SeeThroughAccessoriesAmount = SeeThroughAccessoriesAmount.Value;
        end;

        return SeeThroughAccessoriesAmount;
    end);
    local v7 = success and tonumber(result) or 80;

    return math.clamp(v7 / 100, 0, 1);
end;

local function collectPieces() -- Line: 45
    -- upvalues: LocalPlayer (copy), CollectionService (copy)
    local v8 = {};
    local Players2 = workspace:FindFirstChild("Players");

    if Players2 then
        Players2 = Players2:FindFirstChild("Killers");
    end;

    if not Players2 then
        return v8;
    end;

    local Character = LocalPlayer.Character;

    for _, v in CollectionService:GetTagged("SeeThroughAccessory") do
        if v:IsDescendantOf(Players2) and not (Character and v:IsDescendantOf(Character)) then
            if v:IsA("BasePart") or v:IsA("Decal") then
                v8[v] = true;
            end;

            for _, descendant in v:GetDescendants() do
                if descendant:IsA("BasePart") or descendant:IsA("Decal") then
                    v8[descendant] = true;
                end;
            end;
        end;
    end;

    return v8;
end;

local function rebuild() -- Line: 70
    -- upvalues: u1 (ref), collectPieces (copy), u2 (ref), u3 (ref)
    local v9 = not u1 and {} or collectPieces();

    for i in u2 do
        if not v9[i] and i.Parent then
            i.LocalTransparencyModifier = 0;
        end;
    end;

    u2 = v9;
    local success, result = pcall(function() -- Line: 35
        local SeeThroughAccessoriesAmount = require(game.ReplicatedStorage.Modules.DataHandler):ReadPath("Settings"):FindFirstChild("SeeThroughAccessoriesAmount", true);

        if SeeThroughAccessoriesAmount then
            SeeThroughAccessoriesAmount = SeeThroughAccessoriesAmount.Value;
        end;

        return SeeThroughAccessoriesAmount;
    end);
    local v10 = success and tonumber(result) or 80;
    u3 = math.clamp(v10 / 100, 0, 1);
end;

task.spawn(function() -- Line: 87
    -- upvalues: u1 (ref), u2 (ref), rebuild (copy)
    while true do
        repeat
            task.wait(0.5);
        until u1 or next(u2);

        local success, result = pcall(rebuild);

        if not success then
            warn((`[{script}]: {result}`));
        end;
    end;
end);

function v5.Updated(p11, p12) -- Line: 100
    -- upvalues: u1 (ref), rebuild (copy), u4 (ref), RunService (copy), u2 (ref), u3 (ref)
    u1 = p12 == true;
    rebuild();

    if u1 and not u4 then
        u4 = RunService.RenderStepped:Connect(function() -- Line: 106
            -- upvalues: u2 (ref), u3 (ref)
            for i in u2 do
                if i.Parent then
                    i.LocalTransparencyModifier = u3;
                end;
            end;
        end);

        return;
    end;

    if not u1 and u4 then
        u4:Disconnect();
        u4 = nil;
    end;
end;

return v5;