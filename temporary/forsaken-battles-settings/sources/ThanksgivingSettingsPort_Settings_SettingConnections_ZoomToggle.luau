-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local UserInputService = game:GetService("UserInputService");
local LocalPlayer = Players.LocalPlayer;
local u1 = "Z";
local u2 = false;
local u3 = nil;
local v4 = {};

local function currentDistance() -- Line: 20
    -- upvalues: LocalPlayer (copy)
    local workspace_CurrentCamera = workspace.CurrentCamera;

    if workspace_CurrentCamera then
        return (workspace_CurrentCamera.CFrame.Position - workspace_CurrentCamera.Focus.Position).Magnitude;
    end;

    return LocalPlayer.CameraMinZoomDistance;
end;

local function snapTo(p5: number, p6: number, p7: number) -- Line: 28
    -- upvalues: LocalPlayer (copy)
    LocalPlayer.CameraMaxZoomDistance = math.max(p5, LocalPlayer.CameraMinZoomDistance);
    LocalPlayer.CameraMinZoomDistance = p5;
    LocalPlayer.CameraMaxZoomDistance = p5;
    task.wait();
    LocalPlayer.CameraMinZoomDistance = p6;
    LocalPlayer.CameraMaxZoomDistance = p7;
end;

local function zoomIn() -- Line: 38
    -- upvalues: u3 (ref), LocalPlayer (copy), u2 (ref)
    local v8 = {
        Min = LocalPlayer.CameraMinZoomDistance,
        Max = LocalPlayer.CameraMaxZoomDistance
    };
    local workspace_CurrentCamera = workspace.CurrentCamera;
    local v9;

    if workspace_CurrentCamera then
        v9 = (workspace_CurrentCamera.CFrame.Position - workspace_CurrentCamera.Focus.Position).Magnitude;
    else
        v9 = LocalPlayer.CameraMinZoomDistance;
    end;

    v8.Distance = v9;
    u3 = v8;
    u2 = true;
    local Min = u3.Min;
    local Min2 = u3.Min;
    local Max = u3.Max;
    LocalPlayer.CameraMaxZoomDistance = math.max(Min, LocalPlayer.CameraMinZoomDistance);
    LocalPlayer.CameraMinZoomDistance = Min;
    LocalPlayer.CameraMaxZoomDistance = Min;
    task.wait();
    LocalPlayer.CameraMinZoomDistance = Min2;
    LocalPlayer.CameraMaxZoomDistance = Max;
end;

local function zoomBack() -- Line: 49
    -- upvalues: u2 (ref), u3 (ref), LocalPlayer (copy)
    u2 = false;
    local v10 = u3;
    u3 = nil;

    if not v10 then
        return;
    end;

    local math_clamp_ret = math.clamp(v10.Distance, v10.Min, v10.Max);
    local Min = v10.Min;
    local Max = v10.Max;
    LocalPlayer.CameraMaxZoomDistance = math.max(math_clamp_ret, LocalPlayer.CameraMinZoomDistance);
    LocalPlayer.CameraMinZoomDistance = math_clamp_ret;
    LocalPlayer.CameraMaxZoomDistance = math_clamp_ret;
    task.wait();
    LocalPlayer.CameraMinZoomDistance = Min;
    LocalPlayer.CameraMaxZoomDistance = Max;
end;

UserInputService.InputBegan:Connect(function(p11: userdata, p12: boolean) -- Line: 62
    -- upvalues: u1 (ref), u2 (ref), u3 (ref), LocalPlayer (copy)
    if p12 or p11.KeyCode.Name ~= u1 then
        return;
    end;

    if u2 then
        u2 = false;
        local v13 = u3;
        u3 = nil;

        if not v13 then
            return;
        end;

        local math_clamp_ret = math.clamp(v13.Distance, v13.Min, v13.Max);
        local Min = v13.Min;
        local Max = v13.Max;
        LocalPlayer.CameraMaxZoomDistance = math.max(math_clamp_ret, LocalPlayer.CameraMinZoomDistance);
        LocalPlayer.CameraMinZoomDistance = math_clamp_ret;
        LocalPlayer.CameraMaxZoomDistance = math_clamp_ret;
        task.wait();
        LocalPlayer.CameraMinZoomDistance = Min;
        LocalPlayer.CameraMaxZoomDistance = Max;

        return;
    end;

    local v14 = {
        Min = LocalPlayer.CameraMinZoomDistance,
        Max = LocalPlayer.CameraMaxZoomDistance
    };
    local workspace_CurrentCamera = workspace.CurrentCamera;
    local v15;

    if workspace_CurrentCamera then
        v15 = (workspace_CurrentCamera.CFrame.Position - workspace_CurrentCamera.Focus.Position).Magnitude;
    else
        v15 = LocalPlayer.CameraMinZoomDistance;
    end;

    v14.Distance = v15;
    u3 = v14;
    u2 = true;
    local Min = u3.Min;
    local Min2 = u3.Min;
    local Max = u3.Max;
    LocalPlayer.CameraMaxZoomDistance = math.max(Min, LocalPlayer.CameraMinZoomDistance);
    LocalPlayer.CameraMinZoomDistance = Min;
    LocalPlayer.CameraMaxZoomDistance = Min;
    task.wait();
    LocalPlayer.CameraMinZoomDistance = Min2;
    LocalPlayer.CameraMaxZoomDistance = Max;
end);
LocalPlayer.CharacterAdded:Connect(function() -- Line: 74
    -- upvalues: u2 (ref), u3 (ref)
    u2 = false;
    u3 = nil;
end);

function v4.Updated(p16, p17) -- Line: 80
    -- upvalues: u1 (ref)
    if typeof(p17) == "string" and p17 ~= "" then
        u1 = p17;
    end;
end;

return v4;