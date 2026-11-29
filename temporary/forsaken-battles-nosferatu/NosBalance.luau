local Util=require(game.ReplicatedStorage.Modules.Util)
local Balance={}
function Balance.ProjectileFrame(projectile)
 local frame=projectile and(projectile.PreviousCFrame or projectile.InitialCFrame)
 if typeof(frame)=="CFrame"then return frame end
 local model=projectile and projectile.Model
 if model and model.Parent then
  if model:IsA("BasePart")then return model.CFrame end
  if model:IsA("Model")then return model:GetPivot()end
 end
end
function Balance.Redirect(actor,projectile)
 if not projectile or projectile.State~="Running"then return false end
 local mobile=actor.Player:GetAttribute("Device")=="Mobile"
 local aim=Util:GetPlayerMousePosition(actor.Player,mobile,true)
 -- Cursor retrieval may yield while collision/expiry clears the projectile table.
 if projectile.State~="Running"then return false end
 local frame=Balance.ProjectileFrame(projectile)
 if not frame then return false end
 local delta=typeof(aim)=="Vector3"and aim-frame.Position or frame.LookVector
 local magnitude=delta.Magnitude
 local direction=magnitude>.001 and magnitude<math.huge and delta.Unit or frame.LookVector
 local config=actor.Config.Bats
 local velocity=direction*config.ProjectileSpeed*(config.RedirectSpeedMultiplier or 4)
 projectile.InitialTick=os.clock();projectile.InitialCFrame=frame;projectile.PreviousCFrame=frame;projectile.InitialVelocity=velocity
 projectile:ClientCallback("RedirectEvent",{newCFrame=frame,newVelocity=velocity})
 return true
end
function Balance.ImpactPosition(projectile,actor)
 local frame=Balance.ProjectileFrame(projectile)
 if frame then return frame.Position end
 local root=actor and actor.Rig and actor.Rig.PrimaryPart
 return root and root.Position
end
function Balance.AppendTrailEnd(actor,points,config,params)
 if not actor.Rig or not actor.Rig.Parent or not actor.Rig.PrimaryPart then return end
 local position=actor:GetPivot().Position
 local hit=workspace:Raycast(position,Vector3.new(0,-30,0),params)
 local ground=hit and hit.Position or position+Vector3.new(0,-30,0)
 local normal=hit and hit.Normal or Vector3.new(0,1,0)
 local frame=CFrame.new(ground,ground+normal)+Vector3.new(0,.15,0)
 local previous=points[#points]
 if previous and(previous.CFrame.Position-frame.Position).Magnitude<=.05 then return end
 local endpoint=Instance.new("Attachment");endpoint.CFrame=frame;endpoint.Parent=workspace.Terrain
 if previous then local beam=config.BeamTemplate:Clone();beam.Attachment0=previous;beam.Attachment1=endpoint;beam.Parent=endpoint end
 table.insert(points,endpoint)
 return endpoint
end
return Balance
