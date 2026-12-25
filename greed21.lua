-- ============================================================
--  Greed Menu v21 (Dead Rails) — Sidebar UI
--  Фиксы: дюп (промпты ищутся рекурсивно, без CanCollide=false),
--  скорость (постоянно держит), телепорт (PivotTo+retry), деньги (накопление)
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

local menuGui, menuFrame, floatingBtn, infoBox, gearPanel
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
    if gearPanel then gearPanel.Visible = false end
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

local function makeDraggable(fr, handle)
    local target = handle or fr
    local dragging, dragInput, dragStart, startPos
    target.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = fr.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    target.InputChanged:Connect(function(input)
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

-- ===== ГЛАВНОЕ МЕНЮ =====
menuGui = Instance.new("ScreenGui", playerGui)
menuGui.Name = "GreedMenu"; menuGui.ResetOnSpawn = false; menuGui.Enabled = false

local MAIN_W, MAIN_H = 300, 325
menuFrame = Instance.new("Frame", menuGui)
menuFrame.Size = UDim2.new(0, MAIN_W, 0, MAIN_H)
menuFrame.Position = UDim2.new(0, 10, 0, 35)
menuFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
menuFrame.BorderSizePixel = 0; menuFrame.Active = true
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 12)

local topBar = Instance.new("Frame", menuFrame)
topBar.Size = UDim2.new(1, 0, 0, 30)
topBar.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
topBar.BorderSizePixel = 0
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)
makeDraggable(menuFrame, topBar)

local titleLabel = Instance.new("TextLabel", topBar)
titleLabel.Size = UDim2.new(1, -70, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 15
titleLabel.TextColor3 = Color3.fromRGB(255,255,255)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "Greed Hub v21"

local gearBtn = Instance.new("TextButton", topBar)
gearBtn.Size = UDim2.new(0, 22, 0, 22); gearBtn.Position = UDim2.new(1, -50, 0, 4)
gearBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65); gearBtn.BorderSizePixel = 0
gearBtn.Text = "⚙"; gearBtn.Font = Enum.Font.SourceSansBold; gearBtn.TextSize = 14
gearBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", gearBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 22, 0, 22); closeBtn.Position = UDim2.new(1, -25, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 50, 50); closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"; closeBtn.Font = Enum.Font.SourceSansBold; closeBtn.TextSize = 13
closeBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(closeMenu)

floatingBtn = Instance.new("TextButton", menuGui)
floatingBtn.Size = UDim2.new(0, 34, 0, 34); floatingBtn.Position = UDim2.new(0, 8, 0.5, -17)
floatingBtn.BackgroundColor3 = Color3.fromRGB(45,45,50); floatingBtn.BorderSizePixel = 0
floatingBtn.Text = "G"; floatingBtn.Font = Enum.Font.SourceSansBold
floatingBtn.TextSize = 16; floatingBtn.TextColor3 = Color3.new(1,1,1)
floatingBtn.Visible = false; floatingBtn.Active = true
Instance.new("UICorner", floatingBtn).CornerRadius = UDim.new(0, 17)
floatingBtn.MouseButton1Click:Connect(openMenu)

-- ===== ВКЛАДКИ =====
local SIDE_W = 78
local sideBar = Instance.new("Frame", menuFrame)
sideBar.Size = UDim2.new(0, SIDE_W, 1, -30)
sideBar.Position = UDim2.new(0, 0, 0, 30)
sideBar.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
sideBar.BorderSizePixel = 0

local content = Instance.new("Frame", menuFrame)
content.Size = UDim2.new(1, -SIDE_W, 1, -30)
content.Position = UDim2.new(0, SIDE_W, 0, 30)
content.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
content.BorderSizePixel = 0

local tabs = {}
local activeTab = nil

local function createTab(id, icon, label)
    local btn = Instance.new("TextButton", sideBar)
    local idx = #tabs
    btn.Size = UDim2.new(1, 0, 0, 62)
    btn.Position = UDim2.new(0, 0, 0, idx * 62 + 2)
    btn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Text = ""

    local ic = Instance.new("TextLabel", btn)
    ic.Size = UDim2.new(1, 0, 0, 32)
    ic.Position = UDim2.new(0, 0, 0, 4)
    ic.BackgroundTransparency = 1
    ic.Font = Enum.Font.SourceSansBold
    ic.TextSize = 24
    ic.TextColor3 = Color3.fromRGB(235, 235, 235)
    ic.Text = icon

    local lb = Instance.new("TextLabel", btn)
    lb.Size = UDim2.new(1, -4, 0, 18)
    lb.Position = UDim2.new(0, 2, 0, 38)
    lb.BackgroundTransparency = 1
    lb.Font = Enum.Font.SourceSansBold
    lb.TextSize = 11
    lb.TextColor3 = Color3.fromRGB(220, 220, 220)
    lb.Text = label

    local panel = Instance.new("Frame", content)
    panel.Size = UDim2.new(1, 0, 1, 0)
    panel.BackgroundTransparency = 1
    panel.Visible = false

    table.insert(tabs, {id = id, btn = btn, panel = panel})

    btn.MouseButton1Click:Connect(function()
        activeTab = id
        for _, t in ipairs(tabs) do
            local on = (t.id == id)
            t.panel.Visible = on
            t.btn.BackgroundColor3 = on and Color3.fromRGB(35, 35, 45) or Color3.fromRGB(18, 18, 22)
        end
    end)

    return panel
end

local panelFarm = createTab("farm", "🗃", "Дюп и фарм")
local panelPlayer = createTab("player", "👤", "Игрок")
local panelConsole = createTab("console", "|_<", "Консоль")

-- ===== ХЕЛПЕРЫ =====
local function makeBtn(parent, text, x, y, w, h)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0, w or 100, 0, h or 24)
    b.Position = UDim2.new(0, x or 4, 0, y or 4)
    b.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.SourceSansBold
    b.TextSize = 11
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local function setBtnStyle(b, on)
    b.BackgroundColor3 = on and Color3.fromRGB(35, 145, 75) or Color3.fromRGB(50, 50, 58)
end

-- ===== СОСТОЯНИЯ =====
local fartSmokeEnabled, noclipEnabled = false, false
local immortalityEnabled = false
local espEnemies, espBonds, espGold, espSilver = false, false, false, false
local fpsPingEnabled, antiKickEnabled = false, false
local moneyTickEnabled = false
local moneyTickAmount = 50
local moneyBonus = 0
local walkSpeedTarget = 16
local ESP_RANGE = 5000
local fartEmitter, noclipConn
local espObjects = {}
local moneyHooked = setmetatable({}, {__mode = "k"})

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
    pcall(function()
        localPlayer.Kick = function() end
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
        fps = frameCount; frameCount = 0; lastFpsTime = now
    end
end)

local function getPing()
    local ok, val = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(val) == "number" then return math.floor(val) end
    return 0
end

-- ===== КЛАССИФИКАЦИЯ =====
local ENEMY_KEYWORDS = {
    "zombie","zombi","vampire","werewolf","wolf","bomber","bomb","runner","fast",
    "slow","armored","knight","skeleton","monster","ghoul","mutant","undead","enemy",
    "bandit","boss","brute","walker","crawler",
    "зомби","вампир","оборотень","враг","босс","скелет","бомбер"
}
local BOND_WORDS = {"bond", "облигац"}
local GOLD_BAR_WORDS = {"gold bar","silver bar","goldbar","silverbar","золотой слиток","серебряный слиток"}
local FUEL_WORDS = {"coal","barrel","rope","fuel","gas","canister","newspaper","газет","канистр","уголь","бочк","топлив","верев","верёвк"}
local ORE_EXCLUDE = {"ore", "руда", "рудн"}
local BLOCK_ANCESTOR = {
    "train","loco","locomotive","engine","wagon","cart","поезд","вагон","паровоз",
    "shop","store","market","vendor","trader","магазин","лавк","торгов",
    "weapon","gun","rifle","pistol","shotgun","sword","knife","оружие","пушк","ружь","винтов","пистолет",
    "backpack","character","player","игрок","персонаж"
}
local BUY_WORDS = {"buy", "купить", "purchase", "shop", "store", "магазин", "прода"}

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

local function isBuyPrompt(prompt)
    if not prompt then return false end
    local txt = ((prompt.ObjectText or "") .. " " .. (prompt.ActionText or "")):lower()
    for _, k in ipairs(BUY_WORDS) do
        if txt:find(k, 1, true) then return true end
    end
    return false
end

local function hasBlockedAncestor(obj)
    local cur = obj
    for _ = 1, 7 do
        if not cur or cur == workspace then break end
        if cur:IsA("Tool") then return true end
        local name = (cur.Name or ""):lower()
        for _, k in ipairs(BLOCK_ANCESTOR) do
            if name:find(k, 1, true) then return true end
        end
        if cur:IsA("Model") then
            if cur:FindFirstChildWhichIsA("VehicleSeat", true) then return true end
            if cur:FindFirstChildWhichIsA("Tool", true) then return true end
        end
        cur = cur.Parent
    end
    return false
end

local function classifyText(text)
    if not text or text == "" then return nil end
    local l = text:lower()
    if hasAny(l, ORE_EXCLUDE) then return nil end
    if hasAny(l, BOND_WORDS) then return "bond" end
    if hasAny(l, GOLD_BAR_WORDS) then
        if l:find("gold", 1, true) or l:find("золот", 1, true) then return "gold" end
        return "silver"
    end
    if hasAny(l, FUEL_WORDS) then return "fuel" end
    if hasAny(l, {"gold", "золот"}) then return "gold" end
    if hasAny(l, {"silver", "сереб"}) then return "silver" end
    return nil
end

local function classifyObjectFast(obj)
    if not obj or not obj.Parent then return nil end
    if hasBlockedAncestor(obj) then return nil end
    if obj:GetAttribute("Price") or obj:GetAttribute("Cost") or obj:GetAttribute("price") or obj:GetAttribute("cost") then
        return nil
    end
    if obj:IsA("ProximityPrompt") then
        if isBuyPrompt(obj) then return nil end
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
        if isBuyPrompt(prompt) then return nil end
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

local function isSafeTarget(obj)
    if not obj or not obj.Parent then return false end
    if hasBlockedAncestor(obj) then return false end
    if obj:IsA("Tool") then return false end
    if obj:IsA("Model") then
        if obj:FindFirstChildWhichIsA("VehicleSeat", true) then return false end
        if obj:FindFirstChildWhichIsA("Tool", true) then return false end
        if obj:FindFirstChildOfClass("Humanoid") then return false end
        local count = 0
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") then
                count += 1
                if d.AssemblyMass and d.AssemblyMass > 100 then return false end
                if count > 10 then return false end
            end
        end
        local ok, size = pcall(function() return obj:GetExtentsSize() end)
        if ok and size and size.Magnitude > 22 then return false end
    elseif obj:IsA("BasePart") then
        if obj.AssemblyMass and obj.AssemblyMass > 100 then return false end
    end
    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt and isBuyPrompt(prompt) then return false end
    return true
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

-- ===== ПОДБОР =====
local PICKUP_DIRECTIONS = {
    Vector3.new(4, 0, 0),
    Vector3.new(-4, 0, 0),
    Vector3.new(0, 0, 4),
    Vector3.new(0, 0, -4),
}

-- ВАЖНО: GetDescendants, а не GetChildren! Промпты лежат внутри модели
local function firePrompts(obj)
    local targets = {obj}
    local cur = obj.Parent
    for i = 1, 2 do
        if cur then table.insert(targets, cur); cur = cur.Parent end
    end
    for _, t in ipairs(targets) do
        for _, d in ipairs(t:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                if not isBuyPrompt(d) then
                    pcall(function()
                        if fireproximityprompt then
                            fireproximityprompt(d)
                        end
                    end)
                    -- Fallback: если у промпта есть HoldDuration — жмём с удержанием
                    pcall(function()
                        if d.HoldDuration and d.HoldDuration > 0.05 then
                            d:InputHoldBegin()
                            task.wait(math.min(d.HoldDuration, 0.5) + 0.05)
                            d:InputHoldEnd()
                        end
                    end)
                end
            elseif d:IsA("ClickDetector") then
                pcall(function() fireclickdetector(d) end)
            end
        end
    end
end

local function tryPickupObject(obj, hrp)
    if not obj or not obj.Parent then return end
    if not isSafeTarget(obj) then return end
    local pos = getPos(obj)
    if not pos then return end
    pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
    pcall(function() hrp.AssemblyAngularVelocity = Vector3.zero end)
    local parts = getPartsList(obj)
    for _, dir in ipairs(PICKUP_DIRECTIONS) do
        if not obj.Parent then return end
        pcall(function() hrp.CFrame = CFrame.new(pos + dir) end)
        task.wait(0.035)
        pcall(function() hrp.CFrame = CFrame.new(pos) end)
        task.wait(0.035)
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
                if target and not seen[target] and not isTooBig(target) and isSafeTarget(target) then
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

-- ===== ДЮП (БЕЗОПАСНЫЙ) =====
local PULL = {
    valuable = false,
    fuel = false,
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

local function matchesPullKind(kind)
    if PULL.valuable and (kind == "gold" or kind == "silver") then return true end
    if PULL.fuel and kind == "fuel" then return true end
    return false
end

local function refreshIngots()
    ingotCache = {}
    local seen = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("ProximityPrompt") or obj:IsA("TextLabel")) and obj.Parent then
            local kind = classifyObjectFast(obj)
            if kind and matchesPullKind(kind) then
                local target = resolveTarget(obj)
                if target and not seen[target] and not isTooBig(target) and isSafeTarget(target) then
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

-- ВАЖНО: НЕ ставим CanCollide=false — иначе касание не срабатывает
local function moveObjectTo(entry, targetCFrame)
    local obj = entry.obj
    if not obj or not obj.Parent then return end
    if not isSafeTarget(obj) then return end
    local parts = entry.parts
    if not parts or #parts == 0 then return end

    if obj:IsA("Model") then
        pcall(function()
            for _, p in ipairs(parts) do
                if p.Anchored then p.Anchored = false end
            end
            obj:PivotTo(targetCFrame)
        end)
    else
        local p = parts[1]
        if p then
            pcall(function()
                if p.Anchored then p.Anchored = false end
                p.CFrame = targetCFrame
            end)
        end
    end
end

local function interactEntry(entry, hrp)
    local obj = entry.obj
    if not obj or not obj.Parent then return end
    if not isSafeTarget(obj) then return end
    local now = tick()
    local last = lastInteract[obj]
    if last and now - last < 0.3 then return end
    lastInteract[obj] = now
    firePrompts(obj)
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
    if not PULL.valuable and not PULL.fuel then return end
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
        if obj and obj.Parent and isSafeTarget(obj) then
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
        if dist > 4 and movedNow < PULL.maxPerStep then
            movedNow += 1
            local angle = (PULL.movedCount + movedNow) * 0.9
            local offset = Vector3.new(math.cos(angle) * 3, 1.5, math.sin(angle) * 3)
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
    hl.FillColor = fill; hl.OutlineColor = outline
    hl.FillTransparency = 0.45; hl.OutlineTransparency = 0
    table.insert(espObjects, hl)
    if labelText then
        local part = getTargetPart(adornee)
        if part then
            local b = Instance.new("BillboardGui", menuGui)
            b.Adornee = part; b.Size = UDim2.new(0, 90, 0, 22)
            b.StudsOffset = Vector3.new(0, 2.3, 0); b.AlwaysOnTop = true
            local l = Instance.new("TextLabel", b)
            l.Size = UDim2.new(1,0,1,0); l.BackgroundTransparency = 1
            l.Text = labelText; l.TextColor3 = labelColor or Color3.new(1,1,1)
            l.TextStrokeTransparency = 0; l.Font = Enum.Font.SourceSansBold; l.TextSize = 12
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
                    if target and not seen[target] and not isTooBig(target) and isSafeTarget(target) then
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
            if h.Health < h.MaxHealth then h.Health = h.MaxHealth end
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

-- ===== СКОРОСТЬ (ПОСТОЯННО ДЕРЖИТ) =====
local function setWalkSpeedTarget(v)
    walkSpeedTarget = v
    local h = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = v end
end

RunService.Heartbeat:Connect(function()
    if walkSpeedTarget and walkSpeedTarget ~= 16 then
        local h = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h and h.WalkSpeed ~= walkSpeedTarget then
            h.WalkSpeed = walkSpeedTarget
        end
    end
end)

-- ===== ДИАГНОСТИКА / КОМАНДЫ =====
local consoleOut
local function logConsole(msg)
    if consoleOut then
        consoleOut.Text = (consoleOut.Text == "" and "" or consoleOut.Text .. "\n") .. tostring(msg)
        if #consoleOut.Text > 2000 then
            consoleOut.Text = string.sub(consoleOut.Text, -2000)
        end
    end
    print("[Greed]", msg)
end

-- ===== ТЕЛЕПОРТ (PivotTo + HRP.CFrame + retry) =====
local function teleportChar(dest)
    local char = localPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not char then return false end
    local cf = CFrame.new(dest)
    pcall(function() char:PivotTo(cf) end)
    pcall(function() hrp.CFrame = cf end)
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
    task.wait(0.05)
    if (hrp.Position - dest).Magnitude > 10 then
        -- Retry
        pcall(function() char:PivotTo(cf) end)
        pcall(function() hrp.CFrame = cf end)
    end
    return true
end

local function teleportToCursor()
    local cam = workspace.CurrentCamera
    local char = localPlayer.Character
    if not cam or not char then return end
    local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
    if hit then
        teleportChar(hit.Position + Vector3.new(0, 3, 0))
        logConsole("ТП на прицел: ок")
    else
        logConsole("ТП на прицел: цель не найдена (наведи прицел на землю/стену)")
    end
end

-- ===== ДЕНЬГИ (накопление) =====
local function isMoneyLabel(lbl)
    if not lbl or not lbl:IsA("TextLabel") then return false end
    local t = lbl.Text
    if not t or t == "" then return false end
    if t:find("%$") and t:find("%d") then return true end
    local names = ((lbl.Name or "") .. " " .. (lbl.Parent and lbl.Parent.Name or "")):lower()
    if (names:find("money") or names:find("cash") or names:find("деньг") or names:find("balance")) and t:find("%d") then
        return true
    end
    return false
end

local function hookMoneyLabel(lbl)
    if moneyHooked[lbl] then return end
    moneyHooked[lbl] = true
    pcall(function()
        if hookmetamethod then
            local old
            old = hookmetamethod(lbl, "__newindex", function(self, prop, value)
                if self == lbl and prop == "Text" and moneyTickEnabled and type(value) == "string" then
                    local numStr = value:match("([%d,%.]+)")
                    if numStr then
                        local num = tonumber(numStr:gsub(",", ""))
                        if num then
                            local newNum = num + moneyBonus
                            value = value:gsub(numStr, tostring(newNum), 1)
                        end
                    end
                end
                return old(self, prop, value)
            end)
        end
    end)
end

local function refreshMoneyLabels()
    local pg = localPlayer:FindFirstChild("PlayerGui")
    if not pg then return end
    local found = 0
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextLabel") and isMoneyLabel(d) then
            hookMoneyLabel(d)
            found += 1
        end
    end
    return found
end

local function toggleMoneyTick(s)
    moneyTickEnabled = s
    if s then
        moneyBonus = 0
        local n = refreshMoneyLabels()
        logConsole("Деньги тикер ВКЛ. Меток: " .. (n or 0) .. " (+" .. moneyTickAmount .. "/сек)")
    end
end

task.spawn(function()
    while true do
        task.wait(1)
        if moneyTickEnabled then
            moneyBonus += moneyTickAmount
        end
    end
end)

local function runDiagnostic()
    logConsole("=== ДИАГНОСТИКА ===")
    logConsole("StreamingEnabled: " .. tostring(workspace.StreamingEnabled))
    local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        local found = 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                local p = d:FindFirstAncestorOfClass("Model") or d.Parent
                local pos = p and getPos(p)
                if pos and (pos - hrp.Position).Magnitude < 200 then
                    logConsole("PROMPT | "..tostring(d.ObjectText).." | "..tostring(d.ActionText).." | Parent: "..tostring(d.Parent and d.Parent.Name))
                    found += 1
                end
            elseif d:IsA("TextLabel") and d.Text ~= "" then
                local anc = d:FindFirstAncestorOfClass("BillboardGui") or d:FindFirstAncestorOfClass("Model")
                local pos = anc and getPos(anc)
                if pos and (pos - hrp.Position).Magnitude < 200 then
                    logConsole("LABEL | "..d.Text.." | Ancestor: "..tostring(anc and anc.Name))
                    found += 1
                end
            end
        end
        logConsole("Найдено рядом: " .. found)
    end
    logConsole("=== КОНЕЦ ===")
end

local ALL_COMMANDS = {
    "скорость N / walkspeed N — скорость 12-200",
    "телепорт Ник / teleport Ник — ТП к игроку",
    "тпприцел / tpcursor — ТП в точку под прицелом",
    "деньги / moneytick — тикер денег вкл/выкл",
    "деньгисумма N / moneytickamount N — сумма тика",
    "дым / fart — вкл/выкл дым",
    "ноклип / noclip — вкл/выкл noclip",
    "бессмертие / god — вкл/выкл бессмертие",
    "ценный / valuable — ценный дюп вкл/выкл",
    "топливо / fuel — топливный дюп вкл/выкл",
    "дюпрадиус N / duperadius N — радиус дюпа",
    "радиус N — радиус автофарма Bond",
    "еспдальность N / esprange N — дальность ESP",
    "фарм / autofarm — автофарм Bond вкл/выкл",
    "скан / scan — найти Bond",
    "сканслитков / scanningots — найти слитки",
    "скантоплива / scanfuel — найти топливо",
    "диагностика / диаг / diag — диагностика рядом",
    "очиститьвизит / clearvisit — сбросить пропуски Bond",
    "команды / help / список — показать этот список",
    "стоп / panic — выключить все функции",
}

local function showCommandsList()
    logConsole("=== СПИСОК КОМАНД ===")
    for _, line in ipairs(ALL_COMMANDS) do
        logConsole(line)
    end
    logConsole("=== КОНЕЦ ===")
end

local function panicStop()
    toggleFartSmoke(false)
    toggleNoclip(false)
    toggleImmortality(false)
    PULL.valuable = false
    PULL.fuel = false
    AF.enabled = false
    espEnemies, espBonds, espGold, espSilver = false, false, false, false
    clearESP()
    toggleMoneyTick(false)
    setWalkSpeedTarget(16)
    logConsole("PANIC: все функции выключены")
end

-- ============================================================
--  ВКЛАДКА 1: ДЮП И ФАРМ
-- ============================================================
local CF_W = MAIN_W - SIDE_W - 8
local xL = 4
local halfW = math.floor(CF_W / 2) - 4

local btnValuable = makeBtn(panelFarm, "Ценный дюп: ВЫКЛ", xL, 6, CF_W - 8, 24)
local btnFuel = makeBtn(panelFarm, "Топливный дюп: ВЫКЛ", xL, 32, CF_W - 8, 24)
local btnAutoFarm = makeBtn(panelFarm, "Автофарм облигаций: ВЫКЛ", xL, 58, CF_W - 8, 24)

local dupRadiusLabel = Instance.new("TextLabel", panelFarm)
dupRadiusLabel.Size = UDim2.new(0, CF_W - 8, 0, 18)
dupRadiusLabel.Position = UDim2.new(0, xL, 0, 90)
dupRadiusLabel.BackgroundTransparency = 1
dupRadiusLabel.Font = Enum.Font.SourceSansBold
dupRadiusLabel.TextSize = 12
dupRadiusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
dupRadiusLabel.TextXAlignment = Enum.TextXAlignment.Left
dupRadiusLabel.Text = "Расстояние дюпа: " .. PULL.radius

local DUP_RADII = {1000, 10000, 50000, 100000, 250000, 410000, 740000}
local dupBtns = {}
local function refreshDupButtons()
    dupRadiusLabel.Text = "Расстояние дюпа: " .. PULL.radius
    for i, b in ipairs(dupBtns) do
        setBtnStyle(b, PULL.radius == DUP_RADII[i])
    end
end

for i, r in ipairs(DUP_RADII) do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local b = makeBtn(panelFarm, tostring(r), xL + col * (halfW + 4), 112 + row * 24, halfW, 20)
    b.TextSize = 10
    b.MouseButton1Click:Connect(function()
        PULL.radius = r
        refreshDupButtons()
        refreshIngots()
    end)
    table.insert(dupBtns, b)
end
refreshDupButtons()

btnValuable.MouseButton1Click:Connect(function()
    PULL.valuable = not PULL.valuable
    btnValuable.Text = "Ценный дюп: " .. (PULL.valuable and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnValuable, PULL.valuable)
    if PULL.valuable then refreshIngots() end
end)

btnFuel.MouseButton1Click:Connect(function()
    PULL.fuel = not PULL.fuel
    btnFuel.Text = "Топливный дюп: " .. (PULL.fuel and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnFuel, PULL.fuel)
    if PULL.fuel then refreshIngots() end
end)

btnAutoFarm.MouseButton1Click:Connect(function()
    AF.enabled = not AF.enabled
    btnAutoFarm.Text = "Автофарм облигаций: " .. (AF.enabled and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnAutoFarm, AF.enabled)
    if AF.enabled then visitedPositions = {}; refreshBonds() end
end)

-- ============================================================
--  ВКЛАДКА 2: ИГРОК
-- ============================================================
local pX1, pX2 = 4, 4 + halfW + 4
local pY = 6

local btnNoclip = makeBtn(panelPlayer, "Noclip: ВЫКЛ", pX1, pY, halfW, 23)
local btnImmortal = makeBtn(panelPlayer, "Бессмертие: ВЫКЛ", pX2, pY, halfW, 23); pY += 26

local btnFart = makeBtn(panelPlayer, "Дым: ВЫКЛ", pX1, pY, halfW, 23)
local btnESP = makeBtn(panelPlayer, "ESP: ВЫКЛ", pX2, pY, halfW, 23); pY += 26

local spdLabel = Instance.new("TextLabel", panelPlayer)
spdLabel.Size = UDim2.new(0, halfW, 0, 23)
spdLabel.Position = UDim2.new(0, pX1, 0, pY)
spdLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
spdLabel.BorderSizePixel = 0
spdLabel.Font = Enum.Font.SourceSansBold
spdLabel.TextSize = 11
spdLabel.TextColor3 = Color3.new(1,1,1)
spdLabel.Text = "Скорость: 16"
Instance.new("UICorner", spdLabel).CornerRadius = UDim.new(0, 6)

local spdBox = Instance.new("TextBox", panelPlayer)
spdBox.Size = UDim2.new(0, halfW, 0, 23)
spdBox.Position = UDim2.new(0, pX2, 0, pY)
spdBox.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
spdBox.BorderSizePixel = 0
spdBox.PlaceholderText = "12-200"
spdBox.Text = ""
spdBox.Font = Enum.Font.SourceSans
spdBox.TextSize = 11
spdBox.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", spdBox).CornerRadius = UDim.new(0, 6)
pY += 26

-- Применяем при любом FocusLost (без проверки на Enter)
spdBox.FocusLost:Connect(function(ep)
    local val = tonumber(spdBox.Text)
    if val then
        val = math.clamp(math.floor(val), 12, 200)
        setWalkSpeedTarget(val)
        spdLabel.Text = "Скорость: " .. val
        spdBox.Text = ""
    else
        spdBox.Text = ""
    end
end)

local btnTPCursor = makeBtn(panelPlayer, "ТП на прицел", pX1, pY, halfW, 23)
local btnMoneyTick = makeBtn(panelPlayer, "Деньги +: ВЫКЛ", pX2, pY, halfW, 23)
pY += 26

btnTPCursor.MouseButton1Click:Connect(function()
    teleportToCursor()
end)

btnMoneyTick.MouseButton1Click:Connect(function()
    local newState = not moneyTickEnabled
    toggleMoneyTick(newState)
    btnMoneyTick.Text = "Деньги +: " .. (newState and ("ВКЛ +" .. moneyTickAmount) or "ВЫКЛ")
    setBtnStyle(btnMoneyTick, newState)
end)

local espGrid = Instance.new("Frame", panelPlayer)
espGrid.Size = UDim2.new(0, halfW * 2 + 4, 0, 52)
espGrid.Position = UDim2.new(0, pX1, 0, pY)
espGrid.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
espGrid.BorderSizePixel = 0
espGrid.Visible = false
Instance.new("UICorner", espGrid).CornerRadius = UDim.new(0, 6)

local egW = math.floor((halfW * 2) / 2) - 4
local espB1 = makeBtn(espGrid, "Враги: ВЫКЛ", 3, 3, egW, 20)
local espB2 = makeBtn(espGrid, "Бонды: ВЫКЛ", egW + 6, 3, egW, 20)
local espB3 = makeBtn(espGrid, "Золото: ВЫКЛ", 3, 26, egW, 20)
local espB4 = makeBtn(espGrid, "Серебро: ВЫКЛ", egW + 6, 26, egW, 20)
espB1.TextSize, espB2.TextSize, espB3.TextSize, espB4.TextSize = 10, 10, 10, 10

local function refreshESPButtons()
    espB1.Text = "Враги: " .. (espEnemies and "ВКЛ" or "ВЫКЛ"); setBtnStyle(espB1, espEnemies)
    espB2.Text = "Бонды: " .. (espBonds and "ВКЛ" or "ВЫКЛ"); setBtnStyle(espB2, espBonds)
    espB3.Text = "Золото: " .. (espGold and "ВКЛ" or "ВЫКЛ"); setBtnStyle(espB3, espGold)
    espB4.Text = "Серебро: " .. (espSilver and "ВКЛ" or "ВЫКЛ"); setBtnStyle(espB4, espSilver)
    btnESP.Text = "ESP: " .. (anyESPActive() and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnESP, anyESPActive())
end

espB1.MouseButton1Click:Connect(function() espEnemies = not espEnemies; refreshESPButtons(); updateESP() end)
espB2.MouseButton1Click:Connect(function() espBonds = not espBonds; refreshESPButtons(); updateESP() end)
espB3.MouseButton1Click:Connect(function() espGold = not espGold; refreshESPButtons(); updateESP() end)
espB4.MouseButton1Click:Connect(function() espSilver = not espSilver; refreshESPButtons(); updateESP() end)

btnESP.MouseButton1Click:Connect(function()
    espGrid.Visible = not espGrid.Visible
end)

btnNoclip.MouseButton1Click:Connect(function()
    toggleNoclip(not noclipEnabled)
    btnNoclip.Text = "Noclip: " .. (noclipEnabled and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnNoclip, noclipEnabled)
end)

btnImmortal.MouseButton1Click:Connect(function()
    toggleImmortality(not immortalityEnabled)
    btnImmortal.Text = "Бессмертие: " .. (immortalityEnabled and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnImmortal, immortalityEnabled)
end)

btnFart.MouseButton1Click:Connect(function()
    toggleFartSmoke(not fartSmokeEnabled)
    btnFart.Text = "Дым: " .. (fartSmokeEnabled and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnFart, fartSmokeEnabled)
end)

-- ============================================================
--  ВКЛАДКА 3: КОНСОЛЬ
-- ============================================================
consoleOut = Instance.new("TextBox", panelConsole)
consoleOut.Size = UDim2.new(1, -8, 1, -64)
consoleOut.Position = UDim2.new(0, 4, 0, 4)
consoleOut.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
consoleOut.BorderSizePixel = 0
consoleOut.Text = "Консоль готова. Введите команду или нажмите «Список команд»."
consoleOut.TextColor3 = Color3.fromRGB(120, 255, 140)
consoleOut.Font = Enum.Font.Code
consoleOut.TextSize = 10
consoleOut.TextWrapped = true
consoleOut.TextXAlignment = Enum.TextXAlignment.Left
consoleOut.TextYAlignment = Enum.TextYAlignment.Top
consoleOut.TextEditable = false
consoleOut.ClearTextOnFocus = false
consoleOut.Active = true
Instance.new("UICorner", consoleOut).CornerRadius = UDim.new(0, 6)

local cmdClearBtn = makeBtn(panelConsole, "Очистить", 4, 0, 70, 24)
cmdClearBtn.Position = UDim2.new(0, 4, 1, -50)
cmdClearBtn.TextSize = 10

local cmdBox = Instance.new("TextBox", panelConsole)
cmdBox.Size = UDim2.new(1, -134, 0, 24)
cmdBox.Position = UDim2.new(0, 78, 1, -50)
cmdBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
cmdBox.BorderSizePixel = 0
cmdBox.PlaceholderText = "Команда..."
cmdBox.ClearTextOnFocus = false
cmdBox.Text = ""
cmdBox.Font = Enum.Font.Code
cmdBox.TextSize = 11
cmdBox.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", cmdBox).CornerRadius = UDim.new(0, 6)

local cmdRunBtn = makeBtn(panelConsole, "OK", 0, 0, 44, 24)
cmdRunBtn.Position = UDim2.new(0, CF_W - 48, 1, -50)
cmdRunBtn.BackgroundColor3 = Color3.fromRGB(40, 145, 75)

local cmdListBtn = makeBtn(panelConsole, "Список команд", 4, 0, CF_W - 8, 20)
cmdListBtn.Position = UDim2.new(0, 4, 1, -24)
cmdListBtn.TextSize = 10

local function processCommand(raw)
    local args = {}
    for w in raw:gmatch("%S+") do table.insert(args, w) end
    local cmd = args[1] and args[1]:lower() or ""
    logConsole("> " .. raw)

    if (cmd == "скорость" or cmd == "walkspeed") and args[2] then
        local sp = tonumber(args[2])
        if sp then
            sp = math.clamp(math.floor(sp), 12, 200)
            setWalkSpeedTarget(sp)
            spdLabel.Text = "Скорость: " .. sp
            logConsole("Скорость: " .. sp)
        else logConsole("Ошибка скорости") end
    elseif (cmd == "телепорт" or cmd == "teleport") and args[2] then
        local tn = args[2]; local tp = Players:FindFirstChild(tn)
        if not tp then for _, p in ipairs(Players:GetPlayers()) do if p.Name:lower():sub(1,#tn) == tn:lower() then tp = p; break end end end
        if tp and tp.Character and tp.Character:FindFirstChild("HumanoidRootPart") then
            local dest = (tp.Character.HumanoidRootPart.CFrame * CFrame.new(0, 3, 0)).Position
            teleportChar(dest)
            logConsole("ТП к " .. tp.Name)
        else logConsole("Игрок не найден") end
    elseif cmd == "тпприцел" or cmd == "tpcursor" then
        teleportToCursor()
    elseif cmd == "деньги" or cmd == "moneytick" then
        local newState = not moneyTickEnabled
        toggleMoneyTick(newState)
        btnMoneyTick.Text = "Деньги +: " .. (newState and ("ВКЛ +" .. moneyTickAmount) or "ВЫКЛ")
        setBtnStyle(btnMoneyTick, newState)
        logConsole("Деньги тикер: " .. (newState and "ВКЛ" or "ВЫКЛ"))
    elseif (cmd == "деньгисумма" or cmd == "moneytickamount") and args[2] then
        local n = tonumber(args[2])
        if n then moneyTickAmount = math.floor(n); logConsole("Сумма тика: " .. moneyTickAmount) else logConsole("Ошибка") end
    elseif cmd == "дым" or cmd == "fart" then
        toggleFartSmoke(not fartSmokeEnabled); btnFart.Text = "Дым: "..(fartSmokeEnabled and "ВКЛ" or "ВЫКЛ"); setBtnStyle(btnFart, fartSmokeEnabled)
        logConsole("Дым: "..(fartSmokeEnabled and "ВКЛ" or "ВЫКЛ"))
    elseif cmd == "ноклип" or cmd == "noclip" then
        toggleNoclip(not noclipEnabled); btnNoclip.Text = "Noclip: "..(noclipEnabled and "ВКЛ" or "ВЫКЛ"); setBtnStyle(btnNoclip, noclipEnabled)
        logConsole("Noclip: "..(noclipEnabled and "ВКЛ" or "ВЫКЛ"))
    elseif cmd == "бессмертие" or cmd == "god" then
        toggleImmortality(not immortalityEnabled); btnImmortal.Text = "Бессмертие: "..(immortalityEnabled and "ВКЛ" or "ВЫКЛ"); setBtnStyle(btnImmortal, immortalityEnabled)
        logConsole("Бессмертие: "..(immortalityEnabled and "ВКЛ" or "ВЫКЛ"))
    elseif cmd == "ценный" or cmd == "valuable" then
        PULL.valuable = not PULL.valuable; btnValuable.Text = "Ценный дюп: "..(PULL.valuable and "ВКЛ" or "ВЫКЛ"); setBtnStyle(btnValuable, PULL.valuable)
        if PULL.valuable then refreshIngots() end
        logConsole("Ценный дюп: "..(PULL.valuable and "ВКЛ" or "ВЫКЛ"))
    elseif cmd == "топливо" or cmd == "fuel" then
        PULL.fuel = not PULL.fuel; btnFuel.Text = "Топливный дюп: "..(PULL.fuel and "ВКЛ" or "ВЫКЛ"); setBtnStyle(btnFuel, PULL.fuel)
        if PULL.fuel then refreshIngots() end
        logConsole("Топливный дюп: "..(PULL.fuel and "ВКЛ" or "ВЫКЛ"))
    elseif (cmd == "дюпрадиус" or cmd == "duperadius") and args[2] then
        local r = tonumber(args[2])
        if r then PULL.radius = r; refreshDupButtons(); refreshIngots(); logConsole("Радиус дюпа: "..r) else logConsole("Ошибка") end
    elseif cmd == "радиус" and args[2] then
        AF.radius = tonumber(args[2]) or AF.radius; logConsole("Радиус Bond: "..AF.radius)
    elseif (cmd == "еспдальность" or cmd == "esprange") and args[2] then
        ESP_RANGE = tonumber(args[2]) or ESP_RANGE; logConsole("ESP дальность: "..ESP_RANGE)
    elseif cmd == "фарм" or cmd == "autofarm" then
        AF.enabled = not AF.enabled; btnAutoFarm.Text = "Автофарм облигаций: "..(AF.enabled and "ВКЛ" or "ВЫКЛ"); setBtnStyle(btnAutoFarm, AF.enabled)
        if AF.enabled then visitedPositions = {}; refreshBonds() end
        logConsole("Фарм Bond: "..(AF.enabled and "ВКЛ" or "ВЫКЛ"))
    elseif cmd == "скан" or cmd == "scan" then
        refreshBonds(); logConsole("Bond найдено: "..AF.bondCount)
    elseif cmd == "сканслитков" or cmd == "scaningots" then
        refreshIngots(); logConsole("Целей дюпа: "..#ingotCache)
    elseif cmd == "скантоплива" or cmd == "scanfuel" then
        refreshIngots(); logConsole("Топлива/слитков в кэше: "..#ingotCache)
    elseif cmd == "диагностика" or cmd == "диаг" or cmd == "diag" then
        runDiagnostic()
    elseif cmd == "очиститьвизит" or cmd == "clearvisit" then
        visitedPositions = {}; logConsole("Визиты очищены")
    elseif cmd == "команды" or cmd == "help" or cmd == "список" or cmd == "помощь" then
        showCommandsList()
    elseif cmd == "стоп" or cmd == "panic" then
        panicStop()
    else
        logConsole("Неизвестная команда. Напишите: команды")
    end
end

cmdRunBtn.MouseButton1Click:Connect(function()
    if cmdBox.Text ~= "" then
        processCommand(cmdBox.Text)
        cmdBox.Text = ""
    end
end)

cmdBox.FocusLost:Connect(function(ep)
    if not ep then return end
    if cmdBox.Text ~= "" then
        processCommand(cmdBox.Text)
        cmdBox.Text = ""
    end
end)

cmdListBtn.MouseButton1Click:Connect(showCommandsList)

cmdClearBtn.MouseButton1Click:Connect(function()
    consoleOut.Text = ""
end)

-- ===== ШЕСТЕРЁНКА =====
gearPanel = Instance.new("Frame", menuGui)
gearPanel.Size = UDim2.new(0, 140, 0, 82)
gearPanel.Position = UDim2.new(0, MAIN_W + 16, 0, 35)
gearPanel.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
gearPanel.BorderSizePixel = 0
gearPanel.Visible = false
Instance.new("UICorner", gearPanel).CornerRadius = UDim.new(0, 8)
makeDraggable(gearPanel)

local gearTitle = Instance.new("TextLabel", gearPanel)
gearTitle.Size = UDim2.new(1, 0, 0, 18)
gearTitle.Position = UDim2.new(0, 6, 0, 2)
gearTitle.BackgroundTransparency = 1
gearTitle.Font = Enum.Font.SourceSansBold
gearTitle.TextSize = 12
gearTitle.TextColor3 = Color3.new(1,1,1)
gearTitle.Text = "Настройки"

local btnFpsPing = makeBtn(gearPanel, "ФПС/Пинг: ВЫКЛ", 4, 22, 132, 22)
local btnAntiKick = makeBtn(gearPanel, "Антикик: ВЫКЛ", 4, 48, 132, 22)

gearBtn.MouseButton1Click:Connect(function()
    gearPanel.Visible = not gearPanel.Visible
end)

infoBox = Instance.new("Frame", menuGui)
infoBox.Size = UDim2.new(0, 135, 0, 24)
infoBox.Position = UDim2.new(1, -145, 0, 10)
infoBox.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
infoBox.BackgroundTransparency = 0.2
infoBox.BorderSizePixel = 0
infoBox.Active = true
infoBox.Visible = false
Instance.new("UICorner", infoBox).CornerRadius = UDim.new(0, 7)
makeDraggable(infoBox)

local infoLabel2 = Instance.new("TextLabel", infoBox)
infoLabel2.Size = UDim2.new(1, -6, 1, -2)
infoLabel2.Position = UDim2.new(0, 3, 0, 1)
infoLabel2.BackgroundTransparency = 1
infoLabel2.Text = "FPS: -- | Ping: -- ms"
infoLabel2.Font = Enum.Font.SourceSansBold
infoLabel2.TextSize = 12
infoLabel2.TextColor3 = Color3.fromRGB(255, 255, 255)

task.spawn(function()
    while true do
        task.wait(0.5)
        if fpsPingEnabled then
            infoLabel2.Text = "FPS: "..fps.." | Ping: "..getPing().." ms"
        end
    end
end)

btnFpsPing.MouseButton1Click:Connect(function()
    fpsPingEnabled = not fpsPingEnabled
    btnFpsPing.Text = "ФПС/Пинг: " .. (fpsPingEnabled and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnFpsPing, fpsPingEnabled)
    infoBox.Visible = fpsPingEnabled
end)

btnAntiKick.MouseButton1Click:Connect(function()
    antiKickEnabled = not antiKickEnabled
    btnAntiKick.Text = "Антикик: " .. (antiKickEnabled and "ВКЛ" or "ВЫКЛ")
    setBtnStyle(btnAntiKick, antiKickEnabled)
    if antiKickEnabled then installAntiKick() end
end)

-- ===== РЕСПАВН =====
localPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart", 5); task.wait(0.2)
    if noclipEnabled then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    if fartSmokeEnabled then toggleFartSmoke(true) end
    if immortalityEnabled then toggleImmortality(true) end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not keyAccepted then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        if menuOpen then closeMenu() else openMenu() end
    end
end)

tabs[1].btn.MouseButton1Click:Fire()

if keyAccepted then
    blur.Enabled = false; passwordScreen:Destroy(); openMenu()
end

print("[Greed] v21 загружен. Пароль: pizza.")
