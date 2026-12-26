-- ============================================================
--  ADMIN_SOFT1.lua v13 | KIXDEV-style UI + Smooth Tabs
--  Ключ: САНТА_123 | Иконка: ☯ | RightCtrl
--  Фикс ZIndex/AutomaticSize + плавные анимации вкладок
-- ============================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local WS = game:GetService("Workspace")
local Rep = game:GetService("ReplicatedStorage")
local TS = game:GetService("TeleportService")
local Http = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local uiParent = PG
pcall(function()
    if gethui then uiParent = gethui()
    elseif syn and syn.protect_gui then uiParent = game:GetService("CoreGui")
    else
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok and cg then uiParent = cg end
    end
end)

for _, n in ipairs({"PasswordScreen", "SoftMenu", "SnowGui", "CrosshairGui"}) do
    local o = PG:FindFirstChild(n); if o then o:Destroy() end
    if uiParent and uiParent ~= PG then
        local o2 = uiParent:FindFirstChild(n); if o2 then o2:Destroy() end
    end
end

local oldBlur = Lighting:FindFirstChildOfClass("BlurEffect")
if oldBlur then oldBlur:Destroy() end
local blur = Instance.new("BlurEffect", Lighting)
blur.Size = 18; blur.Enabled = false

local C = {
    BG      = Color3.fromRGB(24,28,38),
    SIDE    = Color3.fromRGB(18,22,31),
    CARD    = Color3.fromRGB(33,38,52),
    CARD2   = Color3.fromRGB(42,48,64),
    STROKE  = Color3.fromRGB(52,60,80),
    TXT     = Color3.fromRGB(240,244,255),
    SUB     = Color3.fromRGB(145,155,175),
    ACCENT  = Color3.fromRGB(70,130,240),
    ACCENT2 = Color3.fromRGB(90,150,255),
    OFF     = Color3.fromRGB(65,72,90),
    RED     = Color3.fromRGB(220,60,70),
}

local origLight = {
    Brightness=Lighting.Brightness, Ambient=Lighting.Ambient,
    OutdoorAmbient=Lighting.OutdoorAmbient, FogEnd=Lighting.FogEnd,
    FogStart=Lighting.FogStart, ClockTime=Lighting.ClockTime,
}
local origEffects, origAtmo = {}, {}
for _, d in ipairs(Lighting:GetDescendants()) do
    if d ~= blur then
        if d:IsA("BlurEffect") or d:IsA("ColorCorrectionEffect")
            or d:IsA("SunRaysEffect") or d:IsA("DepthOfFieldEffect") then
            origEffects[d] = d.Enabled
        elseif d:IsA("Atmosphere") then
            origAtmo[d] = {Density=d.Density, Offset=d.Offset, Glare=d.Glare,
                Haze=d.Haze, Color=d.Color, Decay=d.Decay}
        end
    end
end

-- Фикс предупреждений Cloud
local function fixClouds(disable)
    local terrain = WS:FindFirstChildOfClass("Terrain")
    local function handle(c)
        if not c:IsA("Cloud") then return end
        if disable then
            pcall(function() c.Enabled = false end)
        elseif terrain and c.Parent ~= terrain then
            pcall(function() c.Parent = terrain end)
        end
    end
    for _, d in ipairs(Lighting:GetDescendants()) do handle(d) end
    for _, d in ipairs(WS:GetDescendants()) do handle(d) end
end

-- СНЕГ
local snow = Instance.new("ScreenGui")
snow.Name="SnowGui"; snow.ResetOnSpawn=false
snow.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
snow.IgnoreGuiInset=true; snow.DisplayOrder=0; snow.Parent=uiParent
local flakes={}
for i=1,70 do
    local f=Instance.new("Frame",snow)
    local s=math.random(2,4)
    f.Size=UDim2.new(0,s,0,s); f.BackgroundColor3=Color3.fromRGB(255,255,255)
    f.BorderSizePixel=0; f.BackgroundTransparency=math.random(20,50)/100
    f.Position=UDim2.new(math.random(),0,-0.05,0)
    Instance.new("UICorner",f).CornerRadius=UDim.new(1,0)
    flakes[i]={f=f, v=math.random(50,110)/100, dx=math.random(-15,15)/100}
end
RS.RenderStepped:Connect(function(dt)
    for _,s in ipairs(flakes) do
        local p=s.f.Position
        local y=p.Y.Scale+s.v*dt
        local x=p.X.Scale+s.dx*dt
        if y>1.05 then y=-0.05; x=math.random() end
        if x>1.05 then x=0 elseif x<-0.05 then x=1 end
        s.f.Position=UDim2.new(x,0,y,0)
    end
end)

local keyOK = _G.__softKeyOK == true
local mGui, mFrame, fBtn, infoB
local isOpen, ps, tb, il = false, nil, nil, nil
local openM, closeM
local uiscale
local tabs, activeTab = {}, nil
local contentScroll, tabScroll, gearPanel, gearList, activePill
local allCards = {}
local searchBox, contentHeader
local applySearch
local fpsEnabled = false

local function drag(fr, h)
    local t=h or fr
    local dn, di, ds, sp
    t.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dn=true; ds=i.Position; sp=fr.Position
            i.Changed:Connect(function()
                if i.UserInputState==Enum.UserInputState.End then dn=false end
            end)
        end
    end)
    t.InputChanged:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then
            di=i
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if i==di and dn then
            local d=i.Position-ds
            fr.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
        end
    end)
end

local function mkCorner(p, r) Instance.new("UICorner", p).CornerRadius = UDim.new(0, r or 8) end
local function mkStroke(p, col, th, tr)
    local s=Instance.new("UIStroke", p)
    s.Color=col or C.STROKE; s.Thickness=th or 1; s.Transparency=tr or 0
    return s
end
local function tween(obj, time, props, style, dir)
    local ti = TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    local t = TweenService:Create(obj, ti, props)
    t:Play()
    return t
end

-- КЛЮЧ
local function showPass()
    if keyOK then return end
    if ps and ps.Parent then return end
    blur.Enabled=true
    ps=Instance.new("ScreenGui")
    ps.Name="PasswordScreen"; ps.ResetOnSpawn=false
    ps.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    ps.DisplayOrder=999; ps.IgnoreGuiInset=true; ps.Parent=uiParent

    local pf=Instance.new("Frame",ps)
    pf.AnchorPoint=Vector2.new(0.5,0.5); pf.Position=UDim2.new(0.5,0,0.5,0)
    pf.Size=UDim2.new(0,250,0,120); pf.BackgroundColor3=C.BG; pf.BorderSizePixel=0
    mkCorner(pf,12); mkStroke(pf, C.STROKE, 1.2)

    local tl=Instance.new("TextLabel",pf)
    tl.Size=UDim2.new(1,0,0,32); tl.BackgroundTransparency=1
    tl.Text="Введите ключ:"; tl.Font=Enum.Font.GothamBold
    tl.TextSize=18; tl.TextColor3=C.TXT

    tb=Instance.new("TextBox",pf)
    tb.Size=UDim2.new(1,-20,0,32); tb.Position=UDim2.new(0,10,0,40)
    tb.PlaceholderText="САНТА_123"; tb.Text=""; tb.ClearTextOnFocus=false
    tb.BackgroundColor3=C.CARD; tb.BorderSizePixel=0; tb.TextColor3=C.TXT
    tb.Font=Enum.Font.Gotham; tb.TextSize=16
    mkCorner(tb,8); mkStroke(tb, C.STROKE, 1)

    il=Instance.new("TextLabel",pf)
    il.Size=UDim2.new(1,0,0,24); il.Position=UDim2.new(0,0,1,-26)
    il.BackgroundTransparency=1; il.Text=""; il.TextColor3=C.RED
    il.TextSize=12; il.Font=Enum.Font.Gotham

    tb.FocusLost:Connect(function(ep)
        if not ep then return end
        if tb.Text:lower()=="санта_123" then
            keyOK=true; _G.__softKeyOK=true
            blur.Enabled=false
            if ps then ps:Destroy(); ps=nil end
            openM()
        else
            il.Text="Неверный ключ!"
            task.wait(1.2)
            if il then il.Text="" end
            if tb then tb.Text="" end
        end
    end)
end

-- ГЛАВНОЕ ОКНО
mGui=Instance.new("ScreenGui")
mGui.Name="SoftMenu"; mGui.ResetOnSpawn=false
mGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
mGui.DisplayOrder=50; mGui.Enabled=false; mGui.Parent=uiParent

mFrame=Instance.new("Frame",mGui)
mFrame.Size=UDim2.new(0,336,0,272)
mFrame.Position=UDim2.new(0,12,0,45)
mFrame.BackgroundColor3=C.BG; mFrame.BorderSizePixel=0; mFrame.Active=true
mFrame.ZIndex=1
mkCorner(mFrame,12); mkStroke(mFrame, C.STROKE, 1.2)
uiscale=Instance.new("UIScale",mFrame); uiscale.Scale=1

local top=Instance.new("Frame",mFrame)
top.Size=UDim2.new(1,0,0,32); top.BackgroundColor3=C.BG
top.BorderSizePixel=0; top.ZIndex=1
local topLine=Instance.new("Frame",top)
topLine.Size=UDim2.new(1,-16,0,1); topLine.Position=UDim2.new(0,8,1,-1)
topLine.BackgroundColor3=C.STROKE; topLine.BorderSizePixel=0; topLine.ZIndex=2

local tIcon=Instance.new("TextLabel",top)
tIcon.Size=UDim2.new(0,24,1,0); tIcon.Position=UDim2.new(0,8,0,0)
tIcon.BackgroundTransparency=1; tIcon.Text="👑"
tIcon.Font=Enum.Font.GothamBold; tIcon.TextSize=14; tIcon.TextColor3=C.ACCENT; tIcon.ZIndex=2

local title=Instance.new("TextLabel",top)
title.Size=UDim2.new(0,120,1,0); title.Position=UDim2.new(0,32,0,0)
title.BackgroundTransparency=1; title.Text="SOFT MENU"
title.Font=Enum.Font.GothamBold; title.TextSize=12; title.TextColor3=C.TXT
title.TextXAlignment=Enum.TextXAlignment.Left; title.ZIndex=2

local eyeBtn=Instance.new("TextButton",top)
eyeBtn.Size=UDim2.new(0,22,0,22); eyeBtn.Position=UDim2.new(1,-96,0,5)
eyeBtn.BackgroundTransparency=1; eyeBtn.Text="👁"; eyeBtn.TextColor3=C.SUB
eyeBtn.Font=Enum.Font.GothamBold; eyeBtn.TextSize=13; eyeBtn.AutoButtonColor=false; eyeBtn.ZIndex=2

local minBtn=Instance.new("TextButton",top)
minBtn.Size=UDim2.new(0,22,0,22); minBtn.Position=UDim2.new(1,-70,0,5)
minBtn.BackgroundTransparency=1; minBtn.Text="—"; minBtn.TextColor3=C.SUB
minBtn.Font=Enum.Font.GothamBold; minBtn.TextSize=13; minBtn.AutoButtonColor=false; minBtn.ZIndex=2

local maxBtn=Instance.new("TextButton",top)
maxBtn.Size=UDim2.new(0,22,0,22); maxBtn.Position=UDim2.new(1,-44,0,5)
maxBtn.BackgroundTransparency=1; maxBtn.Text="⛶"; maxBtn.TextColor3=C.SUB
maxBtn.Font=Enum.Font.GothamBold; maxBtn.TextSize=12; maxBtn.AutoButtonColor=false; maxBtn.ZIndex=2

local clBtn=Instance.new("TextButton",top)
clBtn.Size=UDim2.new(0,22,0,22); clBtn.Position=UDim2.new(1,-18,0,5)
clBtn.BackgroundTransparency=1; clBtn.Text="✕"; clBtn.TextColor3=C.SUB
clBtn.Font=Enum.Font.GothamBold; clBtn.TextSize=13; clBtn.AutoButtonColor=false; clBtn.ZIndex=2

drag(mFrame, top)

-- КНОПКА СВОРАЧИВАНИЯ ☯
fBtn=Instance.new("TextButton",mGui)
fBtn.Size=UDim2.new(0,38,0,38); fBtn.Position=UDim2.new(0,10,0.5,-19)
fBtn.BackgroundColor3=C.CARD; fBtn.BorderSizePixel=0; fBtn.Text="☯"
fBtn.Font=Enum.Font.GothamBold; fBtn.TextSize=20; fBtn.TextColor3=C.TXT
fBtn.Visible=false; fBtn.Active=true; fBtn.ZIndex=2
mkCorner(fBtn,9); mkStroke(fBtn, C.STROKE, 1.2)
drag(fBtn)

openM=function()
    if not mGui then return end
    mGui.Enabled=true; mFrame.Visible=true; fBtn.Visible=false; isOpen=true
end
closeM=function()
    if not mGui then return end
    mFrame.Visible=false; fBtn.Visible=true; isOpen=false
end
clBtn.MouseButton1Click:Connect(closeM)
minBtn.MouseButton1Click:Connect(closeM)
maxBtn.MouseButton1Click:Connect(function()
    if mFrame.Size.X.Offset==336 then
        mFrame.Size=UDim2.new(0,300,0,240); mFrame.Position=UDim2.new(0,12,0,60)
    else
        mFrame.Size=UDim2.new(0,336,0,272); mFrame.Position=UDim2.new(0,12,0,45)
    end
end)
fBtn.MouseButton1Click:Connect(function()
    if not keyOK then showPass() else openM() end
end)
eyeBtn.MouseButton1Click:Connect(function()
    for _,c in ipairs(allCards) do
        if c.desc then c.desc.Visible = not c.desc.Visible end
    end
end)

local SW=102
local side=Instance.new("Frame",mFrame)
side.Size=UDim2.new(0,SW,1,-32); side.Position=UDim2.new(0,0,0,32)
side.BackgroundColor3=C.SIDE; side.BorderSizePixel=0; side.ZIndex=1

local sideLine=Instance.new("Frame",side)
sideLine.Size=UDim2.new(0,1,1,0); sideLine.Position=UDim2.new(1,-1,0,0)
sideLine.BackgroundColor3=C.STROKE; sideLine.BorderSizePixel=0; sideLine.ZIndex=2

local searchFrame=Instance.new("Frame",side)
searchFrame.Size=UDim2.new(1,-12,0,24); searchFrame.Position=UDim2.new(0,6,0,6)
searchFrame.BackgroundColor3=C.CARD; searchFrame.BorderSizePixel=0; searchFrame.ZIndex=1
mkCorner(searchFrame,6); mkStroke(searchFrame, C.STROKE, 1)

local sIcon=Instance.new("TextLabel",searchFrame)
sIcon.Size=UDim2.new(0,18,1,0); sIcon.Position=UDim2.new(0,4,0,0)
sIcon.BackgroundTransparency=1; sIcon.Text="🔍"
sIcon.TextSize=9; sIcon.TextColor3=C.SUB; sIcon.ZIndex=2

searchBox=Instance.new("TextBox",searchFrame)
searchBox.Size=UDim2.new(1,-24,1,0); searchBox.Position=UDim2.new(0,22,0,0)
searchBox.BackgroundTransparency=1; searchBox.PlaceholderText="Search..."
searchBox.PlaceholderColor3=C.SUB
searchBox.Text=""; searchBox.ClearTextOnFocus=false
searchBox.Font=Enum.Font.Gotham; searchBox.TextSize=10; searchBox.TextColor3=C.TXT
searchBox.TextXAlignment=Enum.TextXAlignment.Left; searchBox.ZIndex=2

tabScroll=Instance.new("ScrollingFrame",side)
tabScroll.Size=UDim2.new(1,0,1,-70); tabScroll.Position=UDim2.new(0,0,0,34)
tabScroll.BackgroundTransparency=1; tabScroll.BorderSizePixel=0
tabScroll.ScrollBarThickness=2; tabScroll.ScrollBarImageColor3=C.ACCENT
tabScroll.CanvasSize=UDim2.new(0,0,0,0)
tabScroll.ZIndex=1

-- ПЛАВНАЯ ПОДЛОЖКА ПОД АКТИВНУЮ ВКЛАДКУ
activePill=Instance.new("Frame",tabScroll)
activePill.Size=UDim2.new(1,-8,0,32)
activePill.Position=UDim2.new(0,4,0,4)
activePill.BackgroundColor3=C.CARD
activePill.BorderSizePixel=0; activePill.ZIndex=1
mkCorner(activePill,7)

local themeBtn=Instance.new("TextButton",side)
themeBtn.Size=UDim2.new(1,-8,0,26); themeBtn.Position=UDim2.new(0,4,1,-30)
themeBtn.BackgroundColor3=C.CARD; themeBtn.BorderSizePixel=0
themeBtn.Text="  ⚙  Настройки"; themeBtn.Font=Enum.Font.Gotham
themeBtn.TextSize=10; themeBtn.TextColor3=C.TXT; themeBtn.TextXAlignment=Enum.TextXAlignment.Left
themeBtn.AutoButtonColor=false; themeBtn.ZIndex=2
mkCorner(themeBtn,7); mkStroke(themeBtn, C.STROKE, 1)

-- ПРАВАЯ ЧАСТЬ
contentHeader=Instance.new("TextLabel",mFrame)
contentHeader.Size=UDim2.new(1-SW-16,0,0,22)
contentHeader.Position=UDim2.new(0,SW+8,0,36)
contentHeader.BackgroundTransparency=1
contentHeader.Text="👤 1. ИГРОК"
contentHeader.Font=Enum.Font.GothamBold; contentHeader.TextSize=11
contentHeader.TextColor3=C.TXT; contentHeader.TextXAlignment=Enum.TextXAlignment.Left
contentHeader.ZIndex=2

contentScroll=Instance.new("ScrollingFrame",mFrame)
contentScroll.Size=UDim2.new(1-SW-16,1,-68)
contentScroll.Position=UDim2.new(0,SW+8,0,60)
contentScroll.BackgroundTransparency=1; contentScroll.BorderSizePixel=0
contentScroll.ScrollBarThickness=2; contentScroll.ScrollBarImageColor3=C.ACCENT
contentScroll.CanvasSize=UDim2.new(0,0,0,0)
contentScroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
contentScroll.ZIndex=2

local listLay=Instance.new("UIListLayout",contentScroll)
listLay.Padding=UDim.new(0,5); listLay.SortOrder=Enum.SortOrder.LayoutOrder

-- ТУМБЛЕР (ПЛАВНЫЙ)
local function mkToggle(parent, init, cb)
    local tr=Instance.new("Frame",parent)
    tr.Size=UDim2.new(0,28,0,14); tr.AnchorPoint=Vector2.new(1,0.5)
    tr.Position=UDim2.new(1,-8,0.5,0)
    tr.BackgroundColor3=init and C.ACCENT or C.OFF; tr.BorderSizePixel=0; tr.ZIndex=2
    mkCorner(tr,7)

    local knob=Instance.new("Frame",tr)
    knob.Size=UDim2.new(0,10,0,10); knob.AnchorPoint=Vector2.new(0,0.5)
    knob.Position=UDim2.new(0, init and 17 or 2, 0.5, 0)
    knob.BackgroundColor3=C.TXT; knob.BorderSizePixel=0; knob.ZIndex=3
    mkCorner(knob,5)

    local state=init
    local btn=Instance.new("TextButton",tr)
    btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""
    btn.ZIndex=4
    btn.MouseButton1Click:Connect(function()
        state=not state
        tween(tr, 0.14, {BackgroundColor3 = state and C.ACCENT or C.OFF})
        tween(knob, 0.14, {Position = UDim2.new(0, state and 17 or 2, 0.5, 0)})
        cb(state)
    end)
    return function(on)
        state=on
        tr.BackgroundColor3=state and C.ACCENT or C.OFF
        knob.Position=UDim2.new(0, state and 17 or 2, 0.5, 0)
    end
end

-- КАРТОЧКИ (кладутся напрямую в contentScroll, фильтруются по tabId)
local function addToggle(tabId, titleTxt, descTxt, init, cb)
    local card=Instance.new("Frame",contentScroll)
    card.Size=UDim2.new(1,-8,0, descTxt and 40 or 32)
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card, C.STROKE, 1)
    card.LayoutOrder=#allCards+1
    card.Visible=false

    local tl=Instance.new("TextLabel",card)
    tl.Size=UDim2.new(1,-40,0,14); tl.Position=UDim2.new(0,8,0,5)
    tl.BackgroundTransparency=1; tl.Text=titleTxt
    tl.Font=Enum.Font.GothamBold; tl.TextSize=10; tl.TextColor3=C.TXT
    tl.TextXAlignment=Enum.TextXAlignment.Left; tl.ZIndex=3

    local dl=nil
    if descTxt then
        dl=Instance.new("TextLabel",card)
        dl.Size=UDim2.new(1,-40,0,14); dl.Position=UDim2.new(0,8,0,19)
        dl.BackgroundTransparency=1; dl.Text=descTxt
        dl.Font=Enum.Font.Gotham; dl.TextSize=8; dl.TextColor3=C.SUB
        dl.TextXAlignment=Enum.TextXAlignment.Left; dl.ZIndex=3
    end

    local setT=mkToggle(card, init, cb)
    table.insert(allCards, {card=card, title=titleTxt, desc=dl, tab=tabId})
    return setT, card
end

local function addAction(tabId, titleTxt, descTxt, btnTxt, cb)
    local card=Instance.new("Frame",contentScroll)
    card.Size=UDim2.new(1,-8,0, descTxt and 40 or 32)
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card, C.STROKE, 1)
    card.LayoutOrder=#allCards+1
    card.Visible=false

    local tl=Instance.new("TextLabel",card)
    tl.Size=UDim2.new(1,-76,0,14); tl.Position=UDim2.new(0,8,0,5)
    tl.BackgroundTransparency=1; tl.Text=titleTxt
    tl.Font=Enum.Font.GothamBold; tl.TextSize=10; tl.TextColor3=C.TXT
    tl.TextXAlignment=Enum.TextXAlignment.Left; tl.ZIndex=3

    local dl=nil
    if descTxt then
        dl=Instance.new("TextLabel",card)
        dl.Size=UDim2.new(1,-76,0,14); dl.Position=UDim2.new(0,8,0,19)
        dl.BackgroundTransparency=1; dl.Text=descTxt
        dl.Font=Enum.Font.Gotham; dl.TextSize=8; dl.TextColor3=C.SUB
        dl.TextXAlignment=Enum.TextXAlignment.Left; dl.ZIndex=3
    end

    local b=Instance.new("TextButton",card)
    b.Size=UDim2.new(0,60,0,20); b.Position=UDim2.new(1,-66,0.5,-10)
    b.BackgroundColor3=C.ACCENT; b.BorderSizePixel=0; b.Text=btnTxt
    b.Font=Enum.Font.GothamBold; b.TextSize=9; b.TextColor3=C.TXT
    b.AutoButtonColor=false; b.ZIndex=3
    mkCorner(b,6)
    b.MouseButton1Click:Connect(function()
        tween(b, 0.1, {BackgroundColor3=C.CARD2})
        task.delay(0.15, function()
            if b and b.Parent then tween(b, 0.12, {BackgroundColor3=C.ACCENT}) end
        end)
        cb()
    end)
    table.insert(allCards, {card=card, title=titleTxt, desc=dl, tab=tabId})
    return card
end

local function addInput(tabId, titleTxt, defVal, cb)
    local card=Instance.new("Frame",contentScroll)
    card.Size=UDim2.new(1,-8,0,32)
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card, C.STROKE, 1)
    card.LayoutOrder=#allCards+1
    card.Visible=false

    local tl=Instance.new("TextLabel",card)
    tl.Size=UDim2.new(1,-70,1,0); tl.Position=UDim2.new(0,8,0,0)
    tl.BackgroundTransparency=1; tl.Text=titleTxt..": "..tostring(defVal)
    tl.Font=Enum.Font.GothamBold; tl.TextSize=9; tl.TextColor3=C.TXT
    tl.TextXAlignment=Enum.TextXAlignment.Left; tl.ZIndex=3

    local box=Instance.new("TextBox",card)
    box.Size=UDim2.new(0,50,0,20); box.Position=UDim2.new(1,-56,0.5,-10)
    box.BackgroundColor3=C.CARD2; box.BorderSizePixel=0; box.PlaceholderText="..."
    box.PlaceholderColor3=C.SUB
    box.Text=""; box.ClearTextOnFocus=false
    box.Font=Enum.Font.GothamBold; box.TextSize=9; box.TextColor3=C.TXT
    box.ZIndex=3; mkCorner(box,5); mkStroke(box, C.STROKE, 1)

    box.FocusLost:Connect(function()
        local v=tonumber(box.Text)
        if v then
            local res = cb(v)
            tl.Text = titleTxt..": "..tostring(res ~= nil and res or v)
            box.Text=""
        end
    end)
    table.insert(allCards, {card=card, title=titleTxt, desc=tl, tab=tabId})
    return tl
end

-- ВКЛАДКИ (РУЧНАЯ РАСКЛАДКА + ПЛАВНЫЙ PILL)
local function selectTab(t)
    if not t then return end
    activeTab = t

    -- Плавно двигаем синюю подложку
    tween(activePill, 0.18, {
        Position = t.btn.Position,
        Size = UDim2.new(1,-8,0,32)
    }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    -- Плавно меняем цвета всех вкладок
    for _, x in ipairs(tabs) do
        local on = (x == t)
        tween(x.btn, 0.15, {BackgroundColor3 = on and C.CARD or C.SIDE})
        tween(x.lb, 0.15, {TextColor3 = on and C.TXT or C.SUB})
        tween(x.ul, 0.15, {BackgroundTransparency = on and 0 or 1})
        tween(x.ic, 0.15, {TextTransparency = on and 0 or 0.15})
    end

    -- Плавный выезд контента справа
    contentScroll.Position = UDim2.new(0, SW+18, 0, 60)
    tween(contentScroll, 0.18, {Position = UDim2.new(0, SW+8, 0, 60)})
    tween(contentScroll, 0.15, {CanvasPosition = Vector2.new(0,0)})

    contentHeader.Text = t.emoji.." "..t.label
    contentHeader.TextTransparency = 0.5
    tween(contentHeader, 0.15, {TextTransparency = 0})

    gearPanel.Visible = false
    contentScroll.Visible = true
    contentHeader.Visible = true
    applySearch()
end

local function addTab(id, emoji, label)
    local idx = #tabs
    local btn=Instance.new("TextButton",tabScroll)
    btn.Size=UDim2.new(1,-8,0,32)
    btn.Position=UDim2.new(0,4,0,idx*34+4)
    btn.BackgroundColor3=C.SIDE; btn.BorderSizePixel=0
    btn.BackgroundTransparency=1
    btn.Text=""; btn.AutoButtonColor=false; btn.ZIndex=2
    mkCorner(btn,7)

    local ul=Instance.new("Frame",btn)
    ul.Name="UL"; ul.Size=UDim2.new(0,3,0.55,0); ul.Position=UDim2.new(0,0,0.22,0)
    ul.BackgroundColor3=C.ACCENT; ul.BorderSizePixel=0
    ul.BackgroundTransparency=1; ul.ZIndex=3
    mkCorner(ul,2)

    local ic=Instance.new("TextLabel",btn)
    ic.Size=UDim2.new(0,24,1,0); ic.Position=UDim2.new(0,6,0,0)
    ic.BackgroundTransparency=1; ic.Text=emoji
    ic.Font=Enum.Font.GothamBold; ic.TextSize=13; ic.TextColor3=C.TXT; ic.ZIndex=3

    local lb=Instance.new("TextLabel",btn)
    lb.Size=UDim2.new(1,-32,1,0); lb.Position=UDim2.new(0,30,0,0)
    lb.BackgroundTransparency=1; lb.Text=label
    lb.Font=Enum.Font.GothamBold; lb.TextSize=9; lb.TextColor3=C.SUB
    lb.TextXAlignment=Enum.TextXAlignment.Left; lb.ZIndex=3

    local t={id=id, btn=btn, ic=ic, lb=lb, ul=ul, emoji=emoji, label=label}
    table.insert(tabs,t)

    btn.MouseButton1Click:Connect(function()
        -- Лёгкий отклик на нажатие
        tween(btn, 0.06, {Size = UDim2.new(1,-12,0,31)})
        task.delay(0.06, function()
            if btn and btn.Parent then tween(btn, 0.12, {Size = UDim2.new(1,-8,0,32)}) end
        end)
        selectTab(t)
    end)
    return t
end

local pPlayer=addTab("player","👤","1. ИГРОК")
local pSoft=addTab("soft","🎯","2. СОФТ")
local pSecret=addTab("secret","😈","3. СЕКРЕТ")
local pDed=addTab("ded","🚂","4. DED RAILS")
local pWorld=addTab("world","🌍","5. МИР / УТИЛ.")

tabScroll.CanvasSize=UDim2.new(0,0,0,#tabs*34+10)

-- СОСТОЯНИЕ
local st={
    god=false,noclip=false,fly=false,invis=false,fire=false,fps=false,
    moneyFarm=false,wallbang=false,farmKill=false,
    esp=false,cross=false,aim=false,trig=false,ammo=false,hammer=false,
    noRecoil=false,rapidFire=false,hitbox=false,
    dedAim=false,dedTrig=false,dedEspGold=false,dedEspSilver=false,dedEspBonds=false,dedEspEnt=false,
    fullbright=false,noWeather=false,freecam=false,unlockCam=false,antiAfk=false,autoClick=false,
    aimFilter="all",clickDelay=100,
    speed=16,jump=50,flySpd=65,fov=70,
    flyVel=nil,flyForce=nil,flyGyro=nil,noclipConn=nil,fireEmit=nil,
    espObjs={},dedEspObjs={},savedP={},invisSaved={},hammerCd=0,
    wallSaved={},upH=false,dnH=false,killCd=0,
    fcOrigType=nil,fcOrigSubject=nil,fcCF=nil,
    menuTrans=0, menuScale=1
}

local function low(n) return string.lower(tostring(n)) end
local function hasAny(name,list)
    local l=low(name)
    for _,k in ipairs(list) do if l:find(k,1,true) then return true end end
    return false
end
local function isPlayerOrChar(obj)
    local p=obj
    while p and p~=WS do
        if p==LP or p==LP.Character then return true end
        local ok=pcall(function() return Players:GetPlayerFromCharacter(p) end)
        if ok and Players:GetPlayerFromCharacter(p) then return true end
        p=p.Parent
    end
    return false
end

local function setNoclip(s)
    st.noclip=s
    if s then
        if st.noclipConn then return end
        st.noclipConn=RS.Stepped:Connect(function()
            if not st.noclip then return end
            local c=LP.Character; if not c then return end
            for _,p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end
            end
        end)
    else
        if st.noclipConn then st.noclipConn:Disconnect(); st.noclipConn=nil end
        local c=LP.Character
        if c then for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=true end
        end end
    end
end

local function setInvis(s)
    st.invis=s
    local c=LP.Character; if not c then return end
    if s then
        st.invisSaved={}
        for _,p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") or p:IsA("Decal") then
                st.invisSaved[p]=p.Transparency; p.Transparency=1
            end
        end
    else
        for p,tr in pairs(st.invisSaved) do if p and p.Parent then p.Transparency=tr end end
        st.invisSaved={}
    end
end

local function setFire(s)
    st.fire=s
    local c=LP.Character; if not c then return end
    local rp=c:FindFirstChild("HumanoidRootPart"); if not rp then return end
    if s then
        if st.fireEmit then st.fireEmit:Destroy() end
        local att=Instance.new("Attachment",rp); att.Position=Vector3.new(0,0,2.5)
        local f=Instance.new("ParticleEmitter",att)
        f.Texture="rbxassetid://243660358"; f.Rate=45
        f.Lifetime=NumberRange.new(0.4,0.8); f.Speed=NumberRange.new(2,5)
        f.SpreadAngle=Vector2.new(25,25)
        f.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.5),NumberSequenceKeypoint.new(1,0)})
        f.Color=ColorSequence.new(Color3.fromRGB(255,200,50),Color3.fromRGB(255,60,0))
        f.LightEmission=1; st.fireEmit=f
    else
        if st.fireEmit then st.fireEmit:Destroy(); st.fireEmit=nil end
    end
end

local function setFpsBoost(s)
    st.fps=s
    if s then
        st.savedP={}
        for _,d in ipairs(WS:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") then
                table.insert(st.savedP,{o=d,e=d.Enabled}); pcall(function() d.Enabled=false end)
            end
        end
        fixClouds(true)
    else
        for _,i in ipairs(st.savedP) do
            if i.o and i.o.Parent then pcall(function() i.o.Enabled=i.e end) end
        end
        st.savedP={}
        fixClouds(false)
    end
end

-- ПОЛЁТ
local flyU=Instance.new("TextButton",mGui)
flyU.Size=UDim2.new(0,38,0,38); flyU.Position=UDim2.new(1,-86,1,-104)
flyU.BackgroundColor3=C.CARD; flyU.BorderSizePixel=0; flyU.Text="⬆"
flyU.Font=Enum.Font.GothamBold; flyU.TextSize=18; flyU.TextColor3=C.TXT
flyU.Visible=false; flyU.Active=true; flyU.ZIndex=5
mkCorner(flyU,19); mkStroke(flyU, C.STROKE, 1)

local flyD=Instance.new("TextButton",mGui)
flyD.Size=UDim2.new(0,38,0,38); flyD.Position=UDim2.new(1,-86,1,-60)
flyD.BackgroundColor3=C.CARD; flyD.BorderSizePixel=0; flyD.Text="⬇"
flyD.Font=Enum.Font.GothamBold; flyD.TextSize=18; flyD.TextColor3=C.TXT
flyD.Visible=false; flyD.Active=true; flyD.ZIndex=5
mkCorner(flyD,19); mkStroke(flyD, C.STROKE, 1)

flyU.MouseButton1Down:Connect(function() st.upH=true end)
flyU.MouseButton1Up:Connect(function() st.upH=false end)
flyU.MouseLeave:Connect(function() st.upH=false end)
flyD.MouseButton1Down:Connect(function() st.dnH=true end)
flyD.MouseButton1Up:Connect(function() st.dnH=false end)
flyD.MouseLeave:Connect(function() st.dnH=false end)

local controls=nil
task.spawn(function()
    for _=1,15 do
        local ok,res=pcall(function()
            local ps2=LP:FindFirstChild("PlayerScripts"); if not ps2 then return nil end
            local pm=ps2:FindFirstChild("PlayerModule"); if not pm then return nil end
            local mod=require(pm); return mod:GetControls()
        end)
        if ok and res then controls=res; break end
        task.wait(0.5)
    end
end)

local function setFly(s)
    local c=LP.Character; if not c then return end
    local rp=c:FindFirstChild("HumanoidRootPart")
    local h=c:FindFirstChildOfClass("Humanoid")
    if not rp or not h then return end
    st.fly=s; flyU.Visible=s; flyD.Visible=s
    if s then
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
        st.flyForce=Instance.new("BodyForce",rp)
        st.flyForce.Force=Vector3.new(0,rp.AssemblyMass*WS.Gravity,0)
        st.flyVel=Instance.new("BodyVelocity",rp)
        st.flyVel.Velocity=Vector3.new(0,0,0); st.flyVel.MaxForce=Vector3.new(5e4,5e4,5e4)
        st.flyGyro=Instance.new("BodyGyro",rp)
        st.flyGyro.P=3e3; st.flyGyro.MaxTorque=Vector3.new(0,5e4,0); st.flyGyro.CFrame=rp.CFrame
        h.WalkSpeed=0
    else
        if st.flyForce then st.flyForce:Destroy(); st.flyForce=nil end
        if st.flyVel then st.flyVel:Destroy(); st.flyVel=nil end
        if st.flyGyro then st.flyGyro:Destroy(); st.flyGyro=nil end
        h.WalkSpeed=st.speed
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end
    end
end

RS.Heartbeat:Connect(function()
    if st.fly and st.flyVel and st.flyGyro then
        local c=LP.Character; if not c then return end
        local rp=c:FindFirstChild("HumanoidRootPart"); if not rp then return end
        local cam=WS.CurrentCamera; if not cam then return end
        if st.flyForce then st.flyForce.Force=Vector3.new(0,rp.AssemblyMass*WS.Gravity,0) end
        local mv=Vector3.new(0,0,0)
        if controls then
            local ok,v=pcall(function() return controls:GetMoveVector() end)
            if ok and v then mv=v end
        end
        if mv.Magnitude<0.05 and UIS.KeyboardEnabled then
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv+=Vector3.new(0,0,-1) end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv+=Vector3.new(0,0,1) end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv+=Vector3.new(-1,0,0) end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv+=Vector3.new(1,0,0) end
        end
        local wd=cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X,0,mv.Z))
        local wm=Vector3.new(0,0,0)
        if wd.Magnitude>0.05 then wm=wd.Unit*st.flySpd end
        local vert=0
        if st.upH or UIS:IsKeyDown(Enum.KeyCode.Space) then vert=1
        elseif st.dnH or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vert=-1 end
        st.flyVel.Velocity=wm+Vector3.new(0,vert*45,0)
        local pos=rp.Position
        local flat=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)
        if flat.Magnitude<0.01 then flat=Vector3.new(0,0,-1) end
        st.flyGyro.CFrame=CFrame.lookAt(pos,pos+flat.Unit)
    end
end)

-- БАН ХАММЕР
local function buildHammer(parent)
    local h=Instance.new("Part",parent)
    h.Size=Vector3.new(0.4,4.2,0.4); h.Color=Color3.fromRGB(18,18,18)
    h.Material=Enum.Material.Metal; h.CanCollide=false
    local hd=Instance.new("Part",parent)
    hd.Shape=Enum.PartType.Cylinder; hd.Size=Vector3.new(2.8,2.3,2.3)
    hd.Color=Color3.fromRGB(35,80,190); hd.Material=Enum.Material.Metal; hd.CanCollide=false
    hd.CFrame=h.CFrame*CFrame.new(0,2.2,0)
    local b1=Instance.new("Part",parent)
    b1.Shape=Enum.PartType.Cylinder; b1.Size=Vector3.new(0.45,2.55,2.55)
    b1.Color=Color3.fromRGB(45,45,52); b1.Material=Enum.Material.Metal; b1.CanCollide=false
    b1.CFrame=h.CFrame*CFrame.new(1.35,2.2,0)
    local b2=b1:Clone(); b2.CFrame=h.CFrame*CFrame.new(-1.35,2.2,0); b2.Parent=parent
    for i=1,8 do
        local sp=Instance.new("Part",parent)
        sp.Size=Vector3.new(0.6,0.15,0.15); sp.Color=Color3.fromRGB(10,10,10)
        sp.Material=Enum.Material.Metal; sp.CanCollide=false
        sp.CFrame=h.CFrame*CFrame.new((i%2==0) and 0.3 or -0.3,-1.6+(i-1)*0.45,0)
    end
    for _,p in ipairs(parent:GetChildren()) do
        if p:IsA("BasePart") and p~=h then
            local w=Instance.new("WeldConstraint"); w.Part0=h; w.Part1=p; w.Parent=h
        end
    end
    return h
end

local function giveHammer()
    local bp=LP:FindFirstChildOfClass("Backpack"); if not bp then return end
    local old=bp:FindFirstChild("Бан Хаммер"); if old then old:Destroy() end
    if LP.Character then
        local o2=LP.Character:FindFirstChild("Бан Хаммер"); if o2 then o2:Destroy() end
    end
    local tool=Instance.new("Tool",bp)
    tool.Name="Бан Хаммер"; tool.RequiresHandle=true; tool.CanBeDropped=false
    buildHammer(tool)
    tool.Activated:Connect(function()
        if st.hammer then
            local now=tick(); if now-st.hammerCd<1.5 then return end
            st.hammerCd=now
            local c=LP.Character; local hrp=c and c:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            local pos=hrp.Position
            local an=Instance.new("Model",WS); an.Name="HamAnim"
            local ah=buildHammer(an); an.PrimaryPart=ah
            an:PivotTo(hrp.CFrame*CFrame.new(0,2.2,-2.2)*CFrame.Angles(math.rad(-75),0,0))
            task.wait(0.12)
            an:PivotTo(hrp.CFrame*CFrame.new(0,2.2,-2.2)*CFrame.Angles(math.rad(65),0,0))
            task.wait(0.08); an:Destroy()
            task.delay(0.2,function()
                local z=Instance.new("Part",WS)
                z.Shape=Enum.PartType.Cylinder; z.Size=Vector3.new(0.2,30,30)
                z.Orientation=Vector3.new(0,0,90)
                z.Position=Vector3.new(pos.X,pos.Y-2.7,pos.Z)
                z.Color=Color3.fromRGB(255,30,30); z.Material=Enum.Material.Neon
                z.Transparency=0.45; z.Anchored=true; z.CanCollide=false
                task.spawn(function()
                    for _=1,10 do
                        for _,p in ipairs(Players:GetPlayers()) do
                            if p~=LP and p.Character then
                                local th=p.Character:FindFirstChild("HumanoidRootPart")
                                if th then
                                    local dx=th.Position.X-pos.X; local dz=th.Position.Z-pos.Z
                                    if math.sqrt(dx*dx+dz*dz)<=15 then
                                        local hum=p.Character:FindFirstChildOfClass("Humanoid")
                                        if hum then pcall(function() hum.Health=0 end) end
                                    end
                                end
                            end
                        end
                        task.wait(0.1)
                    end
                    if z and z.Parent then z:Destroy() end
                end)
            end)
        end
    end)
end

-- ESP ИГРОКОВ
local function updESP()
    for _,o in ipairs(st.espObjs) do if o and o.Destroy then o:Destroy() end end
    st.espObjs={}
    if not st.esp then return end
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            local hl=Instance.new("Highlight",mGui)
            hl.Adornee=p.Character; hl.FillTransparency=1
            hl.OutlineTransparency=0; hl.OutlineColor=C.TXT
            table.insert(st.espObjs,hl)
        end
    end
end
task.spawn(function() while true do task.wait(1); if st.esp then updESP() end end end)

-- ПРИЦЕЛ
local chGui
local function setCross(s)
    st.cross=s
    if s then
        if chGui then chGui:Destroy() end
        chGui=Instance.new("ScreenGui"); chGui.Name="CrosshairGui"
        chGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
        chGui.ResetOnSpawn=false; chGui.IgnoreGuiInset=true
        chGui.DisplayOrder=60; chGui.Parent=uiParent
        for _,d in ipairs({{2,10,0.5,-1,0.5,-16},{2,10,0.5,-1,0.5,6},{10,2,0.5,-16,0.5,-1},{10,2,0.5,6,0.5,-1}}) do
            local f=Instance.new("Frame",chGui)
            f.Size=UDim2.new(0,d[1],0,d[2]); f.Position=UDim2.new(d[3],d[4],d[5],d[6])
            f.BackgroundColor3=C.TXT; f.BorderSizePixel=0
        end
    else
        if chGui then chGui:Destroy(); chGui=nil end
    end
end

-- DED СУЩНОСТИ
local DED_ENT_WORDS={"оборот","werewolf","зомби","zombie","медлен","slow","быстр","fast",
    "вампир","vampire","enemy","враг","монстр","monster","сущност","undead","walker","horde"}
local DED_FRIENDLY_WORDS={"friendly","trader","торгов","ally","союз","kid","child","ребен",
    "horse","лошад","train","поезд","camp","лагер","npc_friendly"}
local DED_GOLD_WORDS={"gold","золот"}
local DED_SILVER_WORDS={"silver","серебр"}
local DED_BOND_WORDS={"bond","облигац"}

local function isDedEntity(model)
    if not model or model==LP.Character then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if isPlayerOrChar(model) then return false end
    if hasAny(model.Name,DED_FRIENDLY_WORDS) then return false end
    local hum=model:FindFirstChildOfClass("Humanoid")
    local head=model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
    if not head or not head:IsA("BasePart") then return false end
    if hum and hum.Health<=0 then return false end
    if hasAny(model.Name,DED_ENT_WORDS) then return true end
    if hum then return true end
    return false
end

local function aimName(f)
    if f=="players" then return "ИГРОКИ"
    elseif f=="entities" then return "СУЩНОСТИ"
    else return "ВСЕ" end
end

local function getTarget(maxD)
    local cam=WS.CurrentCamera; if not cam then return nil end
    local org=cam.CFrame.Position; local lk=cam.CFrame.LookVector
    local best,bd=nil,-1
    local function check(hd)
        if not hd or not hd:IsA("BasePart") then return end
        local d=(hd.Position-org).Magnitude
        if d<=maxD and d>0.5 then
            local dot=(hd.Position-org).Unit:Dot(lk)
            if dot>bd and dot>0.80 then best,bd=hd,dot end
        end
    end
    if st.aimFilter=="all" or st.aimFilter=="players" then
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and p.Character and not (LP.Team and p.Team and p.Team==LP.Team) then
                check(p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart"))
            end
        end
    end
    if st.aimFilter=="all" or st.aimFilter=="entities" then
        for _,d in ipairs(WS:GetDescendants()) do
            if d:IsA("Model") and isDedEntity(d) then
                check(d:FindFirstChild("Head") or d:FindFirstChild("HumanoidRootPart")
                    or d:FindFirstChild("UpperTorso") or d:FindFirstChild("Torso"))
            end
        end
    end
    return best
end

RS.RenderStepped:Connect(function()
    if st.aim then
        local t=getTarget(500)
        if t then local cam=WS.CurrentCamera; cam.CFrame=CFrame.lookAt(cam.CFrame.Position,t.Position) end
    end
end)
RS.Heartbeat:Connect(function()
    if st.trig then
        local t=getTarget(300)
        if t then
            local c=LP.Character; local tl=c and c:FindFirstChildOfClass("Tool")
            if tl then pcall(function() tl:Activate() end) end
        end
    end
end)

-- ОТДАЧА / СКОРОСТРЕЛ
task.spawn(function()
    while true do
        task.wait(0.12)
        if st.noRecoil or st.rapidFire then
            local c=LP.Character
            local conts={}
            if c then table.insert(conts,c) end
            local bp=LP:FindFirstChildOfClass("Backpack"); if bp then table.insert(conts,bp) end
            for _,co in ipairs(conts) do
                for _,d in ipairs(co:GetDescendants()) do
                    if d:IsA("NumberValue") or d:IsA("IntValue") then
                        local n=low(d.Name)
                        if st.noRecoil and (n:find("recoil") or n:find("spread") or n:find("отдач") or n:find("разброс")) then
                            pcall(function() d.Value=0 end)
                        end
                        if st.rapidFire and (n:find("firerate") or n:find("cooldown") or n:find("delay") or n:find("reload")) then
                            pcall(function() d.Value=0.01 end)
                        end
                    end
                end
            end
        end
        if st.rapidFire then
            local c=LP.Character; local tl=c and c:FindFirstChildOfClass("Tool")
            if tl then
                local pressed=false
                pcall(function()
                    pressed=UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                    if not pressed and UIS.TouchEnabled then pressed=true end
                end)
                if pressed then pcall(function() tl:Activate() end) end
            end
        end
    end
end)

-- ХИТБОКС
local hitboxSaved={}
local function clearHitbox()
    for part,data in pairs(hitboxSaved) do
        if part and part.Parent then
            pcall(function() part.Size=data.sz; part.CanCollide=data.cc; part.Transparency=data.tr end)
        end
    end
    hitboxSaved={}
end
local function applyHitbox()
    local function expand(model)
        if not model or model==LP.Character then return end
        for _,part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") and (part.Name=="Head" or part.Name=="HumanoidRootPart"
                or part.Name=="UpperTorso" or part.Name=="Torso") then
                if not hitboxSaved[part] then
                    hitboxSaved[part]={sz=part.Size,cc=part.CanCollide,tr=part.Transparency}
                    pcall(function()
                        part.Size=Vector3.new(12,12,12)
                        part.CanCollide=false; part.Transparency=0.55
                    end)
                end
            end
        end
    end
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then expand(p.Character) end
    end
    for _,d in ipairs(WS:GetDescendants()) do
        if d:IsA("Model") and d~=LP.Character and d:FindFirstChildOfClass("Humanoid")
            and not Players:GetPlayerFromCharacter(d) then expand(d) end
    end
end
task.spawn(function()
    while true do task.wait(0.4); if st.hitbox then applyHitbox() end end
end)

-- ПАТРОНЫ / ДЕНЬГИ
task.spawn(function()
    while true do
        task.wait(0.2)
        if st.ammo then
            local c=LP.Character; local conts={}
            if c then table.insert(conts,c) end
            local bp=LP:FindFirstChildOfClass("Backpack"); if bp then table.insert(conts,bp) end
            for _,co in ipairs(conts) do
                for _,d in ipairs(co:GetDescendants()) do
                    if d:IsA("IntValue") or d:IsA("NumberValue") then
                        local n=low(d.Name)
                        if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("bullet") then
                            pcall(function() d.Value=9999 end)
                        end
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        if st.moneyFarm then
            local names={"cash","coins","coin","money","diamond","gem",
                "рубл","деньг","бабк","gold","золот","bond","dollar","доллар","$"}
            local function addVal(d)
                if d:IsA("IntValue") or d:IsA("NumberValue") then
                    local n=low(d.Name)
                    for _,k in ipairs(names) do
                        if n:find(k,1,true) then pcall(function() d.Value=d.Value+500 end); break end
                    end
                end
            end
            local roots={LP,LP:FindFirstChild("leaderstats"),LP:FindFirstChild("Stats"),
                LP:FindFirstChild("Values"),LP.Character,PG,WS,Rep}
            for _,root in ipairs(roots) do
                if root then for _,d in ipairs(root:GetDescendants()) do addVal(d) end end
            end
        end
    end
end)

-- СТЕНЫ
local function isGroundPart(p)
    local n=low(p.Name)
    for _,k in ipairs({"ground","floor","baseplate","base","земл","пол","grass","трава"}) do
        if n:find(k,1,true) then return true end
    end
    return false
end
local function applyWallbang()
    for _,d in ipairs(WS:GetDescendants()) do
        if d:IsA("BasePart") and not isPlayerOrChar(d) and not isGroundPart(d) then
            if st.wallSaved[d]==nil then
                st.wallSaved[d]={cc=d.CanCollide,ltm=d.LocalTransparencyModifier}
            end
            pcall(function()
                d.CanCollide=false
                if d.Size.X>2 or d.Size.Y>2 or d.Size.Z>2 then
                    d.LocalTransparencyModifier=math.max(d.LocalTransparencyModifier,0.55)
                end
            end)
        end
    end
end
local function clearWallbang()
    for p,data in pairs(st.wallSaved) do
        if p and p.Parent then
            pcall(function() p.CanCollide=data.cc; p.LocalTransparencyModifier=data.ltm end)
        end
    end
    st.wallSaved={}
end
local function setWallbang(s)
    st.wallbang=s
    if s then applyWallbang() else clearWallbang() end
end
task.spawn(function()
    while true do task.wait(0.5); if st.wallbang then applyWallbang() end end
end)

-- ФАРМ KILL
local function isAllyPlayer(p)
    if p==LP then return true end
    if LP.Team and p.Team and p.Team==LP.Team then return true end
    return false
end
local function getEnemyPlayer()
    local cands={}
    local myPos=Vector3.zero
    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        myPos=LP.Character.HumanoidRootPart.Position
    end
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and not isAllyPlayer(p) and p.Character then
            local valid=true
            if LP.Team and p.Team then
                if p.Team==LP.Team then valid=false end
            elseif LP.Team and not p.Team then valid=false end
            if valid then
                local hum=p.Character:FindFirstChildOfClass("Humanoid")
                local hrp=p.Character:FindFirstChild("HumanoidRootPart")
                if hum and hrp and hum.Health>0 then
                    table.insert(cands,{char=p.Character,hum=hum,hrp=hrp,dist=(hrp.Position-myPos).Magnitude})
                end
            end
        end
    end
    if #cands==0 then return nil end
    table.sort(cands,function(a,b) return a.dist<b.dist end)
    return cands[1]
end
task.spawn(function()
    while true do
        task.wait(0.15)
        if st.farmKill then
            local now=tick()
            if now-st.killCd>=0.15 then
                local t=getEnemyPlayer()
                if t and LP.Character then
                    local myHrp=LP.Character:FindFirstChild("HumanoidRootPart")
                    if myHrp then
                        local ok=pcall(function()
                            local tPos=t.hrp.Position
                            local back=t.hrp.CFrame.LookVector*-3
                            local dest=tPos+back+Vector3.new(0,2,0)
                            LP.Character:PivotTo(CFrame.new(dest))
                            myHrp.CFrame=CFrame.new(dest)
                        end)
                        if ok then
                            task.wait(0.05)
                            pcall(function() t.hum:TakeDamage(999999); t.hum.Health=0 end)
                            local tool=LP.Character:FindFirstChildOfClass("Tool")
                            if tool then pcall(function() tool:Activate() end) end
                            st.killCd=tick()
                        end
                    end
                end
            end
        end
    end
end)

-- DED ТАРГЕТ / ESP
local function getDedEntityTarget(maxD,dotMin)
    local cam=WS.CurrentCamera; if not cam then return nil end
    local org=cam.CFrame.Position; local lk=cam.CFrame.LookVector
    local best,bs=nil,-1
    for _,d in ipairs(WS:GetDescendants()) do
        if d:IsA("Model") and isDedEntity(d) then
            local part=d:FindFirstChild("Head") or d:FindFirstChild("HumanoidRootPart")
                or d:FindFirstChild("UpperTorso") or d:FindFirstChild("Torso")
            if part and part:IsA("BasePart") then
                local diff=part.Position-org; local dist=diff.Magnitude
                if dist<=maxD and dist>0.5 then
                    local dot=diff.Unit:Dot(lk)
                    if dot>=(dotMin or 0.75) and dot>bs then bs=dot; best=d end
                end
            end
        end
    end
    return best
end
local function updDedESP()
    for _,o in ipairs(st.dedEspObjs) do if o and o.Parent then o:Destroy() end end
    st.dedEspObjs={}
    if not (st.dedEspGold or st.dedEspSilver or st.dedEspBonds or st.dedEspEnt) then return end
    local seen={}
    for _,d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and not isPlayerOrChar(d) then
            local root=d:IsA("Model") and d or (d.Parent or d)
            if not seen[root] then
                local match=false
                if st.dedEspEnt and d:IsA("Model") and isDedEntity(d) then match=true
                elseif st.dedEspGold and hasAny(d.Name,DED_GOLD_WORDS) then match=true
                elseif st.dedEspSilver and hasAny(d.Name,DED_SILVER_WORDS) then match=true
                elseif st.dedEspBonds and hasAny(d.Name,DED_BOND_WORDS) then match=true end
                if match then
                    local hl=Instance.new("Highlight",mGui)
                    hl.Adornee=(d:IsA("Model") and d) or d
                    hl.FillTransparency=1; hl.OutlineColor=C.RED
                    hl.OutlineTransparency=0
                    table.insert(st.dedEspObjs,hl); seen[root]=true
                end
            end
        end
    end
end
task.spawn(function()
    while true do
        task.wait(1)
        if st.dedEspGold or st.dedEspSilver or st.dedEspBonds or st.dedEspEnt then updDedESP() end
    end
end)
RS.RenderStepped:Connect(function()
    if st.dedAim then
        local target=getDedEntityTarget(500,0.70)
        if target then
            local part=target:FindFirstChild("Head") or target:FindFirstChild("HumanoidRootPart")
                or target:FindFirstChild("UpperTorso") or target:FindFirstChild("Torso")
            if part and part:IsA("BasePart") and WS.CurrentCamera then
                WS.CurrentCamera.CFrame=CFrame.lookAt(WS.CurrentCamera.CFrame.Position,part.Position)
            end
        end
    end
end)
RS.Heartbeat:Connect(function()
    if st.dedTrig then
        local target=getDedEntityTarget(500,0.90)
        if target then
            local c=LP.Character; local tl=c and c:FindFirstChildOfClass("Tool")
            if tl then pcall(function() tl:Activate() end) end
        end
    end
end)

-- МИР / КАМЕРА
local function updateEnv()
    local off=st.fullbright or st.noWeather
    for eff,orig in pairs(origEffects) do
        if eff and eff.Parent then
            pcall(function() eff.Enabled = (not off) and orig or false end)
        end
    end
    for atmo,data in pairs(origAtmo) do
        if atmo and atmo.Parent then
            pcall(function()
                if off then atmo.Density=0; atmo.Offset=0; atmo.Glare=0; atmo.Haze=0
                else atmo.Density=data.Density; atmo.Offset=data.Offset; atmo.Glare=data.Glare
                    atmo.Haze=data.Haze; atmo.Color=data.Color; atmo.Decay=data.Decay end
            end)
        end
    end
    pcall(function()
        if off then Lighting.FogEnd=100000; Lighting.FogStart=0
        else Lighting.FogEnd=origLight.FogEnd; Lighting.FogStart=origLight.FogStart end
        if st.fullbright then
            Lighting.Brightness=2
            Lighting.Ambient=Color3.fromRGB(200,200,200)
            Lighting.OutdoorAmbient=Color3.fromRGB(200,200,200)
            Lighting.ClockTime=14
        else
            Lighting.Brightness=origLight.Brightness; Lighting.Ambient=origLight.Ambient
            Lighting.OutdoorAmbient=origLight.OutdoorAmbient; Lighting.ClockTime=origLight.ClockTime
        end
    end)
    fixClouds(off)
end

local fcTouchLast=nil
local function setFreecam(s)
    local cam=WS.CurrentCamera; if not cam then return end
    st.freecam=s
    if s then
        st.fcOrigType=cam.CameraType; st.fcOrigSubject=cam.CameraSubject
        st.fcCF=cam.CFrame; cam.CameraType=Enum.CameraType.Scriptable
    else
        pcall(function()
            cam.CameraType=st.fcOrigType or Enum.CameraType.Custom
            cam.CameraSubject=st.fcOrigSubject or (LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"))
        end)
        fcTouchLast=nil
    end
end
RS.RenderStepped:Connect(function(dt)
    if st.freecam then
        local cam=WS.CurrentCamera; if not cam or not st.fcCF then return end
        local mv=Vector3.new(0,0,0)
        if controls then
            local ok,v=pcall(function() return controls:GetMoveVector() end)
            if ok and v then mv=v end
        end
        if mv.Magnitude<0.05 and UIS.KeyboardEnabled then
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv+=Vector3.new(0,0,-1) end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv+=Vector3.new(0,0,1) end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv+=Vector3.new(-1,0,0) end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv+=Vector3.new(1,0,0) end
        end
        if mv.Magnitude>0.05 then
            local dir=st.fcCF:VectorToWorldSpace(Vector3.new(mv.X,0,mv.Z))
            if dir.Magnitude>0.01 then st.fcCF=st.fcCF+dir.Unit*60*dt end
        end
        local vert=0
        if UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then vert=1
        elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then vert=-1 end
        if vert~=0 then st.fcCF=st.fcCF+Vector3.new(0,vert*60*dt,0) end
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            local d=UIS:GetMouseDelta()
            st.fcCF=st.fcCF*CFrame.Angles(-d.Y*0.005,-d.X*0.005,0)
        end
        cam.CFrame=st.fcCF
    end
end)
UIS.InputChanged:Connect(function(i)
    if st.freecam and i.UserInputType==Enum.UserInputType.Touch then
        if fcTouchLast then
            local d=i.Position-fcTouchLast
            if st.fcCF then st.fcCF=st.fcCF*CFrame.Angles(-d.Y*0.003,-d.X*0.003,0) end
        end
        fcTouchLast=i.Position
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.Touch then fcTouchLast=nil end
end)

local origMaxZoom, origMinZoom=nil,nil
local function setUnlockCam(s)
    st.unlockCam=s
    if s then
        if origMaxZoom==nil then
            origMaxZoom=LP.CameraMaxZoomDistance; origMinZoom=LP.CameraMinZoomDistance
        end
        pcall(function() LP.CameraMaxZoomDistance=1000; LP.CameraMinZoomDistance=0.5 end)
    else
        pcall(function()
            LP.CameraMaxZoomDistance=origMaxZoom or 128
            LP.CameraMinZoomDistance=origMinZoom or 0.5
        end)
    end
end
local function setFov(v)
    st.fov=math.clamp(math.floor(v),70,120)
    local cam=WS.CurrentCamera; if cam then cam.FieldOfView=st.fov end
end
local function rejoin()
    pcall(function() TS:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end)
end
local function serverHop()
    local done=false
    pcall(function()
        local url=string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",game.PlaceId)
        local data=Http:JSONDecode(Http:GetAsync(url))
        if data and data.data then
            for _,s in ipairs(data.data) do
                if s.id~=game.JobId and s.playing<s.maxPlayers then
                    TS:TeleportToPlaceInstance(game.PlaceId,s.id,LP)
                    done=true; break
                end
            end
        end
    end)
    if not done then pcall(function() TS:Teleport(game.PlaceId,LP) end) end
end
local function copyJob()
    local text=game.JobId.."\nhttps://www.roblox.com/games/"..game.PlaceId
    local ok=pcall(function()
        if setclipboard then setclipboard(text)
        elseif toclipboard then toclipboard(text)
        elseif Clipboard then Clipboard.set(text) end
    end)
    if not ok then print("[ADMIN_SOFT1] JobId: "..text) end
end

-- АВТО-КЛИКЕР / АФК
task.spawn(function()
    local vu=game:GetService("VirtualUser")
    while true do
        local ms=math.clamp(st.clickDelay or 100,40,300)
        task.wait(ms/1000)
        if st.autoClick then
            pcall(function()
                vu:CaptureController()
                local cam=WS.CurrentCamera
                local pos=cam and Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2) or Vector2.new(400,300)
                vu:ClickButton1(pos)
            end)
        end
    end
end)
task.spawn(function()
    while true do
        task.wait(60)
        if st.antiAfk then
            pcall(function()
                local vu=game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton1(Vector2.new(math.random(50,500),math.random(50,500)))
            end)
        end
    end
end)

-- ============================================================
--  НАПОЛНЕНИЕ ВКЛАДОК
-- ============================================================

-- 1. ИГРОК
addToggle("player","Бессмертие","Health = MaxHealth, отключение BreakJoints",st.god,function(v) st.god=v end)
addToggle("player","Ноуклип","Проход сквозь объекты",st.noclip,function(v) setNoclip(v) end)
addToggle("player","Полёт","Джойстик по камере + ⬆/⬇",st.fly,function(v) setFly(v) end)
addToggle("player","Невидимость","Прозрачность частей и декалей",st.invis,function(v) setInvis(v) end)
addToggle("player","Огонь сзади","Частицы пламени за спиной",st.fire,function(v) setFire(v) end)
addToggle("player","Буст ФПС","Отключает частицы, трейлы, дым",st.fps,function(v) setFpsBoost(v) end)
addToggle("player","Бан Хаммер","Молот: зона 15 studs, урон 1 сек",st.hammer,function(v)
    if v then giveHammer() end
end)
addToggle("player","+500 Cash/Coins/сек","Cash, Coins, Money, Diamonds, Gems…",st.moneyFarm,function(v) st.moneyFarm=v end)
addInput("player","Скорость",16,function(v)
    st.speed=math.clamp(math.floor(v),12,500)
    return st.speed
end)
addInput("player","Прыжок",50,function(v)
    st.jump=math.clamp(math.floor(v),50,500)
    return st.jump
end)
addInput("player","Скор. полёта",65,function(v)
    st.flySpd=math.clamp(math.floor(v),20,200)
    return st.flySpd
end)

-- 2. СОФТ
addToggle("soft","Крестный прицел","4 белые линии в центре",st.cross,function(v) setCross(v) end)
addToggle("soft","Аим бот","500 studs, игнорирует союзников",st.aim,function(v) st.aim=v end)
addToggle("soft","Триггер бот","300 studs, авто-выстрел",st.trig,function(v) st.trig=v end)
addAction("soft","Фильтр аимбота","ВСЕ / ИГРОКИ / СУЩНОСТИ","ВСЕ",function()
    if st.aimFilter=="all" then st.aimFilter="players"
    elseif st.aimFilter=="players" then st.aimFilter="entities"
    else st.aimFilter="all" end
    for _,c in ipairs(allCards) do
        if c.title=="Фильтр аимбота" then
            local b=c.card:FindFirstChildOfClass("TextButton")
            if b then b.Text=aimName(st.aimFilter) end
        end
    end
end)
addToggle("soft","ESP (белая обводка)","Подсветка других игроков",st.esp,function(v) st.esp=v; updESP() end)
addToggle("soft","Беск. патроны","9999 в ammo/clip/mag/bullet",st.ammo,function(v) st.ammo=v end)
addToggle("soft","Стрельба сквозь стены","Отключает коллизию стен локально",st.wallbang,function(v) setWallbang(v) end)
addToggle("soft","Без отдачи/разброса","Recoil/Spread = 0",st.noRecoil,function(v) st.noRecoil=v end)
addToggle("soft","Скорострельность","FireRate/Cooldown/Delay = 0.01",st.rapidFire,function(v) st.rapidFire=v end)
addToggle("soft","Хитбокс (зона)","Увеличивает зону попадания до 12x12x12",st.hitbox,function(v)
    st.hitbox=v
    if v then applyHitbox() else clearHitbox() end
end)
addToggle("soft","ФАРМ KILL (игроки-враги)","ТП к врагу и убийство",st.farmKill,function(v) st.farmKill=v end)

-- 3. СЕКРЕТ
local function tpCursor()
    local cam=WS.CurrentCamera; local c=LP.Character
    if not cam or not c then return end
    local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
    local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances={c}
    local hit=WS:Raycast(ray.Origin,ray.Direction*2000,rp)
    if hit then
        local hrp=c:FindFirstChild("HumanoidRootPart")
        if hrp then
            local cf=CFrame.new(hit.Position+Vector3.new(0,3,0))
            pcall(function() c:PivotTo(cf) end); pcall(function() hrp.CFrame=cf end)
        end
    end
end
addAction("secret","ТП по прицелу","Рейкаст из центра экрана","ТП",tpCursor)
addAction("secret","Телепортировать всех ко мне","Стягивает врагов к тебе","ТП",function()
    local c=LP.Character; local hrp=c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _,p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            pcall(function() p.Character:PivotTo(hrp.CFrame*CFrame.new(math.random(-4,4),0,math.random(-4,4))) end)
        end
    end
end)
addAction("secret","Убить всех врагов","Health = 0 у вражеских игроков","Убить",function()
    for _,p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            local h=p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.Health=0 end) end
        end
    end
end)
addAction("secret","Замедлить всех до 5","WalkSpeed = 5 у врагов","Замед.",function()
    for _,p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            local h=p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.WalkSpeed=5 end) end
        end
    end
end)
addAction("secret","Выйти с сервера","Kick текущего игрока","Выйти",function()
    pcall(function() LP:Kick("Выход") end)
end)

-- 4. DED RAILS
addToggle("ded","Аим бот (сущности, 500)","Оборотень, зомби, вампир, ИИ-враги",st.dedAim,function(v) st.dedAim=v end)
addToggle("ded","Триггер бот (сущности, 500)","Авто-выстрел при наведении",st.dedTrig,function(v) st.dedTrig=v end)
addToggle("ded","Ноуклип (DED)","Синхронизирован с основным ноуклипом",st.noclip,function(v) setNoclip(v) end)
addAction("ded","ТП к поезду","Ищет Train/Locomotive/Поезд","ТП",function()
    local words={"train","locomotive","поезд","вагон","engine","rail"}
    for _,d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and hasAny(d.Name,words) then
            local ok,cf=pcall(function() return d:IsA("Model") and d:GetPivot() or d.CFrame end)
            if ok and cf then
                local c=LP.Character; local hrp=c and c:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local dest=cf.Position+Vector3.new(0,4,0)
                    pcall(function() c:PivotTo(CFrame.new(dest)) end)
                    pcall(function() hrp.CFrame=CFrame.new(dest) end)
                end
                break
            end
        end
    end
end)
addToggle("ded","ESP Золото","Подсветка золота (красным)",st.dedEspGold,function(v) st.dedEspGold=v; updDedESP() end)
addToggle("ded","ESP Серебро","Подсветка серебра (красным)",st.dedEspSilver,function(v) st.dedEspSilver=v; updDedESP() end)
addToggle("ded","ESP Облигации","Подсветка облигаций (красным)",st.dedEspBonds,function(v) st.dedEspBonds=v; updDedESP() end)
addToggle("ded","ESP Сущности (ИИ-враги)","Подсветка вражеских NPC (красным)",st.dedEspEnt,function(v) st.dedEspEnt=v; updDedESP() end)

-- 5. МИР / УТИЛИТЫ
addToggle("world","Фуллбрайт","Отключает туман/эффекты, яркий свет",st.fullbright,function(v) st.fullbright=v; updateEnv() end)
addToggle("world","Убрать туман/погоду","Отключает эффекты и туман",st.noWeather,function(v) st.noWeather=v; updateEnv() end)
addToggle("world","Свободная камера","Джойстик/WASD, ПКМ/свайп — вращение",st.freecam,function(v) setFreecam(v) end)
addToggle("world","Вид от 3-го лица","Снимает лимит отдаления (1000)",st.unlockCam,function(v) setUnlockCam(v) end)
addInput("world","Поле зрения (FOV)",70,function(v)
    setFov(v)
    return st.fov
end)
addToggle("world","Авто-кликер","Клик в центр экрана с задержкой",st.autoClick,function(v) st.autoClick=v end)
addInput("world","Клик (мс)",100,function(v)
    st.clickDelay=math.clamp(math.floor(v),40,300)
    return st.clickDelay
end)
addAction("world","Перезаход (Rejoin)","Переподключение к серверу","Go",rejoin)
addAction("world","Смена сервера (Server Hop)","Ищет другой сервер игры","Go",serverHop)
addToggle("world","Анти-АФК","Эмуляция клика каждые 60 сек",st.antiAfk,function(v) st.antiAfk=v end)
addAction("world","Копировать JobId / Ссылку","JobId + ссылка на игру в буфер","Copy",copyJob)

-- ФИЛЬТР ПОИСКА (ПОКАЗ КАРТОЧЕК АКТИВНОЙ ВКЛАДКИ)
applySearch = function()
    local q = string.lower(searchBox.Text or "")
    local activeId = activeTab and activeTab.id or "player"
    for _, c in ipairs(allCards) do
        local match = (q == "") or (string.find(string.lower(c.title), q, 1, true) ~= nil)
        if c.card then
            c.card.Visible = match and (c.tab == activeId)
        end
    end
end
searchBox:GetPropertyChangedSignal("Text"):Connect(function() applySearch() end)

-- ============================================================
--  ШЕСТЕРЁНКА (НАСТРОЙКИ)
-- ============================================================
gearPanel=Instance.new("Frame",mFrame)
gearPanel.Size=UDim2.new(1-SW-16,1,-68)
gearPanel.Position=UDim2.new(0,SW+8,0,60)
gearPanel.BackgroundTransparency=1; gearPanel.Visible=false; gearPanel.ZIndex=2

local gearTop=Instance.new("Frame",gearPanel)
gearTop.Size=UDim2.new(1,-8,0,24); gearTop.Position=UDim2.new(0,0,0,0)
gearTop.BackgroundTransparency=1; gearTop.ZIndex=2

local gHeader=Instance.new("TextLabel",gearTop)
gHeader.Size=UDim2.new(1,-60,1,0); gHeader.Position=UDim2.new(0,0,0,0)
gHeader.BackgroundTransparency=1; gHeader.Text="⚙ Настройки"
gHeader.Font=Enum.Font.GothamBold; gHeader.TextSize=11; gHeader.TextColor3=C.TXT
gHeader.TextXAlignment=Enum.TextXAlignment.Left; gHeader.ZIndex=3

local bBack=Instance.new("TextButton",gearTop)
bBack.Size=UDim2.new(0,54,0,20); bBack.Position=UDim2.new(1,-54,0,2)
bBack.BackgroundColor3=C.CARD2; bBack.BorderSizePixel=0; bBack.Text="Назад"
bBack.Font=Enum.Font.GothamBold; bBack.TextSize=9; bBack.TextColor3=C.TXT
bBack.AutoButtonColor=false; bBack.ZIndex=3; mkCorner(bBack,6)
bBack.MouseButton1Click:Connect(function()
    gearPanel.Visible=false
    contentScroll.Visible=true
    contentHeader.Visible=true
    if activeTab then
        contentHeader.Text=activeTab.emoji.." "..activeTab.label
        applySearch()
    end
end)

gearList=Instance.new("ScrollingFrame",gearPanel)
gearList.Size=UDim2.new(1,-8,1,-28); gearList.Position=UDim2.new(0,0,0,28)
gearList.BackgroundTransparency=1; gearList.BorderSizePixel=0
gearList.ScrollBarThickness=2; gearList.ScrollBarImageColor3=C.ACCENT
gearList.CanvasSize=UDim2.new(0,0,0,0)
gearList.AutomaticCanvasSize=Enum.AutomaticSize.Y
gearList.ZIndex=2

local gLay=Instance.new("UIListLayout",gearList)
gLay.Padding=UDim.new(0,5); gLay.SortOrder=Enum.SortOrder.LayoutOrder

local function mkGearToggle(titleTxt, descTxt, init, cb)
    local card=Instance.new("Frame",gearList)
    card.Size=UDim2.new(1,-8,0,descTxt and 40 or 32)
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card,C.STROKE,1)
    local tl=Instance.new("TextLabel",card)
    tl.Size=UDim2.new(1,-40,0,14); tl.Position=UDim2.new(0,8,0,5)
    tl.BackgroundTransparency=1; tl.Text=titleTxt
    tl.Font=Enum.Font.GothamBold; tl.TextSize=10; tl.TextColor3=C.TXT
    tl.TextXAlignment=Enum.TextXAlignment.Left; tl.ZIndex=3
    if descTxt then
        local dl=Instance.new("TextLabel",card)
        dl.Size=UDim2.new(1,-40,0,14); dl.Position=UDim2.new(0,8,0,19)
        dl.BackgroundTransparency=1; dl.Text=descTxt
        dl.Font=Enum.Font.Gotham; dl.TextSize=8; dl.TextColor3=C.SUB
        dl.TextXAlignment=Enum.TextXAlignment.Left; dl.ZIndex=3
    end
    local setT=mkToggle(card,init,cb)
    return setT
end

local function mkGearBtn(titleTxt, descTxt, btnTxt, cb)
    local card=Instance.new("Frame",gearList)
    card.Size=UDim2.new(1,-8,0,descTxt and 40 or 32)
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card,C.STROKE,1)
    local tl=Instance.new("TextLabel",card)
    tl.Size=UDim2.new(1,-76,0,14); tl.Position=UDim2.new(0,8,0,5)
    tl.BackgroundTransparency=1; tl.Text=titleTxt
    tl.Font=Enum.Font.GothamBold; tl.TextSize=10; tl.TextColor3=C.TXT
    tl.TextXAlignment=Enum.TextXAlignment.Left; tl.ZIndex=3
    if descTxt then
        local dl=Instance.new("TextLabel",card)
        dl.Size=UDim2.new(1,-76,0,14); dl.Position=UDim2.new(0,8,0,19)
        dl.BackgroundTransparency=1; dl.Text=descTxt
        dl.Font=Enum.Font.Gotham; dl.TextSize=8; dl.TextColor3=C.SUB
        dl.TextXAlignment=Enum.TextXAlignment.Left; dl.ZIndex=3
    end
    local b=Instance.new("TextButton",card)
    b.Size=UDim2.new(0,60,0,20); b.Position=UDim2.new(1,-66,0.5,-10)
    b.BackgroundColor3=C.ACCENT; b.BorderSizePixel=0; b.Text=btnTxt
    b.Font=Enum.Font.GothamBold; b.TextSize=9; b.TextColor3=C.TXT
    b.AutoButtonColor=false; b.ZIndex=3; mkCorner(b,6)
    b.MouseButton1Click:Connect(function()
        tween(b, 0.1, {BackgroundColor3=C.CARD2})
        task.delay(0.15,function()
            if b and b.Parent then tween(b, 0.12, {BackgroundColor3=C.ACCENT}) end
        end)
        cb()
    end)
    return b
end

local function setMenuTrans(v)
    st.menuTrans=math.clamp(v,0,0.8)
    mFrame.BackgroundTransparency=st.menuTrans
    side.BackgroundTransparency=st.menuTrans
end
local function setMenuScale(s)
    st.menuScale=math.clamp(s,0.8,1.2)
    if uiscale then uiscale.Scale=st.menuScale end
end
local function saveCfg()
    local cfg={speed=st.speed,jump=st.jump,flySpd=st.flySpd,fov=st.fov,
        clickDelay=st.clickDelay,aimFilter=st.aimFilter,
        menuTrans=st.menuTrans,menuScale=st.menuScale}
    pcall(function()
        if writefile then writefile("ADMIN_SOFT1_cfg.json",Http:JSONEncode(cfg)) end
    end)
    _G.__adminSoftCfg=cfg
end
local function loadCfg()
    local cfg=nil
    pcall(function()
        if isfile and isfile("ADMIN_SOFT1_cfg.json") then
            cfg=Http:JSONDecode(readfile("ADMIN_SOFT1_cfg.json"))
        end
    end)
    if not cfg then cfg=_G.__adminSoftCfg end
    if cfg and type(cfg)=="table" then
        if cfg.speed then st.speed=cfg.speed end
        if cfg.jump then st.jump=cfg.jump end
        if cfg.flySpd then st.flySpd=cfg.flySpd end
        if cfg.fov then setFov(cfg.fov) end
        if cfg.clickDelay then st.clickDelay=cfg.clickDelay end
        if cfg.aimFilter then st.aimFilter=cfg.aimFilter end
        if cfg.menuTrans then setMenuTrans(cfg.menuTrans) end
        if cfg.menuScale then setMenuScale(cfg.menuScale) end
    end
end

mkGearToggle("ФПС/Пинг","Отдельное окно с FPS и пингом",false,function(v)
    fpsEnabled=v
    if v then
        if not infoB then
            infoB=Instance.new("Frame",mGui)
            infoB.Size=UDim2.new(0,135,0,24); infoB.Position=UDim2.new(1,-145,0,10)
            infoB.BackgroundColor3=C.CARD; infoB.BackgroundTransparency=0.1
            infoB.BorderSizePixel=0; infoB.Active=true; infoB.ZIndex=15
            mkCorner(infoB,7); mkStroke(infoB,C.STROKE,1)
            drag(infoB)
            local infoL=Instance.new("TextLabel",infoB)
            infoL.Size=UDim2.new(1,-6,1,-2); infoL.Position=UDim2.new(0,3,0,1)
            infoL.BackgroundTransparency=1; infoL.Text="FPS: -- | Ping: -- ms"
            infoL.Font=Enum.Font.GothamBold; infoL.TextSize=11; infoL.TextColor3=C.TXT
            infoB._label=infoL
        end
        infoB.Visible=true
    else
        if infoB then infoB.Visible=false end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if fpsEnabled and infoB and infoB._label then
            local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            infoB._label.Text = "FPS: "..math.floor(1/RS.RenderStepped:Wait())..
                " | Ping: "..(ok and math.floor(ping) or 0).." ms"
        end
    end
end)

mkGearToggle("Антикик","Подмена LP.Kick",false,function(v)
    if v then pcall(function() LP.Kick=function() end end) end
end)
mkGearBtn("Прозрачность","0% / 20% / 40% / 60% / 80%","Next",function()
    local vals={0,0.2,0.4,0.6,0.8}
    local nxt=0
    for _,x in ipairs(vals) do if x>st.menuTrans+0.01 then nxt=x; break end end
    if st.menuTrans>=0.79 then nxt=0 end
    setMenuTrans(nxt)
end)
mkGearBtn("Размер меню","80% / 100% / 120%","Next",function()
    local vals={0.8,1.0,1.2}
    local nxt=0.8
    for _,x in ipairs(vals) do if x>st.menuScale+0.01 then nxt=x; break end end
    if st.menuScale>=1.19 then nxt=0.8 end
    setMenuScale(nxt)
end)
mkGearBtn("Сохранить настройки","Speed, Jump, Fly, FOV, Click, Filter, UI","Save",saveCfg)
mkGearBtn("Загрузить настройки","Применить сохранённые значения","Load",loadCfg)

themeBtn.MouseButton1Click:Connect(function()
    gearPanel.Visible=true
    contentScroll.Visible=false
    contentHeader.Text="⚙ Настройки"
    tween(gearPanel, 0.15, {Position = UDim2.new(0, SW+8, 0, 60)})
end)

-- РЕСПАВН
LP.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart",5); task.wait(0.2)
    if st.noclip then for _,p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end
    if st.fire then st.fireEmit=nil; task.wait(0.1); setFire(true) end
    if st.fly then st.flyVel,st.flyForce,st.flyGyro=nil,nil,nil; setFly(true) end
    if st.hammer then giveHammer() end
end)

UIS.InputBegan:Connect(function(i,gp)
    if gp or not keyOK then return end
    if i.KeyCode==Enum.KeyCode.RightControl then
        if isOpen then closeM() else openM() end
    end
end)

-- ГЛАВНЫЙ ЦИКЛ
RS.Heartbeat:Connect(function()
    local c=LP.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if h then
        if st.god then h.Health=h.MaxHealth; h.BreakJointsOnDeath=false end
        if h.WalkSpeed~=st.speed and not st.fly then h.WalkSpeed=st.speed end
        if st.fly and h.WalkSpeed~=0 then h.WalkSpeed=0 end
        if h.UseJumpPower and h.JumpPower~=st.jump then h.JumpPower=st.jump end
    end
    local cam=WS.CurrentCamera
    if cam and cam.FieldOfView~=st.fov then cam.FieldOfView=st.fov end
end)

-- СТАРТ
fixClouds(false)
selectTab(pPlayer)

loadCfg()

if keyOK then
    blur.Enabled=false
    if ps then ps:Destroy(); ps=nil end
    openM()
else
    showPass()
end

print("[ADMIN_SOFT1 v13] Загружен | KIXDEV UI + Плавные вкладки | Фикс карточек")
