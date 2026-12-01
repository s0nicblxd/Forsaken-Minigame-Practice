if not game:GetService("RunService"):IsClient() then return {} end
local Achievements = {}
function Achievements.Start()
    if Achievements.AchievementsMenu then return end
    local template = script.AchievementsScreen:Clone()
    local container = template.AchievementsContainer
    for _, object in container:GetChildren() do
        if object:IsA("GuiObject") then object.Visible = object.Name == "MainTitle" end
    end
    local header = container:FindFirstChild("MainTitle")
    local title = header and header:FindFirstChild("Title")
    if title then title.Text = "Achievements" end
    local placeholder = Instance.new("Frame")
    placeholder.Name = "ComingSoon"
    placeholder.BackgroundTransparency = 1
    placeholder.Size = UDim2.fromScale(1, .75)
    placeholder.Position = UDim2.fromScale(0, .2)
    placeholder.Parent = container
    local text = Instance.new("TextLabel")
    text.Name = "Title"
    text.BackgroundTransparency = 1
    text.AnchorPoint = Vector2.new(.5, .5)
    text.Position = UDim2.fromScale(.5, .42)
    text.Size = UDim2.fromScale(.85, .2)
    text.Text = "COMING SOON"
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextScaled = true
    text.TextWrapped = true
    if title then text.FontFace = title.FontFace else text.Font = Enum.Font.SourceSans end
    text.Parent = placeholder
    local limit = Instance.new("UITextSizeConstraint")
    limit.MinTextSize = 18
    limit.MaxTextSize = 40
    limit.Parent = text
    local description = text:Clone()
    description.Name = "Description"
    description.Text = "Achievements are coming soon."
    description.TextColor3 = Color3.fromRGB(185, 185, 185)
    description.Position = UDim2.fromScale(.5, .59)
    description.Size = UDim2.fromScale(.85, .1)
    description.UITextSizeConstraint.MaxTextSize = 22
    description.Parent = placeholder
    Achievements.AchievementsMenu = require(game.ReplicatedStorage.Initializer).PlayerSystems.SidebarHandler:CreateSidebarMenu("Achievements", template)
    template:Destroy()
end
return Achievements
