-- Decompiled with Potassium's decompiler.

return {
    AudioConnection = nil,

    Updated = function(p1, p2) -- Line: 5, Name: Updated
        local LocalPlayer = game.Players.LocalPlayer;

        if not p2 then
            if p1.AudioUI then
                p1.AudioUI:Destroy();
                p1.AudioUI = nil;
            end;

            if p1.AudioConnections then
                for _, v in pairs(p1.AudioConnections) do
                    v:Disconnect();
                end;

                p1.AudioConnections = nil;
            end;

            return;
        end;

        local ScreenGui = Instance.new("ScreenGui");
        ScreenGui.Name = "IndicatorGui";
        ScreenGui.IgnoreGuiInset = true;
        ScreenGui.ResetOnSpawn = false;
        ScreenGui.DisplayOrder = 499;
        ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui");
        p1.AudioUI = ScreenGui;
        local u3 = {};
        local u4 = {};
        p1.AudioConnections = { workspace.DescendantAdded:Connect(function(p5) -- Line: 25
                -- upvalues: u4 (copy), LocalPlayer (copy), ScreenGui (copy), u3 (copy)
                local Parent = p5.Parent;

                if not (not p5:IsA("Sound") or u4[p5] or (p5:IsDescendantOf(LocalPlayer.Character or game.Players) or not (Parent and Parent:IsA("BasePart")))) then
                    u4[p5] = true;
                    local Attachment = Instance.new("Attachment");
                    Attachment.Name = "Indicator";
                    Attachment.Parent = Parent;
                    local v6 = script.Indicator:Clone();
                    v6.Parent = ScreenGui;
                    table.insert(u3, { Parent, v6, p5 });
                    game.TweenService:Create(v6, TweenInfo.new(0.2), {
                        BackgroundTransparency = 0
                    }):Play();
                    game.TweenService:Create(v6.IconImage, TweenInfo.new(0.2), {
                        ImageTransparency = 0
                    }):Play();
                    game.TweenService:Create(v6.ArrowFrame.ArrowImage, TweenInfo.new(0.2), {
                        ImageTransparency = 0
                    }):Play();
                end;
            end), game["Run Service"].RenderStepped:Connect(function(p7) -- Line: 50
                -- upvalues: u3 (copy), u4 (copy)
                local workspace_CurrentCamera = workspace.CurrentCamera;
                local X = workspace_CurrentCamera.ViewportSize.X;
                local Y = workspace_CurrentCamera.ViewportSize.Y;

                if not u3[1] then
                    return;
                end;

                local X2 = u3[1][2].AbsoluteSize.X;
                local v8 = X - X2 * 2;
                local v9 = Y - X2 * 2;
                local CFrame = workspace_CurrentCamera.CFrame;
                local math_sqrt_ret = math.sqrt((v8 / 2) ^ 2 + (v9 / 2) ^ 2);
                local LookVector = workspace_CurrentCamera.CFrame.LookVector;
                local _ = Vector2.new(LookVector.X, LookVector.Z).Unit;

                for i = #u3, 1, -1 do
                    local v10 = u3[i];
                    local v11;

                    if v10 then
                        if v10[3].Parent and v10[1].Parent then
                            local v12 = v10[2];

                            if v10[1] and (v10[1].Position - CFrame.Position).Magnitude > v10[3].RollOffMaxDistance then
                                if not v12:GetAttribute("Hidden") then
                                    v12:SetAttribute("Hidden", true);
                                    game.TweenService:Create(v12, TweenInfo.new(0.2), {
                                        BackgroundTransparency = 1
                                    }):Play();
                                    game.TweenService:Create(v12.IconImage, TweenInfo.new(0.2), {
                                        ImageTransparency = 1
                                    }):Play();
                                    game.TweenService:Create(v12.ArrowFrame.ArrowImage, TweenInfo.new(0.2), {
                                        ImageTransparency = 1
                                    }):Play();
                                end;
                            elseif v12:GetAttribute("Hidden") then
                                v12:SetAttribute("Hidden", nil);
                                game.TweenService:Create(v12, TweenInfo.new(0.2), {
                                    BackgroundTransparency = 0
                                }):Play();
                                game.TweenService:Create(v12.IconImage, TweenInfo.new(0.2), {
                                    ImageTransparency = 0
                                }):Play();
                                game.TweenService:Create(v12.ArrowFrame.ArrowImage, TweenInfo.new(0.2), {
                                    ImageTransparency = 0
                                }):Play();
                            end;

                            local Position = v10[1].Position;
                            local v13, v14 = workspace_CurrentCamera:WorldToViewportPoint(Position);
                            local math_clamp_ret = math.clamp(v13.X, X2, X - X2);
                            local math_clamp_ret2 = math.clamp(v13.Y, X2, Y - X2);

                            if math_clamp_ret == v13.X and (math_clamp_ret2 == v13.Y and v14) then
                                v12.ArrowFrame.Visible = false;
                            else
                                v12.ArrowFrame.Visible = true;
                                local v15 = CFrame:VectorToObjectSpace(Position - CFrame.Position);
                                local Unit = Vector2.new(v15.X, v15.Y).Unit;
                                local math_atan2_ret = math.atan2(Unit.X, Unit.Y);
                                local v16;

                                if math.abs((Unit * math_sqrt_ret).Y) > v9 / 2 then
                                    v16 = Unit * math.abs(v9 / 2 / Unit.Y);
                                else
                                    v16 = Unit * math.abs(v8 / 2 / Unit.X);
                                end;

                                math_clamp_ret = X / 2 + v16.X;
                                math_clamp_ret2 = Y / 2 - v16.Y;
                                v12.ArrowFrame.Rotation = math.deg(math_atan2_ret);
                            end;

                            v12.Position = UDim2.fromOffset(math_clamp_ret, math_clamp_ret2);
                            v11 = i;
                        else
                            if v10[2] then
                                game.TweenService:Create(v10[2], TweenInfo.new(0.04), {
                                    BackgroundTransparency = 1
                                }):Play();
                                game.TweenService:Create(v10[2].IconImage, TweenInfo.new(0.04), {
                                    ImageTransparency = 1
                                }):Play();
                                game.TweenService:Create(v10[2].ArrowFrame.ArrowImage, TweenInfo.new(0.04), {
                                    ImageTransparency = 1
                                }):Play();
                                game.Debris:AddItem(v10[2], 0.04);
                            end;

                            u4[v10[3]] = nil;
                            table.remove(u3, i);
                            v11 = i;
                        end;
                    else
                        v11 = i;
                    end;
                end;
            end) };
    end
};