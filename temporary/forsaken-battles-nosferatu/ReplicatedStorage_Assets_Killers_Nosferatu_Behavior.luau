-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local _ = require(game.ReplicatedStorage.GlobalTypes);
local v1 = {};
local NosBalance = require(game.ReplicatedStorage.Modules.NosBalance);
local l_ReplicatedStorage_0 = game:GetService("ReplicatedStorage");
local l_RunService_0 = game:GetService("RunService");
local l_TweenService_0 = game:GetService("TweenService");
local l_Players_0 = game:GetService("Players");
local _ = game:GetService("Debris");
local _ = game:GetService("Lighting");
local _ = game:GetService("CollectionService");
local l_UserInputService_0 = game:GetService("UserInputService");
local v10 = require(l_ReplicatedStorage_0.Modules.Sounds);
local v11 = require(l_ReplicatedStorage_0.Modules.Actors);
local v12 = require(l_ReplicatedStorage_0.Modules.Ragdolls);
local _ = require(l_ReplicatedStorage_0.Modules.Schematics.Lighting);
local v14 = require(l_ReplicatedStorage_0.Modules.Util);
local v15 = require(l_ReplicatedStorage_0.Systems.Character.Game.Sprinting);
local v16 = require(l_ReplicatedStorage_0.Modules.Hitboxes);
local v17 = require(l_ReplicatedStorage_0.Modules.Misc.Maid);
local v18 = require(l_ReplicatedStorage_0.Modules.Statuses);
local v19 = require(l_ReplicatedStorage_0.Modules.Network);
local v20 = require(l_ReplicatedStorage_0.Modules.AchievementUtil);
local v21 = require(l_ReplicatedStorage_0.Modules.Projectiles);
local _ = math.random;
local l_insert_0 = table.insert;
local _ = table.sort;
local l_wait_0 = task.wait;
local l_spawn_0 = task.spawn;
local l_delay_0 = task.delay;
local _ = coroutine.close;
local v29 = l_RunService_0:IsClient();
local v30 = l_RunService_0:IsServer();
local v31 = l_RunService_0:IsStudio();
local _ = TweenInfo.new(1);
local _ = Random.new();
local _ = TweenInfo.new(0.2);
local v35 = v29 and l_Players_0.LocalPlayer;
local v36 = v29 and workspace.CurrentCamera;
local v37 = TweenInfo.new(0.03, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
local v38 = {
    {
        Text = l_UserInputService_0:GetStringForKeyCode(Enum.KeyCode.W), 
        KeyCode = Enum.KeyCode.W
    }, 
    {
        Text = l_UserInputService_0:GetStringForKeyCode(Enum.KeyCode.A), 
        KeyCode = Enum.KeyCode.A
    }, 
    {
        Text = l_UserInputService_0:GetStringForKeyCode(Enum.KeyCode.S), 
        KeyCode = Enum.KeyCode.S
    }, 
    {
        Text = l_UserInputService_0:GetStringForKeyCode(Enum.KeyCode.D), 
        KeyCode = Enum.KeyCode.D
    }
};
local v39 = {
    {
        Text = "", 
        KeyCode = Enum.KeyCode.DPadDown
    }, 
    {
        Text = "", 
        KeyCode = Enum.KeyCode.DPadRight
    }, 
    {
        Text = "", 
        KeyCode = Enum.KeyCode.DPadUp
    }, 
    {
        Text = "", 
        KeyCode = Enum.KeyCode.DPadLeft
    }
};
local v40 = {
    [Enum.KeyCode.DPadLeft] = "rbxasset://textures/ui/Controls/DefaultController/DPadLeft@3x.png", 
    [Enum.KeyCode.DPadUp] = "rbxasset://textures/ui/Controls/DefaultController/DPadUp@3x.png", 
    [Enum.KeyCode.DPadDown] = "rbxasset://textures/ui/Controls/DefaultController/DPadDown@3x.png", 
    [Enum.KeyCode.DPadRight] = "rbxasset://textures/ui/Controls/DefaultController/DPadRight@3x.png"
};
local function _(v41) --[[ Line: 74 ]] --[[ Name: __displayWarn ]]
    -- upvalues: v31 (copy)
    if v31 then
        warn((("[Nosferatu]: %*"):format(v41)));
    end;
end;
local function _(v43, v44) --[[ Line: 80 ]] --[[ Name: __flRandom ]]
    return v43 + Random.new():NextNumber() * (v44 - v43);
end;
local function _(v46) --[[ Line: 84 ]] --[[ Name: flattenVector ]]
    if v46.Magnitude <= 0.001 then
        return (Vector3.new(0, 0, 0, 0));
    else
        return Vector3.new(v46.X, 0, v46.Z).Unit;
    end;
end;
local function v52(v48) --[[ Line: 92 ]] --[[ Name: __getCharacterMass ]]
    local v49 = 0;
    for _, v51 in ipairs(v48:GetChildren()) do
        if v51:IsA("BasePart") and not v51.Massless then
            v49 = v49 + v51.Mass;
        end;
    end;
    return v49;
end;
local function _(v53, v54, v55) --[[ Line: 103 ]] --[[ Name: changeProp ]]
    if v53[v54] ~= v55 then
        v53[v54] = v55;
    end;
end;
local function _(v57, v58, v59) --[[ Line: 109 ]] --[[ Name: alphaSequence ]]
    v57 = math.clamp(v57, 0, 1);
    if v57 <= 0.001 then
        return ColorSequence.new(v59);
    elseif v57 >= 0.999 then
        return ColorSequence.new(v58);
    else
        return (ColorSequence.new({
            ColorSequenceKeypoint.new(0, v58), 
            ColorSequenceKeypoint.new(v57, v58), 
            ColorSequenceKeypoint.new(v57 + 0.001, v59), 
            ColorSequenceKeypoint.new(1, v59)
        }));
    end;
end;
local function v67(v61, v62, v63, ...) --[[ Line: 136 ]] --[[ Name: __pcallMethod ]]
    local v64 = if ... then {
        ...
    } else nil;
    local l_status_0, l_result_0 = pcall(function() --[[ Line: 138 ]]
        -- upvalues: v63 (copy), v61 (copy), v64 (copy)
        if v63.Behavior[v61] then
            return v63.Behavior[v61](v63.Behavior, v63, if v64 then unpack(v64) else nil);
        else
            return;
        end;
    end);
    if not l_status_0 then
        warn((("[%*]: Failed to call .%*() due to: %*"):format(v62, v61, l_result_0)));
        return;
    else
        return l_result_0;
    end;
end;
local function v71(v68, v69, ...) --[[ Line: 156 ]] --[[ Name: cWait ]]
    -- upvalues: l_RunService_0 (copy)
    local v70 = os.clock();
    while true do
        if os.clock() - v70 < v68 then
            if v69(...) then
                return true;
            else
                l_RunService_0.PostSimulation:Wait();
            end;
        elseif v69(...) then
            return true;
        else
            return false;
        end;
    end;
end;
local function v76(v72, v73) --[[ Line: 170 ]] --[[ Name: __applyStatusesFromDict ]]
    -- upvalues: v18 (copy)
    for v74, v75 in pairs(v73) do
        v18:ApplyStatus(v72, v74, v75);
    end;
end;
local function v81(v77, v78, v79) --[[ Line: 179 ]] --[[ Name: __playSound ]]
    -- upvalues: v14 (copy), v10 (copy)
    local v80 = v14:CopyTable(v79 or {
        PlaybackSpeed = 0.975 + Random.new():NextNumber() * 0.04999999999999993, 
        Volume = 0.35
    });
    v80.Parent = v77.Rig.PrimaryPart;
    return v10:Play(v77.Config.Sounds[v78], v80);
end;
local _ = function(_) --[[ Line: 191 ]] --[[ Name: __getStunValidator ]]
    -- upvalues: v14 (copy)
    return function(v83) --[[ Line: 192 ]]
        -- upvalues: v14 (ref)
        if v14:IsAlive(v83.Rig) and not v83.Rig:GetAttribute("Stunned") then
            return false;
        else
            return true;
        end;
    end;
end;
local function v88(v85) --[[ Line: 197 ]] --[[ Name: clearMovers ]]
    -- upvalues: v14 (copy)
    if not v14:IsAlive(v85 and v85.Rig) then
        return;
    else
        for _, v87 in ipairs(v85.Rig.PrimaryPart:GetChildren()) do
            if v87:IsA("BodyMover") and not v87:GetAttribute("Perm") then
                v87:Destroy();
            end;
        end;
        return;
    end;
end;
local function _(v89, v90, v91) --[[ Line: 207 ]] --[[ Name: createAntiGravity ]]
    -- upvalues: v52 (copy), l_spawn_0 (copy), v14 (copy), l_RunService_0 (copy)
    local l_Humanoid_0 = v89:FindFirstChild("Humanoid");
    if not l_Humanoid_0 then
        return;
    else
        local v93 = os.clock();
        local v94 = Instance.new("BodyForce", v89.PrimaryPart);
        v94.Force = Vector3.new(0, v52(v89) * workspace.Gravity * v90, 0);
        l_spawn_0(function() --[[ Line: 214 ]]
            -- upvalues: v94 (copy), v14 (ref), l_Humanoid_0 (copy), v93 (copy), v91 (copy), l_RunService_0 (ref)
            while v94.Parent and v14:IsAlive(l_Humanoid_0.Parent) and (os.clock() - v93 < 0.5 or l_Humanoid_0.FloorMaterial == Enum.Material.Air) and os.clock() - v93 < (v91 or 1e999) do
                l_RunService_0.Heartbeat:Wait();
            end;
            if v94 then
                v94:Destroy();
            end;
        end);
        return v94;
    end;
end;
local _ = function(_) --[[ Line: 227 ]] --[[ Name: cl_onBloodhookCaught ]]

end;
local function v145(v98) --[[ Line: 231 ]] --[[ Name: cl_bloodhookQTEBegin ]]
    -- upvalues: v35 (copy), v14 (copy), v39 (copy), v38 (copy), l_TweenService_0 (copy), l_spawn_0 (copy), l_UserInputService_0 (copy), l_RunService_0 (copy), l_delay_0 (copy), v10 (copy), v19 (copy), v40 (copy)
    if v98.Meta.ActiveQTE then
        v98.Meta.ActiveQTE:Destroy();
    end;
    local v99 = v35:GetAttribute("Device") or "PC";
    local v100 = v99 == "Mobile";
    local v101 = if not v100 then v14:CopyTable(if v99 == "Console" then v39 else v38) else nil;
    local v102 = if not v100 then {} else nil;
    if v99 == "Console" then
        workspace:SetAttribute("GamepadDisabled", true);
    end;
    if not v100 then
        for _, v104 in ipairs(v101) do
            v102[v104.KeyCode] = true;
        end;
    end;
    local v105 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In);
    local v106 = v98.Config.Uppercut.QTEFrame:Clone();
    v106.Title.TextTransparency = 1;
    l_TweenService_0:Create(v106.Title, v105, {
        TextTransparency = 0
    }):Play();
    for _, v108 in {
        v106.Title.Border, 
        v106.Title.Border.Background, 
        v106.Title.Border.Background.Fill
    } do
        v108.BackgroundTransparency = 1;
        l_TweenService_0:Create(v108, v105, {
            BackgroundTransparency = 0
        }):Play();
    end;
    v106.Title.Border.Background.Fill.Size = UDim2.fromScale(0, 1);
    l_TweenService_0:Create(v106.Title.Border.Background.Fill, v105, {
        Size = UDim2.fromScale(0.8, 1)
    }):Play();
    v106.Parent = v35.PlayerGui.TemporaryUI;
    v98.Meta.ActiveQTE = v106;
    l_spawn_0(function() --[[ Line: 268 ]]
        -- upvalues: v100 (copy), l_UserInputService_0 (ref), v102 (copy), v106 (copy), v35 (ref), v98 (copy), l_RunService_0 (ref), l_TweenService_0 (ref), l_delay_0 (ref), v10 (ref), v19 (ref), v101 (copy), v40 (ref), v99 (copy)
        local v109 = nil;
        local v112 = if v100 then nil else l_UserInputService_0.InputBegan:Connect(function(v110, v111) --[[ Line: 270 ]]
            -- upvalues: v102 (ref), v109 (ref)
            if v111 then
                return;
            elseif not v110.KeyCode or not v102[v110.KeyCode] then
                return;
            else
                v109 = v110;
                return;
            end;
        end);
        local function _() --[[ Line: 276 ]] --[[ Name: guard ]]
            -- upvalues: v106 (ref), v35 (ref), v98 (ref)
            if v106 and v106.Parent == v35.PlayerGui.TemporaryUI and v98 and v98.Meta and v98.Meta.ActiveQTE == v106 then
                return true;
            else
                return false;
            end;
        end;
        v106.Title.Position = if v100 then UDim2.fromScale(0.5, 0.5) else UDim2.fromScale(0.5, 0.25);
        if v35 == v98.Player then
            v106.Title.Text = "Reel it in";
        end;
        local l_Position_0 = v106.Position;
        local v115 = 1;
        local v116 = nil;
        local v117 = nil;
        local v118 = nil;
        local v119 = TweenInfo.new(0.22, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out);
        local v120 = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In);
        v106.PC.Image = "rbxasset://textures/ui/Controls/key_single@3x.png";
        v106.PC.Visible = false;
        task.wait(0.5);
        l_RunService_0:UnbindFromRenderStep("NosUpdateUI");
        l_RunService_0:BindToRenderStep("NosUpdateUI", 1, function() --[[ Line: 299 ]]
            -- upvalues: v106 (ref), l_RunService_0 (ref), v98 (ref), l_TweenService_0 (ref)
            if not v106 or not v106.Parent then
                l_RunService_0:UnbindFromRenderStep("NosUpdateUI");
                return;
            else
                local l_Rig_0 = v98.Rig;
                local v122 = l_Rig_0 and l_Rig_0:GetAttribute("NosPullFavor");
                local v123 = l_Rig_0 and l_Rig_0:GetAttribute("NosPullFavorMax");
                if v122 and v123 then
                    local v124 = math.clamp(v122 / v123 * 0.8, 0, 1);
                    if UDim2.fromScale(v124, 1) ~= v106.Title.Border.Background.Fill then
                        l_TweenService_0:Create(v106.Title.Border.Background.Fill, TweenInfo.new(0.05), {
                            Size = UDim2.fromScale(v124, 1)
                        }):Play();
                    end;
                end;
                return;
            end;
        end);
        while if v106 then v106.Parent == v35.PlayerGui.TemporaryUI and if v98 and v98.Meta then v98.Meta.ActiveQTE == v106 else false else false do
            if v100 then
                local v125 = os.clock();
                local v126 = false;
                local v127 = v106.Mobile:Clone();
                local v128 = l_TweenService_0:Create(v127, v119, {
                    Size = UDim2.fromScale(0.5, 0.5)
                });
                local v129 = l_TweenService_0:Create(v127, v120, {
                    Size = UDim2.fromScale(0, 0)
                });
                v127.Visible = true;
                v127.Name = "ActiveButton";
                v127.Position = UDim2.fromScale(-0.8 + Random.new():NextNumber() * 1.6, -0.8 + Random.new():NextNumber() * 1.6);
                v127.Size = UDim2.fromScale(0.15, 0.15);
                v127.Parent = v106;
                v127.MouseButton1Down:Connect(function() --[[ Line: 330 ]]
                    -- upvalues: v126 (ref)
                    v126 = true;
                end);
                v128:Play();
                l_delay_0(0.22, function() --[[ Line: 335 ]]
                    -- upvalues: v127 (copy), v106 (ref), v129 (copy)
                    if v127.Parent ~= v106 then
                        return;
                    else
                        v129:Play();
                        return;
                    end;
                end);
                while (if v106 then v106.Parent == v35.PlayerGui.TemporaryUI and if v98 and v98.Meta then v98.Meta.ActiveQTE == v106 else false else false) and not v126 and os.clock() - v125 < 1.02 do
                    local l_v106_0 = v106;
                    local l_fromScale_0 = UDim2.fromScale;
                    local v132 = -v115;
                    local v133 = (v132 + Random.new():NextNumber() * (v115 - v132)) / 1200;
                    local v134 = -v115;
                    l_v106_0.Position = l_Position_0 + l_fromScale_0(v133, (v134 + Random.new():NextNumber() * (v115 - v134)) / 1200);
                    v115 = math.max(v115 - l_RunService_0.Heartbeat:Wait() * 7, 1);
                end;
                if v127 then
                    v127:Destroy();
                end;
                if not if v106 then v106.Parent == v35.PlayerGui.TemporaryUI and if v98 and v98.Meta then v98.Meta.ActiveQTE == v106 else false else false then
                    return;
                else
                    v10:Play(v98.Config.Sounds[("QTE%*"):format(v126 and "Succeed" or "Fail")]);
                    v19:FireServerConnection(("%*NosHookQTE"):format(v98.Player.Name), "REMOTE_EVENT", v126);
                    --[[ close >= 11 ]]
                end;
            else
                v109 = nil;
                local v135 = {};
                for _, v137 in ipairs(v101) do
                    if v137 ~= v117 then
                        table.insert(v135, v137);
                    end;
                end;
                local v138 = v117 or v135[math.random(1, #v135)];
                v117 = v135[math.random(1, #v135)];
                v116 = v118 or v106.PC:Clone();
                if v118 ~= v116 then
                    v116.Size = UDim2.fromScale(0, 0);
                    v116.ImageTransparency = 1;
                    v116.TextLabel.TextTransparency = 1;
                end;
                v116.Parent = v106;
                v116.TextLabel.Text = v138.Text;
                v116.Image = if v40[v138.KeyCode] then v40[v138.KeyCode] else v116.Image;
                v116.Visible = true;
                l_TweenService_0:Create(v116, v119, {
                    Size = UDim2.fromScale(0.31, 0.5), 
                    Position = UDim2.fromScale(0.5, 0.748), 
                    ImageTransparency = 0
                }):Play();
                l_TweenService_0:Create(v116.TextLabel, v119, {
                    TextTransparency = 0
                }):Play();
                v118 = v106.PC:Clone();
                v118.Size = UDim2.fromScale(0.1, 0.15);
                v118.Position = UDim2.fromScale(0.9, 0.848);
                v118.ImageTransparency = 1;
                v118.Image = if v40[v117.KeyCode] then v40[v117.KeyCode] else v118.Image;
                v118.TextLabel.TextTransparency = 1;
                v118.TextLabel.Text = v117.Text;
                v118.Parent = v106;
                v118.Visible = true;
                l_TweenService_0:Create(v118, v119, {
                    Size = UDim2.fromScale(0.2, 0.3), 
                    Position = UDim2.fromScale(0.8, 0.848), 
                    ImageTransparency = 0.5
                }):Play();
                l_TweenService_0:Create(v118.TextLabel, v119, {
                    TextTransparency = 0.5
                }):Play();
                while (if v106 then v106.Parent == v35.PlayerGui.TemporaryUI and if v98 and v98.Meta then v98.Meta.ActiveQTE == v106 else false else false) and not v109 do
                    local l_v106_1 = v106;
                    local l_fromScale_1 = UDim2.fromScale;
                    local v141 = -v115;
                    local v142 = (v141 + Random.new():NextNumber() * (v115 - v141)) / 1200;
                    local v143 = -v115;
                    l_v106_1.Position = l_Position_0 + l_fromScale_1(v142, (v143 + Random.new():NextNumber() * (v115 - v143)) / 1200);
                    v115 = math.max(v115 - l_RunService_0.Heartbeat:Wait() * 7, 1);
                end;
                if if v106 then v106.Parent == v35.PlayerGui.TemporaryUI and if v98 and v98.Meta then v98.Meta.ActiveQTE == v106 else false else false then
                    local v144 = v109.KeyCode == v138.KeyCode;
                    if not v144 then
                        v115 = 7;
                    end;
                    l_TweenService_0:Create(v116, v119, {
                        Size = UDim2.fromScale(0, 0), 
                        Position = UDim2.fromScale(0.2, 0.848), 
                        ImageTransparency = 1, 
                        ImageColor3 = if v144 then Color3.new(0, 1, 0) else Color3.new(1, 0, 0)
                    }):Play();
                    l_TweenService_0:Create(v116.TextLabel, v119, {
                        TextTransparency = 1
                    }):Play();
                    game.Debris:AddItem(v116, 0.4);
                    v10:Play(v98.Config.Sounds[("QTE%*"):format(v144 and "Succeed" or "Fail")]);
                    v19:FireServerConnection(("%*NosHookQTE"):format(v98.Player.Name), "REMOTE_EVENT", v144);
                else
                    break;
                end;
            end;
        end;
        l_RunService_0:UnbindFromRenderStep("NosUpdateUI");
        if v99 == "Console" then
            workspace:SetAttribute("GamepadDisabled", false);
        end;
        v112:Disconnect();
    end);
end;
local function _(v146) --[[ Line: 431 ]] --[[ Name: cl_bloodhookQTEEnd ]]
    if v146.Meta.ActiveQTE then
        v146.Meta.ActiveQTE:Destroy();
    end;
end;
local function v153(v148) --[[ Line: 437 ]] --[[ Name: cl_airSlashStop ]]
    -- upvalues: v19 (copy), l_RunService_0 (copy)
    if not v148.State.Slashing then
        return;
    else
        v148.State.DescentStoppers.Slash = nil;
        v148.State.Slashing = false;
        v148.Animations.BatBiteLoop:Stop(0);
        v148.Animations.BatBiteWindup:Stop(0);
        v19:FireServerConnection(("%*NosAirDiveLand"):format(v148.Player.Name), "REMOTE_EVENT");
        l_RunService_0:UnbindFromRenderStep("AirSlash");
        local l_pairs_0 = pairs;
        local v150 = v148.Instances.DiveIndicator or {};
        for _, v152 in l_pairs_0(v150) do
            v152:Destroy();
        end;
        v148.Instances.DiveIndicator = nil;
        return;
    end;
end;
local function v179(v154) --[[ Line: 458 ]] --[[ Name: cl_airSlashBegin ]]
    -- upvalues: v88 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v153 (copy), v37 (copy)
    v88(v154);
    v154.State.DescentStoppers.Slash = true;
    local v155 = os.clock();
    local l_Speed_0 = v154.Config.AscentBite.Speed;
    local l_Humanoid_1 = v154.Rig.Humanoid;
    local v158 = Instance.new("BodyVelocity", v154.Rig.PrimaryPart);
    v158.MaxForce = Vector3.new(10000000, 10000000, 10000000, 0);
    v158.P = 1e999;
    v158.Velocity = Vector3.new(0, 0, 0, 0);
    v154.Animations.BatBiteLoop:Play(0);
    v154.Animations.BatBiteWindup:Play(0, nil, 0.75);
    v154.State.Slashing = true;
    local l_LookVector_0 = workspace.CurrentCamera.CFrame.LookVector;
    local l_Unit_0 = (if l_LookVector_0.Magnitude <= 0.001 then Vector3.new(0, 0, 0, 0) else Vector3.new(l_LookVector_0.X, 0, l_LookVector_0.Z).Unit).Unit;
    l_LookVector_0 = l_Unit_0;
    local v161 = l_Unit_0 - Vector3.new(0, 1, 0, 0);
    local l_DiveIndicator_0 = v154.Instances.DiveIndicator;
    local l_Target_0 = l_DiveIndicator_0.Target;
    local l_AttachmentEnd_0 = l_DiveIndicator_0.AttachmentEnd;
    local v165 = TweenInfo.new(v154.Config.AscentBite.RampupTime + v154.Config.AscentBite.Windup, Enum.EasingStyle.Quad, Enum.EasingDirection.In);
    if l_DiveIndicator_0 and l_DiveIndicator_0.Beam and l_Target_0 then
        l_TweenService_0:Create(l_DiveIndicator_0.Beam, v165, {
            TextureSpeed = l_DiveIndicator_0.Beam.TextureSpeed * 14
        }):Play();
        l_TweenService_0:Create(l_Target_0, v165, {
            Size = l_Target_0.Size * Vector3.new(1, 2.299999952316284, 2.299999952316284, 0)
        }):Play();
    end;
    l_RunService_0:BindToRenderStep("AirSlash", 1, function(v166) --[[ Line: 490 ]]
        -- upvalues: v155 (copy), v154 (copy), l_Humanoid_1 (copy), v158 (copy), v153 (ref), l_LookVector_0 (ref), l_Unit_0 (ref), v161 (ref), l_Speed_0 (copy), l_TweenService_0 (ref), l_Target_0 (copy), v37 (ref), l_AttachmentEnd_0 (copy)
        local v167 = os.clock() - v155;
        if v154.Config.AscentBite.Windup + 0.1 < v167 and (l_Humanoid_1.FloorMaterial ~= Enum.Material.Air or not v158 or v154.Rig.PrimaryPart.Anchored) then
            if v158 then
                v158:Destroy();
            end;
            v153(v154);
            return;
        else
            if v167 < v154.Config.AscentBite.Windup then
                v158.Velocity = Vector3.new(0, 0, 0, 0);
                local l_LookVector_1 = workspace.CurrentCamera.CFrame.LookVector;
                l_LookVector_0 = (if l_LookVector_1.Magnitude <= 0.001 then Vector3.new(0, 0, 0, 0) else Vector3.new(l_LookVector_1.X, 0, l_LookVector_1.Z).Unit).Unit;
                l_Unit_0 = l_LookVector_0;
                v161 = l_LookVector_0 - Vector3.new(0, 1, 0, 0);
            else
                local l_LookVector_2 = workspace.CurrentCamera.CFrame.LookVector;
                l_LookVector_0 = Vector3.new(l_LookVector_2.X, 0, l_LookVector_2.Z).Unit;
                local v170 = l_LookVector_0 - l_Unit_0;
                local l_Magnitude_0 = v170.Magnitude;
                if l_Magnitude_0 > 0 then
                    local v172 = v154.Config.AscentBite.TurnSpeed * v166;
                    if l_Magnitude_0 <= v172 then
                        l_Unit_0 = l_LookVector_0;
                    else
                        l_Unit_0 = l_Unit_0 + v170.Unit * v172;
                    end;
                    l_Unit_0 = l_Unit_0.Unit;
                end;
                v158.Velocity = (Vector3.new(0, -1, 0, 0) + l_Unit_0).Unit * l_Speed_0;
                v161 = v158.Velocity;
            end;
            if v154.Instances.DiveIndicator then
                local l_LookVector_3 = workspace.CurrentCamera.CFrame.LookVector;
                local l_Unit_1 = (if l_LookVector_3.Magnitude <= 0.001 then Vector3.new(0, 0, 0, 0) else Vector3.new(l_LookVector_3.X, 0, l_LookVector_3.Z).Unit).Unit;
                l_LookVector_3 = v161.Unit * 200;
                local l_Position_1 = v154.Rig.PrimaryPart.Position;
                local v176 = workspace:Raycast(l_Position_1, l_LookVector_3, v154.Meta.DiveCollisionParams);
                local v177 = nil;
                local v178 = nil;
                if v176 then
                    v178 = v176.Position;
                    v177 = CFrame.lookAt(v176.Position, v176.Position + v176.Normal, l_Unit_1) * CFrame.Angles(0, 1.5707963267948966, 0) * CFrame.Angles(math.rad(os.clock() * 2000 % 360), 0, 0);
                else
                    v178 = l_Position_1 + l_LookVector_3;
                    v177 = CFrame.lookAt(l_Position_1 + l_LookVector_3, l_Position_1 + l_LookVector_3 + l_Unit_1);
                end;
                l_TweenService_0:Create(l_Target_0, v37, {
                    CFrame = v177
                }):Play();
                l_TweenService_0:Create(l_AttachmentEnd_0, v37, {
                    Position = v178
                }):Play();
            end;
            return;
        end;
    end);
end;
local function v192(v180, v181) --[[ Line: 552 ]] --[[ Name: cl_endFlight ]]
    -- upvalues: v14 (copy), v1 (copy), v88 (copy), l_RunService_0 (copy), v15 (copy), v19 (copy), v179 (copy)
    v180.State.InFlight = false;
    v180.State.RemainingDescent = 5;
    v14:ToggleSprinting("NosFly", true);
    local l_Ascent_0 = v1.Abilities.Ascent;
    local l_Slash_0 = v1.Abilities.Slash;
    local l_Ascent_1 = v180.Behavior.Abilities.Ascent;
    local l_Slash_1 = v180.Behavior.Abilities.Slash;
    local v186 = not l_Ascent_1.CurrentCharges or l_Ascent_1.CurrentCharges > 0;
    l_Ascent_1.Name = l_Ascent_0.Name;
    l_Ascent_1.Icon = l_Ascent_0.Icon;
    l_Ascent_1.ChargesDisabled = true;
    l_Slash_1.Name = l_Slash_0.Name;
    l_Slash_1.Icon = l_Slash_0.Icon;
    v14:ToggleLockForAbilityIcon("Ascent", "NoCharges", not v186);
    v88(v180);
    local _ = v180.Rig:FindFirstChild("Humanoid");
    l_RunService_0:UnbindFromRenderStep("NosFlight");
    v15.StaminaGain = v180.Config.StaminaGain;
    v19:FireServerConnection(("%*NosEndFlight"):format(v180.Player.Name), "REMOTE_EVENT", v181);
    v180.Animations.BatAirLoop:Stop(0);
    v180.Animations.BatFloorLoop:Stop(0);
    v180.Animations.BatStart:Stop(0);
    if v181 then
        v179(v180);
        return;
    else
        local l_pairs_1 = pairs;
        local v189 = v180.Instances.DiveIndicator or {};
        for _, v191 in l_pairs_1(v189) do
            v191:Destroy();
        end;
        v180.Instances.DiveIndicator = nil;
        return;
    end;
end;
local function v248(v193) --[[ Line: 597 ]] --[[ Name: cl_beginFlight ]]
    -- upvalues: v88 (copy), v52 (copy), v14 (copy), v1 (copy), v15 (copy), v35 (copy), l_ReplicatedStorage_0 (copy), l_TweenService_0 (copy), l_RunService_0 (copy), v192 (copy), v37 (copy)
    v193.State.InFlight = true;
    v88(v193);
    local v194 = Instance.new("BodyForce", v193.Rig.PrimaryPart);
    v194.Force = Vector3.new(0, v52(v193.Rig) * workspace.Gravity * 0.5, 0);
    v14:ToggleSprinting("NosFly", false);
    local l_Ascent_2 = v1.Abilities.Ascent;
    local l_Slash_2 = v1.Abilities.Slash;
    local l_Ascent_3 = v193.Behavior.Abilities.Ascent;
    local l_Slash_3 = v193.Behavior.Abilities.Slash;
    if l_Ascent_3.CurrentCharges then
        local _ = l_Ascent_3.CurrentCharges > 0;
    end;
    l_Ascent_3.Name = l_Ascent_2.SpecialName;
    l_Ascent_3.Icon = l_Ascent_2.SpecialIcon;
    l_Ascent_3.ChargesDisabled = true;
    l_Slash_3.Name = l_Slash_2.SpecialName;
    l_Slash_3.Icon = l_Slash_2.SpecialIcon;
    v14:ToggleLockForAbilityIcon("Ascent", "NoCharges", false);
    v15.StaminaGain = 0;
    if not v193.Meta.FlyTutorialFlag then
        v193.Meta.FlyTutorialFlag = true;
        local v200 = v35:GetAttribute("Device") or "PC";
        local v201 = v200 == "PC" and "Space" or v200 == "Console" and "A" or "Sprint";
        v14:CreateWarning("Sk8SprayFail", (("Hold [%*] to float. Release to ascend. Use Slash to perform a diving attack."):format(v201)));
    end;
    local _ = require(game.Players.LocalPlayer.PlayerScripts.PlayerModule.ControlModule);
    local _ = require(l_ReplicatedStorage_0.Systems.Player.Game.SmoothShiftLock);
    local _ = v193.Rig.PrimaryPart;
    local v205 = os.clock();
    local _ = os.clock();
    local l_AscentFlight_0 = v193.Config.AscentFlight;
    v193.HeldAbilities.Ascent = false;
    for _, v209 in pairs(workspace.Players.Survivors:GetChildren()) do
        v14:RevealPlayerAura(v209, l_AscentFlight_0.AuraDuration);
    end;
    v193.Animations.BatStart:Play();
    local v210 = nil;
    local l_v14_SpeedMultiplier_0 = v14:CreateSpeedMultiplier(v193.Rig, 1, "NosFlySlow");
    local _ = l_TweenService_0:Create(l_v14_SpeedMultiplier_0, TweenInfo.new(0.4), {
        Value = 1
    });
    local _ = l_TweenService_0:Create(l_v14_SpeedMultiplier_0, TweenInfo.new(0.1), {
        Value = l_AscentFlight_0.GroundSlowness
    });
    if v193.Instances.DiveIndicator then
        for _, v215 in pairs(v193.Instances.DiveIndicator) do
            v215:Destroy();
        end;
        table.clear(v193.Instances.DiveIndicator);
    end;
    local l_Attachment_0 = Instance.new("Attachment");
    local l_Attachment_1 = Instance.new("Attachment");
    local v218 = v193.Config.DiveIndicatorVFX.Beam:Clone();
    local v219 = v193.Config.DiveIndicatorVFX.EndPoint:Clone();
    local v220 = {
        Size = v219.Size, 
        Transparency = v219.Transparency
    };
    l_Attachment_0.Position = Vector3.new(0, 0, 0, 0);
    l_Attachment_1.Position = Vector3.new(0, 0, 0, 0);
    v219.CFrame = v193.Rig.PrimaryPart.CFrame;
    v219.Transparency = 0.85;
    v219.Size = Vector3.new(0, 0, 0, 0);
    v218.Attachment0 = l_Attachment_0;
    v218.Attachment1 = l_Attachment_1;
    l_Attachment_0.Parent = v193.Rig.PrimaryPart;
    l_Attachment_1.Parent = workspace.Terrain;
    v218.Parent = workspace.Map.Ingame;
    v219.Parent = workspace.Map.Ingame;
    v193.Instances.DiveIndicator = {};
    v193.Instances.DiveIndicator.AttachmentStart = l_Attachment_0;
    v193.Instances.DiveIndicator.AttachmentEnd = l_Attachment_1;
    v193.Instances.DiveIndicator.Beam = v218;
    v193.Instances.DiveIndicator.Target = v219;
    l_TweenService_0:Create(v219, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), v220):Play();
    local v221 = v193.Config.FlightUI:Clone();
    local v222 = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut);
    local v223 = {
        v221, 
        v221.Bar, 
        v221.Title, 
        v221.Bar.Clipping.Top, 
        v221.Bar.TimeRemaining
    };
    local v224 = {};
    local v225 = {};
    local function v230() --[[ Line: 691 ]] --[[ Name: updateFlightUI ]]
        -- upvalues: v205 (copy), l_AscentFlight_0 (copy), v221 (copy)
        local v226 = os.clock() - v205;
        local v227 = math.max(0, l_AscentFlight_0.Duration - v226);
        local v228 = math.clamp(v227 / l_AscentFlight_0.Duration, 0, 1);
        local v229 = math.clamp((2 - v227) / 2, 0, 1) * 255;
        v221.Bar.TimeRemaining.Text = ("%*s"):format((string.format("%2.f", v227)));
        v221.Bar.TimeRemaining.TextColor3 = Color3.fromRGB(255, 255 - v229, 255 - v229);
        v221.Bar.Clipping.Size = UDim2.fromScale(v228, 1);
        v221.Bar.Clipping.Top.Size = UDim2.fromScale(1 / v228, 1);
    end;
    for _, v232 in ipairs(v223) do
        local v233 = nil;
        local v234 = nil;
        if v232:IsA("TextLabel") then
            v233 = {
                TextTransparency = v232.TextTransparency, 
                TextStrokeTransparency = v232.TextStrokeTransparency
            };
            v234 = {
                TextTransparency = 1, 
                TextStrokeTransparency = 1
            };
            v232.TextTransparency = 1;
            v232.TextStrokeTransparency = 1;
        elseif v232:IsA("ImageLabel") then
            v233 = {
                ImageTransparency = v232.ImageTransparency
            };
            v234 = {
                ImageTransparency = 1
            };
            v232.ImageTransparency = 1;
        end;
        local v235 = l_TweenService_0:Create(v232, v222, v233);
        local v236 = l_TweenService_0:Create(v232, v222, v234);
        table.insert(v224, v235);
        table.insert(v225, v236);
        v235:Play();
    end;
    v221.Parent = v35.PlayerGui.TemporaryUI;
    l_RunService_0:BindToRenderStep("NosFlight", 2, function() --[[ Line: 728 ]]
        -- upvalues: v205 (copy), l_AscentFlight_0 (copy), v193 (copy), v194 (copy), v225 (copy), v221 (copy), v192 (ref), v230 (copy), v210 (ref), l_TweenService_0 (ref), v219 (copy), v37 (ref), l_Attachment_1 (copy)
        local v237 = os.clock() - v205;
        if l_AscentFlight_0.Duration < v237 or v237 > 1 and (v193.HeldAbilities.Ascent or v193.HeldAbilities.Slash) then
            v194:Destroy();
            for _, v239 in ipairs(v225) do
                game.Debris:AddItem(v221, 0.65);
                v239:Play();
            end;
            v192(v193, v193.HeldAbilities.Slash and true or false);
            return;
        else
            v230();
            local v240 = v193.Rig.Humanoid.FloorMaterial == Enum.Material.Air;
            if v240 ~= v210 then
                if v240 then
                    v193.Animations.BatAirLoop:Play(0.1);
                    v193.Animations.BatFloorLoop:Stop(0.1);
                else
                    v193.Animations.BatFloorLoop:Play(0.1);
                    v193.Animations.BatAirLoop:Stop(0.1);
                end;
            end;
            v210 = v240;
            local l_LookVector_4 = workspace.CurrentCamera.CFrame.LookVector;
            local l_Unit_2 = (if l_LookVector_4.Magnitude <= 0.001 then Vector3.new(0, 0, 0, 0) else Vector3.new(l_LookVector_4.X, 0, l_LookVector_4.Z).Unit).Unit;
            local v243 = (l_Unit_2 - Vector3.new(0, 1, 0, 0)).Unit * 200;
            local l_Position_2 = v193.Rig.PrimaryPart.Position;
            local v245 = workspace:Raycast(l_Position_2, v243, v193.Meta.DiveCollisionParams);
            local v246 = nil;
            local v247 = nil;
            if v245 then
                v247 = v245.Position;
                v246 = CFrame.lookAt(v245.Position, v245.Position + v245.Normal, l_Unit_2) * CFrame.Angles(0, 1.5707963267948966, 0) * CFrame.Angles(math.rad(os.clock() * 360 % 360), 0, 0);
            else
                v247 = l_Position_2 + v243;
                v246 = CFrame.lookAt(l_Position_2 + v243, l_Position_2 + v243 + l_Unit_2);
            end;
            l_TweenService_0:Create(v219, v37, {
                CFrame = v246
            }):Play();
            l_TweenService_0:Create(l_Attachment_1, v37, {
                Position = v247
            }):Play();
            return;
        end;
    end);
end;
local function v270(v249) --[[ Line: 777 ]] --[[ Name: cl_cataclysmStart ]]
    -- upvalues: v14 (copy), l_ReplicatedStorage_0 (copy), l_RunService_0 (copy)
    v14:ToggleSprinting("Cataclysm", false);
    local v250 = require(game.Players.LocalPlayer.PlayerScripts.PlayerModule.ControlModule);
    local v251 = require(l_ReplicatedStorage_0.Systems.Player.Game.SmoothShiftLock);
    local l_CurrentCamera_0 = workspace.CurrentCamera;
    local l_LookVector_5 = l_CurrentCamera_0.CFrame.LookVector;
    local v254 = if l_LookVector_5.Magnitude <= 0.001 then Vector3.new(0, 0, 0, 0) else Vector3.new(l_LookVector_5.X, 0, l_LookVector_5.Z).Unit;
    local v255 = Vector3.new(0, 0, 0, 0);
    local v256 = os.clock();
    local l_PrimaryPart_1 = v249.Rig.PrimaryPart;
    l_PrimaryPart_1.AssemblyLinearVelocity = l_PrimaryPart_1.AssemblyLinearVelocity + v254 * v249.Rig.Humanoid.WalkSpeed;
    l_RunService_0:BindToRenderStep("NosCataclysm", Enum.RenderPriority.Character.Value + 1, function(v258) --[[ Line: 792 ]]
        -- upvalues: v256 (copy), v14 (ref), v249 (copy), l_RunService_0 (ref), v251 (copy), l_CurrentCamera_0 (copy), v250 (copy), v255 (ref), v254 (ref)
        local v259 = os.clock() - v256;
        if not v14:IsAlive(v249 and v249.Rig) or v249.Config.Spire.Duration < v259 then
            l_RunService_0:UnbindFromRenderStep("NosCataclysm");
            if v249 and v249.Animations then
                v249.Animations.SpireLoop:Stop();
                v249.Animations.SpireEnd:Play();
            end;
            v14:ToggleSprinting("Cataclysm", true);
            return;
        else
            local v260 = if ((not not v251:IsEnabled() or v249.Rig.Head.LocalTransparencyModifier > 0.9) and "Camera" or "Keys") == "Camera" then l_CurrentCamera_0.CFrame.LookVector else l_CurrentCamera_0.CFrame:VectorToWorldSpace(v250:GetMoveVector());
            if v260 and v260.Magnitude > 0.001 then
                v260 = (v260 * Vector3.new(1, 0, 1, 0)).Unit;
                v255 = Vector3.new(v260.X, 0, v260.Z).Unit;
                local l_CFrame_0 = v249.Rig.PrimaryPart.CFrame;
                local l_lookAt_0 = CFrame.lookAt;
                local l_Position_3 = l_CFrame_0.Position;
                local l_Position_4 = l_CFrame_0.Position;
                local l_v254_0 = v254;
                l_lookAt_0 = l_lookAt_0(l_Position_3, l_Position_4 + (if l_v254_0.Magnitude <= 0.001 then Vector3.new(0, 0, 0, 0) else Vector3.new(l_v254_0.X, 0, l_v254_0.Z).Unit).Unit);
                l_Position_3 = v254;
                local v266 = l_lookAt_0.RightVector:Dot(v255);
                l_Position_4 = (-l_lookAt_0.RightVector):Dot(v255);
                l_v254_0 = l_lookAt_0.LookVector:Dot(v255) > 0.999 and 0 or l_Position_4 < v266 and -1 or v266 < l_Position_4 and 1 or 1;
                if (v255 - v254).Magnitude > 0.005 then
                    local v267 = v249.Config.Spire.TurnControl * v258;
                    local v268 = math.acos((math.clamp(l_lookAt_0.LookVector:Dot(v255), -1, 1)));
                    local l_LookVector_6 = (l_lookAt_0 * CFrame.Angles(0, math.min(v268, l_v254_0 * v267), 0)).LookVector;
                    v254 = (if l_LookVector_6.Magnitude <= 0.001 then Vector3.new(0, 0, 0, 0) else Vector3.new(l_LookVector_6.X, 0, l_LookVector_6.Z).Unit).Unit;
                    if v254 ~= v254 then
                        v254 = l_Position_3;
                    end;
                end;
            end;
            v249.Rig.Humanoid:Move(v254);
            return;
        end;
    end);
end;
local function v279(v271) --[[ Line: 850 ]] --[[ Name: cl_ascentDash ]]
    -- upvalues: v88 (copy), l_RunService_0 (copy), v36 (copy), v14 (copy)
    v88(v271);
    v271.State.DescentStoppers.Ascent = true;
    local v272 = os.clock();
    local l_Humanoid_3 = v271.Rig.Humanoid;
    local l_Ascent_4 = v271.Config.Ascent;
    local v275 = Instance.new("BodyVelocity", v271.Rig.PrimaryPart);
    v275.MaxForce = Vector3.new(1, 1, 1, 0) * l_Ascent_4.Force;
    v275.P = 1e999;
    local v276 = Vector3.new(0, 1, 0, 0);
    l_RunService_0:BindToRenderStep("AscentDash", 1, function() --[[ Line: 866 ]]
        -- upvalues: v272 (copy), l_Ascent_4 (copy), v276 (ref), v36 (ref), v14 (ref), l_Humanoid_3 (copy), v271 (copy), v275 (ref), l_RunService_0 (ref)
        local _ = os.clock() - v272 - l_Ascent_4.Length;
        if l_Ascent_4.CanTurn then
            v276 = v36.CFrame.LookVector;
        end;
        if v276 ~= v276 then
            return;
        else
            local v278 = os.clock() - v272;
            if v14:IsAlive(l_Humanoid_3.Parent) and v278 < l_Ascent_4.Length and not v271.State.InFlight and (v278 < 0.5 or l_Humanoid_3.FloorMaterial == Enum.Material.Air) then
                v275.Velocity = v276 * l_Ascent_4.Speed;
                return;
            else
                if v275 then
                    v275:Destroy();
                    v275 = nil;
                end;
                v271.State.DescentStoppers.Ascent = nil;
                l_RunService_0:UnbindFromRenderStep("AscentDash");
                return;
            end;
        end;
    end);
end;
local function _(v280, v281, v282) --[[ Line: 892 ]] --[[ Name: sv_reward ]]
    -- upvalues: v11 (copy)
    v11:IncrementActorStats(v280.Player, {
        Action = v282, 
        RewardType = v281 .. "KillerAction"
    });
end;
local _ = function(v284) --[[ Line: 899 ]] --[[ Name: sv_onHit ]]
    -- upvalues: v18 (copy)
    for v285, _ in v284.Config.Bats.SelfStatuses do
        v18:RemoveStatus(v284.Rig, v285);
    end;
end;
local function v299(v288, v289) --[[ Line: 905 ]] --[[ Name: sv_toggleSurvivorCollisions ]]
    -- upvalues: v31 (copy), v14 (copy)
    if (v288.Cache.CollisionConstraints and true or false) == v289 then
        if v31 then
            warn("[Nosferatu]: sv_survivorCollisions, debounce clause triggered");
        end;
        return;
    elseif v289 then
        v288.Cache.CollisionConstraints = {};
        for _, v291 in workspace.Players.Survivors:GetChildren() do
            if v14:IsAlive(v291) then
                for _, v293 in {
                    v291:FindFirstChild("CollisionHitbox"), 
                    v291.PrimaryPart
                } do
                    if v293 ~= nil then
                        for _, v295 in {
                            v288.Rig.PrimaryPart, 
                            v288.Rig:FindFirstChild("CollisionHitbox")
                        } do
                            if v295 then
                                local v296 = Instance.new("NoCollisionConstraint", v295);
                                v296.Part0 = v295;
                                v296.Part1 = v293;
                                table.insert(v288.Cache.CollisionConstraints, v296);
                            end;
                        end;
                    end;
                end;
            end;
        end;
        return;
    else
        for _, v298 in v288.Cache.CollisionConstraints do
            v298:Destroy();
        end;
        table.clear(v288.Cache.CollisionConstraints);
        v288.Cache.CollisionConstraints = nil;
        return;
    end;
end;
local function v318(v300) --[[ Line: 946 ]] --[[ Name: sv_airSlash ]]
    -- upvalues: v81 (copy), v10 (copy), v19 (copy), l_delay_0 (copy), v16 (copy), v14 (copy), l_TweenService_0 (copy), v67 (copy), v11 (copy), v12 (copy), v76 (copy)
    v81(v300, "AscentBiteStart", {
        Parent = v300.Rig.PrimaryPart
    });
    local v301 = ("%*NosAirDiveLand"):format(v300.Player.Name);
    local v302 = false;
    local v303 = nil;
    local l_AscentBite_0 = v300.Config.AscentBite;
    v10:Play(v300.Config.Sounds.AscentBiteWarning, {
        Volume = 0.8, 
        RollOffMaxDistance = 600, 
        RollOffMinDistance = 50, 
        RollOffMode = Enum.RollOffMode.Linear
    });
    v19:SetConnection(v301, "REMOTE_EVENT", function(v305) --[[ Line: 957 ]]
        -- upvalues: v300 (copy), v303 (ref), v302 (ref)
        if v305 ~= v300.Player then
            v305:Kick("take a shower");
            return;
        elseif v303 then
            return;
        elseif v302 then
            return;
        else
            v302 = true;
            return;
        end;
    end);
    l_delay_0(l_AscentBite_0.Windup - v300.Player:GetNetworkPing(), function() --[[ Line: 974 ]]
        -- upvalues: v81 (ref), v300 (copy), v16 (ref), v302 (ref), v303 (ref), v14 (ref), v19 (ref), v301 (copy), l_TweenService_0 (ref), v67 (ref), v11 (ref), l_AscentBite_0 (copy), v12 (ref), l_delay_0 (ref), v76 (ref)
        local v306 = os.clock();
        local v307 = v81(v300, "AscentBiteLoop", {
            Parent = v300.Rig.PrimaryPart, 
            Looped = true
        });
        local l_v16_Hitbox_0 = v16:CreateHitbox(v300.Player, {
            Size = Vector3.new(7, 3, 7, 0), 
            CFrameOffset = CFrame.new(0, -1.5, -2.5), 
            Damage = 0, 
            Time = 9999, 
            Knockback = 2, 
            ExecuteOnKill = false, 
            HitMultiple = true, 
            Connections = {
                Hit = function(v308, _) --[[ Line: 988 ]] --[[ Name: Hit ]]
                    -- upvalues: v302 (ref), v303 (ref), v14 (ref)
                    if v302 then
                        return;
                    elseif v303 then
                        return;
                    elseif not v14:GetEntityType(v308) then
                        return;
                    else
                        v303 = v308;
                        return;
                    end;
                end
            }
        });
        while v14:IsAlive(v300 and v300.Rig) and not v302 and not v303 do
            task.wait();
        end;
        v19:RemoveConnection(v301, "REMOTE_EVENT");
        if v307 then
            v307:Destroy();
        end;
        if l_v16_Hitbox_0 then
            l_v16_Hitbox_0:Cancel();
        end;
        if not v14:IsAlive(v300 and v300.Rig) then
            return;
        else
            local l_DiveWarnLight_0 = v300.Instances.DiveWarnLight;
            if l_DiveWarnLight_0 then
                l_TweenService_0:Create(l_DiveWarnLight_0, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Range = 0
                }):Play();
                game.Debris:AddItem(l_DiveWarnLight_0, 1);
            end;
            v300.Instances.DiveWarnLight = nil;
            v67("BatDisappear", "Nosferatu", v300);
            if v303 then
                v81(v300, "AscentBiteHit", {
                    Parent = v300.Rig.PrimaryPart
                });
                v11:IncrementActorStats(v300.Player, {
                    Action = "Landed Dive", 
                    RewardType = "RegularKillerAction"
                });
                local v312 = os.clock() - v306;
                local v313 = math.lerp(l_AscentBite_0.MinDamage, l_AscentBite_0.MaxDamage, (math.clamp(v312 / l_AscentBite_0.RampupTime, 0, 1)));
                local l_v14_Actor_0 = v14:GetActor(v303);
                v300:PivotTo(if l_v14_Actor_0 then l_v14_Actor_0:GetPivot() else v303:GetPivot());
                v14:SetUpCutscene(v300.Rig, v303, CFrame.new(0, 0, 0), "NosBite");
                v14:GiveInvincible(v300.Rig, "Bloodsucker", 5);
                local v315 = v14:LoadAnimationFromID(v303, v300.Config.Animations.BatBiteCutscene.Victim, true);
                v315:Play(0.05);
                v315.Priority = Enum.AnimationPriority.Action4;
                v300.Cache.BatBiteAnim.Priority = Enum.AnimationPriority.Action4;
                v300.Cache.BatBiteAnim:Play(0);
                v300.Cache.BatBiteAnim.TimePosition = v315.TimePosition;
                v12.AddProfile(v303, {
                    AnchorDelay = true, 
                    Applied = os.clock() + 100
                });
                task.delay(0.8, function() --[[ Line: 1052 ]]
                    -- upvalues: v16 (ref), v300 (ref), v303 (ref)
                    v16:CreateHitbox(v300.Player, {
                        Size = Vector3.new(4, 4, 4, 0), 
                        CFrame = v303 and v303.PrimaryPart and v303.PrimaryPart.CFrame or v300.Rig.PrimaryPart.CFrame, 
                        Damage = 5, 
                        Time = 0.1, 
                        Knockback = 0, 
                        HitMultiple = true
                    });
                end);
                task.delay(2.25, function() --[[ Line: 1064 ]]
                    -- upvalues: l_AscentBite_0 (ref), v12 (ref), v303 (ref), v300 (ref), v16 (ref), v313 (copy), v14 (ref), v315 (copy)
                    local l_Knockback_0 = l_AscentBite_0.Knockback;
                    v12.AddProfile(v303, {
                        Velocity = 7 * v300.Rig.PrimaryPart.CFrame.LookVector * l_Knockback_0 + Vector3.new(0, l_Knockback_0, 0)
                    });
                    v16:CreateHitbox(v300.Player, {
                        Size = Vector3.new(4, 4, 4, 0), 
                        CFrame = v303 and v303.PrimaryPart and v303.PrimaryPart.CFrame or v300.Rig.PrimaryPart.CFrame, 
                        Damage = v313 - 5, 
                        Time = 0.1, 
                        Knockback = 0, 
                        HitMultiple = true
                    });
                    if v303 and v303:IsDescendantOf(workspace) then
                        local v317 = v300.Rig.PrimaryPart.CFrame.LookVector * l_Knockback_0 + Vector3.new(0, l_Knockback_0, 0);
                        v14:ToggleAnchored(v303, "NosBite", false);
                        v14:RagdollLaunch(v300, v303, v317);
                    end;
                    v14:CreateSpeedMultiplier(v300.Rig, 0.01, "NosBiteCutsceneEndlag", l_AscentBite_0.EndlagHit, true);
                    v315:Stop();
                    task.delay(l_AscentBite_0.EndlagHit, function() --[[ Line: 1090 ]]
                        -- upvalues: v300 (ref), v14 (ref)
                        v300.AbilitiesDisabled = false;
                        v14:ToggleAnchored(v300.Rig, "NosBite", false);
                    end);
                end);
                return;
            elseif v302 then
                v81(v300, "AscentBiteMiss", {
                    Parent = v300.Rig.PrimaryPart
                });
                l_delay_0(l_AscentBite_0.EndlagMiss, function() --[[ Line: 1099 ]]
                    -- upvalues: v300 (ref)
                    v300.AbilitiesDisabled = false;
                end);
                v76(v300.Rig, l_AscentBite_0.MissedStatuses);
                v14:ApplyDamage(v300.Rig, 20);
                return;
            else
                warn("Something has gone terribly wrong here");
                return;
            end;
        end;
    end);
end;
local function v321(v319) --[[ Line: 1110 ]] --[[ Name: sv_beginFlight ]]
    -- upvalues: v67 (copy), v81 (copy), v14 (copy)
    v67("BatAppear", "Nosferatu", v319);
    v81(v319, "AscentTransform", {
        Parent = v319.Rig.PrimaryPart
    });
    v319.Meta.FlightSound = v81(v319, "AscentFlyLoop", {
        Looped = true
    });
    v319.State.InFlight = true;
    v14:CreateSpeedMultiplier(v319.Rig, v319.Config.AscentFlight.Speed, "NosFlying");
    v14:GiveInvincible(v319.Rig, "NosFlight");
    v319.Rig:SetAttribute("ForcedMinChaseDistance", 60);
    v319.Rig:SetAttribute("ForcedMaxChaseDistance", 50);
    local v320 = v319 and v319.Rig;
    if v320 then
        v320:SetAttribute("AnimationsDisabled", true);
        v320:SetAttribute("AnimationsExtraDisabled", true);
        v320:SetAttribute("UsingItemsDisabled", true);
    end;
end;
local function v326(v322, v323) --[[ Line: 1129 ]] --[[ Name: sv_endFlight ]]
    -- upvalues: v14 (copy), l_TweenService_0 (copy), v18 (copy), v81 (copy), v318 (copy), v67 (copy), v76 (copy)
    v14:CreateSpeedMultiplier(v322.Rig, 10, "NosFlying", 0);
    if v322.Meta.FlightSound then
        l_TweenService_0:Create(v322.Meta.FlightSound, TweenInfo.new(0.3), {
            Volume = 0
        }):Play();
        game.Debris:AddItem(v322.Meta.FlightSound, 1);
        v322.Meta.FlightSound = nil;
    end;
    v18:RemoveStatus(v322.Rig, "Undetectable");
    v81(v322, "AscentDetransform");
    v322.State.InFlight = false;
    v14:RemoveInvincible(v322.Rig, "NosFlight");
    if v323 then
        v318(v322);
    else
        local l_DiveWarnLight_1 = v322.Instances.DiveWarnLight;
        if l_DiveWarnLight_1 then
            l_TweenService_0:Create(l_DiveWarnLight_1, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Range = 0
            }):Play();
            game.Debris:AddItem(l_DiveWarnLight_1, 1);
        end;
        v322.Instances.DiveWarnLight = nil;
        v67("BatDisappear", "Nosferatu", v322);
        v76(v322.Rig, v322.Config.AscentFlight.ExitStatuses or v322.Config.AscentBite.MissedStatuses);
        task.delay(v322.Config.AscentFlight.Endlag, function() --[[ Line: 1156 ]]
            -- upvalues: v322 (copy)
            v322.AbilitiesDisabled = false;
        end);
    end;
    local v325 = v322 and v322.Rig;
    if v325 then
        v325:SetAttribute("AnimationsDisabled", nil);
        v325:SetAttribute("AnimationsExtraDisabled", nil);
        v325:SetAttribute("UsingItemsDisabled", nil);
    end;
    v322.Rig:SetAttribute("ForcedMinChaseDistance", nil);
    v322.Rig:SetAttribute("ForcedMaxChaseDistance", nil);
end;
v1.OnIntroduction = function(_, _, _, v330) --[[ Line: 1171 ]] --[[ Name: OnIntroduction ]]
    -- upvalues: l_Players_0 (copy), l_TweenService_0 (copy)
    l_Players_0.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
    local v331 = workspace.Misc:WaitForChild("KillerCutsceneBackground", 3);
    if not v331 then
        warn((("[%*]: No killer background??"):format((script:GetFullName()))));
    end;
    task.delay(1.66, function() --[[ Line: 1178 ]]
        -- upvalues: v331 (copy), l_TweenService_0 (ref)
        local v332 = v331 and v331:FindFirstChild("thechairthatmoves");
        if not v332 and not v332.PrimaryPart then
            warn((("[%*]: No chair here??"):format((script:GetFullName()))));
            return;
        else
            l_TweenService_0:Create(v332.PrimaryPart, TweenInfo.new(0.39, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                CFrame = CFrame.new(v332.PrimaryPart.Position + Vector3.new(4.570000171661377, 0, 1.7100000381469727, 0)) * CFrame.Angles(0, 2.792526803190927, 0)
            }):Play();
            return;
        end;
    end);
    workspace.CurrentCamera.FieldOfView = 20;
    task.delay(v330, function() --[[ Line: 1193 ]]
        -- upvalues: l_Players_0 (ref)
        l_Players_0.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
    end);
end;
v1.OnVictory = function(_, v334, v335, _, _) --[[ Line: 1198 ]] --[[ Name: OnVictory ]]
    -- upvalues: l_Players_0 (copy), v14 (copy)
    if v334 == "Start" then
        l_Players_0.LocalPlayer:SetAttribute("FOVMultipliersDisabled", true);
        workspace.CurrentCamera.FieldOfView = 30;
        task.spawn(function() --[[ Line: 1203 ]]
            -- upvalues: v335 (copy), v14 (ref)
            local v338 = os.clock();
            local v339 = workspace.Misc:WaitForChild("KillerCutsceneBackground", 5);
            if v339 and v339.PrimaryPart then
                local v340 = v335.Config.OutroDummy:Clone();
                v340.Name = "OutroVictim";
                v340.PrimaryPart.Anchored = true;
                v340:SetPrimaryPartCFrame(v339.PrimaryPart.CFrame);
                v340.Parent = v339;
                local v341 = v14:LoadAnimationFromID(v340, "rbxassetid://87217677629870", true);
                v341:Play(0);
                v341.TimePosition = os.clock() - v338;
                v341.Stopped:Once(function() --[[ Line: 1218 ]]
                    -- upvalues: v340 (copy)
                    for _, v343 in ipairs(v340:GetDescendants()) do
                        if v343:IsA("BasePart") then
                            v343.Anchored = true;
                        end;
                    end;
                end);
                local v344 = false;
                for _, v346 in ipairs({
                    "Shirt", 
                    "Pants", 
                    "Accessory", 
                    "Hat"
                }) do
                    if v340:FindFirstChildOfClass(v346) then
                        v344 = true;
                        break;
                    end;
                end;
                if not v344 then
                    pcall(function() --[[ Line: 1231 ]]
                        -- upvalues: v335 (ref), v340 (copy)
                        local l_HumanoidDescriptionFromUserId_0 = game.Players:GetHumanoidDescriptionFromUserId(v335.Player.UserId);
                        v340.Humanoid:ApplyDescription(l_HumanoidDescriptionFromUserId_0, Enum.AssetTypeVerification.Always);
                    end);
                end;
            end;
        end);
        return;
    else
        if v334 == "End" then
            l_Players_0.LocalPlayer:SetAttribute("FOVMultipliersDisabled", nil);
        end;
        return;
    end;
end;
v1.Created = function(_, v349) --[[ Line: 1243 ]] --[[ Name: Created ]]
    -- upvalues: v17 (copy), v30 (copy), v14 (copy), l_insert_0 (copy), v19 (copy), v326 (copy), l_RunService_0 (copy), v52 (copy), v35 (copy), l_UserInputService_0 (copy), v15 (copy), v81 (copy), v279 (copy), v248 (copy), v179 (copy), v145 (copy), v270 (copy)
    v349.Maid = v17.new();
    v349.Meta = {};
    v349.Instances = {};
    v349.State = {};
    v349.NetworkConnections = {};
    v349.ConnectionDictionary = {};
    v349.State.InFlight = false;
    v349.State.RemainingDescent = 5;
    v349.State.DescentActive = false;
    v349.State.DescentStoppers = {};
    v349.State.Slashing = false;
    v349.State.Blood = 1;
    v349.Meta.Tags = {};
    v349.Meta.Tags.Puddle = ("%*_NOS_PUDDLE"):format(v349.Player.Name);
    v349.Rig:SetAttribute("Blood", 1);
    v349.Rig:SetAttribute("FootstepsMuted", true);
    if v30 then
        v349.Meta.ServerObjects = {};
        v349.Meta.ServerObjects.Puddles = {};
        v349.Cache = v349.Cache or {};
        v349.Cache.BatBiteAnim = v14:LoadAnimationFromID(v349.Rig, v349.Config.Animations.BatBiteCutscene.Killer);
        v349:SetCooldownOf("Ascent", v349.Config.Ascent.InitialCooldown);
        v349.Rig:SetAttribute("Airborne", true);
        local _ = v349.Rig:WaitForChild("Humanoid", 2);
        l_insert_0(v349.NetworkConnections, {
            ("%*NosEndFlight"):format(v349.Player.Name), 
            "REMOTE_EVENT"
        });
        v19:SetConnection(("%*NosEndFlight"):format(v349.Player.Name), "REMOTE_EVENT", function(v351, v352) --[[ Line: 1281 ]]
            -- upvalues: v349 (copy), v326 (ref)
            if v351 ~= v349.Player then
                v351:Kick("b");
            end;
            v326(v349, v352);
        end);
        return;
    else
        v349.Meta.ClientObjects = {};
        local v353 = game.Players.LocalPlayer == v349.Player;
        l_insert_0(v349.NetworkConnections, {
            ("%*NosEndQTE"):format(v349.Player.Name), 
            "REMOTE_EVENT"
        });
        v19:SetConnection(("%*NosEndQTE"):format(v349.Player.Name), "REMOTE_EVENT", function(_) --[[ Line: 1295 ]]
            -- upvalues: v353 (copy), v349 (copy)
            if v353 then
                v349.Animations.UppercutWinner:Play();
                v349.Animations.UppercutPullingLoop:Stop();
            end;
            local l_v349_0 = v349;
            if l_v349_0.Meta.ActiveQTE then
                l_v349_0.Meta.ActiveQTE:Destroy();
            end;
        end);
        l_insert_0(v349.NetworkConnections, {
            ("%*NosHookThrow"):format(v349.Player.Name), 
            "REMOTE_EVENT"
        });
        v19:SetConnection(("%*NosHookThrow"):format(v349.Player.Name), "REMOTE_EVENT", function(v356) --[[ Line: 1305 ]]
            -- upvalues: v353 (copy), v349 (copy), v14 (ref), l_RunService_0 (ref)
            if v353 then
                local v357 = os.clock();
                local v358 = CFrame.lookAt(v349.Rig.PrimaryPart.Position, v349.Rig.PrimaryPart.Position + v356);
                v14:GiveStackableAttribute(v349.Rig, "DisableShiftLockMovement", "NosHook");
                l_RunService_0:BindToRenderStep("NosHookLook", 1, function() --[[ Line: 1310 ]]
                    -- upvalues: v357 (copy), v349 (ref), l_RunService_0 (ref), v14 (ref), v358 (copy)
                    if os.clock() - v357 > v349.Config.Uppercut.ProjectileLifetime * 2 + 0.1 then
                        l_RunService_0:UnbindFromRenderStep("NosHookLook");
                        v14:RemoveStackableAttribute(v349.Rig, "DisableShiftLockMovement", "NosHook");
                        return;
                    else
                        v349.Rig.PrimaryPart.CFrame = v358;
                        return;
                    end;
                end);
            end;
        end);
        if v353 then
            local v359 = 0;
            local _ = v52(v349.Rig);
            local l_BodyVelocity_0 = Instance.new("BodyVelocity");
            l_BodyVelocity_0.MaxForce = Vector3.new(0, 10000000000, 0, 0);
            l_BodyVelocity_0:SetAttribute("Perm", true);
            l_BodyVelocity_0.Name = "DarkDescent";
            table.insert(v349.Instances, l_BodyVelocity_0);
            local v362 = v35:GetAttribute("Device") or "PC";
            local _ = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);
            local v364 = false;
            local v365 = false;
            local function _() --[[ Line: 1337 ]] --[[ Name: getFloatBindIsDown ]]
                -- upvalues: l_UserInputService_0 (ref), v365 (ref)
                return l_UserInputService_0:IsKeyDown(Enum.KeyCode.Space) or l_UserInputService_0:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA) or v365;
            end;
            if v362 == "Mobile" then
                v349.ConnectionDictionary.TrickStartInput = v15.MobileButton.MouseButton1Down:Connect(function() --[[ Line: 1342 ]]
                    -- upvalues: v365 (ref)
                    v365 = true;
                end);
                v349.ConnectionDictionary.TrickEndInput = v15.MobileButton.MouseButton1Up:Connect(function() --[[ Line: 1345 ]]
                    -- upvalues: v365 (ref)
                    v365 = false;
                end);
            end;
            v349.Meta.DiveCollisionParams = RaycastParams.new();
            v349.Meta.DiveCollisionParams.FilterType = Enum.RaycastFilterType.Exclude;
            v349.Meta.DiveCollisionParams.CollisionGroup = "Killers";
            v349.Meta.DiveCollisionParams.FilterDescendantsInstances = {
                workspace.Players
            };
            v349.Meta.DiveCollisionParams.RespectCanCollide = true;
            v349.ConnectionDictionary.UpdateUI = l_RunService_0.RenderStepped:Connect(function(v367) --[[ Line: 1356 ]]
                -- upvalues: v349 (copy), v364 (ref), l_UserInputService_0 (ref), v365 (ref), l_BodyVelocity_0 (copy), v359 (ref), v81 (ref)
                v349.State.Blood = v349.Rig:GetAttribute("Blood") or 0;
                v364 = l_UserInputService_0:IsKeyDown(Enum.KeyCode.Space) or l_UserInputService_0:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA) or v365;
                if not next(v349.State.DescentStoppers) and v364 and v349.State.InFlight then
                    if not v349.State.DescentActive then
                        l_BodyVelocity_0.Velocity = v349.Rig.PrimaryPart.AssemblyLinearVelocity;
                        v359 = os.clock();
                    end;
                    v349.State.DescentActive = true;
                    l_BodyVelocity_0.Parent = v349.Rig.Torso;
                    local v368 = 5 - v349.State.RemainingDescent;
                    local v369 = math.clamp(v368 - 1, 0, 1) * -15;
                    local l_Velocity_0 = l_BodyVelocity_0.Velocity;
                    local v371 = v349.State.InFlight and 0.002 or 0.005 + v368 / 3000;
                    l_BodyVelocity_0.Velocity = Vector3.new(l_Velocity_0.X, math.lerp(l_Velocity_0.Y, v369, 1 - v371 ^ v367), l_Velocity_0.Z);
                    local l_State_0 = v349.State;
                    l_State_0.RemainingDescent = l_State_0.RemainingDescent - v367;
                else
                    if v349.State.DescentActive and v349.State.InFlight then
                        local l_AssemblyLinearVelocity_0 = v349.Rig.PrimaryPart.AssemblyLinearVelocity;
                        v349.Rig.PrimaryPart.AssemblyLinearVelocity = Vector3.new(l_AssemblyLinearVelocity_0.X, v349.Config.AscentFlight.FlapForce, l_AssemblyLinearVelocity_0.Z);
                        v349.State.RemainingDescent = 5;
                        v81(v349, "AscentWingFlap");
                    end;
                    v349.State.DescentActive = false;
                    l_BodyVelocity_0.Parent = nil;
                end;
                if v349.Rig.Humanoid.FloorMaterial ~= Enum.Material.Air then
                    v349.State.RemainingDescent = 5;
                end;
            end);
            l_insert_0(v349.NetworkConnections, {
                "UpdateAirborneStatus", 
                "REMOTE_EVENT"
            });
            v19:SetConnection("UpdateAirborneStatus", "REMOTE_EVENT", function(v374) --[[ Line: 1396 ]]
                -- upvalues: v349 (copy)
                if v349.State.IsAirborne == v374 then
                    return;
                else
                    v349.State.IsAirborne = v374;
                    return;
                end;
            end);
            l_insert_0(v349.NetworkConnections, {
                "NosAscentReceived", 
                "REMOTE_EVENT"
            });
            v19:SetConnection("NosAscentReceived", "REMOTE_EVENT", function() --[[ Line: 1405 ]]
                -- upvalues: v279 (ref), v349 (copy)
                v279(v349);
            end);
            l_insert_0(v349.NetworkConnections, {
                "NosAscentFlight", 
                "REMOTE_EVENT"
            });
            v19:SetConnection("NosAscentFlight", "REMOTE_EVENT", function() --[[ Line: 1410 ]]
                -- upvalues: v248 (ref), v349 (copy)
                v248(v349);
            end);
            l_insert_0(v349.NetworkConnections, {
                "NosAirSlash", 
                "REMOTE_EVENT"
            });
            v19:SetConnection("NosAirSlash", "REMOTE_EVENT", function() --[[ Line: 1415 ]]
                -- upvalues: v179 (ref), v349 (copy)
                v179(v349);
            end);
            l_insert_0(v349.NetworkConnections, {
                "NosHookCaught", 
                "REMOTE_EVENT"
            });
            v19:SetConnection("NosHookCaught", "REMOTE_EVENT", function(v375) --[[ Line: 1420 ]]
                -- upvalues: v349 (copy), v145 (ref)
                v349.Animations.Uppercut:Stop();
                v349.Animations.UppercutPullingLoop:Play();
                if v375 then
                    v145(v349);
                end;
                local _ = v349;
            end);
            l_insert_0(v349.NetworkConnections, {
                "NosCataclysmStart", 
                "REMOTE_EVENT"
            });
            v19:SetConnection("NosCataclysmStart", "REMOTE_EVENT", function() --[[ Line: 1432 ]]
                -- upvalues: v270 (ref), v349 (copy)
                v270(v349);
            end);
            l_insert_0(v349.NetworkConnections, {
                "SetAbilityName", 
                "REMOTE_EVENT"
            });
            v19:SetConnection("SetAbilityName", "REMOTE_EVENT", function(v377, v378) --[[ Line: 1437 ]]
                -- upvalues: v349 (copy)
                local v379 = v349.Behavior.Abilities[v377];
                if v379 then
                    v379.Name = v378;
                end;
            end);
            return;
        else
            l_insert_0(v349.NetworkConnections, {
                ("%*NosHookCaught"):format(v349.Player.Name), 
                "REMOTE_EVENT"
            });
            v19:SetConnection(("%*NosHookCaught"):format(v349.Player.Name), "REMOTE_EVENT", function() --[[ Line: 1445 ]]
                -- upvalues: v145 (ref), v349 (copy)
                v145(v349);
            end);
            return;
        end;
    end;
end;
v1.ActorCreatedPost = function(_, v381) --[[ Line: 1453 ]] --[[ Name: ActorCreatedPost ]]
    -- upvalues: v30 (copy), v14 (copy)
    if v30 then
        return;
    else
        local l_CustomBatRig_0 = v381.Config.CustomBatRig;
        if l_CustomBatRig_0 then
            local l_FirstChild_0 = v381.Rig:FindFirstChild(l_CustomBatRig_0);
            local v384 = l_FirstChild_0 and l_FirstChild_0:FindFirstChildWhichIsA("AnimationController");
            local v385 = v384 and v384:FindFirstChildWhichIsA("Animator");
            if l_FirstChild_0 and v384 and v385 then
                for _, v387 in v381.Config.CustomBatRigAnimations do
                    local v388 = v14:LoadAnimationFromID(l_FirstChild_0, v381.Config.Animations[v387]);
                    v381.Animations[v387] = v388;
                end;
            end;
        end;
        return;
    end;
end;
v1.Destroyed = function(_, v390) --[[ Line: 1472 ]] --[[ Name: Destroyed ]]
    -- upvalues: v30 (copy), v31 (copy), v19 (copy), v35 (copy), l_RunService_0 (copy)
    v390.Maid:Destroy();
    local v391 = ("%* | Destroyed Maid!"):format(v30 and "SERVER" or "CLIENT");
    if v31 then
        warn((("[Nosferatu]: %*"):format(v391)));
    end;
    for v392, v393 in v390.ConnectionDictionary do
        local v394 = ("%* | Disconnected connection: %*"):format(v30 and "SERVER" or "CLIENT", v393);
        if v31 then
            warn((("[Nosferatu]: %*"):format(v394)));
        end;
        v393:Disconnect();
        v390.ConnectionDictionary[v392] = nil;
    end;
    for v395, v396 in v390.NetworkConnections do
        local v397 = ("%* | Disconnected network connection: %*/%*"):format(v30 and "SERVER" or "CLIENT", v396[2], v396[1]);
        if v31 then
            warn((("[Nosferatu]: %*"):format(v397)));
        end;
        v19:RemoveConnection(v396[1], v396[2]);
        v390.NetworkConnections[v395] = nil;
    end;
    v391 = function(v398) --[[ Line: 1489 ]] --[[ Name: destroyAll ]]
        -- upvalues: v391 (copy)
        for _, v400 in pairs(v398) do
            if typeof(v400) == "table" then
                v391(v400);
            else
                v400:Destroy();
            end;
        end;
    end;
    v391(v390.Instances);
    table.clear(v390.Instances);
    if v30 then
        for _, v402 in ipairs(v390.Meta.ServerObjects.Puddles) do
            v402:Destroy();
        end;
        return;
    else
        if v390.Player == v35 then
            l_RunService_0:UnbindFromRenderStep("NosFlight");
            l_RunService_0:UnbindFromRenderStep("AirSlash");
        end;
        return;
    end;
end;
v1.OnExecution = function(_, v404, v405) --[[ Line: 1514 ]] --[[ Name: OnExecution ]]
    -- upvalues: l_delay_0 (copy), v12 (copy)
    if not v404.Rig then
        return;
    else
        local v406 = v404.Rig.PrimaryPart.CFrame.LookVector * 100 + Vector3.new(0, 80, 0, 0);
        l_delay_0(1.58, function() --[[ Line: 1522 ]]
            -- upvalues: v12 (ref), v405 (copy), v406 (copy)
            v12.AddProfile(v405, {
                Velocity = v406, 
                KillEffects = {
                    Decapitate = true
                }
            });
            local l_Humanoid_4 = v405:FindFirstChildOfClass("Humanoid");
            if l_Humanoid_4 then
                l_Humanoid_4.BreakJointsOnDeath = false;
                l_Humanoid_4.Health = 0;
            end;
        end);
        return;
    end;
end;
v1.BatAppear = function(_, v409) --[[ Line: 1538 ]] --[[ Name: BatAppear ]]
    -- upvalues: v29 (copy), v18 (copy), l_TweenService_0 (copy)
    if v29 then
        return;
    else
        local l_BatTransform_0 = v409.Rig.PrimaryPart:FindFirstChild("BatTransform");
        if l_BatTransform_0 == nil then
            l_BatTransform_0 = v409.Config.BatTransform:Clone();
            l_BatTransform_0.Parent = v409.Rig.PrimaryPart;
        end;
        for _, v412 in (l_BatTransform_0:GetChildren()) do
            v412:Emit(v412:GetAttribute("EmitCount") or 1);
        end;
        v18:RemoveStatus(v409.Rig, "Invisibility");
        v409.Rig:SetAttribute("InvisibilityDisabled", true);
        local v413 = v409.Config.DiveWarningLight:Clone();
        v413.Parent = v409.Rig.PrimaryPart;
        v413.Range = 0;
        v409.Instances.DiveWarnLight = v413;
        l_TweenService_0:Create(v413, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Range = 15
        }):Play();
        local function _(v414) --[[ Line: 1562 ]] --[[ Name: isTheBat ]]
            local v415 = false;
            if v414.Name == "Bat" then
                v415 = v414:IsA("BasePart");
            end;
            return v415;
        end;
        if not v409.Cache.BatTransparencyData then
            v409.Cache.BatTransparencyData = {};
            for _, v418 in ipairs(v409.Rig:GetDescendants()) do
                if v418:IsA("BasePart") or v418:IsA("Decal") then
                    local v419 = false;
                    if v418.Name == "Bat" then
                        v419 = v418:IsA("BasePart");
                    end;
                    if v419 then
                        v409.Cache.BatTransparencyData[v418] = 1;
                        v418.Transparency = 0;
                    else
                        v409.Cache.BatTransparencyData[v418] = v418.Transparency;
                        v418.Transparency = 1;
                    end;
                end;
            end;
            return;
        else
            for v420, _ in pairs(v409.Cache.BatTransparencyData) do
                local v422 = false;
                if v420.Name == "Bat" then
                    v422 = v420:IsA("BasePart");
                end;
                if v422 then
                    v420.Transparency = 0;
                else
                    v420.Transparency = 1;
                end;
            end;
            return;
        end;
    end;
end;
v1.BatDisappear = function(_, v424) --[[ Line: 1593 ]] --[[ Name: BatDisappear ]]
    -- upvalues: v29 (copy), v31 (copy)
    if v29 then
        return;
    else
        for _, v426 in (v424.Rig.PrimaryPart:FindFirstChild("BatTransform"):GetChildren()) do
            v426:Emit(v426:GetAttribute("EmitCount") or 1);
        end;
        v424.Rig:SetAttribute("InvisibilityDisabled", nil);
        if not v424.Cache.BatTransparencyData then
            if v31 then
                warn("[Nosferatu]: Attempted to re-appear Nosferatu, wasn't already transformed.");
            end;
            return;
        else
            for v427, v428 in pairs(v424.Cache.BatTransparencyData) do
                v427.Transparency = v428;
            end;
            return;
        end;
    end;
end;
v1.ToggleBatBiteWarning = function(_, v430, v431) --[[ Line: 1615 ]] --[[ Name: ToggleBatBiteWarning ]]
    -- upvalues: l_TweenService_0 (copy)
    local l_SpotLight_0 = v430.Rig.Bat.LightAttachment.SpotLight;
    if v431 then
        l_SpotLight_0.Angle = 90;
        l_SpotLight_0.Enabled = true;
        l_TweenService_0:Create(l_SpotLight_0, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Brightness = 40, 
            Angle = 27
        }):Play();
        return;
    else
        l_TweenService_0:Create(l_SpotLight_0, TweenInfo.new(1), {
            Brightness = 0
        }):Play();
        return;
    end;
end;
v1.ToggleHookVisible = function(_, v434, v435) --[[ Line: 1626 ]] --[[ Name: ToggleHookVisible ]]
    v434.Rig.HookModel.Transparency = v435 and 0.5 or 1;
    v434.Rig.HookModel.Beam.Enabled = v435;
end;
v1.HookCharacter = function(_, v437, v438) --[[ Line: 1631 ]] --[[ Name: HookCharacter ]]
    local v439 = v437.Rig.HookModel.Beam:Clone();
    local l_ChainAtt0_0 = v437.Rig["Right Arm"].ChainAtt0;
    local v441 = Instance.new("Attachment", v438.PrimaryPart);
    v439.Attachment0 = l_ChainAtt0_0;
    v439.Attachment1 = v441;
    v439.Parent = v438.PrimaryPart;
    v439.Enabled = true;
    return {
        v439, 
        v441
    };
end;
v1.HookThrowVisual = function(_, _) --[[ Line: 1643 ]] --[[ Name: HookThrowVisual ]]

end;
v1.OnCataclysmStart = function(_, v445) --[[ Line: 1647 ]] --[[ Name: OnCataclysmStart ]]
    -- upvalues: v31 (copy)
    local l_Rig_1 = v445.Rig;
    local l_CataclysmTrailFolder_0 = v445.Config.CataclysmTrailFolder;
    if not l_CataclysmTrailFolder_0 then
        if v31 then
            warn("[Nosferatu]: There is no CataclysmTrail.");
        end;
        return;
    else
        local v448 = l_CataclysmTrailFolder_0:Clone();
        v448.Parent = l_Rig_1.PrimaryPart;
        for _, v450 in (v448:GetDescendants()) do
            if v450:IsA("Trail") or v450:IsA("ParticleEmitter") then
                v450.Enabled = true;
            end;
        end;
        return;
    end;
end;
v1.OnCataclysmEnd = function(_, v452) --[[ Line: 1665 ]] --[[ Name: OnCataclysmEnd ]]
    -- upvalues: v31 (copy)
    local l_Rig_2 = v452.Rig;
    local v454 = l_Rig_2 and l_Rig_2.PrimaryPart:FindFirstChild("CataclysmTrail");
    if not v454 then
        if v31 then
            warn("[Nosferatu]: There is no CataclysmTrail.");
        end;
        return;
    else
        v454:Destroy();
        return;
    end;
end;
v1.Abilities = {
    Slash = {
        Name = "Lacerate", 
        Icon = "rbxassetid://119979438428834", 
        SpecialName = "Dive", 
        SpecialIcon = "rbxassetid://111288885390027", 
        LayoutOrder = 1, 
        KeybindType = "MainAbility", 
        Cooldown = 1.85, 
        Callback = function(v455) --[[ Line: 1689 ]] --[[ Name: Callback ]]
            -- upvalues: v30 (copy), v18 (copy), l_delay_0 (copy), v16 (copy), v81 (copy), v14 (copy), v29 (copy)
            local l_Config_0 = v455.Config;
            local _ = v455.Rig;
            if v30 then
                local l_InPowerState_0 = v455.State.InPowerState;
                v455.AbilitiesDisabled = true;
                v18:RemoveStatus(v455.Rig, "Invisibility");
                local l_Slash_4 = l_Config_0.Slash;
                l_delay_0(l_Slash_4.Windup, function() --[[ Line: 1701 ]]
                    -- upvalues: v16 (ref), v455 (copy), l_Slash_4 (copy), v81 (ref), v18 (ref), v14 (ref)
                    local _ = v16:CreateHitbox(v455.Player, { AbilityType = "MainAbility", IsProjectile = false, 
                        Size = Vector3.new(4.5, 6, 7.5, 0), 
                        CFrameOffset = CFrame.new(0, 0, -(v455.State.Blood > 0 and 2.25 or 1.75)), 
                        Damage = l_Slash_4.Damage, 
                        Time = l_Slash_4.Linger, 
                        Knockback = 2, 
                        ExecuteOnKill = true, 
                        Connections = {
                            Hit = function(v460, _) --[[ Line: 1712 ]] --[[ Name: Hit ]]
                                -- upvalues: v81 (ref), v455 (ref), v18 (ref), v14 (ref)
                                v81(v455, "Hit");
                                local l_v455_0 = v455;
                                for v463, _ in l_v455_0.Config.Bats.SelfStatuses do
                                    v18:RemoveStatus(l_v455_0.Rig, v463);
                                end;
                                v14:CreateSpeedMultiplier(v460, 1.5, "HitSpeedBonus", 1.25);
                            end
                        }
                    });
                end);
                l_delay_0(l_Slash_4.Windup + l_Slash_4.Endlag, function() --[[ Line: 1721 ]]
                    -- upvalues: v455 (copy)
                    v455.AbilitiesDisabled = false;
                end);
                v81(v455, "SlashGround");
                return l_InPowerState_0;
            else
                if v29 then
                    v455.Animations.Slash:Play(0.025);
                end;
                return;
            end;
        end
    }, 
    Uppercut = {
        Name = "Bloodhook", 
        Icon = "rbxassetid://93747578668234", 
        LayoutOrder = 2, 
        KeybindType = "AltAbility1", 
        Cooldown = 24, 
        Callback = function(v466) --[[ Line: 1742 ]] --[[ Name: Callback ]]
            -- upvalues: v30 (copy), v18 (copy), v81 (copy), v67 (copy), v14 (copy), l_spawn_0 (copy), v71 (copy), l_Players_0 (copy), v10 (copy), v11 (copy), v19 (copy), l_RunService_0 (copy), l_TweenService_0 (copy), v20 (copy), v16 (copy), v76 (copy), l_ReplicatedStorage_0 (copy), l_delay_0 (copy), v21 (copy)
            local l_Uppercut_0 = v466.Config.Uppercut;
            if v30 then
                v466.AbilitiesDisabled = true;
                v18:RemoveStatus(v466.Rig, "Invisibility");
                v81(v466, "UppercutWindup");
                v67("ToggleHookVisible", "Nosferatu", v466, true);
                local _ = v14:CreateSpeedMultiplier(v466.Rig, 0.5, "NosBloodhookThrow", l_Uppercut_0.Windup + 0.1);
                l_spawn_0(function() --[[ Line: 1752 ]]
                    -- upvalues: v71 (ref), l_Uppercut_0 (copy), v466 (copy), v14 (ref), v67 (ref), l_Players_0 (ref), v10 (ref), v18 (ref), v11 (ref), l_spawn_0 (ref), v19 (ref), v81 (ref), l_RunService_0 (ref), l_TweenService_0 (ref), v20 (ref), v16 (ref), v76 (ref), l_ReplicatedStorage_0 (ref), l_delay_0 (ref), v21 (ref)
                    local l_v71_0 = v71;
                    local l_Windup_0 = l_Uppercut_0.Windup;
                    local l_v466_0 = v466;
                    if l_v71_0(l_Windup_0, function(v472) --[[ Line: 192 ]]
                        -- upvalues: v14 (ref)
                        if v14:IsAlive(v472.Rig) and not v472.Rig:GetAttribute("Stunned") then
                            return false;
                        else
                            return true;
                        end;
                    end, v466) then
                        v67("ToggleHookVisible", "Nosferatu", v466, false);
                        v466.AbilitiesDisabled = false;
                        return;
                    else
                        l_Windup_0 = v466:GetPivot().LookVector;
                        local l_v14_SpeedMultiplier_2 = v14:CreateSpeedMultiplier(v466.Rig, 0.01, "NosBloodhookThrow");
                        l_v466_0 = nil;
                        local v474 = nil;
                        local v507 = {
                            Size = Vector3.new(5, 5, 5, 0), 
                            Damage = l_Uppercut_0.InitialDamage, 
                            Time = 1, 
                            Knockback = 0.5, 
                            HitMultiple = true, 
                            PredictVelocity = false, 
                            Connections = {
                                Hit = function(v475) --[[ Line: 1776 ]] --[[ Name: Hit ]]
                                    -- upvalues: l_v466_0 (ref), l_Players_0 (ref), v474 (ref), v466 (ref), v10 (ref), v18 (ref), v14 (ref), v67 (ref), v11 (ref), l_spawn_0 (ref), l_Uppercut_0 (ref), v19 (ref), v81 (ref), l_RunService_0 (ref), l_TweenService_0 (ref), v20 (ref), v16 (ref), l_Windup_0 (copy), v76 (ref), l_v14_SpeedMultiplier_2 (copy)
                                    if l_v466_0 then
                                        return;
                                    elseif not l_Players_0:GetPlayerFromCharacter(v475) and not v475:HasTag("SimulateSurvivor") then
                                        return;
                                    else
                                        if v475:HasTag("SimulateSurvivor") then
                                            v474:Destroy();
                                            l_v466_0 = true;
                                        end;
                                        for _, v477 in {
                                            v475.PrimaryPart, 
                                            v466.Rig.PrimaryPart
                                        } do
                                            v10:Play(v466.Config.Sounds.UppercutCaught, {
                                                Parent = v477
                                            });
                                        end;
                                        local l_v466_1 = v466;
                                        for v479, _ in l_v466_1.Config.Bats.SelfStatuses do
                                            v18:RemoveStatus(l_v466_1.Rig, v479);
                                        end;
                                        if v14:IsAlive(v475) and not v475:GetAttribute("NosHookCaught") and not v475:HasTag("SimulateSurvivor") then
                                            v67("ToggleHookVisible", "Nosferatu", v466, false);
                                            v14:GiveStackableAttribute(v475, "Airborne", (("%*NosHook"):format(v466.Player.Name)));
                                            v475:SetAttribute("NosHookCaught", true);
                                            v466.Rig:SetAttribute("NosFishing", true);
                                            l_v466_0 = v475;
                                            v474:Destroy();
                                            l_v466_1 = v67("HookCharacter", "Nosferatu", v466, v475);
                                            local l_PlayerFromCharacter_0 = game.Players:GetPlayerFromCharacter(v475);
                                            local v482 = if l_PlayerFromCharacter_0 then v11.CurrentActors[l_PlayerFromCharacter_0] else nil;
                                            if v482 then
                                                v482:DisableAbilities("NosCutsceneCaught", true);
                                            end;
                                            l_spawn_0(function() --[[ Line: 1813 ]]
                                                -- upvalues: v466 (ref), v475 (copy), l_v466_0 (ref), l_Uppercut_0 (ref), v19 (ref), l_PlayerFromCharacter_0 (copy), v81 (ref), v14 (ref), l_RunService_0 (ref), l_TweenService_0 (ref), l_v466_1 (copy), v11 (ref), v20 (ref), v16 (ref), l_Windup_0 (ref), v482 (copy), v76 (ref), l_v14_SpeedMultiplier_2 (ref), v18 (ref)
                                                local v483 = ("%*NosHookQTE"):format(v466.Player.Name);
                                                local v484 = Instance.new("BodyVelocity", v475.PrimaryPart);
                                                v484.P = 1e999;
                                                v484.MaxForce = Vector3.new(100000000, 100000000, 100000000, 0);
                                                v484.Name = "CatchVelocity";
                                                local v485 = 0;
                                                local l_Magnitude_1 = (l_v466_0:GetPivot().Position - v466.Rig:GetPivot().Position).Magnitude;
                                                local v487 = l_Magnitude_1 < l_Uppercut_0.WeakDistance;
                                                local v488 = math.clamp(math.floor(l_Magnitude_1 / 10), 0, 12);
                                                v466.Rig:SetAttribute("NosPullFavorMax", v488);
                                                v19:FireClientConnection(l_PlayerFromCharacter_0, ("%*NosHookCaught"):format(v466.Player.Name), "REMOTE_EVENT", not v487);
                                                v19:FireClientConnection(v466.Player, "NosHookCaught", "REMOTE_EVENT", not v487);
                                                if not v487 then
                                                    v19:SetConnection(v483, "REMOTE_EVENT", function(v489, v490) --[[ Line: 1830 ]]
                                                        -- upvalues: v466 (ref), v488 (ref), l_PlayerFromCharacter_0 (ref), v485 (ref)
                                                        if v489 == v466.Player then
                                                            v488 = v488 + (v490 and 0.35 or -0.5);
                                                            v466.Rig:SetAttribute("NosPullFavor", v488);
                                                            return;
                                                        elseif v489 == l_PlayerFromCharacter_0 then
                                                            if v490 then
                                                                v488 = v488 - 0.85;
                                                                v466.Rig:SetAttribute("NosPullFavor", v488);
                                                                return;
                                                            else
                                                                v488 = v488 + 0.25;
                                                                v485 = os.clock();
                                                                return;
                                                            end;
                                                        else
                                                            return;
                                                        end;
                                                    end);
                                                end;
                                                local v491 = v475 and v475:IsDescendantOf(workspace.Players.Survivors);
                                                local v492 = v81(v466, "UppercutReelLoop", {
                                                    Parent = v466.Rig.PrimaryPart, 
                                                    Looped = true
                                                });
                                                local v493 = os.clock();
                                                local v494 = false;
                                                local v495 = v487 and 0 or os.clock();
                                                v14:GiveInvincible(v466.Rig, "NosBloodhookPull");
                                                v466.Rig.PrimaryPart.Anchored = true;
                                                v466.Behavior.OnStunnedAbsolute = function(_, _) --[[ Line: 1857 ]]
                                                    -- upvalues: l_RunService_0 (ref), v495 (ref)
                                                    if l_RunService_0:IsClient() then
                                                        return;
                                                    else
                                                        v495 = os.clock();
                                                        return;
                                                    end;
                                                end;
                                                while v466 and v484 and v484.Parent and v14:IsAlive(l_v466_0) and v14:IsAlive(v466.Rig) and not v466.Rig:GetAttribute("Stunned") and os.clock() - v493 < 9 do
                                                    local l_Magnitude_2 = (l_v466_0:GetPivot().Position - v466.Rig:GetPivot().Position).Magnitude;
                                                    local l_l_TweenService_0_Value_0 = l_TweenService_0:GetValue(math.clamp((os.clock() - v495) * 0.75, 0, 1), Enum.EasingStyle.Quad, Enum.EasingDirection.InOut);
                                                    if l_Magnitude_2 < 4 then
                                                        v494 = true;
                                                        break;
                                                    elseif v488 >= 0 then
                                                        local v500 = 1 - l_TweenService_0:GetValue(math.clamp(os.clock() - v485, 0, 1), Enum.EasingStyle.Cubic, Enum.EasingDirection.Out);
                                                        v484.Velocity = (l_v466_0:GetPivot().Position - v466.Rig:GetPivot().Position).Unit * l_l_TweenService_0_Value_0 * -(v487 and 25 or l_Uppercut_0.BasePullSpeed + v500 * l_Uppercut_0.FailPullSpeed);
                                                        task.wait();
                                                    else
                                                        break;
                                                    end;
                                                end;
                                                v466.Rig:SetAttribute("NosPullFavor", nil);
                                                v466.Rig:SetAttribute("NosPullFavorMax", nil);
                                                v466.Behavior.OnStunnedAbsolute = nil;
                                                v19:RemoveConnection(v483, "REMOTE_EVENT");
                                                if v484 then
                                                    v484:Destroy();
                                                end;
                                                if v492 then
                                                    v492:Destroy();
                                                end;
                                                local l_pairs_2 = pairs;
                                                local v502 = l_v466_1 or {};
                                                for _, v504 in l_pairs_2(v502) do
                                                    v504:Destroy();
                                                end;
                                                if v475 and v475:IsDescendantOf(workspace) then
                                                    v14:RemoveStackableAttribute(v475, "Airborne", (("%*NosHook"):format(v466.Player.Name)));
                                                end;
                                                v19:FireClientConnection(v466.Player, ("%*NosEndQTE"):format(v466.Player.Name), "REMOTE_EVENT", v494);
                                                v19:FireClientConnection(game.Players:GetPlayerFromCharacter(v475), ("%*NosEndQTE"):format(v466.Player.Name), "REMOTE_EVENT", v494);
                                                v475:SetAttribute("NosHookCaught", nil);
                                                v466.Rig:SetAttribute("NosFishing", nil);
                                                if v494 then
                                                    if v491 then
                                                        if v487 then
                                                            v11:IncrementActorStats(v466.Player, {
                                                                Action = "Hit Survivor with Bloodhook close up", 
                                                                RewardType = "EasyKillerAction"
                                                            });
                                                        else
                                                            v11:IncrementActorStats(v466.Player, {
                                                                Action = "Reeled in Survivor with Bloodhook from far away", 
                                                                RewardType = "DifficultKillerAction"
                                                            });
                                                        end;
                                                        if l_Magnitude_1 >= 90 then
                                                            v20:IncrementAchievementProgress(v466.Player, "NosScorpion");
                                                        end;
                                                    end;
                                                    v81(v466, "UppercutCutscene", {
                                                        Parent = v466.Rig.PrimaryPart
                                                    });
                                                    if l_v466_0 then
                                                        v14:SetUpCutscene(v466.Rig, l_v466_0, CFrame.new(0, 0, -3), "NosHookKick");
                                                        v14:GiveInvincible(v466.Rig, "Hooked", 1);
                                                        task.delay(0.2, function() --[[ Line: 1926 ]]
                                                            -- upvalues: v16 (ref), v466 (ref), v475 (ref), v487 (copy), l_Uppercut_0 (ref), l_v466_0 (ref), l_Windup_0 (ref), v14 (ref), v482 (ref), v76 (ref), l_v14_SpeedMultiplier_2 (ref)
                                                            v16:CreateHitbox(v466.Player, {
                                                                Size = Vector3.new(4, 4, 4, 0), 
                                                                CFrame = v475 and v475.PrimaryPart and v475.PrimaryPart.CFrame or v466.Rig.PrimaryPart.CFrame, 
                                                                Damage = if v487 then l_Uppercut_0.WeakDamage else l_Uppercut_0.KickDamage, 
                                                                Time = 0.1, 
                                                                Knockback = 0, 
                                                                HitMultiple = true
                                                            });
                                                            if l_v466_0 and l_v466_0:IsDescendantOf(workspace) then
                                                                local l_KickKnockback_0 = l_Uppercut_0.KickKnockback;
                                                                local v506 = l_Windup_0 * l_KickKnockback_0 + Vector3.new(0, l_KickKnockback_0 / 3, 0);
                                                                v14:ToggleAnchored(l_v466_0, "NosHookKick", false);
                                                                v14:RagdollLaunch(v466, l_v466_0, v506);
                                                                if v482 then
                                                                    v482:DisableAbilities("NosCutsceneCaught", false);
                                                                end;
                                                            end;
                                                            task.delay(l_Uppercut_0.Endlag, function() --[[ Line: 1951 ]]
                                                                -- upvalues: v76 (ref), v466 (ref), l_Uppercut_0 (ref), l_v14_SpeedMultiplier_2 (ref), v14 (ref)
                                                                v76(v466.Rig, l_Uppercut_0.CutsceneSelfStatuses);
                                                                v466.AbilitiesDisabled = false;
                                                                if l_v14_SpeedMultiplier_2 then
                                                                    l_v14_SpeedMultiplier_2:Destroy();
                                                                end;
                                                                v14:ToggleAnchored(v466.Rig, "NosHookKick", false);
                                                            end);
                                                        end);
                                                    end;
                                                else
                                                    if v491 then
                                                        v11:IncrementActorStats(v466.Player, {
                                                            Action = "Survivor escaped Bloodhook", 
                                                            RewardType = "EasyKillerAction"
                                                        });
                                                    end;
                                                    if v466 then
                                                        task.delay(l_Uppercut_0.Endlag, function() --[[ Line: 1969 ]]
                                                            -- upvalues: v466 (ref), l_v14_SpeedMultiplier_2 (ref)
                                                            v466.AbilitiesDisabled = false;
                                                            if l_v14_SpeedMultiplier_2 then
                                                                l_v14_SpeedMultiplier_2:Destroy();
                                                            end;
                                                        end);
                                                        v18:ApplyStatus(v466.Rig, "Helpless", {
                                                            Level = 1, 
                                                            Duration = 1
                                                        });
                                                    end;
                                                    if v482 then
                                                        v482:DisableAbilities("NosCutsceneCaught", false);
                                                    end;
                                                    pcall(function() --[[ Line: 1983 ]]
                                                        -- upvalues: v81 (ref), v466 (ref), l_v466_0 (ref)
                                                        v81(v466, "UppercutBreak", {
                                                            Parent = v466.Rig.PrimaryPart
                                                        });
                                                        v81(v466, "UppercutEscape", {
                                                            Parent = l_v466_0.PrimaryPart
                                                        });
                                                    end);
                                                end;
                                                task.delay(v466.Config.Uppercut.LingeringInvincibility, function() --[[ Line: 1990 ]]
                                                    -- upvalues: v14 (ref), v466 (ref)
                                                    v14:RemoveInvincible(v466.Rig, "NosBloodhookPull");
                                                end);
                                                v466.Rig.PrimaryPart.Anchored = false;
                                            end);
                                        end;
                                        return;
                                    end;
                                end
                            }
                        };
                        local v508 = v466:GetPivot().LookVector * l_Uppercut_0.ProjectileSpeed;
                        local v509 = l_ReplicatedStorage_0.Assets.Instances.Nothingburger:Clone();
                        local v510 = RaycastParams.new();
                        v510.RespectCanCollide = true;
                        v510.CollisionGroup = "Killers";
                        v510.FilterDescendantsInstances = {
                            workspace.Players
                        };
                        v19:FireAllClientConnection(("%*NosHookThrow"):format(v466.Player.Name), "REMOTE_EVENT", v508);
                        local v515 = {
                            Owner = v466.Player, 
                            HitboxConfig = v507, 
                            Lifetime = l_Uppercut_0.ProjectileLifetime, 
                            InitialCFrame = v466:GetPivot() * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-0.25, -0.25, 1.5), 
                            InitialVelocity = v508, 
                            Model = v509, 
                            CastParams = v510, 
                            Callbacks = {
                                HitOther = function(v511) --[[ Line: 2020 ]] --[[ Name: HitOther ]]
                                    v511:Destroy();
                                end, 
                                HitHuman = function(v512, v513) --[[ Line: 2023 ]] --[[ Name: HitHuman ]]
                                    -- upvalues: l_Players_0 (ref)
                                    if l_Players_0:GetPlayerFromCharacter(v513) then
                                        v512:Destroy();
                                        return;
                                    else
                                        return;
                                    end;
                                end, 
                                Ended = function(_) --[[ Line: 2029 ]] --[[ Name: Ended ]]
                                    -- upvalues: l_v466_0 (ref), v466 (ref), v81 (ref), l_Uppercut_0 (ref), l_v14_SpeedMultiplier_2 (copy)
                                    if l_v466_0 then
                                        return;
                                    else
                                        v466:SetCooldownOf("Uppercut", 20);
                                        v81(v466, "UppercutMiss");
                                        task.delay(l_Uppercut_0.Endlag, function() --[[ Line: 2035 ]]
                                            -- upvalues: v466 (ref), l_v14_SpeedMultiplier_2 (ref)
                                            v466.AbilitiesDisabled = false;
                                            if l_v14_SpeedMultiplier_2 then
                                                l_v14_SpeedMultiplier_2:Destroy();
                                            end;
                                        end);
                                        return;
                                    end;
                                end
                            }
                        };
                        l_delay_0(l_Uppercut_0.ProjectileLifetime * 2, function() --[[ Line: 2045 ]]
                            -- upvalues: l_v466_0 (ref), v67 (ref), v466 (ref)
                            if l_v466_0 then
                                return;
                            else
                                v67("ToggleHookVisible", "Nosferatu", v466, true);
                                task.wait(0.55);
                                v67("ToggleHookVisible", "Nosferatu", v466, false);
                                return;
                            end;
                        end);
                        v474 = v21.new(v515);
                        v474:Launch();
                        return;
                    end;
                end);
                return;
            else
                v14:ToggleSprinting("NosBloodWindups", false, 1);
                v466.Animations.Uppercut:Play();
                return;
            end;
        end
    }, 
    Spire = {
        Name = "Cataclysm", 
        Icon = "rbxassetid://119327945150704", 
        LayoutOrder = 3, 
        KeybindType = "AltAbility2", 
        Cooldown = 22, 
        Callback = function(v516) --[[ Line: 2072 ]] --[[ Name: Callback ]]
            -- upvalues: v30 (copy), v81 (copy), v18 (copy), l_spawn_0 (copy), v71 (copy), v14 (copy), v299 (copy), v19 (copy), v67 (copy), v31 (copy), l_delay_0 (copy), v16 (copy), v11 (copy), l_TweenService_0 (copy), l_wait_0 (copy), v20 (copy)
            local l_Spire_0 = v516.Config.Spire;
            if v30 then
                v81(v516, "SpireStart", {
                    Parent = v516.Rig.PrimaryPart
                });
                v516.AbilitiesDisabled = true;
                v18:RemoveStatus(v516.Rig, "Invisibility");
                l_spawn_0(function() --[[ Line: 2081 ]]
                    -- upvalues: v71 (ref), l_Spire_0 (copy), v516 (copy), v14 (ref), v299 (ref), v19 (ref), v18 (ref), v67 (ref), v81 (ref), v31 (ref), l_delay_0 (ref), v16 (ref), v11 (ref), l_TweenService_0 (ref), l_wait_0 (ref), v20 (ref)
                    local l_v71_1 = v71;
                    local l_Windup_1 = l_Spire_0.Windup;
                    local l_v516_0 = v516;
                    if l_v71_1(l_Windup_1, function(v521) --[[ Line: 192 ]]
                        -- upvalues: v14 (ref)
                        if v14:IsAlive(v521.Rig) and not v521.Rig:GetAttribute("Stunned") then
                            return false;
                        else
                            return true;
                        end;
                    end, v516) then
                        v516.AbilitiesDisabled = false;
                        return;
                    else
                        v299(v516, true);
                        v14:GiveInvincible(v516.Rig, "NosCataclysm", l_Spire_0.Duration + 2.5);
                        v19:FireClientConnection(v516.Player, "NosCataclysmStart", "REMOTE_EVENT");
                        v18:ApplyStatus(v516.Rig, "Invisibility", {
                            Level = 4, 
                            Duration = l_Spire_0.Duration
                        });
                        v67("OnCataclysmStart", "Nosferatu", v516);
                        l_Windup_1 = v14:CreateSpeedMultiplier(v516.Rig, l_Spire_0.Speed, "NosCataclysm");
                        local v522 = {};
                        l_v516_0 = v81(v516, "SpireLoop", {
                            Parent = v516.Rig.PrimaryPart, 
                            Looped = true
                        });
                        local l_v516_Pivot_0 = v516:GetPivot();
                        local v524 = os.clock();
                        local v525 = RaycastParams.new();
                        v525.CollisionGroup = "Killers";
                        v525.RespectCanCollide = true;
                        v525.FilterDescendantsInstances = {
                            workspace.Players
                        };
                        v525.FilterType = Enum.RaycastFilterType.Exclude;
                        local function _(v526) --[[ Line: 2107 ]] --[[ Name: downcast ]]
                            -- upvalues: v525 (copy)
                            local v527 = workspace:Raycast(v526, Vector3.new(0, -30, 0, 0), v525);
                            local v528 = v526 + Vector3.new(0, -30, 0, 0);
                            if v527 then
                                return (CFrame.new(v527.Position, v527.Position + v527.Normal));
                            else
                                return (CFrame.new(v528, v528 + Vector3.new(0, 1, 0, 0)));
                            end;
                        end;
                        local function _(v530) --[[ Line: 2113 ]] --[[ Name: createNode ]]
                            -- upvalues: v522 (copy), l_Spire_0 (ref)
                            local v531 = v522[#v522];
                            local v532 = Instance.new("Attachment", workspace.Terrain);
                            v532.CFrame = v530 + Vector3.new(0, 0.15000000596046448, 0, 0);
                            if v531 then
                                local v533 = l_Spire_0.BeamTemplate:Clone();
                                v533.Attachment0 = v531;
                                v533.Attachment1 = v532;
                                v533.Parent = v532;
                            end;
                            table.insert(v522, v532);
                            return v532;
                        end;
                        local l_Position_5 = l_v516_Pivot_0.Position;
                        local v536 = workspace:Raycast(l_Position_5, Vector3.new(0, -30, 0, 0), v525);
                        local v537 = l_Position_5 + Vector3.new(0, -30, 0, 0);
                        local v538 = if v536 then CFrame.new(v536.Position, v536.Position + v536.Normal) else CFrame.new(v537, v537 + Vector3.new(0, 1, 0, 0));
                        l_Position_5 = v522[#v522];
                        v536 = Instance.new("Attachment", workspace.Terrain);
                        v536.CFrame = v538 + Vector3.new(0, 0.15000000596046448, 0, 0);
                        if l_Position_5 then
                            v537 = l_Spire_0.BeamTemplate:Clone();
                            v537.Attachment0 = l_Position_5;
                            v537.Attachment1 = v536;
                            v537.Parent = v536;
                        end;
                        table.insert(v522, v536);
                        v538 = l_v516_Pivot_0.Position;
                        while os.clock() - v524 < l_Spire_0.Duration and v516 and v516.GetPivot do
                            l_Position_5 = v516:GetPivot().Position;
                            v536 = l_Position_5 - v538;
                            v537 = v536.Magnitude;
                            local v539 = 0;
                            while l_Spire_0.ExplosionGap < v537 do
                                v539 = v539 + 1;
                                local v540 = v538 + v536.Unit * l_Spire_0.ExplosionGap;
                                local v541 = workspace:Raycast(v540, Vector3.new(0, -30, 0, 0), v525);
                                local v542 = v540 + Vector3.new(0, -30, 0, 0);
                                local v543 = if v541 then CFrame.new(v541.Position, v541.Position + v541.Normal) else CFrame.new(v542, v542 + Vector3.new(0, 1, 0, 0));
                                v541 = v522[#v522];
                                v542 = Instance.new("Attachment", workspace.Terrain);
                                v542.CFrame = v543 + Vector3.new(0, 0.15000000596046448, 0, 0);
                                if v541 then
                                    local v544 = l_Spire_0.BeamTemplate:Clone();
                                    v544.Attachment0 = v541;
                                    v544.Attachment1 = v542;
                                    v544.Parent = v542;
                                end;
                                table.insert(v522, v542);
                                v538 = v540;
                                v536 = l_Position_5 - v538;
                                v537 = v536.Magnitude;
                                if v539 > 9 then
                                    if v31 then
                                        warn("[Nosferatu]: Failsafe activated");
                                        break;
                                    else
                                        break;
                                    end;
                                end;
                            end;
                            task.wait();
                        end;
                        NosBalance.AppendTrailEnd(v516, v522, l_Spire_0, v525);
                        if l_v516_0 then
                            l_v516_0:Destroy();
                        end;
                        v67("OnCataclysmEnd", "Nosferatu", v516);
                        v81(v516, "SpireEnd", {
                            Parent = v516.Rig.PrimaryPart
                        });
                        l_Windup_1.Value = 0.01;
                        l_delay_0(l_Spire_0.Delay, function() --[[ Line: 2167 ]]
                            -- upvalues: v516 (ref), v31 (ref), v522 (copy), v16 (ref), l_Spire_0 (ref), v11 (ref), l_delay_0 (ref), v81 (ref), l_v516_Pivot_0 (copy), l_TweenService_0 (ref), l_Windup_1 (copy), l_wait_0 (ref), v20 (ref)
                            local l_v516_1 = v516;
                            if (l_v516_1.Cache.CollisionConstraints and true or false) == false then
                                if v31 then
                                    warn("[Nosferatu]: sv_survivorCollisions, debounce clause triggered");
                                end;
                            else
                                for _, v547 in l_v516_1.Cache.CollisionConstraints do
                                    v547:Destroy();
                                end;
                                table.clear(l_v516_1.Cache.CollisionConstraints);
                                l_v516_1.Cache.CollisionConstraints = nil;
                            end;
                            l_v516_1 = require(script.sv_Puddle);
                            local v548 = {};
                            local v549 = #v522;
                            for v550, v551 in ipairs(v522) do
                                local v552 = v551.CFrame + Vector3.new(0, 1, 0, 0);
                                v16:CreateHitbox(v516.Player, {
                                    Size = Vector3.new(1, 1, 1, 0) * l_Spire_0.ExplosionRadius, 
                                    CFrame = v552, 
                                    Damage = function(v553) --[[ Line: 2179 ]] --[[ Name: Damage ]]
                                        -- upvalues: v548 (copy), l_Spire_0 (ref)
                                        if v548[v553] then
                                            return 0;
                                        else
                                            return l_Spire_0.ExplosionDamage;
                                        end;
                                    end, 
                                    PredictVelocity = false, 
                                    IsProjectile = true, 
                                    HitMultiple = true, 
                                    Shape = Enum.PartType.Ball, 
                                    Time = 0.01, 
                                    ExecuteOnKill = false, 
                                    Connections = {
                                        Hit = function(v554, _) --[[ Line: 2190 ]] --[[ Name: Hit ]]
                                            -- upvalues: v548 (copy), v516 (ref), v11 (ref)
                                            if not v548[v554] and v554:IsDescendantOf(workspace.Players) then
                                                v11:IncrementActorStats(v516.Player, {
                                                    Action = "Hit Survivor with Cataclysm", 
                                                    RewardType = "EasyKillerAction"
                                                });
                                            end;
                                            v548[v554] = true;
                                        end
                                    }
                                });
                                if v550 == 1 then
                                    local l_CataclysmExplode_0 = v516.Config.CataclysmExplode;
                                    if l_CataclysmExplode_0 then
                                        local v557 = l_CataclysmExplode_0:Clone();
                                        v557.Parent = workspace.Map.Ingame;
                                        v557.CFrame = v552;
                                        for _, v559 in (v557:GetDescendants()) do
                                            if v559:IsA("ParticleEmitter") then
                                                v559:Emit(v559:GetAttribute("EmitCount") or 1);
                                            end;
                                        end;
                                        l_delay_0(l_Spire_0.PuddleLifetime, function() --[[ Line: 2212 ]]
                                            -- upvalues: v557 (copy)
                                            if not v557 then
                                                return;
                                            else
                                                v557:Destroy();
                                                return;
                                            end;
                                        end);
                                    end;
                                end;
                                if v550 % 3 == 1 or v550 == v549 then
                                    local v560 = l_v516_1.new(v516, v552);
                                    l_delay_0(l_Spire_0.PuddleLifetime, function() --[[ Line: 2225 ]]
                                        -- upvalues: v560 (copy)
                                        if v560 and v560.Destroy then
                                            v560:Destroy();
                                        end;
                                    end);
                                end;
                                if v550 % 6 == 1 or v550 == v549 then
                                    v81(v516, "SpireExplode", {
                                        Parent = workspace, 
                                        Position = v552.Position, 
                                        PlaybackSpeed = 0.9 + Random.new():NextNumber() * 0.29999999999999993, 
                                        Volume = 0.35
                                    });
                                end;
                                v551:Destroy();
                            end;
                            table.clear(v522);
                            v516:PivotTo(l_v516_Pivot_0);
                            l_delay_0(l_Spire_0.Endlag - 0.3, function() --[[ Line: 2242 ]]
                                -- upvalues: l_TweenService_0 (ref), l_Windup_1 (ref), l_wait_0 (ref), v516 (ref)
                                l_TweenService_0:Create(l_Windup_1, TweenInfo.new(0.5), {
                                    Value = 1
                                }):Play();
                                game.Debris:AddItem(l_Windup_1, 0.6);
                                l_wait_0(0.3);
                                v516.AbilitiesDisabled = false;
                            end);
                            v20:QueryAchievement("NosAftermath", v516.Player, {
                                charTable = v548
                            });
                        end);
                        return;
                    end;
                end);
                return;
            else
                v516.Animations.SpireStart:Play();
                l_delay_0(l_Spire_0.Windup, function() --[[ Line: 2254 ]]
                    -- upvalues: v516 (copy)
                    v516.Animations.SpireStart:Stop();
                    v516.Animations.SpireLoop:Play();
                end);
                v14:ToggleSprinting("NosCataclysmWindup", false, l_Spire_0.Windup + 0.2);
                return;
            end;
        end
    }, 
    Bats = {
        Name = "Hunter's Feast", 
        Icon = "rbxassetid://122139471274199", 
        LayoutOrder = 4, 
        KeybindType = "AltAbility3", 
        Cooldown = 16, 
        Callback = function(v561, v562) --[[ Line: 2272 ]] --[[ Name: Callback ]]
            -- upvalues: v30 (copy), v18 (copy), l_delay_0 (copy), v14 (copy), v81 (copy), v19 (copy), l_spawn_0 (copy), v71 (copy), v10 (copy), v11 (copy), v76 (copy), v21 (copy), v29 (copy)
            local l_Bats_0 = v561.Config.Bats;
            if v30 then
                local l_Rig_4 = v561.Rig;
                v561.AbilitiesDisabled = true;
                v18:RemoveStatus(v561.Rig, "Invisibility");
                local l_ActiveBats_0 = v561.State.ActiveBats;
                v561.State.ActiveBats = nil;
                if l_ActiveBats_0 and l_ActiveBats_0.State == "Running" then
                    v561:SetCooldownOf("Bats", v561.Behavior.Abilities.Bats.Cooldown);
                    l_delay_0(0.25, function() --[[ Line: 2288 ]]
                        -- upvalues: v561 (copy)
                        v561.AbilitiesDisabled = false;
                    end);
                    if not l_ActiveBats_0 or l_ActiveBats_0.State == "Dead" then
                        return;
                    else
                        NosBalance.Redirect(v561, l_ActiveBats_0);
                        return "GroundedAlt";
                    end;
                else
                    v81(v561, "BatsGround");
                    v561:SetCooldownOf("Bats", l_Bats_0.Windup);
                    v19:FireClientConnection(v561.Player, "SetAbilityName", "REMOTE_EVENT", "Bats", "Redirect");
                    l_spawn_0(function() --[[ Line: 2315 ]]
                        -- upvalues: v71 (ref), l_Bats_0 (copy), v561 (copy), v14 (ref), v10 (ref), v11 (ref), v76 (ref), l_Rig_4 (copy), v19 (ref), v21 (ref), l_delay_0 (ref)
                        local l_v71_2 = v71;
                        local l_Windup_2 = l_Bats_0.Windup;
                        local l_v561_0 = v561;
                        if l_v71_2(l_Windup_2, function(v573) --[[ Line: 192 ]]
                            -- upvalues: v14 (ref)
                            if v14:IsAlive(v573.Rig) and not v573.Rig:GetAttribute("Stunned") then
                                return false;
                            else
                                return true;
                            end;
                        end, v561) then
                            v561.AbilitiesDisabled = false;
                            return;
                        else
                            l_Windup_2 = nil;
                            l_Windup_2 = if v561.Player:GetAttribute("Device") == "Mobile" then v14:GetPlayerMousePosition(v561.Player, true) else v14:GetPlayerMousePosition(v561.Player);
                            local v574 = CFrame.lookAt(v561.Rig.PrimaryPart.Position, l_Windup_2) * CFrame.new(0, 0, -500);
                            l_v561_0 = l_Bats_0.ProjectileTemplate:Clone();
                            local l_v561_Pivot_0 = v561:GetPivot();
                            local v576 = RaycastParams.new();
                            v576.RespectCanCollide = true;
                            v576.CollisionGroup = "Killers";
                            v576.FilterType = Enum.RaycastFilterType.Exclude;
                            v576.FilterDescendantsInstances = {
                                workspace.Players, 
                                l_v561_0
                            };
                            v10:Play(v561.Config.Sounds.BatsBatsIdle, {
                                Parent = l_v561_0, 
                                Looped = true
                            });
                            for _, v578 in (l_v561_0:GetDescendants()) do
                                if v578:IsA("ParticleEmitter") then
                                    v578.Enabled = true;
                                end;
                            end;
                            local v580 = {
                                Size = Vector3.new(1, 1, 1, 0) * l_Bats_0.HitboxScalar, 
                                Damage = l_Bats_0.Damage, 
                                Time = 10, 
                                Knockback = 0.5, 
                                HitMultiple = false, 
                                PredictVelocity = false, 
                                Connections = {
                                    Hit = function(v579) --[[ Line: 2359 ]] --[[ Name: Hit ]]
                                        -- upvalues: v561 (ref), v11 (ref), v14 (ref), l_Bats_0 (ref), v76 (ref), l_Rig_4 (ref)
                                        if tostring(v579.Parent) == "Survivors" then
                                            v11:IncrementActorStats(v561.Player, {
                                                Action = "Hit Survivor with Hunter's Feast", 
                                                RewardType = "EasyKillerAction"
                                            });
                                            v14:RevealPlayerAuraTo(v561.Player, v579, l_Bats_0.AuraDuration);
                                            v76(v579, l_Bats_0.Statuses);
                                            v76(l_Rig_4, l_Bats_0.SelfStatuses);
                                        end;
                                    end
                                }
                            };
                            local v586 = {
                                Owner = v561.Player, 
                                HitboxConfig = v580, 
                                Lifetime = 10, 
                                InitialCFrame = l_v561_Pivot_0, 
                                InitialVelocity = (v574.Position - l_v561_Pivot_0.Position).Unit * l_Bats_0.ProjectileSpeed, 
                                Model = l_v561_0, 
                                CastParams = v576, 
                                Callbacks = {
                                    HitHuman = function(v581, _) --[[ Line: 2382 ]] --[[ Name: HitHuman ]]
                                        -- upvalues: v10 (ref), v561 (ref)
                                        local position = NosBalance.ImpactPosition(v581, v561);
                                        if position then v10:Play(v561.Config.Sounds.BatsBatHit, {Position = position}); end;
                                        if v581.State and v581.State ~= "Dead" then v581:Destroy(); end;
                                    end, 
                                    HitOther = function(v583, _) --[[ Line: 2386 ]] --[[ Name: HitOther ]]
                                        -- upvalues: v10 (ref), v561 (ref)
                                        local position = NosBalance.ImpactPosition(v583, v561);
                                        if position then v10:Play(v561.Config.Sounds.BatsBatMiss, {Position = position}); end;
                                        if v583.State and v583.State ~= "Dead" then v583:Destroy(); end;
                                    end, 
                                    Ended = function(_) --[[ Line: 2390 ]] --[[ Name: Ended ]]
                                        -- upvalues: v561 (ref), v19 (ref)
                                        v561:SetCooldownOf("Bats", v561.Behavior.Abilities.Bats.Cooldown);
                                        v561.State.ActiveBats = nil;
                                        v19:FireClientConnection(v561.Player, "SetAbilityName", "REMOTE_EVENT", "Bats", "Hunter's Feast");
                                    end
                                }, 
                                ClientCallbackData = {
                                    RedirectEvent = {
                                        Redirect = {}
                                    }
                                }
                            };
                            local v587 = v21.new(v586);
                            v587:Launch();
                            v561.State.ActiveBats = v587;
                            l_delay_0(l_Bats_0.Endlag, function() --[[ Line: 2411 ]]
                                -- upvalues: v561 (ref)
                                v561.AbilitiesDisabled = false;
                            end);
                            return;
                        end;
                    end);
                    return "Grounded";
                end;
            else
                if v29 and v562 == "Grounded" then
                    v561.Animations.BatsThrow:Play(0.025);
                    v561.Animations.BatsThrow:AdjustSpeed(l_Bats_0.ThrowAnimationSpeed or 1.52);
                    local v588 = l_Bats_0.Endlag + l_Bats_0.Windup;
                    v14:ToggleSprinting("BatsDuration", false, v588);
                    v14:CreateSpeedMultiplier(v561.Rig, l_Bats_0.Walkspeed, "Bats", v588, true);
                end;
                return;
            end;
        end
    }, 
    Ascent = {
        Name = "Ascension", 
        Icon = "rbxassetid://87426383077507", 
        SpecialName = "Dismount", 
        SpecialIcon = "rbxassetid://87426383077507", 
        LayoutOrder = 5, 
        KeybindType = "AltAbility4", 
        Cooldown = 32, 
        Callback = function(v589) --[[ Line: 2440 ]] --[[ Name: Callback ]]
            -- upvalues: v30 (copy), v81 (copy), v18 (copy), l_spawn_0 (copy), v71 (copy), v14 (copy), v19 (copy), l_delay_0 (copy), v321 (copy), v29 (copy)
            local v590 = ("%*NosFlightCancel"):format(v589.Player.Name);
            local l_Ascent_5 = v589.Config.Ascent;
            if v30 then
                local _ = v589.Rig;
                v81(v589, "AscentStart", {
                    Parent = v589.Rig.PrimaryPart
                });
                v589.AbilitiesDisabled = true;
                v18:RemoveStatus(v589.Rig, "Invisibility");
                l_spawn_0(function() --[[ Line: 2461 ]]
                    -- upvalues: v71 (ref), l_Ascent_5 (copy), v589 (copy), v14 (ref), v19 (ref), v590 (copy), l_delay_0 (ref), v321 (ref)
                    local l_v71_3 = v71;
                    local l_Windup_3 = l_Ascent_5.Windup;
                    local _ = v589;
                    if l_v71_3(l_Windup_3, function(v596) --[[ Line: 192 ]]
                        -- upvalues: v14 (ref)
                        if v14:IsAlive(v596.Rig) and not v596.Rig:GetAttribute("Stunned") then
                            return false;
                        else
                            return true;
                        end;
                    end, v589) then
                        v19:RemoveConnection(v590, "REMOTE_EVENT");
                        v589.AbilitiesDisabled = false;
                        return;
                    else
                        v19:FireClientConnection(v589.Player, "NosAscentReceived", "REMOTE_EVENT");
                        l_delay_0(l_Ascent_5.Length, function() --[[ Line: 2470 ]]
                            -- upvalues: v19 (ref), v590 (ref), v321 (ref), v589 (ref)
                            v19:RemoveConnection(v590, "REMOTE_EVENT");
                            v321(v589);
                            v19:FireClientConnection(v589.Player, "NosAscentFlight", "REMOTE_EVENT");
                        end);
                        return;
                    end;
                end);
                return;
            else
                if v29 then
                    v589.Animations.Ascent:Play();
                    v14:ToggleSprinting("AscentDash", false, l_Ascent_5.Windup + l_Ascent_5.Length - 0.1);
                end;
                return;
            end;
        end
    }
};
return v1;
