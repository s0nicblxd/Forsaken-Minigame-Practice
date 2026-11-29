-- Decompiled with Potassium's decompiler.

local script_Parent = require(script.Parent);
local Sounds = require(game.ReplicatedStorage.Modules.Sounds);
local Color3_fromRGB_ret = Color3.fromRGB(242, 196, 48);
local Color3_new_ret = Color3.new(0, 0, 0);
local Color3_fromRGB_ret2 = Color3.fromRGB(199, 159, 40);
local Color3_fromRGB_ret3 = Color3.fromRGB(48, 48, 48);

return {
    CreateSettingUI = function(u1: userdata) -- Line: 27, Name: CreateSettingUI
        -- upvalues: script_Parent (copy), Sounds (copy), Color3_fromRGB_ret (copy), Color3_new_ret (copy), Color3_fromRGB_ret2 (copy), Color3_fromRGB_ret3 (copy)
        local v2 = script.Row:Clone();
        local HolderFrame = v2.HolderFrame;
        local ToggleButton = HolderFrame.ControlsFrame.ToggleButton;
        local u3 = script_Parent.newSetting(u1, v2, {
            Holder = HolderFrame,
            Header = HolderFrame.HeaderLabel,
            Description = HolderFrame.DescriptionLabel,
            Changed = HolderFrame.ChangedFrame,
            Reset = HolderFrame.ControlsFrame.ResetButton
        });
        local u4 = false;
        ToggleButton.MouseButton1Click:Connect(function() -- Line: 41
            -- upvalues: u4 (ref), Sounds (ref), script_Parent (ref), u1 (copy)
            if u4 then
                return;
            end;

            u4 = true;
            task.delay(0.25, function() -- Line: 44
                -- upvalues: u4 (ref)
                u4 = false;
            end);
            Sounds:Play("switch");
            script_Parent.send(u1, not script_Parent.getValue(u1));
        end);
        script_Parent.hoverSounds(ToggleButton);

        function u3.OnUpdate() -- Line: 54
            -- upvalues: u3 (copy), ToggleButton (copy), Color3_fromRGB_ret (ref), Color3_new_ret (ref), Color3_fromRGB_ret2 (ref), Color3_fromRGB_ret3 (ref)
            local v5 = u3.Value == true;
            ToggleButton.EnabledIcon.Visible = v5;
            local v6;

            if v5 then
                v6 = Color3_fromRGB_ret;
            else
                v6 = Color3_new_ret;
            end;

            ToggleButton.BackgroundColor3 = v6;
            ToggleButton.BackgroundTransparency = v5 and 0 or 0.4;
            ToggleButton.Outline.Image = v5 and "rbxassetid://87819619457274" or "rbxassetid://120267660258813";
            local v7;

            if v5 then
                v7 = Color3_fromRGB_ret2;
            else
                v7 = Color3_fromRGB_ret3;
            end;

            ToggleButton.Texture.ImageColor3 = v7;
        end;

        return u3;
    end
};