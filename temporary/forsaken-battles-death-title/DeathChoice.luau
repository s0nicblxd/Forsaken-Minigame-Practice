

local Players = game:GetService("Players");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local RunService = game:GetService("RunService");
local TweenService = game:GetService("TweenService");
local TextService = game:GetService("TextService");
local UserInputService = game:GetService("UserInputService");
local GuiService = game:GetService("GuiService");
local SoundService = game:GetService("SoundService");
local Bypass = SoundService:FindFirstChild("Bypass")
if not Bypass then
    Bypass = Instance.new("SoundGroup")
    Bypass.Name = "Bypass"
    Bypass.Parent = SoundService
end
assert(Bypass:IsA("SoundGroup"), "Bypass must be a SoundGroup")

local Network = require(ReplicatedStorage.Modules.Network);
local DataHandler = require(ReplicatedStorage.Modules.DataHandler);
local Sounds = require(ReplicatedStorage.Modules.Sounds);
local script_Config = require(script.Config);
local u1 = { "Lobby", "Ghost" };
local u2 = {
    MainUI = true,
    TemporaryUI = true
};
local u3 = {
    DeathUI = true,
    DeathVignette = true,
    DeathChoiceGui = true,
    HeartbeatScreen = true,
    __ReplicateServer = true,
    SpritePreload = true,
    Freecam = true
};
local LocalPlayer = Players.LocalPlayer;
local Random_new_ret = Random.new();
local u4 = nil;
local u5 = {};
local u9 = {
    Config = script_Config,

    IsSettingOn = function(key)
        local ok, settings = pcall(DataHandler.ReadPath, DataHandler, "Settings")
        local value = ok and settings and settings:FindFirstChild(key, true)
        return not (value and value:IsA("BoolValue") and value.Value == false)
    end,
    GetAutoChoice = function()
        local ok, settings = pcall(DataHandler.ReadPath, DataHandler, "Settings")
        local value = ok and settings and settings:FindFirstChild("AutoDeathChoice", true)
        if value and value:IsA("StringValue") and table.find(u1, value.Value) then return value.Value end
        return nil
    end,
    IsCutsceneRunning = function()

        local Attribute = LocalPlayer:GetAttribute("CutsceneHidHudAt");
        local v8;

        if typeof(Attribute) == "number" then
            v8 = os.clock() - Attribute < 60;
        else
            v8 = false;
        end;

        return v8;
    end
};

local function enableGui(p10: userdata)

    if p10.Parent and not (u2[p10.Name] and u9.IsCutsceneRunning()) then
        p10.Enabled = true;
    end;
end;

local function fadeProperties(p11: userdata)
    return (p11:IsA("ImageLabel") or p11:IsA("ImageButton")) and { "ImageTransparency", "BackgroundTransparency" } or ((p11:IsA("TextLabel") or (p11:IsA("TextButton") or p11:IsA("TextBox"))) and { "TextTransparency", "TextStrokeTransparency", "BackgroundTransparency" } or (p11:IsA("GuiObject") and { "BackgroundTransparency" } or ((p11:IsA("UIStroke") or p11.ClassName == "UIShadow") and { "Transparency" } or {})));
end;

local function capture(p12: userdata, p13: table?)

    local v14 = p13 or {};

    if p12:IsA("GuiObject") and not p12.Visible then
        return v14;
    end;

    local v15 = fadeProperties(p12);

    if #v15 > 0 then
        local v16 = {};

        for _, v in v15 do
            v16[v] = p12[v];
        end;

        v14[p12] = v16;
    end;

    for _, child in p12:GetChildren() do
        capture(child, v14);
    end;

    return v14;
end;

local function fade(p17: table, p18: number, p19: number)

    local TweenInfo_new_ret = TweenInfo.new(p19, Enum.EasingStyle.Sine, Enum.EasingDirection.Out);
    local v20 = {};

    for i, v in p17 do
        if i.Parent then
            local v21 = i;
            local v22 = {};

            for i2, v2 in v do
                v22[i2] = v2 + (1 - v2) * p18;
            end;

            if p19 <= 0 then
                for i2, v2 in v22 do
                    v21[i2] = v2;
                end;
            else
                local v23 = TweenService:Create(v21, TweenInfo_new_ret, v22);
                v23:Play();
                table.insert(v20, v23);
            end;
        end;
    end;

    return v20;
end;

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

u9.TypeOut = typeOut;

local function restoreCamera()

    RunService:UnbindFromRenderStep("DeathChoiceCamera");

    if u9.IsCutsceneRunning() then
        return;
    end;

    local workspace_CurrentCamera = workspace.CurrentCamera;
    local Character = LocalPlayer.Character;

    if Character then
        Character = Character:FindFirstChildOfClass("Humanoid");
    end;

    workspace_CurrentCamera.CameraType = Enum.CameraType.Custom;

    if Character then
        workspace_CurrentCamera.CameraSubject = Character;
    end;
end;

local function findBody(p41: userdata)
    local CameraSubject = workspace.CurrentCamera.CameraSubject;
    local v42 = CameraSubject and CameraSubject:IsA("Humanoid") and CameraSubject.Parent;

    if v42 and (v42:IsA("Model") and v42 ~= p41) then
        return v42;
    end;

    return p41;
end;

local function rootOf(p43: userdata)
    local v44 = p43.PrimaryPart or (p43:FindFirstChild("HumanoidRootPart") or p43:FindFirstChild("Torso"));

    if v44 and v44:IsA("BasePart") then
        return v44;
    end;

    return nil;
end;

local function groundUnder(p45: userdata)
    local v46 = p45.PrimaryPart or (p45:FindFirstChild("HumanoidRootPart") or p45:FindFirstChild("Torso"));

    if not (v46 and v46:IsA("BasePart")) then
        v46 = nil;
    end;

    local v47;

    if v46 then
        v47 = v46.Position;
    else
        v47 = p45:GetPivot().Position;
    end;

    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
    RaycastParams_new_ret.FilterDescendantsInstances = {
        p45,
        workspace:FindFirstChild("Players") or p45,
        workspace:FindFirstChild("Ragdolls") or p45,
        workspace.CurrentCamera
    };
    local v48 = workspace:Raycast(v47, Vector3.new(-0, -50, -0), RaycastParams_new_ret);

    if v48 then
        return v48.Position;
    end;

    return v47 - Vector3.new(0, 3, 0);
end;

local function circleCamera(p49: userdata)

    local workspace_CurrentCamera = workspace.CurrentCamera;
    local v50 = p49.PrimaryPart or (p49:FindFirstChild("HumanoidRootPart") or p49:FindFirstChild("Torso"));

    if not (v50 and v50:IsA("BasePart")) then
        v50 = nil;
    end;

    local u51;

    if v50 then
        u51 = v50.Position;
    else
        u51 = p49:GetPivot().Position;
    end;

    local CFrame2 = workspace_CurrentCamera.CFrame;
    local v52 = (CFrame2.Position - u51) * Vector3.new(1, 0, 1);
    local u53 = v52.Magnitude <= 0.01 and 0 or math.atan2(v52.Z, v52.X);
    local PanTime = script_Config.PanTime;
    local u54 = 0;
    workspace_CurrentCamera.CameraType = Enum.CameraType.Scriptable;
    RunService:BindToRenderStep("DeathChoiceCamera", Enum.RenderPriority.Camera.Value + 1, function(p55: number)

        u54 = u54 + p55;

        if u9.IsCutsceneRunning() then
            return;
        end;

        local math_min_ret = math.min(u54 / PanTime, 1);
        local v56;

        if math_min_ret < 1 then
            v56 = PanTime * (math_min_ret ^ 3 - math_min_ret ^ 4 / 2);
        else
            v56 = PanTime / 2 + (u54 - PanTime);
        end;

        local v57 = u53 + v56 * script_Config.CameraSpin;
        local v58 = math.cos(v57) * script_Config.CameraDistance;
        local CameraHeight = script_Config.CameraHeight;
        local v59 = math.sin(v57) * script_Config.CameraDistance;
        local v60 = u51 + Vector3.new(v58, CameraHeight, v59);
        local v61 = (1 - math.cos(math_min_ret * 3.141592653589793)) / 2;
        workspace_CurrentCamera.CameraType = Enum.CameraType.Scriptable;
        workspace_CurrentCamera.CFrame = CFrame2:Lerp(CFrame.lookAt(v60, u51), v61);
    end);
end;

local function releaseBody()

    if u4 then
        u4:Destroy();
        u4 = nil;
    end;

    for _, v in u5 do
        if v.Parent then
            v.LocalTransparencyModifier = 0;
        end;
    end;

    table.clear(u5);
end;

local function freezeBody(u62: userdata)

    if u4 then
        u4:Destroy();
        u4 = nil;
    end;

    for _, v in u5 do
        if v.Parent then
            v.LocalTransparencyModifier = 0;
        end;
    end;

    table.clear(u5);
    local success, result = pcall(function()

        u62.Archivable = true;

        return u62:Clone();
    end);

    if not (success and result) then
        return u62;
    end;

    for _, descendant in result:GetDescendants() do
        if descendant:IsA("BasePart") then
            descendant.Anchored = true;
            descendant.CanCollide = false;
            descendant.CanQuery = false;
            descendant.CanTouch = false;
        elseif descendant:IsA("LuaSourceContainer") or descendant:IsA("Sound") then
            descendant:Destroy();
        end;
    end;

    result.Name = "DeathChoiceBody";
    result.Parent = workspace.CurrentCamera;
    u4 = result;

    for _, descendant in u62:GetDescendants() do
        if descendant:IsA("BasePart") or descendant:IsA("Decal") then
            descendant.LocalTransparencyModifier = 1;
            table.insert(u5, descendant);
        end;
    end;

    return result;
end;

local u63 = nil;

local function countVisible(p64: userdata, u65: number)
    local u66 = 0;

    local function walk(p67: userdata)

        if u65 < u66 or p67:IsA("GuiObject") and not p67.Visible then
            return;
        end;

        u66 = u66 + 1;

        for _, child in p67:GetChildren() do
            walk(child);
        end;
    end;

    walk(p64);

    return u66;
end;

local function copyPiece(p68: userdata)
    local success, result = pcall(p68.Clone, p68);

    if not (success and result) then
        return nil;
    end;

    for _, v in { result, unpack(result:GetDescendants()) } do
        if v:IsA("LuaSourceContainer") then
            v:Destroy();
        else
            local v69 = v;

            for _, v2 in v:GetTags() do
                v69:RemoveTag(v2);
            end;
        end;
    end;

    return result;
end;

local function freezeScreens()

    local v70 = LocalPlayer:FindFirstChildOfClass("PlayerGui");
    local v71 = {};

    if not v70 then
        return v71;
    end;

    for _, child in v70:GetChildren() do
        if child:IsA("ScreenGui") and (child.Enabled and not u3[child.Name]) then
            local v72 = {
                Copy = nil,
                Gui = child,
                Pieces = {}
            };
            table.insert(v71, v72);
            local HudFadeLimit = script_Config.HudFadeLimit;
            local u73 = 0;

            local function u75(p74: userdata)

                if HudFadeLimit < u73 or p74:IsA("GuiObject") and not p74.Visible then
                    return;
                end;

                u73 = u73 + 1;

                for _, child2 in p74:GetChildren() do
                    u75(child2);
                end;
            end;

            u75(child);
            local v76;

            if u73 <= script_Config.HudFadeLimit then
                local v77 = script.HudCopy:Clone();
                v77.Name = child.Name .. "Copy";
                v77.DisplayOrder = child.DisplayOrder;
                v77.IgnoreGuiInset = child.IgnoreGuiInset;
                v77.ScreenInsets = child.ScreenInsets;
                v77.ZIndexBehavior = child.ZIndexBehavior;
                v76 = child;

                for _, child2 in child:GetChildren() do
                    if child2:IsA("GuiObject") and child2.Visible then
                        local v78 = copyPiece(child2);

                        if v78 then
                            v78.Parent = v77;
                            local Pieces = v72.Pieces;
                            local v79 = capture(v78);
                            table.insert(Pieces, v79);
                        end;
                    end;
                end;

                v77.Parent = v70;
                v72.Copy = v77;
            else
                v76 = child;
            end;

            v76.Enabled = false;
        end;
    end;

    return v71;
end;

local function fadePieces(p80: table, u81: number)

    local u82 = script_Config.HudFadeTime * script_Config.HudPieceShare;

    for _, v in p80 do
        for _, v2 in v.Pieces do
            task.delay(Random_new_ret:NextNumber(0, script_Config.HudFadeTime - u82), function()

                fade(v2, u81, u82);
            end);
        end;
    end;
end;

function u9.FreezeHud()

    if u63 then
        return;
    end;

    u63 = freezeScreens();
end;

function u9.ReleaseHud()

    local v83 = u63;
    u63 = nil;

    for _, v in v83 or {} do
        if v.Copy then
            v.Copy:Destroy();
        end;

        local Gui = v.Gui;

        if Gui.Parent and not (u2[Gui.Name] and u9.IsCutsceneRunning()) then
            Gui.Enabled = true;
        end;
    end;
end;

local function hideHud()

    if not u63 then
        u9.FreezeHud();
    end;

    local u84 = u63 or {};
    u63 = nil;
    fadePieces(u84, 1);
    task.delay(script_Config.HudFadeTime, function()

        for _, v in u84 do
            if v.Copy then
                v.Copy:Destroy();
                v.Copy = nil;
            end;
        end;
    end);

    return function(p85: boolean)

        for _, v in u84 do
            if v.Copy then
                v.Copy:Destroy();
                v.Copy = nil;
            end;
        end;

        if p85 then
            task.delay(script_Config.HudReturnDelay, function()

                for _, v in u84 do
                    local Gui = v.Gui;

                    if Gui.Parent and not (u2[Gui.Name] and u9.IsCutsceneRunning()) then
                        Gui.Enabled = true;
                    end;
                end;

                local u86 = freezeScreens();

                for _, v in u86 do
                    for _, v2 in v.Pieces do
                        fade(v2, 1, 0);
                    end;
                end;

                fadePieces(u86, 0);
                task.delay(script_Config.HudFadeTime, function()

                    for _, v in u86 do
                        if v.Copy then
                            v.Copy:Destroy();
                        end;

                        local Gui = v.Gui;

                        if Gui.Parent and not (u2[Gui.Name] and u9.IsCutsceneRunning()) then
                            Gui.Enabled = true;
                        end;
                    end;
                end);
            end);

            return;
        end;

        for _, v in u84 do
            local Gui = v.Gui;

            if Gui.Parent and not (u2[Gui.Name] and u9.IsCutsceneRunning()) then
                Gui.Enabled = true;
            end;
        end;
    end;
end;

local function playMusic(p87: userdata?)

    local Themes = workspace:FindFirstChild("Themes");
    local u88 = {};
    local u89 = nil;
    local u90;

    if p87 or not u9.IsSettingOn("DeathScreenEnabled") then
        u90 = p87;
    else
        local v91;
        v91, u90 = pcall(function()

            return Sounds:PlayTheme("deathLobby", {
                Priority = 1.2,
                Looped = true,
                SoundGroup = Bypass,
                Volume = script_Config.DeathMusicVolume
            });
        end);

        if v91 and (typeof(u90) == "Instance" and u90:IsA("Sound")) then
            u89 = u90;
        else
            u90 = p87;
        end;
    end;

    local u92 = nil;

    local function muffle(p93: userdata)

        if not p93:IsA("Sound") or u88[p93] then
            return;
        end;

        local v94 = script.MusicMuffle:Clone();
        v94.Parent = p93;
        u88[p93] = {
            Speed = p93.PlaybackSpeed,
            Volume = p93.Volume,
            Muffle = v94
        };
        p93.PlaybackSpeed = p93.PlaybackSpeed * script_Config.MusicSpeed;

        if p93 == u90 then
            p93.Volume = script_Config.DeathMusicVolume;
            u92 = p93:GetAttribute("Volume");
            p93:SetAttribute("Volume", script_Config.DeathMusicVolume);
        end;
    end;

    if u90 then
        muffle(u90);
    end;

    if Themes then
        for _, child in Themes:GetChildren() do
            muffle(child);
        end;
    end;

    local u95;

    if Themes then
        u95 = Themes.ChildAdded:Connect(muffle);
    else
        u95 = nil;
    end;

    return function()

        if u95 then
            u95:Disconnect();
        end;

        local v96;

        if LocalPlayer.Character == nil then
            v96 = false;
        else
            v96 = LocalPlayer.Character:HasTag(script_Config.GhostTag);
        end;

        for i, v in u88 do
            if not v96 or i ~= u90 then
                if i.Parent then
                    if math.abs(i.PlaybackSpeed - v.Speed * script_Config.MusicSpeed) < 0.001 then
                        i.PlaybackSpeed = v.Speed;
                    end;

                    if i == u90 then
                        i.Volume = v.Volume;
                        i:SetAttribute("Volume", u92);
                    end;
                end;

                v.Muffle:Destroy();
            end;
        end;

        local u97 = u89;

        if u97 and not v96 then
            TweenService:Create(u97, TweenInfo.new(script_Config.FlashOutTime), {
                Volume = 0
            }):Play();
            task.delay(script_Config.FlashOutTime, function()

                u97:Destroy();
            end);
        end;
    end;
end;

local u98 = { "ParticleEmitter", "Beam", "Trail", "Fire", "Smoke", "Sparkles", "SurfaceGui", "BillboardGui", "Highlight" };

local function kindOf(p99: userdata)

    if p99:IsA("BasePart") or p99:IsA("Decal") then
        return "Local";
    end;

    if p99:IsA("Light") then
        return "Light";
    end;

    for _, v in u98 do
        if p99:IsA(v) then
            return "Switch";
        end;
    end;

    return nil;
end;

local function ownerOf(p100: userdata)
    if p100:IsA("BasePart") then
        return p100;
    end;

    if p100:IsA("Beam") then
        local Attachment0 = p100.Attachment0;

        if Attachment0 then
            Attachment0 = Attachment0.Parent;
        end;

        if Attachment0 and Attachment0:IsA("BasePart") then
            return Attachment0;
        end;
    end;

    return p100:FindFirstAncestorWhichIsA("BasePart");
end;

local u101 = {
    Local = "LocalTransparencyModifier",
    Light = "Brightness",
    Switch = "Enabled"
};

local function isSame(p102, p103)
    if typeof(p102) == "number" and typeof(p103) == "number" then
        return math.abs(p102 - p103) < 0.001;
    end;

    return p102 == p103;
end;

local function setFaded(p104: table, p105: number)

    if p104.Lost or p104.Kind == "Switch" and not p104.Rest then
        return;
    end;

    local Thing = p104.Thing;
    local v106 = u101[p104.Kind];

    if p104.Wrote ~= nil then
        local v107 = Thing[v106];
        local Wrote = p104.Wrote;
        local v108;

        if typeof(v107) == "number" and typeof(Wrote) == "number" then
            v108 = math.abs(v107 - Wrote) < 0.001;
        else
            v108 = v107 == Wrote;
        end;

        if not v108 then
            p104.Lost = true;

            return;
        end;
    end;

    local v109;

    if p104.Kind == "Local" then
        v109 = p104.Rest + (1 - p104.Rest) * p105;
    elseif p104.Kind == "Light" then
        v109 = p104.Rest * (1 - p105);
    else
        v109 = p105 < 0.5;
    end;

    local v110 = Thing[v106];
    local v111;

    if typeof(v110) == "number" and typeof(v109) == "number" then
        v111 = math.abs(v110 - v109) < 0.001;
    else
        v111 = v110 == v109;
    end;

    if not v111 then
        Thing[v106] = v109;

        if v109 == false and p104.Thing:IsA("ParticleEmitter") then
            Thing:Clear();
        end;
    end;

    p104.Wrote = v109;
end;

local function gather(p112: vector, p113: table, p114: (...any) -> ...any)

    local v115 = {
        [workspace.CurrentCamera] = true,
        [workspace.Terrain] = true
    };
    local u116 = {};

    for _, v in p113 do
        u116[v] = true;
    end;

    local function isKept(p117: userdata)

        for i in u116 do
            if p117:IsDescendantOf(i) then
                return true;
            end;
        end;

        return false;
    end;

    local v118 = 0;
    local v119 = {};
    local v120 = {};

    for _, child in workspace:GetChildren() do
        if not v115[child] then
            local Descendants = child:GetDescendants();
            table.insert(Descendants, child);

            for _, v in Descendants do
                v118 = v118 + 1;

                if v118 % 3000 == 0 then
                    task.wait();

                    if p114() then
                        return v119;
                    end;
                end;

                local v121 = kindOf(v);
                local v122;

                if v121 then
                    if v:IsA("BasePart") then
                        v122 = v;
                    elseif v:IsA("Beam") then
                        v122 = v.Attachment0;

                        if v122 then
                            v122 = v122.Parent;
                        end;

                        if not (v122 and v122:IsA("BasePart")) then
                            v122 = v:FindFirstAncestorWhichIsA("BasePart");
                        end;
                    else
                        v122 = v:FindFirstAncestorWhichIsA("BasePart");
                    end;
                else
                    v122 = nil;
                end;

                if v121 and (v122 and v.Parent) then
                    local v123, v124;
                    local v125 = 0;

                    while true do
                        if v125 == 0 then
                            v125 = -1;

                            if v120[v122] == nil then
                                v125 = 5;
                                continue;
                            end;

                            v123 = v;
                            v125 = 1;
                            continue;
                        elseif v125 == 1 then
                            v125 = -1;
                            v124 = v120[v122];

                            if v124 == nil then
                                v125 = 3;
                                continue;
                            end;

                            v125 = 2;
                            continue;
                        elseif v125 == 2 then
                            v125 = -1;

                            if v124 then
                                table.insert(v124.Entries, {
                                    Wrote = nil,
                                    Thing = v123,
                                    Kind = v121,
                                    Rest = v123[u101[v121]]
                                });
                            end;

                            v125 = 4;
                            continue;
                        elseif v125 == 3 then
                            v125 = -1;

                            if (v122.Position - p112).Magnitude - v122.Size.Magnitude / 2 <= script_Config.MapFadeRadius then
                                v124 = {
                                    Amount = 0,
                                    From = 0,
                                    Start = 0,
                                    Entries = {}
                                };
                                v120[v122] = v124;
                                table.insert(v119, v124);
                                v125 = 2;
                                continue;
                            end;

                            v120[v122] = false;
                            v125 = 4;
                            continue;
                        elseif v125 == 4 then
                            v125 = -1;
                            v125 = 6;
                            continue;
                        elseif v125 == 5 then
                            v125 = -1;
                            v123 = v;
                            local v126 = false;

                            for i in u116 do
                                if v122:IsDescendantOf(i) then
                                    v126 = true;
                                    break;
                                end;
                            end;

                            if not v126 then
                                v125 = 1;
                                continue;
                            end;

                            v120[v122] = false;
                            v125 = 6;
                            continue;
                        elseif v125 == 6 then
                            v125 = -1;
                            break;
                        else
                            break;
                        end;
                    end;
                end;
            end;
        end;
    end;

    return v119;
end;

local function fadeGroups(u127: table, u128: number, p129: number, u130: (...any) -> ...any?)

    for _, v in u127 do
        v.From = v.Amount;
        v.Start = Random_new_ret:NextNumber(0, p129);
    end;

    table.sort(u127, function(p131: table, p132: table)
        return p131.Start < p132.Start;
    end);
    local os_clock_ret = os.clock();
    local u133 = {};
    local u134 = 1;
    local u135 = nil;
    u135 = RunService.Heartbeat:Connect(function()

        local v136 = os.clock() - os_clock_ret;

        while u134 <= #u127 and u127[u134].Start <= v136 do
            table.insert(u133, u127[u134]);
            u134 = u134 + 1;
        end;

        for i = #u133, 1, -1 do
            local v137 = u133[i];
            local math_min_ret = math.min((v136 - v137.Start) / script_Config.MapPieceTime, 1);
            v137.Amount = v137.From + (u128 - v137.From) * (1 - math.cos(math_min_ret * 3.141592653589793)) / 2;
            local v138 = i;

            for _, v in v137.Entries do
                if v.Thing.Parent then
                    setFaded(v, v137.Amount);
                end;
            end;

            if math_min_ret >= 1 then
                u133[v138] = u133[#u133];
                u133[#u133] = nil;
            end;
        end;

        if u134 > #u127 and (#u133 == 0 and u135) then
            u135:Disconnect();
            u135 = nil;

            if u130 then
                u130();
            end;
        end;
    end);

    return function()

        if u135 then
            u135:Disconnect();
            u135 = nil;
        end;
    end;
end;

local u139 = nil;

local function darken(u140: vector, u141: table)

    if u139 then
        u139();
    end;

    local workspace_CurrentCamera = workspace.CurrentCamera;
    local u142 = false;
    local u143 = {};
    local u144 = nil;
    local u145 = script.DarkSphere:Clone();
    u145.Size = Vector3.new(1, 1, 1) * script_Config.SphereRadius * 2;
    u145.CFrame = CFrame.new(u140);
    u145.Transparency = 1;
    u145.Parent = workspace_CurrentCamera;
    local v146 = script_Config.MapFadeSpan + script_Config.MapPieceTime;
    TweenService:Create(u145, TweenInfo.new(v146, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
        Transparency = 0
    }):Play();
    local u147 = script.Darken:Clone();
    u147.Parent = workspace_CurrentCamera;
    TweenService:Create(u147, TweenInfo.new(v146), {
        Brightness = script_Config.DarkBrightness,
        Contrast = script_Config.DarkContrast
    }):Play();
    task.spawn(function()

        u143 = gather(u140, u141, function()

            return u142;
        end);

        if not u142 then
            u144 = fadeGroups(u143, 1, script_Config.MapFadeSpan);
        end;
    end);

    local function restoreNow()

        for _, v in u143 do
            v.Amount = 0;

            for _, v2 in v.Entries do
                if v2.Thing.Parent then
                    setFaded(v2, 0);
                end;
            end;
        end;

        u145:Destroy();
        u147:Destroy();
    end;

    return function(p148: boolean)

        u142 = true;

        if u144 then
            u144();
        end;

        if not p148 then
            restoreNow();

            return;
        end;

        local u149 = nil;
        local u150 = false;

        local function finish()

            if u150 then
                return;
            end;

            u150 = true;

            if u149 then
                u149();
            end;

            if u139 == finish then
                u139 = nil;
            end;

            restoreNow();
        end;

        u139 = finish;
        task.delay(script_Config.RiseHold, function()

            if u150 then
                return;
            end;

            local v151 = script_Config.FadeBackSpan + script_Config.MapPieceTime;
            TweenService:Create(u145, TweenInfo.new(v151, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Transparency = 1
            }):Play();
            TweenService:Create(u147, TweenInfo.new(v151), {
                Brightness = 0,
                Contrast = 0
            }):Play();
            u149 = fadeGroups(u143, 0, script_Config.FadeBackSpan, finish);
        end);
    end;
end;

local function startRipples(p152: userdata)

    local v153 = groundUnder(p152);
    local CFrame_new_ret = CFrame.new(v153 + Vector3.new(0, 1, 0) * script_Config.RippleLift);
    local TweenInfo_new_ret = TweenInfo.new(script_Config.RippleTime, script_Config.RippleStyle, Enum.EasingDirection.Out);
    local script_RippleMesh = script.RippleMesh;
    local u154 = 1 - script_RippleMesh.Transparency;
    local u155 = true;
    local u156 = {};

    local function ripple()

        local u157 = script_RippleMesh:Clone();
        u157.CFrame = CFrame_new_ret;
        local u158 = {};

        for _, descendant in u157:GetDescendants() do
            if descendant:IsA("ParticleEmitter") then
                descendant.Enabled = false;
            elseif descendant:IsA("Light") then
                table.insert(u158, {
                    Light = descendant,
                    Brightness = descendant.Brightness
                });
            end;
        end;

        u157.Parent = workspace.CurrentCamera;
        table.insert(u156, u157);

        for _, descendant in u157:GetDescendants() do
            if descendant:IsA("ParticleEmitter") then
                descendant:Emit(1);
            end;
        end;

        local NumberValue = Instance.new("NumberValue");
        NumberValue.Changed:Connect(function(p159: number)

            local math_max_ret = math.max(p159 * script_Config.RippleRange * 2, 0.05);
            u157.Size = Vector3.new(math_max_ret, script_RippleMesh.Size.Y, math_max_ret);
            u157.CFrame = CFrame_new_ret;
            local v160 = (p159 - script_Config.RippleFadeFrom) / math.max(1 - script_Config.RippleFadeFrom, 0.001);
            local math_clamp_ret = math.clamp(v160, 0, 1);
            u157.Transparency = 1 - u154 * (1 - math_clamp_ret);

            for _, v in u158 do
                v.Light.Brightness = v.Brightness * (1 - math_clamp_ret);
            end;
        end);
        local v161 = TweenService:Create(NumberValue, TweenInfo_new_ret, {
            Value = 1
        });
        v161.Completed:Once(function()

            NumberValue:Destroy();
            u157:Destroy();
        end);
        v161:Play();
    end;

    task.spawn(function()

        while u155 do
            ripple();
            task.wait(script_Config.RippleGap);
        end;
    end);

    return function()

        u155 = false;

        for _, v in u156 do
            v:Destroy();
        end;
    end;
end;

function u9.Start(u162: userdata, u163: userdata?)

    local u164 = {};
    local u165 = {};
    local u166 = nil;
    local u167 = nil;
    local u168 = nil;
    local u169 = nil;
    local u170 = {};
    local u171 = false;
    local u172 = not u9.IsSettingOn(script_Config.SequenceSetting);
    local u173 = false;
    local u174 = false;
    local u175 = false;
    local u176 = false;
    local u177 = {};
    local u178 = {};

    local function isGone()

        return u176 or u168 == nil;
    end;

    local function begin()

        if u171 or (u176 or u175) then
            return;
        end;

        u171 = true;

        if not u172 then
            local v179 = u162;
            local CameraSubject = workspace.CurrentCamera.CameraSubject;
            local v180 = CameraSubject and CameraSubject:IsA("Humanoid") and CameraSubject.Parent;

            if v180 and (v180:IsA("Model") and v180 ~= v179) then
                v179 = v180;
            end;

            local v181 = freezeBody(v179);
            local v182 = v181.PrimaryPart or (v181:FindFirstChild("HumanoidRootPart") or v181:FindFirstChild("Torso"));

            if not (v182 and v182:IsA("BasePart")) then
                v182 = nil;
            end;

            circleCamera(v181);
            local v183 = playMusic(u163);
            table.insert(u165, v183);
            local v184;

            if v182 then
                v184 = v182.Position;
            else
                v184 = v181:GetPivot().Position;
            end;

            local v185 = {};
            local v186 = u162;
            local CameraSubject2 = workspace.CurrentCamera.CameraSubject;
            local v187 = CameraSubject2 and CameraSubject2:IsA("Humanoid") and CameraSubject2.Parent;

            if v187 and (v187:IsA("Model") and v187 ~= v186) then
                v186 = v187;
            end;

            v185[1], v185[2] = u162, v186;
            u166 = darken(v184, v185);
            local v188 = startRipples(v181);
            table.insert(u165, v188);
        end;

        local v189 = LocalPlayer:FindFirstChildOfClass("PlayerGui");

        if not v189 then
            return;
        end;

        local v190 = script.DeathChoiceGui:Clone();

        for _, v in { "Vignette", "Flash", unpack(u1) } do
            local v191 = v190:FindFirstChild(v);

            if v191 then
                u177[v] = capture(v191);
                fade(u177[v], 1, 0);

                if v191:IsA("GuiObject") then
                    u178[v] = v191.Position;
                end;
            end;
        end;

        local Title = v190:FindFirstChild("Title");

        if Title and Title:IsA("TextLabel") then
            Title.TextTransparency = 1;
            Title.TextStrokeTransparency = 1;

            for _, child in Title:GetChildren() do
                if child.ClassName == "UIShadow" then
                    child.Transparency = 1;
                end;
            end;
        end;

        v190.Parent = v189;
        u168 = v190;

        if u177.Vignette and not u172 then
            fade(u177.Vignette, 0, script_Config.VignetteTime);
        end;
    end;

    if u172 then
        u9.ReleaseHud();
    else
        u167 = hideHud();
        task.delay(math.max(script_Config.CutsceneDelay, script_Config.HudFadeTime), begin);
    end;

    local function pick(u192: string)

        if u175 or (u176 or not u174) then
            return;
        end;

        u175 = true;
        Sounds:Play(script_Config.PickSound, {
            SoundGroup = Bypass
        });

        for _, v in u1 do
            if v ~= u192 and u177[v] then
                fade(u177[v], 1, script_Config.FadeTime);
            end;
        end;

        if not u172 then
            task.spawn(function()

                local TweenInfo_new_ret = TweenInfo.new(script_Config.TitleSwapTime);

                for _, v in u170 do
                    TweenService:Create(v, TweenInfo_new_ret, {
                        TextTransparency = 1,
                        TextStrokeTransparency = 1
                    }):Play();
                end;

                task.wait(script_Config.TitleSwapTime);
                local v193 = u168 and u168:FindFirstChild("Title");

                if v193 and v193:IsA("TextLabel") and (not u176 and u168 ~= nil) then
                    u170 = typeOut(v193, script_Config.PickText, isGone);
                    task.wait(script_Config.GlyphTime);
                end;

                task.wait(script_Config.PickHold);

                if u176 then
                    return;
                end;

                if u177.Flash then
                    fade(u177.Flash, 0, script_Config.FlashInTime);
                end;

                task.wait(script_Config.FlashInTime);

                if u176 then
                    return;
                end;

                Network:FireServerConnection(script_Config.Remote, "REMOTE_EVENT", u192);

                if v193 then
                    v193 = v193:FindFirstChild("Typed");
                end;

                if v193 then
                    v193:Destroy();
                end;

                for _, v in { "Vignette", unpack(u1) } do
                    if u177[v] then
                        fade(u177[v], 1, 0);
                    end;
                end;

                if u192 == "Ghost" then
                    RunService:UnbindFromRenderStep("DeathChoiceCamera");

                    if u9.IsCutsceneRunning() then
                        return;
                    end;

                    local workspace_CurrentCamera = workspace.CurrentCamera;
                    local Character = LocalPlayer.Character;

                    if Character then
                        Character = Character:FindFirstChildOfClass("Humanoid");
                    end;

                    workspace_CurrentCamera.CameraType = Enum.CameraType.Custom;

                    if Character then
                        workspace_CurrentCamera.CameraSubject = Character;
                    end;
                end;
            end);

            return;
        end;

        Network:FireServerConnection(script_Config.Remote, "REMOTE_EVENT", u192);

        for _, v in u1 do
            if u177[v] then
                fade(u177[v], 1, script_Config.FadeTime);
            end;
        end;
    end;

    local function hookButtons()

        local TweenInfo_new_ret = TweenInfo.new(script_Config.HoverTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

        for _, v in u1 do
            local v194 = u168 and u168:FindFirstChild(v);
            local u195;

            if v194 then
                u195 = v194:FindFirstChildOfClass("UIScale");
            else
                u195 = v194;
            end;

            if v194 and (v194:IsA("GuiButton") and u195) then
                local function grow(p196: boolean)

                    if u174 and not u175 then
                        TweenService:Create(u195, TweenInfo_new_ret, {
                            Scale = not p196 and 1 or script_Config.HoverScale
                        }):Play();

                        if p196 then
                            Sounds:Play(script_Config.HoverSound, {
                                SoundGroup = Bypass
                            });
                        end;
                    end;
                end;

                table.insert(u164, v194.MouseEnter:Connect(function()

                    grow(true);
                end));
                table.insert(u164, v194.MouseLeave:Connect(function()

                    if u174 and not u175 then
                        TweenService:Create(u195, TweenInfo_new_ret, {
                            Scale = 1
                        }):Play();
                    end;
                end));
                table.insert(u164, v194.SelectionGained:Connect(function()

                    grow(true);
                end));
                table.insert(u164, v194.SelectionLost:Connect(function()

                    if u174 and not u175 then
                        TweenService:Create(u195, TweenInfo_new_ret, {
                            Scale = 1
                        }):Play();
                    end;
                end));
                table.insert(u164, v194.Activated:Connect(function()

                    pick(v);
                end));
            end;
        end;
    end;

    return {
        Quick = u172,

        ShowScene = function(p197: table)

            if u173 or u176 then
                return;
            end;

            u173 = true;
            begin();
            task.spawn(function()

                if not u172 then
                    task.wait(script_Config.TitleDelay);
                    local v198 = u168 and u168:FindFirstChild("Title");

                    if u176 or u168 == nil or not (v198 and v198:IsA("TextLabel")) then
                        return;
                    end;

                    u170 = typeOut(v198, script_Config.TitleText, isGone);
                    task.wait(script_Config.GlyphTime + script_Config.ButtonPause);
                end;

                if u176 or u168 == nil then
                    return;
                end;

                local AutoChoice = u9.GetAutoChoice();

                if AutoChoice then
                    u174 = true;
                    pick(AutoChoice);

                    return;
                end;

                hookButtons();
                local TweenInfo_new_ret = TweenInfo.new(script_Config.ButtonTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

                for i, v in u1 do
                    local v199 = u168 and u168:FindFirstChild(v);

                    if v199 and (v199:IsA("GuiObject") and (u177[v] and u178[v])) then
                        v199.Position = u178[v] + UDim2.fromScale(0, script_Config.ButtonSlide);
                        TweenService:Create(v199, TweenInfo_new_ret, {
                            Position = u178[v]
                        }):Play();
                        fade(u177[v], 0, script_Config.ButtonTime);
                    end;

                    if i < #u1 then
                        task.wait(script_Config.ButtonStagger);
                    end;
                end;

                task.wait(script_Config.ButtonTime);

                if u176 or u168 == nil then
                    return;
                end;

                u174 = true;
                u169 = {
                    Behavior = UserInputService.MouseBehavior,
                    Icon = UserInputService.MouseIconEnabled
                };
                table.insert(u164, RunService.RenderStepped:Connect(function()

                    if not u175 then
                        UserInputService.MouseBehavior = Enum.MouseBehavior.Default;
                        UserInputService.MouseIconEnabled = true;
                    end;
                end));

                if UserInputService.GamepadEnabled and u168 then
                    GuiService.SelectedObject = u168:FindFirstChild(u1[1]);
                end;

                local ChoiceTime = script_Config.ChoiceTime;
                local Attribute = LocalPlayer:GetAttribute(script_Config.DeadlineAttribute);

                if typeof(Attribute) == "number" then
                    local v200 = u172 and 0 or script_Config.TitleSwapTime + #script_Config.PickText * script_Config.TypeGap + script_Config.GlyphTime + script_Config.PickHold + script_Config.FlashInTime;
                    local v201 = Attribute - workspace:GetServerTimeNow() - v200 - 1;
                    ChoiceTime = math.clamp(v201, 0, ChoiceTime);
                end;

                local u202 = os.clock() + ChoiceTime;
                local u203 = u168 and u168:FindFirstChild("Timer");
                task.spawn(function()

                    while not (u175 or (u176 or u168 == nil)) do
                        local v204 = u202 - os.clock();

                        if v204 <= 0 then
                            pick(u1[1]);
                            break;
                        end;

                        if u203 and u203:IsA("TextLabel") then
                            u203.Visible = v204 <= script_Config.TimerShowAt;
                            local math_ceil_ret = math.ceil(v204);
                            u203.Text = tostring(math_ceil_ret);
                        end;

                        task.wait(0.1);
                    end;

                    if u203 and u203:IsA("TextLabel") then
                        u203.Visible = false;
                    end;
                end);
            end);
        end,

        Stop = function(p205: table)

            if u176 then
                return;
            end;

            u176 = true;
            releaseBody();

            for _, v in u164 do
                v:Disconnect();
            end;

            for _, v in u165 do
                v();
            end;

            local Character = LocalPlayer.Character;
            local v206;

            if Character == nil then
                v206 = false;
            else
                v206 = Character:HasTag(script_Config.GhostTag);
            end;

            if u166 then
                u166(false);
            end;

            if u167 then
                u167(v206);
            end;

            local u207 = u168;
            u168 = nil;

            if u207 and (u175 and u177.Flash) then
                fade(u177.Flash, 1, script_Config.FlashOutTime);
                task.delay(script_Config.FlashOutTime, function()

                    u207:Destroy();
                end);
            elseif u207 then
                u207:Destroy();
            end;

            if u169 then
                UserInputService.MouseBehavior = u169.Behavior;
                UserInputService.MouseIconEnabled = u169.Icon;
            end;

            RunService:UnbindFromRenderStep("DeathChoiceCamera");

            if u9.IsCutsceneRunning() then
                return;
            end;

            local workspace_CurrentCamera = workspace.CurrentCamera;
            local Character2 = LocalPlayer.Character;

            if Character2 then
                Character2 = Character2:FindFirstChildOfClass("Humanoid");
            end;

            workspace_CurrentCamera.CameraType = Enum.CameraType.Custom;

            if Character2 then
                workspace_CurrentCamera.CameraSubject = Character2;
            end;
        end
    };
end;


return u9
