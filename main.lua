
--[[
    MIRUKU FISCH HUD V1.0
    Android UI Prototype
    Original interface by Miruku Project
    UI only: no Fisch automation or game exploits
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Remove old interface
local old = PlayerGui:FindFirstChild("MIRUKU_HUD")
if old then old:Destroy() end

-- CONFIGURATION
local Config = {
    Name = "MIRUKU",
    Version = "V1.0",
    Accent = Color3.fromRGB(35, 235, 205),
    Background = Color3.fromRGB(10, 17, 22),
    Panel = Color3.fromRGB(17, 29, 35),
    Text = Color3.fromRGB(235, 250, 250),
    Muted = Color3.fromRGB(130, 160, 165)
}

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

-- MAIN GUI
local Gui = create("ScreenGui", {
    Name = "MIRUKU_HUD",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local Main = create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(330, 390),
    Position = UDim2.new(0.5, -165, 0.5, -195),
    BackgroundColor3 = Config.Background,
    BorderSizePixel = 0
}, Gui)

create("UICorner", {
    CornerRadius = UDim.new(0, 14)
}, Main)

create("UIStroke", {
    Color = Config.Accent,
    Thickness = 1.5,
    Transparency = 0.15
}, Main)

-- HEADER
local Header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = Config.Panel,
    BorderSizePixel = 0
}, Main)

create("UICorner", {
    CornerRadius = UDim.new(0, 14)
}, Header)

create("TextLabel", {
    Size = UDim2.new(1, -70, 0, 30),
    Position = UDim2.fromOffset(15, 7),
    BackgroundTransparency = 1,
    Text = "MIRUKU",
    TextColor3 = Config.Accent,
    TextSize = 23,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

create("TextLabel", {
    Size = UDim2.new(1, -70, 0, 18),
    Position = UDim2.fromOffset(16, 37),
    BackgroundTransparency = 1,
    Text = "FISCH HUD  |  V1.0",
    TextColor3 = Config.Muted,
    TextSize = 10,
    Font = Enum.Font.Gotham
}, Header)

local Close = create("TextButton", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -43, 0, 15),
    Text = "×",
    TextSize = 23,
    TextColor3 = Config.Accent,
    BackgroundColor3 = Config.Background,
    Font = Enum.Font.GothamBold
}, Header)

create("UICorner", {
    CornerRadius = UDim.new(0, 8)
}, Close)

-- MOBILE DRAG
local dragging = false
local dragStart, startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

Close.Activated:Connect(function()
    Gui:Destroy()
end)

-- TAB BAR
local Tabs = create("Frame", {
    Position = UDim2.fromOffset(10, 76),
    Size = UDim2.new(1, -20, 0, 38),
    BackgroundTransparency = 1
}, Main)

create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Tabs)

-- CONTENT
local Content = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 123),
    Size = UDim2.new(1, -20, 1, -135),
    BackgroundColor3 = Config.Panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Config.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Main)

create("UICorner", {
    CornerRadius = UDim.new(0, 10)
}, Content)

create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10)
}, Content)

local Layout = create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Content)

local function clearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if child ~= Layout
            and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function label(text)
    return create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 27),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Config.Accent,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Content)
end

local function info(text)
    return create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Config.Background,
        Text = text,
        TextColor3 = Config.Text,
        TextSize = 12,
        TextWrapped = true,
        Font = Enum.Font.Gotham,
        BorderSizePixel = 0
    }, Content)
end

local function toggle(name)
    local enabled = false

    local Button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Config.Background,
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = true
    }, Content)

    create("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, Button)

    create("TextLabel", {
        Size = UDim2.new(0.7, 0, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Config.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Button)

    local State = create("TextLabel", {
        Size = UDim2.fromOffset(55, 25),
        Position = UDim2.new(1, -65, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(55, 65, 70),
        Text = "OFF",
        TextColor3 = Config.Text,
        TextSize = 11,
        Font = Enum.Font.GothamBold
    }, Button)

    create("UICorner", {
        CornerRadius = UDim.new(0, 7)
    }, State)

    Button.Activated:Connect(function()
        enabled = not enabled
        State.Text = enabled and "ON" or "OFF"
        State.BackgroundColor3 = enabled
            and Config.Accent
            or Color3.fromRGB(55, 65, 70)
        State.TextColor3 = enabled
            and Config.Background
            or Config.Text
    end)
end

-- PAGES
local function showPage(page)
    clearContent()

    if page == "FISHING" then
        label("FISHING SETTINGS")
        info("Fishing controls - UI demonstration only.")
        toggle("Auto Fish (UI)")
        toggle("Auto Cast (UI)")
        toggle("Auto Shake (UI)")
        toggle("Fishing Notifications")

    elseif page == "SELL" then
        label("SELL SETTINGS")
        info("Selling controls - UI demonstration only.")
        toggle("Auto Sell (UI)")
        toggle("Sell Notifications")

    elseif page == "TELEPORT" then
        label("TELEPORT")
        info("Location selection is a placeholder.")
        info("Moosewood - not connected")
        info("Roslit Bay - not connected")
        info("Terrapin Island - not connected")
        info("Sunstone Island - not connected")

    elseif page == "PLAYER" then
        label("PLAYER SETTINGS")
        toggle("Anti AFK (UI)")
        toggle("Speed Settings (UI)")
        toggle("Jump Settings (UI)")

    elseif page == "SETTINGS" then
        label("MIRUKU SETTINGS")
        info("MIRUKU FISCH HUD V1.0")
        info("Theme: Black / Neon Cyan")
        info("Platform: Android")
        info("Project: Original Lua UI")
    end
end

local pages = {
    "FISHING",
    "SELL",
    "TELEPORT",
    "PLAYER",
    "SETTINGS"
}

for _, page in ipairs(pages) do
    local Tab = create("TextButton", {
        Size = UDim2.new(0, 58, 0, 35),
        BackgroundColor3 = Config.Panel,
        Text = page == "TELEPORT" and "TP"
            or page == "SETTINGS" and "SET"
            or page,
        TextColor3 = Config.Accent,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0
    }, Tabs)

    create("UICorner", {
        CornerRadius = UDim.new(0, 7)
    }, Tab)

    Tab.Activated:Connect(function()
        showPage(page)
    end)
end

showPage("FISHING")

print("MIRUKU FISCH HUD V1.0 loaded!")
