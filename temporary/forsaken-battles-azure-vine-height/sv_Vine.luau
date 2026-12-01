                                                                                       

                                          

local ReplicatedStorage = game:GetService("ReplicatedStorage");
game:GetService("TweenService");
game:GetService("Debris");
local RunService = game:GetService("RunService");
require(ReplicatedStorage.GlobalTypes);
require(ReplicatedStorage.Modules.Misc.Signal);
local Hitboxes = require(ReplicatedStorage.Modules.Hitboxes);
local Util = require(ReplicatedStorage.Modules.Util);
require(ReplicatedStorage.Modules.PredictProjectile);
local Statuses = require(ReplicatedStorage.Modules.Statuses);

local function reconcileDict(p1, p2)            
    local v3 = table.clone(p2);

    for i, v in pairs(p1) do
        if v3[i] ~= nil then
            v3[i] = v;
        end;
    end;

    return v3;
end;

local v4 = {};
v4.__index = v4;

function v4.Init(u5, u6)            
                                                                                                           
    local _ = u6.Radius;
    local _ = u6.ProjectileSpeed;
    local u7 = false;
    local u8 = 0;
    local u9 = 0;
    local u10 = 0;
    os.clock();
    local u11 = nil;
    local u12 = nil;
    local HitboxLength = u6.HitboxLength;
    local HitboxHeight = if type(u6.HitboxHeight) == "number" and u6.HitboxHeight > 0 then u6.HitboxHeight else 2;
    local u13 = nil;
    u5:ToggleQTEEnabled("WindupComplete", true);
    u5.IsHolding = false;
    local u14 = nil;

    local function letGo()            
                                                                                                                           
        if not u5.AttachedCharacter then
            return;
        end;

        if u14 then
            u14:Disconnect();
        end;

        u5:ToggleQTEEnabled("IsHolding", true);
        u5:ToggleQTEEnabled("IsAttacking", true);
        u5:PlaySound("Escape");
        u5:FireConnection("OnReleased", u5.AttachedCharacter);
        u5:FireAllClients("OnReleased", u5.AttachedCharacter);
        local StatusesOnRelease = u5.Meta.StatusesOnRelease;

        if StatusesOnRelease and Util:IsAlive(u5.AttachedCharacter) then
            for i, v in pairs(StatusesOnRelease) do
                Statuses:ApplyStatus(u5.AttachedCharacter, i, v);
            end;
        end;

        u5.AttachedCharacter = nil;

        if u11 then
            u11:Destroy();
            u11 = nil;
        end;

        if u12 then
            u12:Destroy();
            u12 = nil;
        end;

        if u13 then
            pcall(task.cancel, u13);
            u13 = nil;
        end;

		u13 = task.delay(u5:GetConfigValueForPowerLevel("EscapeCooldown"), function()            
                                            
            u13 = nil;

            if not (u5 and u5.Owner) then
                return;
            end;

            u5:FireAllClients("OnReady");
            u5:PlaySound("Ready");
        end);
        u9 = os.clock();
        u5.IsHolding = false;
    end;

    u5.AttachedCharacter = nil;
    u5:AddCallback("OnPowerLevelChanged", function()             
                                            
        if u5.PowerLevel < 2 then
            letGo();
            u5:ToggleQTEEnabled("IsAttacking", true);
        end;
    end, "LetGo");
    u5:AddCallback("OnQTEFailed", function()             
                                                             
        if u13 then
            pcall(task.cancel, u13);
            u13 = nil;
        end;

        u5:PlaySound("Ready");
        u5:FireAllClients("OnReady");
        u9 = 0;
        u8 = 0;
    end, "AllowAttack");
    u5:PlaySound("Spawn");
    local u15 = os.clock();
    local v28 = RunService.Heartbeat:Connect(function()             
                                                                                                                                                                                                                                                    
        if u5.QTEActive then
            return;
        end;

        if u7 then
            return;
        end;

        if u5.PowerLevel < 2 then
            return;
        end;

		local v16 = (os.clock() - u8) > u5:GetConfigValueForPowerLevel("MissAttackCooldown")
		

		if (os.clock() - u9) > u5:GetConfigValueForPowerLevel("EscapeCooldown") and ((os.clock() - u15) > u6.PlaceWindup and (v16 and (not u5.IsHolding and u5.PowerLevel > 1))) then
            local u17;

                                                                             
                                                                                          
            u17 = u5:GetLoudSurvivorsInRange(u5.Owner and u5.Owner.Character, u6.Radius, true);

            if u17 then
                u17 = u17[1];
            end;

            if not u17 or not u17.Parent or not u17.PrimaryPart or not u5.Root or not u5.Root.Parent then
                return;
            end;

            u5:IncreaseBloomTimer();
            u5:ToggleQTEEnabled("IsAttacking", false);

            local function getProjectedCFrame()             
                                                                                          
                local v18 = Util:GetActor(u17);
                local v19;

                if v18 and v18.GetPivot then
                    v19 = v18:GetPivot();
                else
                    v19 = u17.PrimaryPart.CFrame;
                end;

                local Position = v19.Position;

                if not u17:GetAttribute("Ragdolling") then
					Position = Position + u17.PrimaryPart.AssemblyLinearVelocity * Vector3.new(1, 0, 1) * u5:GetConfigValueForPowerLevel("Windup");
                end;

                local v20 = Vector3.new(Position.X, u5.Root.Position.Y, Position.Z) + Vector3.new(0, HitboxHeight / 2, 0);

                return CFrame.lookAt(u5.Root.Position + Vector3.new(0, HitboxHeight / 2, 0), v20) * CFrame.new(0, 0, -HitboxLength / 2);
            end;

            local u21 = getProjectedCFrame();
            local u22 = ReplicatedStorage.Assets.Instances.Nothingburger:Clone();
            u22.Transparency = 0.9;
            u22.Size = Vector3.new(u6.HitboxWidth, HitboxHeight, HitboxLength);
            u22.CFrame = u21;
            u22.Color = Color3.new(0.384314, 0.027451, 1);
            local SelectionBox = Instance.new("SelectionBox");
            SelectionBox.LineThickness = 0.05;
            SelectionBox.Adornee = u22;
            SelectionBox.Parent = u22;
            SelectionBox.Color3 = Color3.new(0.4, 0.025, 1);
            SelectionBox.Transparency = 0.5;
            u22.Parent = workspace.Map.Ingame;
            u8 = os.clock();
            u7 = true;
            local u23 = nil;
            u23 = RunService.Heartbeat:Connect(function()             
                                                                                                   
                if not (u22 and (u22.Parent and (u17 and (u17.Parent and u17.PrimaryPart)))) then
                    if u23 then
                        u23:Disconnect();
                        u23 = nil;
                    end;

                    return;
                end;

                u21 = getProjectedCFrame();
                u22.CFrame = u21;
			end);
			local windup = u5:GetConfigValueForPowerLevel("Windup")
            u5:ActivationHighlight(u17);
            u5:FireConnection("OnAttack", u17);
            u5:FireAllClients("OnAttack", u17, {
                Part = u22,
                Highlight = SelectionBox
			}, windup);
            u5:PlaySound("PrepareAttack");
			task.delay(windup, function()             
                                                                                                                                                                                                                                                     
                if u23 then
                    u23:Disconnect();
                    u23 = nil;
                end;

                if u17 and (u17.Parent and (u17.PrimaryPart and u17:GetAttribute("Ragdolling"))) then
                    u21 = getProjectedCFrame();
                end;

                if u22 then
                    u22:Destroy();
                end;

                if not u5 or not u5.Root or not u5.Root.Parent or (not u5.Owner or u5.IsHolding) then
                    return;
                end;

                u5:PlaySound("Attack");
                local u24 = true;
                Hitboxes:CreateHitbox(u5.Owner, {
                    Time = 0.1,
                    Knockback = false,
                    HitMultiple = false,
                    BypassChecks = true,
                    Size = Vector3.new(u6.HitboxWidth, HitboxHeight, HitboxLength),
                    Damage = u6.Damage,
                    CFrame = u21,
                    CastPoint = u5.Root.Position + Vector3.new(0, 0.5, 0),
                    Connections = {
                        Hit = function(u25)                        
                                                                                                                                           
                            local victimHumanoid = u25 and u25:FindFirstChildOfClass("Humanoid")
                            if not victimHumanoid or victimHumanoid.Health <= 0 or not u25.PrimaryPart then return end
                            u5:GiveCharacterAtropa(u25, u6.AtropaOnHit or 1);
                            local v26 = Util:GetEntityType(u25);

                            if u5.IsHolding or (not v26 or (not Util:IsAlive(u25) or u25:GetAttribute("AzureGrabbed"))) then
                                return;
                            end;

                            u24 = false;
                            u5:ToggleQTEEnabled("IsHolding", false);
                            u5.AttachedCharacter = u25;
                            u10 = os.clock();
                            u5.IsHolding = true;
                            u12 = Util:CreateSpeedMultiplier(u25, 0.8, "AzureGrabbed", u5:GetConfigValueForPowerLevel("TrapLength"), true);
                            u11 = Instance.new("BodyPosition");
                            u11.Position = u5.Root.Position;
                            u11.MaxForce = Vector3.new(0, 0, 0);
                            u11.P = 0;
                            u11.Parent = u25.PrimaryPart;
                            task.spawn(function()             
                                                                                                     
                                while task.wait() and u11 and u11.Parent and u25.PrimaryPart and u5.Root and u5.Root.Parent and Util:IsAlive(u25) do
                                    local v27 = (u25.PrimaryPart.Position - u5.Root.Position).Magnitude / 2;
                                    u11.P = v27 * 1250;
                                    u11.MaxForce = Vector3.new(1, 1, 1) * v27 * 900;
                                end;

                                letGo();
                            end);
                            Util:GiveStackableAttribute(u25, "Airborne", "AzureGrab", u5:GetConfigValueForPowerLevel("TrapLength"));
                            Util:GiveStackableAttribute(u25, "AzureGrabbed", u5.Owner.Name, u5:GetConfigValueForPowerLevel("TrapLength"));
                            u5:AddToMaid(u11);
                            u5:AddToMaid(u12);
                            u5:PlaySound("Hit", {
                                Parent = u25.PrimaryPart
                            });
                            u5:FireConnection("OnCharacterHit", u25);
                            u5:FireAllClients("OnCharacterHit", u25);
                            local Health = victimHumanoid.Health;
                            u14 = victimHumanoid.HealthChanged:Connect(function()             
                                                                                             
                                if victimHumanoid.Health <= Health - u6.DamageToRelease then
                                    letGo();
                                end;
                            end);
                        end,

                        Ended = function()                          
                                                                                           
                            u7 = false;

                            if u24 then
                                u5:FireConnection("OnMiss");
                                u5:FireAllClients("OnMiss");
                                u5:ToggleQTEEnabled("IsAttacking", true);

                                if u13 then
                                    pcall(task.cancel, u13);
                                    u13 = nil;
                                end;

								u13 = task.delay(math.max(0, u5:GetConfigValueForPowerLevel("MissAttackCooldown") - windup - 0.1), function()             
                                                                    
                                    u13 = nil;

                                    if not (u5 and u5.Owner) then
                                        return;
                                    end;

                                    u5:PlaySound("Ready");
                                    u5:FireAllClients("OnReady");
                                end);
                            end;
                        end
                    }
                });
            end);
        end;

        if os.clock() - u10 >= u5:GetConfigValueForPowerLevel("TrapLength") and u5.IsHolding then
            letGo();
        end;
    end);
    u5:AddCallback("Release", letGo, "EscapeConnection");
    u5:AddToMaid(v28);
end;

function v4.OnDestroyed(p29)             
    p29:PlaySound("Death");
end;

return v4;