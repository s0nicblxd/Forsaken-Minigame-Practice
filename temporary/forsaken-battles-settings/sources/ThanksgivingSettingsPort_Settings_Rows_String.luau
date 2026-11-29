-- Decompiled with Potassium's decompiler.

local script_Parent = require(script.Parent);
local Sounds = require(game.ReplicatedStorage.Modules.Sounds);
local Color3_new_ret = Color3.new(1, 1, 1);
local Color3_new_ret2 = Color3.new(0, 0, 0);

return {
    CreateSettingUI = function(u1: userdata) -- Line: 27, Name: CreateSettingUI
        -- upvalues: script_Parent (copy), Color3_new_ret (copy), Color3_new_ret2 (copy), Sounds (copy)
        local u2 = script.Row:Clone();
        local HolderFrame = u2.HolderFrame;
        local DropdownHolderFrame = HolderFrame.ControlsFrame.DropdownHolderFrame;
        local DropdownButton = DropdownHolderFrame.DropdownButton;
        local DropdownFrame = DropdownHolderFrame.DropdownFrame;
        local ScrollingFrame = DropdownFrame.ScrollingFrame;
        local u3 = script_Parent.newSetting(u1, u2, {
            Holder = HolderFrame,
            Header = HolderFrame.HeaderLabel,
            Description = HolderFrame.DescriptionLabel,
            Changed = HolderFrame.ChangedFrame,
            Reset = HolderFrame.ControlsFrame.ResetButton
        });
        local u4 = {};
        local u5 = 0;
        local u6 = nil;

        local function paintOptions() -- Line: 47
            -- upvalues: u4 (copy), u3 (copy), Color3_new_ret (ref), Color3_new_ret2 (ref)
            for i, v in u4 do
                local v7 = i == u3.Value;
                local v8;

                if v7 then
                    v8 = Color3_new_ret;
                else
                    v8 = Color3_new_ret2;
                end;

                v.HolderFrame.BackgroundColor3 = v8;
                v.HolderFrame.BackgroundTransparency = v7 and 0 or 1;
                local v9;

                if v7 then
                    v9 = Color3_new_ret2;
                else
                    v9 = Color3_new_ret;
                end;

                v.HolderFrame.Label.TextColor3 = v9;
                v.HolderFrame.Label.UIStroke.Enabled = v7;
            end;
        end;

        local function holdHeight(p10: boolean) -- Line: 58
            -- upvalues: u2 (copy), HolderFrame (copy), script_Parent (ref)
            for _, v in { u2, HolderFrame } do
                if p10 then
                    local UDim2_new = UDim2.new;
                    local v11 = v.AbsoluteSize.Y / script_Parent.uiScale(v) + 0.5;
                    v.Size = UDim2_new(1, 0, 0, (math.floor(v11)));
                    v.AutomaticSize = Enum.AutomaticSize.None;
                else
                    v.AutomaticSize = Enum.AutomaticSize.Y;
                end;
            end;
        end;

        local function open() -- Line: 70
            -- upvalues: u5 (ref), script_Parent (ref), DropdownButton (copy), DropdownHolderFrame (copy), u4 (copy), ScrollingFrame (copy), DropdownFrame (copy), u2 (copy), paintOptions (copy), holdHeight (copy), u6 (ref)
            if u5 == 0 then
                return;
            end;

            local v12 = script_Parent.uiScale(DropdownButton);
            local math_floor_ret = math.floor(DropdownHolderFrame.AbsoluteSize.Y / v12);

            for _, v in u4 do
                v.Size = UDim2.new(1, 0, 0, math_floor_ret);
            end;

            local math_min_ret = math.min(u5, 3);
            local Padding = ScrollingFrame.UIListLayout.Padding;
            local v13 = math.ceil((math_min_ret * math_floor_ret + (math_min_ret - 1) * Padding.Offset) / (1 - (math_min_ret - 1) * Padding.Scale) / ScrollingFrame.Size.Y.Scale) + 3;
            DropdownFrame.Size = UDim2.new(1, 0, 0, v13);
            local v14 = u2:FindFirstAncestorOfClass("ScrollingFrame");
            local v15 = (not v14 and (1 / 0) or v14.AbsolutePosition.Y + v14.AbsoluteSize.Y - DropdownButton.AbsolutePosition.Y - DropdownButton.AbsoluteSize.Y) < (v13 + math_floor_ret * 0.107) * v12;
            DropdownFrame.AnchorPoint = Vector2.new(0, v15 and 1 or 0);
            DropdownFrame.Position = UDim2.new(0, 0, v15 and -0.107 or 1.107, 0);
            script_Parent.raise(u2);
            paintOptions();
            holdHeight(true);
            DropdownFrame.Visible = true;
            DropdownButton.DropdownIcon.Image = "rbxassetid://126212747425650";
            script_Parent.claimPopup(u6, { DropdownButton, DropdownFrame });
        end;

        u6 = function() -- Line: 100
            -- upvalues: script_Parent (ref), u6 (ref), DropdownFrame (copy), u2 (copy), HolderFrame (copy), DropdownButton (copy)
            script_Parent.dropPopup(u6);
            DropdownFrame.Visible = false;

            for _, v in { u2, HolderFrame } do
                v.AutomaticSize = Enum.AutomaticSize.Y;
            end;

            DropdownButton.DropdownIcon.Image = "rbxassetid://140024717669066";
        end;

        local string_split = string.split;
        local v16 = u1:GetAttribute("Options") or "";

        for i, v in string_split(tostring(v16), "|") do
            if v ~= "" and not u4[v] then
                local v17 = script.Option:Clone();
                v17.Name = v;
                v17.LayoutOrder = i;
                v17.HolderFrame.Label.Text = v;
                v17.Parent = ScrollingFrame;
                u4[v] = v17;
                u5 = u5 + 1;
                v17.MouseButton1Click:Connect(function() -- Line: 120
                    -- upvalues: u6 (ref), Sounds (ref), v (copy), script_Parent (ref), u1 (copy)
                    u6();
                    Sounds:Play("switch");

                    if v ~= script_Parent.getValue(u1) then
                        script_Parent.send(u1, v);
                    end;
                end);
                script_Parent.hoverSounds(v17);
            end;
        end;

        script_Parent.fitCanvas(ScrollingFrame, 0);
        DropdownButton.MouseButton1Click:Connect(function() -- Line: 133
            -- upvalues: Sounds (ref), DropdownFrame (copy), u6 (ref), open (copy)
            Sounds:Play("click");

            if DropdownFrame.Visible then
                u6();

                return;
            end;

            open();
        end);
        script_Parent.hoverSounds(DropdownButton);

        function u3.OnUpdate() -- Line: 145
            -- upvalues: DropdownButton (copy), u3 (copy), paintOptions (copy)
            DropdownButton.Label.Text = tostring(u3.Value);
            paintOptions();
        end;

        return u3;
    end
};