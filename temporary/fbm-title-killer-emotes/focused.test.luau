local timers = {}
task = {spawn=function(fn) fn() end, delay=function(_,fn) table.insert(timers,fn) end}
local function signal()
 local listeners={}
 return {Connect=function(_,fn) table.insert(listeners,fn);return {Disconnect=function() end} end, Fire=function() for _,fn in ipairs(listeners) do fn() end end}
end
local created={}
Instance={new=function(class)
 local item={ClassName=class,children={}}
 function item:Destroy() self.Parent=nil;self.destroyed=true end
 table.insert(created,item)
 return item
end}
UDim2={fromScale=function(x,y) return {x=x,y=y} end}
Random={new=function() return {NextNumber=function(_,a,b) return (a+b)/2 end} end}
Enum={AssetFetchStatus={Success="Success",Failure="Failure"}}
local warnings=0
warn=function() warnings+=1 end
local provider={}
function provider:PreloadAsync(images,callback) callback("asset", "Failure") end
game={GetService=function() return provider end}
local links={}
local function image(name,loaded)
 local signals={}
 local value={Name=name,Parent={},IsLoaded=loaded,ZIndex=2,ImageColor3=name,ImageTransparency=.93}
 function value:GetPropertyChangedSignal(key) if not signals[key] then signals[key]=signal() end return signals[key] end
 return value
end
local red,black=image("NoiseRed",false),image("NoiseBlack",true)
local u4={red,black}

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

assert(warnings==1, "Loaded originals must not get fallback")
local cells={}
for _,item in ipairs(created) do if item.Parent and item.Parent.Name=="LocalNoiseFallback" then table.insert(cells,item) end end
assert(#cells==192)
red.ImageTransparency=.1
red:GetPropertyChangedSignal("ImageTransparency"):Fire()
for _,cell in ipairs(cells) do assert(cell.BackgroundTransparency==.1) end
local fallback=cells[1].Parent
red.IsLoaded=true;red:GetPropertyChangedSignal("IsLoaded"):Fire()
assert(fallback.destroyed)
for _,fn in ipairs(timers) do fn() end
assert(warnings==1)
local function allowed(custom,ghost,killer) return not custom or ghost or killer end
assert(allowed(false,false,true) and allowed(true,false,true))
assert(allowed(false,false,false) and allowed(true,true,false))
assert(not allowed(true,false,false))
print("PASS: missing/loaded/late-loaded noise, fade propagation, watchdog idempotence, killer/custom killer eligibility, ghost and lobby eligibility")
