-- ============================================================
--  Greed Menu v4 + Dead Rails AutoFarm Bonds + Enemy ESP (Mobile Fly Fix)
--  Пароль: pizza
--  Меню: RightCtrl (ПК) / кнопка G (телефон)
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

for _, name in ipairs({"PasswordScreen", "GreedMenu"}) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end
local oldBlur = game:GetService("Lighting"):FindFirstChildOfClass("BlurEffect")
if oldBlur then oldBlur:Destroy() end

local blur = Instance.new("BlurEffect")
blur.Size = 20
blur.Enabled = true
blur.Parent = game:GetService("Lighting")

-- ============ ЭКРАН ПАРОЛЯ ============
local passwordScreen = Instance.new("ScreenGui", playerGui)
passwordScreen.Name = "PasswordScreen"
passwordScreen.ResetOnSpawn = false

local frame = Instance.new("Frame", passwordScreen)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.new(0.5,0,0.5,0)
frame.Size = UDim2.new(0,240,0,120)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BorderSizePixel = 0
frame.BackgroundTransparency = 0.15

local frameCorner = Instance.new("UICorner", frame)
frameCorner.CornerRadius = UDim.new(0, 12)

local textLabel = Instance.new("TextLabel", frame)
textLabel.Size = UDim2.new(1,0,0,36)
textLabel.BackgroundTransparency = 1
textLabel.Text = "Введите ключ:"
textLabel.Font = Enum.Font.SourceSansBold
textLabel.TextSize = 20
textLabel.TextColor3 = Color3.new(1,1,1)

local textBox = Instance.new("TextBox", frame)
textBox.Size = UDim2.new(1, -20, 0, 34)
textBox.Position = UDim2.new(0,10,0,42)
textBox.ClearTextOnFocus = false
textBox.Text = ""
textBox.PlaceholderText = "Пароль"
textBox.Font = Enum.Font.SourceSans
textBox.TextSize = 18
textBox.TextColor3 = Color3.new(1,1,1)
textBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
textBox.BorderSizePixel = 0
local textBoxCorner = Instance.new("UICorner", textBox)
textBoxCorner.CornerRadius = UDim.new(0, 8)

local infoLabel = Instance.new("TextLabel", frame)
infoLabel.Size = UDim2.new(1,0,0,30)
infoLabel.Position = UDim2.new(0,0,1,-30)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = ""
infoLabel.Font = Enum.Font.SourceSansItalic
infoLabel.TextSize = 15
infoLabel.TextColor3 = Color3.fromRGB(220,100,100)

local correctKey = "pizza"
local keyAccepted = _G.__greedKeyAccepted == true

-- ============ МЕНЮ ============
local menuGui
local menuFrame
local floatingBtn
local menuOpen = false

local function openMenu()
    if not menuGui then return end
    menuGui.Enabled = true
    if menuFrame then menuFrame.Visible = true end
    if floatingBtn then floatingBtn.Visible = false end
    menuOpen = true
end

local function closeMenu()
    if not menuGui then return end
    if menuFrame then menuFrame.Visible = false end
    if floatingBtn then floatingBtn.Visible = true end
    menuOpen = false
end

textBox.FocusLost:Connect(function(enterPressed)
    if not enterPressed then return end
    if textBox.Text:lower() == correctKey then
        keyAccepted = true
        _G.__greedKeyAccepted = true
        blur.Enabled = false
        passwordScreen:Destroy()
        openMenu()
    else
        infoLabel.Text = "Неверный ключ!"
        task.wait(1.5)
        infoLabel.Text = ""
        textBox.Text = ""
    end
end)

menuGui = Instance.new("ScreenGui", playerGui)
menuGui.Name = "GreedMenu"
menuGui.ResetOnSpawn = false
menuGui.Enabled = false

menuFrame = Instance.new("Frame", menuGui)
menuFrame.Size = UDim2.new(0, 185, 0, 315)
menuFrame.Position = UDim2.new(0, 15, 0, 50)
menuFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
menuFrame.BorderSizePixel = 0
menuFrame.Active = true
local menuFrameCorner = Instance.new("UICorner", menuFrame)
menuFrameCorner.CornerRadius = UDim.new(0, 12)

local titleLabel = Instance.new("TextLabel", menuFrame)
titleLabel.Size = UDim2.new(1, -30, 0, 28)
titleLabel.Position = UDim2.new(0, 8, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 16
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Text = "Greed Menu v4"

local closeBtn = Instance.new("TextButton", menuFrame)
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 3)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.TextSize = 15
closeBtn.TextColor3 = Color3.new(1,1,1)
local closeCorner = Instance.new("UICorner", closeBtn)
closeCorner.CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(closeMenu)

floatingBtn = Instance.new("TextButton", menuGui)
floatingBtn.Size = UDim2.new(0, 38, 0, 38)
floatingBtn.Position = UDim2.new(0, 8, 0.5, -19)
floatingBtn.BackgroundColor3 = Color3.fromRGB(45,45,45)
floatingBtn.BorderSizePixel = 0
floatingBtn.Text = "G"
floatingBtn.Font = Enum.Font.SourceSansBold
floatingBtn.TextSize = 18
floatingBtn.TextColor3 = Color3.fromRGB(255,255,255)
floatingBtn.Visible = false
floatingBtn.Active = true
local floatCorner = Instance.new("UICorner", floatingBtn)
floatCorner.CornerRadius = UDim.new(0, 19)
floatingBtn.MouseButton1Click:Connect(openMenu)

-- Перетаскивание
do
    local dragging, dragInput, dragStart, startPos
    menuFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = menuFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    menuFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            menuFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local function createButton(text, posY)
    local btn = Instance.new("TextButton", menuFrame)
    btn.Size = UDim2.new(0.92, 0, 0, 27)
    btn.Position = UDim2.new(0.04, 0, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 13
    btn.TextColor3 = Color3.new(1,1,1)
    btn.AutoButtonColor = true
    local c = Instance.new("UICorner", btn)
    c.CornerRadius = UDim.new(0, 6)
    return btn
end

-- ============ СОСТОЯНИЯ ============
local infiniteJumpEnabled = false
local flyEnabled = false
local ghostEnabled = false
local fartSmokeEnabled = false
local noclipEnabled = false
local espEnabled = false

local flySpeed = 60
local flyVel, flyForce, flyGyro
local flyUpHeld, flyDownHeld = false, false
local fartEmitter
local noclipConn
local espObjects = {}

-- Доступ к мобильному/ПК джойстику
local controls = nil
pcall(function()
    local playerModule = require(localPlayer.PlayerScripts:WaitForChild("PlayerModule"))
    controls = playerModule:GetControls()
end)

-- ============ ESP ВРАГОВ (1000 studs) + ИГРОКОВ ============
local ENEMY_KEYWORDS = {
    "zombie", "zombi", "vampire", "werewolf", "wolf", "enemy", "mob",
    "bandit", "skeleton", "monster", "ghoul", "mutant", "undead",
    "зомби", "вампир", "оборотень", "враг", "босс", "скелет"
}

local function isEnemyName(name)
    local l = name:lower()
    for _, k in ipairs(ENEMY_KEYWORDS) do
        if l:find(k, 1, true) then return true end
    end
    return false
end

local function isEnemyModel(model)
    if not model or not model.Parent then return false end
    if model == localPlayer.Character then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if not isEnemyName(model.Name) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return true
end

local function clearESP()
    for _, obj in pairs(espObjects) do
        if obj and obj.Destroy then obj:Destroy() end
    end
    espObjects = {}
end

local function updateESP()
    clearESP()
    if not espEnabled then return end
    local char = localPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local myPos = hrp.Position

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer and p.Character then
            local pHrp = p.Character:FindFirstChild("HumanoidRootPart")
            if pHrp then
                local dist = (pHrp.Position - myPos).Magnitude
                if dist <= 1000 then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = p.Character
                    hl.FillColor = Color3.fromRGB(255, 50, 50)
                    hl.OutlineColor = Color3.new(1,1,1)
                    hl.FillTransparency = 0.55
                    hl.Parent = menuGui
                    table.insert(espObjects, hl)

                    local bill = Instance.new("BillboardGui")
                    bill.Adornee = pHrp
                    bill.Size = UDim2.new(0, 90, 0, 24)
                    bill.StudsOffset = Vector3.new(0, 3, 0)
                    bill.AlwaysOnTop = true
                    bill.Parent = menuGui
                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.new(1,0,1,0)
                    lbl.BackgroundTransparency = 1
                    lbl.Text = p.Name.." ["..math.floor(dist).."]"
                    lbl.TextColor3 = Color3.fromRGB(255,120,120)
                    lbl.TextStrokeTransparency = 0
                    lbl.Font = Enum.Font.SourceSansBold
                    lbl.TextSize = 13
                    lbl.Parent = bill
                    table.insert(espObjects, bill)
                end
            end
        end
    end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and isEnemyModel(obj) then
            local targetHrp = obj:FindFirstChild("HumanoidRootPart")
                or obj:FindFirstChildWhichIsA("BasePart")
            if targetHrp then
                local dist = (targetHrp.Position - myPos).Magnitude
                if dist <= 1000 then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = obj
                    hl.FillColor = Color3.fromRGB(255, 160, 0)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 0)
                    hl.FillTransparency = 0.4
                    hl.Parent = menuGui
                    table.insert(espObjects, hl)

                    local bill = Instance.new("BillboardGui")
                    bill.Adornee = targetHrp
                    bill.Size = UDim2.new(0, 100, 0, 26)
                    bill.StudsOffset = Vector3.new(0, 2.5, 0)
                    bill.AlwaysOnTop = true
                    bill.Parent = menuGui
                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.new(1,0,1,0)
                    lbl.BackgroundTransparency = 1
                    lbl.Text = obj.Name.." ["..math.floor(dist).."]"
                    lbl.TextColor3 = Color3.fromRGB(255, 220, 80)
                    lbl.TextStrokeTransparency = 0
                    lbl.Font = Enum.Font.SourceSansBold
                    lbl.TextSize = 12
                    lbl.Parent = bill
                    table.insert(espObjects, bill)
                end
            end
        end
    end
end

local function toggleESP(state)
    espEnabled = state
    updateESP()
end

task.spawn(function()
    while true do
        task.wait(0.7)
        if espEnabled then updateESP() end
    end
end)

-- ============ NOCLIP ============
local function toggleNoclip(state)
    noclipEnabled = state
    if state then
        if noclipConn then return end
        noclipConn = RunService.Stepped:Connect(function()
            if not noclipEnabled then return end
            local char = localPlayer.Character
            if not char then return end
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
        local char = localPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end
end

-- ============ БЕСКОНЕЧНЫЙ ПРЫЖОК ============
local function toggleInfiniteJump(state)
    infiniteJumpEnabled = state
end

UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled then
        local character = localPlayer.Character
        if character and character:FindFirstChildOfClass("Humanoid") then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid:GetState() ~= Enum.HumanoidStateType.Jumping
                and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end)

-- ============ КНОПКИ ВВЕРХ/ВНИЗ ДЛЯ ПОЛЁТА ============
local flyUpBtn = Instance.new("TextButton", menuGui)
flyUpBtn.Size = UDim2.new(0, 44, 0, 44)
flyUpBtn.Position = UDim2.new(1, -100, 1, -120)
flyUpBtn.BackgroundColor3 = Color3.fromRGB(50, 120, 200)
flyUpBtn.BorderSizePixel = 0
flyUpBtn.Text = "⬆"
flyUpBtn.Font = Enum.Font.SourceSansBold
flyUpBtn.TextSize = 22
flyUpBtn.TextColor3 = Color3.new(1,1,1)
flyUpBtn.Visible = false
local fc1 = Instance.new("UICorner", flyUpBtn); fc1.CornerRadius = UDim.new(0, 22)

local flyDownBtn = Instance.new("TextButton", menuGui)
flyDownBtn.Size = UDim2.new(0, 44, 0, 44)
flyDownBtn.Position = UDim2.new(1, -100, 1, -65)
flyDownBtn.BackgroundColor3 = Color3.fromRGB(50, 120, 200)
flyDownBtn.BorderSizePixel = 0
flyDownBtn.Text = "⬇"
flyDownBtn.Font = Enum.Font.SourceSansBold
flyDownBtn.TextSize = 22
flyDownBtn.TextColor3 = Color3.new(1,1,1)
flyDownBtn.Visible = false
local fc2 = Instance.new("UICorner", flyDownBtn); fc2.CornerRadius = UDim.new(0, 22)

flyUpBtn.MouseButton1Down:Connect(function() flyUpHeld = true end)
flyUpBtn.MouseButton1Up:Connect(function() flyUpHeld = false end)
flyUpBtn.MouseLeave:Connect(function() flyUpHeld = false end)
flyDownBtn.MouseButton1Down:Connect(function() flyDownHeld = true end)
flyDownBtn.MouseButton1Up:Connect(function() flyDownHeld = false end)
flyDownBtn.MouseLeave:Connect(function() flyDownHeld = false end)

-- ============ ПОЛЁТ (ИСПРАВЛЕНО ПОД ДЖОЙСТИК) ============
local function toggleFly(state)
    local character = localPlayer.Character
    if not character then return end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not rootPart or not humanoid then return end

    flyEnabled = state

    if state then
        humanoid.PlatformStand = true
        humanoid.WalkSpeed = 0
        flyUpBtn.Visible = true
        flyDownBtn.Visible = true

        for _, p in ipairs(character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end

        flyForce = Instance.new("BodyForce")
        flyForce.Force = Vector3.new(0, rootPart.AssemblyMass * workspace.Gravity, 0)
        flyForce.Parent = rootPart

        flyVel = Instance.new("BodyVelocity")
        flyVel.Velocity = Vector3.new(0,0,0)
        flyVel.MaxForce = Vector3.new(9e4, 9e4, 9e4)
        flyVel.Parent = rootPart

        flyGyro = Instance.new("BodyGyro")
        flyGyro.P = 9e3
        flyGyro.MaxTorque = Vector3.new(0, 9e4, 0) -- держит только поворот вокруг Y (без кувырков)
        flyGyro.CFrame = rootPart.CFrame
        flyGyro.Parent = rootPart
    else
        flyUpBtn.Visible = false
        flyDownBtn.Visible = false
        if flyForce then flyForce:Destroy(); flyForce = nil end
        if flyVel then flyVel:Destroy(); flyVel = nil end
        if flyGyro then flyGyro:Destroy(); flyGyro = nil end
        humanoid.PlatformStand = false
        humanoid.WalkSpeed = 16
        for _, p in ipairs(character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
    end
end

RunService.Heartbeat:Connect(function()
    if flyEnabled and flyVel then
        local character = localPlayer.Character
        if not character then return end
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not rootPart or not humanoid then return end

        -- 1) Вектор с джойстика (работает на телефоне и ПК)
        local mv = Vector3.new(0,0,0)
        if controls then
            local ok, v = pcall(function() return controls:GetMoveVector() end)
            if ok and v then mv = v end
        end

        local cam = workspace.CurrentCamera
        local worldMove = cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X, 0, mv.Z))
        if worldMove.Magnitude > 0.05 then
            worldMove = worldMove.Unit * flySpeed
        else
            worldMove = Vector3.new(0,0,0)
        end

        -- 2) Вертикаль: кнопки ⬆/⬇ + Space/LeftCtrl на ПК
        local vertical = 0
        if flyUpHeld or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vertical = 1
        elseif flyDownHeld or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            vertical = -1
        end

        flyVel.Velocity = worldMove + Vector3.new(0, vertical * flySpeed, 0)

        -- Держим персонажа ровно (только по горизонтали камеры)
        if flyGyro then
            local pos = rootPart.Position
            local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            if flatLook.Magnitude < 0.01 then
                flatLook = Vector3.new(0, 0, -1)
            end
            flyGyro.CFrame = CFrame.lookAt(pos, pos + flatLook.Unit)
        end
    end
end)

-- ============ ПРИЗРАК ============
local function toggleGhost(state)
    ghostEnabled = state
    local character = localPlayer.Character
    if not character then return end
    for _, part in ipairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
            part.Transparency = state and 0.5 or 0
        elseif part:IsA("Decal") then
            part.Transparency = state and 0.5 or 0
        end
    end
end

-- ============ ДЫМ ИЗ ЗАДА ============
local function toggleFartSmoke(state)
    fartSmokeEnabled = state
    local character = localPlayer.Character
    if not character then return end
    local attachTo = character:FindFirstChild("LowerTorso")
        or character:FindFirstChild("Torso")
        or character:FindFirstChild("HumanoidRootPart")
    if not attachTo then return end

    if state then
        if fartEmitter then fartEmitter:Destroy() end
        local smoke = Instance.new("ParticleEmitter")
        smoke.Name = "FartSmoke"
        smoke.Texture = "rbxassetid://258128463"
        smoke.Rate = 25
        smoke.Lifetime = NumberRange.new(1,1.5)
        smoke.Speed = NumberRange.new(2,4)
        smoke.Rotation = NumberRange.new(-180,180)
        smoke.RotSpeed = NumberRange.new(-180,180)
        smoke.SpreadAngle = Vector2.new(60, 60)
        smoke.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0)})
        smoke.Color = ColorSequence.new(Color3.fromRGB(210, 210, 210))
        smoke.LightEmission = 0.6
        smoke.Parent = attachTo
        fartEmitter = smoke
    else
        if fartEmitter then fartEmitter:Destroy(); fartEmitter = nil end
    end
end

-- ============ АВТОФАРМ ОБЛИГАЦИЙ (1 000 000 studs) ============
local AF = {
    enabled = false,
    radius = 1000000,
    scanInterval = 1.0,
    teleportInterval = 0.12,
    bondNames = {"bond", "obligation", "oblig"},
    maxScanObjects = 400000,
    foundCount = 0,
}

local bondCache = {}
local lastRefresh = 0
local lastAction = 0

local function isBondName(name)
    local l = name:lower()
    for _, n in ipairs(AF.bondNames) do
        if l:find(n, 1, true) then return true end
    end
    return false
end

local function getBondParts(obj)
    local parts = {}
    if obj:IsA("BasePart") then
        table.insert(parts, obj)
    elseif obj:IsA("Model") then
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(parts, d) end
        end
    else
        for _, c in ipairs(obj:GetChildren()) do
            if c:IsA("BasePart") then table.insert(parts, c) end
        end
    end
    return parts
end

local function getPos(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Model") then
        local p = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
        return p and p.Position
    end
    for _, c in ipairs(obj:GetChildren()) do
        if c:IsA("BasePart") then return c.Position end
    end
    return nil
end

local function refreshBonds()
    local newCache = {}
    local scanned = 0
    for _, obj in ipairs(workspace:GetDescendants()) do
        scanned += 1
        if scanned > AF.maxScanObjects then break end
        if obj and obj.Parent and isBondName(obj.Name) then
            table.insert(newCache, obj)
        end
    end
    bondCache = newCache
    AF.foundCount = #newCache
    lastRefresh = tick()
end

local function findNearestBond()
    local char = localPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    if tick() - lastRefresh > AF.scanInterval then refreshBonds() end

    local best, bestDist = nil, AF.radius
    for _, obj in ipairs(bondCache) do
        if obj and obj.Parent then
            local pos = getPos(obj)
            if pos then
                local dist = (pos - hrp.Position).Magnitude
                if dist < bestDist then
                    best, bestDist = obj, dist
                end
            end
        end
    end
    return best
end

local function interactAndTouch(obj, hrp)
    local targets = {obj}
    if obj.Parent then table.insert(targets, obj.Parent) end
    for _, t in ipairs(targets) do
        for _, d in ipairs(t:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                pcall(function()
                    if fireproximityprompt then
                        fireproximityprompt(d)
                    else
                        d:InputHoldBegin()
                        task.wait(0.05)
                        d:InputHoldEnd()
                    end
                end)
            elseif d:IsA("ClickDetector") then
                pcall(function() fireclickdetector(d) end)
            end
        end
    end

    local parts = getBondParts(obj)
    for _, part in ipairs(parts) do
        pcall(function()
            firetouchinterest(hrp, part, 0)
            task.wait(0.02)
            firetouchinterest(hrp, part, 1)
        end)
    end
end

local function autoFarmStep()
    if not AF.enabled then return end
    local now = tick()
    if now - lastAction < AF.teleportInterval then return end
    lastAction = now

    local bond = findNearestBond()
    if not bond then return end

    local char = localPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local pos = getPos(bond)
    if not pos then return end

    pcall(function()
        if workspace.RequestStreamAroundAsync then
            workspace:RequestStreamAroundAsync(pos)
        end
    end)

    hrp.CFrame = CFrame.new(pos)
    task.wait(0.05)
    interactAndTouch(bond, hrp)

    if not bond.Parent then
        for i, b in ipairs(bondCache) do
            if b == bond then table.remove(bondCache, i); break end
        end
    end
end

RunService.Heartbeat:Connect(autoFarmStep)

local function toggleAutoFarm(state)
    AF.enabled = state
    if state then
        refreshBonds()
        print("[AutoFarm] ВКЛ. Найдено целей: " .. #bondCache)
    else
        print("[AutoFarm] ВЫКЛ.")
    end
end

-- ============ АДМИН-КОМАНДЫ ============
local adminTextBox = Instance.new("TextBox", menuFrame)
adminTextBox.Size = UDim2.new(0.92, 0, 0, 22)
adminTextBox.Position = UDim2.new(0.04, 0, 1, -25)
adminTextBox.PlaceholderText = "Админ-команда"
adminTextBox.ClearTextOnFocus = true
adminTextBox.Text = ""
adminTextBox.Visible = false
adminTextBox.BackgroundColor3 = Color3.fromRGB(40,40,40)
adminTextBox.TextColor3 = Color3.new(1,1,1)
adminTextBox.Font = Enum.Font.SourceSansItalic
adminTextBox.TextSize = 12
adminTextBox.BorderSizePixel = 0
local atbCorner = Instance.new("UICorner", adminTextBox)
atbCorner.CornerRadius = UDim.new(0, 4)

local adminActive = false
local function setAdminVisible(state)
    adminActive = state
    adminTextBox.Visible = state
end

-- ============ КНОПКИ ============
local btnY = 30
local btnJump    = createButton("Беск. прыжок", btnY);      btnY += 29
local btnFly     = createButton("Полёт", btnY);             btnY += 29
local btnGhost   = createButton("Призрак", btnY);           btnY += 29
local btnFart    = createButton("Дым из зада", btnY);       btnY += 29
local btnNoclip  = createButton("Noclip", btnY);            btnY += 29
local btnESP     = createButton("ESP врагов (1000)", btnY); btnY += 29
local btnAutoFarm= createButton("Автофарм облигаций", btnY);btnY += 29
local btnAdmin   = createButton("Админ-команды", btnY)

btnJump.MouseButton1Click:Connect(function()
    toggleInfiniteJump(not infiniteJumpEnabled)
    btnJump.Text = "Прыжок: "..(infiniteJumpEnabled and "ВКЛ" or "ВЫКЛ")
end)

btnFly.MouseButton1Click:Connect(function()
    toggleFly(not flyEnabled)
    btnFly.Text = "Полёт: "..(flyEnabled and "ВКЛ" or "ВЫКЛ")
end)

btnGhost.MouseButton1Click:Connect(function()
    toggleGhost(not ghostEnabled)
    btnGhost.Text = "Призрак: "..(ghostEnabled and "ВКЛ" or "ВЫКЛ")
end)

btnFart.MouseButton1Click:Connect(function()
    toggleFartSmoke(not fartSmokeEnabled)
    btnFart.Text = "Дым: "..(fartSmokeEnabled and "ВКЛ" or "ВЫКЛ")
end)

btnNoclip.MouseButton1Click:Connect(function()
    toggleNoclip(not noclipEnabled)
    btnNoclip.Text = "Noclip: "..(noclipEnabled and "ВКЛ" or "ВЫКЛ")
end)

btnESP.MouseButton1Click:Connect(function()
    toggleESP(not espEnabled)
    btnESP.Text = "ESP: "..(espEnabled and "ВКЛ" or "ВЫКЛ")
end)

btnAutoFarm.MouseButton1Click:Connect(function()
    toggleAutoFarm(not AF.enabled)
    if AF.enabled then
        btnAutoFarm.Text = "Фарм: ВКЛ ("..AF.foundCount..")"
    else
        btnAutoFarm.Text = "Автофарм облигаций"
    end
end)

btnAdmin.MouseButton1Click:Connect(function()
    setAdminVisible(not adminActive)
end)

-- ============ ОБРАБОТКА АДМИН-КОМАНД ============
adminTextBox.FocusLost:Connect(function(enterPressed)
    if not enterPressed then return end
    local args = {}
    for word in adminTextBox.Text:gmatch("%S+") do table.insert(args, word) end
    local cmd = args[1] and args[1]:lower() or ""

    if (cmd == "скорость" or cmd == "walkspeed") and args[2] then
        local speed = tonumber(args[2])
        if speed and localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid") then
            localPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = speed
            adminTextBox.Text = "Скорость: "..speed
        else
            adminTextBox.Text = "Ошибка"
        end
    elseif (cmd == "телепорт" or cmd == "teleport") and args[2] then
        local targetName = args[2]
        local targetPlayer = Players:FindFirstChild(targetName)
        if not targetPlayer then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Name:lower():sub(1, #targetName) == targetName:lower() then
                    targetPlayer = p; break
                end
            end
        end
        if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
            localPlayer.Character.HumanoidRootPart.CFrame =
                targetPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0)
            adminTextBox.Text = "ТП к "..targetPlayer.Name
        else
            adminTextBox.Text = "Не найден"
        end
    elseif cmd == "прыжок" or cmd == "infinitejump" then
        toggleInfiniteJump(not infiniteJumpEnabled)
        adminTextBox.Text = "Прыжок: "..(infiniteJumpEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "полёт" or cmd == "полет" or cmd == "fly" then
        toggleFly(not flyEnabled)
        adminTextBox.Text = "Полёт: "..(flyEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "призрак" or cmd == "ghost" then
        toggleGhost(not ghostEnabled)
        adminTextBox.Text = "Призрак: "..(ghostEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "дым" or cmd == "fart" then
        toggleFartSmoke(not fartSmokeEnabled)
        adminTextBox.Text = "Дым: "..(fartSmokeEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "ноклип" or cmd == "noclip" then
        toggleNoclip(not noclipEnabled)
        adminTextBox.Text = "Noclip: "..(noclipEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "есп" or cmd == "esp" then
        toggleESP(not espEnabled)
        adminTextBox.Text = "ESP: "..(espEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "фарм" or cmd == "autofarm" then
        toggleAutoFarm(not AF.enabled)
        adminTextBox.Text = "Фарм: "..(AF.enabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "радиус" and args[2] then
        local r = tonumber(args[2])
        if r and r > 0 then
            AF.radius = r
            adminTextBox.Text = "Радиус: "..r
        else
            adminTextBox.Text = "Ошибка"
        end
    elseif cmd == "скан" or cmd == "scan" then
        refreshBonds()
        adminTextBox.Text = "Найдено: "..#bondCache
        print("[Scan] Найдено облигаций: "..#bondCache)
        for i = 1, math.min(10, #bondCache) do
            print(" -", bondCache[i].Name, bondCache[i].ClassName)
        end
    else
        adminTextBox.Text = "Неизвестно"
    end

    task.delay(2.5, function() adminTextBox.Text = "" end)
end)

-- ============ ВОССТАНОВЛЕНИЕ ПОСЛЕ РЕСПАВНА ============
localPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart", 5)
    task.wait(0.2)
    if ghostEnabled then toggleGhost(true) end
    if noclipEnabled then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
    if fartSmokeEnabled then toggleFartSmoke(true) end
    if flyEnabled then toggleFly(true) end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not keyAccepted then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        if menuOpen then closeMenu() else openMenu() end
    end
end)

if keyAccepted then
    blur.Enabled = false
    passwordScreen:Destroy()
    openMenu()
end

print("[Greed] Загружен v4 (greed4.lua). Пароль: pizza.")
