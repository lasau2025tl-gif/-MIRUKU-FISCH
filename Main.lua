
--==================================================
-- MIRUKU V2.5 | BLACK HUD
-- SINGLE FILE | ANDROID FRIENDLY
-- UI + FEATURE MANAGER + WORLD SCANNER
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CLEAN OLD VERSION
local Old = PlayerGui:FindFirstChild("MIRUKU_V25")
if Old then Old:Destroy() end

-- THEME
local C = {
    Background = Color3.fromRGB(5, 7, 12),
    Panel = Color3.fromRGB(13, 17, 25),
    Button = Color3.fromRGB(25, 31, 43),
    Cyan = Color3.fromRGB(0, 220, 255),
    White = Color3.fromRGB(245, 248, 255),
    Gray = Color3.fromRGB(135, 150, 170),
    Red = Color3.fromRGB(190, 55, 65)
}

-- CORE
local Core = {Connections = {}}

function Core:Connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(self.Connections, c)
    return c
end

function Core:Cleanup()
    for _, c in ipairs(self.Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(self.Connections)
end

local function Corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 9)
    c.Parent = obj
end

local function Stroke(obj)
    local s = Instance.new("UIStroke")
    s.Color = C.Cyan
    s.Thickness = 1
    s.Parent = obj
end

local function Notify(message)
    print("[MIRUKU] " .. message)
end

-- FEATURE MANAGER
local Features = {
    AutoFish = false,
    AutoCast = false,
    AutoShake = false,
    InstantReel = false,
    AutoSell = false
}

local function ToggleFeature(name)
    if Features[name] == nil then return false end
    Features[name] = not Features[name]
    Notify(name .. (Features[name] and " ON" or " OFF"))
    return Features[name]
end

-- GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "MIRUKU_V25"
GUI.ResetOnSpawn = false
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(480, 300)
Main.Position = UDim2.new(0.5, -240, 0.5, -150)
Main.BackgroundColor3 = C.Background
Main.BorderSizePixel = 0
Main.Parent = GUI
Corner(Main, 13)
Stroke(Main)

-- HEADER
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 53)
Header.BackgroundColor3 = C.Panel
Header.BorderSizePixel = 0
Header.Parent = Main
Corner(Header, 13)

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(1, -105, 1, 0)
Logo.Position = UDim2.fromOffset(14, 0)
Logo.BackgroundTransparency = 1
Logo.Text = "MIRUKU V2.5"
Logo.TextColor3 = C.Cyan
Logo.TextSize = 19
Logo.Font = Enum.Font.GothamBlack
Logo.TextXAlignment = Enum.TextXAlignment.Left
Logo.Parent = Header

local function HeaderButton(text, x, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(34, 32)
    b.Position = UDim2.new(1, x, 0, 10)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = C.White
    b.TextSize = 19
    b.Font = Enum.Font.GothamBold
    b.Parent = Header
    Corner(b, 7)
    return b
end

local Min = HeaderButton("—", -78, C.Button)
local Close = HeaderButton("×", -39, C.Red)

-- DRAG SUPPORT
local dragging = false
local dragStart, startPosition

Core:Connect(Header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

Core:Connect(UIS.InputChanged, function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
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
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- NAVIGATION
local Nav = Instance.new("Frame")
Nav.Size = UDim2.new(1, -16, 0, 42)
Nav.Position = UDim2.fromOffset(8, 60)
Nav.BackgroundTransparency = 1
Nav.Parent = Main

local NavLayout = Instance.new("UIListLayout")
NavLayout.FillDirection = Enum.FillDirection.Horizontal
NavLayout.Padding = UDim.new(0, 5)
NavLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
NavLayout.Parent = Nav

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -16, 1, -116)
Content.Position = UDim2.fromOffset(8, 108)
Content.BackgroundColor3 = C.Panel
Content.BorderSizePixel = 0
Content.Parent = Main
Corner(Content, 10)

local Pages = {}

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C.Cyan
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new()
    page.Visible = false
    page.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.Parent = page

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 9)
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = page

    Pages[name] = page
    return page
end

local function ShowPage(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end
end

local function CreateTab(label, pageName)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(80, 36)
    b.BackgroundColor3 = C.Button
    b.Text = label
    b.TextColor3 = C.White
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = Nav
    Corner(b, 7)

    Core:Connect(b.MouseButton1Click, function()
        ShowPage(pageName)
    end)
end

-- PAGES
local FishingPage = CreatePage("Fishing")
local MapPage = CreatePage("Map")
local NPCPage = CreatePage("NPC")
local SettingsPage = CreatePage("Settings")

CreateTab("FISH", "Fishing")
CreateTab("MAP", "Map")
CreateTab("NPC", "NPC")
CreateTab("SET", "Settings")

ShowPage("Fishing")

-- BUTTON BUILDER
local function MakeButton(page, label, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 42)
    b.BackgroundColor3 = C.Button
    b.Text = label
    b.TextColor3 = C.White
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.Parent = page
    Corner(b, 8)

    if callback then
        Core:Connect(b.MouseButton1Click, callback)
    end

    return b
end

local function MakeSearch(page, placeholder)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 38)
    box.BackgroundColor3 = C.Button
    box.TextColor3 = C.White
    box.PlaceholderColor3 = C.Gray
    box.PlaceholderText = placeholder
    box.Text = ""
    box.TextSize = 13
    box.Font = Enum.Font.Gotham
    box.ClearTextOnFocus = false
    box.Parent = page
    Corner(box, 8)
    return box
end

-- FISHING BUTTONS
local function AddFeature(name, label)
    local b = MakeButton(FishingPage, label .. " : OFF")

    Core:Connect(b.MouseButton1Click, function()
        local enabled = ToggleFeature(name)
        b.Text = label .. (enabled and " : ON" or " : OFF")
        b.BackgroundColor3 = enabled and C.Cyan or C.Button
        b.TextColor3 = enabled and C.Background or C.White
    end)
end

AddFeature("AutoFish", "AUTO FISH")
AddFeature("AutoCast", "AUTO CAST")
AddFeature("AutoShake", "AUTO SHAKE")
AddFeature("InstantReel", "INSTANT REEL")
AddFeature("AutoSell", "AUTO SELL")

-- SEARCH RESULT HELPERS
local function MakeResult(page, name)
    local b = MakeButton(page, name)
    b:SetAttribute("MIRUKU_RESULT", true)
end

local function ClearResults(page)
    for _, obj in ipairs(page:GetChildren()) do
        if obj:GetAttribute("MIRUKU_RESULT") then
            obj:Destroy()
        end
    end
end

-- MAP SCANNER
local MapSearch = MakeSearch(MapPage, "Search loaded map objects...")
local MapRefresh
local MapItems = {}

local function DisplayMap()
    ClearResults(MapPage)
    local query = MapSearch.Text:lower()
    local count = 0

    for _, obj in ipairs(MapItems) do
        if obj.Parent and obj.Name:lower():find(query, 1, true) then
            MakeResult(MapPage, obj.Name)
            count += 1
            if count >= 100 then break end
        end
    end
end

local function RefreshMap()
    table.clear(MapItems)

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            table.insert(MapItems, obj)
        end
    end

    Notify("MAP OBJECTS: " .. #MapItems)
    DisplayMap()
end

MapRefresh = MakeButton(MapPage, "REFRESH MAP", RefreshMap)
Core:Connect(MapSearch:GetPropertyChangedSignal("Text"), DisplayMap)

-- NPC SCANNER
local NPCSearch = MakeSearch(NPCPage, "Search loaded NPC...")
local NPCItems = {}

local function DisplayNPC()
    ClearResults(NPCPage)
    local query = NPCSearch.Text:lower()
    local count = 0

    for _, obj in ipairs(NPCItems) do
        if obj.Parent and obj.Name:lower():find(query, 1, true) then
            MakeResult(NPCPage, obj.Name)
            count += 1
            if count >= 100 then break end
        end
    end
end

local function RefreshNPC()
    table.clear(NPCItems)

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model")
        and obj:FindFirstChildOfClass("Humanoid")
        and not Players:GetPlayerFromCharacter(obj) then
            table.insert(NPCItems, obj)
        end
    end

    table.sort(NPCItems, function(a, b)
        return a.Name:lower() < b.Name:lower()
    end)

    Notify("NPC FOUND: " .. #NPCItems)
    DisplayNPC()
end

MakeButton(NPCPage, "REFRESH NPC", RefreshNPC)
Core:Connect(NPCSearch:GetPropertyChangedSignal("Text"), DisplayNPC)

-- SETTINGS
local Compact = false

MakeButton(SettingsPage, "COMPACT MODE", function()
    Compact = not Compact
    Main.Size = Compact
        and UDim2.fromOffset(315, 380)
        or UDim2.fromOffset(365, 440)
end)

MakeButton(SettingsPage, "RESET FEATURES", function()
    for name in pairs(Features) do
        Features[name] = false
    end
    Notify("FEATURE STATES RESET")
end)

-- MINIMIZE BUBBLE
local Bubble = Instance.new("TextButton")
Bubble.Size = UDim2.fromOffset(55, 55)
Bubble.Position = UDim2.new(0, 18, 0.5, 0)
Bubble.BackgroundColor3 = C.Panel
Bubble.Text = "M"
Bubble.TextColor3 = C.Cyan
Bubble.TextSize = 23
Bubble.Font = Enum.Font.GothamBlack
Bubble.Visible = false
Bubble.Parent = GUI
Corner(Bubble, 30)
Stroke(Bubble)

Core:Connect(Min.MouseButton1Click, function()
    Main.Visible = false
    Bubble.Visible = true
end)

Core:Connect(Bubble.MouseButton1Click, function()
    Main.Visible = true
    Bubble.Visible = false
end)

Core:Connect(Close.MouseButton1Click, function()
    Core:Cleanup()
    GUI:Destroy()
end)

-- INITIAL SCAN
RefreshMap()
RefreshNPC()

print("[MIRUKU V2.5 BLACK HUD] LOADED")

