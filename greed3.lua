-- ============================================================
--  Greed Menu + Dead Rails AutoFarm Bonds (Mobile Fix)
--  Загрузка: loadstring(game:HttpGet("URL"))()
--  Пароль: pizza
--  Клавиша меню: RightCtrl (ПК) / кнопка G (телефон)
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Чистим старые GUI при перезапуске
for _, name in ipairs({"PasswordScreen", "GreedMenu"}) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end
local oldBlur = game:GetService("Lighting"):FindFirstChildOfClass("BlurEffect")
if oldBlur then oldBlur:Destroy() end

local blur = Instance.new("BlurEffect")
blur.Size = 24
blur.Enabled = true
blur.Parent = game:GetService("Lighting")

-- ============ ЭКРАН ПАРОЛЯ ============
local passwordScreen = Instance.new("ScreenGui", playerGui)
passwordScreen.Name = "PasswordScreen"
passwordScreen.ResetOnSpawn = false

local frame = Instance.new("Frame", passwordScreen)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.new(0.5,0,0.5,0)
frame.Size = UDim2.new(0,300,0,150)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BorderSizePixel = 0
frame.BackgroundTransparency = 0.2
frame.ClipsDescendants = true

local frameCorner = Instance.new("UICorner", frame)
frameCorner.CornerRadius = UDim.new(0, 15)

local textLabel = Instance.new("TextLabel", frame)
textLabel.Size = UDim2.new(1,0,0,50)
textLabel.BackgroundTransparency = 1
textLabel.Text = "Введите ключ:"
textLabel.Font = Enum.Font.SourceSansBold
textLabel.TextSize = 24
textLabel.TextColor3 = Color3.new(1,1,1)

local textBox = Instance.new("TextBox", frame)
textBox.Size = UDim2.new(1, -20, 0, 40)
textBox.Position = UDim2.new(0,10,0,60)
textBox.ClearTextOnFocus = false
textBox.Text = ""
textBox.PlaceholderText = "Введите пароль"
textBox.Font = Enum.Font.SourceSans
textBox.TextSize = 20
textBox.TextColor3 = Color3.new(1,1,1)
textBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
textBox.BorderSizePixel = 0

local textBoxCorner = Instance.new("UICorner", textBox)
textBoxCorner.CornerRadius = UDim.new(0, 10)

local infoLabel = Instance.new("TextLabel", frame)
infoLabel.Size = UDim2.new(1,0,0,40)
infoLabel.Position = UDim2.new(0,0,1,-40)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = ""
infoLabel.Font = Enum.Font.SourceSansItalic
infoLabel.TextSize = 18
infoLabel.TextColor3 = Color3.fromRGB(200,100,100)

local correctKey = "pizza"
local keyAccepted = _G.__greedKeyAccepted == true

-- ============ ПЕРЕМЕННЫЕ МЕНЮ (объявлены заранее) ============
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
        infoLabel.Text = "Неверный ключ, попробуйте снова."
        task.wait(2)
        infoLabel.Text = ""
        textBox.Text = ""
    end
end)

-- ============ ГЛАВНОЕ МЕНЮ ============
menuGui = Instance.new("ScreenGui", playerGui)
menuGui.Name = "GreedMenu"
menuGui.ResetOnSpawn = false
menuGui.Enabled = false

menuFrame = Instance.new("Frame", menuGui)
menuFrame.Size = UDim2.new(0, 260, 0, 520)
menuFrame.Position = UDim2.new(0, 20, 0, 60)
menuFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
menuFrame.BorderSizePixel = 0
menuFrame.Active = true

local menuFrameCorner = Instance.new("UICorner", menuFrame)
menuFrameCorner.CornerRadius = UDim.new(0, 15)

-- Заголовок
local titleLabel = Instance.new("TextLabel", menuFrame)
titleLabel.Size = UDim2.new(1, -40, 0, 40)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 22
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Text = "Меню Greed"
titleLabel.TextStrokeTransparency = 0.75

-- Кнопка закрытия ✕
local closeBtn = Instance.new("TextButton", menuFrame)
closeBtn.Size = UDim2.new(0, 34, 0, 34)
closeBtn.Position = UDim2.new(1, -40, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.TextSize = 22
closeBtn.TextColor3 = Color3.new(1,1,1)
local closeCorner = Instance.new("UICorner", closeBtn)
closeCorner.CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(closeMenu)

-- Плавающая кнопка G (когда меню закрыто)
floatingBtn = Instance.new("TextButton", menuGui)
floatingBtn.Size = UDim2.new(0, 50, 0, 50)
floatingBtn.Position = UDim2.new(0, 10, 0.5, -25)
floatingBtn.BackgroundColor3 = Color3.fromRGB(45,45,45)
floatingBtn.BorderSizePixel = 0
floatingBtn.Text = "G"
floatingBtn.Font = Enum.Font.SourceSansBold
floatingBtn.TextSize = 26
floatingBtn.TextColor3 = Color3.fromRGB(255,255,255)
floatingBtn.Visible = false
floatingBtn.Active = true
local floatCorner = Instance.new("UICorner", floatingBtn)
floatCorner.CornerRadius = UDim.new(0, 25)
floatingBtn.MouseButton1Click:Connect(openMenu)

-- Перетаскивание меню (мышь + палец)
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
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 18
    btn.TextColor3 = Color3.new(1,1,1)
    btn.AutoButtonColor = true
    local c = Instance.new("UICorner", btn)
    c.CornerRadius = UDim.new(0, 10)
    return btn
end

-- ============ СОСТОЯНИЯ ============
local infiniteJumpEnabled = false
local flyEnabled = false
local ghostEnabled = false
local fartSmokeEnabled = false
local noclipEnabled = false
local espEnabled = false

local flying = false
local flySpeed = 50
local flyVelocity, flyBodyGyro
local fartEmitter
local noclipConn
local espHighlights = {}

-- ============ ESP ============
local function updateESPForPlayer(player)
    if player == localPlayer then return end
    if espHighlights[player.Name] then
        espHighlights[player.Name]:Destroy()
        espHighlights[player.Name] = nil
    end
    if not espEnabled then return end
    local char = player.Character
    if not char then return end
    local hl = Instance.new("Highlight")
    hl.Name = "ESP_" .. player.Name
    hl.Adornee = char
    hl.FillColor = Color3.fromRGB(255, 50, 50)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.55
    hl.OutlineTransparency = 0
    hl.Parent = playerGui
    espHighlights[player.Name] = hl

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        local bill = Instance.new("BillboardGui")
        bill.Name = "ESPName_" .. player.Name
        bill.Adornee = hrp
        bill.Size = UDim2.new(0, 100, 0, 30)
        bill.StudsOffset = Vector3.new(0, 3, 0)
        bill.AlwaysOnTop = true
        bill.Parent = playerGui
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = player.Name
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.TextStrokeTransparency = 0
        lbl.Font = Enum.Font.SourceSansBold
        lbl.TextSize = 16
        lbl.Parent = bill
        espHighlights[player.Name .. "_Name"] = bill
    end
end

local function toggleESP(state)
    espEnabled = state
    if state then
        for _, p in pairs(Players:GetPlayers()) do
            updateESPForPlayer(p)
        end
    else
        for _, obj in pairs(espHighlights) do obj:Destroy() end
        espHighlights = {}
    end
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(0.3)
        if espEnabled then updateESPForPlayer(p) end
    end)
end)

Players.PlayerRemoving:Connect(function(p)
    for _, key in ipairs({p.Name, p.Name .. "_Name"}) do
        if espHighlights[key] then
            espHighlights[key]:Destroy()
            espHighlights[key] = nil
        end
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
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
        local char = localPlayer.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end
end

-- ============ INFINITE JUMP ============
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

-- ============ FLY ============
local function toggleFly(state)
    local character = localPlayer.Character
    if not character then return end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not rootPart or not humanoid then return end

    flyEnabled = state
    flying = state

    if flying then
        rootPart.Anchored = false
        humanoid.PlatformStand = true

        flyBodyGyro = Instance.new("BodyGyro")
        flyBodyGyro.P = 9e4
        flyBodyGyro.MaxTorque = Vector3.new(9e4, 9e4, 9e4)
        flyBodyGyro.CFrame = rootPart.CFrame
        flyBodyGyro.Parent = rootPart

        flyVelocity = Instance.new("BodyVelocity")
        flyVelocity.Velocity = Vector3.new(0,0,0)
        flyVelocity.MaxForce = Vector3.new(9e4, 9e4, 9e4)
        flyVelocity.Parent = rootPart
    else
        humanoid.PlatformStand = false
        if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
        if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
    end
end

RunService.Heartbeat:Connect(function()
    if flying and flyBodyGyro and flyVelocity then
        local character = localPlayer.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        if not rootPart then return end
        local camCF = workspace.CurrentCamera.CFrame
        local moveDir = Vector3.new(0,0,0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0,1,0) end
        moveDir = moveDir.Unit
        if moveDir ~= moveDir then moveDir = Vector3.new(0,0,0) end
        flyVelocity.Velocity = moveDir * flySpeed
        flyBodyGyro.CFrame = camCF
    end
end)

-- ============ GHOST ============
local function toggleGhost(state)
    ghostEnabled = state
    local character = localPlayer.Character
    if not character then return end
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
            part.Transparency = state and 0.5 or 0
        elseif part:IsA("Decal") then
            part.Transparency = state and 0.5 or 0
        end
    end
end

-- ============ FART SMOKE ============
local function toggleFartSmoke(state)
    fartSmokeEnabled = state
    local character = localPlayer.Character
    if not character then return end
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    if state then
        if fartEmitter then return end
        local smoke = Instance.new("ParticleEmitter")
        smoke.Name = "FartSmoke"
        smoke.Texture = "rbxassetid://258128463"
        smoke.Rate = 20
        smoke.Lifetime = NumberRange.new(1,1.5)
        smoke.Speed = NumberRange.new(1,2)
        smoke.Rotation = NumberRange.new(-180,180)
        smoke.RotSpeed = NumberRange.new(-180,180)
        smoke.SpreadAngle = Vector2.new(45, 45)
        smoke.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
        smoke.Color = ColorSequence.new(Color3.fromRGB(200, 200, 200))
        smoke.LightEmission = 0.7
        smoke.Parent = rootPart
        fartEmitter = smoke
    else
        if fartEmitter then fartEmitter:Destroy(); fartEmitter = nil end
    end
end

-- ============ АВТОФАРМ ОБЛИГАЦИЙ ============
local AF = {
    enabled = false,
    mode = "teleport",
    radius = 7000,
    scanInterval = 0.5,
    teleportInterval = 0.15,
    teleportHeight = 3,
    bondNames = {"bond", "obligation", "oblig"},
    maxScanObjects = 50000,
}

local bondCache = {}
local lastRefresh = 0
local lastAction = 0

local function isBondName(name)
    local lower = name:lower()
    for _, n in ipairs(AF.bondNames) do
        if lower:find(n, 1, true) then return true end
    end
    return false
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
    return best, bestDist
end

local function interactBond(obj)
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            pcall(function() d:InputHoldBegin() end)
            task.wait(0.05)
            pcall(function() d:InputHoldEnd() end)
        elseif d:IsA("ClickDetector") then
            pcall(function() fireclickdetector(d) end)
        end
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

    local offset = Vector3.new(math.random(-1,1), AF.teleportHeight, math.random(-1,1))
    hrp.CFrame = CFrame.new(pos + offset)
    task.wait(0.08)
    interactBond(bond)
end

RunService.Heartbeat:Connect(autoFarmStep)

local function toggleAutoFarm(state)
    AF.enabled = state
    if state then
        refreshBonds()
        print("[AutoFarm] Включён. Целей найдено: " .. #bondCache)
    else
        print("[AutoFarm] Выключен.")
    end
end

-- ============ АДМИН-КОМАНДЫ ============
local adminTextBox = Instance.new("TextBox", menuFrame)
adminTextBox.Size = UDim2.new(0.9, 0, 0, 30)
adminTextBox.Position = UDim2.new(0.05, 0, 1, -35)
adminTextBox.PlaceholderText = "Введите админ-команду"
adminTextBox.ClearTextOnFocus = true
adminTextBox.Text = ""
adminTextBox.Visible = false
adminTextBox.BackgroundColor3 = Color3.fromRGB(40,40,40)
adminTextBox.TextColor3 = Color3.new(1,1,1)
adminTextBox.Font = Enum.Font.SourceSansItalic
adminTextBox.TextSize = 16
adminTextBox.BorderSizePixel = 0

local adminActive = false
local function setAdminVisible(state)
    adminActive = state
    adminTextBox.Visible = state
end

-- ============ КНОПКИ ============
local btnY = 50
local btnJump    = createButton("Бесконечный прыжок", btnY); btnY += 45
local btnFly     = createButton("Полёт", btnY);               btnY += 45
local btnGhost   = createButton("Режим призрака", btnY);      btnY += 45
local btnFart    = createButton("Дым из зада", btnY);         btnY += 45
local btnNoclip  = createButton("Noclip", btnY);              btnY += 45
local btnESP     = createButton("ESP (игроки)", btnY);        btnY += 45
local btnAutoFarm= createButton("Автофарм облигаций", btnY);  btnY += 45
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
    btnAutoFarm.Text = "Автофарм: "..(AF.enabled and "ВКЛ" or "ВЫКЛ")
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
            adminTextBox.Text = "Неверная скорость"
        end
    elseif (cmd == "телепорт" or cmd == "teleport" or cmd == "flyto") and args[2] then
        local targetName = args[2]
        local targetPlayer = Players:FindFirstChild(targetName)
        if not targetPlayer then
            for _, p in pairs(Players:GetPlayers()) do
                if p.Name:lower():sub(1, #targetName) == targetName:lower() then
                    targetPlayer = p; break
                end
            end
        end
        if targetPlayer and targetPlayer.Character
            and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
            localPlayer.Character.HumanoidRootPart.CFrame =
                targetPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0)
            adminTextBox.Text = "Телепорт к "..targetPlayer.Name
        else
            adminTextBox.Text = "Игрок не найден"
        end
    elseif cmd == "прыжок" or cmd == "infinitejump" then
        toggleInfiniteJump(not infiniteJumpEnabled)
        adminTextBox.Text = "Прыжок: "..(infiniteJumpEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "полёт" or cmd == "полет" or cmd == "fly" or cmd == "flytoggle" then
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
        adminTextBox.Text = "Автофарм: "..(AF.enabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "радиус" and args[2] then
        local r = tonumber(args[2])
        if r and r > 0 then
            AF.radius = r
            adminTextBox.Text = "Радиус: "..r
        else
            adminTextBox.Text = "Неверный радиус"
        end
    else
        adminTextBox.Text = "Неизвестная команда"
    end

    task.delay(3, function() adminTextBox.Text = "" end)
end)

-- ============ ВОССТАНОВЛЕНИЕ ПОСЛЕ РЕСПАВНА ============
localPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart", 5)
    task.wait(0.2)
    if ghostEnabled then toggleGhost(true) end
    if noclipEnabled then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
    if fartSmokeEnabled then fartEmitter = nil; toggleFartSmoke(true) end
    if flyEnabled then flyBodyGyro, flyVelocity = nil, nil; toggleFly(true) end
    if espEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= localPlayer then updateESPForPlayer(p) end
        end
    end
end)

-- ============ ПЕРЕКЛЮЧЕНИЕ МЕНЮ (ПК) ============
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

print("[Greed] Загружен. Пароль: pizza. ПК: RightCtrl / Телефон: кнопка G.")
