-- Decompiled with Potassium's decompiler.

local GuiService = game:GetService("GuiService");
local UserInputService = game:GetService("UserInputService");
local script_Parent = require(script.Parent);
local Sounds = require(game.ReplicatedStorage.Modules.Sounds);

local function snap(p1: number, p2: number) -- Line: 27
    if p2 <= 0 then
        return p1;
    end;

    local v3 = math.round(p1 / p2) * p2;

    return tonumber(string.format("%.4f", v3)) or v3;
end;

return {
    CreateSettingUI = function(u4: userdata) -- Line: 37, Name: CreateSettingUI
        -- upvalues: script_Parent (copy), Sounds (copy), UserInputService (copy), GuiService (copy)
        local u5 = script.Row:Clone();
        local HolderFrame = u5.HolderFrame;
        local SliderFrame = HolderFrame.ControlsFrame.SliderFrame;
        local SliderButton = SliderFrame.SliderButton;
        local UIGradient = SliderFrame.SliderFill.UIGradient;
        local TextBox = HolderFrame.ControlsFrame.InputFrame.TextBox;
        local u6 = script_Parent.newSetting(u4, u5, {
            Holder = HolderFrame,
            Header = HolderFrame.HeaderLabel,
            Description = HolderFrame.DescriptionLabel,
            Changed = HolderFrame.ChangedFrame,
            Reset = HolderFrame.ControlsFrame.ResetButton
        });
        local u7 = tonumber(u4:GetAttribute("MinValue")) or 0;
        local u8 = tonumber(u4:GetAttribute("MaxValue")) or 100;
        local u9 = tonumber(u4:GetAttribute("Step")) or 0;
        local v10 = u4:GetAttribute("PostDisplayTitle") or "";
        local u11 = tostring(v10);
        local Scale = SliderButton.Size.X.Scale;
        local u12 = false;
        local u13 = 0;

        local function paint(p14: number) -- Line: 62
            -- upvalues: u8 (copy), u7 (copy), Scale (copy), SliderButton (copy), UIGradient (copy), TextBox (copy), u11 (copy)
            local v15 = (u7 >= u8 and 0 or math.clamp((p14 - u7) / (u8 - u7), 0, 1)) * (1 - Scale);
            SliderButton.Position = UDim2.new(v15, 0, SliderButton.Position.Y.Scale, SliderButton.Position.Y.Offset);
            UIGradient.Offset = Vector2.new(v15 + Scale / 2 - 0.5, 0);

            if not TextBox:IsFocused() then
                TextBox.Text = string.format("%g", p14) .. u11;
            end;
        end;

        local function preview(p16: number) -- Line: 75
            -- upvalues: u7 (copy), u8 (copy), u9 (copy), u6 (copy), paint (copy), Sounds (ref)
            local math_clamp_ret = math.clamp(p16, u7, u8);
            local v17 = u9;

            if v17 > 0 then
                local v18 = math.round(math_clamp_ret / v17) * v17;
                math_clamp_ret = tonumber(string.format("%.4f", v18)) or v18;
            end;

            if math_clamp_ret == u6.Value then
                return;
            end;

            u6.Value = math_clamp_ret;
            paint(math_clamp_ret);
            Sounds:Play("tick", {
                Volume = 0.025
            });
            u6.Updated:Fire();
        end;

        local function save() -- Line: 86
            -- upvalues: u6 (copy), script_Parent (ref), u4 (copy)
            if u6.Value == script_Parent.getValue(u4) then
                return;
            end;

            script_Parent.send(u4, u6.Value);
        end;

        local function fromScreen(p19: number) -- Line: 92
            -- upvalues: SliderFrame (copy), SliderButton (copy), u7 (copy), u8 (copy)
            local math_max_ret = math.max(1, SliderFrame.AbsoluteSize.X - SliderButton.AbsoluteSize.X);

            return u7 + (u8 - u7) * math.clamp((p19 - SliderFrame.AbsolutePosition.X - SliderButton.AbsoluteSize.X / 2) / math_max_ret, 0, 1);
        end;

        local function lockScroll(p20: boolean) -- Line: 99
            -- upvalues: u5 (copy)
            local v21 = u5:FindFirstAncestorOfClass("ScrollingFrame");

            if v21 then
                v21.ScrollingEnabled = not p20;
            end;
        end;

        local function stopDrag() -- Line: 107
            -- upvalues: u12 (ref), u5 (copy), Sounds (ref), u6 (copy), script_Parent (ref), u4 (copy)
            if not u12 then
                return;
            end;

            u12 = false;
            local v22 = u5:FindFirstAncestorOfClass("ScrollingFrame");

            if v22 then
                v22.ScrollingEnabled = true;
            end;

            Sounds:Play("switch");

            if u6.Value == script_Parent.getValue(u4) then
                return;
            end;

            script_Parent.send(u4, u6.Value);
        end;

        local function startDrag(u23: userdata) -- Line: 117
            -- upvalues: u12 (ref), u5 (copy), Sounds (ref), preview (copy), SliderFrame (copy), SliderButton (copy), u7 (copy), u8 (copy), u6 (copy), script_Parent (ref), u4 (copy)
            if u12 then
                return;
            end;

            if u23.UserInputType ~= Enum.UserInputType.MouseButton1 and u23.UserInputType ~= Enum.UserInputType.Touch then
                return;
            end;

            u12 = true;
            local v24 = u23.UserInputType == Enum.UserInputType.Touch and u5:FindFirstAncestorOfClass("ScrollingFrame");

            if v24 then
                v24.ScrollingEnabled = false;
            end;

            Sounds:Play("switch");
            local X = u23.Position.X;
            local math_max_ret = math.max(1, SliderFrame.AbsoluteSize.X - SliderButton.AbsoluteSize.X);
            preview(u7 + (u8 - u7) * math.clamp((X - SliderFrame.AbsolutePosition.X - SliderButton.AbsoluteSize.X / 2) / math_max_ret, 0, 1));
            local u25 = nil;
            u25 = u23.Changed:Connect(function(p26: string) -- Line: 129
                -- upvalues: u12 (ref), u25 (ref), u23 (copy), u5 (ref), Sounds (ref), u6 (ref), script_Parent (ref), u4 (ref), preview (ref), SliderFrame (ref), SliderButton (ref), u7 (ref), u8 (ref)
                if not u12 then
                    u25:Disconnect();

                    return;
                end;

                if u23.UserInputState ~= Enum.UserInputState.End and u23.UserInputState ~= Enum.UserInputState.Cancel then
                    if p26 == "Position" then
                        local X2 = u23.Position.X;
                        local math_max_ret2 = math.max(1, SliderFrame.AbsoluteSize.X - SliderButton.AbsoluteSize.X);
                        preview(u7 + (u8 - u7) * math.clamp((X2 - SliderFrame.AbsolutePosition.X - SliderButton.AbsoluteSize.X / 2) / math_max_ret2, 0, 1));
                    end;

                    return;
                end;

                u25:Disconnect();

                if not u12 then
                    return;
                end;

                u12 = false;
                local v27 = u5:FindFirstAncestorOfClass("ScrollingFrame");

                if v27 then
                    v27.ScrollingEnabled = true;
                end;

                Sounds:Play("switch");

                if u6.Value == script_Parent.getValue(u4) then
                    return;
                end;

                script_Parent.send(u4, u6.Value);
            end);
        end;

        SliderFrame.InputBegan:Connect(startDrag);
        SliderButton.InputBegan:Connect(startDrag);
        UserInputService.InputChanged:Connect(function(p28: userdata) -- Line: 143
            -- upvalues: u12 (ref), preview (copy), SliderFrame (copy), SliderButton (copy), u7 (copy), u8 (copy)
            if not u12 then
                return;
            end;

            if p28.UserInputType ~= Enum.UserInputType.MouseMovement and p28.UserInputType ~= Enum.UserInputType.Touch then
                return;
            end;

            local X = p28.Position.X;
            local math_max_ret = math.max(1, SliderFrame.AbsoluteSize.X - SliderButton.AbsoluteSize.X);
            preview(u7 + (u8 - u7) * math.clamp((X - SliderFrame.AbsolutePosition.X - SliderButton.AbsoluteSize.X / 2) / math_max_ret, 0, 1));
        end);
        UserInputService.InputEnded:Connect(function(p29: userdata) -- Line: 149
            -- upvalues: u12 (ref), u5 (copy), Sounds (ref), u6 (copy), script_Parent (ref), u4 (copy)
            if not u12 then
                return;
            end;

            if p29.UserInputType ~= Enum.UserInputType.MouseButton1 and (p29.UserInputType ~= Enum.UserInputType.Touch and p29.KeyCode ~= Enum.KeyCode.ButtonA) then
                return;
            end;

            if not u12 then
                return;
            end;

            u12 = false;
            local v30 = u5:FindFirstAncestorOfClass("ScrollingFrame");

            if v30 then
                v30.ScrollingEnabled = true;
            end;

            Sounds:Play("switch");

            if u6.Value == script_Parent.getValue(u4) then
                return;
            end;

            script_Parent.send(u4, u6.Value);
        end);
        SliderButton.Selectable = true;
        SliderButton.NextSelectionLeft = SliderButton;
        SliderButton.NextSelectionRight = SliderButton;
        UserInputService.InputBegan:Connect(function(p31: userdata) -- Line: 162
            -- upvalues: GuiService (ref), SliderButton (copy), preview (copy), u6 (copy), u9 (copy), u8 (copy), u7 (copy), u13 (ref), script_Parent (ref), u4 (copy)
            if GuiService.SelectedObject ~= SliderButton then
                return;
            end;

            local v32 = p31.KeyCode == Enum.KeyCode.DPadLeft and -1 or (p31.KeyCode == Enum.KeyCode.DPadRight and 1 or 0);

            if v32 == 0 then
                return;
            end;

            local v33;

            if u9 > 0 then
                v33 = u9;
            else
                v33 = (u8 - u7) / 20;
            end;

            preview(u6.Value + v32 * v33);
            u13 = u13 + 1;
            local u34 = u13;
            task.delay(0.4, function() -- Line: 178
                -- upvalues: u34 (copy), u13 (ref), u6 (ref), script_Parent (ref), u4 (ref)
                if u34 == u13 then
                    if u6.Value == script_Parent.getValue(u4) then
                        return;
                    end;

                    script_Parent.send(u4, u6.Value);
                end;
            end);
        end);
        TextBox.Focused:Connect(function() -- Line: 185
            -- upvalues: Sounds (ref), TextBox (copy), u6 (copy)
            Sounds:Play("click");
            TextBox.Text = string.format("%g", u6.Value);
        end);
        TextBox.FocusLost:Connect(function() -- Line: 190
            -- upvalues: TextBox (copy), preview (copy), u6 (copy), script_Parent (ref), u4 (copy), Sounds (ref), paint (copy)
            local string_gsub_ret = string.gsub(TextBox.Text, "[^%d%.%-]", "");
            local v35 = tonumber(string_gsub_ret);

            if v35 then
                preview(v35);

                if u6.Value ~= script_Parent.getValue(u4) then
                    script_Parent.send(u4, u6.Value);
                end;
            else
                Sounds:Play("error");
            end;

            paint(u6.Value);
        end);

        function u6.OnUpdate() -- Line: 203
            -- upvalues: u12 (ref), paint (copy), u6 (copy)
            if u12 then
                return;
            end;

            paint(u6.Value);
        end;

        return u6;
    end
};