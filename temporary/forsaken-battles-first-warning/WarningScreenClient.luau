

if not game:GetService("RunService"):IsClient() then return {} end
local Players = game:GetService("Players");
local TweenService = game:GetService("TweenService");
local u1 = require(game.ReplicatedStorage.Modules.Sounds);
local u2 = require(game.ReplicatedStorage.Modules.DataHandler);
local remote = game.ReplicatedStorage:WaitForChild("FBSensitivityWarning")
local function request(...)
    local ok, result = pcall(remote.InvokeServer, remote, ...)
    if not ok then warn("[Warning screen] Could not save selection: " .. tostring(result)) end
    return ok and result == true
end
local LocalPlayer = Players.LocalPlayer;

return {
    CreateRoot = function(p4)

        local data = u2:Get()
        local misc = data:WaitForChild("Misc")
        local acknowledged = misc:WaitForChild("HasDoneWarning")
        if acknowledged.Value == true then return end
        local v5 = script.PhotosensitivityWarning:Clone();
        local v6 = {};

        for _, descendant in v5.Holder:GetDescendants() do
            if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
                descendant:SetAttribute("Transparency", descendant.TextTransparency);
                descendant:SetAttribute("BackgroundTransparency", descendant.BackgroundTransparency);
                descendant.TextTransparency = 1;
                descendant.BackgroundTransparency = 1;
                table.insert(v6, descendant);
            elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
                descendant:SetAttribute("Transparency", descendant.ImageTransparency);
                descendant:SetAttribute("BackgroundTransparency", descendant.BackgroundTransparency);
                descendant.ImageTransparency = 1;
                descendant.BackgroundTransparency = 1;
                table.insert(v6, descendant);
            end;
        end;

        v5.Holder.WarningImage.Position = UDim2.fromScale(0.5, 0.25);
        local u7 = u2:Get();

        for _, child in v5.Holder.Options:GetChildren() do
            if child:IsA("Frame") then
                local u8 = u7.Settings.Accessibility:FindFirstChild(child.Name);
                local v9;

                if u8 then
                    v9 = u8.Value;
                else
                    v9 = u8;
                end;

                if v9 == nil then
                    warn((`Invalid checkbox setting key: {child.Name}.`));
                    child.Visible = false;
                else
                    child.CheckboxButton.Checked.Visible = v9;
                    local u10 = false;
                    child.CheckboxButton.Activated:Connect(function()

                        if u10 then
                            return;
                        end;

                        u10 = true;
                        task.delay(0.25, function()

                            u10 = false;
                        end);
                        local selected = not child.CheckboxButton.Checked.Visible
                        if request("Setting", u8.Name, selected) then
                            child.CheckboxButton.Checked.Visible = selected
                            u1:Play("rbxassetid://76998209669370");
                        end
                    end);
                end;
            end;
        end;

        v5.Background.BackgroundTransparency = 1;
        v5.Parent = LocalPlayer.PlayerGui;
        local v11 = TweenService:Create(v5.Background, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            BackgroundTransparency = 0.15
        });
        v11:Play();
        v11.Completed:Wait();
        TweenService:Create(v5.Holder.WarningImage, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
            ImageTransparency = 0,
            Position = UDim2.fromScale(0.5, 0.184)
        }):Play();
        u1:Play("rbxassetid://116919106028774", {
            Volume = 1
        });
        task.wait(0.85);

        for _, v in v6 do
            local v12 = (v:IsA("TextLabel") or v:IsA("TextButton")) and "TextTransparency" or "ImageTransparency";
            TweenService:Create(v, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                [v12] = v:GetAttribute("Transparency"),
                BackgroundTransparency = v:GetAttribute("BackgroundTransparency")
            }):Play();
        end;

        local Text = v5.Holder.Continue:FindFirstChild("Text");
        v5.Holder.Continue.Active = false
        v5.Holder.Continue.Selectable = false
        local v13 = 0;

        while true do
            v13 = v13 + task.wait(0.05);
            local v14 = `Continue ({math.ceil(5 - v13)})`;

            if Text.Text ~= v14 then
                Text.Text = v14;
            end;

            if v13 >= 5 then
                Text.Text = "Continue";
                v5.Holder.Continue.Active = true
                v5.Holder.Continue.Selectable = true
                if game:GetService("UserInputService").GamepadEnabled then game:GetService("GuiService").SelectedObject = v5.Holder.Continue end
                local u15 = false;
                v5.Holder.Continue.Activated:Connect(function()

                    if u15 then
                        return;
                    end;

                    if not request("Acknowledge") then return end
                    u15 = true;
                    u1:Play("rbxassetid://136544434036028");
                end);

                while u15 == false do
                    task.wait(0.05);
                end;

                for _, v in v6 do
                    local v16 = (v:IsA("TextLabel") or v:IsA("TextButton")) and "TextTransparency" or "ImageTransparency";
                    TweenService:Create(v, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                        [v16] = 1,
                        BackgroundTransparency = 1
                    }):Play();
                end;

                local v17 = TweenService:Create(v5.Background, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                    BackgroundTransparency = 1
                });
                v17:Play();
                v17.Completed:Wait();
                local selected = game:GetService("GuiService").SelectedObject
                if selected and selected:IsDescendantOf(v5) then game:GetService("GuiService").SelectedObject = nil end
                v5:Destroy();

                return;
            end;
        end;
    end
};
