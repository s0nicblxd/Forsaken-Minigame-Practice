assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing the n7 combat patch.")
local changes = {}
local function find(path)
 local result=game
 for name in path:gmatch("[^/]+") do result=result and result:FindFirstChild(name) end
 return result
end
local entries={
{[==========[ReplicatedStorage/Assets/Survivors/007n7/Behavior]==========],[==========[return v0;]==========],[==========[require(game.ReplicatedStorage.Modules.N7CombatClones).Install(v0)
return v0;]==========]},
{[==========[ServerStorage/Assets/Survivors/007n7/Behavior]==========],[==========[return v0;]==========],[==========[require(game.ReplicatedStorage.Modules.N7CombatClones).Install(v0)
return v0;]==========]},
{[==========[ReplicatedStorage/Assets/Survivors/007n7/Config]==========],[==========[return v0;]==========],[==========[v0.CloneSpeed = 24
v0.CloneHealth = 30
for _, entry in ipairs(v0.Information or {}) do
 if entry.Header == "CLONE" then
  entry.Text = "Cooldown: " .. tostring(v0.CloneCooldown) .. "s. Creates one combat clone with 30 HP and 24 movement speed. It attacks for 10 damage every 1.8s, with a 0.25s windup and 0.3s hit window. Survivors deal double damage to clones. Closest and Defend last 10s from spawn; Custom lasts 5s from its first attack attempt. Each additional living 007n7 reduces lifetime by 10%, capped at 40%. The clone disappears when its owner dies or leaves. Casting grants Invisibility IV and Undetectable I for " .. tostring(v0.InvisibilityTime) .. "s."
 elseif entry.Header == "INJECT" then
  entry.Text = "Cycle Mode: Closest / Defend / Custom. Closest attacks the nearest survivor or killer. Defend follows behind 007n7, engages within 16 studs of its owner and disengages beyond 24. Custom attacks the player you click or tap; the red target and Clone icon are visible only to you. Retargeting or changing modes never extends an active lifetime timer."
 end
end
return v0;]==========]},
{[==========[ServerStorage/Assets/Survivors/007n7/Config]==========],[==========[return v0;]==========],[==========[v0.CloneSpeed = 24
v0.CloneHealth = 30
for _, entry in ipairs(v0.Information or {}) do
 if entry.Header == "CLONE" then
  entry.Text = "Cooldown: " .. tostring(v0.CloneCooldown) .. "s. Creates one combat clone with 30 HP and 24 movement speed. It attacks for 10 damage every 1.8s, with a 0.25s windup and 0.3s hit window. Survivors deal double damage to clones. Closest and Defend last 10s from spawn; Custom lasts 5s from its first attack attempt. Each additional living 007n7 reduces lifetime by 10%, capped at 40%. The clone disappears when its owner dies or leaves. Casting grants Invisibility IV and Undetectable I for " .. tostring(v0.InvisibilityTime) .. "s."
 elseif entry.Header == "INJECT" then
  entry.Text = "Cycle Mode: Closest / Defend / Custom. Closest attacks the nearest survivor or killer. Defend follows behind 007n7, engages within 16 studs of its owner and disengages beyond 24. Custom attacks the player you click or tap; the red target and Clone icon are visible only to you. Retargeting or changing modes never extends an active lifetime timer."
 end
end
return v0;]==========]},
{[==========[ReplicatedStorage/Modules/DamageRules]==========],[==========[return DamageRules]==========],[==========[local fbmN7ScaleDamage = DamageRules.ScaleDamage
function DamageRules.ScaleDamage(source, damage, target)
    local result = fbmN7ScaleDamage(source, damage)
    if source and source:IsA("Player") then source = source.Character end
    if target and target:IsA("Humanoid") then target = target.Parent end
    local players = workspace:FindFirstChild("Players")
    local survivors = players and players:FindFirstChild("Survivors")
    if target and target:GetAttribute("N7CombatClone") and survivors and source and source.Parent == survivors then return result * 2 end
    return result
end
return DamageRules]==========]},
{[==========[ReplicatedStorage/Modules/Hitboxes]==========],[==========[.ScaleDamage(creatorChar, rawDamage)]==========],[==========[.ScaleDamage(creatorChar, rawDamage, victimChar)]==========]},
{[==========[ReplicatedStorage/Modules/Util]==========],[==========[.ScaleDamage(damageSource, num)]==========],[==========[.ScaleDamage(damageSource, num, p26)]==========]},
{[==========[ServerScriptService/Server/Systems/Data/CombatStatistics]==========],[==========[ local attacker=rigs[creatorRig]]==========],[==========[ if creatorRig and creatorRig:GetAttribute("N7CombatClone") then
  local reference=creatorRig:FindFirstChild("N7CombatOwner")
  local owner=reference and rigs[reference.Value]
  if owner and not owner.ended and owner.player.UserId==creatorRig:GetAttribute("N7CloneOwner") then
   creator,creatorRig=owner.player,owner.rig
  end
 end
 local attacker=rigs[creatorRig]]==========]},
}
for _,entry in ipairs(entries) do
 local target=find(entry[1])
 assert(target and target:IsA("ModuleScript"), "Missing "..entry[1]..". Nothing changed.")
 local original=target.Source
 local source=original:gsub("\r\n","\n")
 if not source:find(entry[3],1,true) then
  local first,last=source:find(entry[2],1,true)
  assert(first and not source:find(entry[2],last+1,true), "Unrecognized source: "..entry[1]..". Nothing changed.")
  table.insert(changes,{target=target,before=original,after=source:sub(1,first-1)..entry[3]..source:sub(last+1)})
 end
end
local helperParent=assert(find("ReplicatedStorage/Modules"))
local existing=helperParent:FindFirstChild("N7CombatClones")
local helperSource=[==========[local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Rules = require(script.Rules)
local Network = require(ReplicatedStorage.Modules.Network)
local Controller = {}
local owners = setmetatable({}, {__mode = "k"})
local clients = setmetatable({}, {__mode = "k"})
local function living(rig)
    if not rig or not rig.Parent or rig:HasTag("Ghost") then return false end
    local humanoid = rig:FindFirstChildOfClass("Humanoid")
    return humanoid and humanoid.Health > 0 and rig.PrimaryPart and rig:IsDescendantOf(workspace)
end
local function playable(rig)
    local folder = workspace:FindFirstChild("Players")
    return living(rig) and folder and (rig.Parent == folder:FindFirstChild("Survivors") or rig.Parent == folder:FindFirstChild("Killers"))
end
local function candidates(owner)
    local result = {}
    local folder = workspace:FindFirstChild("Players")
    if folder then
        for _, role in ipairs({"Survivors", "Killers"}) do
            local team = folder:FindFirstChild(role)
            if team then
                for _, rig in ipairs(team:GetChildren()) do
                    if rig:IsA("Model") and playable(rig) and Rules.CanDamageTarget(owner, rig) and not rig:GetAttribute("N7CombatClone") then table.insert(result, rig) end
                end
            end
        end
    end
    return result
end
local function countN7(owner)
    local seen = {[owner] = true}
    local actors = require(ReplicatedStorage.Modules.Actors)
    for _, actor in pairs(actors.CurrentActors) do
        if actor.ActorName == "007n7" and playable(actor.Rig) then seen[actor.Rig] = true end
    end
    local folder = workspace:FindFirstChild("Players")
    local survivors = folder and folder:FindFirstChild("Survivors")
    if survivors then
        for _, rig in ipairs(survivors:GetChildren()) do
            if playable(rig) and (rig.Name == "007n7" or rig:GetAttribute("ActorDisplayName") == "007n7") then seen[rig] = true end
        end
    end
    local count = 0
    for _ in pairs(seen) do count += 1 end
    return count
end
local function connect(state, signal, callback)
    table.insert(state.connections, signal:Connect(callback))
end
local function disconnect(state)
    for _, link in ipairs(state.connections) do link:Disconnect() end
    table.clear(state.connections)
end
local function syncTimer(state)
    if state.closed or not state.ownerRig.Parent then return end
    local clone = state.clone
    state.ownerRig:SetAttribute("N7CloneEndsAt", clone and clone.deadline or nil)
    state.ownerRig:SetAttribute("N7CloneDuration", clone and clone.duration or nil)
end
local function stopPath(clone)
    if clone.pathRunning then pcall(function() clone.path:Stop() end);clone.pathRunning = false end
    if clone.rig.Parent then clone.humanoid:MoveTo(clone.rig.PrimaryPart.Position) end
end
local function removeClone(state, skipDestroy)
    local clone = state.clone
    if not clone then return end
    state.clone = nil
    clone.closed = true
    clone.generation += 1
    disconnect(clone)
    if clone.hitbox then clone.hitbox:Cancel();clone.hitbox = nil end
    if clone.path then pcall(function() clone.path:Destroy() end) end
    for _, track in pairs(clone.tracks) do pcall(function() track:Stop(0);track:Destroy() end) end
    if not skipDestroy and clone.rig.Parent then clone.rig:Destroy() end
    syncTimer(state)
end
local function cleanup(state)
    if state.closed then return end
    state.closed = true
    disconnect(state)
    removeClone(state)
    local rig = state.ownerRig
    if rig and rig.Parent then
        rig:SetAttribute("N7CloneEndsAt", nil)
        rig:SetAttribute("N7CloneDuration", nil)
        rig:SetAttribute("N7CloneMode", nil)
    end
    if state.targetValue and state.targetValue.Parent then state.targetValue:Destroy() end
    if owners[state.actor.Player] == state then owners[state.actor.Player] = nil end
end
local function setDeadline(state, deadline, duration)
    local clone = state.clone
    if not clone then return end
    if not clone.deadline or deadline < clone.deadline then
        clone.deadline = Rules.Deadline(clone.deadline, deadline)
        clone.duration = duration
        syncTimer(state)
    end
end
local function setMode(state, index)
    state.modeIndex = index
    state.mode = Rules.Modes[index]
    state.ownerRig:SetAttribute("N7CloneMode", state.mode)
    if state.clone then
        state.clone.target = nil
        if state.mode ~= "Custom" then
            local duration = Rules.Lifetime(state.clone.n7Count, false)
            setDeadline(state, state.clone.born + duration, duration)
        elseif state.clone.attemptedAt then
            local duration = Rules.Lifetime(state.clone.n7Count, true)
            setDeadline(state, state.clone.attemptedAt + duration, duration)
        end
    end
end
local function serverCreate(actor)
    local old = owners[actor.Player]
    if old then cleanup(old) end
    local state = {actor = actor, ownerRig = actor.Rig, connections = {}, closed = false, modeIndex = 1, mode = "Closest", lastSelection = -math.huge}
    owners[actor.Player] = state
    local oldTarget = actor.Rig:FindFirstChild("N7CombatTarget")
    if oldTarget then oldTarget:Destroy() end
    state.targetValue = Instance.new("ObjectValue")
    state.targetValue.Name = "N7CombatTarget"
    state.targetValue.Parent = actor.Rig
    setMode(state, 1)
    syncTimer(state)
    local function finish() cleanup(state) end
    connect(state, actor.Rig.Destroying, finish)
    connect(state, actor.Rig.AncestryChanged, function() if actor.Rig ~= state.ownerRig or not playable(state.ownerRig) then finish() end end)
    local humanoid = actor.Rig:FindFirstChildOfClass("Humanoid")
    if humanoid then connect(state, humanoid.Died, finish) end
    if actor.Player and actor.Player:IsA("Player") then
        connect(state, actor.Player.CharacterRemoving, function(rig) if rig == state.ownerRig then finish() end end)
        connect(state, Players.PlayerRemoving, function(player) if player == actor.Player then finish() end end)
    end
end
local function finiteVector(value)
    return typeof(value) == "Vector3" and value.X == value.X and value.Y == value.Y and value.Z == value.Z and math.abs(value.X) < 1e7 and math.abs(value.Y) < 1e7 and math.abs(value.Z) < 1e7
end
local function rayParameters(state)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = {state.actor.Rig}
    if state.clone then table.insert(exclude, state.clone.rig) end
    local hitboxes = workspace:FindFirstChild("Hitboxes")
    if hitboxes then table.insert(exclude, hitboxes) end
    params.FilterDescendantsInstances = exclude
    return params
end
if RunService:IsServer() then
    Network:SetConnection("N7CombatSelect", "REMOTE_EVENT", function(player, origin, direction)
        local state = owners[player]
        if not state or state.closed or state.mode ~= "Custom" or state.actor.Rig ~= state.ownerRig or not playable(state.ownerRig) or player.Character ~= state.actor.Rig then return end
        local now = os.clock()
        if now - state.lastSelection < .1 then return end
        state.lastSelection = now
        if not finiteVector(origin) or not finiteVector(direction) or direction.Magnitude < .01 or direction.Magnitude > 5001 then return end
        if (origin - state.actor.Rig.PrimaryPart.Position).Magnitude > 128 then return end
        local result = workspace:Raycast(origin, direction.Unit * 5000, rayParameters(state))
        local hit = result and result.Instance
        local target
        while hit and hit ~= workspace do
            if hit:IsA("Model") and playable(hit) then target = hit;break end
            hit = hit.Parent
        end
        if target and target ~= state.actor.Rig and not target:GetAttribute("N7CombatClone") then
            state.targetValue.Value = target
            if state.clone then state.clone.target = target end
        end
    end)
end
local function lineOfSight(clone, target)
    return require(ReplicatedStorage.Modules.Hitboxes):LineOfSight(clone.rig.PrimaryPart.Position, target)
end
local function blocked(clone)
    for _, name in ipairs({"Stunned", "AbilitiesDisabled", "Helpless", "HelplessLevel"}) do
        local value = clone.rig:GetAttribute(name)
        if value == true or (type(value) == "number" and value > 0) then return true end
    end
    return false
end
local function attack(state, target)
    local clone = state.clone
    if not clone or clone.closed or blocked(clone) then return end
    local now = workspace:GetServerTimeNow()
    if now < clone.nextAttack then return end
    clone.nextAttack = now + Rules.Cooldown
    clone.attacking = true
    clone.generation += 1
    local generation = clone.generation
    if not clone.attemptedAt then clone.attemptedAt = now end
    if state.mode == "Custom" then
        local duration = Rules.Lifetime(clone.n7Count, true)
        setDeadline(state, clone.attemptedAt + duration, duration)
    end
    stopPath(clone)
    local root = clone.rig.PrimaryPart
    local look = Vector3.new(target.PrimaryPart.Position.X, root.Position.Y, target.PrimaryPart.Position.Z)
    if (look - root.Position).Magnitude > .01 then root.CFrame = CFrame.lookAt(root.Position, look) end
    local track = clone.tracks.Attack
    if track then track:Play(.03, 1, clone.attackSpeed) end
    task.delay(Rules.Windup, function()
        if state.closed or clone.closed or state.clone ~= clone or generation ~= clone.generation or not living(clone.rig) then return end
        if not playable(target) or clone.target ~= target or blocked(clone) or not lineOfSight(clone, target) then clone.attacking = false;return end
        clone.hitbox = require(ReplicatedStorage.Modules.Hitboxes):CreateHitbox(clone.rig, {
            Size = Vector3.new(4, 5, 5), CFrameOffset = CFrame.new(0, 0, -2.5),
            Damage = Rules.Damage, Time = Rules.Linger, AbilityType = "MainAbility",
            FriendlyFire = true, HitMultiple = false, ExecuteOnKill = false,
            ExcludeChars = {state.actor.Rig}, Target = target,
            HitFilter = function(victim)
                return not clone.closed and not state.closed and playable(victim) and victim == target and victim ~= state.actor.Rig
            end,

        })
        task.delay(Rules.Linger, function()
            if clone.closed then return end
            clone.hitbox = nil
            clone.attacking = false
        end)
    end)
end
local function loadTrack(animator, id, looped, priority)
    if type(id) ~= "string" or id == "" then return end
    local animation = Instance.new("Animation")
    animation.AnimationId = id
    local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
    animation:Destroy()
    if ok then track.Looped = looped;track.Priority = priority;return track end
end
local function tickClone(state)
    local clone = state.clone
    if not clone or clone.closed then return end
    if state.closed then removeClone(state);return end
    if state.ownerRig ~= state.actor.Rig or not playable(state.ownerRig) then cleanup(state);return end
    if not living(clone.rig) or (clone.deadline and workspace:GetServerTimeNow() >= clone.deadline) then removeClone(state);return end
    local multiplier = 1
    local speeds = clone.rig:FindFirstChild("SpeedMultipliers")
    if speeds then
        for _, value in ipairs(speeds:GetChildren()) do
            if value:IsA("NumberValue") then multiplier *= math.max(0, value.Value) end
        end
    end
    clone.humanoid.WalkSpeed = blocked(clone) and 0 or Rules.Speed * multiplier
    if not playable(state.targetValue.Value) then state.targetValue.Value = nil end
    local ownerRoot = state.actor.Rig.PrimaryPart
    local target = Rules.Choose(state.mode, state.mode == "Custom" and state.targetValue.Value or clone.target, candidates(state.actor.Rig), ownerRoot.Position, clone.rig.PrimaryPart.Position)
    if state.mode == "Defend" and (clone.rig.PrimaryPart.Position - ownerRoot.Position).Magnitude > Rules.LeashRange then target = nil end
    clone.target = target
    if clone.attacking then return end
    if blocked(clone) then stopPath(clone);return end
    if target and (target.PrimaryPart.Position - clone.rig.PrimaryPart.Position).Magnitude <= Rules.AttackRange and lineOfSight(clone, target) then attack(state, target);return end
    local goal = target and target.PrimaryPart.Position or (state.mode == "Defend" and (ownerRoot.CFrame * CFrame.new(0, 0, 5)).Position or nil)
    if not goal or (goal - clone.rig.PrimaryPart.Position).Magnitude <= (target and 2 or 2.5) then stopPath(clone);return end
    if not clone.pathBusy and os.clock() >= clone.nextPath then
        clone.nextPath = os.clock() + .5
        clone.pathBusy = true
        task.spawn(function()
            if not clone.closed then
                clone.pathRunning = true
                pcall(function() clone.path:Run(goal) end)
            end
            clone.pathBusy = false
        end)
    end
end
local function serverClone(actor)
    local state = owners[actor.Player]
    if not state or state.closed or state.ownerRig ~= actor.Rig or not playable(actor.Rig) then return end
    removeClone(state)
    local util = require(ReplicatedStorage.Modules.Util)
    local originalArchivable = actor.Rig.Archivable
    actor.Rig.Archivable = true
    local ok, rig = pcall(function() return actor.Rig:Clone() end)
    actor.Rig.Archivable = originalArchivable
    if not ok or not rig then return end
    for _, tag in ipairs(rig:GetTags()) do rig:RemoveTag(tag) end
    for attribute in pairs(rig:GetAttributes()) do rig:SetAttribute(attribute, nil) end
    for _, item in ipairs(rig:GetDescendants()) do
        if item:IsA("Script") or item:IsA("LocalScript") or item:IsA("ForceField") or item:IsA("Highlight") or item.Name == "N7CombatTarget" or item:IsA("BillboardGui") then item:Destroy() end
    end
    for _, name in ipairs({"SpeedMultipliers", "ResistanceMultipliers"}) do
        local folder = rig:FindFirstChild(name)
        if folder then folder:ClearAllChildren() else folder = Instance.new("Folder");folder.Name = name;folder.Parent = rig end
    end
    local humanoid = rig:FindFirstChildOfClass("Humanoid")
    local root = rig.PrimaryPart or rig:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then rig:Destroy();return end
    rig.PrimaryPart = root
    rig.Name = "007n7Clone"
    rig:SetAttribute("N7CombatClone", true)
    rig:SetAttribute("N7CloneOwner", actor.Player.UserId)
    rig:SetAttribute("OwnerName", actor.Player.Name)
    rig:SetAttribute("Team", "Survivors")
    rig:SetAttribute("HitboxPriority", 1)
    rig:AddTag("SimulateSurvivor")
    humanoid.MaxHealth = Rules.Health
    humanoid.Health = Rules.Health
    humanoid.WalkSpeed = Rules.Speed
    humanoid.PlatformStand = false
    humanoid.AutoRotate = true
    humanoid.BreakJointsOnDeath = false
    humanoid:SetAttribute("Overheal", nil)
    util:FixCharacter(rig, "Survivors")
    util:AddHitboxes(rig, "Survivors")
    local map = workspace:FindFirstChild("Map")
    local ingame = map and map:FindFirstChild("Ingame")
    if not ingame then rig:Destroy();return end
    local ownerValue = Instance.new("ObjectValue")
    ownerValue.Name = "N7CombatOwner"
    ownerValue.Value = actor.Rig
    ownerValue.Parent = rig
    local noCollision = Instance.new("Folder")
    noCollision.Name = "N7OwnerNoCollision"
    noCollision.Parent = rig
    for _, part in ipairs(rig:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            for _, ownerPart in ipairs(actor.Rig:GetDescendants()) do
                if ownerPart:IsA("BasePart") and ownerPart.CanCollide then
                    local constraint = Instance.new("NoCollisionConstraint")
                    constraint.Part0, constraint.Part1 = part, ownerPart
                    constraint.Parent = noCollision
                end
            end
        end
    end
    rig.Parent = ingame
    rig:PivotTo(actor.Rig:GetPivot())
    for _, part in ipairs(rig:GetDescendants()) do
        if part:IsA("BasePart") and not part.Anchored then pcall(function() part:SetNetworkOwner(nil) end) end
    end
    local n7Count = countN7(actor.Rig)
    local duration = Rules.Lifetime(n7Count, state.mode == "Custom")
    local born = workspace:GetServerTimeNow()
    local clone = {rig = rig, humanoid = humanoid, connections = {}, closed = false, tracks = {}, generation = 0, born = born, n7Count = n7Count, duration = duration, nextAttack = born, nextPath = 0}
    state.clone = clone
    clone.path = require(ReplicatedStorage.Modules.SimplePath).new(rig, {AgentRadius = 2, AgentCanJump = true})
    if state.mode ~= "Custom" then clone.deadline = born + duration end
    local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) end
    local c00lkidd = require(ReplicatedStorage.Assets.Killers.c00lkidd.Config)
    clone.attackSpeed = Rules.AnimationSpeed(c00lkidd.PunchWindup)
    clone.tracks.Attack = loadTrack(animator, c00lkidd.Animations.Attack, false, Enum.AnimationPriority.Action)
    clone.tracks.Idle = loadTrack(animator, actor.Config.Animations.Idle, true, Enum.AnimationPriority.Idle)
    clone.tracks.Run = loadTrack(animator, actor.Config.Animations.Run or actor.Config.Animations.Walk, true, Enum.AnimationPriority.Movement)
    connect(clone, humanoid.Running, function(speed)
        local wanted = speed > .1 and "Run" or "Idle"
        for _, name in ipairs({"Run", "Idle"}) do
            local track = clone.tracks[name]
            if track then if name == wanted then if not track.IsPlaying then track:Play(.1) end else track:Stop(.1) end end
        end
    end)
    if clone.tracks.Idle then clone.tracks.Idle:Play(.1) end
    connect(clone, humanoid.Died, function() if state.clone == clone then removeClone(state) end end)
    connect(clone, rig.Destroying, function() if state.clone == clone then removeClone(state, true) end end)
    connect(clone, rig.AncestryChanged, function() if not rig:IsDescendantOf(workspace) and state.clone == clone then removeClone(state) end end)
    syncTimer(state)
    actor.AbilitiesDisabled = true
    for _, status in ipairs({"Invisibility", "Undetectable"}) do
        require(ReplicatedStorage.Modules.Statuses):ApplyStatus(actor.Rig, status, {Level = status == "Invisibility" and (actor.Config.InvisibilityLevel or 4) or 1, Duration = actor.Config.InvisibilityTime})
    end
    task.delay(actor.Config.CloneAbilitiesDisabledTime or 3, function()
        if not state.closed and owners[actor.Player] == state then actor.AbilitiesDisabled = false end
    end)
    task.spawn(function()
        while not clone.closed and not state.closed do
            local success, err = pcall(tickClone, state)
            if not success then warn("[N7 combat clone] " .. tostring(err));removeClone(state);break end
            task.wait(.1)
        end
    end)
end
local function clientCreate(actor)
    if actor.Player ~= Players.LocalPlayer then return end
    local prior = clients[actor.Rig]
    if prior then prior.cleanup() end
    local state = {connections = {}, closed = false}
    clients[actor.Rig] = state
    local highlight, icon
    local function clearMarker()
        if highlight then highlight:Destroy();highlight = nil end
        if icon then icon:Destroy();icon = nil end
    end
    function state.cleanup()
        if state.closed then return end
        state.closed = true
        disconnect(state)
        clearMarker()
        clients[actor.Rig] = nil
    end
    local function modeText()
        local mode = actor.Rig:GetAttribute("N7CloneMode") or "Closest"
        actor.Behavior.Abilities.Inject.FlavorText = "Mode: " .. mode
        clearMarker()
        local value = actor.Rig:FindFirstChild("N7CombatTarget")
        local target = value and value.Value
        if mode == "Custom" and playable(target) and target ~= actor.Rig then
            highlight = Instance.new("Highlight")
            highlight.Name = "N7SelectedTarget"
            highlight.Adornee = target
            highlight.FillColor = Color3.fromRGB(255, 30, 45)
            highlight.OutlineColor = Color3.fromRGB(255, 30, 45)
            highlight.FillTransparency = .85
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = Players.LocalPlayer.PlayerGui
            icon = Instance.new("BillboardGui")
            icon.Name = "N7SelectedTargetIcon"
            icon.Adornee = target:FindFirstChild("Head") or target.PrimaryPart
            icon.Size = UDim2.fromOffset(42, 42)
            icon.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
            icon.AlwaysOnTop = true
            local image = Instance.new("ImageLabel")
            image.Size = UDim2.fromScale(1, 1)
            image.BackgroundTransparency = 1
            image.Image = actor.Behavior.Abilities.Clone.Icon
            image.Parent = icon
            icon.Parent = Players.LocalPlayer.PlayerGui
        end
    end
    local watched
    local function bindTarget()
        local value = actor.Rig:FindFirstChild("N7CombatTarget")
        if value and value ~= watched then
            watched = value
            connect(state, value.Changed, modeText)
        end
        modeText()
    end
    connect(state, actor.Rig:GetAttributeChangedSignal("N7CloneMode"), modeText)
    connect(state, actor.Rig.ChildAdded, function(child) if child.Name == "N7CombatTarget" then bindTarget() end end)
    connect(state, actor.Rig.Destroying, state.cleanup)
    connect(state, actor.Rig.AncestryChanged, function() if not playable(actor.Rig) then state.cleanup() end end)
    local humanoid = actor.Rig:FindFirstChildOfClass("Humanoid")
    if humanoid then connect(state, humanoid.Died, state.cleanup) end
    connect(state, game:GetService("UserInputService").InputBegan, function(input, processed)
        if processed or state.closed or not playable(actor.Rig) or actor.Rig:GetAttribute("N7CloneMode") ~= "Custom" then return end
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local position = kind == Enum.UserInputType.Touch and Vector2.new(input.Position.X, input.Position.Y) or game:GetService("UserInputService"):GetMouseLocation()
        local inset = game:GetService("GuiService"):GetGuiInset()
        local ray = camera:ViewportPointToRay(position.X - inset.X, position.Y - inset.Y)
        Network:FireServerConnection("N7CombatSelect", "REMOTE_EVENT", ray.Origin, ray.Direction * 5000)
    end)
    local elapsed = 0
    connect(state, RunService.Heartbeat, function(dt)
        elapsed += dt
        if elapsed < .2 then return end
        elapsed = 0
        local value = watched and watched.Value
        if highlight and not playable(value) then clearMarker() end
    end)
    bindTarget()
end
function Controller.Install(behavior)
    if behavior.N7CombatInstalled then return end
    behavior.N7CombatInstalled = true
    local created, destroyed = behavior.Created, behavior.Destroyed
    behavior.Abilities.Clone.Callback = function(actor)
        if RunService:IsServer() then return serverClone(actor) end
    end
    behavior.Abilities.Inject.FlavorText = "Mode: Closest"
    behavior.Abilities.Inject.Callback = function(actor, index)
        if RunService:IsServer() then
            local state = owners[actor.Player]
            if not state or state.closed then return end
            setMode(state, state.modeIndex % #Rules.Modes + 1)
            return state.modeIndex
        elseif actor.Player == Players.LocalPlayer then
            local mode = Rules.Modes[index] or actor.Rig:GetAttribute("N7CloneMode") or "Closest"
            actor.Behavior.Abilities.Inject.FlavorText = "Mode: " .. mode
        end
    end
    behavior.Created = function(self, actor, ...)
        if created then created(self, actor, ...) end
        if RunService:IsServer() then serverCreate(actor) else clientCreate(actor) end
    end
    behavior.Destroyed = function(self, actor, ...)
        if RunService:IsServer() then
            local state = owners[actor.Player]
            if state and state.actor == actor then cleanup(state) end
        else
            local state = clients[actor.Rig]
            if state then state.cleanup() end
        end
        if destroyed then return destroyed(self, actor, ...) end
    end
end
return Controller
]==========]
local rulesSource=[==========[local Rules = {}
Rules.Modes = {"Closest", "Defend", "Custom"}
Rules.Health = 30
Rules.Speed = 24
Rules.Damage = 10
Rules.Cooldown = 1.8
Rules.Windup = .25
Rules.Linger = .3
Rules.AttackRange = 5
Rules.EngageRange = 16
Rules.LeashRange = 24
function Rules.Lifetime(count, custom)
    local penalty = math.min(.4, math.max(0, count - 1) * .1)
    return (custom and 5 or 10) * (1 - penalty)
end
function Rules.Deadline(previous, proposed)
    return previous and math.min(previous, proposed) or proposed
end
function Rules.CanDamageTarget(owner, victim)
    return victim ~= owner and victim ~= nil
end
function Rules.AnimationSpeed(nativeWindup)
    return math.max(.01, tonumber(nativeWindup) or .1) / Rules.Windup
end
function Rules.Choose(mode, current, candidates, ownerPosition, clonePosition)
    if mode == "Custom" then
        for _, rig in ipairs(candidates) do if rig == current then return rig end end
        return nil
    end
    if mode == "Defend" and current then
        for _, rig in ipairs(candidates) do
            if rig == current and (rig.PrimaryPart.Position - ownerPosition).Magnitude <= Rules.LeashRange then return rig end
        end
    end
    local nearest, distance
    for _, rig in ipairs(candidates) do
        local ownerDistance = (rig.PrimaryPart.Position - ownerPosition).Magnitude
        local targetDistance = (rig.PrimaryPart.Position - clonePosition).Magnitude
        if (mode ~= "Defend" or ownerDistance <= Rules.EngageRange) and (not distance or targetDistance < distance) then
            nearest, distance = rig, targetDistance
        end
    end
    return nearest
end
return Rules
]==========]
if existing then
 local rules=existing:FindFirstChild("Rules")
 assert(existing:IsA("ModuleScript") and existing.Source==helperSource and rules and rules:IsA("ModuleScript") and rules.Source==rulesSource,"N7CombatClones already exists with different code. Nothing changed.")
end
if #changes==0 and existing then print("n7 combat patch already installed.");return end
local backup=Instance.new("Folder")
backup.Name="N7CombatBackup_"..tostring(os.time())
backup.Parent=game:GetService("ServerStorage")
local created
local ok,err=pcall(function()
 if not existing then
  created=Instance.new("ModuleScript");created.Name="N7CombatClones";created.Source=helperSource
  local rules=Instance.new("ModuleScript");rules.Name="Rules";rules.Source=rulesSource;rules.Parent=created
  created.Parent=helperParent
  local added=Instance.new("ObjectValue");added.Name="CreatedHelper";added.Value=created;added.Parent=backup
  local installedHelper=Instance.new("StringValue");installedHelper.Name="InstalledHelper";installedHelper.Value=helperSource;installedHelper.Parent=added
  local installedRules=Instance.new("StringValue");installedRules.Name="InstalledRules";installedRules.Value=rulesSource;installedRules.Parent=added
 end
 for index,change in ipairs(changes) do
  local saved=Instance.new("ModuleScript");saved.Name="Source"..index;saved.Source=change.before;saved.Parent=backup
  local installed=Instance.new("StringValue");installed.Name="InstalledSource";installed.Value=change.after;installed.Parent=saved
  local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.target;target.Parent=saved
  change.target.Source=change.after
 end
end)
if not ok then
 for _,change in ipairs(changes) do pcall(function()change.target.Source=change.before end)end
 if created then created:Destroy()end
 backup:Destroy()
 error("Installation rolled back: "..tostring(err))
end
print("n7 combat clones installed. Restart Play. Backup: "..backup:GetFullName())
