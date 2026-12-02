-- language: Lua, file: anon_bloxfruits_v2.lua, target: Roblox executor
-- *Bản v2: thêm Auto Quest và Auto Raid dùng remote thật của Blox Fruits.*
-- *Remote có thể đổi theo update — nếu không chạy, dùng tab Debug để tìm remote mới.*

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local StarterGui = game:GetService("StarterGui")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local function noti(t, n, d)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title=t or "ANON BF", Text=n or "", Duration=d or 2})
    end)
end
local function getChar() return LP.Character or LP.CharacterAdded:Wait() end
local function getHum() return getChar():FindFirstChildOfClass("Humanoid") end
local function getHRP() return getChar():FindFirstChild("HumanoidRootPart") end
local function randDelay(a, b)
    a = a or 0.1; b = b or 0.5
    return a + math.random() * (b - a)
end

-- ============================================================
-- TÌM REMOTE (Blox Fruits remote có thể đổi tên mỗi update)
-- ============================================================
local Remotes = {}
local function findRemote(name, parent)
    parent = parent or ReplicatedStorage
    local r = parent:FindFirstChild(name)
    if r then return r end
    -- Tìm sâu hơn nếu không thấy ở root
    for _, child in pairs(parent:GetDescendants()) do
        if child.Name == name and (child:IsA("RemoteEvent") or child:IsA("RemoteFunction")) then
            return child
        end
    end
    return nil
end

local function refreshRemotes()
    -- Blox Fruits dùng CommF_ cho hầu hết lệnh
    Remotes.CommF = findRemote("CommF_")
    Remotes.CommE = findRemote("CommE")
    Remotes.CommA = findRemote("CommA")
    -- Remote riêng cho raid và quest
    Remotes.RaidSystem = findRemote("RaidSystem") or findRemote("Raids")
    Remotes.Quest = findRemote("CommF_") -- Quest thường đi qua CommF_ với arg
    -- In ra console để debug
    print("=== REMOTES ===")
    for name, r in pairs(Remotes) do
        print(name, "=", r and r:GetFullName() or "KHÔNG TÌM THẤY")
    end
    print("=== HẾT ===")
end
refreshRemotes()

-- ============================================================
-- TRẠNG THÁI
-- ============================================================
local S = {
    speed = false, speedVal = 60,
    jump = false, jumpVal = 100,
    fly = false, flySpeed = 80,
    noclip = false, infiniteJump = false,
    antiVoid = false,
    espPlayers = false, espFruits = false, espChests = false, espIslands = false, espNPCs = false,
    espPlayerColor = Color3.fromRGB(255, 80, 80),
    espFruitColor = Color3.fromRGB(255, 200, 60),
    espChestColor = Color3.fromRGB(200, 100, 255),
    espIslandColor = Color3.fromRGB(100, 200, 255),
    espNPColor = Color3.fromRGB(255, 150, 150),
    autoFarm = false, farmRange = 30,
    autoChest = false,
    autoBoss = false,
    -- Auto Quest
    autoQuest = false,
    questMode = "Level", -- Level hoặc Sword/Gun/Blox Fruit
    questDelay = 1.5,
    -- Auto Raid
    autoRaid = false,
    raidType = "Normal",
    raidDelay = 3,
    -- Combat
    aimbot = false, aimbotPart = "Head", aimbotFov = 150, aimbotSmooth = 0.15,
    killAura = false, killAuraRange = 20,
    autoHaki = false, autoObservation = false, autoBuso = false,
    -- Khác
    autoRejoin = false, antiAFK = true,
    antiRagdoll = false, antiSlow = false, autoRespawn = false,
    maxSpeed = 200, maxJump = 300,
    farmDelay = 0.5, actionDelay = 0.3,
}

-- ============================================================
-- GUI (giữ nguyên cấu trúc từ v1)
-- ============================================================
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ANON_BF_v2"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = parentGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 280, 0, 400)
Main.Position = UDim2.new(0, 40, 0, 80)
Main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 30)
TopBar.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
TopBar.Parent = Main
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "ANON BF v2"
Title.TextColor3 = Color3.fromRGB(230, 230, 240)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 22, 0, 22)
MinBtn.Position = UDim2.new(1, -28, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
MinBtn.Text = "–"
MinBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)

local TabBar = Instance.new("ScrollingFrame")
TabBar.Size = UDim2.new(1, 0, 0, 24)
TabBar.Position = UDim2.new(0, 0, 0, 30)
TabBar.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
TabBar.BorderSizePixel = 0
TabBar.ScrollBarThickness = 0
TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
TabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
TabBar.ScrollingDirection = Enum.ScrollingDirection.X
TabBar.ScrollingEnabled = true
TabBar.Active = true
TabBar.Parent = Main
local tabLayout = Instance.new("UIListLayout", TabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 2)

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -12, 1, -60)
Content.Position = UDim2.new(0, 6, 0, 56)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 6
Content.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.ScrollingDirection = Enum.ScrollingDirection.Y
Content.ScrollingEnabled = true
Content.Active = true
Content.Parent = Main
local contentLayout = Instance.new("UIListLayout", Content)
contentLayout.Padding = UDim.new(0, 4)
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Kéo thả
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

local min = false
MinBtn.MouseButton1Click:Connect(function()
    min = not min
    TweenService:Create(Main, TweenInfo.new(0.2), {Size = min and UDim2.new(0, 280, 0, 30) or UDim2.new(0, 280, 0, 400)}):Play()
    Content.Visible = not min
    TabBar.Visible = not min
    MinBtn.Text = min and "+" or "–"
end)

-- HÀM UI
local tabs = {}
local function newTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 60, 0, 18)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 44)
    btn.Text = (icon and icon .. " " or "") .. name
    btn.TextColor3 = Color3.fromRGB(180, 180, 190)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 9
    btn.AutoButtonColor = false
    btn.Parent = TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 1
    frame.Visible = false
    frame.Parent = Content
    local fl = Instance.new("UIListLayout", frame)
    fl.Padding = UDim.new(0, 4)
    fl.SortOrder = Enum.SortOrder.LayoutOrder
    tabs[name] = {btn = btn, frame = frame}
    btn.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.frame.Visible = false
            t.btn.BackgroundColor3 = Color3.fromRGB(35, 35, 44)
        end
        frame.Visible = true
        btn.BackgroundColor3 = Color3.fromRGB(60, 90, 140)
    end)
    return {btn = btn, frame = frame}
end

local function section(parent, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 16)
    l.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    l.Text = "  " .. text
    l.TextColor3 = Color3.fromRGB(120, 200, 255)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 9
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    Instance.new("UICorner", l).CornerRadius = UDim.new(0, 4)
end

local function button(parent, text, cb)
    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(1, 0, 0, 24)
    b.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(210, 210, 220)
    b.Font = Enum.Font.Gotham
    b.TextSize = 10
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
    local pressed = false
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            pressed = true; b.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
        end
    end)
    b.InputEnded:Connect(function(i)
        if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and pressed then
            b.BackgroundColor3 = Color3.fromRGB(28, 28, 36); pressed = false; cb()
        end
    end)
    return b
end

local function toggle(parent, text, def, cb)
    local state = def or false
    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(1, 0, 0, 24)
    b.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    b.Text = ""
    b.Parent = parent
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
    return b
end

local function slider(parent, text, mn, mx, def, cb)
    local h = Instance.new("Frame", parent)
    h.Size = UDim2.new(1, 0, 0, 38)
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
    bar.Position = UDim2.new(0, 8, 0, 26)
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
-- ESP
-- ============================================================
local function addHL(obj, color, name)
    if not obj or not obj.Parent or obj:FindFirstChild(name) then return end
    local hl = Instance.new("Highlight")
    hl.Name = name; hl.Adornee = obj; hl.FillColor = color
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = obj
end
local function delHL(obj, name)
    if obj and obj:FindFirstChild(name) then obj[name]:Destroy() end
end

local playerSet = {}
local function updatePlayers()
    playerSet = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character then playerSet[p.Character] = true end
    end
end

local espConn = nil
local function startEsp()
    if espConn then return end
    espConn = RunService.Heartbeat:Connect(function()
        updatePlayers()
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                if S.espPlayers then addHL(p.Character, S.espPlayerColor, "ANON_ESP_P")
                else delHL(p.Character, "ANON_ESP_P") end
            end
        end
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                local n = obj.Name:lower()
                if S.espFruits and (n:find("fruit") or n:find("devil")) and not n:find("fruitdealer") then
                    addHL(obj, S.espFruitColor, "ANON_ESP_F")
                elseif not S.espFruits then delHL(obj, "ANON_ESP_F") end
                if S.espChests and (n:find("chest") or n:find("crate")) then
                    addHL(obj, S.espChestColor, "ANON_ESP_C")
                elseif not S.espChests then delHL(obj, "ANON_ESP_C") end
                if S.espIslands and (n:find("island") or (obj:IsA("Model") and obj:FindFirstChild("Island"))) then
                    addHL(obj, S.espIslandColor, "ANON_ESP_I")
                elseif not S.espIslands then delHL(obj, "ANON_ESP_I") end
                if S.espNPCs and obj:FindFirstChildOfClass("Humanoid") and not playerSet[obj] then
                    addHL(obj, S.espNPColor, "ANON_ESP_N")
                elseif not S.espNPCs then delHL(obj, "ANON_ESP_N") end
            end
        end
    end)
end
local function stopEsp()
    if espConn then espConn:Disconnect(); espConn = nil end
    for _, obj in pairs(Workspace:GetDescendants()) do
        for _, n in ipairs({"ANON_ESP_P", "ANON_ESP_F", "ANON_ESP_C", "ANON_ESP_I", "ANON_ESP_N"}) do
            delHL(obj, n)
        end
    end
end

-- ============================================================
-- LOGIC CƠ BẢN
-- ============================================================
local loops = {}
local function setLoop(name, fn)
    if loops[name] then loops[name]:Disconnect(); loops[name] = nil end
    if fn then loops[name] = fn() end
end

local function applySpeed()
    if S.speed then
        setLoop("speed", function() return RunService.Heartbeat:Connect(function()
            local hum = getHum()
            if hum then hum.WalkSpeed = math.min(S.speedVal, S.maxSpeed) end
        end) end)
    else
        setLoop("speed", nil)
        local hum = getHum(); if hum then hum.WalkSpeed = 16 end
    end
end
local function applyJump()
    if S.jump then
        setLoop("jump", function() return RunService.Heartbeat:Connect(function()
            local hum = getHum()
            if hum then hum.UseJumpPower = true; hum.JumpPower = math.min(S.jumpVal, S.maxJump) end
        end) end)
    else
        setLoop("jump", nil)
        local hum = getHum(); if hum then hum.JumpPower = 50 end
    end
end
local function applyFly()
    if S.fly then
        local hrp = getHRP(); if not hrp then return end
        local bv = Instance.new("BodyVelocity")
        bv.Name = "ANON_Fly"; bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); bv.Velocity = Vector3.zero; bv.Parent = hrp
        setLoop("fly", function() return RunService.RenderStepped:Connect(function()
            local dir = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
            bv.Velocity = dir.Magnitude > 0 and dir.Unit * S.flySpeed or Vector3.zero
        end) end)
    else
        setLoop("fly", nil)
        local hrp = getHRP()
        if hrp then local old = hrp:FindFirstChild("ANON_Fly"); if old then old:Destroy() end end
    end
end
local function applyNoclip()
    if S.noclip then
        setLoop("noclip", function() return RunService.Stepped:Connect(function()
            local c = LP.Character
            if c then for _, p in pairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end end
        end) end)
    else setLoop("noclip", nil) end
end
local function applyInfJump()
    if S.infiniteJump then
        setLoop("infJump", function() return UIS.JumpRequest:Connect(function()
            local hum = getHum(); if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end) end)
    else setLoop("infJump", nil) end
end
local function applyAntiVoid()
    if S.antiVoid then
        setLoop("antiVoid", function() return RunService.Heartbeat:Connect(function()
            local hrp = getHRP()
            if hrp and hrp.Position.Y < -50 then hrp.CFrame = CFrame.new(0, 50, 0) end
        end) end)
    else setLoop("antiVoid", nil) end
end
local function applyAntiAFK()
    if S.antiAFK then
        local vu = LP:FindFirstChildOfClass("VirtualUser") or Instance.new("VirtualUser", LP)
        setLoop("antiAFK", function() return vu.Idled:Connect(function()
            vu:CaptureController(); vu:ClickButton2(Vector2.new())
        end) end)
    else setLoop("antiAFK", nil) end
end
local function applyAimbot()
    if S.aimbot then
        setLoop("aimbot", function() return RunService.RenderStepped:Connect(function()
            local closest, dist = nil, S.aimbotFov
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local part = p.Character:FindFirstChild(S.aimbotPart) or p.Character:FindFirstChild("HumanoidRootPart")
                    if part then
                        local sp = Camera:WorldToViewportPoint(part.Position)
                        if sp.Z > 0 then
                            local m = UIS:GetMouseLocation()
                            local d = math.sqrt((sp.X - m.X)^2 + (sp.Y - m.Y)^2)
                            if d < dist then closest = part; dist = d end
                        end
                    end
                end
            end
            if closest then
                Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, closest.Position), S.aimbotSmooth)
            end
        end) end)
    else setLoop("aimbot", nil) end
end
local function applyKillAura()
    if S.killAura then
        setLoop("killAura", function() return RunService.Heartbeat:Connect(function()
            local char = LP.Character; local hrp = getHRP()
            if not (char and hrp) then return end
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local root = p.Character:FindFirstChild("HumanoidRootPart")
                    if root and (hrp.Position - root.Position).Magnitude <= S.killAuraRange then
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool then pcall(function() tool:Activate() end) end
                    end
                end
            end
        end) end)
    else setLoop("killAura", nil) end
end
local function applyAutoFarm()
    if S.autoFarm then
        setLoop("autoFarm", function() return task.spawn(function()
            while S.autoFarm do
                local char = LP.Character; local hrp = getHRP()
                if char and hrp then
                    local closest, dist = nil, S.farmRange
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:IsA("Model") and not playerSet[obj] then
                            local hum = obj:FindFirstChildOfClass("Humanoid")
                            local root = obj:FindFirstChild("HumanoidRootPart")
                            if hum and root and hum.Health > 0 then
                                local d = (hrp.Position - root.Position).Magnitude
                                if d < dist then closest = obj; dist = d end
                            end
                        end
                    end
                    if closest then
                        local target = closest:FindFirstChild("HumanoidRootPart")
                        if target then
                            hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(target.Position + Vector3.new(0, 3, 0)), 0.2)
                            local tool = char:FindFirstChildOfClass("Tool")
                            if tool then
                                task.wait(randDelay(S.farmDelay * 0.5, S.farmDelay))
                                pcall(function() tool:Activate() end)
                            end
                        end
                    end
                end
                task.wait(randDelay(S.actionDelay, S.actionDelay * 2))
            end
        end) end)
    else setLoop("autoFarm", nil) end
end
local function applyAutoChest()
    if S.autoChest then
        setLoop("autoChest", function() return task.spawn(function()
            while S.autoChest do
                local hrp = getHRP()
                if hrp then
                    local closest, dist = nil, 500
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:IsA("Model") and obj.Name:lower():find("chest") then
                            local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                            if root then
                                local d = (hrp.Position - root.Position).Magnitude
                                if d < dist then closest = root; dist = d end
                            end
                        end
                    end
                    if closest then hrp.CFrame = CFrame.new(closest.Position + Vector3.new(0, 3, 0)) end
                end
                task.wait(randDelay(3, 5))
            end
        end) end)
    else setLoop("autoChest", nil) end
end
local function applyAutoBoss()
    if S.autoBoss then
        setLoop("autoBoss", function() return task.spawn(function()
            while S.autoBoss do
                local hrp = getHRP()
                if hrp then
                    local boss
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and not playerSet[obj] then
                            if obj.Name:lower():find("boss") then boss = obj:FindFirstChild("HumanoidRootPart"); break end
                        end
                    end
                    if boss then
                        hrp.CFrame = CFrame.new(boss.Position + Vector3.new(0, 3, 0))
                        local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
                        if tool then pcall(function() tool:Activate() end) end
                    end
                end
                task.wait(randDelay(0.5, 1.2))
            end
        end) end)
    else setLoop("autoBoss", nil) end
end
local function applyAntiRagdoll()
    if S.antiRagdoll then
        setLoop("antiRagdoll", function() return RunService.Heartbeat:Connect(function()
            local hum = getHum()
            if hum and hum:GetState() == Enum.HumanoidStateType.Physics then
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        end) end)
    else setLoop("antiRagdoll", nil) end
end
local function applyAntiSlow()
    if S.antiSlow then
        setLoop("antiSlow", function() return RunService.Heartbeat:Connect(function()
            local hum = getHum()
            if hum then for _, c in pairs(hum:GetChildren()) do
                if c:IsA("StatusEffect") or c.Name == "Slow" then c:Destroy() end
            end end
        end) end)
    else setLoop("antiSlow", nil) end
end
local function applyAutoRespawn()
    if S.autoRespawn then
        setLoop("autoRespawn", function() return LP.CharacterAdded:Connect(function()
            task.wait(randDelay(1, 2)); noti("ANON BF", "Đã hồi sinh", 1)
        end) end)
    else setLoop("autoRespawn", nil) end
end
local function applyAutoRejoin()
    if S.autoRejoin then
        setLoop("autoRejoin", function() return LP.OnTeleport:Connect(function(state)
            if state == Enum.TeleportState.Started then
                game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
            end
        end) end)
    else setLoop("autoRejoin", nil) end
end

-- ============================================================
-- AUTO QUEST (dùng CommF_ với args)
-- ============================================================
-- Blox Fruits dùng CommF_ với nhiều arg để làm quest:
-- CommF_:InvokeServer("StartQuest","QuestName","QuestLevel")
-- CommF_:InvokeServer("CommenceQuest","QuestName")
-- Tên quest ví dụ: "Bandit", "SnowBandit", "DesertBandit", "JungleBandit", "Pirate", "Brutes", "SnowFighter", "DesertFighter", "JungleFighter", ...
local questList = {
    {name = "Bandit", level = 1, mob = "Bandit"},
    {name = "Monkey", level = 1, mob = "Monkey"},
    {name = "Bloxxer", level = 1, mob = "Bloxxer"},
    {name = "Trainee", level = 1, mob = "Trainee"},
    {name = "Brutes", level = 1, mob = "Brutes"},
    {name = "Pirate", level = 1, mob = "Pirate"},
    {name = "SnowBandit", level = 2, mob = "Snow Bandit"},
    {name = "SnowFighter", level = 2, mob = "Snow Fighter"},
    {name = "DesertBandit", level = 3, mob = "Desert Bandit"},
    {name = "DesertFighter", level = 3, mob = "Desert Fighter"},
    {name = "JungleBandit", level = 4, mob = "Jungle Bandit"},
    {name = "JungleFighter", level = 4, mob = "Jungle Fighter"},
}
local currentQuest = nil

local function startQuest(q)
    if not Remotes.CommF then
        noti("ANON BF", "Không tìm thấy remote CommF_", 3)
        return false
    end
    local ok, err = pcall(function()
        Remotes.CommF:InvokeServer("StartQuest", q.name, q.level)
    end)
    if ok then
        currentQuest = q
        noti("ANON BF", "Đã nhận quest: " .. q.name, 2)
        return true
    else
        noti("ANON BF", "Lỗi nhận quest: " .. tostring(err), 3)
        return false
    end
end

local function completeQuest(q)
    if not Remotes.CommF then return false end
    local ok, err = pcall(function()
        Remotes.CommF:InvokeServer("CommenceQuest", q.name)
    end)
    if ok then
        noti("ANON BF", "Đã nộp quest: " .. q.name, 2)
        currentQuest = nil
        return true
    else
        noti("ANON BF", "Lỗi nộp quest: " .. tostring(err), 3)
        return false
    end
end

-- Kiểm tra quest đang làm có mob cần đánh
local function findQuestMob(q)
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and not playerSet[obj] then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and obj.Name:lower():find(q.mob:lower()) then
                return obj
            end
        end
    end
    return nil
end

local function applyAutoQuest()
    if S.autoQuest then
        setLoop("autoQuest", function() return task.spawn(function()
            while S.autoQuest do
                local hrp = getHRP()
                if not hrp then task.wait(1); continue end
                -- Nếu chưa có quest, nhận quest phù hợp level
                if not currentQuest then
                    local level = 1
                    pcall(function()
                        local stats = LP:FindFirstChild("Data") or LP:FindFirstChild("leaderstats")
                        if stats and stats:FindFirstChild("Level") then level = stats.Level.Value end
                    end)
                    for _, q in ipairs(questList) do
                        if q.level <= level + 5 then
                            if startQuest(q) then break end
                        end
                    end
                    task.wait(randDelay(1, 2))
                else
                    -- Có quest, đánh mob
                    local mob = findQuestMob(currentQuest)
                    if mob then
                        local root = mob:FindFirstChild("HumanoidRootPart")
                        if root then
                            hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(root.Position + Vector3.new(0, 3, 0)), 0.2)
                            local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
                            if tool then pcall(function() tool:Activate() end) end
                        end
                    else
                        -- Không tìm thấy mob, có thể đã farm đủ, nộp quest
                        completeQuest(currentQuest)
                        task.wait(randDelay(1, 2))
                    end
                end
                task.wait(randDelay(S.questDelay * 0.5, S.questDelay))
            end
        end) end)
    else
        setLoop("autoQuest", nil)
        currentQuest = nil
    end
end

-- ============================================================
-- AUTO RAID (dùng CommF_ / RaidSystem)
-- ============================================================
-- Blox Fruits raid flow:
-- 1. Mua raid: CommF_:InvokeServer("RaidsSystem", "Buy")
-- 2. Vào raid: RaidSystem:FireServer("StartRaid") hoặc CommF_:InvokeServer("RaidsSystem","Start")
-- 3. Trong raid, đánh boss
-- Remote raid có thể khác nhau tùy update — script dùng cách phổ biến
local raidActive = false
local function buyRaid()
    if not Remotes.CommF then return false end
    local ok = pcall(function()
        Remotes.CommF:InvokeServer("RaidsSystem", "Buy")
    end)
    return ok
end

local function startRaid()
    -- Thử remote CommF_ trước
    local ok = false
    if Remotes.CommF then
        ok = pcall(function()
            Remotes.CommF:InvokeServer("RaidsSystem", "Start")
        end)
    end
    -- Nếu không được, thử remote RaidSystem
    if not ok and Remotes.RaidSystem then
        ok = pcall(function()
            Remotes.RaidSystem:FireServer("StartRaid")
        end)
    end
    return ok
end

local function findRaidBoss()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and not playerSet[obj] then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local n = obj.Name:lower()
                if n:find("boss") or n:find("raid") then
                    return obj
                end
            end
        end
    end
    return nil
end

local function applyAutoRaid()
    if S.autoRaid then
        setLoop("autoRaid", function() return task.spawn(function()
            while S.autoRaid do
                local hrp = getHRP()
                if not hrp then task.wait(1); continue end

                -- Bước 1: Nếu chưa vào raid, mua và vào
                if not raidActive then
                    noti("ANON BF", "Đang thử mua raid...", 2)
                    buyRaid()
                    task.wait(randDelay(1, 2))
                    startRaid()
                    task.wait(randDelay(2, 3))
                    raidActive = true
                    noti("ANON BF", "Đã gửi lệnh vào raid", 2)
                else
                    -- Bước 2: Đang trong raid, tìm boss
                    local boss = findRaidBoss()
                    if boss then
                        local root = boss:FindFirstChild("HumanoidRootPart")
                        if root then
                            hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(root.Position + Vector3.new(0, 3, 0)), 0.15)
                            local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
                            if tool then
                                task.wait(randDelay(0.2, 0.5))
                                pcall(function() tool:Activate() end)
                            end
                        end
                    else
                        -- Không thấy boss, có thể raid đã xong hoặc chưa vào
                        task.wait(randDelay(3, 5))
                    end
                end
                task.wait(randDelay(S.raidDelay * 0.5, S.raidDelay))
            end
        end) end)
    else
        setLoop("autoRaid", nil)
        raidActive = false
    end
end

-- ============================================================
-- CÁC TAB
-- ============================================================

-- Tab Di chuyển
local tabMove = newTab("Di Chuyển", "🏃")
local c = tabMove.frame
section(c, "🏃 Di chuyển")
toggle(c, "Chạy nhanh", false, function(v) S.speed = v; applySpeed() end)
slider(c, "Tốc độ", 16, 300, 60, function(v) S.speedVal = v; if S.speed then applySpeed() end end)
toggle(c, "Nhảy cao", false, function(v) S.jump = v; applyJump() end)
slider(c, "Lực nhảy", 50, 400, 100, function(v) S.jumpVal = v; if S.jump then applyJump() end end)
toggle(c, "Nhảy vô hạn", false, function(v) S.infiniteJump = v; applyInfJump() end)
toggle(c, "Bay lượn", false, function(v) S.fly = v; applyFly() end)
slider(c, "Tốc độ bay", 10, 300, 80, function(v) S.flySpeed = v end)
toggle(c, "Xuyên vật thể", false, function(v) S.noclip = v; applyNoclip() end)
toggle(c, "Chống rơi map", false, function(v) S.antiVoid = v; applyAntiVoid() end)
toggle(c, "Chống AFK", true, function(v) S.antiAFK = v; applyAntiAFK() end)

-- Tab ESP
local tabEsp = newTab("ESP", "👁️")
local c = tabEsp.frame
section(c, "👁️ ESP")
toggle(c, "ESP người chơi", false, function(v) S.espPlayers = v; if v then startEsp() else stopEsp() end end)
toggle(c, "ESP trái", false, function(v) S.espFruits = v; if v then startEsp() end end)
toggle(c, "ESP rương", false, function(v) S.espChests = v; if v then startEsp() end end)
toggle(c, "ESP đảo", false, function(v) S.espIslands = v; if v then startEsp() end end)
toggle(c, "ESP NPC / quái", false, function(v) S.espNPCs = v; if v then startEsp() end end)

-- Tab Farm
local tabFarm = newTab("Farm", "🌾")
local c = tabFarm.frame
section(c, "🌾 Farm cơ bản")
toggle(c, "Auto Farm (quái gần)", false, function(v) S.autoFarm = v; applyAutoFarm() end)
slider(c, "Phạm vi farm", 10, 100, 30, function(v) S.farmRange = v end)
toggle(c, "Auto Chest", false, function(v) S.autoChest = v; applyAutoChest() end)
toggle(c, "Auto Boss", false, function(v) S.autoBoss = v; applyAutoBoss() end)
slider(c, "Delay farm (giây)", 0.1, 3, 0.5, function(v) S.farmDelay = v end)
slider(c, "Delay hành động", 0.1, 2, 0.3, function(v) S.actionDelay = v end)

-- Tab Quest & Raid (MỚI)
local tabQR = newTab("Quest/Raid", "📜")
local c = tabQR.frame
section(c, "📜 AUTO QUEST")
toggle(c, "Auto Quest (nhận + làm + nộp)", false, function(v) S.autoQuest = v; applyAutoQuest() end)
slider(c, "Delay quest (giây)", 0.5, 5, 1.5, function(v) S.questDelay = v end)
button(c, "Nhận quest Bandit (test)", function() startQuest({name="Bandit", level=1, mob="Bandit"}) end)
button(c, "Nộp quest hiện tại", function() if currentQuest then completeQuest(currentQuest) else noti("ANON BF", "Chưa có quest", 2) end end)

section(c, "⚔️ AUTO RAID")
toggle(c, "Auto Raid (mua + vào + đánh boss)", false, function(v) S.autoRaid = v; applyAutoRaid() end)
slider(c, "Delay raid (giây)", 1, 10, 3, function(v) S.raidDelay = v end)
button(c, "Mua raid (test)", function() if buyRaid() then noti("ANON BF", "Đã gửi lệnh mua raid", 2) else noti("ANON BF", "Lỗi mua raid", 2) end end)
button(c, "Vào raid (test)", function() if startRaid() then noti("ANON BF", "Đã gửi lệnh vào raid", 2) else noti("ANON BF", "Lỗi vào raid", 2) end end)

-- Tab Combat
local tabCombat = newTab("Chiến Đấu", "⚔️")
local c = tabCombat.frame
section(c, "🎯 Aimbot")
toggle(c, "Aimbot", false, function(v) S.aimbot = v; applyAimbot() end)
slider(c, "FOV", 10, 500, 150, function(v) S.aimbotFov = v end)
slider(c, "Độ mượt", 0.01, 1, 0.15, function(v) S.aimbotSmooth = v end)
section(c, "⚔️ Kill Aura")
toggle(c, "Kill Aura", false, function(v) S.killAura = v; applyKillAura() end)
slider(c, "Phạm vi", 5, 50, 20, function(v) S.killAuraRange = v end)

-- Tab Debug (mới)
local tabDebug = newTab("Debug", "🔧")
local c = tabDebug.frame
section(c, "🔧 Debug Remote")
button(c, "Tìm lại tất cả Remote", function()
    refreshRemotes()
    noti("ANON BF", "Đã tìm lại remote — xem F9", 3)
end)
button(c, "In toàn bộ Remote trong ReplicatedStorage", function()
    print("=== TẤT CẢ REMOTE ===")
    for _, obj in pairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            print(obj.ClassName, "|", obj:GetFullName())
        end
    end
    print("=== HẾT ===")
    noti("ANON BF", "Đã in — xem F9", 3)
end)
button(c, "Liệt kê Tool trong Backpack", function()
    local bp = LP:FindFirstChildOfClass("Backpack")
    print("=== TOOL TRONG BACKPACK ===")
    if bp then for _, t in pairs(bp:GetChildren()) do
        if t:IsA("Tool") then print(" -", t.Name) end
    end end
    print("=== HẾT ===")
    noti("ANON BF", "Đã in — xem F9", 3)
end)
button(c, "In thông tin player (Level, Beli, Fruit)", function()
    print("=== THÔNG TIN PLAYER ===")
    for _, obj in pairs(LP:GetChildren()) do
        print(" -", obj.Name, "(", obj.ClassName, ")")
    end
    print("=== HẾT ===")
    noti("ANON BF", "Đã in — xem F9", 3)
end)

-- Tab An Toàn
local tabSafe = newTab("An Toàn", "🛡️")
local c = tabSafe.frame
section(c, "🛡️ Chống phát hiện")
slider(c, "Max Speed", 16, 300, 200, function(v) S.maxSpeed = v end)
slider(c, "Max Jump", 50, 400, 300, function(v) S.maxJump = v end)
section(c, "🛡️ Anti")
toggle(c, "Anti Ragdoll", false, function(v) S.antiRagdoll = v; applyAntiRagdoll() end)
toggle(c, "Anti Slow", false, function(v) S.antiSlow = v; applyAntiSlow() end)
toggle(c, "Auto Respawn", false, function(v) S.autoRespawn = v; applyAutoRespawn() end)
toggle(c, "Auto Rejoin", false, function(v) S.autoRejoin = v; applyAutoRejoin() end)
section(c, "⚠️ Lưu ý")
local warn = Instance.new("TextLabel", c)
warn.Size = UDim2.new(1, 0, 0, 60)
warn.BackgroundColor3 = Color3.fromRGB(30, 20, 20)
warn.TextColor3 = Color3.fromRGB(255, 180, 180)
warn.Font = Enum.Font.Gotham
warn.TextSize = 9
warn.TextWrapped = true
warn.Text = "Auto Quest và Auto Raid dùng remote CommF_/RaidSystem. Nếu Blox Fruits update đổi tên remote, script sẽ không chạy — dùng tab Debug để tìm remote mới. Dùng acc phụ."
warn.Parent = c
Instance.new("UICorner", warn).CornerRadius = UDim.new(0, 4)

-- Khởi động
tabMove.btn.MouseButton1Click:Fire()
applyAntiAFK()
noti("ANON BF v2", "Đã nạp — có Auto Quest + Auto Raid", 4)
