-- =====================================================================
-- ROCKYLAB // OVERPOWERED UTILITY HUB (v1.0)
-- Created by Casper (fall-debug) | #ROCKYLAB
-- Modules: PP7 Vision (ESP), Noclip & Tap-TP, CoralProtect Max, Free-Cam
-- =====================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Bersihkan UI lama jika dieksekusi ulang
local oldGui = CoreGui:FindFirstChild("RockyLabOPHub") or LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("RockyLabOPHub")
if oldGui then oldGui:Destroy() end

-- =====================================================================
-- 1. STATE & KONFIGURASI SISTEM OP
-- =====================================================================
local State = {
    ESP = false,
    Noclip = false,
    TapTP = false,
    AntiFling = false,
    AutoDodge = false,
    AntiVoid = false,
    AntiSit = false,
    FreeCam = false,
    FreeCamSpeed = 60,
    LastSafeCFrame = nil,
    DodgeCooldown = 0
}

-- =====================================================================
-- 2. UI GAYA #ROCKYLAB (MOBILE-FRIENDLY & COMPACT)
-- =====================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RockyLabOPHub"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Tombol Floating Toggle
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleOP"
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(0, 15, 0.45, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
ToggleBtn.Text = "OP"
ToggleBtn.TextColor3 = Color3.fromRGB(235, 45, 45)
ToggleBtn.Font = Enum.Font.GothamBlack
ToggleBtn.TextSize = 16
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)
local ToggleStroke = Instance.new("UIStroke", ToggleBtn)
ToggleStroke.Color = Color3.fromRGB(235, 45, 45)
ToggleStroke.Thickness = 2

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 460, 0, 300)
MainFrame.Position = UDim2.new(0.5, -230, 0.5, -150)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(185, 35, 35)
MainStroke.Thickness = 1.5

-- Top Bar
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 34)
TopBar.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 8)

local StatusLED = Instance.new("Frame")
StatusLED.Size = UDim2.new(0, 10, 0, 10)
StatusLED.Position = UDim2.new(0, 12, 0.5, -5)
StatusLED.BackgroundColor3 = Color3.fromRGB(40, 220, 90)
StatusLED.Parent = TopBar
Instance.new("UICorner", StatusLED).CornerRadius = UDim.new(1, 0)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -80, 1, 0)
TitleLabel.Position = UDim2.new(0, 30, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "ROCKYLAB // GOD-UTILITY OP HUB"
TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
TitleLabel.Font = Enum.Font.Code
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(185, 35, 35)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.Parent = TopBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- Alert Notification Banner
local AlertLabel = Instance.new("TextLabel")
AlertLabel.Size = UDim2.new(0, 280, 0, 28)
AlertLabel.Position = UDim2.new(0.5, -140, 0, 12)
AlertLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
AlertLabel.Text = ""
AlertLabel.TextColor3 = Color3.fromRGB(240, 60, 60)
AlertLabel.Font = Enum.Font.Code
AlertLabel.TextSize = 11
AlertLabel.Visible = false
AlertLabel.Parent = ScreenGui
Instance.new("UICorner", AlertLabel).CornerRadius = UDim.new(0, 6)
local AlertStroke = Instance.new("UIStroke", AlertLabel)
AlertStroke.Color = Color3.fromRGB(200, 40, 40)

local function ShowAlert(msg)
    AlertLabel.Text = " [ROCKYLAB] " .. msg
    AlertLabel.Visible = true
    task.delay(2.5, function()
        if AlertLabel.Text == " [ROCKYLAB] " .. msg then
            AlertLabel.Visible = false
        end
    end)
end

-- Sidebar & Content Container
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 118, 1, -42)
Sidebar.Position = UDim2.new(0, 6, 0, 38)
Sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 6)

local SideLayout = Instance.new("UIListLayout", Sidebar)
SideLayout.Padding = UDim.new(0, 5)
SideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
local SidePad = Instance.new("UIPadding", Sidebar)
SidePad.PaddingTop = UDim.new(0, 6)

local PageContainer = Instance.new("Frame")
PageContainer.Size = UDim2.new(1, -134, 1, -42)
PageContainer.Position = UDim2.new(0, 128, 0, 38)
PageContainer.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
PageContainer.BorderSizePixel = 0
PageContainer.Parent = MainFrame
Instance.new("UICorner", PageContainer).CornerRadius = UDim.new(0, 6)

local Tabs = {}
local TabButtons = {}

local function CreateTab(name)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 106, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
    Btn.Text = name
    Btn.TextColor3 = Color3.fromRGB(185, 185, 195)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 11
    Btn.Parent = Sidebar
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 5)

    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, -10, 1, -10)
    Page.Position = UDim2.new(0, 5, 0, 5)
    Page.BackgroundTransparency = 1
    Page.BorderSizePixel = 0
    Page.ScrollBarThickness = 3
    Page.CanvasSize = UDim2.new(0, 0, 0, 0)
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.Visible = false
    Page.Parent = PageContainer

    local Layout = Instance.new("UIListLayout", Page)
    Layout.Padding = UDim.new(0, 6)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder

    Btn.MouseButton1Click:Connect(function()
        for _, p in pairs(Tabs) do p.Visible = false end
        for _, b in pairs(TabButtons) do
            b.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
            b.TextColor3 = Color3.fromRGB(185, 185, 195)
        end
        Page.Visible = true
        Btn.BackgroundColor3 = Color3.fromRGB(185, 35, 35)
        Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)

    Tabs[name] = Page
    TabButtons[name] = Btn
    return Page
end

local function AddToggle(parent, text, callback)
    local active = false
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    Btn.Text = ""
    Btn.Parent = parent
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 5)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -55, 1, 0)
    Label.Position = UDim2.new(0, 8, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(235, 235, 240)
    Label.Font = Enum.Font.GothamSemibold
    Label.TextSize = 11
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Btn

    local Indicator = Instance.new("TextLabel")
    Indicator.Size = UDim2.new(0, 42, 0, 20)
    Indicator.Position = UDim2.new(1, -48, 0.5, -10)
    Indicator.BackgroundColor3 = Color3.fromRGB(60, 60, 68)
    Indicator.Text = "OFF"
    Indicator.TextColor3 = Color3.fromRGB(255, 255, 255)
    Indicator.Font = Enum.Font.GothamBold
    Indicator.TextSize = 10
    Indicator.Parent = Btn
    Instance.new("UICorner", Indicator).CornerRadius = UDim.new(0, 4)

    Btn.MouseButton1Click:Connect(function()
        active = not active
        Indicator.BackgroundColor3 = active and Color3.fromRGB(35, 175, 85) or Color3.fromRGB(60, 60, 68)
        Indicator.Text = active and "ON" or "OFF"
        callback(active)
    end)
    return Btn
end

local function AddButton(parent, text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 30)
    Btn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
    Btn.Text = "  " .. text
    Btn.TextColor3 = Color3.fromRGB(235, 235, 240)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 11
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.Parent = parent
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 5)
    Btn.MouseButton1Click:Connect(callback)
    return Btn
end

-- =====================================================================
-- 3. PEMBUATAN TAB & SEMUA FITUR OP
-- =====================================================================
local TabVision = CreateTab("PP7 Vision")
local TabMobility = CreateTab("OP Mobility")
local TabShield = CreateTab("CoralShield")
local TabFreeCam = CreateTab("Free-Cam")

TabVision.Visible = true
TabButtons["PP7 Vision"].BackgroundColor3 = Color3.fromRGB(185, 35, 35)
TabButtons["PP7 Vision"].TextColor3 = Color3.fromRGB(255, 255, 255)

-- -------------------- TAB 1: PP7 VISION (ESP WALLHACK) --------------------
local ESPFolder = Instance.new("Folder", ScreenGui)
ESPFolder.Name = "PP7_ESP_Storage"

local function ClearESP()
    ESPFolder:ClearAllChildren()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            local hl = plr.Character:FindFirstChild("RockyESP_HL")
            if hl then hl:Destroy() end
        end
    end
end

local function UpdateESP()
    if not State.ESP then
        ClearESP()
        return
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local head = char:FindFirstChild("Head")
            local hum = char:FindFirstChildOfClass("Humanoid")
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

            if head and hum and hum.Health > 0 then
                -- Highlight Tembus Tembok
                local hl = char:FindFirstChild("RockyESP_HL")
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "RockyESP_HL"
                    hl.FillColor = Color3.fromRGB(220, 40, 40)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.65
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = char
                end

                -- Tag Nama, HP & Jarak
                local tagName = "ESP_" .. plr.Name
                local bbg = ESPFolder:FindFirstChild(tagName)
                if not bbg then
                    bbg = Instance.new("BillboardGui")
                    bbg.Name = tagName
                    bbg.Size = UDim2.new(0, 160, 0, 36)
                    bbg.StudsOffset = Vector3.new(0, 2.5, 0)
                    bbg.AlwaysOnTop = true
                    bbg.Parent = ESPFolder

                    local txt = Instance.new("TextLabel", bbg)
                    txt.Name = "Info"
                    txt.Size = UDim2.new(1, 0, 1, 0)
                    txt.BackgroundTransparency = 1
                    txt.TextColor3 = Color3.fromRGB(255, 255, 255)
                    txt.TextStrokeTransparency = 0.3
                    txt.Font = Enum.Font.Code
                    txt.TextSize = 11
                end
                bbg.Adornee = head
                local dist = myRoot and math.floor((head.Position - myRoot.Position).Magnitude) or 0
                bbg.Info.Text = string.format("%s\n[HP:%d | %dm]", plr.DisplayName, math.floor(hum.Health), dist)
            end
        end
    end
end

AddToggle(TabVision, "ESP Wallhack (Highlight + Nama + Jarak)", function(on)
    State.ESP = on
    if not on then ClearESP() end
    ShowAlert(on and "PP7 Vision ESP AKTIF" or "PP7 Vision ESP NONAKTIF")
end)

AddButton(TabVision, "Refresh ESP Storage", function()
    ClearESP()
    ShowAlert("ESP Storage dibersihkan")
end)

-- -------------------- TAB 2: OP MOBILITY (NOCLIP + TAP TP) --------------------
AddToggle(TabMobility, "Noclip (Tembus Semua Tembok & Pintu)", function(on)
    State.Noclip = on
    ShowAlert(on and "Noclip AKTIF" or "Noclip NONAKTIF")
end)

AddToggle(TabMobility, "Tap / Click Teleport (Tap Layar = Pindah)", function(on)
    State.TapTP = on
    ShowAlert(on and "Tap Teleport AKTIF (Sentuh tujuan)" or "Tap Teleport NONAKTIF")
end)

-- Eksekusi Tap Teleport saat layar disentuh/diklik (bukan saat geser UI)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not State.TapTP then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root and Mouse.Hit then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3.5, 0))
        end
    end
end)

-- -------------------- TAB 3: CORALPROTECT MAX (ABSOLUTE SHIELD) --------------------
AddToggle(TabShield, "Anti-Fling Shield (No Player Collision)", function(on)
    State.AntiFling = on
end)

AddToggle(TabShield, "Auto-Dodge Blink (Hindar Fling Otomatis)", function(on)
    State.AutoDodge = on
    ShowAlert(on and "Auto-Dodge Blink SIAGA" or "Auto-Dodge Blink OFF")
end)

AddToggle(TabShield, "Anti-Void & Safe Position Recovery", function(on)
    State.AntiVoid = on
end)

AddToggle(TabShield, "Anti-Sit (Kebal Kursi / Kendaraan Orang)", function(on)
    State.AntiSit = on
end)

-- -------------------- TAB 4: FREE-CAM (KAMERA TERBANG BEBAS) --------------------
local FreeCamPos = Vector3.zero
local FreeCamRot = Vector2.zero

AddToggle(TabFreeCam, "Aktifkan Free-Cam (Intip Map Bebas)", function(on)
    State.FreeCam = on
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if on and root then
        FreeCamPos = Camera.CFrame.Position
        local rx, ry, _ = Camera.CFrame:ToEulerAnglesYXZ()
        FreeCamRot = Vector2.new(rx, ry)
        root.Anchored = true
        Camera.CameraType = Enum.CameraType.Scriptable
        ShowAlert("Free-Cam AKTIF (Gunakan analog untuk terbang)")
    else
        if root then root.Anchored = false end
        Camera.CameraType = Enum.CameraType.Custom
        ShowAlert("Free-Cam NONAKTIF")
    end
end)

AddButton(TabFreeCam, "Teleport Karakter ke Posisi Free-Cam", function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root and State.FreeCam then
        root.Anchored = false
        root.CFrame = CFrame.new(FreeCamPos)
        State.FreeCam = false
        Camera.CameraType = Enum.CameraType.Custom
        ShowAlert("Karakter dipindahkan ke titik Free-Cam!")
    end
end)

-- Kontrol Rotasi Kamera Free-Cam via Sentuhan / Mouse Drag
UserInputService.InputChanged:Connect(function(input, gameProcessed)
    if not State.FreeCam or gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or input.UserInputType == Enum.UserInputType.Touch then
            FreeCamRot = FreeCamRot - Vector2.new(input.Delta.Y * 0.004, input.Delta.X * 0.004)
            FreeCamRot = Vector2.new(math.clamp(FreeCamRot.X, -1.45, 1.45), FreeCamRot.Y)
        end
    end
end)

-- =====================================================================
-- 4. MAIN RUNTIME LOOPS (STEPPED & RENDERSTEPPED)
-- =====================================================================
RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    -- 1. Noclip
    if State.Noclip and char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end

    -- 2. Anti-Fling
    if State.AntiFling then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function(dt)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    -- Update ESP
    if State.ESP then
        UpdateESP()
    end

    if root and hum then
        -- 3. Anti-Sit
        if State.AntiSit and hum.Sit then
            hum.Sit = false
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end

        -- 4. Auto-Dodge Blink (Deteksi objek/pemain berkecepatan ekstrem mendekat)
        if State.AutoDodge and (tick() - State.DodgeCooldown > 1.2) then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                    if tRoot then
                        local dist = (tRoot.Position - root.Position).Magnitude
                        local speed = tRoot.AssemblyLinearVelocity.Magnitude
                        if dist < 16 and speed > 85 then
                            State.DodgeCooldown = tick()
                            root.CFrame = root.CFrame * CFrame.new(12, 3, 0)
                            ShowAlert("AUTO-DODGE! Menghindari Fling dari " .. plr.Name)
                            break
                        end
                    end
                end
            end
        end

        -- 5. Anti-Void
        if State.AntiVoid then
            if root.Position.Y > (workspace.FallenPartsDestroyHeight + 25) and hum.FloorMaterial ~= Enum.Material.Air then
                State.LastSafeCFrame = root.CFrame
            elseif root.Position.Y <= (workspace.FallenPartsDestroyHeight + 15) and State.LastSafeCFrame then
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = State.LastSafeCFrame * CFrame.new(0, 5, 0)
                ShowAlert("ANTI-VOID! Kembali ke posisi aman")
            end
        end

        -- 6. Free-Cam Movement
        if State.FreeCam then
            local camCF = CFrame.new(FreeCamPos) * CFrame.fromEulerAnglesYXZ(FreeCamRot.X, FreeCamRot.Y, 0)
            local move = hum.MoveDirection
            if move.Magnitude > 0 then
                -- Konversi arah analog ke arah kamera
   
