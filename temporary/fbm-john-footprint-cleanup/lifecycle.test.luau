local function signal()
 local callbacks = {}
 local event = {}
 function event:Connect(fn)
  local c = {Connected=true}
  function c:Disconnect() self.Connected=false end
  callbacks[c]=fn
  return c
 end
 function event:Fire(...) for c,fn in pairs(callbacks) do if c.Connected then fn(...) end end end
 return event
end
workspace = {}
local players = {PlayerRemoving=signal()}
game = {}
function game:GetService(name) if name == "RunService" then return {IsServer=function() return true end} end return players end
local nativeTypeof = typeof
typeof = function(value) if type(value)=="table" and value.isInstance then return "Instance" end return nativeTypeof(value) end
local function actor()
 local h = {Health=100,Died=signal()}
 local rig = {Destroying=signal(),AncestryChanged=signal(),inside=true}
 function rig:FindFirstChildOfClass() return h end
 function rig:IsDescendantOf() return self.inside end
 return {Rig=rig,Player={},humanoid=h}
end
local function shadow()
 local folder = {Parent=workspace,children={}}
 function folder:GetChildren() local t={} for s in pairs(self.children) do table.insert(t,s) end return t end
 function folder:Destroy() self.Parent=nil end
 local s = {isInstance=true,Parent=folder}
 folder.children[s]=true
 function s:Destroy() if self.Parent and self.Parent.children then self.Parent.children[self]=nil end self.Parent=nil end
 return s,folder
end
local v1 = {Abilities={DigitalFootprint={}}}
function v1.Created() end
function v1.Destroyed(_,a) a.destroyed=true end
v1.Abilities.DigitalFootprint.Callback = function(a) local s=shadow();return s end

local fbmFootprintCreated = v1.Created
local fbmFootprintDestroyed = v1.Destroyed
local fbmFootprintCallback = v1.Abilities.DigitalFootprint.Callback
local function fbmClearFootprints(actor)
    local state = actor.FBMFootprints
    if not state or state.closed then return end
    state.closed = true
    for _, connection in ipairs(state.connections) do connection:Disconnect() end
    table.clear(state.connections)
    for shadow in pairs(state.shadows) do
        if shadow.Parent then shadow:Destroy() end
    end
    table.clear(state.shadows)
    for folder in pairs(state.folders) do
        if folder.Parent and #folder:GetChildren() == 0 then folder:Destroy() end
    end
    table.clear(state.folders)
end
v1.Created = function(self, actor, ...)
    if game:GetService("RunService"):IsServer() then
        local rig = actor.Rig
        local state = {closed = false, connections = {}, shadows = {}, folders = {}}
        actor.FBMFootprints = state
        local function clear() fbmClearFootprints(actor) end
        local humanoid = rig:FindFirstChildOfClass("Humanoid")
        if humanoid then table.insert(state.connections, humanoid.Died:Connect(clear)) end
        table.insert(state.connections, rig.Destroying:Connect(clear))
        table.insert(state.connections, rig.AncestryChanged:Connect(function()
            if not rig:IsDescendantOf(workspace) then clear() end
        end))
        table.insert(state.connections, game:GetService("Players").PlayerRemoving:Connect(function(player)
            if player == actor.Player then clear() end
        end))
    end
    return fbmFootprintCreated(self, actor, ...)
end
v1.Abilities.DigitalFootprint.Callback = function(actor, ...)
    if not game:GetService("RunService"):IsServer() then return fbmFootprintCallback(actor, ...) end
    local state = actor.FBMFootprints
    local humanoid = actor.Rig and actor.Rig:FindFirstChildOfClass("Humanoid")
    if not state or state.closed or not humanoid or humanoid.Health <= 0 then return end
    local shadow = fbmFootprintCallback(actor, ...)
    if typeof(shadow) == "Instance" then
        state.shadows[shadow] = true
        if shadow.Parent then state.folders[shadow.Parent] = true end
        if state.closed then shadow:Destroy() end
    end
    return shadow
end
v1.Destroyed = function(self, actor, ...)
    if game:GetService("RunService"):IsServer() then fbmClearFootprints(actor) end
    return fbmFootprintDestroyed(self, actor, ...)
end

local a,b=actor(),actor()
v1:Created(a);v1:Created(b)
local sa=v1.Abilities.DigitalFootprint.Callback(a)
local sb=v1.Abilities.DigitalFootprint.Callback(b)
a.humanoid.Health=0;a.humanoid.Died:Fire()
assert(sa.Parent==nil and sb.Parent~=nil, "Death must remove only the owner's puddles")
assert(v1.Abilities.DigitalFootprint.Callback(a)==nil, "Dead owner cannot place")
v1:Destroyed(a);assert(a.destroyed)
players.PlayerRemoving:Fire(b.Player);assert(sb.Parent==nil)
local c=actor();v1:Created(c)
local sc=v1.Abilities.DigitalFootprint.Callback(c)
c.Rig.inside=false;c.Rig.AncestryChanged:Fire();assert(sc.Parent==nil)
v1:Destroyed(c)
print("PASS footprint lifecycle: death, departure, removal, owner isolation, dead placement, idempotent cleanup")
