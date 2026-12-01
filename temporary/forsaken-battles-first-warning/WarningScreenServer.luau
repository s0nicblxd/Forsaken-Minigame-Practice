local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local remote = ReplicatedStorage:WaitForChild("FBSensitivityWarning")
local allowed = {EpilepsyMode = true, SensitiveMusicMode = true, SensitiveSFXMode = true}
local lastRequest = {}
remote.OnServerInvoke = function(player, action, key, requested)
    local data = player:FindFirstChild("PlayerData")
    local misc = data and data:FindFirstChild("Misc")
    local flag = misc and misc:FindFirstChild("HasDoneWarning")
    if not flag or not flag:IsA("BoolValue") then return false end
    if action == "Acknowledge" then
        flag.Value = true
        return true
    end
    if action ~= "Setting" or not allowed[key] or type(requested) ~= "boolean" then return false end
    local now = os.clock()
    if lastRequest[player] and now - lastRequest[player] < .1 then return false end
    lastRequest[player] = now
    local settings = data:FindFirstChild("Settings")
    local accessibility = settings and settings:FindFirstChild("Accessibility")
    local value = accessibility and accessibility:FindFirstChild(key)
    if not value or not value:IsA("BoolValue") then return false end
    value.Value = requested
    return true
end
Players.PlayerRemoving:Connect(function(player) lastRequest[player] = nil end)
