
--==================================================
-- LIQUID GLASS HUD + PERFORMANCE PANEL
-- StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

-- CONFIG
local CONFIG = {
    Width = 410,
    Height = 52,
    TopOffset = 12,
    UpdateInterval = 0.5,

    GlassColor = Color3.fromRGB(22, 24, 32),
    AccentColor = Color3.fromRGB(190, 155, 255),
    TextColor = Color3.fromRGB(245, 245, 255),
}

-- CLEAN OLD GUI
local Old = PlayerGui:FindFirstChild("PerformanceHUD")
if Old then Old:Destroy() end

-- SCREEN GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PerformanceHUD"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 10000
ScreenGui.Parent = PlayerGui

--==================================================
-- GLASS CREATOR
--==================================================

local function CreateGlass(parent, name, size, position)

    local Frame = Instance.new("Frame")
    Frame.Name = name
    Frame.Size = size
    Frame.Position = position
    Frame.BackgroundColor3 = CONFIG.GlassColor
    Frame.BackgroundTransparency = 0.2
    Frame.BorderSizePixel = 0
    Frame.Parent = parent

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 16)
    Corner.Parent = Frame

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(220, 215, 255)
    Stroke.Transparency = 0.72
    Stroke.Thickness = 1
    Stroke.Parent = Frame

    local Gradient = Instance.new("UIGradient")
    Gradient.Rotation = 90
    Gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(75, 76, 95)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 14, 22))
    })
    Gradient.Parent = Frame

    return Frame
end

local function CreateText(parent, name, text, size, color)

    local Label = Instance.new("TextLabel")
    Label.Name = name
    Label.Size = size
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = color or CONFIG.TextColor
    Label.TextSize = 14
    Label.Font = Enum.Font.GothamMedium
    Label.Parent = parent

    return Label
end

--==================================================
-- TOP HUD
--==================================================

local Main = CreateGlass(
    ScreenGui,
    "MainHUD",
    UDim2.fromOffset(CONFIG.Width, CONFIG.Height),
    UDim2.new(0.5, -25, 0, CONFIG.TopOffset)
)

Main.AnchorPoint = Vector2.new(0.5, 0)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -25, 1, 0)
Content.Position = UDim2.fromOffset(12, 0)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.FillDirection = Enum.FillDirection.Horizontal
Layout.VerticalAlignment = Enum.VerticalAlignment.Center
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Layout.Padding = UDim.new(0, 13)
Layout.Parent = Content

local function Metric(name, width, color)

    local Label = CreateText(
        Content,
        name,
        "--",
        UDim2.fromOffset(width, 52),
        color
    )

    Label.TextXAlignment = Enum.TextXAlignment.Center
    return Label
end

local function Separator()

    local Line = Instance.new("Frame")
    Line.Size = UDim2.fromOffset(1, 23)
    Line.BackgroundColor3 = Color3.fromRGB(190, 190, 210)
    Line.BackgroundTransparency = 0.72
    Line.BorderSizePixel = 0
    Line.Parent = Content

end

local FPSLabel = Metric("FPS", 65)
Separator()

local PingLabel = Metric("PING", 75)
Separator()

local TimeLabel = Metric("WIB", 115, CONFIG.AccentColor)

--==================================================
-- PLUS / MINUS SWITCH
--==================================================

local ToggleFrame = CreateGlass(
    ScreenGui,
    "ToggleButton",
    UDim2.fromOffset(42, 42),
    UDim2.new(0.5, 193, 0, 17)
)

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.fromScale(1, 1)
ToggleButton.BackgroundTransparency = 1
ToggleButton.Text = "+"
ToggleButton.TextColor3 = CONFIG.AccentColor
ToggleButton.TextSize = 27
ToggleButton.Font = Enum.Font.GothamMedium
ToggleButton.Parent = ToggleFrame

--==================================================
-- PERFORMANCE PANEL
--==================================================

local Panel = CreateGlass(
    ScreenGui,
    "PerformancePanel",
    UDim2.fromOffset(330, 178),
    UDim2.new(0.5, 0, 0, 75)
)

Panel.AnchorPoint = Vector2.new(0.5, 0)
Panel.Visible = false

local Header = CreateText(
    Panel,
    "Header",
    "PERFORMANCE CONTROL",
    UDim2.new(1, -30, 0, 40)
)

Header.Position = UDim2.fromOffset(17, 5)
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Font = Enum.Font.GothamBold
Header.TextSize = 13

local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(1, -30, 0, 1)
Divider.Position = UDim2.fromOffset(15, 48)
Divider.BackgroundColor3 = Color3.fromRGB(190, 190, 210)
Divider.BackgroundTransparency = 0.75
Divider.BorderSizePixel = 0
Divider.Parent = Panel

--==================================================
-- TOGGLES
--==================================================

local States = {
    DisableRendering = false,
    BoostFPS = false,
}

local function CreateToggle(name, description, y)

    local Row = Instance.new("Frame")
    Row.Name = name
    Row.Size = UDim2.new(1, -28, 0, 51)
    Row.Position = UDim2.fromOffset(14, y)
    Row.BackgroundTransparency = 1
    Row.Parent = Panel

    local Title = CreateText(
        Row,
        "Title",
        name,
        UDim2.new(1, -85, 0, 23)
    )

    Title.Position = UDim2.fromOffset(0, 1)
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Font = Enum.Font.GothamSemibold
    Title.TextSize = 13

    local Desc = CreateText(
        Row,
        "Description",
        description,
        UDim2.new(1, -85, 0, 19),
        Color3.fromRGB(160, 160, 180)
    )

    Desc.Position = UDim2.fromOffset(0, 24)
    Desc.TextXAlignment = Enum.TextXAlignment.Left
    Desc.TextSize = 10

    local Button = Instance.new("TextButton")
    Button.Name = "Switch"
    Button.Size = UDim2.fromOffset(48, 26)
    Button.Position = UDim2.new(1, -52, 0.5, -13)
    Button.BackgroundColor3 = Color3.fromRGB(65, 65, 78)
    Button.Text = "OFF"
    Button.TextColor3 = Color3.new(1, 1, 1)
    Button.TextSize = 10
    Button.Font = Enum.Font.GothamBold
    Button.Parent = Row

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(1, 0)
    Corner.Parent = Button

    local function Update()
        local Enabled = States[name]

        Button.Text = Enabled and "ON" or "OFF"
        Button.BackgroundColor3 = Enabled
            and Color3.fromRGB(125, 90, 190)
            or Color3.fromRGB(65, 65, 78)
    end

    Button.MouseButton1Click:Connect(function()
        States[name] = not States[name]
        Update()
    end)

    Update()

    return Update, Button
end

local UpdateRendering, RenderingButton = CreateToggle(
    "DisableRendering",
    "Hide world visuals locally",
    57
)

local UpdateBoost, BoostButton = CreateToggle(
    "BoostFPS",
    "Reduce visual effects and shadows",
    116
)

--==================================================
-- VISUAL OPTIMIZATION
--==================================================

local Original = {}

local function SetProperty(Object, Property, Enabled, Value)

    local Success, Current = pcall(function()
        return Object[Property]
    end)

    if not Success then return end

    Original[Object] = Original[Object] or {}

    if Original[Object][Property] == nil then
        Original[Object][Property] = Current
    end

    local OriginalValue = Original[Object][Property]

    pcall(function()
        Object[Property] = Enabled and Value or OriginalValue
    end)

end

local function OptimizeObject(Object)

    local Hide = States.DisableRendering
    local Boost = States.BoostFPS

    if Object:IsA("BasePart") then

        SetProperty(
            Object,
            "LocalTransparencyModifier",
            Hide,
            1
        )

        SetProperty(
            Object,
            "CastShadow",
            Boost,
            false
        )

    elseif Object:IsA("Decal") or Object:IsA("Texture") then

        SetProperty(
            Object,
            "Transparency",
            Hide,
            1
        )

    elseif Object:IsA("ParticleEmitter")
        or Object:IsA("Trail")
        or Object:IsA("Beam") then

        SetProperty(
            Object,
            "Enabled",
            Hide or Boost,
            false
        )

    elseif Object:IsA("Light") then

        SetProperty(
            Object,
            "Enabled",
            Hide or Boost,
            false
        )

    elseif Object:IsA("PostEffect") then

        SetProperty(
            Object,
            "Enabled",
            Boost,
            false
        )

    end

end

local function ApplySettings()

    for Object in pairs(Original) do

        if Object.Parent then
            OptimizeObject(Object)
        else
            Original[Object] = nil
        end

    end

    UpdateRendering()
    UpdateBoost()

end

RenderingButton.MouseButton1Click:Connect(ApplySettings)
BoostButton.MouseButton1Click:Connect(ApplySettings)

Workspace.DescendantAdded:Connect(function(Object)
    task.defer(function()
        if Object.Parent then
            OptimizeObject(Object)
        end
    end)
end)

Lighting.DescendantAdded:Connect(function(Object)
    task.defer(function()
        if Object.Parent then
            OptimizeObject(Object)
        end
    end)
end)

--==================================================
-- PANEL OPEN / CLOSE SWITCH
--==================================================

ToggleButton.MouseButton1Click:Connect(function()

    Panel.Visible = not Panel.Visible

    if Panel.Visible then
        ToggleButton.Text = "−"
    else
        ToggleButton.Text = "+"
    end

end)

--==================================================
-- FPS REALTIME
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
-- PING REALTIME
--==================================================

local function UpdatePing()

    local Success, Ping = pcall(function()
        return Player:GetNetworkPing() * 1000
    end)

    PingLabel.Text = Success
        and (math.round(Ping) .. " ms")
        or "-- ms"

end

--==================================================
-- WIB CLOCK
--==================================================

local function UpdateClock()

    local UTC = os.date("!*t")
    local Hour = (UTC.hour + 7) % 24

    TimeLabel.Text = string.format(
        "%02d:%02d:%02d WIB",
        Hour,
        UTC.min,
        UTC.sec
    )

end

--==================================================
-- UPDATE LOOP
--==================================================

task.spawn(function()

    while ScreenGui.Parent do

        UpdatePing()
        UpdateClock()

        task.wait(CONFIG.UpdateInterval)

    end

end)

print("[Liquid Glass HUD] Loaded Successfully!")
