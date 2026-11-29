-- Decompiled with Potassium's decompiler.

local script_Parent = require(script.Parent);
local Sounds = require(game.ReplicatedStorage.Modules.Sounds);

return {
    CreateSettingUI = function(u1: userdata) -- Line: 22, Name: CreateSettingUI
        -- upvalues: script_Parent (copy), Sounds (copy)
        local v2 = script.Row:Clone();
        local HolderFrame = v2.HolderFrame;
        local TextBox = HolderFrame.ControlsFrame.InputFrame.TextBox;
        local u3 = script_Parent.newSetting(u1, v2, {
            Holder = HolderFrame,
            Header = HolderFrame.HeaderLabel,
            Description = HolderFrame.DescriptionLabel,
            Changed = HolderFrame.ChangedFrame,
            Reset = HolderFrame.ControlsFrame.ResetButton
        });
        TextBox.Focused:Connect(function() -- Line: 35
            -- upvalues: Sounds (ref)
            Sounds:Play("click");
        end);
        TextBox.FocusLost:Connect(function() -- Line: 39
            -- upvalues: Sounds (ref), TextBox (copy), script_Parent (ref), u1 (copy)
            Sounds:Play("click");

            if TextBox.Text ~= script_Parent.getValue(u1) then
                script_Parent.send(u1, TextBox.Text);
            end;
        end);
        local PlayButton = HolderFrame.ControlsFrame.PlayButton;
        PlayButton.Visible = u1:GetAttribute("PreviewSound") == true;
        local u4 = nil;

        local function stopPreview() -- Line: 51
            -- upvalues: u4 (ref), PlayButton (copy)
            if u4 then
                u4:Destroy();
                u4 = nil;
            end;

            PlayButton.PlayIcon.Image = "rbxassetid://108517586396334";
        end;

        PlayButton.MouseButton1Click:Connect(function() -- Line: 59
            -- upvalues: u4 (ref), PlayButton (copy), TextBox (copy), Sounds (ref)
            if u4 then
                if u4 then
                    u4:Destroy();
                    u4 = nil;
                end;

                PlayButton.PlayIcon.Image = "rbxassetid://108517586396334";

                return;
            end;

            local string_match_ret = string.match(TextBox.Text, "%d+");

            if not string_match_ret then
                Sounds:Play("error");

                return;
            end;

            local u5 = Sounds:Play((`rbxassetid://{string_match_ret}`));

            if not u5 then
                return;
            end;

            u4 = u5;
            PlayButton.PlayIcon.Image = "rbxassetid://117716788598597";

            local function finished() -- Line: 77
                -- upvalues: u4 (ref), u5 (copy), PlayButton (ref)
                if u4 == u5 then
                    if u4 then
                        u4:Destroy();
                        u4 = nil;
                    end;

                    PlayButton.PlayIcon.Image = "rbxassetid://108517586396334";
                end;
            end;

            u5.Ended:Connect(finished);
            u5.Destroying:Connect(finished);
        end);
        script_Parent.hoverSounds(PlayButton);

        function u3.OnUpdate() -- Line: 86
            -- upvalues: TextBox (copy), u3 (copy)
            if TextBox:IsFocused() then
                return;
            end;

            TextBox.Text = tostring(u3.Value or "");
        end;

        return u3;
    end
};