-- ============================================================
--  Greed Menu v13 (Dead Rails)
--  Фиксы: подбор облигаций (подход с разных сторон), группа сейфа, skip застрявших
--  ESP: враги 5000 | Bond чёрный | Gold жёлтый | Silver серый
--  Полёт 18 | Noclip | Поезд x2/x5/x10 | Автофарм Bond | Дюп слитков (10M)
--  Пароль: pizza | Меню: RightCtrl / кнопка G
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

local menuGui, menuFrame, floatingBtn, espPopup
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
menuFrame.Size = UDim2.new(0, 205, 0, 295)
menuFrame.Position = UDim2.new(0, 12, 0, 45)
menuFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
menuFrame.BorderSizePixel = 0; menuFrame.Active = true
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 11)

local titleLabel = Instance.new("TextLabel", menuFrame)
titleLabel.Size = UDim2.new(1, -30, 0, 22); titleLabel.Position = UDim2.new(0, 8, 0, 0)
titleLabel.BackgroundTransparency = 1; titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 14; titleLabel.TextColor3 = Color3.fromRGB(255,255,255)
titleLabel.Text = "Greed Menu v13"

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

do
    local dragging, dragInput, dragStart, startPos
    menuFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = menuFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    menuFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            menuFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function createButton(parent, text, posY, height)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(0.94, 0, 0, height or 20)
    btn.Position = UDim2.new(0.03, 0, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(70,70,70); btn.BorderSizePixel = 0
    btn.Text = text; btn.Font = Enum.Font.SourceSans; btn.TextSize = 11
    btn.TextColor3 = Color3.new(1,1,1); btn.AutoButtonColor = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    return btn
end

-- ===== СОСТОЯНИЯ =====
local infiniteJumpEnabled, flyEnabled, ghostEnabled, fartSmokeEnabled, noclipEnabled = false,false,false,false,false
local espEnemies, espBonds, espGold, espSilver = false, false, false, false

local ESP_RANGE = 5000
local flySpeed = 18
local flyVertSpeed = 12
local flyVel, flyForce, flyGyro
local flyUpHeld, flyDownHeld = false, false
local fartEmitter, noclipConn
local espObjects = {}
local ghostSaved = {}
local ghostDisabledScripts = {}

local trainBoost = 0
local trainPart, trainSeat, trainVel

local controls = nil
pcall(function()
    local pm = require(localPlayer.PlayerScripts:WaitForChild("PlayerModule"))
    controls = pm:GetControls()
end)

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

local function classifyObject(obj)
    if not obj or not obj.Parent then return nil end
    local t = classifyText(obj.Name)
    if not t and obj.Parent then t = classifyText(obj.Parent.Name) end
    if not t then
        for _, v in pairs(obj:GetAttributes()) do
            if type(v) == "string" then
                t = classifyText(v)
                if t then break end
            end
        end
    end
    if not t then
        local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt then
            t = classifyText(prompt.ObjectText) or classifyText(prompt.ActionText)
        end
    end
    if not t then
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("TextLabel") and d.Text ~= "" then
                t = classifyText(d.Text)
                if t then break end
            end
        end
    end
    return t
end

local function getTargetPart(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    end
    return obj:FindFirstChildWhichIsA("BasePart", true)
end

local function isTooBig(obj)
    local p = getTargetPart(obj)
    if p then
        local s = p.Size
        if s.X > 25 or s.Y > 25 or s.Z > 25 then return true end
    end
    return false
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
                local kind = classifyObject(obj)
                if kind then
                    local target = obj
                    if obj:IsA("ProximityPrompt") or obj:IsA("TextLabel") then
                        target = obj:FindFirstAncestorOfClass("Model") or obj.Parent
                    end
                    if target and not seen[target] and not isTooBig(target) then
                        seen[target] = true
                        local dist = 0
                        local p = getTargetPart(target)
                        if p then dist = (p.Position - myPos).Magnitude end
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
        task.wait(0.8)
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

-- ===== ПОЛЁТ 18 =====
local function toggleFly(s)
    local c = localPlayer.Character
    if not c then return end
    local rp = c:FindFirstChild("HumanoidRootPart")
    local h = c:FindFirstChildOfClass("Humanoid")
    if not rp or not h then return end
    flyEnabled = s
    if s then
        flyUpBtn.Visible = true; flyDownBtn.Visible = true
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        flyForce = Instance.new("BodyForce", rp)
        flyForce.Force = Vector3.new(0, rp.AssemblyMass * workspace.Gravity * 1.02, 0)
        flyVel = Instance.new("BodyVelocity", rp)
        flyVel.Velocity = Vector3.new(0,0,0); flyVel.MaxForce = Vector3.new(5e4, 5e4, 5e4)
        flyGyro = Instance.new("BodyGyro", rp)
        flyGyro.P = 3e3; flyGyro.MaxTorque = Vector3.new(0, 5e4, 0); flyGyro.CFrame = rp.CFrame
    else
        flyUpBtn.Visible = false; flyDownBtn.Visible = false
        if flyForce then flyForce:Destroy(); flyForce = nil end
        if flyVel then flyVel:Destroy(); flyVel = nil end
        if flyGyro then flyGyro:Destroy(); flyGyro = nil end
        h.WalkSpeed = 16
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end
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

-- ===== ПОЕЗД =====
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
    if trainBoost <= 0 then
        if trainVel then trainVel:Destroy(); trainVel = nil end
        return
    end
    if not trainPart or not trainPart.Parent then
        trainPart, trainSeat = findTrain()
    end
    if not trainPart or not trainPart.Parent then return end
    if trainSeat and trainSeat:IsA("VehicleSeat") then
        pcall(function() trainSeat.MaxSpeed = 100 * trainBoost end)
    end
    local vel = trainPart.AssemblyLinearVelocity
    local speed = vel.Magnitude
    local dir = speed > 1 and vel.Unit or trainPart.CFrame.LookVector
    local base = math.max(speed, 25)
    local target = base * trainBoost
    if not trainVel or not trainVel.Parent then
        trainVel = Instance.new("BodyVelocity")
        trainVel.MaxForce = Vector3.new(2e5, 0, 2e5)
        trainVel.P = 5e4
        trainVel.Parent = trainPart
    end
    trainVel.Velocity = Vector3.new(dir.X, 0, dir.Z).Unit * target
end

RunService.Heartbeat:Connect(function()
    if trainBoost > 0 then pcall(applyTrainBoost) end
end)

local function setTrainBoost(mult)
    trainBoost = mult
    if mult <= 0 then
        if trainVel then trainVel:Destroy(); trainVel = nil end
    else
        trainPart, trainSeat = nil, nil
        trainPart, trainSeat = findTrain()
    end
end

-- ===== ВСПОМОГАТЕЛЬНЫЕ =====
local function getPos(obj)
    if not obj or not obj.Parent then return nil end
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Model") then
        local p = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
        return p and p.Position
    end
    for _, c in ipairs(obj:GetChildren()) do if c:IsA("BasePart") then return c.Position end end
    return nil
end

local function getParts(obj)
    local t = {}
    if obj:IsA("BasePart") then table.insert(t, obj)
    elseif obj:IsA("Model") then
        for _, d in ipairs(obj:GetDescendants()) do if d:IsA("BasePart") then table.insert(t, d) end end
    else
        for _, c in ipairs(obj:GetChildren()) do if c:IsA("BasePart") then table.insert(t, c) end end
    end
    return t
end

-- ===== УЛУЧШЕННЫЙ ПОДБОР (МНОГО НАПРАВЛЕНИЙ) =====
local PICKUP_DIRECTIONS = {
    Vector3.new(4, 0, 0),
    Vector3.new(-4, 0, 0),
    Vector3.new(0, 0, 4),
    Vector3.new(0, 0, -4),
}

local function firePrompts(obj)
    local targets = {obj}
    local cur = obj.Parent
    for i = 1, 3 do
        if cur then table.insert(targets, cur); cur = cur.Parent end
    end
    for _, t in ipairs(targets) do
        for _, d in ipairs(t:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                pcall(function()
                    if fireproximityprompt then fireproximityprompt(d)
                    else d:InputHoldBegin(); task.wait(0.03); d:InputHoldEnd() end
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

    -- Сброс скорости
    pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
    pcall(function() hrp.AssemblyAngularVelocity = Vector3.zero end)

    firePrompts(obj)

    local parts = getParts(obj)

    -- Подход с 4 сторон: смещаемся, ждём, возвращаемся → Touched срабатывает
    for _, dir in ipairs(PICKUP_DIRECTIONS) do
        pcall(function() hrp.CFrame = CFrame.new(pos + dir) end)
        task.wait(0.05)

        pcall(function() hrp.CFrame = CFrame.new(pos) end)
        task.wait(0.05)

        for _, part in ipairs(parts) do
            pcall(function()
                if firetouchinterest then
                    firetouchinterest(hrp, part, 0)
                    task.wait(0.01)
                    firetouchinterest(hrp, part, 1)
                end
            end)
        end

        firePrompts(obj)
        task.wait(0.03)
    end
end

-- ===== АВТОФАРМ BOND (с группой и skip) =====
local AF = {
    enabled = false,
    radius = 1000000,
    scanInterval = 0.9,
    bondCount = 0,
}
local bondCache = {}
local lastBondRefresh = 0

local visitedPositions = {} -- {pos=Vector3, time=tick()}
local function markVisited(pos)
    table.insert(visitedPositions, {pos = pos, time = tick()})
    local now = tick()
    for i = #visitedPositions, 1, -1 do
        if now - visitedPositions[i].time > 60 then
            table.remove(visitedPositions, i)
        end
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
            if classifyObject(obj) == "bond" then
                local target = obj
                if obj:IsA("ProximityPrompt") or obj:IsA("TextLabel") then
                    target = obj:FindFirstAncestorOfClass("Model") or obj.Parent
                end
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

    local function doStep()
        local c = localPlayer.Character
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        if tick() - lastBondRefresh > AF.scanInterval then refreshBonds() end

        -- Ищем ближайший непосещённый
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

        -- Собираем группу (все облигации в 15 studs)
        local group = {}
        for _, o in ipairs(bondCache) do
            if o and o.Parent then
                local p = getPos(o)
                if p and (p - pos).Magnitude < 15 then
                    table.insert(group, o)
                end
            end
        end

        -- Телепортируемся к первой и подбираем всю группу
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0))
        task.wait(0.12)

        for _, o in ipairs(group) do
            if o.Parent then
                tryPickupObject(o, hrp)
                task.wait(0.05)
            end
        end

        task.wait(0.2)
        refreshBonds()

        -- Если ни одна не исчезла — помечаем позицию как посещённую
        local anyGone = false
        for _, o in ipairs(group) do
            if not o.Parent then anyGone = true; break end
        end
        if not anyGone then
            markVisited(pos)
        end
    end

    task.spawn(function()
        pcall(doStep)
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

-- ===== ДЮП СЛИТКОВ (10M) =====
local PULL = {
    enabled = false,
    radius = 10000000,
    scanInterval = 0.9,
    moveInterval = 0.12,
    movedCount = 0,
}
local ingotCache = {}
local lastIngotScan, lastIngotMove = 0, 0

local function refreshIngots()
    ingotCache = {}
    local seen = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("ProximityPrompt") or obj:IsA("TextLabel")) and obj.Parent then
            local kind = classifyObject(obj)
            if kind == "gold" or kind == "silver" then
                local target = obj
                if obj:IsA("ProximityPrompt") or obj:IsA("TextLabel") then
                    target = obj:FindFirstAncestorOfClass("Model") or obj.Parent
                end
                if target and not seen[target] and not isTooBig(target) then
                    seen[target] = true
                    table.insert(ingotCache, {obj = target, kind = kind})
                end
            end
        end
    end
    lastIngotScan = tick()
end

local function moveObjectTo(entry, targetCFrame)
    local obj = entry.obj
    if not obj or not obj.Parent then return end
    if obj:IsA("Model") then
        pcall(function()
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("BasePart") then d.Anchored = false end
            end
            obj:PivotTo(targetCFrame)
        end)
    else
        local p = getTargetPart(obj)
        if p then
            pcall(function()
                p.Anchored = false
                p.CFrame = targetCFrame
            end)
        end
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

    local idx = 0
    for _, entry in ipairs(ingotCache) do
        local obj = entry.obj
        if obj and obj.Parent then
            local pos = getPos(obj)
            if pos then
                local dist = (pos - basePos).Magnitude
                if dist <= PULL.radius and dist > 4 then
                    idx += 1
                    local angle = (idx * 0.9) % (math.pi * 2)
                    local offset = Vector3.new(math.cos(angle) * 4, 1.5, math.sin(angle) * 4)
                    moveObjectTo(entry, CFrame.new(basePos + offset))
                    PULL.movedCount += 1
                end
            end
            firePrompts(obj)
        end
    end
end

RunService.Heartbeat:Connect(pullIngotsStep)

local function togglePullIngots(s)
    PULL.enabled = s
    if s then
        PULL.movedCount = 0
        refreshIngots()
        print("[PullIngots] ВКЛ. Найдено слитков:", #ingotCache)
    else
        print("[PullIngots] ВЫКЛ.")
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

-- ===== АДМИН-ПОЛЕ =====
local adminTextBox = Instance.new("TextBox", menuFrame)
adminTextBox.Size = UDim2.new(0.94, 0, 0, 19); adminTextBox.Position = UDim2.new(0.03, 0, 1, -21)
adminTextBox.PlaceholderText = "Админ-команда"; adminTextBox.ClearTextOnFocus = true
adminTextBox.Text = ""; adminTextBox.Visible = false
adminTextBox.BackgroundColor3 = Color3.fromRGB(40,40,40); adminTextBox.TextColor3 = Color3.new(1,1,1)
adminTextBox.Font = Enum.Font.SourceSansItalic; adminTextBox.TextSize = 11; adminTextBox.BorderSizePixel = 0
Instance.new("UICorner", adminTextBox).CornerRadius = UDim.new(0, 4)

local adminActive = false
local function setAdminVisible(s) adminActive = s; adminTextBox.Visible = s end

-- ===== ПОПАП ESP =====
espPopup = Instance.new("Frame", menuFrame)
espPopup.Size = UDim2.new(0, 95, 0, 102)
espPopup.Position = UDim2.new(1, 4, 0, 96)
espPopup.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
espPopup.BorderSizePixel = 0
espPopup.Visible = false
espPopup.Active = true
Instance.new("UICorner", espPopup).CornerRadius = UDim.new(0, 8)

local espBtn
local function updateESPMainBtn()
    if espBtn then
        espBtn.Text = anyESPActive() and "ESP: ВКЛ" or "ESP: ВЫКЛ"
    end
end

local function styleEspOption(btn, active, baseText)
    btn.BackgroundColor3 = active and Color3.fromRGB(40, 160, 70) or Color3.fromRGB(60, 60, 60)
    btn.Text = baseText .. ": " .. (active and "ВКЛ" or "ВЫКЛ")
end

local espBtnEnemies = createButton(espPopup, "Враги: ВЫКЛ", 4, 20)
local espBtnBonds = createButton(espPopup, "Бонды: ВЫКЛ", 27, 20)
local espBtnGold = createButton(espPopup, "Золото: ВЫКЛ", 50, 20)
local espBtnSilver = createButton(espPopup, "Серебро: ВЫКЛ", 73, 20)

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

-- ===== КНОПКИ МЕНЮ =====
local btnY = 24
local btnJump = createButton(menuFrame, "Беск. прыжок", btnY); btnY += 22
local btnFly = createButton(menuFrame, "Полёт (18)", btnY); btnY += 22
local btnGhost = createButton(menuFrame, "Призрак+", btnY); btnY += 22
local btnFart = createButton(menuFrame, "Дым из зада", btnY); btnY += 22
local btnNoclip = createButton(menuFrame, "Noclip", btnY); btnY += 22
espBtn = createButton(menuFrame, "ESP: ВЫКЛ", btnY); btnY += 22
local btnAutoFarm = createButton(menuFrame, "Автофарм облигаций", btnY); btnY += 22
local btnPull = createButton(menuFrame, "Притянуть слитки (дюп)", btnY); btnY += 22
local btnTrain = createButton(menuFrame, "Поезд: ВЫКЛ", btnY); btnY += 22
local btnAdmin = createButton(menuFrame, "Админ-команды", btnY)

espBtn.MouseButton1Click:Connect(function()
    espPopup.Visible = not espPopup.Visible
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
btnAutoFarm.MouseButton1Click:Connect(function()
    toggleAutoFarm(not AF.enabled)
    if AF.enabled then btnAutoFarm.Text = "Фарм бондов: ВКЛ ("..AF.bondCount..")"
    else btnAutoFarm.Text = "Автофарм облигаций" end
end)
btnPull.MouseButton1Click:Connect(function()
    togglePullIngots(not PULL.enabled)
    btnPull.Text = PULL.enabled and "Притянуть: ВКЛ" or "Притянуть слитки (дюп)"
end)
btnTrain.MouseButton1Click:Connect(function()
    local nextVal
    if trainBoost == 0 then nextVal = 2
    elseif trainBoost == 2 then nextVal = 5
    elseif trainBoost == 5 then nextVal = 10
    else nextVal = 0 end
    setTrainBoost(nextVal)
    btnTrain.Text = nextVal == 0 and "Поезд: ВЫКЛ" or ("Поезд: x"..nextVal)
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
        if sp and h then h.WalkSpeed = sp; adminTextBox.Text = "Скорость: "..sp else adminTextBox.Text = "Ошибка" end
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
    elseif cmd == "фарм" or cmd == "autofarm" then toggleAutoFarm(not AF.enabled); adminTextBox.Text = "Фарм бондов: "..(AF.enabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "слитки" or cmd == "притянуть" or cmd == "dupe" then togglePullIngots(not PULL.enabled); adminTextBox.Text = "Дюп: "..(PULL.enabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "радиус" and args[2] then AF.radius = tonumber(args[2]) or AF.radius; adminTextBox.Text = "Радиус бондов: "..AF.radius
    elseif (cmd == "дюпрадиус" or cmd == "duperadius") and args[2] then PULL.radius = tonumber(args[2]) or PULL.radius; adminTextBox.Text = "Радиус дюпа: "..PULL.radius
    elseif (cmd == "еспдальность" or cmd == "esprange") and args[2] then ESP_RANGE = tonumber(args[2]) or ESP_RANGE; adminTextBox.Text = "ESP дальность: "..ESP_RANGE
    elseif (cmd == "скорполёт" or cmd == "flyspeed") and args[2] then
        local sp = tonumber(args[2])
        if sp then flySpeed = sp; adminTextBox.Text = "Скор. полёта: "..sp else adminTextBox.Text = "Ошибка" end
    elseif cmd == "скан" or cmd == "scan" then refreshBonds(); adminTextBox.Text = "Bond: "..AF.bondCount
    elseif cmd == "сканслитков" or cmd == "scaningots" then refreshIngots(); adminTextBox.Text = "Слитков: "..#ingotCache
    elseif cmd == "диагностика" or cmd == "диаг" then runDiagnostic(); adminTextBox.Text = "Диагностика в консоли"
    elseif cmd == "очиститьвизит" or cmd == "clearvisit" then visitedPositions = {}; adminTextBox.Text = "Визиты очищены"
    elseif cmd == "поезд" or cmd == "train" then
        local m = tonumber(args[2]) or 0
        if m < 0 then m = 0 end
        setTrainBoost(m)
        btnTrain.Text = m == 0 and "Поезд: ВЫКЛ" or ("Поезд: x"..m)
        adminTextBox.Text = "Поезд: x"..m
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
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not keyAccepted then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        if menuOpen then closeMenu() else openMenu() end
    end
end)

if keyAccepted then blur.Enabled = false; passwordScreen:Destroy(); openMenu() end
print("[Greed] v13 загружен. Пароль: pizza.")
