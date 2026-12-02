local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local Util = require(game.ReplicatedStorage.Modules.Util)
local Collisions = {}
local links = {}
local rigs = {}
local function disconnect(list) for _, link in list do link:Disconnect() end end
function Collisions.Destroy()
    disconnect(links);table.clear(links)
    for _, state in rigs do disconnect(state.links) end
    table.clear(rigs)
end
local function bind(rig, role)
    if not rig:IsA("Model") or rigs[rig] or rig:HasTag("Ghost") then return end
    local state = {links = {}, parent = rig.Parent, configured = setmetatable({}, {__mode = "k"})}
    rigs[rig] = state
    local function part(part)
        if not part:IsA("BasePart") or state.configured[part] or rig:HasTag("Ghost") then return end
        if part.Parent ~= rig and part ~= rig.PrimaryPart then return end
        if part.Name == "CollisionHitbox" then
            part.CollisionGroup = role
            part.CanCollide = true
            part.CanQuery = true
        elseif part.Name == "QueryHitbox" then
            part.CollisionGroup = role
            part.CanCollide = false
            part.CanQuery = true
        elseif part == rig.PrimaryPart then part.CollisionGroup = role
        else return end
        state.configured[part] = true
    end
    table.insert(state.links, rig.DescendantAdded:Connect(part))
    table.insert(state.links, rig.AncestryChanged:Connect(function()
        if rig.Parent ~= state.parent then disconnect(state.links);rigs[rig] = nil end
    end))
    task.spawn(function()
        local root = rig.PrimaryPart or rig:FindFirstChild("HumanoidRootPart") or rig:WaitForChild("HumanoidRootPart", 10)
        local humanoid = rig:WaitForChild("Humanoid", 10)
        if not root or not humanoid or not rigs[rig] or rig:HasTag("Ghost") then return end
        if not rig.PrimaryPart then rig.PrimaryPart = root end
        if not rig:FindFirstChild("CollisionHitbox") or not rig:FindFirstChild("QueryHitbox") then
            local actor = Util:GetActor(rig)
            Util:AddHitboxes(actor or rig, role)
        end
        for _, item in rig:GetDescendants() do part(item) end
    end)
end
function Collisions.Start()
    if not RunService:IsServer() then return end
    Collisions.Destroy()
    for _, role in {"Survivors", "Killers"} do
        if not PhysicsService:IsCollisionGroupRegistered(role) then PhysicsService:RegisterCollisionGroup(role) end
    end
    for _, first in {"Survivors", "Killers"} do
        for _, second in {"Survivors", "Killers"} do PhysicsService:CollisionGroupSetCollidable(first, second, true) end
    end
    local folder = workspace:WaitForChild("Players")
    for _, role in {"Survivors", "Killers"} do
        local group = folder:WaitForChild(role)
        table.insert(links, group.ChildAdded:Connect(function(rig) bind(rig, role) end))
        for _, rig in group:GetChildren() do bind(rig, role) end
    end
end
return Collisions
