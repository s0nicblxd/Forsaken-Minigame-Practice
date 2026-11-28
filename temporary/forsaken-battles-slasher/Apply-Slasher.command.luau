assert(not game:GetService("RunService"):IsRunning(),"Stop Play mode first.")
local changes={{path=[========[
ReplicatedStorage/Assets/Killers/Slasher/Config]========],edits={{[========[
BeheadDamage = l_workspace_Attribute_0 and 50 or 20,]========],[========[
BeheadDamage = l_workspace_Attribute_0 and 50 or 25,
    RagingPaceInvincibilityLinger = 1.5,
    GashingBeheadGrace = 1.5,]========]}}},
{path=[========[
ReplicatedStorage/Assets/Killers/Slasher/Behavior]========],edits={{[========[
local v11 = require(l_ReplicatedStorage_0.Modules.Util);]========],[========[
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);]========]},{[========[
v11:RemoveInvincible(l_Rig_0, "Raging");]========],[========[
SlasherSupport.EndRage(v54);]========]},{[========[
v11:GiveInvincible(v116.Rig, "Raging");]========],[========[
SlasherSupport.StartRage(v116);]========]},{[========[
Size = if v97 then Vector3.new(2, 3, 2, 0) else Vector3.new(8, 4, 8, 0),]========],[========[
Size = Vector3.new(8, 4, 8, 0),]========]},{[========[
local l_Rig_2 = v76.Rig;]========],[========[
local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);]========]},{[========[
if not v78 then
                            v15:ApplyStatus(l_Rig_2, "Slowness",]========],[========[
if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness",]========]},{[========[
v89.Cache.GashingWoundStart:Play(0.05);]========],[========[
v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);]========]},{[========[
v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);]========],[========[
SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);]========]},{[========[
Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]]========],[========[
Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;]========]}}},
{path=[========[
ReplicatedStorage/Assets/Survivors/Guest1337/Behavior]========],edits={{[========[
HitMultiple = not not v80,]========],[========[
HitMultiple = not not v80,
                        BypassRagingPaceLinger = v80 == true,]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Slasher/Config]========],edits={{[========[
BeheadDamage = l_workspace_Attribute_0 and 50 or 20,]========],[========[
BeheadDamage = l_workspace_Attribute_0 and 50 or 25,
    RagingPaceInvincibilityLinger = 1.5,
    GashingBeheadGrace = 1.5,]========]}}},
{path=[========[
ServerStorage/Assets/Killers/Slasher/Behavior]========],edits={{[========[
local v11 = require(l_ReplicatedStorage_0.Modules.Util);]========],[========[
local v11 = require(l_ReplicatedStorage_0.Modules.Util);
local SlasherSupport = require(l_ReplicatedStorage_0.Modules.SlasherSupport);]========]},{[========[
v11:RemoveInvincible(l_Rig_0, "Raging");]========],[========[
SlasherSupport.EndRage(v54);]========]},{[========[
v11:GiveInvincible(v116.Rig, "Raging");]========],[========[
SlasherSupport.StartRage(v116);]========]},{[========[
Size = if v97 then Vector3.new(2, 3, 2, 0) else Vector3.new(8, 4, 8, 0),]========],[========[
Size = Vector3.new(8, 4, 8, 0),]========]},{[========[
local l_Rig_2 = v76.Rig;]========],[========[
local l_Rig_2 = v76.Rig;
                    local skipBeheadSlow = SlasherSupport.SkipBeheadSlow(v76);]========]},{[========[
if not v78 then
                            v15:ApplyStatus(l_Rig_2, "Slowness",]========],[========[
if not v78 and not skipBeheadSlow then
                            v15:ApplyStatus(l_Rig_2, "Slowness",]========]},{[========[
v89.Cache.GashingWoundStart:Play(0.05);]========],[========[
v89.State.GashingBeheadUntil = nil;
                    v89.Cache.GashingWoundStart:Play(0.05);]========]},{[========[
v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);]========],[========[
SlasherSupport.GashingRecovered(v89, v97 ~= nil);
                        v89.AbilitiesDisabled = false;
                        l_wait_0(1.5);]========]},{[========[
Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]]========],[========[
Destroyed = function(_, v134) --[[ Line: 691 ]] --[[ Name: Destroyed ]]
        if v26 then SlasherSupport.Destroy(v134); end;]========]}}},
{path=[========[
ServerStorage/Assets/Survivors/Guest1337/Behavior]========],edits={{[========[
HitMultiple = not not v80,]========],[========[
HitMultiple = not not v80,
                        BypassRagingPaceLinger = v80 == true,]========]}}},
{path=[========[
ReplicatedStorage/Modules/Hitboxes]========],edits={{[========[
local Hitboxes = {}]========],[========[
local SlasherSupport = require(ReplicatedStorage.Modules.SlasherSupport)
local Hitboxes = {}]========]},{[========[
AbilityType = params.AbilityType or nil,]========],[========[
AbilityType = params.AbilityType or nil,
        BypassRagingPaceLinger = params.BypassRagingPaceLinger == true,]========]},{[========[
if victimHumanoid.Parent:GetAttribute("Invincible") then]========],[========[
if SlasherSupport.IsProtected(victimHumanoid.Parent, config.BypassRagingPaceLinger) then]========]}}}}
local helperSource=[========[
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
]========]
local function find(path)
 local object=game
 for name in path:gmatch("[^/]+")do object=object:FindFirstChild(name);assert(object,"Missing "..path)end
 return object
end
local modules=game.ReplicatedStorage.Modules
local existing=modules:FindFirstChild("SlasherSupport")
assert(not existing or(existing:IsA("ModuleScript")and existing.Source==helperSource),"Different SlasherSupport helper exists. Nothing changed.")
local planned={}
for _,change in changes do
 change.object=find(change.path);change.before=change.object.Source
 local source=change.before
 for _,edit in change.edits do
  if not source:find(edit[2],1,true)then
   local first,last=source:find(edit[1],1,true)
   assert(first and not source:find(edit[1],last+1,true),"Unsupported or ambiguous Source: "..change.path..". Nothing changed; send its current Source.")
   source=source:sub(1,first-1)..edit[2]..source:sub(last+1)
  end
 end
 change.after=source
 if source~=change.before then table.insert(planned,change)end
end
if #planned==0 and existing then print("Slasher update already installed.");return end
local backup=Instance.new("Folder");backup.Name="SlasherBackup_"..os.time()
for i,change in planned do
 local saved=Instance.new("StringValue");saved.Name=tostring(i);saved.Value=change.before;saved.Parent=backup
 local target=Instance.new("ObjectValue");target.Name="Target";target.Value=change.object;target.Parent=saved
end
backup.Parent=game.ServerStorage
local helper=existing or Instance.new("ModuleScript")
local ok,err=pcall(function()
 if not existing then helper.Name="SlasherSupport";helper.Source=helperSource;helper.Parent=modules end
 for _,change in planned do change.object.Source=change.after end
end)
if not ok then
 for _,change in planned do pcall(function()change.object.Source=change.before end)end
 if not existing then helper:Destroy()end
 error("Update failed; original Sources restored: "..tostring(err))
end
if not existing then local target=Instance.new("ObjectValue");target.Name="AddedHelper";target.Value=helper;target.Parent=backup end
print("Slasher updated, including Guest parry exception for Raging Pace linger. Save and restart Play. Backup: "..backup:GetFullName())
