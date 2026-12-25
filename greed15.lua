-- ============================================================
--  Greed Menu v15 (Dead Rails)
--  Вкладка ⚙: FPS/Ping окно + Антикик
--  Бессмертие | Ускорение 12-200 | Копия предмета | Дюп (радиус 2 колонки)
--  Поезд 75/100/125/250 | Безопасный полёт 16 | ESP | Автофарм Bond
--  Пароль: pizza | Меню: RightCtrl / G
-- ============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

for _, name in ipairs({"PasswordScreen", "GreedMenu"}) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end
local oldBlur = game:GetService("Lighting"):FindFirstChildOfClass("BlurEffect")
if oldBlur then oldBlur:Destroy() end

local blur = Instance.new("BlurEffect")
blur.Size = 20; blur.Enabled = true; blur.Parent = game:GetService("Lighting")

-- ===== ПАРОЛЬ =====
local passwordScreen = Instance.new("ScreenGui", playerGui)
passwordScreen.Name = "PasswordScreen"; passwordScreen.ResetOnSpawn = false

local frame = Instance.new("Frame", passwordScreen)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.new(0.5,0,0.5,0)
frame.Size = UDim2.new(0,240,0,120)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BorderSizePixel = 0; frame.BackgroundTransparency = 0.15
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local textLabel = Instance.new("TextLabel", frame)
textLabel.Size = UDim2.new(1,0,0,36); textLabel.BackgroundTransparency = 1
textLabel.Text = "Введите ключ:"; textLabel.Font = Enum.Font.SourceSansBold
textLabel.TextSize = 20; textLabel.TextColor3 = Color3.new(1,1,1)

local textBox = Instance.new("TextBox", frame)
textBox.Size = UDim2.new(1, -20, 0, 34); textBox.Position = UDim2.new(0,10,0,42)
textBox.ClearTextOnFocus = false; textBox.Text = ""; textBox.PlaceholderText = "Пароль"
textBox.Font = Enum.Font.SourceSans; textBox.TextSize = 18
textBox.TextColor3 = Color3.new(1,1,1); textBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
textBox.BorderSizePixel = 0; Instance.new("UICorner", textBox).CornerRadius = UDim.new(0, 8)

local infoLabel = Instance.new("TextLabel", frame)
infoLabel.Size = UDim2.new(1,0,0,30); infoLabel.Position = UDim2.new(0,0,1,-30)
infoLabel.BackgroundTransparency = 1; infoLabel.Text = ""
infoLabel.Font = Enum.Font.SourceSansItalic; infoLabel.TextSize = 15
infoLabel.TextColor3 = Color3.fromRGB(220,100,100)

local correctKey = "pizza"
local keyAccepted = _G.__greedKeyAccepted == true

local menuGui, menuFrame, floatingBtn, espPopup, settingsPopup, dupPopup, infoBox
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
    if espPopup then espPopup.Visible = false end
    if settingsPopup then settingsPopup.Visible = false end
    if dupPopup then dupPopup.Visible = false end
    if floatingBtn then floatingBtn.Visible = true end
    menuOpen = false
end

textBox.FocusLost:Connect(function(enterPressed)
    if not enterPressed then return end
    if textBox.Text:lower() == correctKey then
        keyAccepted = true; _G.__greedKeyAccepted = true
        blur.Enabled = false; passwordScreen:Destroy(); openMenu()
    else
        infoLabel.Text = "Неверный ключ!"
        task.wait(1.5); infoLabel.Text = ""; textBox.Text = ""
    end
end)

-- ===== МЕНЮ =====
menuGui = Instance.new("ScreenGui", playerGui)
menuGui.Name = "GreedMenu"; menuGui.ResetOnSpawn = false; menuGui.Enabled = false

menuFrame = Instance.new("Frame", menuGui)
menuFrame.Size = UDim2.new(0, 215, 0, 372)
menuFrame.Position = UDim2.new(0, 10, 0, 35)
menuFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
menuFrame.BorderSizePixel = 0; menuFrame.Active = true
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 11)

local titleLabel = Instance.new("TextLabel", menuFrame)
titleLabel.Size = UDim2.new(1, -60, 0, 22); titleLabel.Position = UDim2.new(0, 8, 0, 0)
titleLabel.BackgroundTransparency = 1; titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 14; titleLabel.TextColor3 = Color3.fromRGB(255,255,255)
titleLabel.Text = "Greed Menu v15"

-- Шестерёнка (2-я вкладка)
local gearBtn = Instance.new("TextButton", menuFrame)
gearBtn.Size = UDim2.new(0, 20, 0, 20); gearBtn.Position = UDim2.new(1, -48, 0, 2)
gearBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60); gearBtn.BorderSizePixel = 0
gearBtn.Text = "⚙"; gearBtn.Font = Enum.Font.SourceSansBold; gearBtn.TextSize = 15
gearBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", gearBtn).CornerRadius = UDim.new(0, 5)

-- Крестик закрытия
local closeBtn = Instance.new("TextButton", menuFrame)
closeBtn.Size = UDim2.new(0, 20, 0, 20); closeBtn.Position = UDim2.new(1, -24, 0, 2)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50); closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"; closeBtn.Font = Enum.Font.SourceSansBold; closeBtn.TextSize = 13
closeBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
closeBtn.MouseButton1Click:Connect(closeMenu)

floatingBtn = Instance.new("TextButton", menuGui)
floatingBtn.Size = UDim2.new(0, 34, 0, 34); floatingBtn.Position = UDim2.new(0, 8, 0.5, -17)
floatingBtn.BackgroundColor3 = Color3.fromRGB(45,45,45); floatingBtn.BorderSizePixel = 0
floatingBtn.Text = "G"; floatingBtn.Font = Enum.Font.SourceSansBold
floatingBtn.TextSize = 16; floatingBtn.TextColor3 = Color3.new(1,1,1)
floatingBtn.Visible = false; floatingBtn.Active = true
Instance.new("UICorner", floatingBtn).CornerRadius = UDim.new(0, 17)
floatingBtn.MouseButton1Click:Connect(openMenu)

-- Функция перетаскивания для любых фреймов
local function makeDraggable(fr)
    local dragging, dragInput, dragStart, startPos
    fr.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = fr.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    fr.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            fr.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

makeDraggable(menuFrame)

local function createButton(parent, text, posY, height, width, posX)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(0, width or 198, 0, height or 21)
    btn.Position = UDim2.new(0, posX or 8, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(70,70,70); btn.BorderSizePixel = 0
    btn.Text = text; btn.Font = Enum.Font.SourceSans; btn.TextSize = 11
    btn.TextColor3 = Color3.new(1,1,1); btn.AutoButtonColor = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    return btn
end

-- ===== СОСТОЯНИЯ =====
local infiniteJumpEnabled, flyEnabled, ghostEnabled, fartSmokeEnabled, noclipEnabled = false,false,false,false,false
local immortalityEnabled = false
local copyEnabled = false
local espEnemies, espBonds, espGold, espSilver = false, false, false, false
local fpsPingEnabled = false
local antiKickEnabled = false

local ESP_RANGE = 5000
local flySpeed = 16
local flyVertSpeed = 8
local flyVel, flyForce, flyGyro
local flyUpHeld, flyDownHeld = false, false
local fartEmitter, noclipConn
local espObjects = {}
local ghostSaved = {}
local copyCount = 0
local maxCopies = 50

local trainTargetSpeed = 0 -- 0, 75, 100, 125, 250
local TRAIN_SPEEDS = {75, 100, 125, 250}
local trainPart, trainSeat, trainVel

local controls = nil
pcall(function()
    local pm = require(localPlayer.PlayerScripts:WaitForChild("PlayerModule"))
    controls = pm:GetControls()
end)

-- ===== АНТИКИК =====
local antiKickInstalled = false
local function installAntiKick()
    if antiKickInstalled then return end
    antiKickInstalled = true
    pcall(function()
        if hookmetamethod and getnamecallmethod then
            local old
            old = hookmetamethod(game, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if antiKickEnabled and (method == "Kick" or method == "kick") then
                    return
                end
                return old(self, ...)
            end)
        end
    end)
end

-- ===== FPS / PING =====
local fps = 0
local frameCount = 0
local lastFpsTime = tick()
RunService.RenderStepped:Connect(function()
    frameCount += 1
    local now = tick()
    if now - lastFpsTime >= 1 then
        fps = frameCount
        frameCount = 0
        lastFpsTime = now
    end
end)

local function getPing()
    local ok, val = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(val) == "number" then
        return math.floor(val)
    end
    return 0
end

-- ===== КЛЮЧЕВЫЕ СЛОВА =====
local ENEMY_KEYWORDS = {
    "zombie","zombi","vampire","werewolf","wolf","bomber","bomb","runner","fast",
    "slow","armored","knight","skeleton","monster","ghoul","mutant","undead","enemy",
    "bandit","boss","brute","walker","crawler",
    "зомби","вампир","оборотень","враг","босс","скелет","бомбер"
}
local BOND_WORDS = {"bond", "облигац"}
local GOLD_WORDS = {"gold", "золот"}
local SILVER_WORDS = {"silver", "сереб", "серый слиток"}

local function hasAny(text, list)
    if type(text) ~= "string" then return false end
    local l = text:lower()
    for _, n in ipairs(list) do
        if l:find(n, 1, true) then return true end
    end
    return false
end

local function isEnemyName(n) return hasAny(n, ENEMY_KEYWORDS) end

local function isEnemyModel(m)
    if not m or not m.Parent or m == localPlayer.Character then return false end
    if Players:GetPlayerFromCharacter(m) then return false end
    if not isEnemyName(m.Name) then return false end
    local h = m:FindFirstChildOfClass("Humanoid")
    return not (h and h.Health <= 0)
end

local function classifyText(text)
    if not text or text == "" then return nil end
    local l = text:lower()
    if hasAny(l, GOLD_WORDS) then return "gold" end
    if hasAny(l, BOND_WORDS) then return "bond" end
    if hasAny(l, SILVER_WORDS) then return "silver" end
    return nil
end

local function classifyObjectFast(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("ProximityPrompt") then
        local t = classifyText(obj.ObjectText) or classifyText(obj.ActionText)
        if t then return t end
    elseif obj:IsA("TextLabel") then
        local t = classifyText(obj.Text)
        if t then return t end
    end
    local t = classifyText(obj.Name)
    if not t and obj.Parent then t = classifyText(obj.Parent.Name) end
    if t then return t end
    for _, v in pairs(obj:GetAttributes()) do
        if type(v) == "string" then
            t = classifyText(v)
            if t then return t end
        end
    end
    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
    if prompt then
        t = classifyText(prompt.ObjectText) or classifyText(prompt.ActionText)
        if t then return t end
    end
    local lbl = obj:FindFirstChildOfClass("TextLabel")
    if lbl then
        t = classifyText(lbl.Text)
        if t then return t end
    end
    return nil
end

local function resolveTarget(obj)
    if obj:IsA("ProximityPrompt") or obj:IsA("TextLabel") then
        local model = obj:FindFirstAncestorOfClass("Model")
        if model then return model end
        local part = obj:FindFirstAncestorWhichIsA("BasePart")
        if part then return part end
        return obj.Parent
    end
    return obj
end

local function getTargetPart(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    end
    return obj:FindFirstChildWhichIsA("BasePart", true)
end

local function getPartsList(obj)
    local t = {}
    if obj:IsA("BasePart") then
        t[1] = obj
    elseif obj:IsA("Model") then
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(t, d) end
        end
    elseif obj:IsA("ProximityPrompt") or obj:IsA("TextLabel") then
        local part = obj:FindFirstAncestorWhichIsA("BasePart")
        if part then t[1] = part end
    end
    return t
end

local function isTooBig(obj)
    local p = getTargetPart(obj)
    if p then
        local s = p.Size
        if s.X > 25 or s.Y > 25 or s.Z > 25 then return true end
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
    return nil
end

-- ===== ESP =====
local function anyESPActive()
    return espEnemies or espBonds or espGold or espSilver
end

local function clearESP()
    for _, o in pairs(espObjects) do if o and o.Destroy then o:Destroy() end end
    espObjects = {}
end

local function addHighlight(adornee, fill, outline, labelText, labelColor)
    local hl = Instance.new("Highlight", menuGui)
    hl.Adornee = adornee
    hl.FillColor = fill
    hl.OutlineColor = outline
    hl.FillTransparency = 0.45
    hl.OutlineTransparency = 0
    table.insert(espObjects, hl)

    if labelText then
        local part = getTargetPart(adornee)
        if part then
            local b = Instance.new("BillboardGui", menuGui)
            b.Adornee = part
            b.Size = UDim2.new(0, 90, 0, 22)
            b.StudsOffset = Vector3.new(0, 2.3, 0)
            b.AlwaysOnTop = true
            local l = Instance.new("TextLabel", b)
            l.Size = UDim2.new(1,0,1,0)
            l.BackgroundTransparency = 1
            l.Text = labelText
            l.TextColor3 = labelColor or Color3.new(1,1,1)
            l.TextStrokeTransparency = 0
            l.Font = Enum.Font.SourceSansBold
            l.TextSize = 12
            table.insert(espObjects, b)
        end
    end
end

local function updateESP()
    clearESP()
    if not anyESPActive() then return end
    local char = localPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local myPos = hrp.Position

    if espEnemies then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and isEnemyModel(obj) then
                local th = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                if th and (th.Position - myPos).Magnitude <= ESP_RANGE then
                    local d = (th.Position - myPos).Magnitude
                    addHighlight(obj, Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 255, 255),
                        obj.Name.." ["..math.floor(d).."]", Color3.fromRGB(255, 80, 80))
                end
            end
        end
    end

    if espBonds or espGold or espSilver then
        local seen = {}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("ProximityPrompt") or obj:IsA("TextLabel")) and obj.Parent then
                local kind = classifyObjectFast(obj)
                if kind then
                    local target = resolveTarget(obj)
                    if target and not seen[target] and not isTooBig(target) then
                        seen[target] = true
                        local p = getTargetPart(target)
                        local dist = p and (p.Position - myPos).Magnitude or 0
                        if kind == "bond" and espBonds and dist <= ESP_RANGE then
                            addHighlight(target, Color3.fromRGB(0, 0, 0), Color3.fromRGB(255, 255, 255), "BOND ["..math.floor(dist).."]", Color3.fromRGB(255, 255, 255))
                        elseif kind == "gold" and espGold and dist <= ESP_RANGE then
                            addHighlight(target, Color3.fromRGB(255, 215, 0), Color3.fromRGB(255, 255, 180), "ЗОЛОТО ["..math.floor(dist).."]", Color3.fromRGB(255, 230, 80))
                        elseif kind == "silver" and espSilver and dist <= ESP_RANGE then
                            addHighlight(target, Color3.fromRGB(160, 160, 160), Color3.fromRGB(235, 235, 235), "СЕРЕБРО ["..math.floor(dist).."]", Color3.fromRGB(220, 220, 220))
                        end
                    end
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(1.0)
        if anyESPActive() then updateESP() end
    end
end)

-- ===== NOCLIP =====
local function toggleNoclip(s)
    noclipEnabled = s
    if s then
        if noclipConn then return end
        noclipConn = RunService.Stepped:Connect(function()
            if not noclipEnabled then return end
            local c = localPlayer.Character
            if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
        local c = localPlayer.Character
        if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end
end

-- ===== БЕСК. ПРЫЖОК =====
local function toggleInfiniteJump(s) infiniteJumpEnabled = s end
UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled then
        local c = localPlayer.Character
        if c and c:FindFirstChildOfClass("Humanoid") then
            local h = c:FindFirstChildOfClass("Humanoid")
            if h:GetState() ~= Enum.HumanoidStateType.Jumping and h:GetState() ~= Enum.HumanoidStateType.Freefall then
                h:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end)

-- ===== КНОПКИ ⬆/⬇ =====
local flyUpBtn = Instance.new("TextButton", menuGui)
flyUpBtn.Size = UDim2.new(0,40,0,40); flyUpBtn.Position = UDim2.new(1,-90,1,-110)
flyUpBtn.BackgroundColor3 = Color3.fromRGB(50,120,200); flyUpBtn.BorderSizePixel = 0
flyUpBtn.Text = "⬆"; flyUpBtn.Font = Enum.Font.SourceSansBold; flyUpBtn.TextSize = 20; flyUpBtn.TextColor3 = Color3.new(1,1,1)
flyUpBtn.Visible = false; Instance.new("UICorner", flyUpBtn).CornerRadius = UDim.new(0,20)

local flyDownBtn = Instance.new("TextButton", menuGui)
flyDownBtn.Size = UDim2.new(0,40,0,40); flyDownBtn.Position = UDim2.new(1,-90,1,-60)
flyDownBtn.BackgroundColor3 = Color3.fromRGB(50,120,200); flyDownBtn.BorderSizePixel = 0
flyDownBtn.Text = "⬇"; flyDownBtn.Font = Enum.Font.SourceSansBold; flyDownBtn.TextSize = 20; flyDownBtn.TextColor3 = Color3.new(1,1,1)
flyDownBtn.Visible = false; Instance.new("UICorner", flyDownBtn).CornerRadius = UDim.new(0,20)

flyUpBtn.MouseButton1Down:Connect(function() flyUpHeld = true end)
flyUpBtn.MouseButton1Up:Connect(function() flyUpHeld = false end)
flyUpBtn.MouseLeave:Connect(function() flyUpHeld = false end)
flyDownBtn.MouseButton1Down:Connect(function() flyDownHeld = true end)
flyDownBtn.MouseButton1Up:Connect(function() flyDownHeld = false end)
flyDownBtn.MouseLeave:Connect(function() flyDownHeld = false end)

-- ===== ПОЛЁТ (БЕЗОПАСНЫЙ) =====
local function toggleFly(s)
    local c = localPlayer.Character
    if not c then return end
    local rp = c:FindFirstChild("HumanoidRootPart")
    local h = c:FindFirstChildOfClass("Humanoid")
    if not rp or not h then return end
    flyEnabled = s
    if s then
        flyUpBtn.Visible = true; flyDownBtn.Visible = true
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
        flyForce = Instance.new("BodyForce", rp)
        flyForce.Force = Vector3.new(0, rp.AssemblyMass * workspace.Gravity, 0)
        flyVel = Instance.new("BodyVelocity", rp)
        flyVel.Velocity = Vector3.new(0,0,0); flyVel.MaxForce = Vector3.new(4e4, 4e4, 4e4)
        flyGyro = Instance.new("BodyGyro", rp)
        flyGyro.P = 2e3; flyGyro.MaxTorque = Vector3.new(0, 4e4, 0); flyGyro.CFrame = rp.CFrame
    else
        flyUpBtn.Visible = false; flyDownBtn.Visible = false
        if flyForce then flyForce:Destroy(); flyForce = nil end
        if flyVel then flyVel:Destroy(); flyVel = nil end
        if flyGyro then flyGyro:Destroy(); flyGyro = nil end
        h.WalkSpeed = 16
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
    end
end

RunService.Heartbeat:Connect(function()
    if flyEnabled and flyVel then
        local c = localPlayer.Character
        if not c then return end
        local rp = c:FindFirstChild("HumanoidRootPart")
        local h = c:FindFirstChildOfClass("Humanoid")
        if not rp or not h then return end
        local mv = Vector3.new(0,0,0)
        if controls then
            local ok, v = pcall(function() return controls:GetMoveVector() end)
            if ok and v then mv = v end
        end
        local cam = workspace.CurrentCamera
        local wm = cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X, 0, mv.Z))
        if wm.Magnitude > 0.05 then wm = wm.Unit * flySpeed else wm = Vector3.new(0,0,0) end
        local vert = 0
        if flyUpHeld or UserInputService:IsKeyDown(Enum.KeyCode.Space) then vert = 1
        elseif flyDownHeld or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vert = -1 end
        flyVel.Velocity = wm + Vector3.new(0, vert * flyVertSpeed, 0)
        if flyGyro then
            local pos = rp.Position
            local fl = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            if fl.Magnitude < 0.01 then fl = Vector3.new(0,0,-1) end
            flyGyro.CFrame = CFrame.lookAt(pos, pos + fl.Unit)
        end
    end
end)

-- ===== ПРИЗРАК+ =====
local function toggleGhost(s)
    ghostEnabled = s
    local c = localPlayer.Character
    if not c then return end
    if s then
        ghostSaved = {}
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                ghostSaved[p] = { transp = p.Transparency, collide = p.CanCollide }
                p.Transparency = 1
                p.CanCollide = false
            elseif p:IsA("Decal") then
                ghostSaved[p] = { transp = p.Transparency }
                p.Transparency = 1
            end
        end
    else
        for p, data in pairs(ghostSaved) do
            if p and p.Parent then
                if data.transp ~= nil then p.Transparency = data.transp end
                if data.collide ~= nil then p.CanCollide = data.collide end
            end
        end
        ghostSaved = {}
    end
end

-- ===== ДЫМ =====
local function toggleFartSmoke(s)
    fartSmokeEnabled = s
    local c = localPlayer.Character
    if not c then return end
    local a = c:FindFirstChild("LowerTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart")
    if not a then return end
    if s then
        if fartEmitter then fartEmitter:Destroy() end
        local sm = Instance.new("ParticleEmitter")
        sm.Name = "FartSmoke"; sm.Texture = "rbxassetid://258128463"; sm.Rate = 25
        sm.Lifetime = NumberRange.new(1,1.5); sm.Speed = NumberRange.new(2,4)
        sm.Rotation = NumberRange.new(-180,180); sm.RotSpeed = NumberRange.new(-180,180)
        sm.SpreadAngle = Vector2.new(60,60)
        sm.Size = NumberSequence.new({NumberSequenceKeypoint.new(0,1.2), NumberSequenceKeypoint.new(1,0)})
        sm.Color = ColorSequence.new(Color3.fromRGB(210,210,210)); sm.LightEmission = 0.6
        sm.Parent = a; fartEmitter = sm
    else
        if fartEmitter then fartEmitter:Destroy(); fartEmitter = nil end
    end
end

-- ===== БЕССМЕРТИЕ =====
RunService.Heartbeat:Connect(function()
    if immortalityEnabled then
        local c = localPlayer.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then
            if h.Health < h.MaxHealth then
                h.Health = h.MaxHealth
            end
            if h:GetState() == Enum.HumanoidStateType.Dead then
                h:ChangeState(Enum.HumanoidStateType.Running)
            end
            h.BreakJointsOnDeath = false
        end
    end
end)

local function toggleImmortality(s)
    immortalityEnabled = s
    if s then
        local c = localPlayer.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then h.BreakJointsOnDeath = false; h.Health = h.MaxHealth end
    end
end

-- ===== КОПИЯ ПРЕДМЕТА =====
task.spawn(function()
    while true do
        task.wait(1)
        if copyEnabled then
            local c = localPlayer.Character
            if c and copyCount < maxCopies then
                local tool = c:FindFirstChildOfClass("Tool")
                if not tool then
                    local bp = localPlayer:FindFirstChildOfClass("Backpack")
                    if bp then tool = bp:FindFirstChildOfClass("Tool") end
                end
                if tool then
                    local ok, cl = pcall(function() return tool:Clone() end)
                    if ok and cl then
                        cl.Parent = workspace
                        local hrp = c:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local offset = CFrame.new(math.random(-2,2), 2, math.random(-2,2))
                            if cl:IsA("Tool") then
                                local handle = cl:FindFirstChild("Handle")
                                if handle and handle:IsA("BasePart") then
                                    handle.CFrame = hrp.CFrame * offset
                                    handle.Anchored = false
                                end
                            elseif cl:IsA("BasePart") then
                                cl.CFrame = hrp.CFrame * offset
                                cl.Anchored = false
                            end
                        end
                        copyCount += 1
                    end
                end
            end
        end
    end
end)

-- ===== ПОЕЗД (75/100/125/250) =====
local function findTrain()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("VehicleSeat") then
            local model = d:FindFirstAncestorOfClass("Model") or d.Parent
            local part = d
            if model and model.PrimaryPart then part = model.PrimaryPart end
            return part, d
        end
    end
    local names = {"train","loco","locomotive","engine","wagon","cart","поезд"}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") then
            local l = d.Name:lower()
            for _, n in ipairs(names) do
                if l:find(n,1,true) then
                    local p = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")
                    if p and p.AssemblyMass > 200 then return p, nil end
                end
            end
        end
    end
    return nil, nil
end

local function applyTrainBoost()
    if trainTargetSpeed <= 0 then
        if trainVel then trainVel:Destroy(); trainVel = nil end
        return
    end
    if not trainPart or not trainPart.Parent then
        trainPart, trainSeat = findTrain()
    end
    if not trainPart or not trainPart.Parent then return end
    if trainSeat and trainSeat:IsA("VehicleSeat") then
        pcall(function() trainSeat.MaxSpeed = trainTargetSpeed end)
    end
    local vel = trainPart.AssemblyLinearVelocity
    local speed = vel.Magnitude
    local dir = speed > 1 and vel.Unit or trainPart.CFrame.LookVector
    if not trainVel or not trainVel.Parent then
        trainVel = Instance.new("BodyVelocity")
        trainVel.MaxForce = Vector3.new(5e5, 0, 5e5)
        trainVel.P = 5e4
        trainVel.Parent = trainPart
    end
    trainVel.Velocity = Vector3.new(dir.X, 0, dir.Z).Unit * trainTargetSpeed
end

RunService.Heartbeat:Connect(function()
    if trainTargetSpeed > 0 then pcall(applyTrainBoost) end
end)

local function setTrainTargetSpeed(sp)
    trainTargetSpeed = sp
    if sp <= 0 then
        if trainVel then trainVel:Destroy(); trainVel = nil end
    else
        trainPart, trainSeat = nil, nil
        trainPart, trainSeat = findTrain()
    end
end

-- ===== УЛУЧШЕННЫЙ ПОДБОР =====
local PICKUP_DIRECTIONS = {
    Vector3.new(4, 0, 0),
    Vector3.new(-4, 0, 0),
    Vector3.new(0, 0, 4),
    Vector3.new(0, 0, -4),
}

local function firePrompts(obj, hrp)
    local targets = {obj}
    local cur = obj.Parent
    for i = 1, 2 do
        if cur then table.insert(targets, cur); cur = cur.Parent end
    end
    for _, t in ipairs(targets) do
        for _, d in ipairs(t:GetChildren()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                pcall(function()
                    if fireproximityprompt then fireproximityprompt(d)
                    else d:InputHoldBegin(); task.wait(0.02); d:InputHoldEnd() end
                end)
            elseif d:IsA("ClickDetector") then
                pcall(function() fireclickdetector(d) end)
            end
        end
    end
end

local function tryPickupObject(obj, hrp)
    if not obj or not obj.Parent then return end
    local pos = getPos(obj)
    if not pos then return end

    pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
    pcall(function() hrp.AssemblyAngularVelocity = Vector3.zero end)

    local parts = getPartsList(obj)

    for _, dir in ipairs(PICKUP_DIRECTIONS) do
        if not obj.Parent then return end
        pcall(function() hrp.CFrame = CFrame.new(pos + dir) end)
        task.wait(0.04)
        pcall(function() hrp.CFrame = CFrame.new(pos) end)
        task.wait(0.04)

        for _, part in ipairs(parts) do
            pcall(function()
                if firetouchinterest then
                    firetouchinterest(hrp, part, 0)
                    task.wait(0.01)
                    firetouchinterest(hrp, part, 1)
                end
            end)
        end
        firePrompts(obj, hrp)
        task.wait(0.02)
    end
end

-- ===== АВТОФАРМ BOND =====
local AF = {
    enabled = false,
    radius = 1000000,
    scanInterval = 1.0,
    bondCount = 0,
}
local bondCache = {}
local lastBondRefresh = 0
local visitedPositions = {}

local function markVisited(pos)
    table.insert(visitedPositions, {pos = pos, time = tick()})
    local now = tick()
    for i = #visitedPositions, 1, -1 do
        if now - visitedPositions[i].time > 60 then table.remove(visitedPositions, i) end
    end
end
local function isVisited(pos)
    for _, v in ipairs(visitedPositions) do
        if (v.pos - pos).Magnitude < 5 then return true end
    end
    return false
end

local function refreshBonds()
    bondCache = {}
    AF.bondCount = 0
    local seen = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("ProximityPrompt") or obj:IsA("TextLabel")) and obj.Parent then
            if classifyObjectFast(obj) == "bond" then
                local target = resolveTarget(obj)
                if target and not seen[target] and not isTooBig(target) then
                    seen[target] = true
                    table.insert(bondCache, target)
                    AF.bondCount += 1
                end
            end
        end
    end
    lastBondRefresh = tick()
end

local autoFarmBusy = false
local function autoFarmBondsStep()
    if not AF.enabled or autoFarmBusy then return end
    autoFarmBusy = true
    task.spawn(function()
        pcall(function()
            local c = localPlayer.Character
            local hrp = c and c:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            if tick() - lastBondRefresh > AF.scanInterval then refreshBonds() end

            local bond, bd = nil, AF.radius
            for _, obj in ipairs(bondCache) do
                if obj and obj.Parent then
                    local pos = getPos(obj)
                    if pos and not isVisited(pos) then
                        local d = (pos - hrp.Position).Magnitude
                        if d < bd then bond = obj; bd = d end
                    end
                end
            end
            if not bond then return end

            local pos = getPos(bond)
            if not pos then return end
            pcall(function() workspace:RequestStreamAroundAsync(pos) end)

            local group = {}
            for _, o in ipairs(bondCache) do
                if o and o.Parent then
                    local p = getPos(o)
                    if p and (p - pos).Magnitude < 15 then table.insert(group, o) end
                end
            end

            hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
            task.wait(0.1)

            for _, o in ipairs(group) do
                if o.Parent then
                    tryPickupObject(o, hrp)
                    task.wait(0.04)
                end
            end

            task.wait(0.15)
            refreshBonds()

            local anyGone = false
            for _, o in ipairs(group) do
                if not o.Parent then anyGone = true; break end
            end
            if not anyGone then markVisited(pos) end
        end)
        autoFarmBusy = false
    end)
end

RunService.Heartbeat:Connect(autoFarmBondsStep)

local function toggleAutoFarm(s)
    AF.enabled = s
    if s then
        visitedPositions = {}
        refreshBonds()
        print("[AutoFarm] ВКЛ. Bond найдено:", AF.bondCount)
    end
end

-- ===== ДЮП СЛИТКОВ (ОПТИМИЗИРОВАННЫЙ) =====
local PULL = {
    enabled = false,
    radius = 10000,
    scanInterval = 2.5,
    moveInterval = 0.22,
    maxPerStep = 3,
    interactRange = 15,
    movedCount = 0,
}
local ingotCache = {}
local lastIngotScan, lastIngotMove = 0, 0
local lastInteract = setmetatable({}, {__mode = "k"})

local function refreshIngots()
    ingotCache = {}
    local seen = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("ProximityPrompt") or obj:IsA("TextLabel")) and obj.Parent then
            local kind = classifyObjectFast(obj)
            if kind == "gold" or kind == "silver" then
                local target = resolveTarget(obj)
                if target and not seen[target] and not isTooBig(target) then
                    seen[target] = true
                    local parts = getPartsList(target)
                    if #parts > 0 then
                        table.insert(ingotCache, {obj = target, kind = kind, parts = parts})
                    end
                end
            end
        end
    end
    lastIngotScan = tick()
end

local function moveObjectTo(entry, targetCFrame)
    local obj = entry.obj
    if not obj or not obj.Parent then return end
    local parts = entry.parts
    if not parts or #parts == 0 then return end

    if obj:IsA("Model") then
        pcall(function()
            for _, p in ipairs(parts) do
                if p.Anchored then p.Anchored = false end
            end
            obj:PivotTo(targetCFrame)
            for _, p in ipairs(parts) do
                p.Anchored = true
                p.CanCollide = false
            end
        end)
    else
        local p = parts[1]
        if p then
            pcall(function()
                if p.Anchored then p.Anchored = false end
                p.CFrame = targetCFrame
                p.Anchored = true
                p.CanCollide = false
            end)
        end
    end
end

local function interactEntry(entry, hrp)
    local obj = entry.obj
    if not obj or not obj.Parent then return end
    local now = tick()
    local last = lastInteract[obj]
    if last and now - last < 0.5 then return end
    lastInteract[obj] = now

    firePrompts(obj, hrp)
    for _, part in ipairs(entry.parts) do
        pcall(function()
            if firetouchinterest then
                firetouchinterest(hrp, part, 0)
                task.wait(0.01)
                firetouchinterest(hrp, part, 1)
            end
        end)
    end
end

local function pullIngotsStep()
    if not PULL.enabled then return end
    local now = tick()
    if now - lastIngotMove < PULL.moveInterval then return end
    lastIngotMove = now

    if tick() - lastIngotScan > PULL.scanInterval then refreshIngots() end

    local c = localPlayer.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local basePos = hrp.Position

    local candidates = {}
    for _, entry in ipairs(ingotCache) do
        local obj = entry.obj
        if obj and obj.Parent then
            local pos = getPos(obj)
            if pos then
                local dist = (pos - basePos).Magnitude
                if dist <= PULL.radius then
                    table.insert(candidates, {entry = entry, dist = dist})
                end
            end
        end
    end

    if #candidates == 0 then return end

    table.sort(candidates, function(a, b) return a.dist < b.dist end)

    local movedNow = 0
    for _, cand in ipairs(candidates) do
        local entry = cand.entry
        local dist = cand.dist

        if dist > 6 and movedNow < PULL.maxPerStep then
            movedNow += 1
            local angle = (PULL.movedCount + movedNow) * 0.9
            local offset = Vector3.new(math.cos(angle) * 4, 1.5, math.sin(angle) * 4)
            moveObjectTo(entry, CFrame.new(basePos + offset))
            PULL.movedCount += 1
        end

        if dist <= PULL.interactRange then
            interactEntry(entry, hrp)
        end

        if movedNow >= PULL.maxPerStep then break end
    end
end

RunService.Heartbeat:Connect(pullIngotsStep)

local function togglePullIngots(s)
    PULL.enabled = s
    if s then
        PULL.movedCount = 0
        lastInteract = setmetatable({}, {__mode = "k"})
        refreshIngots()
        print("[PullIngots] ВКЛ. Радиус:", PULL.radius, "Слитков:", #ingotCache)
    else
        print("[PullIngots] ВЫКЛ. Перемещено:", PULL.movedCount)
    end
end

-- ===== ДИАГНОСТИКА =====
local function runDiagnostic()
    print("=== ДИАГНОСТИКА ===")
    print("StreamingEnabled:", workspace.StreamingEnabled)
    local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        print("-- Prompt/Label рядом (<200) --")
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                local p = d:FindFirstAncestorOfClass("Model") or d.Parent
                local pos = p and getPos(p)
                if pos and (pos - hrp.Position).Magnitude < 200 then
                    print("PROMPT | ObjText:", d.ObjectText, "| ActText:", d.ActionText, "| Parent:", d.Parent and d.Parent.Name)
                end
            elseif d:IsA("TextLabel") and d.Text ~= "" then
                local anc = d:FindFirstAncestorOfClass("BillboardGui") or d:FindFirstAncestorOfClass("Model")
                local pos = anc and getPos(anc)
                if pos and (pos - hrp.Position).Magnitude < 200 then
                    print("LABEL |", d.Text, "| Ancestor:", anc and anc.Name)
                end
            end
        end
    end
    print("=== КОНЕЦ ===")
end

-- ===== ПОПАП ESP =====
local espBtn, dupBtn
local function updateESPMainBtn()
    if espBtn then
        espBtn.Text = anyESPActive() and "ESP: ВКЛ" or "ESP: ВЫКЛ"
    end
end

local function styleEspOption(btn, active, baseText)
    btn.BackgroundColor3 = active and Color3.fromRGB(40, 160, 70) or Color3.fromRGB(60, 60, 60)
    btn.Text = baseText .. ": " .. (active and "ВКЛ" or "ВЫКЛ")
end

espPopup = Instance.new("Frame", menuFrame)
espPopup.Size = UDim2.new(0, 98, 0, 102)
espPopup.Position = UDim2.new(1, 4, 0, 24)
espPopup.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
espPopup.BorderSizePixel = 0
espPopup.Visible = false
espPopup.Active = true
Instance.new("UICorner", espPopup).CornerRadius = UDim.new(0, 8)

local espBtnEnemies = createButton(espPopup, "Враги: ВЫКЛ", 4, 20, 92, 3)
local espBtnBonds = createButton(espPopup, "Бонды: ВЫКЛ", 26, 20, 92, 3)
local espBtnGold = createButton(espPopup, "Золото: ВЫКЛ", 48, 20, 92, 3)
local espBtnSilver = createButton(espPopup, "Серебро: ВЫКЛ", 70, 20, 92, 3)

espBtnEnemies.MouseButton1Click:Connect(function()
    espEnemies = not espEnemies
    styleEspOption(espBtnEnemies, espEnemies, "Враги")
    updateESPMainBtn(); updateESP()
end)
espBtnBonds.MouseButton1Click:Connect(function()
    espBonds = not espBonds
    styleEspOption(espBtnBonds, espBonds, "Бонды")
    updateESPMainBtn(); updateESP()
end)
espBtnGold.MouseButton1Click:Connect(function()
    espGold = not espGold
    styleEspOption(espBtnGold, espGold, "Золото")
    updateESPMainBtn(); updateESP()
end)
espBtnSilver.MouseButton1Click:Connect(function()
    espSilver = not espSilver
    styleEspOption(espBtnSilver, espSilver, "Серебро")
    updateESPMainBtn(); updateESP()
end)

-- ===== ПОПАП ДЮП РАДИУСА (2 КОЛОНКИ) =====
dupPopup = Instance.new("Frame", menuFrame)
dupPopup.Size = UDim2.new(0, 98, 0, 100)
dupPopup.Position = UDim2.new(1, 4, 0, 200)
dupPopup.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
dupPopup.BorderSizePixel = 0
dupPopup.Visible = false
dupPopup.Active = true
Instance.new("UICorner", dupPopup).CornerRadius = UDim.new(0, 8)

local DUP_RADII = {1000, 10000, 50000, 100000, 250000, 410000, 740000}
local dupOptionBtns = {}

local function refreshDupButtons()
    for i, btn in ipairs(dupOptionBtns) do
        local r = DUP_RADII[i]
        btn.BackgroundColor3 = (PULL.radius == r) and Color3.fromRGB(40, 160, 70) or Color3.fromRGB(60, 60, 60)
    end
    if dupBtn then
        dupBtn.Text = "Радиус дюпа: " .. PULL.radius
    end
end

for i, r in ipairs(DUP_RADII) do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local b = createButton(dupPopup, tostring(r), 4 + row * 22, 20, 45, 3 + col * 47)
    b.TextSize = 10
    b.MouseButton1Click:Connect(function()
        PULL.radius = r
        refreshDupButtons()
    end)
    table.insert(dupOptionBtns, b)
end

-- ===== ПОПАП НАСТРОЕК (ШЕСТЕРЁНКА) =====
settingsPopup = Instance.new("Frame", menuFrame)
settingsPopup.Size = UDim2.new(0, 108, 0, 52)
settingsPopup.Position = UDim2.new(1, 4, 0, 2)
settingsPopup.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
settingsPopup.BorderSizePixel = 0
settingsPopup.Visible = false
settingsPopup.Active = true
Instance.new("UICorner", settingsPopup).CornerRadius = UDim.new(0, 8)

local fpsPingBtn = createButton(settingsPopup, "ФПС/Пинг: ВЫКЛ", 4, 20, 102, 3)
local antiKickBtn = createButton(settingsPopup, "Антикик: ВЫКЛ", 26, 20, 102, 3)

gearBtn.MouseButton1Click:Connect(function()
    settingsPopup.Visible = not settingsPopup.Visible
end)

-- Маленькое перетаскиваемое окно FPS/Ping
infoBox = Instance.new("Frame", menuGui)
infoBox.Size = UDim2.new(0, 125, 0, 24)
infoBox.Position = UDim2.new(1, -140, 0, 10)
infoBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
infoBox.BackgroundTransparency = 0.25
infoBox.BorderSizePixel = 0
infoBox.Active = true
infoBox.Visible = false
Instance.new("UICorner", infoBox).CornerRadius = UDim.new(0, 7)

local infoLabel2 = Instance.new("TextLabel", infoBox)
infoLabel2.Size = UDim2.new(1, -6, 1, -2)
infoLabel2.Position = UDim2.new(0, 3, 0, 1)
infoLabel2.BackgroundTransparency = 1
infoLabel2.Text = "FPS: -- | Ping: -- ms"
infoLabel2.Font = Enum.Font.SourceSansBold
infoLabel2.TextSize = 12
infoLabel2.TextColor3 = Color3.fromRGB(255, 255, 255)

makeDraggable(infoBox)

task.spawn(function()
    while true do
        task.wait(0.5)
        if fpsPingEnabled then
            infoLabel2.Text = "FPS: "..fps.." | Ping: "..getPing().." ms"
        end
    end
end)

fpsPingBtn.MouseButton1Click:Connect(function()
    fpsPingEnabled = not fpsPingEnabled
    fpsPingBtn.Text = "ФПС/Пинг: " .. (fpsPingEnabled and "ВКЛ" or "ВЫКЛ")
    fpsPingBtn.BackgroundColor3 = fpsPingEnabled and Color3.fromRGB(40, 160, 70) or Color3.fromRGB(60, 60, 60)
    infoBox.Visible = fpsPingEnabled
end)

antiKickBtn.MouseButton1Click:Connect(function()
    antiKickEnabled = not antiKickEnabled
    antiKickBtn.Text = "Антикик: " .. (antiKickEnabled and "ВКЛ" or "ВЫКЛ")
    antiKickBtn.BackgroundColor3 = antiKickEnabled and Color3.fromRGB(40, 160, 70) or Color3.fromRGB(60, 60, 60)
    if antiKickEnabled then installAntiKick() end
end)

-- ===== АДМИН-ПОЛЕ =====
local adminTextBox = Instance.new("TextBox", menuFrame)
adminTextBox.Size = UDim2.new(0, 198, 0, 19); adminTextBox.Position = UDim2.new(0, 8, 0, 350)
adminTextBox.PlaceholderText = "Админ-команда"; adminTextBox.ClearTextOnFocus = true
adminTextBox.Text = ""; adminTextBox.Visible = false
adminTextBox.BackgroundColor3 = Color3.fromRGB(40,40,40); adminTextBox.TextColor3 = Color3.new(1,1,1)
adminTextBox.Font = Enum.Font.SourceSansItalic; adminTextBox.TextSize = 11; adminTextBox.BorderSizePixel = 0
Instance.new("UICorner", adminTextBox).CornerRadius = UDim.new(0, 4)

local adminActive = false
local function setAdminVisible(s) adminActive = s; adminTextBox.Visible = s end

-- ===== СТРОКА УСКОРЕНИЯ =====
local speedLabel = Instance.new("TextLabel", menuFrame)
speedLabel.Size = UDim2.new(0, 115, 0, 20)
speedLabel.Position = UDim2.new(0, 8, 0, 322)
speedLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
speedLabel.BorderSizePixel = 0
speedLabel.Text = "Скорость: 16"
speedLabel.Font = Enum.Font.SourceSans
speedLabel.TextSize = 11
speedLabel.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", speedLabel).CornerRadius = UDim.new(0, 5)

local speedBox = Instance.new("TextBox", menuFrame)
speedBox.Size = UDim2.new(0, 78, 0, 20)
speedBox.Position = UDim2.new(0, 128, 0, 322)
speedBox.PlaceholderText = "12-200"
speedBox.Text = ""
speedBox.ClearTextOnFocus = false
speedBox.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
speedBox.BorderSizePixel = 0
speedBox.TextColor3 = Color3.new(1,1,1)
speedBox.Font = Enum.Font.SourceSans
speedBox.TextSize = 11
speedBox.TextXAlignment = Enum.TextXAlignment.Center
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 5)

speedBox.FocusLost:Connect(function(ep)
    if not ep then return end
    local val = tonumber(speedBox.Text)
    if val then
        val = math.clamp(math.floor(val), 12, 200)
        local c = localPlayer.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = val end
        speedLabel.Text = "Скорость: "..val
        speedBox.Text = ""
    else
        speedBox.Text = ""
    end
end)

-- ===== КНОПКИ МЕНЮ =====
local btnY = 24
local btnJump = createButton(menuFrame, "Беск. прыжок", btnY); btnY += 22
local btnFly = createButton(menuFrame, "Полёт (16)", btnY); btnY += 22
local btnGhost = createButton(menuFrame, "Призрак+", btnY); btnY += 22
local btnFart = createButton(menuFrame, "Дым из зада", btnY); btnY += 22
local btnNoclip = createButton(menuFrame, "Noclip", btnY); btnY += 22
local btnImmortal = createButton(menuFrame, "Бессмертие", btnY); btnY += 22
espBtn = createButton(menuFrame, "ESP: ВЫКЛ", btnY); btnY += 22
local btnAutoFarm = createButton(menuFrame, "Автофарм облигаций", btnY); btnY += 22
btnPull = createButton(menuFrame, "Притянуть слитки (дюп)", btnY); btnY += 22
dupBtn = createButton(menuFrame, "Радиус дюпа: 10000", btnY); btnY += 22
local btnCopy = createButton(menuFrame, "Копия: ВЫКЛ", btnY); btnY += 22
local btnTrain = createButton(menuFrame, "Поезд: ВЫКЛ", btnY); btnY += 22
local btnAdmin = createButton(menuFrame, "Админ-команды", btnY)

espBtn.MouseButton1Click:Connect(function()
    espPopup.Visible = not espPopup.Visible
    if espPopup.Visible then dupPopup.Visible = false end
end)

dupBtn.MouseButton1Click:Connect(function()
    dupPopup.Visible = not dupPopup.Visible
    if dupPopup.Visible then espPopup.Visible = false; refreshDupButtons() end
end)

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
    btnGhost.Text = "Призрак+: "..(ghostEnabled and "ВКЛ" or "ВЫКЛ")
end)
btnFart.MouseButton1Click:Connect(function()
    toggleFartSmoke(not fartSmokeEnabled)
    btnFart.Text = "Дым: "..(fartSmokeEnabled and "ВКЛ" or "ВЫКЛ")
end)
btnNoclip.MouseButton1Click:Connect(function()
    toggleNoclip(not noclipEnabled)
    btnNoclip.Text = "Noclip: "..(noclipEnabled and "ВКЛ" or "ВЫКЛ")
end)
btnImmortal.MouseButton1Click:Connect(function()
    toggleImmortality(not immortalityEnabled)
    btnImmortal.Text = "Бессмертие: "..(immortalityEnabled and "ВКЛ" or "ВЫКЛ")
end)
btnAutoFarm.MouseButton1Click:Connect(function()
    toggleAutoFarm(not AF.enabled)
    if AF.enabled then btnAutoFarm.Text = "Фарм бондов: ВКЛ ("..AF.bondCount..")"
    else btnAutoFarm.Text = "Автофарм облигаций" end
end)
btnPull.MouseButton1Click:Connect(function()
    togglePullIngots(not PULL.enabled)
    btnPull.Text = PULL.enabled and "Притянуть: ВКЛ" or "Притянуть слитки (дюп)"
end)
btnCopy.MouseButton1Click:Connect(function()
    copyEnabled = not copyEnabled
    btnCopy.Text = "Копия: "..(copyEnabled and "ВКЛ" or "ВЫКЛ")
    if copyEnabled then copyCount = 0 end
end)
btnTrain.MouseButton1Click:Connect(function()
    local idx = 0
    for i, v in ipairs(TRAIN_SPEEDS) do
        if v == trainTargetSpeed then idx = i; break end
    end
    idx += 1
    if idx > #TRAIN_SPEEDS then
        setTrainTargetSpeed(0)
        btnTrain.Text = "Поезд: ВЫКЛ"
    else
        local sp = TRAIN_SPEEDS[idx]
        setTrainTargetSpeed(sp)
        btnTrain.Text = "Поезд: "..sp
    end
end)
btnAdmin.MouseButton1Click:Connect(function()
    setAdminVisible(not adminActive)
end)

-- ===== АДМИН-КОМАНДЫ =====
adminTextBox.FocusLost:Connect(function(ep)
    if not ep then return end
    local args = {}
    for w in adminTextBox.Text:gmatch("%S+") do table.insert(args, w) end
    local cmd = args[1] and args[1]:lower() or ""

    if (cmd == "скорость" or cmd == "walkspeed") and args[2] then
        local sp = tonumber(args[2])
        local h = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if sp and h then
            sp = math.clamp(math.floor(sp), 12, 200)
            h.WalkSpeed = sp
            speedLabel.Text = "Скорость: "..sp
            adminTextBox.Text = "Скорость: "..sp
        else adminTextBox.Text = "Ошибка" end
    elseif (cmd == "телепорт" or cmd == "teleport") and args[2] then
        local tn = args[2]; local tp = Players:FindFirstChild(tn)
        if not tp then for _, p in ipairs(Players:GetPlayers()) do if p.Name:lower():sub(1,#tn) == tn:lower() then tp = p; break end end end
        if tp and tp.Character and tp.Character:FindFirstChild("HumanoidRootPart") then
            localPlayer.Character.HumanoidRootPart.CFrame = tp.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0)
            adminTextBox.Text = "ТП к "..tp.Name
        else adminTextBox.Text = "Не найден" end
    elseif cmd == "полёт" or cmd == "полет" or cmd == "fly" then toggleFly(not flyEnabled); adminTextBox.Text = "Полёт: "..(flyEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "призрак" or cmd == "ghost" then toggleGhost(not ghostEnabled); adminTextBox.Text = "Призрак+: "..(ghostEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "дым" or cmd == "fart" then toggleFartSmoke(not fartSmokeEnabled); adminTextBox.Text = "Дым: "..(fartSmokeEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "ноклип" or cmd == "noclip" then toggleNoclip(not noclipEnabled); adminTextBox.Text = "Noclip: "..(noclipEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "бессмертие" or cmd == "god" then toggleImmortality(not immortalityEnabled); btnImmortal.Text = "Бессмертие: "..(immortalityEnabled and "ВКЛ" or "ВЫКЛ"); adminTextBox.Text = "Бессмертие: "..(immortalityEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "копия" or cmd == "copy" then copyEnabled = not copyEnabled; btnCopy.Text = "Копия: "..(copyEnabled and "ВКЛ" or "ВЫКЛ"); adminTextBox.Text = "Копия: "..(copyEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "антикик" or cmd == "antikick" then antiKickEnabled = not antiKickEnabled; if antiKickEnabled then installAntiKick() end; antiKickBtn.Text = "Антикик: "..(antiKickEnabled and "ВКЛ" or "ВЫКЛ"); adminTextBox.Text = "Антикик: "..(antiKickEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "фпспинг" or cmd == "fpsping" then fpsPingEnabled = not fpsPingEnabled; infoBox.Visible = fpsPingEnabled; fpsPingBtn.Text = "ФПС/Пинг: "..(fpsPingEnabled and "ВКЛ" or "ВЫКЛ"); adminTextBox.Text = "ФПС/Пинг: "..(fpsPingEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "фарм" or cmd == "autofarm" then toggleAutoFarm(not AF.enabled); adminTextBox.Text = "Фарм бондов: "..(AF.enabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "слитки" or cmd == "притянуть" or cmd == "dupe" then togglePullIngots(not PULL.enabled); adminTextBox.Text = "Дюп: "..(PULL.enabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "радиус" and args[2] then AF.radius = tonumber(args[2]) or AF.radius; adminTextBox.Text = "Радиус бондов: "..AF.radius
    elseif (cmd == "дюпрадиус" or cmd == "duperadius") and args[2] then PULL.radius = tonumber(args[2]) or PULL.radius; refreshDupButtons(); adminTextBox.Text = "Радиус дюпа: "..PULL.radius
    elseif (cmd == "еспдальность" or cmd == "esprange") and args[2] then ESP_RANGE = tonumber(args[2]) or ESP_RANGE; adminTextBox.Text = "ESP дальность: "..ESP_RANGE
    elseif cmd == "скан" or cmd == "scan" then refreshBonds(); adminTextBox.Text = "Bond: "..AF.bondCount
    elseif cmd == "сканслитков" or cmd == "scaningots" then refreshIngots(); adminTextBox.Text = "Слитков: "..#ingotCache
    elseif cmd == "диагностика" or cmd == "диаг" then runDiagnostic(); adminTextBox.Text = "Диагностика в консоли"
    elseif cmd == "очиститьвизит" or cmd == "clearvisit" then visitedPositions = {}; adminTextBox.Text = "Визиты очищены"
    elseif cmd == "поезд" or cmd == "train" then
        local m = tonumber(args[2]) or 0
        if m <= 0 then
            setTrainTargetSpeed(0); btnTrain.Text = "Поезд: ВЫКЛ"
        else
            setTrainTargetSpeed(m); btnTrain.Text = "Поезд: "..m
        end
        adminTextBox.Text = "Поезд: "..(m > 0 and m or "ВЫКЛ")
    else adminTextBox.Text = "Неизвестно" end
    task.delay(2.5, function() adminTextBox.Text = "" end)
end)

-- ===== РЕСПАВН =====
localPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart", 5); task.wait(0.2)
    if ghostEnabled then toggleGhost(true) end
    if noclipEnabled then for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
    if fartSmokeEnabled then toggleFartSmoke(true) end
    if flyEnabled then toggleFly(true) end
    if immortalityEnabled then toggleImmortality(true) end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not keyAccepted then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        if menuOpen then closeMenu() else openMenu() end
    end
end)

if keyAccepted then blur.Enabled = false; passwordScreen:Destroy(); openMenu() end
print("[Greed] v15 загружен. Пароль: pizza.")
