local Util=require(game.ReplicatedStorage.Modules.Util)
local Support={}
local function nextSerial(rig)
 local serial=(rig:GetAttribute("FBRagingSerial")or 0)+1
 rig:SetAttribute("FBRagingSerial",serial)
 return serial
end
function Support.StartRage(actor)
 local rig=actor.Rig
 nextSerial(rig)
 rig:SetAttribute("FBRagingActive",true)
 rig:SetAttribute("FBRagingLingerUntil",nil)
 Util:GiveInvincible(rig,"Raging")
end
function Support.EndRage(actor)
 local rig=actor.Rig
 if not rig:GetAttribute("FBRagingActive") then return end
 rig:SetAttribute("FBRagingActive",nil)
 local serial=nextSerial(rig)
 local duration=actor.Config.RagingPaceInvincibilityLinger or 1.5
 rig:SetAttribute("FBRagingLingerUntil",workspace:GetServerTimeNow()+duration)
 task.delay(duration,function()
  if rig:GetAttribute("FBRagingSerial")~=serial then return end
  rig:SetAttribute("FBRagingLingerUntil",nil)
  Util:RemoveInvincible(rig,"Raging")
 end)
end
function Support.Destroy(actor)
 local rig=actor.Rig
 if not rig then return end
 rig:SetAttribute("FBRagingActive",nil)
 nextSerial(rig)
 rig:SetAttribute("FBRagingLingerUntil",nil)
 Util:RemoveInvincible(rig,"Raging")
end
function Support.IsProtected(rig,parryBypass)
 local invincible=rig:GetAttribute("Invincible")
 if not invincible then return false end
 local deadline=rig:GetAttribute("FBRagingLingerUntil")
 if parryBypass and invincible==1 and type(deadline)=="number"and workspace:GetServerTimeNow()<deadline then return false end
 return true
end
function Support.GashingRecovered(actor,hit)
 actor.State.GashingBeheadUntil=hit and workspace:GetServerTimeNow()+(actor.Config.GashingBeheadGrace or 1.5)or nil
end
function Support.SkipBeheadSlow(actor)
 local deadline=actor.State.GashingBeheadUntil
 return type(deadline)=="number"and workspace:GetServerTimeNow()<deadline
end
return Support
