-- ============================================================
--  Greed Menu v5 (Safe Fly + Diagnostic + Wide Farm)
--  Пароль: pizza | Меню: RightCtrl / G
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

-- Пароль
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

local menuGui, menuFrame, floatingBtn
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
        keyAccepted = true; _G.__greedKeyAccepted = true
        blur.Enabled = false; passwordScreen:Destroy(); openMenu()
    else
        infoLabel.Text = "Неверный ключ!"
        task.wait(1.5); infoLabel.Text = ""; textBox.Text = ""
    end
end)

menuGui = Instance.new("ScreenGui", playerGui)
menuGui.Name = "GreedMenu"; menuGui.ResetOnSpawn = false; menuGui.Enabled = false

menuFrame = Instance.new("Frame", menuGui)
menuFrame.Size = UDim2.new(0, 190, 0, 335)
menuFrame.Position = UDim2.new(0, 12, 0, 45)
menuFrame.BackgroundColor3 = Color3.fromRGB(25,25,25); menuFrame.BorderSizePixel = 0; menuFrame.Active = true
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 12)

local titleLabel = Instance.new("TextLabel", menuFrame)
titleLabel.Size = UDim2.new(1, -30, 0, 26); titleLabel.Position = UDim2.new(0, 8, 0, 0)
titleLabel.BackgroundTransparency = 1; titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 15; titleLabel.TextColor3 = Color3.fromRGB(255,255,255)
titleLabel.Text = "Greed Menu v5"

local closeBtn = Instance.new("TextButton", menuFrame)
closeBtn.Size = UDim2.new(0, 22, 0, 22); closeBtn.Position = UDim2.new(1, -26, 0, 3)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50); closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"; closeBtn.Font = Enum.Font.SourceSansBold; closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(closeMenu)

floatingBtn = Instance.new("TextButton", menuGui)
floatingBtn.Size = UDim2.new(0, 36, 0, 36); floatingBtn.Position = UDim2.new(0, 8, 0.5, -18)
floatingBtn.BackgroundColor3 = Color3.fromRGB(45,45,45); floatingBtn.BorderSizePixel = 0
floatingBtn.Text = "G"; floatingBtn.Font = Enum.Font.SourceSansBold
floatingBtn.TextSize = 17; floatingBtn.TextColor3 = Color3.new(1,1,1)
floatingBtn.Visible = false; floatingBtn.Active = true
Instance.new("UICorner", floatingBtn).CornerRadius = UDim.new(0, 18)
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

local function createButton(text, posY)
    local btn = Instance.new("TextButton", menuFrame)
    btn.Size = UDim2.new(0.92, 0, 0, 26); btn.Position = UDim2.new(0.04, 0, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(70,70,70); btn.BorderSizePixel = 0
    btn.Text = text; btn.Font = Enum.Font.SourceSans; btn.TextSize = 12
    btn.TextColor3 = Color3.new(1,1,1); btn.AutoButtonColor = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end

local infiniteJumpEnabled, flyEnabled, ghostEnabled, fartSmokeEnabled, noclipEnabled, espEnabled = false,false,false,false,false,false
local flySpeed = 45
local flyVel, flyForce, flyGyro
local flyUpHeld, flyDownHeld = false, false
local fartEmitter, noclipConn
local espObjects = {}

local controls = nil
pcall(function()
    local pm = require(localPlayer.PlayerScripts:WaitForChild("PlayerModule"))
    controls = pm:GetControls()
end)

-- ESP
local ENEMY_KEYWORDS = {"zombie","zombi","vampire","werewolf","wolf","enemy","mob","bandit","skeleton","monster","ghoul","mutant","undead","зомби","вампир","оборотень","враг","босс","скелет"}
local function isEnemyName(n)
    local l = n:lower()
    for _, k in ipairs(ENEMY_KEYWORDS) do if l:find(k,1,true) then return true end end
    return false
end
local function isEnemyModel(m)
    if not m or not m.Parent or m == localPlayer.Character then return false end
    if Players:GetPlayerFromCharacter(m) then return false end
    if not isEnemyName(m.Name) then return false end
    local h = m:FindFirstChildOfClass("Humanoid")
    return not (h and h.Health <= 0)
end
local function clearESP()
    for _, o in pairs(espObjects) do if o and o.Destroy then o:Destroy() end end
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
            local ph = p.Character:FindFirstChild("HumanoidRootPart")
            if ph and (ph.Position - myPos).Magnitude <= 1000 then
                local d = (ph.Position - myPos).Magnitude
                local hl = Instance.new("Highlight", menuGui)
                hl.Adornee = p.Character; hl.FillColor = Color3.fromRGB(255,50,50)
                hl.OutlineColor = Color3.new(1,1,1); hl.FillTransparency = 0.55
                table.insert(espObjects, hl)
                local b = Instance.new("BillboardGui", menuGui)
                b.Adornee = ph; b.Size = UDim2.new(0,90,0,24); b.StudsOffset = Vector3.new(0,3,0); b.AlwaysOnTop = true
                local l = Instance.new("TextLabel", b); l.Size = UDim2.new(1,0,1,0); l.BackgroundTransparency = 1
                l.Text = p.Name.." ["..math.floor(d).."]"; l.TextColor3 = Color3.fromRGB(255,120,120)
                l.TextStrokeTransparency = 0; l.Font = Enum.Font.SourceSansBold; l.TextSize = 13
                table.insert(espObjects, b)
            end
        end
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and isEnemyModel(obj) then
            local th = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
            if th and (th.Position - myPos).Magnitude <= 1000 then
                local d = (th.Position - myPos).Magnitude
                local hl = Instance.new("Highlight", menuGui)
                hl.Adornee = obj; hl.FillColor = Color3.fromRGB(255,160,0)
                hl.OutlineColor = Color3.fromRGB(255,255,0); hl.FillTransparency = 0.4
                table.insert(espObjects, hl)
                local b = Instance.new("BillboardGui", menuGui)
                b.Adornee = th; b.Size = UDim2.new(0,100,0,26); b.StudsOffset = Vector3.new(0,2.5,0); b.AlwaysOnTop = true
                local l = Instance.new("TextLabel", b); l.Size = UDim2.new(1,0,1,0); l.BackgroundTransparency = 1
                l.Text = obj.Name.." ["..math.floor(d).."]"; l.TextColor3 = Color3.fromRGB(255,220,80)
                l.TextStrokeTransparency = 0; l.Font = Enum.Font.SourceSansBold; l.TextSize = 12
                table.insert(espObjects, b)
            end
        end
    end
end
local function toggleESP(s) espEnabled = s; updateESP() end
task.spawn(function() while true do task.wait(0.7); if espEnabled then updateESP() end end end)

-- Noclip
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

-- Кнопки вверх/вниз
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

-- Полёт без PlatformStand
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
        flyForce.Force = Vector3.new(0, rp.AssemblyMass * workspace.Gravity * 1.05, 0)
        flyVel = Instance.new("BodyVelocity", rp)
        flyVel.Velocity = Vector3.new(0,0,0); flyVel.MaxForce = Vector3.new(6e4, 6e4, 6e4)
        flyGyro = Instance.new("BodyGyro", rp)
        flyGyro.P = 5e3; flyGyro.MaxTorque = Vector3.new(0, 6e4, 0); flyGyro.CFrame = rp.CFrame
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
        flyVel.Velocity = wm + Vector3.new(0, vert * flySpeed, 0)
        if flyGyro then
            local pos = rp.Position
            local fl = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            if fl.Magnitude < 0.01 then fl = Vector3.new(0,0,-1) end
            flyGyro.CFrame = CFrame.lookAt(pos, pos + fl.Unit)
        end
    end
end)

local function toggleGhost(s)
    ghostEnabled = s
    local c = localPlayer.Character
    if not c then return end
    for _, p in ipairs(c:GetChildren()) do
        if p:IsA("BasePart") then p.CanCollide = not s; p.Transparency = s and 0.5 or 0
        elseif p:IsA("Decal") then p.Transparency = s and 0.5 or 0 end
    end
end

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

-- АВТОФАРМ + ДИАГНОСТИКА
local AF = {
    enabled = false,
    radius = 1000000,
    scanInterval = 1.0,
    teleportInterval = 0.18,
    bondNames = {"bond","obligation","oblig","cash","money","bill","loot","reward"},
    placeNames = {"bank","safe","vault","chest","crate","tesla","castle","store","shop"},
    foundCount = 0,
}
local bondCache, landmarkCache = {}, {}
local lastRefresh, lastAction = 0, 0

local function hasAny(name, list)
    local l = name:lower()
    for _, n in ipairs(list) do if l:find(n,1,true) then return true end end
    return false
end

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

local function refreshBonds()
    bondCache, landmarkCache = {}, {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj and obj.Parent then
            if hasAny(obj.Name, AF.bondNames) then table.insert(bondCache, obj)
            elseif hasAny(obj.Name, AF.placeNames) then table.insert(landmarkCache, obj) end
        end
    end
    AF.foundCount = #bondCache
    lastRefresh = tick()
end

local function findNearest()
    local c = localPlayer.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    if tick() - lastRefresh > AF.scanInterval then refreshBonds() end
    local best, bd = nil, AF.radius
    for _, o in ipairs(bondCache) do
        if o and o.Parent then
            local pos = getPos(o)
            if pos then
                local d = (pos - hrp.Position).Magnitude
                if d < bd then best, bd = o, d end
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
                    if fireproximityprompt then fireproximityprompt(d)
                    else d:InputHoldBegin(); task.wait(0.05); d:InputHoldEnd() end
                end)
            elseif d:IsA("ClickDetector") then
                pcall(function() fireclickdetector(d) end)
            end
        end
    end
    for _, part in ipairs(getParts(obj)) do
        pcall(function()
            if firetouchinterest then
                firetouchinterest(hrp, part, 0); task.wait(0.02); firetouchinterest(hrp, part, 1)
            end
        end)
    end
end

local function autoFarmStep()
    if not AF.enabled then return end
    local now = tick()
    if now - lastAction < AF.teleportInterval then return end
    lastAction = now
    local c = localPlayer.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local target = findNearest()
    if not target then
        if #landmarkCache > 0 then
            local best, bd = nil, AF.radius
            for _, o in ipairs(landmarkCache) do
                if o and o.Parent then
                    local pos = getPos(o)
                    if pos then
                        local d = (pos - hrp.Position).Magnitude
                        if d < bd then best, bd = o, d end
                    end
                end
            end
            if best then
                local pos = getPos(best)
                if pos then
                    pcall(function() workspace:RequestStreamAroundAsync(pos) end)
                    hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
                    task.wait(0.1)
                    interactAndTouch(best, hrp)
                    refreshBonds()
                end
            end
        end
        return
    end

    local pos = getPos(target)
    if not pos then return end
    pcall(function() workspace:RequestStreamAroundAsync(pos) end)
    hrp.CFrame = CFrame.new(pos)
    task.wait(0.05)
    interactAndTouch(target, hrp)
    refreshBonds()
end
RunService.Heartbeat:Connect(autoFarmStep)

local function toggleAutoFarm(s)
    AF.enabled = s
    if s then refreshBonds(); print("[AutoFarm] ВКЛ. Целей:", #bondCache, "Локаций:", #landmarkCache) end
end

local function runDiagnostic()
    print("=== ДИАГНОСТИКА ===")
    print("StreamingEnabled:", workspace.StreamingEnabled)
    local kw = {"bond","oblig","cash","money","bill","loot","reward","bank","safe","vault","chest","crate","tesla","castle","купюр","деньг","банк","сейф"}
    local function m(s)
        s = (s or ""):lower()
        for _, k in ipairs(kw) do if s:find(k,1,true) then return k end end
    end
    local seen = {}
    print("-- Совпадения по имени --")
    for _, d in ipairs(workspace:GetDescendants()) do
        local k = m(d.Name)
        if k then
            local key = d.ClassName..":"..d.Name
            if not seen[key] then seen[key] = true; print(d.ClassName, d.Name, "| Parent:", d.Parent and d.Parent.Name) end
        end
    end
    local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        print("-- Рядом (<300) с Prompt/Click/атрибутами --")
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and (d.Position - hrp.Position).Magnitude < 300 then
                local hp = d:FindFirstChildWhichIsA("ProximityPrompt", true) or d:FindFirstChildWhichIsA("ClickDetector", true)
                local at = next(d:GetAttributes()) ~= nil
                local k = m(d.Name) or (d.Parent and m(d.Parent.Name))
                if hp or at or k then
                    print(d.ClassName, d.Name, "| Parent:", d.Parent and d.Parent.Name, "| Attr:", at, "| Prompt:", hp ~= nil)
                end
            end
        end
    end
    print("=== КОНЕЦ ===")
end

local adminTextBox = Instance.new("TextBox", menuFrame)
adminTextBox.Size = UDim2.new(0.92, 0, 0, 21); adminTextBox.Position = UDim2.new(0.04, 0, 1, -24)
adminTextBox.PlaceholderText = "Админ-команда"; adminTextBox.ClearTextOnFocus = true
adminTextBox.Text = ""; adminTextBox.Visible = false
adminTextBox.BackgroundColor3 = Color3.fromRGB(40,40,40); adminTextBox.TextColor3 = Color3.new(1,1,1)
adminTextBox.Font = Enum.Font.SourceSansItalic; adminTextBox.TextSize = 11; adminTextBox.BorderSizePixel = 0
Instance.new("UICorner", adminTextBox).CornerRadius = UDim.new(0, 4)

local adminActive = false
local function setAdminVisible(s) adminActive = s; adminTextBox.Visible = s end

local btnY = 28
local btnJump = createButton("Беск. прыжок", btnY); btnY += 27
local btnFly = createButton("Полёт", btnY); btnY += 27
local btnGhost = createButton("Призрак", btnY); btnY += 27
local btnFart = createButton("Дым из зада", btnY); btnY += 27
local btnNoclip = createButton("Noclip", btnY); btnY += 27
local btnESP = createButton("ESP врагов (1000)", btnY); btnY += 27
local btnAutoFarm = createButton("Автофарм облигаций", btnY); btnY += 27
local btnAdmin = createButton("Админ-команды", btnY)

btnJump.MouseButton1Click:Connect(function() toggleInfiniteJump(not infiniteJumpEnabled); btnJump.Text = "Прыжок: "..(infiniteJumpEnabled and "ВКЛ" or "ВЫКЛ") end)
btnFly.MouseButton1Click:Connect(function() toggleFly(not flyEnabled); btnFly.Text = "Полёт: "..(flyEnabled and "ВКЛ" or "ВЫКЛ") end)
btnGhost.MouseButton1Click:Connect(function() toggleGhost(not ghostEnabled); btnGhost.Text = "Призрак: "..(ghostEnabled and "ВКЛ" or "ВЫКЛ") end)
btnFart.MouseButton1Click:Connect(function() toggleFartSmoke(not fartSmokeEnabled); btnFart.Text = "Дым: "..(fartSmokeEnabled and "ВКЛ" or "ВЫКЛ") end)
btnNoclip.MouseButton1Click:Connect(function() toggleNoclip(not noclipEnabled); btnNoclip.Text = "Noclip: "..(noclipEnabled and "ВКЛ" or "ВЫКЛ") end)
btnESP.MouseButton1Click:Connect(function() toggleESP(not espEnabled); btnESP.Text = "ESP: "..(espEnabled and "ВКЛ" or "ВЫКЛ") end)
btnAutoFarm.MouseButton1Click:Connect(function()
    toggleAutoFarm(not AF.enabled)
    if AF.enabled then btnAutoFarm.Text = "Фарм: ВКЛ ("..AF.foundCount..")"
    else btnAutoFarm.Text = "Автофарм облигаций" end
end)
btnAdmin.MouseButton1Click:Connect(function() setAdminVisible(not adminActive) end)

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
    elseif cmd == "призрак" or cmd == "ghost" then toggleGhost(not ghostEnabled); adminTextBox.Text = "Призрак: "..(ghostEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "дым" or cmd == "fart" then toggleFartSmoke(not fartSmokeEnabled); adminTextBox.Text = "Дым: "..(fartSmokeEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "ноклип" or cmd == "noclip" then toggleNoclip(not noclipEnabled); adminTextBox.Text = "Noclip: "..(noclipEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "есп" or cmd == "esp" then toggleESP(not espEnabled); adminTextBox.Text = "ESP: "..(espEnabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "фарм" or cmd == "autofarm" then toggleAutoFarm(not AF.enabled); adminTextBox.Text = "Фарм: "..(AF.enabled and "ВКЛ" or "ВЫКЛ")
    elseif cmd == "радиус" and args[2] then AF.radius = tonumber(args[2]) or AF.radius; adminTextBox.Text = "Радиус: "..AF.radius
    elseif cmd == "скан" or cmd == "scan" then refreshBonds(); adminTextBox.Text = "Облигаций: "..#bondCache.." | Локаций: "..#landmarkCache
    elseif cmd == "диагностика" or cmd == "диаг" then runDiagnostic(); adminTextBox.Text = "Диагностика в консоли"
    else adminTextBox.Text = "Неизвестно" end
    task.delay(2.5, function() adminTextBox.Text = "" end)
end)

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
print("[Greed] v5 загружен. Пароль: pizza.")
