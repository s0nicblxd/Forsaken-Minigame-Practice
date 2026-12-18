assert(not game:GetService("RunService"):IsRunning(), "Stop Play before applying.")
local folder = game.ReplicatedStorage.Assets.Killers.Stalker
local config, behavior = folder.Config, folder.Behavior
local editor = game:GetService("ScriptEditorService")
local history = game:GetService("ChangeHistoryService")
local function patch(c,b)
    local count
    c,count = c:gsub("(SecondSkin%s*=%s*{%s*Enabled%s*=%s*)true,", "%1false,")
    assert(count == 1 or c:find("SecondSkin%s*=%s*{%s*Enabled%s*=%s*false,"), "Unexpected SecondSkin config")
    c = c:gsub('%s*{%s*Image%s*=%s*"rbxassetid://87451970500470",%s*Header%s*=%s*"SECOND SKIN",%s*Text%s*=[^\r\n]+%s*},','')
    assert(not c:find('Header%s*=%s*"SECOND SKIN"'), "Check the Second Skin info entry")
    local guard = "if p226.Config.SecondSkin.Enabled == false then return end"
    if not b:find(guard,1,true) then
        b,count = b:gsub("(function t121%.TakeSkin%(p226, p227%)[^\n]*\n)", "%1\t"..guard.."\n")
        assert(count==1,"Unexpected TakeSkin handler")
    end
    return c,b
end
local c,b = editor:GetEditorSource(config),editor:GetEditorSource(behavior)
local nc,nb = patch(c,b)
if nc==c and nb==b then print("Second Skin already disabled.") return end
local changes = {{config,c,nc},{behavior,b,nb}}
local function replace(module,expected,new)
    editor:UpdateSourceAsync(module,function(source)
        if source==expected then return new end
        return nil
    end)
    assert(editor:GetEditorSource(module)==new,"Could not verify "..module.Name..". Check for concurrent edits.")
end
local function waypoint(label)
    pcall(function() history:SetWaypoint(label) end)
end
waypoint("Before disabling Second Skin")
local applied = {}
local ok,err = pcall(function()
    for _,entry in ipairs(changes) do
        if entry[2]~=entry[3] then
            replace(entry[1],entry[2],entry[3])
            table.insert(applied,entry)
        end
    end
end)
if not ok then
    for i=#applied,1,-1 do
        local e=applied[i]
        local restored,why=pcall(replace,e[1],e[3],e[2])
        if not restored then warn("Check "..e[1].Name.." manually. Rollback failed: "..tostring(why)) end
    end
    error("Second Skin update interrupted. "..tostring(err))
end
waypoint("Disable Second Skin")
print("Second Skin disabled. Verified Stalker Config and Behavior.")
