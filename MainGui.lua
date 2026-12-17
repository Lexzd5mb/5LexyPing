
--==================================================
-- PERFORMANCE HUD | WIB + FPS + PING
-- Location: StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

--================ CONFIGURATION ==================

local CONFIG = {
    LogoID = "rbxassetid://100557003487047", -- GANTI ID LOGO

    BackgroundColor = Color3.fromRGB(15, 15, 20),
    BackgroundTransparency = 0.15,

    TextColor = Color3.fromRGB(235, 235, 245),
    AccentColor = Color3.fromRGB(180, 130, 255),

    UpdateInterval = 0.5,

    Position = UDim2.new(0.5, 0, 0, 10),
    Size = UDim2.new(0, 350, 0, 36),
}

--================ CREATE GUI =====================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PerformanceHUD"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 10000
ScreenGui.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = CONFIG.Size
Main.Position = CONFIG.Position
Main.AnchorPoint = Vector2.new(0.5, 0)
Main.BackgroundColor3 = CONFIG.BackgroundColor
Main.BackgroundTransparency = CONFIG.BackgroundTransparency
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 9)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = CONFIG.AccentColor
Stroke.Transparency = 0.65
Stroke.Thickness = 1
Stroke.Parent = Main

local Padding = Instance.new("UIPadding")
Padding.PaddingLeft = UDim.new(0, 9)
Padding.PaddingRight = UDim.new(0, 9)
Padding.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.FillDirection = Enum.FillDirection.Horizontal
Layout.VerticalAlignment = Enum.VerticalAlignment.Center
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
Layout.Padding = UDim.new(0, 9)
Layout.Parent = Main

--================ LOGO ============================

local Logo = Instance.new("ImageLabel")
Logo.Name = "Logo"
Logo.Size = UDim2.fromOffset(23, 23)
Logo.BackgroundTransparency = 1
Logo.Image = CONFIG.LogoID
Logo.ScaleType = Enum.ScaleType.Fit
Logo.Parent = Main

--================ SEPARATOR =======================

local function CreateSeparator()

    local Separator = Instance.new("Frame")
    Separator.Size = UDim2.new(0, 1, 0, 17)
    Separator.BackgroundColor3 = Color3.fromRGB(100, 100, 115)
    Separator.BackgroundTransparency = 0.4
    Separator.BorderSizePixel = 0
    Separator.Parent = Main

end

--================ LABEL ===========================

local function CreateLabel(name, text, width, color)

    local Label = Instance.new("TextLabel")
    Label.Name = name
    Label.Size = UDim2.new(0, width, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = color or CONFIG.TextColor
    Label.TextSize = 12
    Label.Font = Enum.Font.GothamMedium
    Label.TextXAlignment = Enum.TextXAlignment.Center
    Label.Parent = Main

    return Label

end

--================ HUD ELEMENTS ====================

CreateSeparator()

local TimeLabel = CreateLabel(
    "WIB",
    "00:00:00 WIB",
    100,
    CONFIG.AccentColor
)

CreateSeparator()

local FPSLabel = CreateLabel(
    "FPS",
    "0 FPS",
    55
)

CreateSeparator()

local PingLabel = CreateLabel(
    "PING",
    "0 ms",
    55
)

--================ FPS REALTIME ====================

local Frames = 0
local Elapsed = 0

RunService.RenderStepped:Connect(function(DeltaTime)

    Frames += 1
    Elapsed += DeltaTime

    if Elapsed >= CONFIG.UpdateInterval then

        local CurrentFPS = math.round(Frames / Elapsed)

        FPSLabel.Text = CurrentFPS .. " FPS"

        Frames = 0
        Elapsed = 0

    end

end)

--================ PING REALTIME ===================

local function UpdatePing()

    local Success, Ping = pcall(function()
        return Player:GetNetworkPing() * 1000
    end)

    if Success then
        PingLabel.Text = math.round(Ping) .. " ms"
    else
        PingLabel.Text = "-- ms"
    end

end

--================ WIB CLOCK =======================

local function UpdateWIB()

    local UTC = os.date("!*t")

    local WIBHour = (UTC.hour + 7) % 24

    TimeLabel.Text = string.format(
        "%02d:%02d:%02d WIB",
        WIBHour,
        UTC.min,
        UTC.sec
    )

end

--================ UPDATE LOOP =====================

task.spawn(function()

    while ScreenGui.Parent do

        UpdateWIB()
        UpdatePing()

        task.wait(CONFIG.UpdateInterval)

    end

end)

print("[Performance HUD] Loaded Successfully!")
