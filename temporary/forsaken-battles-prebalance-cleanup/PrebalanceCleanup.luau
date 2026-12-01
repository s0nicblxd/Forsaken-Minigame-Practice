local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Cleanup = {}
local links = {}
local playerLinks = {}
local started = false
local function force(name)
    if workspace:GetAttribute(name) ~= true then workspace:SetAttribute(name, true) end
end
function Cleanup.Normalize(data)
    local equipped = data:FindFirstChild("Equipped")
    local killer = equipped and equipped:FindFirstChild("Killer")
    if killer and killer:IsA("StringValue") and killer.Value == "Jason" then killer.Value = "Slasher" end
end
local function added(player)
    task.spawn(function()
        local data = player:WaitForChild("PlayerData", 60)
        if not data or player.Parent ~= Players then return end
        Cleanup.Normalize(data)
        local list = {}
        playerLinks[player] = list
        local bound = {}
        local function watch(value)
            if value.Name == "Killer" and value:IsA("StringValue") and value.Parent and value.Parent.Name == "Equipped" and not bound[value] then
                bound[value] = true
                table.insert(list, value.Changed:Connect(function() Cleanup.Normalize(data) end))
            end
        end
        for _, value in data:GetDescendants() do watch(value) end
        table.insert(list, data.DescendantAdded:Connect(function(value) watch(value); Cleanup.Normalize(data) end))
    end)
end
function Cleanup.Start()
    if started or not RunService:IsServer() then return end
    started = true
    for _, name in {"NoTimer", "FriendlyFire"} do
        force(name)
        table.insert(links, workspace:GetAttributeChangedSignal(name):Connect(function() force(name) end))
    end
    table.insert(links, Players.PlayerAdded:Connect(added))
    table.insert(links, Players.PlayerRemoving:Connect(function(player)
        for _, link in playerLinks[player] or {} do link:Disconnect() end
        playerLinks[player] = nil
    end))
    for _, player in Players:GetPlayers() do added(player) end
end
function Cleanup.Destroy()
    for _, link in links do link:Disconnect() end
    for _, list in playerLinks do for _, link in list do link:Disconnect() end end
    table.clear(links)
    table.clear(playerLinks)
    started = false
end
return Cleanup
