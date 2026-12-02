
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
