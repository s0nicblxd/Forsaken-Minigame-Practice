-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local RunService = game:GetService("RunService");
local u1 = false;
local u2 = 0;
local u3 = nil;
local u4 = {};
local v5 = {};

local function teamOf(p6: userdata?) -- Line: 24
    if p6 then
        p6 = p6.Parent;
    end;

    if p6 and p6.Parent == workspace:FindFirstChild("Players") then
        return p6.Name;
    end;

    return nil;
end;

local function soundSource(p7: userdata) -- Line: 34
    local Parent = p7.Parent;
    local v8;

    if Parent and Parent:IsA("BasePart") then
        v8 = Parent.Position;
    elseif Parent and Parent:IsA("Attachment") then
        v8 = Parent.WorldPosition;
    else
        v8 = nil;
    end;

    local v9 = p7:FindFirstAncestorWhichIsA("Model");

    while v9 do
        local v10;

        if v9 then
            v10 = v9.Parent;
        else
            v10 = v9;
        end;

        local v11;

        if v10 and v10.Parent == workspace:FindFirstChild("Players") then
            v11 = v10.Name;
        else
            v11 = nil;
        end;

        if v11 then
            break;
        end;

        v9 = v9:FindFirstAncestorWhichIsA("Model");
    end;

    if v9 and not v8 then
        v8 = v9:GetPivot().Position;
    end;

    return v9, v8;
end;

local function getScreenGui() -- Line: 51
    -- upvalues: u3 (ref), Players (copy)
    if u3 and u3.Parent then
        return u3;
    end;

    local v12 = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui");

    if not v12 then
        return nil;
    end;

    u3 = script.SoundIndicatorsUI:Clone();
    u3.Parent = v12;

    return u3;
end;

local function ping(p13: userdata, p14: vector) -- Line: 64
    -- upvalues: u3 (ref), Players (copy), u4 (copy)
    local v15;

    if u3 and u3.Parent then
        v15 = u3;
    else
        local v16 = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui");

        if v16 then
            u3 = script.SoundIndicatorsUI:Clone();
            u3.Parent = v16;
            v15 = u3;
        else
            v15 = nil;
        end;
    end;

    if not v15 then
        return;
    end;

    local v17 = u4[p13];

    if not (v17 and v17.Frame.Parent) then
        local v18 = 0;
        local v19 = (1 / 0);
        local v20 = nil;

        for i, v in u4 do
            v18 = v18 + 1;

            if v.Started < v19 then
                v19 = v.Started;
                v20 = i;
            end;
        end;

        if v18 >= 2 and v20 then
            u4[v20].Frame:Destroy();
            u4[v20] = nil;
        end;

        local v21 = v15.Holder.IndicatorTemplate:Clone();
        v21.Name = "Indicator";
        v21.Visible = true;
        v21.Parent = v15.Holder;
        v17 = {
            Frame = v21,
            Position = p14,
            Started = os.clock()
        };
        u4[p13] = v17;
    end;

    v17.Position = p14;
    v17.Started = os.clock();
end;

local function update() -- Line: 114
    -- upvalues: u4 (copy), u2 (ref)
    local workspace_CurrentCamera = workspace.CurrentCamera;

    if not workspace_CurrentCamera then
        return;
    end;

    for i, v in u4 do
        local v22 = os.clock() - v.Started;

        if v22 > 1.5 or not v.Frame.Parent then
            v.Frame:Destroy();
            u4[i] = nil;
        else
            local v23 = workspace_CurrentCamera.CFrame:VectorToObjectSpace(v.Position - workspace_CurrentCamera.CFrame.Position);
            local Frame = v.Frame;
            local math_atan2_ret = math.atan2(v23.X, -v23.Z);
            Frame.Rotation = math.deg(math_atan2_ret);
            local v24 = v22 / 1.5;
            v.Frame.Arc.ImageTransparency = v24;
            v.Frame.Arc.Bright.ImageTransparency = 1 - (1 - v24) * u2;
        end;
    end;
end;

workspace.DescendantAdded:Connect(function(p25: userdata) -- Line: 95, Name: onSoundAdded
    -- upvalues: u1 (ref), Players (copy), soundSource (copy), ping (copy)
    if not (u1 and (p25:IsA("Sound") and (not p25.Looped and p25.SoundId ~= ""))) then
        return;
    end;

    local Character = Players.LocalPlayer.Character;
    local v26;

    if Character then
        v26 = Character.Parent;
    else
        v26 = Character;
    end;

    local v27;

    if v26 and v26.Parent == workspace:FindFirstChild("Players") then
        v27 = v26.Name;
    else
        v27 = nil;
    end;

    if v27 ~= "Survivors" and v27 ~= "Killers" then
        return;
    end;

    local v28, v29 = soundSource(p25);
    local v30;

    if v28 then
        v30 = v28.Parent;
    else
        v30 = v28;
    end;

    local v31;

    if v30 and v30.Parent == workspace:FindFirstChild("Players") then
        v31 = v30.Name;
    else
        v31 = nil;
    end;

    if not (v28 and (v29 and (v31 and v31 ~= v27))) then
        return;
    end;

    if Character then
        Character = Character.PrimaryPart;
    end;

    if not Character or (v29 - Character.Position).Magnitude > 50 then
        return;
    end;

    ping(v28, v29);
end);
RunService.RenderStepped:Connect(update);

function v5.SetBrightness(p32: number) -- Line: 145
    -- upvalues: u2 (ref)
    u2 = math.clamp(p32, 0, 1);
end;

function v5.Updated(p33, p34) -- Line: 150
    -- upvalues: u1 (ref), u4 (copy)
    u1 = p34 == true;

    if not u1 then
        for _, v in u4 do
            v.Frame:Destroy();
        end;

        table.clear(u4);
    end;
end;

return v5;