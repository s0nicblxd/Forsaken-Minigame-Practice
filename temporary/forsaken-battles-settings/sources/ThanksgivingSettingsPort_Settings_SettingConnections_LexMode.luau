-- Decompiled with Potassium's decompiler.

local Players = game:GetService("Players");
local Color3_fromRGB_ret = Color3.fromRGB(255, 190, 220);
local u1 = false;
local v2 = {};

local function isAbilityIcon(p3: userdata) -- Line: 18
    local v4 = p3:IsA("ImageButton");

    if v4 then
        if p3:FindFirstChild("AbilityName") == nil then
            v4 = false;
        else
            v4 = p3:FindFirstChild("Clipping") ~= nil;
        end;
    end;

    return v4;
end;

local function setTint(p5: userdata?, p6: boolean) -- Line: 23
    -- upvalues: Color3_fromRGB_ret (copy)
    if not (p5 and p5:IsA("GuiObject")) then
        return;
    end;

    local LexModeTint = p5:FindFirstChild("LexModeTint");

    if not p6 or LexModeTint then
        if not p6 and LexModeTint then
            LexModeTint:Destroy();
        end;

        return;
    end;

    local UIGradient = Instance.new("UIGradient");
    UIGradient.Name = "LexModeTint";
    UIGradient.Color = ColorSequence.new(Color3_fromRGB_ret);
    UIGradient.Parent = p5;
end;

local function tintIcon(p7: userdata) -- Line: 38
    -- upvalues: setTint (copy), u1 (ref)
    local v8 = p7:IsA("ImageButton");

    if v8 then
        if p7:FindFirstChild("AbilityName") == nil then
            v8 = false;
        else
            v8 = p7:FindFirstChild("Clipping") ~= nil;
        end;
    end;

    if not v8 then
        return;
    end;

    setTint(p7, u1);
    setTint(p7.Clipping:FindFirstChild("Top"), u1);
end;

task.spawn(function() -- Line: 49
    -- upvalues: Players (copy), u1 (ref), tintIcon (copy)
    Players.LocalPlayer:WaitForChild("PlayerGui").DescendantAdded:Connect(function(p9) -- Line: 51
        -- upvalues: u1 (ref), tintIcon (ref)
        if u1 then
            task.defer(tintIcon, p9);
        end;
    end);
end);

function v2.Updated(p10, p11) -- Line: 60
    -- upvalues: u1 (ref), Players (copy), setTint (copy)
    local v12;

    if p11 == true then
        v12 = Players.LocalPlayer.UserId == 153672367;
    else
        v12 = false;
    end;

    u1 = v12;
    local v13 = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui");

    for _, v in v13 and v13:GetDescendants() or {} do
        local v14 = v:IsA("ImageButton");

        if v14 then
            if v:FindFirstChild("AbilityName") == nil then
                v14 = false;
            else
                v14 = v:FindFirstChild("Clipping") ~= nil;
            end;
        end;

        if v14 then
            setTint(v, u1);
            setTint(v.Clipping:FindFirstChild("Top"), u1);
        end;
    end;
end;

return v2;