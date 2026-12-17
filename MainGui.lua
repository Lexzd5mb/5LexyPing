
--==================================================
-- LIQUID GLASS HUD V2
-- FPS + PING + WIB + PERFORMANCE CONTROL
-- StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CONFIG
local CONFIG = {
    HUDWidth = 350,
    HUDHeight = 42,

    PanelWidth = 275,
    PanelHeight = 125,

    TopOffset = 12,
    UpdateInterval = 0.5,

    Glass = Color3.fromRGB(25, 26, 35),
    Accent = Color3.fromRGB(190, 155, 255),
    Text = Color3.fromRGB(245, 245, 255),
}

-- CLEANUP
local Old = PlayerGui:FindFirstChild("PerformanceHUD")
if Old then Old:Destroy() end

-- SCREEN GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "PerformanceHUD"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 10000
GUI.Parent = PlayerGui

--==================================================
-- UI FUNCTIONS
--==================================================

local function Glass(parent, name, size, position)

    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = CONFIG.Glass
    frame.BackgroundTransparency = 0.13
    frame.BorderSizePixel = 0
    frame.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 13)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(220, 215, 255)
    stroke.Transparency = 0.72
    stroke.Thickness = 1
    stroke.Parent = frame

    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(
            0, Color3.fromRGB(75, 76, 95)
        ),
        ColorSequenceKeypoint.new(
            1, Color3.fromRGB(15, 16, 24)
        )
    })
    gradient.Parent = frame

    return frame
end

local function Text(parent, name, value, size, color)

    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.BackgroundTransparency = 1
    label.Text = value
    label.TextColor3 = color or CONFIG.Text
    label.TextSize = 12
    label.Font = Enum.Font.GothamMedium
    label.Parent = parent

    return label
end

--==================================================
-- TOP HUD
--==================================================

local HUD = Glass(
    GUI,
    "HUD",
    UDim2.fromOffset(CONFIG.HUDWidth, CONFIG.HUDHeight),
    UDim2.new(0.5, -25, 0, CONFIG.TopOffset)
)

HUD.AnchorPoint = Vector2.new(0.5, 0)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -15, 1, 0)
Content.Position = UDim2.fromOffset(8, 0)
Content.BackgroundTransparency = 1
Content.Parent = HUD

local Layout = Instance.new("UIListLayout")
Layout.FillDirection = Enum.FillDirection.Horizontal
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Layout.VerticalAlignment = Enum.VerticalAlignment.Center
Layout.Padding = UDim.new(0, 10)
Layout.Parent = Content

local function Metric(name, width, color)

    local label = Text(
        Content,
        name,
        "--",
        UDim2.fromOffset(width, CONFIG.HUDHeight),
        color
    )

    label.TextXAlignment = Enum.TextXAlignment.Center

    return label
end

local function Separator()

    local line = Instance.new("Frame")
    line.Size = UDim2.fromOffset(1, 20)
    line.BackgroundColor3 = Color3.fromRGB(180, 180, 200)
    line.BackgroundTransparency = 0.7
    line.BorderSizePixel = 0
    line.Parent = Content

end

local FPSLabel = Metric("FPS", 55)
Separator()

local PingLabel = Metric("PING", 60)
Separator()

local TimeLabel = Metric("WIB", 110, CONFIG.Accent)

--==================================================
-- PLUS / MINUS BUTTON
--==================================================

local ToggleFrame = Glass(
    GUI,
    "ToggleButton",
    UDim2.fromOffset(38, 38),
    UDim2.new(0.5, 158, 0, 14)
)

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.fromScale(1, 1)
ToggleButton.BackgroundTransparency = 1
ToggleButton.Text = "+"
ToggleButton.TextColor3 = CONFIG.Accent
ToggleButton.TextSize = 24
ToggleButton.Font = Enum.Font.GothamMedium
ToggleButton.Parent = ToggleFrame

--==================================================
-- SMALL CONTROL PANEL
--==================================================

local Panel = Glass(
    GUI,
    "ControlPanel",
    UDim2.fromOffset(
        CONFIG.PanelWidth,
        CONFIG.PanelHeight
    ),
    UDim2.new(0.5, 0, 0, 64)
)

Panel.AnchorPoint = Vector2.new(0.5, 0)
Panel.Visible = false

local Header = Text(
    Panel,
    "Header",
    "PERFORMANCE",
    UDim2.new(1, -25, 0, 28),
    CONFIG.Text
)

Header.Position = UDim2.fromOffset(13, 2)
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Font = Enum.Font.GothamBold
Header.TextSize = 12

local Line = Instance.new("Frame")
Line.Size = UDim2.new(1, -26, 0, 1)
Line.Position = UDim2.fromOffset(13, 31)
Line.BackgroundColor3 = Color3.fromRGB(180, 180, 200)
Line.BackgroundTransparency = 0.75
Line.BorderSizePixel = 0
Line.Parent = Panel

--==================================================
-- TOGGLE STATES
--==================================================

local State = {
    Rendering = false,
    Boost = false,
}

local function CreateSwitch(name, description, y)

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -24, 0, 37)
    row.Position = UDim2.fromOffset(12, y)
    row.BackgroundTransparency = 1
    row.Parent = Panel

    local title = Text(
        row,
        "Title",
        name,
        UDim2.new(1, -65, 0, 19),
        CONFIG.Text
    )

    title.Position = UDim2.fromOffset(0, 0)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Font = Enum.Font.GothamSemibold
    title.TextSize = 11

    local desc = Text(
        row,
        "Description",
        description,
        UDim2.new(1, -65, 0, 15),
        Color3.fromRGB(165, 165, 185)
    )

    desc.Position = UDim2.fromOffset(0, 18)
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextSize = 9

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(43, 23)
    button.Position = UDim2.new(1, -43, 0.5, -11)
    button.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
    button.Text = "OFF"
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 9
    button.Font = Enum.Font.GothamBold
    button.Parent = row

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = button

    return button
end

local RenderingButton = CreateSwitch(
    "Disable Rendering",
    "Toggle 3D world rendering",
    38
)

local BoostButton = CreateSwitch(
    "Boost FPS+",
    "Reduce effects and shadows",
    79
)

--==================================================
-- DISABLE RENDERING
--==================================================

local function SetRendering(enabled)

    local success = pcall(function()
        RunService:Set3dRenderingEnabled(not enabled)
    end)

    if not success then
        warn("3D rendering control is unavailable.")
        return false
    end

    return true
end

local function UpdateRendering()

    RenderingButton.Text = State.Rendering and "ON" or "OFF"

    RenderingButton.BackgroundColor3 = State.Rendering
        and Color3.fromRGB(125, 90, 190)
        or Color3.fromRGB(60, 60, 75)

end

RenderingButton.MouseButton1Click:Connect(function()

    local newState = not State.Rendering

    if SetRendering(newState) then
        State.Rendering = newState
        UpdateRendering()
    end

end)

--==================================================
-- BOOST FPS+
--==================================================

local Original = {}

local function SaveOriginal(object, property)

    Original[object] = Original[object] or {}

    if Original[object][property] == nil then

        local success, value = pcall(function()
            return object[property]
        end)

        if success then
            Original[object][property] = value
        end

    end

end

local function ChangeProperty(object, property, value)

    SaveOriginal(object, property)

    pcall(function()
        object[property] = value
    end)

end

local function RestoreProperty(object, property)

    if not Original[object] then return end

    local value = Original[object][property]

    if value == nil then return end

    pcall(function()
        object[property] = value
    end)

end

local function OptimizeObject(object)

    if not State.Boost then return end

    if object:IsA("BasePart") then

        ChangeProperty(object, "CastShadow", false)

    elseif object:IsA("ParticleEmitter")
        or object:IsA("Trail")
        or object:IsA("Beam")
        or object:IsA("Light")
        or object:IsA("PostEffect") then

        ChangeProperty(object, "Enabled", false)

    end

end

local function SetBoost(enabled)

    State.Boost = enabled

    if enabled then

        for _, object in ipairs(Workspace:GetDescendants()) do
            OptimizeObject(object)
        end

        for _, object in ipairs(Lighting:GetDescendants()) do
            OptimizeObject(object)
        end

    else

        for object, properties in pairs(Original) do

            for property in pairs(properties) do
                RestoreProperty(object, property)
            end

        end

    end

    BoostButton.Text = enabled and "ON" or "OFF"

    BoostButton.BackgroundColor3 = enabled
        and Color3.fromRGB(125, 90, 190)
        or Color3.fromRGB(60, 60, 75)

end

BoostButton.MouseButton1Click:Connect(function()
    SetBoost(not State.Boost)
end)

-- Handle newly created objects
Workspace.DescendantAdded:Connect(function(object)
    task.defer(function()
        if object.Parent then
            OptimizeObject(object)
        end
    end)
end)

Lighting.DescendantAdded:Connect(function(object)
    task.defer(function()
        if object.Parent then
            OptimizeObject(object)
        end
    end)
end)

--==================================================
-- PANEL OPEN / CLOSE
--==================================================

ToggleButton.MouseButton1Click:Connect(function()

    Panel.Visible = not Panel.Visible

    ToggleButton.Text = Panel.Visible and "−" or "+"

end)

--==================================================
-- FPS COUNTER
--==================================================

local Frames = 0
local Elapsed = 0

RunService.RenderStepped:Connect(function(dt)

    Frames += 1
    Elapsed += dt

    if Elapsed >= CONFIG.UpdateInterval then

        FPSLabel.Text = math.round(Frames / Elapsed) .. " FPS"

        Frames = 0
        Elapsed = 0

    end

end)

--==================================================
-- PING
--==================================================

local function UpdatePing()

    local success, ping = pcall(function()
        return Player:GetNetworkPing() * 1000
    end)

    PingLabel.Text = success
        and math.round(ping) .. " ms"
        or "-- ms"

end

--==================================================
-- WIB
--==================================================

local function UpdateClock()

    local utc = os.date("!*t")

    TimeLabel.Text = string.format(
        "%02d:%02d:%02d WIB",
        (utc.hour + 7) % 24,
        utc.min,
        utc.sec
    )

end

--==================================================
-- UPDATE LOOP
--==================================================

task.spawn(function()

    while GUI.Parent do

        UpdatePing()
        UpdateClock()

        task.wait(CONFIG.UpdateInterval)

    end

end)

print("[Liquid Glass HUD V2] Loaded")
