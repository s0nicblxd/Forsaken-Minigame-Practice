

local u1 = {
    IsFinished = false
};
local TweenService = game:GetService("TweenService");
local RunService = game:GetService("RunService");
local UserInputService = game:GetService("UserInputService");
local LocalPlayer = game.Players.LocalPlayer;
local orbitCenter, orbitHeight, orbitRadius
local function orbitFrame(elapsed)
    if not orbitCenter then
    local mapRoot = workspace:FindFirstChild("Map")
    local ingame = mapRoot and mapRoot:FindFirstChild("Ingame")
    local map = ingame and ingame:FindFirstChild("Map")
    assert(map and map:IsA("Model"), "Title orbit requires Workspace.Map.Ingame.Map")
    local bounds, size = map:GetBoundingBox()
    local focus = map:FindFirstChild("FBTitleFocus", true)
    local center = focus and focus:IsA("BasePart") and focus.Position or bounds.Position
    local elevation = math.max(210, math.max(size.X, size.Z) * .3 + 10)
    local height = bounds.Position.Y + size.Y * .5 + elevation
    local radius = math.max(100, math.max(size.X, size.Z) * .55)
    orbitCenter, orbitHeight, orbitRadius = center, height, radius
    end
    local angle = elapsed * .035
    local position = Vector3.new(orbitCenter.X + math.cos(angle) * orbitRadius, orbitHeight, orbitCenter.Z + math.sin(angle) * orbitRadius)
    return CFrame.lookAt(position, orbitCenter)
end
u1.GetOrbitFrame = orbitFrame
local CFrame2
local function lerp(a,b,t) return a+(b-a)*t end
local restore
function u1.Stop(_, preserveOutro)
    u1.IsFinished = true
    if restore then local finish=restore;restore=nil;finish(preserveOutro) end
end

local Util = require(game.ReplicatedStorage.Modules.Util);

function u1.Init(p2)

    if u1.Started then return end
    u1.Started = true
    if Util:GetSettingValue("SkipTitle") then u1.IsFinished=true;return end
    local character = LocalPlayer.Character
    local role = character and character.Parent and character.Parent.Name
    if character and (character:HasTag("Ghost") or role=="Survivors" or role=="Killers") then u1.IsFinished=true;return end
    CFrame2 = orbitFrame(0)
    local camera = workspace.CurrentCamera
    local savedCamera = {Type=camera.CameraType,Fov=camera.FieldOfView,Subject=camera.CameraSubject}
    local savedMouse = {Behavior=UserInputService.MouseBehavior,Icon=UserInputService.MouseIconEnabled}
    local savedUI = {}
    local links = {}
    local controls
    local wasEnabled
    local ok,result = pcall(function()return require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule",2)):GetControls()end)
    if ok then controls=result;wasEnabled=controls.controlsEnabled~=false;controls:Disable()end
    LocalPlayer:SetAttribute("FBTitleActive",true)
    local SettingValue = Util:GetSettingValue("EpilepsyMode");
    game.Players.LocalPlayer:GetMouse();
    local u3 = script.TitleUI:Clone();
    u3.Parent = LocalPlayer:WaitForChild("PlayerGui");
    u3.ResetOnSpawn=false
    local muters={}
    restore=function(preserveOutro)
        for _,name in {"TitleNoise","MoveCameraTitle","MoveTitleImage"}do RunService:UnbindFromRenderStep(name)end
        for _,link in links do link:Disconnect()end
        for _,effect in muters do effect:Destroy()end
        for gui,enabled in savedUI do if gui.Parent then gui.Enabled=enabled end end
        if controls and wasEnabled then controls:Enable()end
        UserInputService.MouseBehavior=savedMouse.Behavior
        UserInputService.MouseIconEnabled=savedMouse.Icon
        LocalPlayer:SetAttribute("FBTitleActive",nil)
        local current=workspace.CurrentCamera
        if current then
            current.CameraType=savedCamera.Type
            current.FieldOfView=savedCamera.Fov
            current.CameraSubject=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")or savedCamera.Subject
        end
        if not preserveOutro then u3:Destroy()end
    end
    table.insert(links,LocalPlayer.CharacterAdded:Connect(function()u1:Stop()end))
    for _,name in {"MainUI","TemporaryUI"}do local gui=LocalPlayer.PlayerGui:FindFirstChild(name);if gui then savedUI[gui]=gui.Enabled end end
    local TitleScreen = u3.TitleScreen;
    local Title = TitleScreen.Title;
    local PressToContinue = TitleScreen.PressToContinue;
    local u4 = { TitleScreen.NoiseRed, TitleScreen.NoiseBlack };
    local fbmNoiseFallback = true
    local function prepareTitleNoise(image)
        image.Visible = true
        image.BackgroundTransparency = 1
        local fallback
        local function useFallback()
            if fallback or not image.Parent or image.IsLoaded then return end
            fallback = Instance.new("Frame")
            fallback.Name = "LocalNoiseFallback"
            fallback.BackgroundTransparency = 1
            fallback.Size = UDim2.fromScale(1, 1)
            fallback.ZIndex = image.ZIndex
            fallback.Parent = image
            local rng = Random.new(image.Name == "NoiseRed" and 1966 or 1967)
            local cells = {}
            for index = 1, 192 do
                local cell = Instance.new("Frame")
                cell.BorderSizePixel = 0
                cell.BackgroundColor3 = image.ImageColor3
                cell.BackgroundTransparency = image.ImageTransparency
                cell.Position = UDim2.fromScale(rng:NextNumber(0, 1), rng:NextNumber(0, 1))
                cell.Size = UDim2.fromScale(rng:NextNumber(.008, .024), rng:NextNumber(.008, .024))
                cell.ZIndex = image.ZIndex
                cell.Parent = fallback
                cells[index] = cell
            end
            table.insert(links, image:GetPropertyChangedSignal("ImageTransparency"):Connect(function()
                for _, cell in ipairs(cells) do cell.BackgroundTransparency = image.ImageTransparency end
            end))
            warn("[Title screen] Noise texture unavailable; using local red/black grain.")
        end
        table.insert(links, image:GetPropertyChangedSignal("IsLoaded"):Connect(function()
            if image.IsLoaded and fallback then fallback:Destroy();fallback = nil end
        end))
        task.spawn(function()
            local ok = pcall(function()
                game:GetService("ContentProvider"):PreloadAsync({image}, function(_, status)
                    if status ~= Enum.AssetFetchStatus.Success then useFallback() end
                end)
            end)
            if not ok then useFallback() end
        end)
        task.delay(5, useFallback)
    end
    for _, image in ipairs(u4) do prepareTitleNoise(image) end

    local Frame = Instance.new("Frame");
    Frame.Size = UDim2.new(2, 0, 2, 0);
    Frame.Position = UDim2.new(0.5, 0, 0.5, 0);
    Frame.AnchorPoint = Vector2.new(0.5, 0.5);
    Frame.BackgroundColor3 = Color3.new(0, 0, 0);
    Frame.ZIndex = 2;
    Frame.Parent = TitleScreen;
    u1.CoverReady = true
    if u1.OnCoverReady then u1.OnCoverReady() end

    local function getMouseCoords()

        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();

        return MouseLocation.X / ViewportSize.X, MouseLocation.Y / ViewportSize.Y;
    end;

    local function enableNoise()

        local Random_new_ret = Random.new();
        local u5 = 0;
        RunService:BindToRenderStep("TitleNoise", 1, function()

            if (SettingValue and 0.5 or 0.008333333333333333) < os.clock() - u5 then
                for _, v in u4 do
                    v.Position = UDim2.fromScale(Random_new_ret:NextNumber(-0.5, 0.5), Random_new_ret:NextNumber(-0.5, 0.5));
                end;

                u5 = os.clock();
            end;
        end);
    end;

    local function fadeInTitle()

        local Position = Title.Position;
        PressToContinue.TextTransparency = 1;
        PressToContinue.Visible = true;
        Title.ImageTransparency = 1;
        Title.Visible = true;
        TweenService:Create(Title, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            ImageTransparency = 0
        }):Play();
        TweenService:Create(PressToContinue, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            TextTransparency = 0
        }):Play();
        TweenService:Create(PressToContinue.UIStroke, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            Transparency = 0.625
        }):Play();
        local Random_new_ret = Random.new();
        local os_clock_ret = os.clock();
        local u6 = Random_new_ret:NextNumber(2.8, 6.6);
        local u7 = Random_new_ret:NextNumber(2.8, 6.6);
        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();
        local u8 = MouseLocation.X / ViewportSize.X;
        local u9 = MouseLocation.Y / ViewportSize.Y;
        RunService:BindToRenderStep("MoveTitleImage", 1, function(p10)

            local v11 = (os.clock() - os_clock_ret) / 1.5;
            local v12 = 1 - TweenService:GetValue(math.clamp(v11, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
            local v13 = Position.Y.Scale + v12 * 0.1;
            local ViewportSize2 = workspace.CurrentCamera.ViewportSize;
            local MouseLocation2 = UserInputService:GetMouseLocation();
            local v14 = MouseLocation2.Y / ViewportSize2.Y;
            local v15 = 1 - 0.09999999999999998 ^ p10;
            local math_lerp_ret = lerp(u8, MouseLocation2.X / ViewportSize2.X, v15);
            local math_lerp_ret2 = lerp(u9, v14, v15);
            local v16 = os.clock() / u6;
            local v17 = math.sin(v16) / 205;
            local v18 = os.clock() / u7;
            local v19 = math.cos(v18) / 205;
            Title.Position = UDim2.new(Position.X.Scale + v17 + math_lerp_ret / 99, Position.X.Offset, v13 + v19 + math_lerp_ret2 / 99, Position.Y.Offset);
            u8 = math_lerp_ret;
            u9 = math_lerp_ret2;
        end);
    end;

    local function fadeFromBlack()

        local v20 = TweenService:Create(Frame, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            BackgroundColor3 = Color3.new(1, 1, 1)
        });
        local u21 = TweenService:Create(Frame, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1
        });

        if not SettingValue then
            v20:Play();
        end;

        task.delay(0.12, function()

            u21:Play();
        end);
    end;

    local function bindCamera()

        local u22 = CFrame2;
        local workspace_CurrentCamera = workspace.CurrentCamera;
        workspace_CurrentCamera.CameraType = Enum.CameraType.Scriptable;
        local os_clock_ret = os.clock();
        local ViewportSize = workspace.CurrentCamera.ViewportSize;
        local MouseLocation = UserInputService:GetMouseLocation();
        local u23 = MouseLocation.X / ViewportSize.X;
        local u24 = MouseLocation.Y / ViewportSize.Y;
        RunService:BindToRenderStep("MoveCameraTitle", Enum.RenderPriority.Camera.Value + 10, function(p25)

            local v26 = os.clock() - os_clock_ret;
            u22 = orbitFrame(v26);
            local v27 = 1 - 0.09999999999999998 ^ p25;
            local ViewportSize2 = workspace.CurrentCamera.ViewportSize;
            local MouseLocation2 = UserInputService:GetMouseLocation();
            local v28 = MouseLocation2.Y / ViewportSize2.Y;
            local math_lerp_ret = lerp(u23, MouseLocation2.X / ViewportSize2.X, v27);
            local math_lerp_ret2 = lerp(u24, v28, v27);
            local v29 = math_lerp_ret / 17;
            local v30 = TweenService:GetValue(math.clamp(1 - v26 / 4, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.In) * 9;
            workspace_CurrentCamera.CFrame = u22 * CFrame.Angles(-(math_lerp_ret2 / 17), -v29, v29 / 3) + Vector3.new(0, -v30, 0);
            u23 = math_lerp_ret;
            u24 = math_lerp_ret2;
        end);
    end;

    local function enterTheThing()

        local workspace_CurrentCamera = workspace.CurrentCamera;
        local TweenInfo_new_ret = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In);
        local Sound = Instance.new("Sound", Frame);
        Sound.SoundId = "rbxassetid://8028069841";
        Sound.Looped = true;
        Sound:Play();
        Sound.Volume = 0;
        game.Debris:AddItem(Sound, 1.2);
        game.TweenService:Create(Sound, TweenInfo_new_ret, {
            Volume = SettingValue and 0.1 or 0.2
        }):Play();

        for _, v in u4 do
            game.TweenService:Create(v, TweenInfo_new_ret, {
                ImageTransparency = SettingValue and 0.8 or 0.1
            }):Play();
        end;

        task.wait(1.2);
        if u1.IsFinished then return end;
        local v31 = muters;

        for _, descendant in game.SoundService:GetDescendants() do
            if descendant:IsA("SoundGroup") then
                local v32 = script.SoundGroupMuter:Clone();
                v32.Parent = descendant;
                table.insert(v31, v32);
            end;
        end;

        Frame.BackgroundTransparency = 0;
        Frame.BackgroundColor3 = Color3.new(0, 0, 0);
        RunService:UnbindFromRenderStep("TitleNoise");
        RunService:UnbindFromRenderStep("MoveCameraTitle");
        RunService:UnbindFromRenderStep("MoveTitleImage");

        for _, v in u4 do
            v:Destroy();
        end;

        Title:Destroy();
        PressToContinue:Destroy();
        LocalPlayer.PlayerGui.MainUI.Enabled = true;
        LocalPlayer.PlayerGui.TemporaryUI.Enabled = true;
        task.wait(1.9);
        if u1.IsFinished then return end;
        task.wait(0.1);

        if not SettingValue then
            local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect", game.Lighting);
            ColorCorrectionEffect.TintColor = Color3.new(1, 1, 1);
            ColorCorrectionEffect.Brightness = 0.5;
            ColorCorrectionEffect.Contrast = 0.1;
            ColorCorrectionEffect.Saturation = 0;
            game.Debris:AddItem(ColorCorrectionEffect, 2);
            TweenService:Create(ColorCorrectionEffect, TweenInfo.new(2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Brightness = 0,
                Contrast = 0
            }):Play();
            local Sound2 = Instance.new("Sound", LocalPlayer);
            Sound2.SoundId = "rbxassetid://87154692307900";
            Sound2.Looped = false;
            Sound2.Volume = 1;
            Sound2:Play();
            Sound2.Ended:Once(function()

                Sound2:Destroy();
            end);
        end;

        for _, v in v31 do
            v:Destroy();
        end;

        workspace_CurrentCamera.CameraType = Enum.CameraType.Custom;
        local v33 = SettingValue and 0.75 or 0.35;
        local TweenInfo_new_ret2 = TweenInfo.new(v33, Enum.EasingStyle.Sine, Enum.EasingDirection.Out);

        if SettingValue then
            TweenService:Create(Frame, TweenInfo_new_ret2, {
                BackgroundTransparency = 1
            }):Play();
        else
            Frame.Visible = false;

            for _, v in { 0, 1 } do
                local Frame2 = Instance.new("Frame");
                Frame2.BackgroundColor3 = Color3.fromRGB(0, 0, 0);
                Frame2.AnchorPoint = Vector2.new(0.5, v);
                Frame2.Position = UDim2.fromScale(0.5, v);
                Frame2.Size = UDim2.fromScale(1, 0.5);
                Frame2.Parent = u3;
                TweenService:Create(Frame2, TweenInfo_new_ret2, {
                    Size = UDim2.fromScale(1, 0)
                }):Play();
            end;
        end;

        game.Debris:AddItem(u3, v33);
        u1.IsFinished = true;
        u1:Stop(true);
    end;

    LocalPlayer.PlayerGui.MainUI.Enabled = false;
    LocalPlayer.PlayerGui.TemporaryUI.Enabled = false;
    local Random_new_ret = Random.new();
    local u34 = 0;
    RunService:BindToRenderStep("TitleNoise", 1, function()

        if (SettingValue and 0.5 or 0.008333333333333333) < os.clock() - u34 then
            for _, v in u4 do
                v.Position = UDim2.fromScale(Random_new_ret:NextNumber(-0.5, 0.5), Random_new_ret:NextNumber(-0.5, 0.5));
            end;

            u34 = os.clock();
        end;
    end);
    bindCamera();
    task.wait(0.5);
    if u1.IsFinished then return end;
    fadeFromBlack();
    task.wait(1.5);
    if u1.IsFinished then return end;
    fadeInTitle();
    task.wait(1);
    if u1.IsFinished then return end;
    local u35 = true;
    local u36 = nil;
    u36 = UserInputService.InputBegan:Connect(function()

        if u35 then
            u36:Disconnect();
            u35 = false;
            enterTheThing();
        end;
    end);
    table.insert(links,u36);
end;

return u1;
