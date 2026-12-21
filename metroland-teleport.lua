local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local old = CoreGui:FindFirstChild("MemoPromptFinder")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MemoPromptFinder"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 9999
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 390)
frame.Position = UDim2.new(1, -290, 0, 80)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
local frameStroke = Instance.new("UIStroke", frame)
frameStroke.Color = Color3.fromRGB(255, 15, 123)
frameStroke.Thickness = 1
frameStroke.Transparency = 0.5

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 32)
titleBar.BackgroundTransparency = 1
titleBar.Active = true
titleBar.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -36, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 80, 120)
title.Text = "Teleport"
title.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 15, 25)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.AutoButtonColor = false
closeBtn.Parent = titleBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
closeBtn.Activated:Connect(function() gui:Destroy() end)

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
makeDraggable(frame, titleBar)

local INCLUDE_KEYWORDS = {
    "shop", "store", "gun", "weapon", "armory", "buy", "vendor", "market",
    "register", "cashier", "counter", "ammo", "dealer", "trader", "supply",
    "pawn", "blackmarket", "clothing", "barber", "garage", "dealership",
    "food", "restaurant", "cafe", "bank", "atm", "terminal", "hospital", "metroland"
}
local EXCLUDE_KEYWORDS = {
    "door", "gate", "elevator", "lift", "trash", "bin", "dumpster",
    "seat", "chair", "bench", "bed", "siren", "alarm", "light", "switch",
    "button", "lever", "valve", "fuse", "box", "crate", "truck", "car",
    "vehicle", "portal", "teleport", "spawn", "exit", "entrance", "sign",
    "poster", "window", "glass", "wall", "floor", "roof"
}
local function matchesAny(str, list)
    if not str then return false end
    local lower = string.lower(str)
    for _, kw in ipairs(list) do if string.find(lower, kw, 1, true) then return true end end
    return false
end
local function isImportantPrompt(prompt)
    local parent = prompt.Parent
    local full = ((parent and parent.Name or "") .. " " .. (prompt.ActionText or "") .. " " .. (prompt.ObjectText or ""))
    if matchesAny(full, EXCLUDE_KEYWORDS) then return false end
    return matchesAny(full, INCLUDE_KEYWORDS)
end

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -44)
scroll.Position = UDim2.fromOffset(8, 36)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 2
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = frame

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 4)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

local layoutOrder = 0
local function addTeleportButton(label, pos)
    if not pos then return end
    layoutOrder += 1
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = label
    btn.LayoutOrder = layoutOrder
    btn.Parent = scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.Activated:Connect(function()
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = CFrame.new(pos + Vector3.new(0, 5, 0)) end
    end)
end

local function getPosFromInstance(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local prim = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
        return prim and prim.Position
    end
    return nil
end

-- ===== HARDCODED / DETECTED METROLAND HOSPITAL =====
local hospitalFound = false
for _, d in ipairs(Workspace:GetDescendants()) do
    local name = string.lower(d.Name)
    if string.find(name, "metroland", 1, true) or string.find(name, "hospital", 1, true) then
        if d:IsA("Model") or d:IsA("BasePart") then
            local pos = getPosFromInstance(d)
            if pos then
                addTeleportButton("Metroland Hospital", pos)
                hospitalFound = true
                break
            end
        end
    end
end
if not hospitalFound then
    -- fallback: kung wala sa Workspace, ilagay ang hardcoded button na mag-teleport sa known coordinates kung meron
    -- (pwedeng i-edit ang Vector3.new(X, Y, Z) base sa coordinates mo sa laro)
    addTeleportButton("Metroland Hospital (fallback)", Vector3.new(0, 50, 0))
end

-- ===== PROMPT TELEPORTS =====
for _, d in ipairs(Workspace:GetDescendants()) do
    if d:IsA("ProximityPrompt") and isImportantPrompt(d) then
        local parent = d.Parent
        local pos = getPosFromInstance(parent)
        if pos then
            local label = (parent.Name or "?") .. " | " .. (d.ActionText or d.ObjectText or "Prompt")
            addTeleportButton(label, pos)
        end
    end
end
