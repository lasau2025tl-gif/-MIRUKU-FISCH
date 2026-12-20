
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
-- MIRUKU V2.0 | FULL MAP + ALL NPC
-- LIVE WORLD SCANNER
--==================================================

local MapPage = CreatePage("Map")
local NPCPage = CreatePage("NPC")

CreateTab("MAP", "Map")
CreateTab("NPC", "NPC")

local function NewCorner(obj)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = obj
end

local function MakeSearch(page, placeholder)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -4, 0, 38)
    box.BackgroundColor3 = C.Panel
    box.TextColor3 = C.White
    box.PlaceholderColor3 = C.Gray
    box.PlaceholderText = placeholder
    box.Text = ""
    box.TextSize = 13
    box.Font = Enum.Font.Gotham
    box.ClearTextOnFocus = false
    box.Parent = page
    NewCorner(box)
    return box
end

local function MakeRefresh(page)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -4, 0, 38)
    button.BackgroundColor3 = C.Cyan
    button.Text = "REFRESH DATABASE"
    button.TextColor3 = C.Background
    button.Font = Enum.Font.GothamBold
    button.TextSize = 12
    button.Parent = page
    NewCorner(button)
    return button
end

local function MakeResult(page, title, action)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -4, 0, 45)
    button.BackgroundColor3 = C.Button
    button.Text = "  " .. title .. "      TELEPORT"
    button.TextColor3 = C.White
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.Parent = page
    NewCorner(button)

    button.MouseButton1Click:Connect(action)
end

-- TELEPORT ENGINE

local function TeleportTo(object)
    if not object or not object:IsDescendantOf(workspace) then
        Notify("TARGET NOT FOUND")
        return
    end

    local character = Player.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    if not root then
        Notify("CHARACTER NOT READY")
        return
    end

    local success = pcall(function()
        local targetCFrame

        if object:IsA("Model") then
            targetCFrame = object:GetPivot()
        elseif object:IsA("BasePart") then
            targetCFrame = object.CFrame
        end

        if not targetCFrame then
            error("No target position")
        end

        character:PivotTo(
            targetCFrame * CFrame.new(0, 0, 5)
        )
    end)

    Notify(success and "TELEPORT REQUESTED"
        or "TELEPORT FAILED")
end

--==================================================
-- FULL MAP DATABASE
--==================================================

local MapNames = {
    "Moosewood",
    "Roslit Bay",
    "Sunstone Island",
    "Terrapin Island",
    "Forsaken Shores",
    "Mushgrove Swamp",
    "Snowcap Island",
    "Ancient Isle",
    "Cursed Isle",
    "Statue of Sovereignty",
    "Castaway Cliffs",
    "Everturn Forest",
    "Grand Reef",
    "Lost Jungle",
    "Drylands",
    "Scoria Reach",
    "Tidefall",
    "Treasure Island",
    "Desolate Deep",
    "Desolate Pocket",
    "Brine Pool",
    "Vertigo",
    "The Depths",
    "Atlantis",
    "Mariana's Veil",
    "Northern Expedition",
    "Boreal Pines",
    "Wrath of Olympus",
    "Trade Plaza",
    "Aquarium",

    -- CAVES / SECRET AREAS

    "Ancient Archives",
    "Roslit Volcano",
    "Roslit Pond",
    "Sunstone Cave",
    "Nate's Cave",
    "Mineshaft",
    "Terrapin Cave",
    "Olm Cave",
    "Alligator Marsh",
    "Keepers Altar",
    "Sovereignty Mines",
    "Snowcap Cave",
    "Snowburrow",
    "Desolate Pocket",
    "Crimson Cavern",
    "Luminescent Cavern",
    "Forgotten Temple",
    "Toxic Grove",
    "Nectar Den",
    "Overgrowth Caves",
    "Frigid Cavern",
    "Glacial Grotto",
    "Crystal Fissure",
    "Astral Cavern",
    "Poseidon Temple",
    "Zeus Trial",
    "Kraken Lair",
    "Volcanic Vents",
    "Challenger's Deep",
    "Abyssal Zenith",
    "Calm Zone",
    "Obsidian Trench",
    "The Arch",
    "Haddock Rock",
    "Birch Cay",
    "Earmark Island",
    "Harvesters Spike",
    "The Bunker",
    "Cultist Lair",
    "Winter Village"
}

local MapSearch = MakeSearch(
    MapPage, "Search island / cave / area..."
)

local MapRefresh = MakeRefresh(MapPage)

local MapResults = {}

local function FindMapTarget(name)
    local exact

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name:lower() == name:lower() then
            if obj:IsA("Model") or obj:IsA("BasePart") then
                exact = obj
                break
            end
        end
    end

    return exact
end

local function RefreshMap()
    table.clear(MapResults)

    for _, name in ipairs(MapNames) do
        local target = FindMapTarget(name)

        if target then
            table.insert(MapResults, {
                Name = name,
                Object = target
            })
        end
    end

    Notify("MAP FOUND: " .. #MapResults)
end

local function DisplayMap()
    for _, item in ipairs(MapResults) do
        if item.Object.Parent
        and item.Name:lower():find(
            MapSearch.Text:lower(), 1, true
        ) then

            MakeResult(MapPage, item.Name, function()
                TeleportTo(item.Object)
            end)
        end
    end
end

local function ClearResults(page)
    for _, obj in ipairs(page:GetChildren()) do
        if obj:IsA("TextButton")
        and obj ~= MapRefresh then
            obj:Destroy()
        end
    end
end

MapRefresh.MouseButton1Click:Connect(function()
    ClearResults(MapPage)
    RefreshMap()
    DisplayMap()
end)

MapSearch:GetPropertyChangedSignal("Text"):Connect(function()
    ClearResults(MapPage)
    DisplayMap()
end)

--==================================================
-- ALL NPC SCANNER
--==================================================

local NPCSearch = MakeSearch(
    NPCPage, "Search all NPC..."
)

local NPCRefresh = MakeRefresh(NPCPage)

local NPCResults = {}

local function RefreshNPC()
    table.clear(NPCResults)

    local seen = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model")
        and obj:FindFirstChildOfClass("Humanoid")
        and not Players:GetPlayerFromCharacter(obj)
        and not seen[obj] then

            local root = obj:FindFirstChild("HumanoidRootPart")
                or obj:FindFirstChild("Head")
                or obj.PrimaryPart

            if root then
                seen[obj] = true

                table.insert(NPCResults, {
                    Name = obj.Name,
                    Object = obj
                })
            end
        end
    end

    table.sort(NPCResults, function(a, b)
        return a.Name:lower() < b.Name:lower()
    end)

    Notify("NPC FOUND: " .. #NPCResults)
end

local function DisplayNPC()
    for _, item in ipairs(NPCResults) do
        if item.Object.Parent
        and item.Name:lower():find(
            NPCSearch.Text:lower(), 1, true
        ) then

            MakeResult(NPCPage, item.Name, function()
                TeleportTo(item.Object)
            end)
        end
    end
end

NPCRefresh.MouseButton1Click:Connect(function()
    ClearResults(NPCPage)
    RefreshNPC()
    DisplayNPC()
end)

NPCSearch:GetPropertyChangedSignal("Text"):Connect(function()
    ClearResults(NPCPage)
    DisplayNPC()
end)

-- INITIAL SCAN

RefreshMap()
RefreshNPC()

ClearResults(MapPage)
ClearResults(NPCPage)

DisplayMap()
DisplayNPC()

print("[MIRUKU] FULL MAP + NPC LOADED")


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
