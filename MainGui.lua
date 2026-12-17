
--==================================================
-- LIQUID GLASS PERFORMANCE HUD
-- StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

-- CONFIG
local CONFIG = {
    Width = 410,
    Height = 52,

    TopOffset = 12,

    UpdateInterval = 0.5,

    GlassColor = Color3.fromRGB(22, 24, 32),
    GlassTransparency = 0.24,

    TextColor = Color3.fromRGB(245, 245, 255),
    AccentColor = Color3.fromRGB(190, 155, 255),

    BorderTransparency = 0.72,
}

-- CLEAN OLD GUI
local PlayerGui = Player:WaitForChild("PlayerGui")

local Old = PlayerGui:FindFirstChild("PerformanceHUD")
if Old then
    Old:Destroy()
end

-- SCREEN GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PerformanceHUD"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 10000
ScreenGui.Parent = PlayerGui

-- MAIN GLASS
local Main = Instance.new("Frame")
Main.Name = "GlassPanel"
Main.Size = UDim2.fromOffset(
    CONFIG.Width,
    CONFIG.Height
)
Main.Position = UDim2.new(
    0.5, 0,
    0, CONFIG.TopOffset
)
Main.AnchorPoint = Vector2.new(0.5, 0)
Main.BackgroundColor3 = CONFIG.GlassColor
Main.BackgroundTransparency = CONFIG.GlassTransparency
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 17)
Corner.Parent = Main

-- GLASS GRADIENT
local Gradient = Instance.new("UIGradient")
Gradient.Rotation = 90
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(
        0,
        Color3.fromRGB(75, 76, 95)
    ),
    ColorSequenceKeypoint.new(
        0.5,
        Color3.fromRGB(27, 29, 39)
    ),
    ColorSequenceKeypoint.new(
        1,
        Color3.fromRGB(12, 14, 22)
    )
})
Gradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.15),
    NumberSequenceKeypoint.new(1, 0.28)
})
Gradient.Parent = Main

-- GLASS BORDER
local Border = Instance.new("UIStroke")
Border.Thickness = 1
Border.Color = Color3.fromRGB(220, 220, 255)
Border.Transparency = CONFIG.BorderTransparency
Border.Parent = Main

-- TOP HIGHLIGHT
local Highlight = Instance.new("Frame")
Highlight.Name = "GlassHighlight"
Highlight.Size = UDim2.new(1, -34, 0, 1)
Highlight.Position = UDim2.new(0, 17, 0, 1)
Highlight.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Highlight.BackgroundTransparency = 0.55
Highlight.BorderSizePixel = 0
Highlight.ZIndex = 2
Highlight.Parent = Main

-- CONTENT
local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -32, 1, 0)
Content.Position = UDim2.new(0, 16, 0, 0)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.FillDirection = Enum.FillDirection.Horizontal
Layout.VerticalAlignment = Enum.VerticalAlignment.Center
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Layout.Padding = UDim.new(0, 13)
Layout.Parent = Content

-- LABEL CREATOR
local function CreateMetric(name, width, color)

    local Label = Instance.new("TextLabel")
    Label.Name = name
    Label.Size = UDim2.new(0, width, 1, 0)
    Label.BackgroundTransparency = 1

    Label.Text = "--"
    Label.TextColor3 = color or CONFIG.TextColor

    Label.TextSize = 14
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Center

    Label.Parent = Content

    return Label
end

-- SEPARATOR
local function CreateSeparator()

    local Line = Instance.new("Frame")
    Line.Size = UDim2.new(0, 1, 0, 23)

    Line.BackgroundColor3 = Color3.fromRGB(190, 190, 210)
    Line.BackgroundTransparency = 0.72
    Line.BorderSizePixel = 0

    Line.Parent = Content

end

-- METRICS
local FPSLabel = CreateMetric(
    "FPS",
    65
)

CreateSeparator()

local PingLabel = CreateMetric(
    "PING",
    75
)

CreateSeparator()

local TimeLabel = CreateMetric(
    "WIB",
    115,
    CONFIG.AccentColor
)

-- FPS REALTIME
local Frames = 0
local Elapsed = 0

RunService.RenderStepped:Connect(function(dt)

    Frames += 1
    Elapsed += dt

    if Elapsed >= CONFIG.UpdateInterval then

        local FPS = math.round(Frames / Elapsed)

        FPSLabel.Text = FPS .. " FPS"

        Frames = 0
        Elapsed = 0

    end

end)

-- PING REALTIME
local function UpdatePing()

    local success, ping = pcall(function()
        return Player:GetNetworkPing() * 1000
    end)

    if success then
        PingLabel.Text = math.round(ping) .. " ms"
    else
        PingLabel.Text = "-- ms"
    end

end

-- WIB CLOCK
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

-- UPDATE LOOP
task.spawn(function()

    while ScreenGui.Parent do

        UpdatePing()
        UpdateClock()

        task.wait(CONFIG.UpdateInterval)

    end

end)

print("[Liquid Glass HUD] Loaded!")
