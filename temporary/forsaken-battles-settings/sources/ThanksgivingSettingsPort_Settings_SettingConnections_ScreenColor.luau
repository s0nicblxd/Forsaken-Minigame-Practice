-- Decompiled with Potassium's decompiler.

local Lighting = game:GetService("Lighting");
local u1 = {
    Brightness = 0,
    Contrast = 0,
    Saturation = 0
};
local u2 = {
    Brightness = 50,
    Contrast = 50,
    Saturation = 50,
    Exposure = 50
};
local u3 = nil;

local function apply() -- Line: 14
    -- upvalues: u3 (ref), u1 (copy)
    local workspace_CurrentCamera = workspace.CurrentCamera;

    if not workspace_CurrentCamera then
        return;
    end;

    if not (u3 and u3.Parent) then
        u3 = workspace_CurrentCamera:FindFirstChild("SettingsColorCorrection") or Instance.new("ColorCorrectionEffect");
        u3.Name = "SettingsColorCorrection";
    end;

    u3.Parent = workspace_CurrentCamera;
    u3.Brightness = u1.Brightness / 100;
    u3.Contrast = u1.Contrast / 100;
    u3.Saturation = u1.Saturation / 100;
    u3.Enabled = (u1.Brightness ~= 0 or u1.Contrast ~= 0) and true or u1.Saturation ~= 0;
end;

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(apply);
local u4 = 0;
local ExposureCompensation = Lighting.ExposureCompensation;
local u5 = nil;

local function applyExposure() -- Line: 39
    -- upvalues: Lighting (copy), u4 (ref), ExposureCompensation (ref), u5 (ref)
    Lighting:SetAttribute("SettingsExposureOffset", u4);
    Lighting.ExposureCompensation = ExposureCompensation + u4;
    u5 = Lighting.ExposureCompensation;
end;

Lighting:GetPropertyChangedSignal("ExposureCompensation"):Connect(function() -- Line: 46
    -- upvalues: Lighting (copy), u5 (ref), ExposureCompensation (ref), u4 (ref)
    local ExposureCompensation2 = Lighting.ExposureCompensation;

    if ExposureCompensation2 == u5 then
        return;
    end;

    ExposureCompensation = ExposureCompensation2;
    u5 = nil;

    if u4 ~= 0 then
        Lighting:SetAttribute("SettingsExposureOffset", u4);
        Lighting.ExposureCompensation = ExposureCompensation + u4;
        u5 = Lighting.ExposureCompensation;
    end;
end);

return function(u6: string) -- Line: 58
    -- upvalues: u2 (copy), u4 (ref), Lighting (copy), ExposureCompensation (ref), u5 (ref), u1 (copy), apply (copy)
    return {
        Updated = function(p7, p8) -- Line: 61, Name: Updated
            -- upvalues: u2 (ref), u6 (copy), u4 (ref), Lighting (ref), ExposureCompensation (ref), u5 (ref), u1 (ref), apply (ref)
            local v9 = u2[u6] or 0;
            local v10 = tonumber(p8) or 0;
            local math_clamp_ret = math.clamp(v10, -v9, v9);

            if u6 ~= "Exposure" then
                u1[u6] = math_clamp_ret;
                apply();

                return;
            end;

            u4 = math_clamp_ret / 100;
            Lighting:SetAttribute("SettingsExposureOffset", u4);
            Lighting.ExposureCompensation = ExposureCompensation + u4;
            u5 = Lighting.ExposureCompensation;
        end
    };
end;