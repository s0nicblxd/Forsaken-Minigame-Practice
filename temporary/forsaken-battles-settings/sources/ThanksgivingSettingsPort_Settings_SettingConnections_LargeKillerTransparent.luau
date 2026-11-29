-- Decompiled with Potassium's decompiler.

local CollectionService = game:GetService("CollectionService");
local Players = game:GetService("Players");
local RunService = game:GetService("RunService");
local LocalPlayer = Players.LocalPlayer;
local u1 = false;
local u2 = nil;
local v3 = {};

local function isLargeKiller(u4: userdata?) -- Line: 29
    -- upvalues: LocalPlayer (copy), CollectionService (copy)
    local Players2 = workspace:FindFirstChild("Players");

    if Players2 then
        Players2 = Players2:FindFirstChild("Killers");
    end;

    if not (u4 and (Players2 and u4.Parent == Players2)) then
        return false;
    end;

    local v5 = u4:FindFirstChildOfClass("Humanoid");

    if not v5 or v5.Health <= 0 then
        return false;
    end;

    local success, result = pcall(function() -- Line: 42
        -- upvalues: LocalPlayer (ref), u4 (copy)
        local v6 = require(game.ReplicatedStorage.Modules.Actors).CurrentActors[LocalPlayer];
        local v7;

        if v6 then
            if v6.Rig == u4 then
                v7 = v6.Config and v6.Config.LargeKiller == true;
            else
                v7 = false;
            end;
        else
            v7 = v6;
        end;

        return v7;
    end);

    if success and result then
        return true;
    end;

    for _, v in CollectionService:GetTagged("LargeKiller") do
        if v == u4 or v:IsDescendantOf(u4) then
            return true;
        end;
    end;

    return false;
end;

local function isFadeable(p8: userdata) -- Line: 60
    return p8:IsA("BasePart") or p8:IsA("Decal");
end;

local function stop() -- Line: 66
    -- upvalues: u2 (ref), RunService (copy)
    if not u2 then
        return;
    end;

    RunService:UnbindFromRenderStep("LargeKillerTransparent");

    for _, v in u2.Connections do
        v:Disconnect();
    end;

    for i in u2.Parts do
        if i.Parent then
            i.LocalTransparencyModifier = 0;
        end;
    end;

    u2 = nil;
end;

local function start(u9: userdata) -- Line: 82
    -- upvalues: stop (copy), u2 (ref), RunService (copy)
    stop();
    local u10 = {
        Character = u9,
        Parts = {},
        Connections = {}
    };
    u2 = u10;

    for _, descendant in u9:GetDescendants() do
        if descendant:IsA("BasePart") or descendant:IsA("Decal") then
            u10.Parts[descendant] = true;
        end;
    end;

    table.insert(u10.Connections, u9.DescendantAdded:Connect(function(p11) -- Line: 92
        -- upvalues: u10 (copy)
        if p11:IsA("BasePart") or p11:IsA("Decal") then
            u10.Parts[p11] = true;
        end;
    end));
    local v12 = u9:FindFirstChildOfClass("Humanoid");

    if v12 then
        table.insert(u10.Connections, v12.Died:Connect(stop));
    end;

    table.insert(u10.Connections, u9.DescendantRemoving:Connect(function(p13) -- Line: 101
        -- upvalues: u10 (copy)
        if u10.Parts[p13] then
            u10.Parts[p13] = nil;
            p13.LocalTransparencyModifier = 0;
        end;
    end));
    RunService:BindToRenderStep("LargeKillerTransparent", Enum.RenderPriority.Camera.Value + 1, function() -- Line: 109
        -- upvalues: u9 (copy), u10 (copy)
        local workspace_CurrentCamera = workspace.CurrentCamera;

        if not (workspace_CurrentCamera and u9.Parent) then
            return;
        end;

        if (workspace_CurrentCamera.CFrame.Position - workspace_CurrentCamera.Focus.Position).Magnitude < 1 then
            return;
        end;

        local v14 = (30 - (workspace_CurrentCamera.CFrame.Position - u9:GetPivot().Position).Magnitude) / 18;
        local v15 = math.clamp(v14, 0, 1) * 0.85;

        for i in u10.Parts do
            i.LocalTransparencyModifier = i:IsA("Decal") and v15 > 0 and 1 or v15;
        end;
    end);
end;

local function refresh() -- Line: 126
    -- upvalues: LocalPlayer (copy), u1 (ref), isLargeKiller (copy), u2 (ref), start (copy), stop (copy)
    local Character = LocalPlayer.Character;
    local v16 = u1 and isLargeKiller(Character);

    if v16 and (not u2 or u2.Character ~= Character) then
        start(Character);

        return;
    end;

    if not v16 and u2 then
        stop();
    end;
end;

task.spawn(function() -- Line: 142
    -- upvalues: refresh (copy)
    while true do
        local v17, v18;

        repeat
            task.wait(0.5);
            v17, v18 = pcall(refresh);
        until not v17;

        warn((`[{script}]: {v18}`));
    end;
end);

function v3.Updated(p19, p20) -- Line: 153
    -- upvalues: u1 (ref), LocalPlayer (copy), isLargeKiller (copy), u2 (ref), start (copy), stop (copy)
    u1 = p20 == true;
    local Character = LocalPlayer.Character;
    local v21 = u1 and isLargeKiller(Character);

    if v21 and (not u2 or u2.Character ~= Character) then
        start(Character);

        return;
    end;

    if not v21 and u2 then
        stop();
    end;
end;

return v3;