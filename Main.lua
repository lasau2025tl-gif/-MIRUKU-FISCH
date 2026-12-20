
--==================================================
-- MIRUKU FISCH V1.2 - WIDE HUD
-- UI ONLY | Android friendly
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Xoa giao dien cu
pcall(function()
    local old = PlayerGui:FindFirstChild("MIRUKU_V12")
    if old then old:Destroy() end
end)

-- COLORS
local C = {
    BG = Color3.fromRGB(3, 9, 17),
    PANEL = Color3.fromRGB(5, 17, 29),
    PANEL2 = Color3.fromRGB(8, 25, 39),
    CYAN = Color3.fromRGB(0, 225, 245),
    WHITE = Color3.fromRGB(235, 250, 255),
    GREY = Color3.fromRGB(140, 165, 180),
    GREEN = Color3.fromRGB(0, 235, 160),
    RED = Color3.fromRGB(255, 65, 90)
}

local function corner(obj, radius)
    local x = Instance.new("UICorner")
    x.CornerRadius = UDim.new(0, radius or 10)
    x.Parent = obj
    return x
end

local function stroke(obj, color, thickness)
    local x = Instance.new("UIStroke")
    x.Color = color or C.CYAN
    x.Thickness = thickness or 1
    x.Parent = obj
    return x
end

local function label(parent, text, size, color, font)
    local x = Instance.new("TextLabel")
    x.BackgroundTransparency = 1
    x.Text = text
    x.TextSize = size or 14
    x.TextColor3 = color or C.WHITE
    x.Font = font or Enum.Font.Gotham
    x.TextXAlignment = Enum.TextXAlignment.Left
    x.Parent = parent
    return x
end

local function button(parent, text, size, position)
    local x = Instance.new("TextButton")
    x.Size = size
    x.Position = position
    x.BackgroundColor3 = C.PANEL2
    x.Text = text
    x.TextColor3 = C.WHITE
    x.TextSize = 13
    x.Font = Enum.Font.GothamBold
    x.AutoButtonColor = false
    x.Parent = parent
    corner(x, 8)
    stroke(x, C.CYAN, 1)
    return x
end

-- SCREEN GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "MIRUKU_V12"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999
Gui.Parent = PlayerGui

-- MAIN FRAME
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.Size = UDim2.new(0.65, 0, 0.78, 0)
Main.BackgroundColor3 = C.BG
Main.BorderSizePixel = 0
Main.Parent = Gui
corner(Main, 16)
stroke(Main, C.CYAN, 2)

local SizeLimit = Instance.new("UISizeConstraint")
SizeLimit.MinSize = Vector2.new(320, 350)
SizeLimit.MaxSize = Vector2.new(850, 700)
SizeLimit.Parent = Main

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, -12, 0, 76)
Header.Position = UDim2.new(0, 6, 0, 6)
Header.BackgroundColor3 = C.PANEL
Header.Parent = Main
corner(Header, 12)
stroke(Header, C.CYAN, 1)

local Logo = label(Header, "✦ MIRUKU", 27, C.CYAN, Enum.Font.GothamBlack)
Logo.Position = UDim2.new(0, 16, 0, 8)
Logo.Size = UDim2.new(0.55, 0, 0, 34)

local Sub = label(Header, "FISCH  •  V1.2  |  PLAY SMART, FISH BETTER", 10, C.GREY)
Sub.Position = UDim2.new(0, 18, 0, 43)
Sub.Size = UDim2.new(0.7, 0, 0, 20)

local MinBtn = button(Header, "—", UDim2.new(0, 36, 0, 34), UDim2.new(1, -82, 0, 12))
local CloseBtn = button(Header, "X", UDim2.new(0, 36, 0, 34), UDim2.new(1, -42, 0, 12))

-- TAB BAR
local Tabs = Instance.new("Frame")
Tabs.Position = UDim2.new(0, 8, 0, 90)
Tabs.Size = UDim2.new(1, -16, 0, 42)
Tabs.BackgroundTransparency = 1
Tabs.Parent = Main

local TabNames = {
    "FISHING",
    "AUTO SELL",
    "TELEPORT",
    "PLAYER",
    "SETTINGS"
}

local TabButtons = {}
local Pages = {}

local Content = Instance.new("Frame")
Content.Position = UDim2.new(0, 8, 0, 140)
Content.Size = UDim2.new(1, -16, 1, -178)
Content.BackgroundTransparency = 1
Content.Parent = Main

-- CREATE PAGES
for i, name in ipairs(TabNames) do
    local tab = button(
        Tabs,
        name,
        UDim2.new(0.2, -4, 1, 0),
        UDim2.new((i - 1) * 0.2, 2, 0, 0)
    )
    tab.TextSize = 10
    TabButtons[name] = tab

    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C.CYAN
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)

    Pages[name] = page
end

-- PAGE HELPERS
local function section(parent, title)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -6, 0, 34)
    frame.BackgroundColor3 = C.PANEL2
    frame.Parent = parent
    corner(frame, 8)
    stroke(frame, C.CYAN, 1)

    local t = label(frame, "◆  " .. title, 14, C.CYAN, Enum.Font.GothamBold)
    t.Position = UDim2.new(0, 12, 0, 0)
    t.Size = UDim2.new(1, -20, 1, 0)

    return frame
end

local function toggle(parent, title, description, default)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 56)
    row.BackgroundColor3 = C.PANEL
    row.Parent = parent
    corner(row, 9)
    stroke(row, Color3.fromRGB(20, 65, 80), 1)

    local titleText = label(row, title, 13, C.WHITE, Enum.Font.GothamBold)
    titleText.Position = UDim2.new(0, 12, 0, 7)
    titleText.Size = UDim2.new(0.68, -10, 0, 20)

    local desc = label(row, description or "Giao dien", 10, C.GREY)
    desc.Position = UDim2.new(0, 12, 0, 29)
    desc.Size = UDim2.new(0.68, -10, 0, 18)

    local switch = button(
        row,
        "",
        UDim2.new(0, 48, 0, 25),
        UDim2.new(1, -60, 0.5, -12)
    )
    switch.Text = ""
    corner(switch, 20)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 17, 0, 17)
    dot.Position = UDim2.new(0, 4, 0.5, -8)
    dot.BackgroundColor3 = C.WHITE
    dot.Parent = switch
    corner(dot, 20)

    local enabled = default == true

    local function update()
        switch.BackgroundColor3 = enabled and C.CYAN or C.PANEL2
        dot.Position = enabled
            and UDim2.new(1, -21, 0.5, -8)
            or UDim2.new(0, 4, 0.5, -8)
        dot.BackgroundColor3 = enabled and C.BG or C.WHITE
    end

    update()

    switch.MouseButton1Click:Connect(function()
        enabled = not enabled
        update()
    end)

    return function()
        return enabled
    end
end

local function action(parent, title, text)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 52)
    row.BackgroundColor3 = C.PANEL
    row.Parent = parent
    corner(row, 9)
    stroke(row, Color3.fromRGB(20, 65, 80), 1)

    local t = label(row, title, 13, C.WHITE, Enum.Font.GothamBold)
    t.Position = UDim2.new(0, 12, 0, 0)
    t.Size = UDim2.new(0.6, 0, 1, 0)

    local b = button(row, text or "SELECT", UDim2.new(0, 110, 0, 32), UDim2.new(1, -120, 0.5, -16))
    return b
end

-- FISHING PAGE
local Fishing = Pages["FISHING"]
section(Fishing, "FISHING CONTROL")
toggle(Fishing, "Auto Fish", "Cong tac giao dien - chua tu cau ca", false)
toggle(Fishing, "Auto Cast", "Cong tac giao dien - chua tu tha can", false)
toggle(Fishing, "Auto Shake", "Cong tac giao dien - chua tu rung can", false)
toggle(Fishing, "Fishing Notifications", "Thong bao giao dien", true)
toggle(Fishing, "Perfect Catch Display", "Hien thi tuy chon minh hoa", false)

-- AUTO SELL PAGE
local Sell = Pages["AUTO SELL"]
section(Sell, "SELL CONTROL")
toggle(Sell, "Auto Sell", "Cong tac giao dien - chua tu ban ca", false)
toggle(Sell, "Sell Common", "Tuy chon ban ca thuong", false)
toggle(Sell, "Sell Uncommon", "Tuy chon ban ca khong pho bien", false)
toggle(Sell, "Sell Rare", "Tuy chon ban ca hiem", false)
toggle(Sell, "Sell Legendary", "Tuy chon ban ca huyen thoai", false)
action(Sell, "Sell Rarity", "ALL").MouseButton1Click:Connect(function()
    -- Nut minh hoa
end)

-- TELEPORT PAGE
local Teleport = Pages["TELEPORT"]
section(Teleport, "LOCATION SELECTOR")

local locations = {
    "Moosewood",
    "Roslit Bay",
    "Sunstone Island",
    "Terrapin Island",
    "Forsaken Shores",
    "Mushgrove Swamp"
}

local selected = 1
local locationButton = action(Teleport, "Selected Location", locations[selected])

locationButton.MouseButton1Click:Connect(function()
    selected = selected % #locations + 1
    locationButton.Text = locations[selected]
end)

action(Teleport, "Teleport", "GO").MouseButton1Click:Connect(function()
    -- Chua thuc hien teleport trong game
end)

-- PLAYER PAGE
local PlayerPage = Pages["PLAYER"]
section(PlayerPage, "PLAYER CONTROL")
toggle(PlayerPage, "Anti AFK", "Cong tac giao dien - chua chan AFK", false)
toggle(PlayerPage, "Speed Boost", "Cong tac giao dien - chua doi toc do", false)
toggle(PlayerPage, "Jump Boost", "Cong tac giao dien - chua doi luc nhay", false)
toggle(PlayerPage, "Player Notifications", "Thong bao giao dien", true)

-- SETTINGS PAGE
local Settings = Pages["SETTINGS"]
section(Settings, "HUD SETTINGS")
toggle(Settings, "Show Header", "An/hien tieu de - tuy chon mau", true)
toggle(Settings, "Neon Effects", "Cong tac giao dien", true)
toggle(Settings, "Compact Mode", "Tuy chon giao dien", false)

local resetButton = action(Settings, "Interface", "RESET")
resetButton.MouseButton1Click:Connect(function()
    Main.Size = UDim2.new(0.65, 0, 0.78, 0)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
end)

-- TAB SWITCHING
local function showTab(name)
    for tabName, page in pairs(Pages) do
        page.Visible = tabName == name
        local tab = TabButtons[tabName]
        tab.BackgroundColor3 = tabName == name and C.CYAN or C.PANEL2
        tab.TextColor3 = tabName == name and C.BG or C.WHITE
    end
end

for name, tab in pairs(TabButtons) do
    tab.MouseButton1Click:Connect(function()
        showTab(name)
    end)
end

showTab("FISHING")

-- FOOTER
local Footer = label(Main, "● MIRUKU V1.2     STATUS: READY", 10, C.GREEN, Enum.Font.GothamBold)
Footer.Position = UDim2.new(0, 12, 1, -25)
Footer.Size = UDim2.new(1, -24, 0, 18)

-- DRAGGABLE HEADER
local dragging = false
local dragStart
local startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- MINIMIZE / REOPEN
local minimized = false

local Reopen = button(
    Gui,
    "»",
    UDim2.new(0, 48, 0, 48),
    UDim2.new(0, 12, 0.5, -24)
)
Reopen.Visible = false
Reopen.TextSize = 25

MinBtn.MouseButton1Click:Connect(function()
    minimized = true
    Main.Visible = false
    Reopen.Visible = true
end)

Reopen.MouseButton1Click:Connect(function()
    minimized = false
    Main.Visible = true
    Reopen.Visible = false
end)

-- CLOSE
CloseBtn.MouseButton1Click:Connect(function()
    Gui:Destroy()
end)

print("MIRUKU FISCH V1.2 WIDE HUD loaded!")
