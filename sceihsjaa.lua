-- [[ RIVALS TRUE SILENT AIM - MAGNET PELURU ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    SilentAim = false,
    ESP = false,
    HideFOV = false,
    FOVSize = 100,
}

-- FOV Circle (Oren, Tengah Layar)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Thickness = 2
FOVCircle.Color = Color3.fromRGB(255, 165, 0)
FOVCircle.Transparency = 1
FOVCircle.Filled = false

-- UI Setup (JN HH Style)
local ScreenGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
ScreenGui.Name = "RivalsMagnetSystem"
ScreenGui.ResetOnSpawn = false

local Launcher = Instance.new("ImageButton", ScreenGui)
Launcher.Size = UDim2.new(0, 40, 0, 40)
Launcher.Position = UDim2.new(0.02, 0, 0.2, 0)
Launcher.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Launcher.BorderColor3 = Color3.fromRGB(255, 165, 0)
Launcher.BorderSizePixel = 2
local LText = Instance.new("TextLabel", Launcher)
LText.Size = UDim2.new(1, 0, 1, 0)
LText.Text = "▣"; LText.TextColor3 = Color3.fromRGB(255, 165, 0); LText.BackgroundTransparency = 1; LText.TextSize = 25

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 240, 0, 340); Main.Position = UDim2.new(0.5, -120, 0.5, -170)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15); Main.Visible = false; Main.Active = true; Main.Draggable = true

local Header = Instance.new("TextLabel", Main)
Header.Size = UDim2.new(1, 0, 0, 35); Header.Text = "MAGNET AIM V5"; Header.BackgroundColor3 = Color3.fromRGB(150, 0, 0); Header.TextColor3 = Color3.fromRGB(255, 255, 255)

local function CreateBtn(txt, y, key)
    local b = Instance.new("TextButton", Main)
    b.Size = UDim2.new(0.9, 0, 0, 40); b.Position = UDim2.new(0.05, 0, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 40); b.TextColor3 = Color3.fromRGB(255, 255, 255)
    local function Update()
        b.Text = txt .. (Config[key] and " (ON)" or " (OFF)")
        b.BackgroundColor3 = Config[key] and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(40, 40, 40)
    end
    b.MouseButton1Click:Connect(function() Config[key] = not Config[key]; Update() end)
    Update()
end

CreateBtn("Silent Aim (Magnet)", 50, "SilentAim")
CreateBtn("Enemy ESP", 100, "ESP")
CreateBtn("Hide FOV", 150, "HideFOV")

local Box = Instance.new("TextBox", Main)
Box.Size = UDim2.new(0.8, 0, 0, 30); Box.Position = UDim2.new(0.1, 0, 0, 225); Box.Text = "100"
Box.BackgroundColor3 = Color3.fromRGB(30, 30, 30); Box.TextColor3 = Color3.fromRGB(255, 255, 255)
Box.FocusLost:Connect(function() Config.FOVSize = math.clamp(tonumber(Box.Text) or 100, 0, 400); Box.Text = tostring(Config.FOVSize) end)

Launcher.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

-- [[ LOGIKA MAGNET PELURU (SILENT AIM) ]] --
local function GetTarget()
    local target = nil
    local dist = Config.FOVSize
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            if p.Team ~= LocalPlayer.Team and p.Character.Humanoid.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if onScreen then
                    local mag = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if mag < dist then
                        target = p.Character.Head
                        dist = mag
                    end
                end
            end
        end
    end
    return target
end

-- Membelokkan arah peluru (Raycast Hooking)
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}

    if Config.SilentAim and method == "FindPartOnRayWithIgnoreList" then
        local t = GetTarget()
        if t then
            -- Ini intinya: Peluru dipaksa lari ke posisi Kepala musuh
            return t, t.Position, t.CFrame.LookVector, t.Material
        end
    end
    return oldNamecall(self, unpack(args))
end)
setreadonly(mt, true)

-- Main Loop (FOV & ESP)
RunService.RenderStepped:Connect(function()
    local show = Config.SilentAim and not Config.HideFOV
    FOVCircle.Visible = show
    if show then
        FOVCircle.Radius = Config.FOVSize
        FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    end
    if Config.ESP then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Team ~= LocalPlayer.Team then
                local h = p.Character:FindFirstChild("H_JN") or Instance.new("Highlight", p.Character)
                h.Name = "H_JN"; h.FillColor = Color3.fromRGB(255, 0, 0); h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            end
        end
    end
end)
