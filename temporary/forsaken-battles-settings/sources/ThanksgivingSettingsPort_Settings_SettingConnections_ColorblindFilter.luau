-- Decompiled with Potassium's decompiler.

local ColorPalette = require(game.ReplicatedStorage.Modules.SettingsColorPalette);
local u1 = {
    Protanopia = {
        Saturation = 0.1,
        Contrast = 0.1,
        TintColor = Color3.new(1, 1, 1)
    },
    Deuteranopia = {
        Saturation = 0.1,
        Contrast = 0.1,
        TintColor = Color3.new(1, 1, 1)
    },
    Tritanopia = {
        Saturation = 0.1,
        Contrast = 0.1,
        TintColor = Color3.new(1, 1, 1)
    },
    Achromatopsia = {
        Saturation = 0,
        Contrast = 0.2,
        TintColor = Color3.new(1, 1, 1)
    }
};
local u2 = "Off";
local u3 = nil;
local v4 = {};

local function apply() -- Line: 23
    -- upvalues: u3 (ref), u1 (copy), u2 (ref)
    local workspace_CurrentCamera = workspace.CurrentCamera;

    if not workspace_CurrentCamera then
        return;
    end;

    if not (u3 and u3.Parent) then
        u3 = workspace_CurrentCamera:FindFirstChild("ColorblindFilter") or Instance.new("ColorCorrectionEffect");
        u3.Name = "ColorblindFilter";
    end;

    u3.Parent = workspace_CurrentCamera;
    local v5 = u1[u2];
    u3.Enabled = v5 ~= nil;

    if v5 then
        for i, v in v5 do
            u3[i] = v;
        end;
    end;
end;

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(apply);

function v4.Updated(p6, p7) -- Line: 45
    -- upvalues: u2 (ref), u1 (copy), ColorPalette (copy), apply (copy)
    u2 = not u1[p7] and "Off" or p7;
    ColorPalette:Set(u2);
    apply();
end;

return v4;