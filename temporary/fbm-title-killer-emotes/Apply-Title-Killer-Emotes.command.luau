assert(not game:GetService("RunService"):IsRunning(), "Stop Play before applying this patch.")
local changes = {}
local entries = {
{[========[ReplicatedStorage/Systems/Character/Game/Emotes]========],[========[if (not LocalPlayer.Character:GetAttribute("CustomRig") or LocalPlayer.Character:HasTag("Ghost")) and (LocalPlayer.Character.Parent ~= workspace.Players.Killers or workspace:GetAttribute("ServerType") == "VIP" or v22 >= GroupRankTranslations.Tester) then]========],[========[if (not LocalPlayer.Character:GetAttribute("CustomRig") or LocalPlayer.Character:HasTag("Ghost") or LocalPlayer.Character.Parent == workspace.Players.Killers) then]========]},
{[========[ReplicatedFirst/Loading/TitleScreen]========],[========[local u4 = { TitleScreen.NoiseRed, TitleScreen.NoiseBlack };]========],[========[local u4 = { TitleScreen.NoiseRed, TitleScreen.NoiseBlack };
    local fbmNoiseFallback = true
    local function prepareTitleNoise(image)
        image.Visible = true
        image.BackgroundTransparency = 1
        local fallback
        local function useFallback()
            if fallback or not image.Parent or image.IsLoaded then return end
            fallback = Instance.new("Frame")
            fallback.Name = "LocalNoiseFallback"
            fallback.BackgroundTransparency = 1
            fallback.Size = UDim2.fromScale(1, 1)
            fallback.ZIndex = image.ZIndex
            fallback.Parent = image
            local rng = Random.new(image.Name == "NoiseRed" and 1966 or 1967)
            local cells = {}
            for index = 1, 192 do
                local cell = Instance.new("Frame")
                cell.BorderSizePixel = 0
                cell.BackgroundColor3 = image.ImageColor3
                cell.BackgroundTransparency = image.ImageTransparency
                cell.Position = UDim2.fromScale(rng:NextNumber(0, 1), rng:NextNumber(0, 1))
                cell.Size = UDim2.fromScale(rng:NextNumber(.008, .024), rng:NextNumber(.008, .024))
                cell.ZIndex = image.ZIndex
                cell.Parent = fallback
                cells[index] = cell
            end
            table.insert(links, image:GetPropertyChangedSignal("ImageTransparency"):Connect(function()
                for _, cell in ipairs(cells) do cell.BackgroundTransparency = image.ImageTransparency end
            end))
            warn("[Title screen] Noise texture unavailable; using local red/black grain.")
        end
        table.insert(links, image:GetPropertyChangedSignal("IsLoaded"):Connect(function()
            if image.IsLoaded and fallback then fallback:Destroy();fallback = nil end
        end))
        task.spawn(function()
            local ok = pcall(function()
                game:GetService("ContentProvider"):PreloadAsync({image}, function(_, status)
                    if status ~= Enum.AssetFetchStatus.Success then useFallback() end
                end)
            end)
            if not ok then useFallback() end
        end)
        task.delay(5, useFallback)
    end
    for _, image in ipairs(u4) do prepareTitleNoise(image) end
]========]},
}
for _, entry in ipairs(entries) do
    local target = game
    for name in entry[1]:gmatch("[^/]+") do target = assert(target:FindFirstChild(name), "Missing " .. entry[1] .. ". Nothing changed.") end
    local original = target.Source
    local source = original:gsub("\r\n", "\n")
    if not source:find(entry[3], 1, true) then
        local first, last = source:find(entry[2], 1, true)
        assert(first and not source:find(entry[2], last + 1, true), "Unrecognized source: " .. entry[1] .. ". Nothing changed.")
        table.insert(changes, {target=target, original=original, source=source:sub(1, first-1)..entry[3]..source:sub(last+1)})
    end
end
if #changes == 0 then print("Title/killer emote patch already installed.");return end
local backup = Instance.new("Folder")
backup.Name = "TitleKillerEmotesBackup_" .. tostring(os.time())
backup.Parent = game:GetService("ServerStorage")
local ok, err = pcall(function()
    for index, change in ipairs(changes) do
        local saved = Instance.new("ModuleScript")
        saved.Name = change.target.Name .. index
        saved.Source = change.original
        saved.Parent = backup
        local ref = Instance.new("ObjectValue")
        ref.Name = "OriginalTarget"
        ref.Value = change.target
        ref.Parent = saved
        change.target.Source = change.source
    end
end)
if not ok then
    for _, change in ipairs(changes) do pcall(function() change.target.Source=change.original end) end
    error("Patch rolled back: " .. tostring(err))
end
print("Title noise fallback and killer emotes installed. Start a fresh Play session. Backup: " .. backup:GetFullName())
