local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local oldSteal = CoreGui:FindFirstChild("MemoStealGui")
if oldSteal then oldSteal:Destroy() end

local function makeDraggable(targetFrame, dragArea)
    dragArea = dragArea or targetFrame
    local dragging, activeInput, dragStartPos, startPos, moved = false, nil, nil, nil, false
    dragArea.InputBegan:Connect(function(input)
        if dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; activeInput = input; moved = false
            dragStartPos = input.Position; startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End and activeInput == input then
                    dragging = false; activeInput = nil; dragStartPos = nil; startPos = nil
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging or input ~= activeInput then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStartPos
            if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then moved = true end
            if moved and startPos then
                targetFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)
end

local StealGui = Instance.new("ScreenGui")
StealGui.Name = "MemoStealGui"
StealGui.ResetOnSpawn = false
StealGui.IgnoreGuiInset = true
StealGui.DisplayOrder = 9999
StealGui.Parent = CoreGui

local stealFrame = Instance.new("Frame")
stealFrame.Size = UDim2.fromOffset(180, 90)
stealFrame.Position = UDim2.new(0, 20, 0.5, -45)
stealFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
stealFrame.BorderSizePixel = 0
stealFrame.Active = true
stealFrame.Parent = StealGui
Instance.new("UICorner", stealFrame).CornerRadius = UDim.new(0, 8)
local stealStroke = Instance.new("UIStroke", stealFrame)
stealStroke.Color = Color3.fromRGB(255, 15, 123)
stealStroke.Thickness = 1
stealStroke.Transparency = 0.5

local stealTitleBar = Instance.new("Frame")
stealTitleBar.Size = UDim2.new(1, 0, 0, 26)
stealTitleBar.BackgroundTransparency = 1
stealTitleBar.Active = true
stealTitleBar.Parent = stealFrame

local stealTitle = Instance.new("TextLabel")
stealTitle.Size = UDim2.new(1, -30, 1, 0)
stealTitle.Position = UDim2.fromOffset(8, 0)
stealTitle.BackgroundTransparency = 1
stealTitle.Font = Enum.Font.GothamBold
stealTitle.TextSize = 11
stealTitle.TextXAlignment = Enum.TextXAlignment.Left
stealTitle.TextColor3 = Color3.fromRGB(255, 80, 120)
stealTitle.Text = "STEAL TOOLS"
stealTitle.Parent = stealTitleBar

local stealClose = Instance.new("TextButton")
stealClose.Size = UDim2.fromOffset(20, 20)
stealClose.Position = UDim2.new(1, -24, 0, 3)
stealClose.BackgroundColor3 = Color3.fromRGB(60, 15, 25)
stealClose.BorderSizePixel = 0
stealClose.Text = "X"
stealClose.Font = Enum.Font.GothamBold
stealClose.TextSize = 11
stealClose.TextColor3 = Color3.fromRGB(255, 255, 255)
stealClose.AutoButtonColor = false
stealClose.Parent = stealTitleBar
Instance.new("UICorner", stealClose).CornerRadius = UDim.new(0, 5)
stealClose.Activated:Connect(function() StealGui:Destroy() end)

makeDraggable(stealFrame, stealTitleBar)

local stealBtn = Instance.new("TextButton")
stealBtn.Size = UDim2.new(1, -16, 0, 40)
stealBtn.Position = UDim2.new(0, 8, 1, -46)
stealBtn.BackgroundColor3 = Color3.fromRGB(255, 15, 123)
stealBtn.BorderSizePixel = 0
stealBtn.Text = "STEAL ALL TOOLS"
stealBtn.Font = Enum.Font.GothamBold
stealBtn.TextSize = 12
stealBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stealBtn.AutoButtonColor = false
stealBtn.Parent = stealFrame
Instance.new("UICorner", stealBtn).CornerRadius = UDim.new(0, 6)

local function stealToolsFromPlayer(target)
    if not target or target == LocalPlayer then return end
    local char = LocalPlayer.Character
    if not char then return end

    local function cloneTool(tool)
        if not tool or not tool:IsA("Tool") then return end
        local ok, cloned = pcall(function() return tool:Clone() end)
        if ok and cloned then cloned.Parent = char end
    end

    if target.Character then
        for _, item in ipairs(target.Character:GetChildren()) do cloneTool(item) end
    end
    local bp = target:FindFirstChild("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do cloneTool(item) end
    end
end

stealBtn.Activated:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        stealToolsFromPlayer(p)
    end
end)

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function(char)
        char.ChildAdded:Connect(function(item)
            if item:IsA("Tool") then stealToolsFromPlayer(plr) end
        end)
    end)
end)
