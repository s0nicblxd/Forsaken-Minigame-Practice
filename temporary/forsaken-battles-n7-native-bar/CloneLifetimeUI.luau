local RunService=game:GetService("RunService")
local UI={}
local attached=setmetatable({},{__mode="k"})
function UI.Attach(character,actor)
 assert(RunService:IsClient(),"Clone lifespan UI is client-only")
 if attached[character]then return attached[character]end
 local player=game:GetService("Players").LocalPlayer
 local ability=assert(actor and actor.Behavior and actor.Behavior.Abilities.Clone,"Missing Clone ability")
 local previous={Duration=ability.ChargeDuration,Recharge=ability.CurrentRecharge,Inverted=ability.RechargeInverted}
 local connections={}
 local alive=true
 local showing=false
 local recharge
 local function reset()
  if showing then
   ability.ChargeDuration=previous.Duration;ability.CurrentRecharge=previous.Recharge;ability.RechargeInverted=previous.Inverted
   showing=false
  end
  if recharge and recharge.Parent then recharge.Visible=false end
 end
 local function cleanup()
  if not alive then return end
  alive=false;attached[character]=nil
  for _,connection in connections do connection:Disconnect()end
  reset()
 end
 local function render()
  if not alive then return end
  if not character.Parent then cleanup();return end
  local deadline=character:GetAttribute("N7CloneEndsAt")
  local duration=character:GetAttribute("N7CloneDuration")
  local remaining=type(deadline)=="number"and math.max(0,deadline-workspace:GetServerTimeNow())or 0
  if remaining<=0 or type(duration)~="number"or duration<=0 then reset();return end
  showing=true
  ability.ChargeDuration=duration;ability.CurrentRecharge=math.clamp(duration-remaining,0,duration);ability.RechargeInverted=true
  local gui=player:FindFirstChild("PlayerGui")
  local main=gui and gui:FindFirstChild("MainUI")
  local container=main and main:FindFirstChild("AbilityContainer",true)
  local button=container and container:FindFirstChild("Clone")
  local charges=button and button:FindFirstChild("Charges")
  local native=charges and charges:FindFirstChild("Recharge")
  if recharge~=native then if recharge and recharge.Parent then recharge.Visible=false end;recharge=native end
  if recharge and recharge:FindFirstChild("Fill")then
   charges.Text="";charges.Visible=true
   recharge.Fill.Size=UDim2.fromScale(math.clamp(remaining/duration,0,1),1);recharge.Visible=true
  end
 end
 attached[character]=cleanup
 table.insert(connections,RunService.RenderStepped:Connect(render))
 table.insert(connections,character:GetAttributeChangedSignal("N7CloneEndsAt"):Connect(render))
 table.insert(connections,character:GetAttributeChangedSignal("N7CloneDuration"):Connect(render))
 table.insert(connections,character.Destroying:Connect(cleanup))
 table.insert(connections,character.AncestryChanged:Connect(function(_,parent)if not parent then cleanup()end end))
 local hum=character:FindFirstChildOfClass("Humanoid")
 if hum then
  table.insert(connections,hum.Died:Connect(cleanup))
  table.insert(connections,hum.HealthChanged:Connect(function(health)if health<=0 then cleanup()end end))
  if hum.Health<=0 then cleanup();return cleanup end
 end
 render()
 return cleanup
end
return UI
