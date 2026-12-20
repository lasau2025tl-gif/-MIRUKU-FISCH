
--========================================================
-- MIRUKU V6.0 | ULTIMATE BLACK PHANTOM
-- SINGLE FILE | ANDROID HUD
-- UI + CORE + ENGINE MANAGER + CONNECTOR
-- MAP SCANNER + NPC SCANNER + DIAGNOSTICS
--========================================================

-- SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--========================================================
-- CONFIG
--========================================================

local CONFIG = {
    Name = "MIRUKU_V60",
    Width = 650,
    Height = 370,
    ScanLimit = 100
}

--========================================================
-- BLACK PHANTOM THEME
--========================================================

local C = {
    Background = Color3.fromRGB(5,5,5),
    Panel = Color3.fromRGB(13,13,13),
    Panel2 = Color3.fromRGB(23,23,23),
    Card = Color3.fromRGB(17,17,17),
    Border = Color3.fromRGB(48,48,48),
    White = Color3.fromRGB(255,255,255),
    Silver = Color3.fromRGB(205,205,205),
    Grey = Color3.fromRGB(135,135,135),
    Green = Color3.fromRGB(60,210,120),
    Red = Color3.fromRGB(230,65,65),
    Yellow = Color3.fromRGB(220,190,100)
}

--========================================================
-- CLEAN OLD GUI
--========================================================

local old = PlayerGui:FindFirstChild(CONFIG.Name)
if old then old:Destroy() end

--========================================================
-- CORE
--========================================================

local Core = {
    Connections = {},
    Logs = {}
}

function Core:Connect(connection)
    table.insert(self.Connections, connection)
    return connection
end

function Core:Log(message)
    local line = os.date("%H:%M:%S") .. " | " .. tostring(message)
    table.insert(self.Logs, line)
    print("[MIRUKU] " .. line)

    if #self.Logs > 50 then
        table.remove(self.Logs, 1)
    end
end

function Core:Cleanup()
    for _, connection in ipairs(self.Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(self.Connections)
end

--========================================================
-- ENGINE MANAGER
--========================================================

local Engine = {
    Registry = {},
    Running = {},
    Status = {},
    Errors = {}
}

function Engine:Register(name, callback)
    if type(name) ~= "string"
    or type(callback) ~= "function" then
        return false, "INVALID ENGINE"
    end

    if self.Registry[name] then
        return false, "ALREADY REGISTERED"
    end

    self.Registry[name] = callback
    self.Status[name] = "CONNECTED"

    Core:Log(name .. " CONNECTED")
    return true
end

function Engine:Start(name)
    local callback = self.Registry[name]

    if not callback then
        return false, "NOT CONNECTED"
    end

    if self.Running[name] then
        return false, "ALREADY RUNNING"
    end

    local state = {Active = true}
    self.Running[name] = state
    self.Status[name] = "RUNNING"

    task.spawn(function()
        local ok, err = pcall(function()
            callback(function()
                return state.Active
            end)
        end)

        if self.Running[name] == state then
            self.Running[name] = nil

            if ok then
                self.Status[name] = "CONNECTED"
            else
                self.Status[name] = "ERROR"
                self.Errors[name] = tostring(err)
                Core:Log(name .. " ERROR: " .. tostring(err))
            end
        end
    end)

    Core:Log(name .. " STARTED")
    return true
end

function Engine:Stop(name)
    local state = self.Running[name]

    if state then
        state.Active = false
        self.Running[name] = nil
    end

    self.Status[name] = self.Registry[name]
        and "CONNECTED" or "NOT CONNECTED"

    Core:Log(name .. " STOPPED")
end

function Engine:StopAll()
    local names = {}

    for name in pairs(self.Running) do
        table.insert(names, name)
    end

    for _, name in ipairs(names) do
        self:Stop(name)
    end
end

function Engine:GetStatus(name)
    if self.Running[name] then
        return "RUNNING"
    end

    return self.Status[name]
        or (self.Registry[name] and "CONNECTED" or "NOT CONNECTED")
end

--========================================================
-- AUTO ENGINE CONNECTOR
--========================================================

local EngineConnector = {
    Modules = {},
    Connected = {}
}

function EngineConnector:Register(name, callback)
    if self.Connected[name] then
        return false, "ALREADY CONNECTED"
    end

    local ok, message = Engine:Register(name, callback)
    if not ok then return false, message end

    self.Modules[name] = callback
    self.Connected[name] = true

    Core:Log("CONNECTOR: " .. name)
    return true
end

function EngineConnector:Status()
    local result = {}

    for name in pairs(self.Modules) do
        result[name] = Engine:GetStatus(name)
    end

    return result
end

function EngineConnector:Disconnect(name)
    Engine:Stop(name)
    self.Modules[name] = nil
    self.Connected[name] = nil
    Engine.Registry[name] = nil
    Engine.Status[name] = "NOT CONNECTED"
end

function EngineConnector:DisconnectAll()
    Engine:StopAll()

    local names = {}
    for name in pairs(self.Connected) do
        table.insert(names, name)
    end

    for _, name in ipairs(names) do
        self:Disconnect(name)
    end
end

-- Feature names are manager entries only.
local Features = {
    "AutoFish",
    "AutoCast",
    "AutoShake",
    "InstantReel",
    "AutoSell"
}

for _, name in ipairs(Features) do
    Engine.Status[name] = "NOT CONNECTED"
end

--========================================================
-- UI HELPERS
--========================================================

local function New(class, props, parent)
    local obj = Instance.new(class)

    for k,v in pairs(props or {}) do
        obj[k] = v
    end

    obj.Parent = parent
    return obj
end

local function Round(obj, radius)
    New("UICorner", {
        CornerRadius = UDim.new(0, radius or 9)
    }, obj)
end

local function Outline(obj, color)
    New("UIStroke", {
        Color = color or C.Border,
        Thickness = 1,
        Transparency = 0.15
    }, obj)
end

local function Text(parent, value, size, color, height)
    return New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1,0,0,height or 25),
        Text = value,
        TextColor3 = color or C.White,
        Font = Enum.Font.GothamMedium,
        TextSize = size or 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true
    }, parent)
end

local function Button(parent, value, callback)
    local b = New("TextButton", {
        Size = UDim2.new(1,0,0,38),
        BackgroundColor3 = C.Panel2,
        BorderSizePixel = 0,
        Text = value,
        TextColor3 = C.White,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = true
    }, parent)

    Round(b, 8)
    Outline(b)

    b.Activated:Connect(callback)
    return b
end

local function List(parent)
    local layout = New("UIListLayout", {
        Padding = UDim.new(0,7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, parent)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if parent:IsA("ScrollingFrame") then
            parent.CanvasSize = UDim2.fromOffset(
                0, layout.AbsoluteContentSize.Y + 12
            )
        end
    end)
end

--========================================================
-- SCREEN GUI
--========================================================

local GUI = New("ScreenGui", {
    Name = CONFIG.Name,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize
    or Vector2.new(700,400)

local W = math.min(CONFIG.Width, viewport.X - 16)
local H = math.min(CONFIG.Height, viewport.Y - 20)

local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(W,H),
    Position = UDim2.new(0.5,-W/2,0.5,-H/2),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    Active = true
}, GUI)

Round(Main,14)
Outline(Main,C.Border)

--========================================================
-- HEADER
--========================================================

local Header = New("Frame", {
    Size = UDim2.new(1,-16,0,48),
    Position = UDim2.fromOffset(8,7),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0
}, Main)

Round(Header,9)

local Brand = Text(Header,"MIRUKU",21,C.White,26)
Brand.Position = UDim2.fromOffset(12,1)
Brand.Font = Enum.Font.GothamBlack

local Version = Text(Header,"V6.0  |  ULTIMATE BLACK PHANTOM",9,C.Grey,15)
Version.Position = UDim2.fromOffset(13,28)

local Close = New("TextButton",{
    Size = UDim2.fromOffset(32,30),
    Position = UDim2.new(1,-40,0,9),
    BackgroundColor3 = Color3.fromRGB(45,18,18),
    Text = "X",
    TextColor3 = C.Red,
    Font = Enum.Font.GothamBold,
    TextSize = 14
},Header)
Round(Close,7)

local Min = New("TextButton",{
    Size = UDim2.fromOffset(32,30),
    Position = UDim2.new(1,-78,0,9),
    BackgroundColor3 = C.Panel2,
    Text = "—",
    TextColor3 = C.Silver,
    Font = Enum.Font.GothamBold,
    TextSize = 17
},Header)
Round(Min,7)

--========================================================
-- DRAG SYSTEM
--========================================================

local dragging = false
local dragInput, dragStart, startPosition

Core:Connect(Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
        dragInput = input
    end
end))

Core:Connect(UIS.InputChanged:Connect(function(input)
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
end))

Core:Connect(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end))

--========================================================
-- NAVIGATION
--========================================================

local Nav = New("Frame",{
    Size = UDim2.new(1,-16,0,34),
    Position = UDim2.fromOffset(8,61),
    BackgroundTransparency = 1
},Main)

local NavLayout = New("UIListLayout",{
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0,6),
    SortOrder = Enum.SortOrder.LayoutOrder
},Nav)

local Pages = New("Frame",{
    Size = UDim2.new(1,-16,1,-105),
    Position = UDim2.fromOffset(8,101),
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0
},Main)

Round(Pages,10)

local PageNames = {"FISH","MAP","NPC","SETTINGS"}
local PageFrames = {}
local NavButtons = {}

for _,name in ipairs(PageNames) do
    local tab = New("TextButton",{
        Size = UDim2.new(0.25,-5,1,0),
        BackgroundColor3 = C.Panel2,
        BorderSizePixel = 0,
        Text = name,
        TextColor3 = C.Grey,
        Font = Enum.Font.GothamBold,
        TextSize = 10
    },Nav)

    Round(tab,7)
    NavButtons[name] = tab

    local page = New("ScrollingFrame",{
        Name = name,
        Size = UDim2.new(1,-16,1,-16),
        Position = UDim2.fromOffset(8,8),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.Silver,
        CanvasSize = UDim2.new(0,0,0,0)
    },Pages)

    List(page)
    page.Visible = false
    PageFrames[name] = page
end

local function ShowPage(name)
    for tabName,page in pairs(PageFrames) do
        local active = tabName == name
        page.Visible = active

        NavButtons[tabName].BackgroundColor3 =
            active and Color3.fromRGB(42,42,42) or C.Panel2

        NavButtons[tabName].TextColor3 =
            active and C.White or C.Grey
    end
end

for name,tab in pairs(NavButtons) do
    tab.Activated:Connect(function()
        ShowPage(name)
    end)
end

--========================================================
-- ENGINE STATUS
--========================================================

local StatusLabels = {}
local ActionButtons = {}

local function StatusColor(status)
    if status == "RUNNING" then return C.Green end
    if status == "ERROR" then return C.Red end
    if status == "CONNECTED" then return C.Silver end
    return C.Grey
end

local function RefreshStatus()
    for _,name in ipairs(Features) do
        local status = Engine:GetStatus(name)

        if StatusLabels[name] then
            StatusLabels[name].Text = status
            StatusLabels[name].TextColor3 = StatusColor(status)
        end

        if ActionButtons[name] then
            ActionButtons[name].Text =
                status == "RUNNING" and "STOP"
                or status == "CONNECTED" and "START"
                or "UNAVAILABLE"

            ActionButtons[name].TextColor3 =
                status == "RUNNING" and C.Green or C.Silver
        end
    end
end

--========================================================
-- FISH PAGE
--========================================================

local Fish = PageFrames.FISH

Text(Fish,"FISHING CONTROL CENTER",15,C.White,25)
Text(Fish,"ENGINE MANAGEMENT",9,C.Grey,17)

for _,name in ipairs(Features) do
    local card = New("Frame",{
        Size = UDim2.new(1,0,0,48),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0
    },Fish)

    Round(card,8)
    Outline(card)

    local title = Text(card,name,12,C.White,22)
    title.Position = UDim2.fromOffset(10,3)

    local status = Text(card,"NOT CONNECTED",9,C.Grey,16)
    status.Position = UDim2.fromOffset(10,26)
    StatusLabels[name] = status

    local action = New("TextButton",{
        Size = UDim2.fromOffset(95,30),
        Position = UDim2.new(1,-105,0,9),
        BackgroundColor3 = C.Panel2,
        Text = "UNAVAILABLE",
        TextColor3 = C.Grey,
        Font = Enum.Font.GothamBold,
        TextSize = 9
    },card)

    Round(action,7)
    ActionButtons[name] = action

    action.Activated:Connect(function()
        if Engine:GetStatus(name) == "RUNNING" then
            Engine:Stop(name)
        elseif Engine.Registry[name] then
            local ok,err = Engine:Start(name)
            if not ok then Core:Log(err) end
        else
            Core:Log(name .. " HAS NO CONNECTED ENGINE")
        end

        RefreshStatus()
    end)
end

--========================================================
-- SCANNER HELPER
--========================================================

local function CreateSearch(parent, placeholder)
    local search = New("TextBox",{
        Size = UDim2.new(1,0,0,36),
        BackgroundColor3 = C.Panel2,
        Text = "",
        PlaceholderText = placeholder,
        PlaceholderColor3 = C.Grey,
        TextColor3 = C.White,
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        TextSize = 11
    },parent)

    Round(search,8)
    return search
end

local function CreateResults(parent)
    local results = New("ScrollingFrame",{
        Size = UDim2.new(1,0,0,160),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.Silver,
        CanvasSize = UDim2.new(0,0,0,0)
    },parent)

    Round(results,8)

    local layout = New("UIListLayout",{
        Padding = UDim.new(0,4),
        SortOrder = Enum.SortOrder.LayoutOrder
    },results)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        results.CanvasSize = UDim2.fromOffset(
            0,layout.AbsoluteContentSize.Y + 8
        )
    end)

    return results
end

local function ClearResults(results)
    for _,child in ipairs(results:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end

local function AddResult(results,value)
    local item = New("TextLabel",{
        Size = UDim2.new(1,-8,0,24),
        BackgroundColor3 = C.Panel2,
        BorderSizePixel = 0,
        Text = "  " .. value,
        TextColor3 = C.Silver,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    },results)

    Round(item,5)
end

--========================================================
-- MAP PAGE
--========================================================

local Map = PageFrames.MAP

Text(Map,"WORLD SCANNER",15,C.White,26)
Text(Map,"Objects currently loaded on client",9,C.Grey,18)

local MapSearch = CreateSearch(Map,"Search map object...")
local MapResults = CreateResults(Map)

Button(Map,"SCAN WORLD",function()
    ClearResults(MapResults)

    local query = string.lower(MapSearch.Text)
    local count = 0

    for _,obj in ipairs(workspace:GetDescendants()) do
        if count >= CONFIG.ScanLimit then break end

        if obj:IsA("Model") or obj:IsA("BasePart") then
            if query == "" or string.find(
                string.lower(obj.Name),query,1,true
            ) then
                count += 1
                AddResult(MapResults,obj.Name .. " | " .. obj.ClassName)
            end
        end
    end

    Core:Log("MAP SCAN: " .. count .. " RESULTS")
end)

--========================================================
-- NPC PAGE
--========================================================

local NPC = PageFrames.NPC

Text(NPC,"NPC DISCOVERY",15,C.White,26)
Text(NPC,"Loaded humanoid models excluding players",9,C.Grey,18)

local NPCSearch = CreateSearch(NPC,"Search NPC...")
local NPCResults = CreateResults(NPC)

Button(NPC,"SCAN NPC",function()
    ClearResults(NPCResults)

    local query = string.lower(NPCSearch.Text)
    local count = 0

    for _,obj in ipairs(workspace:GetDescendants()) do
        if count >= CONFIG.ScanLimit then break end

        if obj:IsA("Model")
        and obj:FindFirstChildOfClass("Humanoid")
        and not Players:GetPlayerFromCharacter(obj) then

            if query == "" or string.find(
                string.lower(obj.Name),query,1,true
            ) then
                count += 1
                AddResult(NPCResults,obj.Name)
            end
        end
    end

    Core:Log("NPC SCAN: " .. count .. " RESULTS")
end)

--========================================================
-- SETTINGS PAGE
--========================================================

local Settings = PageFrames.SETTINGS

Text(Settings,"SYSTEM CONTROL",15,C.White,26)

Button(Settings,"REFRESH ENGINE STATUS",function()
    RefreshStatus()
    Core:Log("STATUS REFRESHED")
end)

Button(Settings,"STOP ALL ENGINES",function()
    Engine:StopAll()
    RefreshStatus()
end)

Button(Settings,"DISCONNECT ALL ENGINES",function()
    EngineConnector:DisconnectAll()
    RefreshStatus()
end)

Button(Settings,"ENGINE DIAGNOSTICS",function()
    Core:Log("GUI: ACTIVE")
    Core:Log("CORE: READY")
    Core:Log("ENGINE MANAGER: READY")
    Core:Log("CONNECTOR: READY")

    local count = 0
    for _ in pairs(Engine.Running) do
        count += 1
    end

    Core:Log("RUNNING ENGINES: " .. count)
end)

local LogBox = New("TextLabel",{
    Size = UDim2.new(1,0,0,115),
    BackgroundColor3 = C.Card,
    Text = "MIRUKU V6.0 READY",
    TextColor3 = C.Grey,
    Font = Enum.Font.Code,
    TextSize = 9,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
},Settings)

Round(LogBox,8)

--========================================================
-- MINIMIZE BUBBLE
--========================================================

local Bubble = New("TextButton",{
    Size = UDim2.fromOffset(52,52),
    Position = UDim2.new(0,15,0.5,0),
    BackgroundColor3 = C.Background,
    Text = "M",
    TextColor3 = C.White,
    Font = Enum.Font.GothamBlack,
    TextSize = 22,
    Visible = false
},GUI)

Round(Bubble,50)
Outline(Bubble,C.Border)

Min.Activated:Connect(function()
    Main.Visible = false
    Bubble.Visible = true
end)

Bubble.Activated:Connect(function()
    Main.Visible = true
    Bubble.Visible = false
end)

--========================================================
-- LIVE STATUS / LOGS
--========================================================

local timer = 0

Core:Connect(RunService.Heartbeat:Connect(function(dt)
    timer += dt

    if timer >= 1 then
        timer = 0

        if not GUI.Parent then return end

        RefreshStatus()

        local lines = {}
        local first = math.max(1,#Core.Logs - 7)

        for i = first,#Core.Logs do
            table.insert(lines,Core.Logs[i])
        end

        LogBox.Text = table.concat(lines,"\n")
    end
end))

--========================================================
-- CLOSE
--========================================================

local closed = false

Close.Activated:Connect(function()
    if closed then return end
    closed = true

    Engine:StopAll()
    Core:Cleanup()
    GUI:Destroy()
end)

--========================================================
-- INITIALIZE
--========================================================

-- MIRUKU TEST ENGINE

local success, message = EngineConnector:Register(
    "TEST_ENGINE",
    function(isRunning)

        Core:Log("TEST ENGINE STARTED")

        while isRunning() do
            task.wait(2)
        end

        Core:Log("TEST ENGINE STOPPED")
    end
)

print("ENGINE CONNECTIion:true", success, message)

local started = Engine:Start("TEST_ENGINE")
print("ENGINE START:true", started)

ShowPage("FISH")
RefreshStatus()

Core:Log("MIRUKU V6.0 INITIALIZED")
Core:Log("BLACK PHANTOM THEME LOADED")
Core:Log("ENGINE MANAGER READY")
Core:Log("AUTO CONNECTOR READY")
Core:Log("MAP SCANNER READY")
Core:Log("NPC SCANNER READY")
Core:Log("FISCH GAMEPLAY ENGINES NOT CONNECTED")

print("======================================")
print(" MIRUKU V6.0 ULTIMATE BLACK PHANTOM")
print(" SYSTEM INITIALIZED")
print("======================================")
