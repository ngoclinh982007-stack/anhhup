-- language: Lua, file: anon_mini_hub.lua, target: Roblox executor
-- *Menu ngắn, logo bật/tắt, kéo được.*
-- *Auto click: hiện ô tròn kéo thả, click liên tục vào vị trí ô tròn.*

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local StarterGui = game:GetService("StarterGui")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local function noti(t, n, d)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title=t or "ANON", Text=n or "", Duration=d or 2})
    end)
end
local function getHum() return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") end
local function getHRP() return LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") end

-- ============================================================
-- TRẠNG THÁI
-- ============================================================
local S = {
    speed = false, speedVal = 60,
    noclip = false,
    bhop = false,
    waterWalk = false,
    autoClick = false,
    clickRate = 100, -- nhịp/giây
    clickPos = Vector2.new(0.5, 0.5), -- vị trí tương đối trên màn hình
    clickVisible = false,
}

-- ============================================================
-- LOGO + MENU
-- ============================================================
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ANON_Mini"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = parentGui

-- LOGO (bật/tắt menu)
local Logo = Instance.new("TextButton")
Logo.Size = UDim2.new(0, 44, 0, 44)
Logo.Position = UDim2.new(0, 20, 0, 100)
Logo.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
Logo.Text = "⚡"
Logo.TextColor3 = Color3.fromRGB(255, 200, 60)
Logo.Font = Enum.Font.GothamBold
Logo.TextSize = 22
Logo.AutoButtonColor = false
Logo.Active = true
Logo.Parent = ScreenGui
Instance.new("UICorner", Logo).CornerRadius = UDim.new(1, 0)
local logoStroke = Instance.new("UIStroke", Logo)
logoStroke.Color = Color3.fromRGB(255, 200, 60)
logoStroke.Thickness = 2

-- MENU (ngắn, kéo được)
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 240, 0, 260)
Main.Position = UDim2.new(0, 80, 0, 100)
Main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Visible = false
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)
local mainStroke = Instance.new("UIStroke", Main)
mainStroke.Color = Color3.fromRGB(60, 60, 75)
mainStroke.Thickness = 1

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 28)
TopBar.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
TopBar.Parent = Main
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -12, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "ANON MINI"
Title.TextColor3 = Color3.fromRGB(230, 230, 240)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 11
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -12, 1, -38)
Content.Position = UDim2.new(0, 6, 0, 34)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.ScrollingDirection = Enum.ScrollingDirection.Y
Content.ScrollingEnabled = true
Content.Active = true
Content.Parent = Main
local contentLayout = Instance.new("UIListLayout", Content)
contentLayout.Padding = UDim.new(0, 4)

-- Kéo menu bằng thanh tiêu đề
local drag, dragStart, startPos
TopBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag = true; dragStart = i.Position; startPos = Main.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then drag = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

-- Bật/tắt menu bằng logo
local menuOpen = false
Logo.MouseButton1Click:Connect(function()
    menuOpen = not menuOpen
    Main.Visible = menuOpen
end)

-- ============================================================
-- HÀM UI
-- ============================================================
local function newSection(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 16)
    l.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    l.Text = "  " .. text
    l.TextColor3 = Color3.fromRGB(120, 200, 255)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 9
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = Content
    Instance.new("UICorner", l).CornerRadius = UDim.new(0, 4)
end

local function newToggle(text, def, cb)
    local state = def or false
    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(1, 0, 0, 24)
    b.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    b.Text = ""
    b.Parent = Content
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
    local lbl = Instance.new("TextLabel", b)
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(210, 210, 220)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local ind = Instance.new("Frame", b)
    ind.Size = UDim2.new(0, 26, 0, 12)
    ind.Position = UDim2.new(1, -34, 0.5, -6)
    ind.BackgroundColor3 = state and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(50, 50, 60)
    Instance.new("UICorner", ind).CornerRadius = UDim.new(1, 0)
    local knob = Instance.new("Frame", ind)
    knob.Size = UDim2.new(0, 10, 0, 10)
    knob.Position = UDim2.new(0, state and 15 or 1, 0, 1)
    knob.BackgroundColor3 = Color3.fromRGB(230, 230, 240)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local pressed = false
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then pressed = true end
    end)
    b.InputEnded:Connect(function(i)
        if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and pressed then
            pressed = false; state = not state
            TweenService:Create(ind, TweenInfo.new(0.15), {BackgroundColor3 = state and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(50, 50, 60)}):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(0, state and 15 or 1, 0, 1)}):Play()
            if cb then cb(state) end
        end
    end)
end

local function newSlider(text, mn, mx, def, cb)
    local h = Instance.new("Frame", Content)
    h.Size = UDim2.new(1, 0, 0, 36)
    h.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    Instance.new("UICorner", h).CornerRadius = UDim.new(0, 4)
    local lbl = Instance.new("TextLabel", h)
    lbl.Size = UDim2.new(1, -12, 0, 16)
    lbl.Position = UDim2.new(0, 8, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(def)
    lbl.TextColor3 = Color3.fromRGB(210, 210, 220)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local bar = Instance.new("Frame", h)
    bar.Size = UDim2.new(1, -16, 0, 6)
    bar.Position = UDim2.new(0, 8, 0, 24)
    bar.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((def - mn) / (mx - mn), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(120, 200, 255)
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local dragging = false
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local pct = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.new(pct, 0, 1, 0)
            local val = mn + (mx - mn) * pct
            lbl.Text = text .. ": " .. string.format("%.0f", val)
            if cb then cb(val) end
        end
    end)
end

-- ============================================================
-- LOGIC: CHẠY NHANH
-- ============================================================
local speedConn
local function applySpeed(on)
    if speedConn then speedConn:Disconnect(); speedConn = nil end
    if on then
        speedConn = RunService.Heartbeat:Connect(function()
            local hum = getHum()
            if hum then hum.WalkSpeed = S.speedVal end
        end)
    else
        local hum = getHum()
        if hum then hum.WalkSpeed = 16 end
    end
end

-- ============================================================
-- LOGIC: NOCLIP
-- ============================================================
local noclipConn
local function applyNoclip(on)
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    if on then
        noclipConn = RunService.Stepped:Connect(function()
            local char = LP.Character
            if char then
                for _, p in pairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
    end
end

-- ============================================================
-- LOGIC: NHẢY LIÊN TỤC
-- ============================================================
local bhopConn
local function applyBhop(on)
    if bhopConn then bhopConn:Disconnect(); bhopConn = nil end
    if on then
        bhopConn = RunService.Heartbeat:Connect(function()
            local hum = getHum()
            if hum and hum.FloorMaterial ~= Enum.Material.Air then
                hum.Jump = true
            end
        end)
    end
end

-- ============================================================
-- LOGIC: ĐI TRÊN NƯỚC
-- ============================================================
local waterConn
local function applyWaterWalk(on)
    if waterConn then waterConn:Disconnect(); waterConn = nil end
    if on then
        waterConn = RunService.Heartbeat:Connect(function()
            local char = LP.Character
            if char then
                for _, p in pairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then
                        p.CustomPhysicalProperties = PhysicalProperties.new(0.001, 0.3, 0.5, 1, 1)
                    end
                end
            end
        end)
    end
end

-- ============================================================
-- LOGIC: AUTO CLICK VỚI Ô TRÒN KÉO THẢ
-- ============================================================
local circleGui = Instance.new("ScreenGui")
circleGui.Name = "ANON_ClickCircle"
circleGui.ResetOnSpawn = false
circleGui.IgnoreGuiInset = true
circleGui.Enabled = false
circleGui.Parent = parentGui

local Circle = Instance.new("Frame")
Circle.Size = UDim2.new(0, 60, 0, 60)
Circle.Position = UDim2.new(0.5, -30, 0.5, -30)
Circle.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
Circle.BackgroundTransparency = 0.3
Circle.BorderSizePixel = 0
Circle.Active = true
Circle.Parent = circleGui
Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)
local circleStroke = Instance.new("UIStroke", Circle)
circleStroke.Color = Color3.fromRGB(255, 255, 255)
circleStroke.Thickness = 2

local circleLabel = Instance.new("TextLabel")
circleLabel.Size = UDim2.new(1, 0, 1, 0)
circleLabel.BackgroundTransparency = 1
circleLabel.Text = "🎯"
circleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
circleLabel.Font = Enum.Font.GothamBold
circleLabel.TextSize = 20
circleLabel.Parent = Circle

-- Kéo ô tròn
local circleDrag, circleStart, circlePos
Circle.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        circleDrag = true; circleStart = i.Position; circlePos = Circle.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then circleDrag = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if circleDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - circleStart
        Circle.Position = UDim2.new(circlePos.X.Scale, circlePos.X.Offset + d.X, circlePos.Y.Scale, circlePos.Y.Offset + d.Y)
        -- Cập nhật vị trí click theo tâm ô tròn
        local viewport = Camera.ViewportSize
        local absPos = Circle.AbsolutePosition
        local absSize = Circle.AbsoluteSize
        S.clickPos = Vector2.new(
            (absPos.X + absSize.X / 2) / viewport.X,
            (absPos.Y + absSize.Y / 2) / viewport.Y
        )
    end
end)

-- Vòng lặp click (dùng task.spawn, interval theo nhịp)
local clickTask = nil
local function applyAutoClick(on)
    if clickTask then
        pcall(function() task.cancel(clickTask) end)
        clickTask = nil
    end
    circleGui.Enabled = on
    if on then
        clickTask = task.spawn(function()
            while S.autoClick do
                if S.clickRate >= 1000 then
                    -- Nhịp rất cao: dùng for loop trong 1 frame
                    for _ = 1, math.min(S.clickRate / 60, 50000) do
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton1(Vector2.new(S.clickPos.X * Camera.ViewportSize.X, S.clickPos.Y * Camera.ViewportSize.Y))
                    end
                    RunService.RenderStepped:Wait()
                else
                    -- Nhịp thấp: delay chuẩn
                    local interval = 1 / S.clickRate
                    local start = tick()
                    while tick() - start < interval do
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton1(Vector2.new(S.clickPos.X * Camera.ViewportSize.X, S.clickPos.Y * Camera.ViewportSize.Y))
                        task.wait(0.001)
                    end
                end
            end
        end)
    end
end

-- ============================================================
-- UI: CÁC CHỨC NĂNG
-- ============================================================
newSection("🏃 Di chuyển")
newToggle("Chạy nhanh", false, function(v) S.speed = v; applySpeed(v) end)
newSlider("Tốc độ", 16, 300, 60, function(v) S.speedVal = v; if S.speed then applySpeed(true) end end)
newToggle("Xuyên vật thể", false, function(v) S.noclip = v; applyNoclip(v) end)
newToggle("Nhảy liên tục", false, function(v) S.bhop = v; applyBhop(v) end)
newToggle("Đi trên nước", false, function(v) S.waterWalk = v; applyWaterWalk(v) end)

newSection("🖱️ Auto Click")
newToggle("Bật Auto Click", false, function(v)
    S.autoClick = v
    applyAutoClick(v)
    if v then
        noti("ANON", "Kéo ô tròn 🎯 tới vị trí muốn click", 3)
    end
end)
newSlider("Nhịp (click/giây)", 1, 9999999, 100, function(v) S.clickRate = v end)

-- Nút reset ô tròn về giữa
local resetBtn = Instance.new("TextLabel")
resetBtn.Size = UDim2.new(1, 0, 0, 22)
resetBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
resetBtn.Text = "↺ Reset vị trí ô tròn"
resetBtn.TextColor3 = Color3.fromRGB(210, 210, 220)
resetBtn.Font = Enum.Font.Gotham
resetBtn.TextSize = 10
resetBtn.Parent = Content
Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 4)
resetBtn.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        Circle.Position = UDim2.new(0.5, -30, 0.5, -30)
        S.clickPos = Vector2.new(0.5, 0.5)
    end
end)

-- ============================================================
-- KHỞI ĐỘNG
-- ============================================================
noti("ANON Mini", "Bấm logo ⚡ để bật/tắt menu", 4)
