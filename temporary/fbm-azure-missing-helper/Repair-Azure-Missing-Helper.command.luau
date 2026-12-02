local RunService = game:GetService("RunService")
assert(not RunService:IsRunning(), "Stop Play before applying this repair.")
local parent = game:GetService("ReplicatedStorage")
for _, name in ipairs({"Assets", "Killers", "Azure", "Behavior"}) do
    parent = assert(parent:FindFirstChild(name), "Missing Azure path component: " .. name .. ". Nothing changed.")
end
assert(parent:IsA("ModuleScript"), "Azure Behavior must be a ModuleScript. Nothing changed.")
local existing = parent:FindFirstChild("OptionalAnimations")
if existing then
    assert(existing:IsA("ModuleScript"), "OptionalAnimations exists but is not a ModuleScript. Nothing changed.")
    print("Azure OptionalAnimations already exists. Nothing changed; stop and restart Play. If the error remains, check whether another script removes this module.")
    return
end
local module = Instance.new("ModuleScript")
module.Name = "OptionalAnimations"
module.Source = [========[
local Support = {}
local durations = {GrabWindup=1, GrabShoot=.2, GrabShootFailed=.5, GrabShootSuccess=.45,
 GrabVictimSuccess=.45, GrabThrow=.3, GrabVictimThrow=.3, GolemStateEnter=1, GolemStateExit=1,
 GolemSpawn=4.8, WitherStartup=.4, Despawn=.4}
local function signal()
 local listeners = {}
 local event = {}
 function event:Connect(callback)
  local connection = {Connected=true}
  function connection:Disconnect() self.Connected=false; listeners[self]=nil end
  listeners[connection]=callback
  return connection
 end
 function event:Once(callback)
  local connection
  connection=self:Connect(function(...) connection:Disconnect();callback(...) end)
  return connection
 end
 function event:Wait()
  local thread=coroutine.running()
  self:Once(function(...) task.spawn(thread, ...) end)
  return coroutine.yield()
 end
 function event:Fire(...)
  local pending={}
  for connection,callback in pairs(listeners) do pending[connection]=callback end
  for connection,callback in pairs(pending) do if connection.Connected then task.spawn(callback, ...) end end
 end
 function event:Destroy() for connection in pairs(listeners) do connection:Disconnect() end end
 return event
end
local function read(track,key)
 if not track then return nil end
 local ok,value=pcall(function()return track[key]end)
 return ok and value or nil
end
local function invoke(track,key,...)
 if not track then return end
 local args=table.pack(...)
 pcall(function()track[key](track,table.unpack(args,1,args.n))end)
end
local function wrap(real,name)
 if type(real)=="table" and real.AzureOptionalTrack then return real end
 local state={AzureOptionalTrack=true,Name=name or "Optional",Looped=read(real,"Looped") or false,
  IsPlaying=false,Speed=1,TimePosition=0,WeightCurrent=1,WeightTarget=1}
 if not real and name and (name:match("Idle$") or name:match("Walk$") or name:match("Run$") or name:match("Loop$") or name=="GrabVictimHooked") then state.Looped=true end
 local fallback=durations[name] or .35
 local generation,destroyed=0,false
 local stopped,ended,keyframes=signal(),signal(),signal()
 local markers,connections={},{}
 local methods,proxy={},nil
 local function finish(stopReal)
  if not state.IsPlaying then return end
  state.IsPlaying=false;generation+=1
  if stopReal then invoke(real,"Stop",0) end
  stopped:Fire();ended:Fire()
 end
 if real then
  for _,key in {"Stopped","Ended"} do
   local event=read(real,key)
   if event then table.insert(connections,event:Connect(function()finish(false)end)) end
  end
 end
 function methods:Play(fade,weight,speed)
  if destroyed then return end
  generation+=1
  local token=generation
  state.IsPlaying=true;state.Speed=speed or state.Speed;state.TimePosition=0
  invoke(real,"Play",fade,weight,speed)
  local began=os.clock()
  local function poll()
   if destroyed or generation~=token or not state.IsPlaying or state.Looped then return end
   local length=read(real,"Length") or 0
   local elapsed=os.clock()-began
   local duration=length>0 and length or fallback
   if elapsed>=math.min(duration/math.max(.01,math.abs(state.Speed))+.05,30) then finish(true)
   else task.delay(.05,poll) end
  end
  if not state.Looped then task.delay(.05,poll) end
 end
 function methods:Stop(fade) invoke(real,"Stop",fade);finish(false) end
 function methods:AdjustSpeed(speed) state.Speed=speed;invoke(real,"AdjustSpeed",speed) end
 function methods:AdjustWeight(weight,fade) state.WeightCurrent=weight;state.WeightTarget=weight;invoke(real,"AdjustWeight",weight,fade) end
 function methods:GetMarkerReachedSignal(marker)
  if real then local ok,event=pcall(function()return real:GetMarkerReachedSignal(marker)end);if ok and event then return event end end
  if not markers[marker] then markers[marker]=signal() end
  return markers[marker]
 end
 function methods:Destroy()
  if destroyed then return end
  destroyed=true;generation+=1;self:Stop(0)
  for _,connection in connections do connection:Disconnect() end
  stopped:Destroy();ended:Destroy();keyframes:Destroy()
  for _,event in pairs(markers) do event:Destroy() end
  invoke(real,"Destroy")
 end
 proxy=setmetatable({}, {
  __index=function(_,key)
   if methods[key] then return methods[key] end
   if key=="Stopped" then return stopped elseif key=="Ended" then return ended elseif key=="KeyframeReached" then return read(real,key) or keyframes end
   if key=="Length" then local length=read(real,"Length");return length and length>0 and length or fallback end
   if state[key]~=nil then return state[key] end
   return read(real,key)
  end,
  __newindex=function(_,key,value)
   state[key]=value
   if real then pcall(function()real[key]=value end) end
  end,
 })
 return proxy
end
function Support.LoadAnimator(animator,id,name)
 local real
 if animator and type(id)=="string" and id~="" and id~="rbxassetid://0" then
  local animation
  local ok,value=pcall(function()
   animation=Instance.new("Animation");animation.AnimationId=id
   return animator:LoadAnimation(animation)
  end)
  if animation then animation:Destroy() end
  if ok then real=value end
 end
 return wrap(real,name)
end
function Support.Load(_,rig,id,_,name)
 local animator=rig and rig:FindFirstChildWhichIsA("Animator",true)
 if not animator and rig then
  local controller=rig:FindFirstChildOfClass("Humanoid") or rig:FindFirstChildOfClass("AnimationController")
  if controller then animator=Instance.new("Animator");animator.Parent=controller end
 end
 return Support.LoadAnimator(animator,id,name)
end
function Support.Prepare(actor)
 if type(actor.Config.Animations)~="table" then actor.Config.Animations={} end
 if type(actor.Animations)~="table" then actor.Animations={} end
end
function Support.Track(actor,name)
 Support.Prepare(actor)
 local current=actor.Animations[name]
 local track
 if current then track=wrap(current,name)
 else track=Support.Load(nil,actor.Rig,actor.Config.Animations[name],false,name) end
 actor.Animations[name]=track
 return track
end
function Support.Table(tracks)
 return setmetatable(tracks or {},{__index=function(self,name)
  local track=wrap(nil,name);rawset(self,name,track);return track
 end})
end
return Support
]========]
module.Parent = parent
print("Restored Azure OptionalAnimations. Behavior and Config were preserved. Start a fresh Play session.")
