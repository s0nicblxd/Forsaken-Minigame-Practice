-- Decompiled with Potassium's decompiler.

local RunService = game:GetService("RunService");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local CollectionService = game:GetService("CollectionService");
local TweenService = game:GetService("TweenService");
local DataHandler = require(ReplicatedStorage.Modules.DataHandler);
local trove = require(ReplicatedStorage.Modules.Misc.Trove);
local Spring = require(ReplicatedStorage.Modules.Misc.Spring);
require(ReplicatedStorage.Modules.Misc.Thread);
require(ReplicatedStorage.Modules.Statuses);
local Color3_fromRGB_ret = Color3.fromRGB(140, 210, 255);
local Color3_fromRGB_ret2 = Color3.fromRGB(255, 160, 60);
local Color3_fromRGB_ret3 = Color3.fromRGB(255, 70, 70);
local GhostTag = "Ghost";
local u1 = {};
local u2 = 0;

function u1.Show(p3) -- Line: 32
    -- upvalues: u1 (copy)
    if u1.UI and u1.UI.Parent then
        u1.UI.Visible = true;
    end;
end;

local u4 = {
    Side = {
        FillDirectionMaxCells = 1,
        NamesVisible = true,
        CellPadding = UDim2.new(0, 0, 0.15, 0),
        CellSize = UDim2.new(0.1, 0, 0.49, 0)
    },
    Stacked = {
        FillDirectionMaxCells = 2,
        NamesVisible = true,
        CellPadding = UDim2.new(0.375, 0, 0.15, 0),
        CellSize = UDim2.new(0.125, 0, 0.54, 0)
    },
    Icons = {
        FillDirectionMaxCells = 4,
        NamesVisible = false,
        CellPadding = UDim2.new(0.01, 0, 0.25, 0),
        CellSize = UDim2.new(0.2, 0, 1, 0)
    }
};

function u1.Start(p5) -- Line: 62
    -- upvalues: DataHandler (copy), u1 (copy), trove (copy), Spring (copy), RunService (copy), Color3_fromRGB_ret2 (copy), Color3_fromRGB_ret (copy), Color3_fromRGB_ret3 (copy), u2 (ref), TweenService (copy), GhostTag (copy), u4 (copy), CollectionService (copy)
    local LocalPlayer = game.Players.LocalPlayer;
    LocalPlayer:GetMouse();
    local Character = LocalPlayer.Character;
    local Humanoid = Character:WaitForChild("Humanoid");
    local TemporaryUI = LocalPlayer.PlayerGui:WaitForChild("TemporaryUI");
    local u6 = DataHandler:ReadPath("Settings");
    local TweenService2 = game:GetService("TweenService");
    local Sprinting = require(game.ReplicatedStorage.Systems.Character.Game.Sprinting);
    local Util = require(game.ReplicatedStorage.Modules.Util);
    local u7 = script.PlayerInfo:Clone();
    local PlayerIcon = u7.PlayerIcon;
    u7.Visible = false;
    u7.Parent = TemporaryUI;
    u1.UI = u7;
    local u8 = trove.new();
    u1._trove = u8;
    local u9 = script.CenterStaminaCounter:Clone();
    u9.Visible = false;
    u9.ZIndex = 9999;
    u9.Parent = TemporaryUI;
    local u10 = script.Drain:Clone();
    u10.Visible = false;
    u10.ZIndex = 9999;
    u10.Parent = TemporaryUI;
    local u11 = script.CenterHealthCounter:Clone();
    u11.Visible = false;
    u11.ZIndex = 9999;
    u11.Size = UDim2.fromScale(0.025, 0.025);
    u11.Parent = TemporaryUI;
    u8:Add(u11);
    local u12 = Spring.new(0.025, 0.05);
    local u13 = nil;
    local CenterHealthCounter = u6.Customization:FindFirstChild("CenterHealthCounter");
    local HealthCenterSize = u6.Customization:FindFirstChild("HealthCenterSize");
    u8:Connect(RunService.RenderStepped, function(p14: number) -- Line: 108
        -- upvalues: CenterHealthCounter (copy), u7 (copy), Humanoid (copy), u11 (copy), u13 (ref), u12 (copy), Color3_fromRGB_ret2 (ref), Color3_fromRGB_ret (ref), Color3_fromRGB_ret3 (ref), HealthCenterSize (copy), Character (copy)
        local v15 = CenterHealthCounter;

        if v15 then
            if CenterHealthCounter.Value == true then
                v15 = u7.Visible and Humanoid.Parent ~= nil;
            else
                v15 = false;
            end;
        end;

        u11.Visible = v15 == true;

        if not v15 then
            u13 = nil;

            return;
        end;

        local v16 = Humanoid:GetAttribute("FakeDamage") or 0;
        local v17;

        if Humanoid.Health <= 0 then
            v17 = 0;
        else
            local v18 = Humanoid.Health - v16;
            local math_max_ret = math.max(Humanoid.MaxHealth, 1);
            v17 = math.clamp(v18, 1, math_max_ret);
        end;

        local math_round_ret = math.round(v17);
        local v19 = tostring(math_round_ret);

        if v19 ~= u13 then
            u13 = v19;
            u11.Text = v19;
            u12.Current = 0.03375;
            u12.Target = 0.025;
            local v20 = v17 / math.max(Humanoid.MaxHealth, 1);
            local math_clamp_ret = math.clamp(v20, 0, 1);
            local v21;

            if math_clamp_ret >= 0.5 then
                v21 = Color3_fromRGB_ret2:Lerp(Color3_fromRGB_ret, (math_clamp_ret - 0.5) * 2);
            else
                v21 = Color3_fromRGB_ret3:Lerp(Color3_fromRGB_ret2, math_clamp_ret * 2);
            end;

            u11.TextColor3 = v21;
        end;

        local v22 = tonumber(HealthCenterSize and HealthCenterSize.Value) or 100;
        local v23 = u12:Update(p14) * v22 / 100;
        u11.Size = UDim2.fromScale(v23, v23);
        u11.TextTransparency = Character:GetAttribute("Glitching") and 1 or 0;
    end);
    local u24 = trove.new();
    u2 = u2 + 1;
    local u25 = `SpringCenterStaminaCounter{u2}`;
    local u26 = Spring.new(0.025, 0.05);
    local u27 = false;
    local u28 = false;
    u8:Add(function() -- Line: 147, Name: __uninitializeCenterStaminaCounter
        -- upvalues: u27 (ref), u24 (copy), RunService (ref), u25 (copy)
        if not u27 then
            return;
        end;

        u27 = false;
        u24:Clean();
        RunService:UnbindFromRenderStep(u25);
    end);

    local function __initializeCenterStaminaCounter() -- Line: 159
        -- upvalues: u27 (ref), u6 (copy), u26 (copy), RunService (ref), u9 (copy), Character (copy), TweenService (ref), u24 (copy), u25 (copy), GhostTag (ref), u10 (copy), u28 (ref), u8 (copy), __initializeCenterStaminaCounter (copy)
        if u27 then
            return;
        end;

        u27 = true;
        local StaminaCenterSize = u6:FindFirstChild("StaminaCenterSize", true);

        local function __bindToRenderStepMove() -- Line: 169
            -- upvalues: StaminaCenterSize (copy), u26 (ref), RunService (ref), u9 (ref)
            local v29 = StaminaCenterSize and StaminaCenterSize.Value or 100;
            local v30 = u26:Update(RunService.Heartbeat:Wait()) * v29 / 100;
            u9.Size = UDim2.fromScale(v30, v30);
        end;

        local function __onGlitch() -- Line: 175
            -- upvalues: Character (ref), TweenService (ref), u9 (ref)
            if Character:GetAttribute("Glitching") then
                TweenService:Create(u9, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    TextTransparency = 1
                }):Play();

                return;
            end;

            TweenService:Create(u9, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                TextTransparency = 0
            }):Play();
        end;

        local function __initializeConnections() -- Line: 195
            -- upvalues: u24 (ref), Character (ref), __onGlitch (copy), RunService (ref), u25 (ref), __bindToRenderStepMove (copy)
            u24:Connect(Character:GetAttributeChangedSignal("Glitching"), __onGlitch);
            RunService:BindToRenderStep(u25, Enum.RenderPriority.Camera.Value, __bindToRenderStepMove);
        end;

        u9.Position = UDim2.fromScale(0.5, 0.525);
        u24:Connect(Character:GetAttributeChangedSignal("Glitching"), __onGlitch);
        RunService:BindToRenderStep(u25, Enum.RenderPriority.Camera.Value, __bindToRenderStepMove);
        local CenterStaminaCounter = u6.Customization:FindFirstChild("CenterStaminaCounter");

        if CenterStaminaCounter then
            local v31 = CenterStaminaCounter.Value or Character:HasTag(GhostTag);
            u9.Visible = v31;
            u10.Visible = v31;

            if not u28 then
                u28 = true;
                u8:Connect(CenterStaminaCounter:GetPropertyChangedSignal("Value"), function() -- Line: 213
                    -- upvalues: CenterStaminaCounter (copy), Character (ref), GhostTag (ref), u9 (ref), u10 (ref), __initializeCenterStaminaCounter (ref), u27 (ref), u24 (ref), RunService (ref), u25 (ref)
                    local v32 = CenterStaminaCounter.Value or Character:HasTag(GhostTag);
                    u9.Visible = v32;
                    u10.Visible = v32;

                    if v32 then
                        __initializeCenterStaminaCounter();

                        return;
                    end;

                    if not u27 then
                        return;
                    end;

                    u27 = false;
                    u24:Clean();
                    RunService:UnbindFromRenderStep(u25);
                end);
            end;
        end;
    end;

    task.spawn(function() -- Line: 228
        -- upvalues: LocalPlayer (copy), PlayerIcon (copy)
        PlayerIcon.Image = game.Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420);
    end);
    local Stamina = u7.Bars.Stamina;
    local Health = u7.Bars.Health;

    local function updateBar(p33, p34, p35, p36) -- Line: 239
        -- upvalues: TweenService2 (copy), Character (copy)
        if not p33.Parent then
            return;
        end;

        local math_clamp_ret = math.clamp(p34 / p35, 0, 1);
        local v37 = math_clamp_ret == 0 and 0 or 1 / math_clamp_ret;

        if p36 then
            p33.Bar.Clipping.Size = UDim2.fromScale(math_clamp_ret, 1);
            p33.Bar.Clipping.Top.Size = UDim2.fromScale(v37, 1);
        else
            TweenService2:Create(p33.Bar.Clipping, TweenInfo.new(1), {
                Size = UDim2.fromScale(math_clamp_ret, 1)
            }):Play();
            TweenService2:Create(p33.Bar.Clipping.Top, TweenInfo.new(1), {
                Size = UDim2.fromScale(v37, 1)
            }):Play();
        end;

        if not Character:GetAttribute("CustomHealthDisplay") or p33.Name ~= "Health" then
            p33.Amount.Text = `{math.round(p34)}/{math.round(p35)}`;
        end;
    end;

    local Icon = Stamina.Icon;
    local UIGradient = Icon.UIGradient;
    local Color = UIGradient.Color;
    local u38 = false;
    local Color3_fromRGB_ret4 = Color3.fromRGB(255, 67, 67);
    local Color3_fromRGB_ret5 = Color3.fromRGB(127, 107, 107);
    local Amount = Stamina.Amount;
    local TextColor3 = Amount.TextColor3;
    local staminaTop = Stamina.Bar.Clipping.Top;
    local originalStaminaColor = staminaTop.ImageColor3;
    local wasExhausted = false;
    u8:BindToRenderStep("FBExhaustedHUD", Enum.RenderPriority.Last.Value, function()
        local exhausted = (tonumber(Character:GetAttribute("ExhaustedLevel")) or 0) > 0;
        if exhausted then
            staminaTop.ImageColor3 = Color3.fromRGB(255, 70, 70);
            UIGradient.Color = ColorSequence.new(Color3.fromRGB(255, 70, 70));
            Amount.TextColor3 = Color3.fromRGB(255, 70, 70);
            u9.TextColor3 = Color3.fromRGB(255, 70, 70);
        elseif wasExhausted then
            staminaTop.ImageColor3 = originalStaminaColor;
            UIGradient.Color = Color;
            Amount.TextColor3 = TextColor3;
            u9.TextColor3 = Color3.fromHSV(Sprinting.Stamina / math.max(1, Sprinting.MaxStamina) / 3, 0.6, 1);
        end;
        wasExhausted = exhausted;
    end);

    local Health2 = Humanoid.Health;
    local Icon2 = Health.Icon;
    local u39 = game.TweenService:Create(Icon2, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = Icon2.Position,
        Size = Icon2.Size,
        Rotation = Icon2.Rotation
    });

    local function addDamageEffect() -- Line: 285
        -- upvalues: Humanoid (copy), Health2 (ref), Util (copy), Icon2 (copy), u39 (copy)
        local v40 = tonumber(Humanoid:GetAttribute("Overheal")) or 0;
        local v41 = v40 < 0 and 0 or v40;
        local v42 = Humanoid:GetAttribute("FakeDamage") or 0;
        local v43 = Humanoid.MaxHealth + v41;
        local math_clamp_ret = math.clamp(Humanoid.Health + v41 - v42, 0, v43);

        if math_clamp_ret < Health2 then
            local v44 = Health2 - math_clamp_ret;

            if v41 == 0 or v44 >= 0.2 then
                local math_clamp_ret2 = math.clamp(v44 / (v43 / 2), 0.1, 1);
                local math_clamp_ret3 = math.clamp(v44 / (v43 / 2), 0.1, 0.75);
                local math_clamp_ret4 = math.clamp(1 - math_clamp_ret2 / 2, 0, 1);
                Util:ApplyCameraShake(math_clamp_ret2, math_clamp_ret3);
                Icon2.Rotation = math.random(-25, 25) * math_clamp_ret2;
                Icon2.Size = UDim2.fromScale(Icon2.Size.X.Scale * math_clamp_ret4, Icon2.Size.Y.Scale * math_clamp_ret4);
                u39:Play();
            end;
        end;

        Health2 = math_clamp_ret;
    end;

    local function updateHealthBar() -- Line: 310
        -- upvalues: Humanoid (copy), updateBar (copy), Health (copy), addDamageEffect (copy)
        local v45 = Humanoid:GetAttribute("FakeDamage") or 0;
        updateBar(Health, Humanoid.Health <= 0 and 0 or math.clamp(Humanoid.Health - v45, 1, Humanoid.MaxHealth), Humanoid.MaxHealth);
        addDamageEffect();
    end;

    local u46 = nil;

    local function updateStaminaBar() -- Line: 319
        -- upvalues: Sprinting (copy), Stamina (copy), Character (copy), u9 (copy), u46 (ref), Util (copy), u26 (copy), u38 (ref), UIGradient (copy), Color3_fromRGB_ret5 (copy), Icon (copy), Amount (copy), TextColor3 (copy), RunService (ref), Color3_fromRGB_ret4 (copy), Color (copy)
        local Stamina2 = Sprinting.Stamina;
        local v47;

        if Stamina2 <= 0 then
            v47 = Sprinting.MinStamina;
        else
            v47 = math.clamp(Stamina2, Sprinting.MinStamina + 1, Sprinting.MaxStamina);
        end;

        local v48 = Stamina;
        local MaxStamina = Sprinting.MaxStamina;

        if v48.Parent then
            local math_clamp_ret = math.clamp(v47 / MaxStamina, 0, 1);
            v48.Bar.Clipping.Size = UDim2.fromScale(math_clamp_ret, 1);
            v48.Bar.Clipping.Top.Size = UDim2.fromScale(math_clamp_ret == 0 and 0 or 1 / math_clamp_ret, 1);

            if not Character:GetAttribute("CustomHealthDisplay") or v48.Name ~= "Health" then
                v48.Amount.Text = `{math.round(v47)}/{math.round(MaxStamina)}`;
            end;
        end;

        local math_round_ret = math.round(Sprinting.Stamina);
        local v49 = tostring(math_round_ret);

        if u9 and u46 ~= v49 then
            local v50 = (tonumber(u46) or 0) < math_round_ret;

            if Util:GetSettingValue("StaminaCountByOne") ~= true and not (v50 or (math_round_ret <= 50 or math_round_ret % 3 == 1)) then
                return;
            end;

            u46 = v49;
            u9.Text = v49;
            u26.Current = 0.03375;
            u26.Target = 0.025;
            u9.TextColor3 = Color3.fromHSV(Sprinting.Stamina / Sprinting.MaxStamina / 3, 0.6, 1);
        end;

        if Sprinting.Stamina <= Sprinting.MinStamina then
            if not u38 then
                require(game.ReplicatedStorage.Modules.Sounds):Play("staminaEmpty");
                u38 = os.clock();
                UIGradient.Color = ColorSequence.new(Color3_fromRGB_ret5);
                UIGradient.Rotation = 90;
                local v51 = Icon:Clone();
                v51.Position = UDim2.fromScale(0.5, 0.5);
                v51.AnchorPoint = Vector2.new(0.5, 0.5);
                v51.ImageTransparency = 0.3;
                v51.Size = UDim2.fromScale(1, 1);
                v51.Parent = Icon;
                game.Debris:AddItem(v51, 0.75);
                task.spawn(function() -- Line: 365
                    -- upvalues: Amount (ref), TextColor3 (ref)
                    for i = 1, 6 do
                        local v52;

                        if i % 2 == 1 then
                            v52 = Color3.new(1, 0.2, 0.2);
                        else
                            v52 = TextColor3;
                        end;

                        Amount.TextColor3 = v52;
                        task.wait(0.08);
                        local _ = i;
                    end;
                end);
                game.TweenService:Create(v51, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    ImageTransparency = 1,
                    Size = UDim2.fromScale(1.5, 1.5)
                }):Play();
                RunService:BindToRenderStep("StaminaOutSequence", 1, function() -- Line: 375
                    -- upvalues: Stamina (ref), RunService (ref), u38 (ref), Color3_fromRGB_ret4 (ref), Color3_fromRGB_ret5 (ref), UIGradient (ref)
                    if not (Stamina and Stamina.Parent) then
                        RunService:UnbindFromRenderStep("StaminaOutSequence");

                        return;
                    end;

                    local v53 = os.clock() - u38;
                    local v54 = math.clamp(v53, 0, 2) / 2;
                    local v55;

                    if v54 > 0.995 then
                        v55 = ColorSequence.new(Color3_fromRGB_ret4);
                    else
                        v55 = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3_fromRGB_ret5),
                            ColorSequenceKeypoint.new(v54 * 0.85 + 0.001, Color3_fromRGB_ret5),
                            ColorSequenceKeypoint.new(v54 * 0.85 + 0.002, Color3_fromRGB_ret4),
                            ColorSequenceKeypoint.new(1, Color3_fromRGB_ret4)
                        });
                    end;

                    UIGradient.Color = v55;
                end);
            end;
        elseif u38 then
            u38 = false;
            RunService:UnbindFromRenderStep("StaminaOutSequence");
            UIGradient.Rotation = 90;
            UIGradient.Color = Color;
        end;
    end;

    local u56 = 0;
    local u57 = 0;
    local u58 = false;
    local u59 = 0;
    local u60 = 0;
    local u61 = {
        Running = {
            Background = {
                Transparency = 0.35,
                Color3 = ColorSequence.new(Color3.fromRGB(147, 147, 147))
            },
            DrainImage = {
                Transparency = 0,
                Color3 = ColorSequence.new(Color3.fromRGB(255, 255, 255))
            }
        },
        Idle = {
            Background = {
                Transparency = 1,
                Color3 = ColorSequence.new(Color3.fromRGB(255, 255, 255))
            },
            DrainImage = {
                Transparency = 0,
                Color3 = ColorSequence.new(Color3.fromRGB(0, 0, 0))
            }
        }
    };

    local function updateStaminaRecovery() -- Line: 443
        -- upvalues: Stamina (copy), Sprinting (copy), u58 (ref), u59 (ref), u56 (ref)
        if not (Stamina and Stamina.Parent) then
            return;
        end;

        local Drain = Stamina:FindFirstChild("Drain");

        if not Drain then
            return;
        end;

        Drain.Visible = Sprinting.Stamina > Sprinting.MinStamina;

        if not Drain.Visible then
            return;
        end;

        local timeUntilStaminaRecovers = Sprinting.timeUntilStaminaRecovers;
        local v62;

        if timeUntilStaminaRecovers > 0 then
            v62 = u59 < timeUntilStaminaRecovers;
        else
            v62 = false;
        end;

        u58 = v62;
        u59 = timeUntilStaminaRecovers;
        u56 = timeUntilStaminaRecovers;
    end;

    local function __blendColorSequence(p63: userdata, p64: userdata, p65: number) -- Line: 465
        return ColorSequence.new(p63.Keypoints[1].Value:Lerp(p64.Keypoints[1].Value, p65));
    end;

    local u66 = 0;

    local function renderStaminaRecovery(p67: number) -- Line: 472
        -- upvalues: Stamina (copy), RunService (ref), u10 (copy), u57 (ref), u56 (ref), u58 (ref), u66 (ref), u60 (ref), TweenService (ref), u61 (copy)
        if not (Stamina and Stamina.Parent) then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed stamina bar.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local Drain = Stamina:FindFirstChild("Drain");

        if not Drain then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed background.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local Fill = Drain:FindFirstChild("Fill");

        if not Fill then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed drain image.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        if not u10 then
            warn("[PlayerInfoDisplay]: Attempted to render stamina recovery on a destroyed center drain image.");
            RunService:UnbindFromRenderStep("renderStaminaRecovery");

            return;
        end;

        local v68 = Fill:FindFirstChildOfClass("UIGradient");

        if not v68 then
            v68 = Instance.new("UIGradient");
            v68.Name = "TransparencyGradient";
            v68.Parent = Fill;
        end;

        local v69 = Drain:FindFirstChildOfClass("UIGradient");

        if not v69 then
            v69 = Instance.new("UIGradient");
            v69.Name = "BackgroundGradient";
            v69.Parent = Drain;
        end;

        u57 = u57 + (u56 - u57) * math.min(p67 * 16, 1);

        if u57 <= 0.001 then
            v68.Transparency = NumberSequence.new(1);

            return;
        end;

        if u58 then
            u66 = u66 + p67;
            u60 = (math.sin(u66 * 3.141592653589793 / 0.75 - 1.5707963267948966) + 1) / 2;
        else
            u60 = math.max(u60 - p67 / 0.75, 0);
            u66 = 0;
        end;

        local Value = TweenService:GetValue(u60, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
        local Idle = u61.Idle;
        local Running = u61.Running;
        v68.Color = ColorSequence.new(Idle.DrainImage.Color3.Keypoints[1].Value:Lerp(Running.DrainImage.Color3.Keypoints[1].Value, Value));
        v69.Color = ColorSequence.new(Idle.Background.Color3.Keypoints[1].Value:Lerp(Running.Background.Color3.Keypoints[1].Value, Value));
        Drain.ImageTransparency = math.lerp(Idle.Background.Transparency, Running.Background.Transparency, Value);
        local Value2 = TweenService:GetValue(math.clamp(u57 / 1, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
        local v70 = Value2 < 0.01 and 0 or Value2;
        local math_clamp_ret = math.clamp(v70, 0, 0.999);
        u10.Size = UDim2.fromScale(v70 / 5, 0.005);
        local NumberSequence_new_ret = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(math_clamp_ret, 0),
            NumberSequenceKeypoint.new(math_clamp_ret, 1),
            NumberSequenceKeypoint.new(1, 1)
        });
        v68.Transparency = NumberSequence_new_ret;
        v69.Transparency = NumberSequence_new_ret;
    end;

    local function updateOverheal() -- Line: 580
        -- upvalues: Humanoid (copy), Health (copy), addDamageEffect (copy), TweenService2 (copy), Health2 (ref)
        local v71 = tonumber(Humanoid:GetAttribute("Overheal"));

        if v71 and v71 <= 0 then
            v71 = nil;
        end;

        if v71 then
            Health.Overheal.Text = v71 and `+ {math.round(v71)}` or "";
            addDamageEffect();

            if not Health.Overheal.Visible then
                Health.Overheal.Visible = true;
                TweenService2:Create(Health.Icon, TweenInfo.new(0.2), {
                    ImageColor3 = Color3.fromRGB(155, 155, 255)
                }):Play();
                TweenService2:Create(Health.Amount, TweenInfo.new(0.2), {
                    TextColor3 = Color3.fromRGB(155, 155, 255)
                }):Play();
                TweenService2:Create(Health.Bar, TweenInfo.new(0.2), {
                    ImageColor3 = Color3.fromRGB(63, 63, 145)
                }):Play();
                TweenService2:Create(Health.Bar.Clipping.Top, TweenInfo.new(0.2), {
                    ImageColor3 = Color3.fromRGB(155, 155, 255)
                }):Play();
            end;
        elseif not v71 then
            if Health.Overheal.Visible then
                Health.Overheal.Visible = false;
                TweenService2:Create(Health.Icon, TweenInfo.new(0.2), {
                    ImageColor3 = script.PlayerInfo.Bars.Health.Icon.ImageColor3
                }):Play();
                TweenService2:Create(Health.Amount, TweenInfo.new(0.2), {
                    TextColor3 = script.PlayerInfo.Bars.Health.Amount.TextColor3
                }):Play();
                TweenService2:Create(Health.Bar, TweenInfo.new(0.2), {
                    ImageColor3 = script.PlayerInfo.Bars.Health.Bar.ImageColor3
                }):Play();
                TweenService2:Create(Health.Bar.Clipping.Top, TweenInfo.new(0.2), {
                    ImageColor3 = script.PlayerInfo.Bars.Health.Bar.Clipping.Top.ImageColor3
                }):Play();
            end;

            task.defer(function() -- Line: 602
                -- upvalues: Humanoid (ref), Health2 (ref)
                if Humanoid.Parent then
                    local v72 = Humanoid.Health - (Humanoid:GetAttribute("FakeDamage") or 0);
                    Health2 = math.clamp(v72, 0, Humanoid.MaxHealth);
                end;
            end);
        end;
    end;

    local u73 = nil;
    local UDim2_fromScale_ret = UDim2.fromScale(1.449, 0.5);
    local UDim2_fromScale_ret2 = UDim2.fromScale(1.449, 0.3);
    local TweenInfo_new_ret = TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
    (function() -- Line: 620, Name: createGearItemIndicatior
        -- upvalues: UDim2_fromScale_ret2 (copy), u7 (copy), TweenService (ref), TweenInfo_new_ret (copy), UDim2_fromScale_ret (copy), u73 (ref), LocalPlayer (copy)
        local u74 = script.HeldItemIndicator:Clone();
        u74.Icon.ImageTransparency = 1;
        u74.Amount.Position = UDim2_fromScale_ret2;
        u74.Amount.TextTransparency = 1;
        u74.Amount.UIStroke.Transparency = 1;
        u74.Parent = u7;

        local function __setIndicator(p75: boolean) -- Line: 628
            -- upvalues: TweenService (ref), u74 (copy), TweenInfo_new_ret (ref), UDim2_fromScale_ret (ref), UDim2_fromScale_ret2 (ref)
            TweenService:Create(u74.Icon, TweenInfo_new_ret, {
                ImageTransparency = p75 and 0 or 1,
                Rotation = p75 and 180 or 0
            }):Play();
            TweenService:Create(u74.Amount, TweenInfo_new_ret, {
                Position = p75 and UDim2_fromScale_ret or UDim2_fromScale_ret2,
                TextTransparency = p75 and 0 or 1
            }):Play();
            TweenService:Create(u74.Amount.UIStroke, TweenInfo_new_ret, {
                Transparency = p75 and 0 or 1
            }):Play();
        end;

        u73 = LocalPlayer:GetAttributeChangedSignal("Gears"):Connect(function() -- Line: 657
            -- upvalues: u7 (ref), LocalPlayer (ref), __setIndicator (copy), u74 (copy)
            if not u7.Parent then
                return;
            end;

            local v76 = LocalPlayer:GetAttribute("Gears") or 0;

            if v76 > 0 then
                __setIndicator(true);
            elseif v76 <= 0 then
                __setIndicator(false);
            end;

            u74.Amount.Text = v76;
        end);
        local function refreshHeldItems()
            local count = LocalPlayer:GetAttribute("Gears");
            if type(count) ~= "number" then
                count = 0;
                for _, container in {LocalPlayer:FindFirstChildOfClass("Backpack"), Character} do
                    if container then for _, tool in container:GetChildren() do if tool:IsA("Tool") then count += 1; end; end; end;
                end;
            end;
            __setIndicator(count > 0);
            u74.Amount.Text = tostring(math.max(0, math.floor(count)));
        end;
        for _, container in {LocalPlayer:FindFirstChildOfClass("Backpack"), Character} do
            if container then
                u8:Connect(container.ChildAdded, refreshHeldItems);
                u8:Connect(container.ChildRemoved, refreshHeldItems);
            end;
        end;
        refreshHeldItems();
    end)();
    u8:Connect(Sprinting.StaminaChanged, updateStaminaBar);
    if Sprinting.TimeUntilStaminaRecoversChange then u8:Connect(Sprinting.TimeUntilStaminaRecoversChange, updateStaminaRecovery); else u8:Connect(RunService.RenderStepped, updateStaminaRecovery); end;
    u8:BindToRenderStep("renderStaminaRecovery", Enum.RenderPriority.First.Value, renderStaminaRecovery);
    u8:Connect(u7.Destroying, function() -- Line: 681
        -- upvalues: u8 (copy), u73 (ref)
        u8:Destroy();

        if u73 then
            u73:Disconnect();
            u73 = nil;
        end;
    end);
    u8:Connect(Humanoid:GetPropertyChangedSignal("Health"), updateHealthBar);
    u8:Connect(Humanoid:GetPropertyChangedSignal("MaxHealth"), updateHealthBar);
    u8:Connect(Humanoid:GetAttributeChangedSignal("FakeDamage"), updateHealthBar);
    u8:Connect(Humanoid:GetAttributeChangedSignal("HardDamage"), function() -- Line: 570, Name: updateHardDamage
        -- upvalues: Humanoid (copy), TweenService2 (copy), Health (copy)
        local v77 = Humanoid:GetAttribute("HardDamage") or 0;

        if v77 > 0 then
            TweenService2:Create(Health.HardDamage.Clipping.Top, TweenInfo.new(1), {
                ImageTransparency = 0.3,
                Size = UDim2.fromScale(v77 / Humanoid.MaxHealth, 1)
            }):Play();

            return;
        end;

        TweenService2:Create(Health.HardDamage.Clipping.Top, TweenInfo.new(1), {
            ImageTransparency = 1,
            Size = UDim2.fromScale(0, 1)
        }):Play();
    end);
    u8:Connect(Humanoid:GetAttributeChangedSignal("Overheal"), updateOverheal);

    for i, v in pairs(u4[u6.Customization.SurvivorInfoDisplayType.Value] or u4.Side) do
        if i == "NamesVisible" then
            u7.CurrentSurvivors:SetAttribute("NamesVisible", v);
        else
            u7.CurrentSurvivors.UIGridLayout[i] = v;
        end;
    end;

    local u78 = nil;

    local function addSurvivor(u79) -- Line: 709
        -- upvalues: u7 (copy), u78 (ref), Character (copy), LocalPlayer (copy), Util (copy)
        if not u79:IsA("Model") then
            return;
        end;

        if not u79:FindFirstChild("Humanoid") then
            return;
        end;

        if not u7.Parent then
            u78:Disconnect();
            u78 = nil;

            return;
        end;

        if not u7:FindFirstChild("CurrentSurvivors") then
            return;
        end;

        local PlayerFromCharacter = game.Players:GetPlayerFromCharacter(u79);

        if PlayerFromCharacter then
            PlayerFromCharacter = PlayerFromCharacter.Name;
        end;

        local u80 = script.SurvivorFrame:Clone();
        u80.Name = u79.Name;
        u80.SurvivorName.Text = u79.Name;
        u80.Username.Text = u79:GetAttribute("Username") or "";
        u80.Parent = u7.CurrentSurvivors;

        if not u7.CurrentSurvivors:GetAttribute("NamesVisible") then
            u80.SurvivorName.Visible = false;
            u80.Username.Visible = false;
        end;

        if Character == u79 then
            u80.Username.Text = `{LocalPlayer.Name} (You)`;
            u80.SurvivorName.TextColor3 = Color3.new(1, 1, 0.75);
            u80.Outline.ImageColor3 = Color3.new(1, 1, 0.25);
            u80.Health.Visible = false;
        end;

        local v81 = game.ReplicatedStorage.Assets.Survivors:FindFirstChild(u79.Name);

        if v81 then
            v81 = require(v81.Config);
        end;

        if v81 and v81.RenderImage then
            u80.SurvivorName.Text = v81.DisplayName or u80.SurvivorName.Text;
            u80.Icon.Image = v81.RenderImage;
        end;

        local v82 = game.ReplicatedStorage.Assets.Skins.Survivors:FindFirstChild(u79.Name);

        if v82 then
            v82 = v82:FindFirstChild((tostring(u79:GetAttribute("SkinName"))));
        end;

        if v82 then
            v82 = require(v82.Config);
        end;

        if v82 and v82.RenderImage then
            u80.Icon.Image = v82.RenderImage;
        end;

        local u83 = {};
        local u84 = false;

        local function trackSurvivorConnection(p85: userdata) -- Line: 759
            -- upvalues: u84 (ref), u83 (copy)
            if u84 then
                p85:Disconnect();

                return;
            end;

            table.insert(u83, p85);
        end;

        u80.Destroying:Once(function() -- Line: 766, Name: cleanSurvivor
            -- upvalues: u84 (ref), u83 (copy)
            u84 = true;

            for _, v in u83 do
                v:Disconnect();
            end;

            table.clear(u83);
        end);
        local u86 = false;

        local function kill() -- Line: 777
            -- upvalues: u86 (ref), u80 (copy), PlayerFromCharacter (copy), u84 (ref), u83 (copy)
            if not u86 and u80.Parent then
                u86 = true;

                if PlayerFromCharacter and not game.Players:FindFirstChild(PlayerFromCharacter) then
                    u80.Health.Text = "LOST";
                    u80.Health.Position = UDim2.fromScale(0.469, 0.735);
                    u80.Health.TextColor3 = Color3.new(0.5, 0.5, 0.5);
                    u80.Outline.ImageColor3 = Color3.new(0.439216, 0.439216, 0.439216);
                    u80.Icon.ImageColor3 = Color3.new(0.2, 0.2, 0.2);
                    u80.Username.TextColor3 = Color3.new(0.2, 0.2, 0.2);
                    u80.SurvivorName.TextColor3 = Color3.new(0.760784, 0.760784, 0.760784);
                else
                    u80.Health.Text = "DEAD";
                    u80.Health.Position = UDim2.fromScale(0.465, 0.735);
                    u80.Outline.ImageColor3 = Color3.new(0.75, 0, 0);
                    u80.Icon.ImageColor3 = Color3.new(1, 0, 0);
                    u80.Username.TextColor3 = Color3.new(1, 0, 0);
                    u80.SurvivorName.TextColor3 = Color3.new(1, 0.5, 0);
                end;
            end;

            u84 = true;

            for _, v in u83 do
                v:Disconnect();
            end;

            table.clear(u83);
        end;

        local Humanoid2 = u79:WaitForChild("Humanoid", 5);

        if Humanoid2 then
            local function updateHP() -- Line: 805
                -- upvalues: Humanoid2 (copy), kill (copy), u80 (copy), u79 (copy), Util (ref)
                if not (Humanoid2 and Humanoid2.Parent) then
                    return kill();
                end;

                local Health3 = u80:FindFirstChild("Health");

                if Health3 then
                    local v87 = Humanoid2.Health / Humanoid2.MaxHealth;
                    local Color3_fromHSV_ret = Color3.fromHSV(v87 / 3, 0.4, 1);
                    local v88 = tonumber(Humanoid2:GetAttribute("Overheal"));

                    if v88 and v88 <= 0 then
                        v88 = nil;
                    else
                        v87 = v87 + (v88 or 0) / Humanoid2.MaxHealth;
                    end;

                    local Attribute = u79:GetAttribute("ShatterpointHP");

                    if Attribute and Attribute <= 0 then
                        Attribute = nil;
                    else
                        v87 = v87 + (Attribute or 0) / Humanoid2.MaxHealth;
                    end;

                    if Util:GetSettingValue("NametagHealthType", game.Players.LocalPlayer) == "Percentage" then
                        Health3.Text = `{math.ceil(v87 * 100)}%`;
                    else
                        Health3.Text = `{math.ceil(Humanoid2.Health + (v88 or 0) + (Attribute or 0))}HP`;
                    end;

                    if v88 then
                        Health3.TextColor3 = Color3.fromRGB(155, 155, 255);
                    elseif Attribute then
                        Health3.TextColor3 = Color3.fromRGB(221, 49, 172);
                    else
                        Health3.TextColor3 = Color3_fromHSV_ret;
                    end;

                    if Humanoid2.Health <= 0 then
                        kill();
                    end;
                end;
            end;

            updateHP();
            local v89 = Humanoid2:GetPropertyChangedSignal("Health"):Connect(updateHP);

            if u84 then
                v89:Disconnect();
            else
                table.insert(u83, v89);
            end;

            local v90 = Humanoid2:GetAttributeChangedSignal("Overheal"):Connect(updateHP);

            if u84 then
                v90:Disconnect();
            else
                table.insert(u83, v90);
            end;

            local v91 = u79:GetAttributeChangedSignal("ShatterpointHP"):Connect(updateHP);

            if u84 then
                v91:Disconnect();
            else
                table.insert(u83, v91);
            end;
        end;

        local v94 = u79.AncestryChanged:Connect(function(p92, p93) -- Line: 856
            -- upvalues: kill (copy)
            if not p93 then
                kill();
            end;
        end);

        if u84 then
            v94:Disconnect();
        else
            table.insert(u83, v94);
        end;

        local Humanoid3 = u79:WaitForChild("Humanoid", 15);

        if Humanoid3 then
            local v95 = Humanoid3.Died:Once(kill);

            if u84 then
                v95:Disconnect();
            else
                table.insert(u83, v95);
            end;
        end;
    end;

    u78 = u8:Connect(workspace.Players.Survivors.ChildAdded, addSurvivor);

    for _, child in workspace.Players.Survivors:GetChildren() do
        addSurvivor(child);
    end;

    local function toggleInfo(p96) -- Line: 871
        -- upvalues: LocalPlayer (copy), Character (copy), GhostTag (ref), __initializeCenterStaminaCounter (copy), u7 (copy), u9 (copy), u10 (copy), Util (copy), u27 (ref), u24 (copy), RunService (ref), u25 (copy), u6 (copy)
        local Initializer = require(game.ReplicatedStorage.Initializer);
        local SidebarHandler = Initializer.PlayerSystems.SidebarHandler;
        local PlayerList = Initializer.Modules.PlayerList;
        local ServerList = Initializer.PlayerSystems.ServerList;
        local EventBar = LocalPlayer.PlayerGui.MainUI:FindFirstChild("EventBar");
        local v97 = p96 or Character.Parent;
        local v98 = Character:HasTag(GhostTag);

        if v97 == workspace.Players.Spectating and not v98 then
            if u27 then
                u27 = false;
                u24:Clean();
                RunService:UnbindFromRenderStep(u25);
            end;

            u7.Visible = false;
            if EventBar then EventBar.Visible = true; end;
            if ServerList then ServerList:__reinstateState(); end;
            SidebarHandler:ToggleSidebarButtons(true);
            PlayerList:TogglePlayerList(true, true);
        else
            __initializeCenterStaminaCounter();
            u7.Visible = not v98;

            if v98 then
                u9.Visible = true;
                u10.Visible = true;
            end;

            if EventBar then EventBar.Visible = false; end;
            Util:CreateTooltip();
            require(game.ReplicatedStorage.Modules.PlayerList.Profile):ShowTooltip();
            if ServerList then ServerList:__resetAllState(); end;
            SidebarHandler:ToggleSidebarButtons(v98);
            PlayerList:TogglePlayerList(v98, true);
        end;

        local CurrentSurvivors = u7.CurrentSurvivors;
        local v99 = u6.Customization.SurvivorInfoEnabled.Value and not Character:HasTag(GhostTag);
        CurrentSurvivors.Visible = v99;
    end;

    toggleInfo();
    u8:Connect(Character.AncestryChanged, function(p100, p101) -- Line: 911
        -- upvalues: toggleInfo (copy)
        toggleInfo(p101);
    end);
    u8:Connect(CollectionService:GetInstanceAddedSignal(GhostTag), function(p102: userdata) -- Line: 916
        -- upvalues: Character (copy), toggleInfo (copy)
        if p102 == Character then
            toggleInfo();
        end;
    end);
    task.spawn(function() -- Line: 923
        -- upvalues: Humanoid (copy), updateBar (copy), Health (copy), addDamageEffect (copy), updateStaminaBar (copy)
        local v103 = Humanoid:GetAttribute("FakeDamage") or 0;
        updateBar(Health, Humanoid.Health <= 0 and 0 or math.clamp(Humanoid.Health - v103, 1, Humanoid.MaxHealth), Humanoid.MaxHealth);
        addDamageEffect();
        updateStaminaBar();
    end);
end;

function u1.Destroy(p104) -- Line: 931
    -- upvalues: u1 (copy)
    if u1._trove then
        u1._trove:Clean();
        u1._trove = nil;
    end;

    if u1.UI then
        u1.UI:Destroy();
    end;
end;

return u1;