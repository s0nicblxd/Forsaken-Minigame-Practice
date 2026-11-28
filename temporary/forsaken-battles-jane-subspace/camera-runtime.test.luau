local matrix={}
local function frame(x,yaw)return setmetatable({X=x,Yaw=yaw},matrix)end
function matrix.__mul(a,b)return frame(a.X+b.X,a.Yaw+b.Yaw)end
local CFrame={new=function(v)return frame(v and v.X or 0,0)end,Angles=function(x,y,z)return frame(0,y)end}
local workspace={CurrentCamera={CFrame=frame(0,0)}}
local Enum={RenderPriority={Camera={Value=100}}}
local v_u_299=workspace.CurrentCamera
local v_u_314=v_u_299.CFrame
local v_u_302=.5
local v_u_7={NextRenderName=function()return "ChargeShake"end}
local callback,priority
local v310={BindToRenderStep=function(_,name,order,fn)priority=order;callback=fn end,Destroy=function(self)self.destroyed=true end}
v310:BindToRenderStep(v_u_7.NextRenderName(), Enum.RenderPriority.Camera.Value+1, function(p315, p316, _)
						-- upvalues: (ref) v_u_314, (copy) v_u_299, (ref) v_u_302
						if workspace.CurrentCamera~=v_u_299 then return end
                        v_u_314 = v_u_299.CFrame
						local v317 = v_u_302
						local v318 = math.min(v317, 0.75)
						local v319 = v_u_299
						v319.CFrame = v319.CFrame * (CFrame.new(p315) * CFrame.Angles(p316.X * v318, p316.Y * v318, p316.Z * v318))
					end)
local function restoreCrystalCamera()
                        if workspace.CurrentCamera==v_u_299 then v_u_299.CFrame=v_u_314 end
                    end
assert(priority==101,"charge shake does not run after the normal camera")
local v_u_3={Heartbeat={Wait=function()return 1/60 end}}
local v303
for i=1,4 do
 local yaw=i*.3
 v_u_299.CFrame=frame(i,yaw)
 callback({X=.05,Y=0,Z=0},{X=0,Y=.2,Z=0},false)
 assert(math.abs(v_u_299.CFrame.Yaw-(yaw+.1))<1e-9,"shake stopped composing with live camera movement")
v303 = v_u_3.Heartbeat:Wait()
                        restoreCrystalCamera()
 assert(math.abs(v_u_299.CFrame.Yaw-yaw)<1e-9 and v_u_299.CFrame.X==i,"holding charge reset the camera to its initial snapshot")
end
if v310 then
						v310:Destroy()
                        restoreCrystalCamera()
					end
assert(v310.destroyed and math.abs(v_u_299.CFrame.Yaw-1.2)<1e-9,"release snapped camera back")
local old=v_u_299.CFrame
workspace.CurrentCamera={CFrame=frame(99,9)}
callback({X=1,Y=0,Z=0},{X=0,Y=1,Z=0},false)
restoreCrystalCamera()
assert(v_u_299.CFrame==old and workspace.CurrentCamera.CFrame.Yaw==9,"stale charge callback touched replaced camera")
print("PASS actual charge render/heartbeat/cleanup: camera input retained over frames, shake composition, post-camera priority, release orientation and replacement-camera safety")
