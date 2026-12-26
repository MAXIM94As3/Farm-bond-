-- ============================================================
--  SOFT20.lua v5 | 99 НОЧЕЙ В ЛЕСУ
--  Вкладки: 1.ИГРОК | 2.ДЮП | 3.ФАРМ
--  + Появление детей (Dino/Kraken/Squid/Koala Kid) к костру
-- ============================================================
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Stats = game:GetService("Stats")
local WS = game:GetService("Workspace")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

for _, n in ipairs({"Soft20Gui", "Snow20Gui"}) do
    local o = PG:FindFirstChild(n)
    if o then o:Destroy() end
end

local C = {
    BG = Color3.fromRGB(0,0,0),
    PANEL = Color3.fromRGB(14,8,10),
    RDARK = Color3.fromRGB(110,15,20),
    RBTN = Color3.fromRGB(180,25,30),
    RACT = Color3.fromRGB(240,50,55),
    W = Color3.fromRGB(255,255,255),
    YEL = Color3.fromRGB(255,220,40),
    RED = Color3.fromRGB(255,35,35),
}

-- СНЕЖИНКИ (35 белых квадратиков)
local snow = Instance.new("ScreenGui", PG)
snow.Name = "Snow20Gui"; snow.ResetOnSpawn = false
snow.IgnoreGuiInset = true; snow.DisplayOrder = 0
local flakes = {}
for i = 1, 35 do
    local f = Instance.new("Frame", snow)
    local s = math.random(2,4)
    f.Size = UDim2.new(0,s,0,s); f.BackgroundColor3 = C.W
    f.BorderSizePixel = 0; f.BackgroundTransparency = math.random(15,45)/100
    f.Position = UDim2.new(math.random(),0,-0.05,0)
    flakes[i] = {f=f, v=math.random(55,110)/100, dx=math.random(-14,14)/100}
end
RS.RenderStepped:Connect(function(dt)
    for _, s in ipairs(flakes) do
        local p = s.f.Position
        local y = p.Y.Scale + s.v*dt
        local x = p.X.Scale + s.dx*dt
        if y > 1.05 then y = -0.05; x = math.random() end
        if x > 1.05 then x = 0 elseif x < -0.05 then x = 1 end
        s.f.Position = UDim2.new(x,0,y,0)
    end
end)

-- ДРАГ
local function drag(fr, h)
    local t = h or fr
    local dn, di, ds, sp
    t.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dn = true; ds = i.Position; sp = fr.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dn = false end
            end)
        end
    end)
    t.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            di = i
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if i == di and dn then
            local d = i.Position - ds
            fr.Position = UDim2.new(sp.X.Scale, sp.X.Offset+d.X, sp.Y.Scale, sp.Y.Offset+d.Y)
        end
    end)
end

-- МЕНЮ
local mGui = Instance.new("ScreenGui", PG)
mGui.Name = "Soft20Gui"; mGui.ResetOnSpawn = false; mGui.DisplayOrder = 10

local mFrame = Instance.new("Frame", mGui)
mFrame.Size = UDim2.new(0,325,0,355); mFrame.Position = UDim2.new(0,10,0,40)
mFrame.BackgroundColor3 = C.BG; mFrame.BorderSizePixel = 0; mFrame.Active = true
Instance.new("UICorner", mFrame).CornerRadius = UDim.new(0,12)
local mst = Instance.new("UIStroke", mFrame); mst.Color = C.W; mst.Thickness = 1.5

local top = Instance.new("Frame", mFrame)
top.Size = UDim2.new(1,0,0,30); top.BackgroundColor3 = C.RDARK; top.BorderSizePixel = 0
Instance.new("UICorner", top).CornerRadius = UDim.new(0,12)
drag(mFrame, top)

local title = Instance.new("TextLabel", top)
title.Size = UDim2.new(1,-70,1,0); title.Position = UDim2.new(0,10,0,0)
title.BackgroundTransparency = 1; title.Text = "SOFT20 v5 | 99 НОЧЕЙ"
title.Font = Enum.Font.SourceSansBold; title.TextSize = 13; title.TextColor3 = C.W
title.TextXAlignment = Enum.TextXAlignment.Left

local gearBtn = Instance.new("TextButton", top)
gearBtn.Size = UDim2.new(0,22,0,22); gearBtn.Position = UDim2.new(1,-50,0,4)
gearBtn.BackgroundColor3 = C.RBTN; gearBtn.BorderSizePixel = 0; gearBtn.Text = "⚙"
gearBtn.Font = Enum.Font.SourceSansBold; gearBtn.TextSize = 14; gearBtn.TextColor3 = C.W
Instance.new("UICorner", gearBtn).CornerRadius = UDim.new(0,6)

local clBtn = Instance.new("TextButton", top)
clBtn.Size = UDim2.new(0,22,0,22); clBtn.Position = UDim2.new(1,-25,0,4)
clBtn.BackgroundColor3 = C.RACT; clBtn.BorderSizePixel = 0; clBtn.Text = "✕"
clBtn.Font = Enum.Font.SourceSansBold; clBtn.TextSize = 13; clBtn.TextColor3 = C.W
Instance.new("UICorner", clBtn).CornerRadius = UDim.new(0,6)

local fBtn = Instance.new("TextButton", mGui)
fBtn.Size = UDim2.new(0,36,0,36); fBtn.Position = UDim2.new(0,10,0.5,-18)
fBtn.BackgroundColor3 = C.RBTN; fBtn.BorderSizePixel = 0; fBtn.Text = "⚡"
fBtn.Font = Enum.Font.SourceSansBold; fBtn.TextSize = 18; fBtn.TextColor3 = C.W
fBtn.Visible = false; fBtn.Active = true
Instance.new("UICorner", fBtn).CornerRadius = UDim.new(0,7)
local fst = Instance.new("UIStroke", fBtn); fst.Color = C.W; fst.Thickness = 1.5
drag(fBtn)

local function openM() mFrame.Visible = true; fBtn.Visible = false end
local function closeM() mFrame.Visible = false; fBtn.Visible = true; if gearP then gearP.Visible = false end end
clBtn.MouseButton1Click:Connect(closeM)
fBtn.MouseButton1Click:Connect(openM)

local SW = 86
local side = Instance.new("Frame", mFrame)
side.Size = UDim2.new(0,SW,1,-30); side.Position = UDim2.new(0,0,0,30)
side.BackgroundColor3 = C.PANEL; side.BorderSizePixel = 0; side.ZIndex = 3

local cont = Instance.new("Frame", mFrame)
cont.Size = UDim2.new(1,-SW,1,-30); cont.Position = UDim2.new(0,SW,0,30)
cont.BackgroundColor3 = C.BG; cont.BorderSizePixel = 0
cont.ClipsDescendants = true; cont.ZIndex = 2

local tabs = {}
local function selTab(id)
    for _, t in ipairs(tabs) do
        local on = (t.id == id)
        t.panel.Visible = on
        t.btn.BackgroundColor3 = on and C.RDARK or C.PANEL
        local ul = t.btn:FindFirstChild("UL")
        if ul then ul.BackgroundTransparency = on and 0 or 0.7 end
    end
end

local function addTab(id, emoji, label)
    local idx = #tabs
    local btn = Instance.new("TextButton", side)
    btn.Size = UDim2.new(1,0,0,86); btn.Position = UDim2.new(0,0,0,idx*86+2)
    btn.BackgroundColor3 = C.PANEL; btn.BorderSizePixel = 0
    btn.AutoButtonColor = false; btn.Text = ""; btn.ZIndex = 4
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)
    local ic = Instance.new("TextLabel", btn)
    ic.Size = UDim2.new(1,0,0,40); ic.Position = UDim2.new(0,0,0,8)
    ic.BackgroundTransparency = 1; ic.Text = emoji
    ic.Font = Enum.Font.SourceSansBold; ic.TextSize = 26; ic.TextColor3 = C.W; ic.ZIndex = 5
    local lb = Instance.new("TextLabel", btn)
    lb.Size = UDim2.new(1,-4,0,26); lb.Position = UDim2.new(0,2,0,52)
    lb.BackgroundTransparency = 1; lb.Text = label
    lb.Font = Enum.Font.SourceSansBold; lb.TextSize = 10; lb.TextColor3 = C.W; lb.ZIndex = 5
    local ul = Instance.new("Frame", btn)
    ul.Name = "UL"; ul.Size = UDim2.new(0.8,0,0,2); ul.Position = UDim2.new(0.1,0,1,-3)
    ul.BackgroundColor3 = C.W; ul.BorderSizePixel = 0; ul.BackgroundTransparency = 0.7; ul.ZIndex = 5
    local panel = Instance.new("Frame", cont)
    panel.Size = UDim2.new(1,0,1,0); panel.BackgroundTransparency = 1
    panel.Visible = false; panel.ZIndex = 3
    table.insert(tabs, {id=id, btn=btn, panel=panel})
    btn.MouseButton1Click:Connect(function() selTab(id) end)
    return panel
end

local pPlayer = addTab("player", "👤", "1. ИГРОК")
local pDupe = addTab("dupe", "📦", "2. ДЮП")
local pFarm = addTab("farm", "🌲", "3. ФАРМ")

local function mkBtn(parent, text, x, y, w, h)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(0,w,0,h or 22); b.Position = UDim2.new(0,x,0,y)
    b.BackgroundColor3 = C.RBTN; b.BorderSizePixel = 0
    b.Font = Enum.Font.SourceSansBold; b.TextSize = 9; b.TextColor3 = C.W
    b.Text = text; b.Active = true; b.ZIndex = 4
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
    local st = Instance.new("UIStroke", b); st.Color = C.W; st.Thickness = 1; st.Transparency = 0.3
    return b
end
local function btnOn(b, on) b.BackgroundColor3 = on and C.RACT or C.RBTN end

local function mkInput(parent, labelTxt, defVal, x, y, w, cb)
    local l = Instance.new("TextLabel", parent)
    l.Size = UDim2.new(0,w,0,22); l.Position = UDim2.new(0,x,0,y)
    l.BackgroundColor3 = C.RDARK; l.BorderSizePixel = 0; l.Text = labelTxt..": "..defVal
    l.Font = Enum.Font.SourceSansBold; l.TextSize = 9; l.TextColor3 = C.W; l.ZIndex = 4
    Instance.new("UICorner", l).CornerRadius = UDim.new(0,6)
    local b = Instance.new("TextBox", parent)
    b.Size = UDim2.new(0,42,0,22); b.Position = UDim2.new(0,x+w+2,0,y)
    b.BackgroundColor3 = C.RBTN; b.BorderSizePixel = 0; b.PlaceholderText = "..."
    b.Text = ""; b.ClearTextOnFocus = false; b.Font = Enum.Font.SourceSansBold
    b.TextSize = 10; b.TextColor3 = C.W; b.ZIndex = 4
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
    b.FocusLost:Connect(function()
        local v = tonumber(b.Text)
        if v then cb(v, l); b.Text = "" end
    end)
end

-- ЛИМИТ: 5 предметов / 3 сек
local RATE_MAX = 5
local RATE_TIME = 3
local rateStart = tick()
local rateCount = 0
local function resetRate()
    local now = tick()
    if now - rateStart >= RATE_TIME then
        rateStart = now
        rateCount = 0
    end
end
local function canTake()
    resetRate()
    if rateCount < RATE_MAX then
        rateCount = rateCount + 1
        return true
    end
    return false
end

-- СОСТОЯНИЕ
local S = {
    noclip=false, fly=false, god=false, espEnt=false, espChest=false,
    speed=16, flySpd=65,
    dupeGun=false, dupeMain=false, dupeGem=false, dupeFood=false, killAnimals=false,
    farmFuel=false, farmScrap=false, farmWoodV2=false,
    kidsDone=false,
    noclipConn=nil, flyVel=nil, flyForce=nil, flyGyro=nil,
    espObjs={}, upH=false, dnH=false
}

-- ПОЛЁТ
local flyU = Instance.new("TextButton", mGui)
flyU.Size = UDim2.new(0,40,0,40); flyU.Position = UDim2.new(1,-90,1,-110)
flyU.BackgroundColor3 = C.RBTN; flyU.BorderSizePixel = 0; flyU.Text = "⬆"
flyU.Font = Enum.Font.SourceSansBold; flyU.TextSize = 20; flyU.TextColor3 = C.W
flyU.Visible = false; Instance.new("UICorner", flyU).CornerRadius = UDim.new(0,20)

local flyD = Instance.new("TextButton", mGui)
flyD.Size = UDim2.new(0,40,0,40); flyD.Position = UDim2.new(1,-90,1,-62)
flyD.BackgroundColor3 = C.RBTN; flyD.BorderSizePixel = 0; flyD.Text = "⬇"
flyD.Font = Enum.Font.SourceSansBold; flyD.TextSize = 20; flyD.TextColor3 = C.W
flyD.Visible = false; Instance.new("UICorner", flyD).CornerRadius = UDim.new(0,20)

flyU.MouseButton1Down:Connect(function() S.upH = true end)
flyU.MouseButton1Up:Connect(function() S.upH = false end)
flyU.MouseLeave:Connect(function() S.upH = false end)
flyD.MouseButton1Down:Connect(function() S.dnH = true end)
flyD.MouseButton1Up:Connect(function() S.dnH = false end)
flyD.MouseLeave:Connect(function() S.dnH = false end)

local controls = nil
pcall(function()
    local pm = require(LP.PlayerScripts:WaitForChild("PlayerModule", 3))
    controls = pm:GetControls()
end)

local function setFly(s)
    local c = LP.Character; if not c then return end
    local rp = c:FindFirstChild("HumanoidRootPart")
    local h = c:FindFirstChildOfClass("Humanoid")
    if not rp or not h then return end
    S.fly = s
    if s then
        flyU.Visible = true; flyD.Visible = true
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        S.flyForce = Instance.new("BodyForce", rp)
        S.flyForce.Force = Vector3.new(0, rp.AssemblyMass*WS.Gravity, 0)
        S.flyVel = Instance.new("BodyVelocity", rp)
        S.flyVel.Velocity = Vector3.new(0,0,0); S.flyVel.MaxForce = Vector3.new(5e4,5e4,5e4)
        S.flyGyro = Instance.new("BodyGyro", rp)
        S.flyGyro.P = 3e3; S.flyGyro.MaxTorque = Vector3.new(0,5e4,0); S.flyGyro.CFrame = rp.CFrame
        h.WalkSpeed = 0
    else
        flyU.Visible = false; flyD.Visible = false
        if S.flyForce then S.flyForce:Destroy(); S.flyForce = nil end
        if S.flyVel then S.flyVel:Destroy(); S.flyVel = nil end
        if S.flyGyro then S.flyGyro:Destroy(); S.flyGyro = nil end
        h.WalkSpeed = S.speed
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end
    end
end

RS.Heartbeat:Connect(function()
    if S.fly and S.flyVel and S.flyGyro then
        local c = LP.Character; if not c then return end
        local rp = c:FindFirstChild("HumanoidRootPart"); if not rp then return end
        if S.flyForce then S.flyForce.Force = Vector3.new(0, rp.AssemblyMass*WS.Gravity, 0) end
        local mv = Vector3.new(0,0,0)
        if controls then
            local ok, v = pcall(function() return controls:GetMoveVector() end)
            if ok and v then mv = v end
        end
        local cam = WS.CurrentCamera
        local wm = cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X,0,mv.Z))
        if wm.Magnitude > 0.05 then wm = wm.Unit * S.flySpd else wm = Vector3.new(0,0,0) end
        local vert = 0
        if S.upH or UIS:IsKeyDown(Enum.KeyCode.Space) then vert = 1
        elseif S.dnH or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vert = -1 end
        S.flyVel.Velocity = wm + Vector3.new(0, vert*45, 0)
        local pos = rp.Position
        local fl = Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)
        if fl.Magnitude < 0.01 then fl = Vector3.new(0,0,-1) end
        S.flyGyro.CFrame = CFrame.lookAt(pos, pos+fl.Unit)
    end
end)

-- NOCLIP
local function setNoclip(s)
    S.noclip = s
    if s then
        if S.noclipConn then return end
        S.noclipConn = RS.Stepped:Connect(function()
            if not S.noclip then return end
            local c = LP.Character; if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    else
        if S.noclipConn then S.noclipConn:Disconnect(); S.noclipConn = nil end
        local c = LP.Character
        if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end
end

-- БЕССМЕРТИЕ
RS.Heartbeat:Connect(function()
    if S.god then
        local c = LP.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then
            h.MaxHealth = math.max(h.MaxHealth, 100)
            h.Health = h.MaxHealth
            h.BreakJointsOnDeath = false
        end
    end
end)

-- ПОИСК
local function low(n) return string.lower(tostring(n)) end
local function hasAny(name, list)
    local l = low(name)
    for _, k in ipairs(list) do
        if l:find(k, 1, true) then return true end
    end
    return false
end

local ENT_WORDS = {"медвед", "bear", "волк", "wolf", "заяц", "зайц", "зайк", "кролик", "rabbit", "bunny"}
local CHEST_WORDS = {"сундук", "chest", "crate", "ящик"}
local GUN_WORDS = {"revolver", "rifle", "shotgun", "револьвер", "винтов", "дробовик", "пистолет", "ружь", "tactical shotgun", "оружие"}
local MAIN_WORDS = {"топор", "axe", "бензопил", "сабля", "нож", "меч", "бита", "молот", "кирка", "pickaxe", "blade", "sword", "knife"}
local GEM_WORDS = {"diamonds", "diamond", "алмаз", "гем", "gem", "кристалл", "изумруд"}
local FOOD_WORDS = {"ягод", "berry", "berries", "мясо", "meat", "стейк", "steak", "ребр", "яблоко", "apple", "морков", "carrot", "кукуруз", "corn", "тыкв", "pumpkin", "чили", "chili", "еда", "food"}

-- ТОПЛИВО → КОСТЁР
local FUEL_WORDS = {"уголь", "coal", "канистра", "canister", "нефтян", "бочка", "barrel", "топлив", "fuel", "бензин", "gasoline", "труп", "corpse", "carcass"}

-- ДЕРЕВО → RECYCLER (V2 без топлива)
local WOOD_RECY_WORDS = {"стул", "chair", "бревно", "полено", "log", "древес", "wood"}

local SCRAP_WORDS = {"болт", "bolt", "листов", "sheet", "облом", "нло", "ufo", "компонент", "вентилятор", "fan", "лом", "scrap", "metal", "металл"}
local RECY_WORDS = {"recycler", "переработ", "grinder", "shredder", "дробил", "станок"}
local CRAFT_WORDS = {"crafting bench", "craftingbench", "верстак"}
local CAMP_WORDS = {"campfire", "костер", "костёр", "firepit", "fire pit", "костровище"}

local STRUCT_SKIP = {
    "house", "дом", "wall", "стен", "door", "двер", "roof", "крыш", "floor", "пол",
    "building", "здан", "shelter", "приют", "bench", "верстак", "recycler", "переработ",
    "campfire", "костер", "костёр", "tent", "палатк", "fence", "забор", "bridge", "мост",
    "stairs", "лестниц", "window", "окн"
}

local function isPlayerOrChar(obj)
    local p = obj
    while p and p ~= WS do
        if p == LP or p == LP.Character then return true end
        local ok = pcall(function() return Players:GetPlayerFromCharacter(p) end)
        if ok and Players:GetPlayerFromCharacter(p) then return true end
        p = p.Parent
    end
    return false
end

local function isStructure(obj)
    local nm = obj.Name
    if hasAny(nm, STRUCT_SKIP) then return true end
    local par = obj.Parent
    if par and par ~= WS and hasAny(par.Name, {"house", "дом", "wall", "стен", "door", "двер", "roof", "крыш", "shelter", "приют", "building", "здан", "tent", "палатк", "fence", "забор"}) then
        return true
    end
    return false
end

local function movedRecently(obj, key, cd)
    local t = obj:GetAttribute(key)
    if t and (tick() - t) < (cd or 4) then return true end
    return false
end
local function markMoved(obj, key)
    pcall(function() obj:SetAttribute(key, tick()) end)
end

-- ОПОЗНАВАНИЕ ДЕТЕЙ: Dino Kid, Kraken Kid, Squid Kid, Koala Kid
local function isKidName(nm)
    local l = low(nm)
    if l:find("kid", 1, true) then
        if l:find("dino", 1, true) or l:find("kraken", 1, true)
            or l:find("squid", 1, true) or l:find("koala", 1, true) then
            return true
        end
    end
    local compact = l:gsub("[%s_%-]", "")
    if compact == "dinokid" or compact == "krakenkid" or compact == "squidkid" or compact == "koalakid" then
        return true
    end
    return false
end

-- ESP
local function updESP()
    for _, o in ipairs(S.espObjs) do
        if o and o.Parent then o:Destroy() end
    end
    S.espObjs = {}
    if not S.espEnt and not S.espChest then return end
    local seen = {}
    for _, d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and not isPlayerOrChar(d) then
            local nm = d.Name
            local keyRoot = d:IsA("Model") and d or (d.Parent or d)
            if not seen[keyRoot] then
                if S.espEnt and hasAny(nm, ENT_WORDS) then
                    local hl = Instance.new("Highlight", mGui)
                    hl.Adornee = (d:IsA("Model") and d) or d
                    hl.FillTransparency = 1
                    hl.OutlineColor = C.RED
                    hl.OutlineTransparency = 0
                    table.insert(S.espObjs, hl)
                    seen[keyRoot] = true
                elseif S.espChest and hasAny(nm, CHEST_WORDS) then
                    local hl = Instance.new("Highlight", mGui)
                    hl.Adornee = (d:IsA("Model") and d) or d
                    hl.FillTransparency = 1
                    hl.OutlineColor = C.YEL
                    hl.OutlineTransparency = 0
                    table.insert(S.espObjs, hl)
                    seen[keyRoot] = true
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(1.2)
        if S.espEnt or S.espChest then updESP() end
    end
end)

-- ПОЗИЦИИ
local function getCampfirePos()
    for _, d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and not isPlayerOrChar(d) then
            if hasAny(d.Name, CAMP_WORDS) then
                local targetPart = nil
                if d:IsA("Model") then
                    for _, p in ipairs(d:GetDescendants()) do
                        if p:IsA("BasePart") and (hasAny(p.Name, {"fuel", "burn", "fire", "топл", "огон", "interact", "touch"}) or p.Name == "Part") then
                            targetPart = p; break
                        end
                    end
                    local ok, cf = pcall(function() return d:GetPivot() end)
                    local pos = (ok and cf) and cf.Position or (d.PrimaryPart and d.PrimaryPart.Position)
                    if not pos then
                        for _, p in ipairs(d:GetDescendants()) do
                            if p:IsA("BasePart") then pos = p.Position; break end
                        end
                    end
                    if pos then return pos + Vector3.new(0, 1.5, 0), targetPart, d end
                elseif d:IsA("BasePart") then
                    return d.Position + Vector3.new(0, 1, 0), d, d
                end
            end
        end
    end
    return Vector3.new(0, 10, 0), nil, nil
end

local function getRecyclerPos()
    for _, d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and not isPlayerOrChar(d) then
            if hasAny(d.Name, RECY_WORDS) then
                local ok, cf = pcall(function()
                    if d:IsA("Model") then return d:GetPivot() else return d.CFrame end
                end)
                if ok and cf then return cf.Position + Vector3.new(0,2,0) end
            end
        end
    end
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if hrp then return (hrp.CFrame * CFrame.new(0,0,-4)).Position end
    return Vector3.new(0,10,0)
end

local function getPlayerPos()
    local c = LP.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if hrp then return hrp.Position + Vector3.new(0,2,0) end
    return Vector3.new(0,10,0)
end

local function moveObj(obj, pos)
    pcall(function()
        if obj:IsA("Model") then
            obj:PivotTo(CFrame.new(pos))
        elseif obj:IsA("BasePart") then
            obj.CFrame = CFrame.new(pos)
        end
    end)
end

-- ТРИГГЕР КОСТРА
local function triggerCampfireTouch(part, campPart, campModel)
    if not part or not part:IsA("BasePart") then return end
    if campPart and firetouchinterest then
        pcall(function()
            firetouchinterest(part, campPart, 0)
            task.wait(0.06)
            firetouchinterest(part, campPart, 1)
        end)
    end
    local searchRoot = campModel or campPart
    if searchRoot then
        for _, d in ipairs(searchRoot:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                pcall(function()
                    d.HoldDuration = 0
                    d:InputHoldBegin()
                    task.wait(0.05)
                    d:InputHoldEnd()
                end)
            end
        end
    end
end

local function cloneToCampfire(src)
    local cPos, cPart, cModel = getCampfirePos()
    local cl = src:Clone()
    if not cl then return false end
    if cl:IsA("Tool") then
        local bp = LP:FindFirstChildOfClass("Backpack") or LP.Character
        if bp then cl.Parent = bp end
        return true
    end
    cl.Parent = WS
    local off = Vector3.new(math.random(-1,1), 0, math.random(-1,1))
    moveObj(cl, cPos + off)
    task.spawn(function()
        task.wait(0.08)
        local parts = {}
        if cl:IsA("Model") then
            for _, p in ipairs(cl:GetDescendants()) do
                if p:IsA("BasePart") then table.insert(parts, p) end
            end
        elseif cl:IsA("BasePart") then
            table.insert(parts, cl)
        end
        for _, p in ipairs(parts) do
            triggerCampfireTouch(p, cPart, cModel)
        end
    end)
    return true
end

local function cloneToPlayer(src)
    local cl = src:Clone()
    if not cl then return false end
    if cl:IsA("Tool") then
        local bp = LP:FindFirstChildOfClass("Backpack") or LP.Character
        if bp then
            cl.Parent = bp
            return true
        end
    end
    cl.Parent = WS
    moveObj(cl, getPlayerPos() + Vector3.new(math.random(-2,2), 0, math.random(-2,2)))
    return true
end

-- ДЮП
local function runDupe(words, opts)
    opts = opts or {}
    resetRate()
    for _, d in ipairs(WS:GetDescendants()) do
        resetRate()
        if rateCount >= RATE_MAX then break end
        if not isPlayerOrChar(d) then
            if (d:IsA("Model") or d:IsA("BasePart") or d:IsA("Tool")) and hasAny(d.Name, words) then
                if not opts.allowStructure and isStructure(d) then
                    -- skip
                else
                    if not canTake() then break end
                    if d:IsA("Tool") then
                        local bp = LP:FindFirstChildOfClass("Backpack")
                        if bp then
                            local cl = d:Clone()
                            cl.Parent = bp
                        end
                    else
                        cloneToPlayer(d)
                    end
                end
            end
        end
    end
end

-- ФАРМ ТОПЛИВА В КОСТЁР
local function runFarmFuel()
    resetRate()
    for _, d in ipairs(WS:GetDescendants()) do
        resetRate()
        if rateCount >= RATE_MAX then break end
        if not isPlayerOrChar(d) then
            if (d:IsA("Model") or d:IsA("BasePart")) and hasAny(d.Name, FUEL_WORDS) then
                if not isStructure(d) and not movedRecently(d, "S20Fuel", 2) then
                    if not canTake() then break end
                    cloneToCampfire(d)
                    markMoved(d, "S20Fuel")
                end
            end
        end
    end
end

-- ФАРМ ЛОМА В RECYCLER
local function runFarmScrap()
    local targetPos = getRecyclerPos()
    resetRate()
    for _, d in ipairs(WS:GetDescendants()) do
        resetRate()
        if rateCount >= RATE_MAX then break end
        if not isPlayerOrChar(d) then
            if (d:IsA("Model") or d:IsA("BasePart")) and hasAny(d.Name, SCRAP_WORDS) then
                if not isStructure(d) and not movedRecently(d, "S20Scrap", 4) then
                    if not canTake() then break end
                    moveObj(d, targetPos + Vector3.new(math.random(-2,2), 0, math.random(-2,2)))
                    markMoved(d, "S20Scrap")
                end
            end
        end
    end
end

-- ПОЯВЛЕНИЕ ДЕТЕЙ К КОСТРУ (один раз)
local function bringKids()
    if S.kidsDone then return end
    local cPos = getCampfirePos()
    local offsets = {
        Vector3.new(4, 0, 0),
        Vector3.new(-4, 0, 0),
        Vector3.new(0, 0, 4),
        Vector3.new(0, 0, -4),
    }
    local seen = {}
    local moved = 0
    for _, d in ipairs(WS:GetDescendants()) do
        if not isPlayerOrChar(d) and (d:IsA("Model") or d:IsA("BasePart")) then
            if isKidName(d.Name) then
                local root = d:IsA("Model") and d or (d.Parent or d)
                if not seen[root] then
                    seen[root] = true
                    moved += 1
                    local off = offsets[moved] or Vector3.new(math.random(-6,6), 0, math.random(-6,6))
                    local pos = cPos + off
                    pcall(function()
                        if d:IsA("Model") then
                            d:PivotTo(CFrame.new(pos))
                            local hrp = d:FindFirstChild("HumanoidRootPart") or d:FindFirstChild("UpperTorso") or d:FindFirstChild("Torso")
                            if hrp and hrp:IsA("BasePart") then hrp.CFrame = CFrame.new(pos) end
                        elseif d:IsA("BasePart") then
                            d.CFrame = CFrame.new(pos)
                        end
                    end)
                    if moved >= 4 then break end
                end
            end
        end
    end
    if moved > 0 then
        S.kidsDone = true
        bKids.Text = "Появление детей: готово✅"
        btnOn(bKids, true)
    else
        bKids.Text = "Дети не найдены ❌"
        task.delay(1.5, function()
            if not S.kidsDone then bKids.Text = "Появление детей : нет ❌" end
        end)
    end
end

-- АВТО-УБИЙСТВО ЗВЕРЕЙ
task.spawn(function()
    while true do
        task.wait(1.0)
        if S.killAnimals then
            for _, d in ipairs(WS:GetDescendants()) do
                if (d:IsA("Model") or d:IsA("BasePart")) and not isPlayerOrChar(d) then
                    if hasAny(d.Name, ENT_WORDS) then
                        local hum = d:IsA("Model") and d:FindFirstChildOfClass("Humanoid")
                        if hum then
                            pcall(function() hum.Health = 0; hum:TakeDamage(9999) end)
                        elseif d:IsA("BasePart") and d.Parent and d.Parent:IsA("Model") then
                            local h2 = d.Parent:FindFirstChildOfClass("Humanoid")
                            if h2 then pcall(function() h2.Health = 0; h2:TakeDamage(9999) end) end
                        end
                    end
                end
            end
        end
    end
end)

-- ФАРМ ДЕРЕВА V2
task.spawn(function()
    while true do
        task.wait(0.5)
        if S.farmWoodV2 then
            resetRate()
            if rateCount >= RATE_MAX then
                task.wait(1.2)
            else
                local rPos = getRecyclerPos()
                local c = LP.Character
                local tool = c and c:FindFirstChildOfClass("Tool")
                if tool then pcall(function() tool:Activate() end) end

                for _, d in ipairs(WS:GetDescendants()) do
                    resetRate()
                    if rateCount >= RATE_MAX then break end
                    if not isPlayerOrChar(d) then
                        local nm = d.Name
                        if not isStructure(d) then
                            if (d:IsA("BasePart") or d:IsA("Model"))
                                and hasAny(nm, WOOD_RECY_WORDS)
                                and not hasAny(nm, FUEL_WORDS)
                                and not hasAny(nm, {"саженец", "sapling", "seed", "семя"}) then
                                if not movedRecently(d, "S20V2", 3) then
                                    if not canTake() then break end
                                    moveObj(d, rPos + Vector3.new(math.random(-2,2),0,math.random(-2,2)))
                                    markMoved(d, "S20V2")
                                end
                            end
                            if (d:IsA("Model") or d:IsA("BasePart"))
                                and hasAny(nm, {"tree", "дерево", "гигант"})
                                and not hasAny(nm, STRUCT_SKIP)
                                and not hasAny(nm, {"саженец", "sapling"}) then
                                if d:IsA("BasePart") then
                                    pcall(function() d.Size = Vector3.new(0.2,0.2,0.2) end)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- ЦИКЛЫ
task.spawn(function()
    while true do
        task.wait(0.6)
        if S.dupeGun then runDupe(GUN_WORDS) end
        if S.dupeMain then runDupe(MAIN_WORDS) end
        if S.dupeGem then runDupe(GEM_WORDS) end
        if S.dupeFood then runDupe(FOOD_WORDS, {allowStructure=true}) end
        if S.farmFuel then runFarmFuel() end
        if S.farmScrap then runFarmScrap() end
    end
end)

-- ============================================================
--  1. ИГРОК
-- ============================================================
local y = 8
local bNoclip = mkBtn(pPlayer, "НОУКЛИП: ВЫКЛ", 6, y, 204, 22); y += 26
local bFly = mkBtn(pPlayer, "ПОЛЁТ: ВЫКЛ", 6, y, 204, 22); y += 26
local bGod = mkBtn(pPlayer, "БЕССМЕРТИЕ: ВЫКЛ", 6, y, 204, 22); y += 26
local bEspEnt = mkBtn(pPlayer, "ESP СУЩНОСТИ (красн): ВЫКЛ", 6, y, 204, 22); y += 26
local bEspChest = mkBtn(pPlayer, "ESP СУНДУКИ (жёлт): ВЫКЛ", 6, y, 204, 22); y += 28

mkInput(pPlayer, "Скор. игрока", 16, 6, y, 152, function(v, l)
    S.speed = math.clamp(math.floor(v), 12, 500)
    l.Text = "Скор. игрока: "..S.speed
end); y += 26

mkInput(pPlayer, "Скор. полёта", 65, 6, y, 152, function(v, l)
    S.flySpd = math.clamp(math.floor(v), 20, 250)
    l.Text = "Скор. полёта: "..S.flySpd
end)

bNoclip.MouseButton1Click:Connect(function()
    setNoclip(not S.noclip)
    bNoclip.Text = "НОУКЛИП: "..(S.noclip and "ВКЛ" or "ВЫКЛ")
    btnOn(bNoclip, S.noclip)
end)
bFly.MouseButton1Click:Connect(function()
    setFly(not S.fly)
    bFly.Text = "ПОЛЁТ: "..(S.fly and "ВКЛ" or "ВЫКЛ")
    btnOn(bFly, S.fly)
end)
bGod.MouseButton1Click:Connect(function()
    S.god = not S.god
    bGod.Text = "БЕССМЕРТИЕ: "..(S.god and "ВКЛ" or "ВЫКЛ")
    btnOn(bGod, S.god)
end)
bEspEnt.MouseButton1Click:Connect(function()
    S.espEnt = not S.espEnt
    bEspEnt.Text = "ESP СУЩНОСТИ: "..(S.espEnt and "ВКЛ" or "ВЫКЛ")
    btnOn(bEspEnt, S.espEnt)
    updESP()
end)
bEspChest.MouseButton1Click:Connect(function()
    S.espChest = not S.espChest
    bEspChest.Text = "ESP СУНДУКИ: "..(S.espChest and "ВКЛ" or "ВЫКЛ")
    btnOn(bEspChest, S.espChest)
    updESP()
end)

-- ============================================================
--  2. ДЮП
-- ============================================================
local dy = 6
local dl = Instance.new("TextLabel", pDupe)
dl.Size = UDim2.new(1,-14,0,24); dl.Position = UDim2.new(0,6,0,dy)
dl.BackgroundTransparency = 1; dl.Text = "Лимит: 5 предм. / 3 сек"
dl.Font = Enum.Font.SourceSansItalic; dl.TextSize = 9; dl.TextColor3 = C.W; dl.TextWrapped = true
dy += 26

local bDupGun = mkBtn(pDupe, "ОРУЖЕЙНЫЙ ДЮП: ВЫКЛ", 6, dy, 204, 23); dy += 27
local bDupMain = mkBtn(pDupe, "ДЮП ОСН. (топоры/ближний бой): ВЫКЛ", 6, dy, 204, 23); dy += 27
local bDupGem = mkBtn(pDupe, "ДЮП GEMS / Diamonds ✨🔥: ВЫКЛ", 6, dy, 204, 23); dy += 27
local bDupFood = mkBtn(pDupe, "ДЮП ЕДЫ (ягоды/мясо): ВЫКЛ", 6, dy, 204, 23); dy += 27
local bKillAnim = mkBtn(pDupe, "АВТО-УБИЙСТВО ЗВЕРЕЙ: ВЫКЛ", 6, dy, 204, 23); dy += 27
local bKids = mkBtn(pDupe, "Появление детей : нет ❌", 6, dy, 204, 23); dy += 27

bDupGun.MouseButton1Click:Connect(function()
    S.dupeGun = not S.dupeGun
    bDupGun.Text = "ОРУЖЕЙНЫЙ ДЮП: "..(S.dupeGun and "ВКЛ" or "ВЫКЛ")
    btnOn(bDupGun, S.dupeGun)
end)
bDupMain.MouseButton1Click:Connect(function()
    S.dupeMain = not S.dupeMain
    bDupMain.Text = "ДЮП ОСН.: "..(S.dupeMain and "ВКЛ" or "ВЫКЛ")
    btnOn(bDupMain, S.dupeMain)
end)
bDupGem.MouseButton1Click:Connect(function()
    S.dupeGem = not S.dupeGem
    bDupGem.Text = "ДЮП GEMS: "..(S.dupeGem and "ВКЛ" or "ВЫКЛ")
    btnOn(bDupGem, S.dupeGem)
end)
bDupFood.MouseButton1Click:Connect(function()
    S.dupeFood = not S.dupeFood
    bDupFood.Text = "ДЮП ЕДЫ: "..(S.dupeFood and "ВКЛ" or "ВЫКЛ")
    btnOn(bDupFood, S.dupeFood)
end)
bKillAnim.MouseButton1Click:Connect(function()
    S.killAnimals = not S.killAnimals
    bKillAnim.Text = "АВТО-УБИЙСТВО ЗВЕРЕЙ: "..(S.killAnimals and "ВКЛ" or "ВЫКЛ")
    btnOn(bKillAnim, S.killAnimals)
end)
bKids.MouseButton1Click:Connect(function()
    if S.kidsDone then return end
    bringKids()
end)

-- ============================================================
--  3. ФАРМ
-- ============================================================
local fy = 6
local fl = Instance.new("TextLabel", pFarm)
fl.Size = UDim2.new(1,-14,0,28); fl.Position = UDim2.new(0,6,0,fy)
fl.BackgroundTransparency = 1; fl.Text = "Топливо дупается прямо в КОСТЁР.\nЛимит: 5 предм. / 3 сек"
fl.Font = Enum.Font.SourceSansItalic; fl.TextSize = 9; fl.TextColor3 = C.W; fl.TextWrapped = true
fy += 30

local bFarmFuel = mkBtn(pFarm, "ФАРМ ТОПЛИВА В КОСТЁР: ВЫКЛ", 6, fy, 204, 23); fy += 27
local bFarmScrap = mkBtn(pFarm, "ФАРМ ЛОМА (в Recycler): ВЫКЛ", 6, fy, 204, 23); fy += 27
local bFarmV2 = mkBtn(pFarm, "ФАРМ ДЕРЕВА V2 (в Recycler+рубка): ВЫКЛ", 6, fy, 204, 23); fy += 28

local fInfo = Instance.new("TextLabel", pFarm)
fInfo.Size = UDim2.new(1,-14,0,42); fInfo.Position = UDim2.new(0,6,0,fy)
fInfo.BackgroundTransparency = 1
fInfo.Text = "Топливо: уголь, канистры, бочки, топливо, трупы → костёр.\nV2: только стулья/брёвна/дерево → Recycler, без топлива и саженцев."
fInfo.Font = Enum.Font.SourceSans; fInfo.TextSize = 8; fInfo.TextColor3 = C.W; fInfo.TextWrapped = true

bFarmFuel.MouseButton1Click:Connect(function()
    S.farmFuel = not S.farmFuel
    bFarmFuel.Text = "ФАРМ ТОПЛИВА В КОСТЁР: "..(S.farmFuel and "ВКЛ" or "ВЫКЛ")
    btnOn(bFarmFuel, S.farmFuel)
end)
bFarmScrap.MouseButton1Click:Connect(function()
    S.farmScrap = not S.farmScrap
    bFarmScrap.Text = "ФАРМ ЛОМА: "..(S.farmScrap and "ВКЛ" or "ВЫКЛ")
    btnOn(bFarmScrap, S.farmScrap)
end)
bFarmV2.MouseButton1Click:Connect(function()
    S.farmWoodV2 = not S.farmWoodV2
    bFarmV2.Text = "ФАРМ ДЕРЕВА V2: "..(S.farmWoodV2 and "ВКЛ" or "ВЫКЛ")
    btnOn(bFarmV2, S.farmWoodV2)
end)

-- ============================================================
--  ШЕСТЕРЁНКА ⚙
-- ============================================================
local gearP = Instance.new("Frame", mGui)
gearP.Size = UDim2.new(0,142,0,84); gearP.Position = UDim2.new(0, 338, 0, 40)
gearP.BackgroundColor3 = C.PANEL; gearP.BorderSizePixel = 0; gearP.Visible = false; gearP.ZIndex = 15
Instance.new("UICorner", gearP).CornerRadius = UDim.new(0,8)
local gst = Instance.new("UIStroke", gearP); gst.Color = C.W; gst.Thickness = 1
drag(gearP)

local gTitle = Instance.new("TextLabel", gearP)
gTitle.Size = UDim2.new(1,0,0,18); gTitle.Position = UDim2.new(0,6,0,2)
gTitle.BackgroundTransparency = 1; gTitle.Text = "Настройки"
gTitle.Font = Enum.Font.SourceSansBold; gTitle.TextSize = 12; gTitle.TextColor3 = C.W

local bFpsP = mkBtn(gearP, "ФПС/Пинг: ВЫКЛ", 4, 22, 134, 22)
local bAntiK = mkBtn(gearP, "Антикик: ВЫКЛ", 4, 48, 134, 22)
gearBtn.MouseButton1Click:Connect(function() gearP.Visible = not gearP.Visible end)

local infoB = Instance.new("Frame", mGui)
infoB.Size = UDim2.new(0,135,0,24); infoB.Position = UDim2.new(1,-145,0,10)
infoB.BackgroundColor3 = C.PANEL; infoB.BackgroundTransparency = 0.15
infoB.BorderSizePixel = 0; infoB.Active = true; infoB.Visible = false; infoB.ZIndex = 15
Instance.new("UICorner", infoB).CornerRadius = UDim.new(0,7)
drag(infoB)

local infoL = Instance.new("TextLabel", infoB)
infoL.Size = UDim2.new(1,-6,1,-2); infoL.Position = UDim2.new(0,3,0,1)
infoL.BackgroundTransparency = 1; infoL.Text = "FPS: -- | Ping: -- ms"
infoL.Font = Enum.Font.SourceSansBold; infoL.TextSize = 12; infoL.TextColor3 = C.W

local fpsOn = false
task.spawn(function()
    while true do
        task.wait(0.5)
        if fpsOn then
            local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            infoL.Text = "FPS: "..math.floor(1/RS.RenderStepped:Wait()).." | Ping: "..(ok and math.floor(ping) or 0).." ms"
        end
    end
end)

bFpsP.MouseButton1Click:Connect(function()
    fpsOn = not fpsOn
    bFpsP.Text = "ФПС/Пинг: "..(fpsOn and "ВКЛ" or "ВЫКЛ")
    btnOn(bFpsP, fpsOn); infoB.Visible = fpsOn
end)

local antiOn = false
bAntiK.MouseButton1Click:Connect(function()
    antiOn = not antiOn
    bAntiK.Text = "Антикик: "..(antiOn and "ВКЛ" or "ВЫКЛ")
    btnOn(bAntiK, antiOn)
    if antiOn then pcall(function() LP.Kick = function() end end) end
end)

-- РЕСПАВН
LP.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart", 5); task.wait(0.2)
    if S.noclip then for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
    if S.fly then S.flyVel, S.flyForce, S.flyGyro = nil, nil, nil; setFly(true) end
end)

selTab("player")
print("[SOFT20 v5] Загружен | ДЮП ДЕТЕЙ: Dino/Kraken/Squid/Koala Kid")
