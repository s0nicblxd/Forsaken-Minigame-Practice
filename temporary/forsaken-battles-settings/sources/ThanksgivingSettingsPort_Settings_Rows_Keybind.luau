-- Decompiled with Potassium's decompiler.

local UserInputService = game:GetService("UserInputService");
local script_Parent = require(script.Parent);
local Sounds = require(game.ReplicatedStorage.Modules.Sounds);
local Device = require(game.ReplicatedStorage.Modules.CombatMenuCompat.Device);
local u1 = {
    None = true,
    Unknown = true,
    MouseMovement = true,
    Focus = true,
    Accelerometer = true,
    TextInput = true
};

return {
    CreateSettingUI = function(u2: userdata) -- Line: 35, Name: CreateSettingUI
        -- upvalues: script_Parent (copy), u1 (copy), Device (copy), Sounds (copy), UserInputService (copy)
        local v3 = script.Row:Clone();
        local HolderFrame = v3.HolderFrame;
        local KeybindButton = HolderFrame.ControlsFrame.KeybindButton;
        local Label = KeybindButton.Label;
        local u4 = script_Parent.newSetting(u2, v3, {
            Holder = HolderFrame,
            Header = HolderFrame.HeaderLabel,
            Description = HolderFrame.DescriptionLabel,
            Changed = HolderFrame.ChangedFrame,
            Reset = HolderFrame.ControlsFrame.ResetButton
        });
        u4.IsKeybind = true;
        local u5 = nil;

        local function readBind(p6: userdata) -- Line: 53
            -- upvalues: u1 (ref), u2 (copy), Device (ref), script_Parent (ref)
            local v7;

            if p6.KeyCode == Enum.KeyCode.Unknown then
                v7 = p6.UserInputType.Name;
            else
                v7 = p6.KeyCode.Name;
            end;

            if u1[v7] then
                return nil;
            end;

            if p6.KeyCode == Enum.KeyCode.Unknown and u2:GetAttribute("KeycodeOnly") then
                return nil;
            end;

            if not Device:IsKeybindAllowed(u2.Name, v7) then
                return nil;
            end;

            for i, v in script_Parent.registry do
                local sameContext = (u2.Name:find("^Spectate") ~= nil) == (i:find("^Spectate") ~= nil); if sameContext and v.IsKeybind and (v.Value == v7 and i ~= u2.Name) then
                    return nil;
                end;
            end;

            return v7;
        end;

        local function u8() -- Line: 69
            -- upvalues: script_Parent (ref), u8 (ref), u5 (ref), Label (copy), u4 (copy)
            script_Parent.dropPopup(u8);

            if u5 then
                u5:Disconnect();
                u5 = nil;
            end;

            Label.Text = tostring(u4.Value);
        end;

        KeybindButton.MouseButton1Click:Connect(function() -- Line: 80
            -- upvalues: Sounds (ref), u5 (ref), u8 (ref), script_Parent (ref), Label (copy), Device (ref), UserInputService (ref), readBind (copy), u2 (copy)
            Sounds:Play("click");

            if u5 then
                u8();

                return;
            end;

            script_Parent.claimPopup(u8, nil, true);
            Label.Text = Device:GetPlayerDevice() == "Console" and "Press a button" or "Press a key";
            u5 = UserInputService.InputBegan:Connect(function(p9: userdata) -- Line: 90
                -- upvalues: readBind (ref), Sounds (ref), script_Parent (ref), u2 (ref), u8 (ref), Label (ref)
                local v10 = readBind(p9);

                if not v10 then
                    if p9.UserInputType ~= Enum.UserInputType.MouseMovement then
                        Sounds:Play("error");
                    end;

                    return;
                end;

                Sounds:Play("switch");
                script_Parent.send(u2, v10);
                u8();
                Label.Text = v10;
            end);
        end);
        script_Parent.hoverSounds(KeybindButton);

        function u4.OnUpdate() -- Line: 109
            -- upvalues: u5 (ref), Label (copy), u4 (copy)
            if u5 then
                return;
            end;

            Label.Text = tostring(u4.Value);
        end;

        return u4;
    end
};