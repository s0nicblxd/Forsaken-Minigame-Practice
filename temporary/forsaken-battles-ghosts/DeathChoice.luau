local DataHandler = require(game.ReplicatedStorage.Modules.DataHandler)
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local script_Config = require(script.Config)
local Random_new_ret = Random.new()
local Helper = {Config = script_Config}
function Helper.IsSettingOn(key)
    local ok, settings = pcall(DataHandler.ReadPath, DataHandler, "Settings")
    local value = ok and settings and settings:FindFirstChild(key, true)
    return not (value and value:IsA("BoolValue") and value.Value == false)
end
local function typeOut(p24: userdata, p25: string, p26: (...any) -> ...any, p27)

    local Typed = p24:FindFirstChild("Typed");

    if Typed then
        Typed:Destroy();
    end;

    local v28 = script.Typed:Clone();
    v28.Parent = p24;
    local math_floor_ret = math.floor(p24.AbsoluteSize.Y * 0.85);
    local math_max_ret = math.max(math_floor_ret, 8);
    local GetTextBoundsParams = Instance.new("GetTextBoundsParams");
    GetTextBoundsParams.Font = p24.FontFace;
    GetTextBoundsParams.Size = math_max_ret;
    GetTextBoundsParams.Width = 10000;
    local u29 = {};

    local function widthOf(p30: string)

        if u29[p30] == nil then
            GetTextBoundsParams.Text = p30;
            local success, result = pcall(TextService.GetTextBoundsAsync, TextService, GetTextBoundsParams);
            local v31;

            if success and result.X > 0 then
                v31 = result.X;
            else
                v31 = math_max_ret * 0.3;
            end;

            u29[p30] = v31;
        end;

        return u29[p30];
    end;

    local v32 = {};
    local v33 = 0;
    local v34 = {};

    for i, v in utf8.graphemes(p25) do
        local string_sub_ret = string.sub(p25, i, v);
        table.insert(v32, string_sub_ret);

        if u29[string_sub_ret] == nil then
            GetTextBoundsParams.Text = string_sub_ret;
            local success, result = pcall(TextService.GetTextBoundsAsync, TextService, GetTextBoundsParams);
            local v35;

            if success and result.X > 0 then
                v35 = result.X;
            else
                v35 = math_max_ret * 0.3;
            end;

            u29[string_sub_ret] = v35;
        end;

        v33 = v33 + u29[string_sub_ret];
    end;

    local v36 = (p24.AbsoluteSize.X - v33) / 2;
    local v37 = p24.AbsoluteSize.Y / 2;
    local TweenInfo_new_ret = TweenInfo.new(script_Config.GlyphTime, Enum.EasingStyle.Back, Enum.EasingDirection.Out);

    for _, v in v32 do
        if p26() then
            break;
        end;

        if u29[v] == nil then
            GetTextBoundsParams.Text = v;
            local success, result = pcall(TextService.GetTextBoundsAsync, TextService, GetTextBoundsParams);
            local v38;

            if success and result.X > 0 then
                v38 = result.X;
            else
                v38 = math_max_ret * 0.3;
            end;

            u29[v] = v38;
        end;

        local v39 = u29[v];
        local UDim2_fromOffset_ret = UDim2.fromOffset(v36 + v39 / 2, v37);
        v36 = v36 + v39;

        if not string.match(v, "^%s$") then
            local v40 = script.Glyph:Clone();
            v40.Text = v;
            v40.TextSize = math_max_ret;
            v40.Size = UDim2.fromOffset(v39 + math_max_ret, math_max_ret * 1.3);
            v40.Position = UDim2_fromOffset_ret + UDim2.fromOffset(0, math_max_ret * script_Config.GlyphRise);
            v40.Rotation = Random_new_ret:NextNumber(-script_Config.GlyphSpin, script_Config.GlyphSpin);
            v40.TextTransparency = 1;
            v40.TextStrokeTransparency = 1;

            if p27 then
                v40.TextColor3 = p27;
            end;

            v40.Parent = v28;
            table.insert(v34, v40);
            TweenService:Create(v40, TweenInfo_new_ret, {
                Rotation = 0,
                TextTransparency = 0,
                Position = UDim2_fromOffset_ret,
                TextStrokeTransparency = script.Glyph.TextStrokeTransparency
            }):Play();
            task.wait(script_Config.TypeGap);
        end;
    end;

    return v34;
end;

Helper.TypeOut = typeOut
return Helper
