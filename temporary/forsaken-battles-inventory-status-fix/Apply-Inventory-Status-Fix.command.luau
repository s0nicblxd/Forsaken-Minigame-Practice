assert(not game:GetService("RunService"):IsRunning(), "Stop Play before applying the Inventory fix.")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local inventory = ReplicatedStorage.Systems.Player.UI.Menus:FindFirstChild("Inventory")
assert(inventory and inventory:IsA("ModuleScript"), "Inventory module missing. Nothing changed.")
assert(ReplicatedStorage.Modules:FindFirstChild("StatusEffects"), "Modules/StatusEffects is missing. Nothing changed.")
local original = inventory.Source
local source = original:gsub("\r\n", "\n")
local wrong = "game.ReplicatedStorage.Modules.Schematics.StatusEffects"
local right = "game.ReplicatedStorage.Modules.StatusEffects"
local before = [==========[						local lib = require(p16)

						t9[p16.Name] = lib.Data.Description or "???"]==========]
local after = [==========[                        local ok, lib = pcall(require, p16)
                        if ok and type(lib) == "table" and type(lib.Data) == "table" then
                            t9[p16.Name] = lib.Data.Description or "???"
                        elseif not ok then
                            warn("[Inventory status tooltip] " .. p16:GetFullName() .. ": " .. tostring(lib))
                        end]==========]
local first, last = source:find(before, 1, true)
if source:find(after, 1, true) then
elseif first then
    assert(not source:find(before, last + 1, true), "Ambiguous Inventory tooltip loader. Nothing changed.")
    source = source:sub(1, first - 1) .. after .. source:sub(last + 1)
else
    error("Inventory tooltip loader differs from the supplied build. Nothing changed; send its current source.")
end
local count = 0
while true do
    local start, finish = source:find(wrong, 1, true)
    if not start then break end
    source = source:sub(1, start - 1) .. right .. source:sub(finish + 1)
    count += 1
end
if source == original then print("Inventory status tooltip fix is already applied."); return end
local backup = Instance.new("StringValue")
backup.Name = "InventoryStatusBackup_" .. tostring(os.time())
backup.Value = original
local target = Instance.new("ObjectValue")
target.Name = "Target"
target.Value = inventory
target.Parent = backup
local installed = Instance.new("StringValue")
installed.Name = "Installed"
installed.Value = source
installed.Parent = backup
backup.Parent = game:GetService("ServerStorage")
local ok, err = pcall(function() inventory.Source = source end)
if not ok then
    pcall(function() inventory.Source = original end)
    backup:Destroy()
    error("Inventory fix rolled back: " .. tostring(err))
end
print("Inventory status tooltip fix applied; corrected " .. count .. " folder references. Restart Play.")
