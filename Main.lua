
--==================================================
-- MIRUKU FISCH V1.9
-- SINGLE FILE | ANDROID MINI HUD
-- CORE + UI + FEATURE MANAGER
--==================================================

-- SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CLEAN OLD GUI
local Old = PlayerGui:FindFirstChild("MIRUKU_V19")
if Old then Old:Destroy() end

--==================================================
-- CORE
--==================================================

local Core = {
    Features = {},
    Connections = {},
    Running = true
}

function Core:Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function Core:Safe(callback)
    local success, result = pcall(callback)
    if not success then
        warn("[MIRUKU ERROR] " .. tostring(result))
    end
    return success, result
end

function Core:Register(name, callback)
    self.Features[name] = {
        Enabled = false,
        Callback = callback
    }
end

function Core:Set(name, enabled)
    local feature = self.Features[name]
    if not feature then return false end

    enabled = enabled == true
    if feature.Enabled == enabled then return true end

    local success = self:Safe(function()
        feature.Callback(enabled)
    end)

    if success then
        feature.Enabled = enabled
    end

    return success
end

function Core:Stop()
    self.Running = false

    for name in pairs(self.Features) do
        self:Set(name, false)
    end

    for _, connection in ipairs(self.Connections) do
        self:Safe(function()
            connection:Disconnect()
        end)
    end

    table.clear(self.Connections)
end

--==================================================
-- THEME
--==================================================

local C = {
    Background = Color3.fromRGB(11, 17, 25),
    Panel = Color3.fromRGB(19, 29, 40),
    Button = Color3.fromRGB(27, 40, 52),
    Cyan = Color3.fromRGB(0, 220, 240),
    White = Color3.fromRGB(240, 248, 255),
    Gray = Color3.fromRGB(145, 165, 180),
    Green = Color3.fromRGB(40, 220, 140),
    Red = Color3.fromRGB(240, 80, 90)
}

--==================================================
-- GUI ROOT
--==================================================

local Gui = Instance.new("ScreenGui")
Gui.Name = "MIRUKU_V19"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 300, 0, 330)
Main.Position = UDim2.new(0.5, -150, 0.5, -165)
Main.BackgroundColor3 = C.Background
Main.BorderSizePixel = 0
Main.Parent = Gui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 13)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = C.Cyan
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

--==================================================
-- NOTIFICATION
--==================================================

local function Notify(message)
    local Notice = Instance.new("TextLabel")
    Notice.Size = UDim2.new(1, -24, 0, 32)
    Notice.Position = UDim2.new(0, 12, 1, -43)
    Notice.BackgroundColor3 = C.Panel
    Notice.TextColor3 = C.Cyan
    Notice.TextSize = 12
    Notice.Font = Enum.Font.GothamBold
    Notice.Text = tostring(message)
    Notice.Parent = Main

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = Notice

    task.delay(2, function()
        if Notice and Notice.Parent then
            Notice:Destroy()
        end
    end)
end

--==================================================
-- HEADER
--==================================================

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = C.Panel
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(0, 170, 1, 0)
Logo.Position = UDim2.new(0, 13, 0, 0)
Logo.BackgroundTransparency = 1
Logo.Text = "MIRUKU  V1.9"
Logo.TextColor3 = C.Cyan
Logo.TextSize = 18
Logo.Font = Enum.Font.GothamBold
Logo.TextXAlignment = Enum.TextXAlignment.Left
Logo.Parent = Header

local function HeaderButton(text, x)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 30, 0, 30)
    b.Position = UDim2.new(1, x, 0, 9)
    b.BackgroundColor3 = C.Button
    b.Text = text
    b.TextColor3 = C.White
    b.TextSize = 17
    b.Font = Enum.Font.GothamBold
    b.Parent = Header

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = b

    return b
end

local Minimize = HeaderButton("−", -70)
local Close = HeaderButton("×", -35)

--==================================================
-- DRAG SYSTEM
--==================================================

local dragging = false
local dragStart
local startPosition

Core:Connect(Header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

Core:Connect(UIS.InputChanged, function(input)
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

Core:Connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

--==================================================
-- OPEN BUBBLE
--==================================================

local Bubble = Instance.new("TextButton")
Bubble.Name = "OpenBubble"
Bubble.Size = UDim2.new(0, 52, 0, 52)
Bubble.Position = UDim2.new(0, 18, 0.55, 0)
Bubble.BackgroundColor3 = C.Panel
Bubble.Text = "M"
Bubble.TextColor3 = C.Cyan
Bubble.TextSize = 23
Bubble.Font = Enum.Font.GothamBold
Bubble.Visible = false
Bubble.Parent = Gui

local BubbleCorner = Instance.new("UICorner")
BubbleCorner.CornerRadius = UDim.new(1, 0)
BubbleCorner.Parent = Bubble

local BubbleStroke = Instance.new("UIStroke")
BubbleStroke.Color = C.Cyan
BubbleStroke.Thickness = 2
BubbleStroke.Parent = Bubble

Core:Connect(Minimize.MouseButton1Click, function()
    Main.Visible = false
    Bubble.Visible = true
end)

Core:Connect(Bubble.MouseButton1Click, function()
    Main.Visible = true
    Bubble.Visible = false
end)

--==================================================
-- NAVIGATION
--==================================================

local Navigation = Instance.new("Frame")
Navigation.Size = UDim2.new(1, -16, 0, 38)
Navigation.Position = UDim2.new(0, 8, 0, 55)
Navigation.BackgroundTransparency = 1
Navigation.Parent = Main

local NavLayout = Instance.new("UIListLayout")
NavLayout.FillDirection = Enum.FillDirection.Horizontal
NavLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
NavLayout.Padding = UDim.new(0, 5)
NavLayout.Parent = Navigation

--==================================================
-- CONTENT
--==================================================

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -16, 1, -145)
Content.Position = UDim2.new(0, 8, 0, 99)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages = {}
local CurrentPage

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C.Cyan
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.Parent = page

    Pages[name] = page
    return page
end

local FishingPage = CreatePage("Fishing")
local SellPage = CreatePage("Sell")
local TeleportPage = CreatePage("Teleport")
local SettingsPage = CreatePage("Settings")

local function ShowPage(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end
    CurrentPage = name
end

local function CreateTab(name, pageName)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 67, 0, 34)
    b.BackgroundColor3 = C.Button
    b.Text = name
    b.TextColor3 = C.White
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.Parent = Navigation

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = b

    Core:Connect(b.MouseButton1Click, function()
        ShowPage(pageName)
    end)
end

CreateTab("FISH", "Fishing")
CreateTab("SELL", "Sell")
CreateTab("TELEPORT", "Teleport")
CreateTab("SET", "Settings")

--==================================================
-- FEATURE BUTTONS
--==================================================

local function CreateFeature(page, name, description, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 43)
    b.BackgroundColor3 = C.Button
    b.Text = ""
    b.Parent = page

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = b

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.68, 0, 1, 0)
    label.Position = UDim2.new(0, 11, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = C.White
    label.TextSize = 12
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = b

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(0, 65, 0, 25)
    status.Position = UDim2.new(1, -73, 0.5, -12)
    status.BackgroundColor3 = C.Panel
    status.Text = "OFF"
    status.TextColor3 = C.Gray
    status.TextSize = 11
    status.Font = Enum.Font.GothamBold
    status.Parent = b

    local statusCorner = Instance.new("UICorner")
    statusCorner.CornerRadius = UDim.new(0, 6)
    statusCorner.Parent = status

    local enabled = false

    Core:Connect(b.MouseButton1Click, function()
        enabled = not enabled

        local ok = Core:Safe(function()
            callback(enabled)
        end)

        if not ok then
            enabled = false
        end

        status.Text = enabled and "ON" or "OFF"
        status.TextColor3 = enabled and C.Green or C.Gray
        status.BackgroundColor3 = enabled and
            Color3.fromRGB(20, 65, 55) or C.Panel
    end)

    return b
end

--==================================================
-- FISHING ENGINE
-- UI switches only until verified game integration
--==================================================

local function Unintegrated(name, enabled)
    if enabled then
        Notify(name .. ": ENGINE NOT CONNECTED")
    else
        Notify(name .. ": OFF")
    end
end

CreateFeature(FishingPage, "Instant Reel",
    "Requires verified game integration",
    function(v) Unintegrated("Instant Reel", v) end)

CreateFeature(FishingPage, "Auto Fish",
    "Requires verified game integration",
    function(v) Unintegrated("Auto Fish", v) end)

CreateFeature(FishingPage, "Auto Cast",
    "Requires verified game integration",
    function(v) Unintegrated("Auto Cast", v) end)

CreateFeature(FishingPage, "Auto Shake",
    "Requires verified game integration",
    function(v) Unintegrated("Auto Shake", v) end)

--==================================================
-- SELL ENGINE
--==================================================

CreateFeature(SellPage, "Auto Sell",
    "Requires verified sell integration",
    function(v) Unintegrated("Auto Sell", v) end)

--==================================================
-- TELEPORT ENGINE
--==================================================

local Islands = {
    "Moosewood",
    "Roslit Bay",
    "Sunstone Island",
    "Terrapin Island",
    "Forsaken Shores",
    "Mushgrove Swamp"
}

for _, island in ipairs(Islands) do
    CreateFeature(TeleportPage, island,
        "Destination selection only",
        function(v)
            if v then
                Notify("Selected: " .. island)
            end
        end)
end

--==================================================
-- PLAYER SETTINGS
--==================================================

local speedEnabled = false
local jumpEnabled = false
local oldSpeed
local oldJumpPower
local oldJumpHeight

local function GetHumanoid()
    local character = Player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function ApplyMovement()
    local humanoid = GetHumanoid()
    if not humanoid then return end

    if speedEnabled then
        oldSpeed = oldSpeed or humanoid.WalkSpeed
        humanoid.WalkSpeed = 32
    elseif oldSpeed then
        humanoid.WalkSpeed = oldSpeed
        oldSpeed = nil
    end

    if jumpEnabled then
        if humanoid.UseJumpPower then
            oldJumpPower = oldJumpPower or humanoid.JumpPower
            humanoid.JumpPower = 70
        else
            oldJumpHeight = oldJumpHeight or humanoid.JumpHeight
            humanoid.JumpHeight = 70
        end
    else
        if oldJumpPower then
            humanoid.JumpPower = oldJumpPower
            oldJumpPower = nil
        end
        if oldJumpHeight then
            humanoid.JumpHeight = oldJumpHeight
            oldJumpHeight = nil
        end
    end
end

CreateFeature(SettingsPage, "Speed Boost", "", function(v)
    speedEnabled = v
    ApplyMovement()
end)

CreateFeature(SettingsPage, "Jump Boost", "", function(v)
    jumpEnabled = v
    ApplyMovement()
end)

CreateFeature(SettingsPage, "Neon Border", "", function(v)
    MainStroke.Enabled = v
end)

CreateFeature(SettingsPage, "Compact Mode", "", function(v)
    Main.Size = v and UDim2.new(0, 270, 0, 290)
        or UDim2.new(0, 300, 0, 330)
end)

Core:Connect(Player.CharacterAdded, function()
    task.wait(1)
    oldSpeed = nil
    oldJumpPower = nil
    oldJumpHeight = nil
    ApplyMovement()
end)

--==================================================
-- STATUS BAR
--==================================================

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -20, 0, 25)
Status.Position = UDim2.new(0, 10, 1, -31)
Status.BackgroundTransparency = 1
Status.Text = "MIRUKU SYSTEM  |  V1.9"
Status.TextColor3 = C.Cyan
Status.TextSize = 10
Status.Font = Enum.Font.GothamBold
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Main

--==================================================
-- CLOSE / CLEANUP
--==================================================

local closed = false

Core:Connect(Close.MouseButton1Click, function()
    if closed then return end
    closed = true

    speedEnabled = false
    jumpEnabled = false
    ApplyMovement()

    Core:Stop()
    Gui:Destroy()
end)

--==================================================
-- START
--==================================================

ShowPage("Fishing")
Notify("MIRUKU V1.9 LOADED")

print("[MIRUKU] V1.9 started")
