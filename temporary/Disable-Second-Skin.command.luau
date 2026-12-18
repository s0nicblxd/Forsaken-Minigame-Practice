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
local id = assert(history:TryBeginRecording("DisableSecondSkin","Disable Second Skin"))
local ok,err = pcall(function()
    for _,entry in ipairs({{config,c,nc},{behavior,b,nb}}) do
        editor:UpdateSourceAsync(entry[1],function(source)
            assert(source==entry[2],"Source changed while editing")
            return entry[3]
        end)
    end
end)
history:FinishRecording(id,ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel)
assert(ok,tostring(err))
print("Second Skin disabled. Use Studio Undo to revert.")
