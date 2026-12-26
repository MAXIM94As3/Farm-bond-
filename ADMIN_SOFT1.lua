-- ============================================================
--  ADMIN_SOFT1.lua v17 (Compact & Stable)
--  Ключ: САНТА_123 | ☯ | RightCtrl
-- ============================================================
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RS=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Stats=game:GetService("Stats")
local WS=game:GetService("Workspace")
local TS=game:GetService("TeleportService")
local Http=game:GetService("HttpService")
local Tw=game:GetService("TweenService")

local LP=Players.LocalPlayer
local PG=LP:WaitForChild("PlayerGui")
local uiParent=PG
pcall(function()
    if gethui then uiParent=gethui()
    elseif syn and syn.protect_gui then uiParent=game:GetService("CoreGui")
    end
end)

for _,n in ipairs({"PasswordScreen","SoftMenu","SnowGui","CrosshairGui"}) do
    local o=PG:FindFirstChild(n); if o then o:Destroy() end
    if uiParent~=PG then local o2=uiParent:FindFirstChild(n); if o2 then o2:Destroy() end end
end
local ob=Lighting:FindFirstChildOfClass("BlurEffect"); if ob then ob:Destroy() end
local blur=Instance.new("BlurEffect",Lighting); blur.Size=18; blur.Enabled=false

local C={
    BG=Color3.fromRGB(24,28,38), SIDE=Color3.fromRGB(18,22,31),
    CARD=Color3.fromRGB(33,38,52), CARD2=Color3.fromRGB(42,48,64),
    STROKE=Color3.fromRGB(52,60,80), TXT=Color3.fromRGB(240,244,255),
    SUB=Color3.fromRGB(145,155,175), ACCENT=Color3.fromRGB(70,130,240),
    OFF=Color3.fromRGB(65,72,90), RED=Color3.fromRGB(220,60,70),
    GOLD=Color3.fromRGB(255,195,55), GOLD_TXT=Color3.fromRGB(255,232,145),
}

local function low(n) return string.lower(tostring(n)) end
local function hasAny(n,t) local l=low(n) for _,k in ipairs(t) do if l:find(k,1,true) then return true end end return false end
local function mkCorner(p,r) Instance.new("UICorner",p).CornerRadius=UDim.new(0,r or 8) end
local function mkStroke(p,c,t,tr) local s=Instance.new("UIStroke",p); s.Color=c or C.STROKE; s.Thickness=t or 1; s.Transparency=tr or 0; return s end
local function tw(o,t,p) Tw:Create(o,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),p):Play() end

-- СНЕГ
local snow=Instance.new("ScreenGui",uiParent)
snow.Name="SnowGui"; snow.ResetOnSpawn=false; snow.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
snow.IgnoreGuiInset=true; snow.DisplayOrder=0
for i=1,60 do
    local f=Instance.new("Frame",snow); local s=math.random(2,4)
    f.Size=UDim2.new(0,s,0,s); f.BackgroundColor3=C.TXT; f.BorderSizePixel=0
    f.BackgroundTransparency=math.random(20,50)/100
    f.Position=UDim2.new(math.random(),0,-0.05,0)
    mkCorner(f,4)
end

local keyOK=_G.__softKeyOK==true
local mGui,mFrame,fBtn,ps,tb,il,infoB,fpsOn=false
local isOpen=false
local tabs={} -- ВАЖНО: таблица, не nil!
local activeTab=nil
local allCards={}
local contentScroll,contentHeader,gearPanel,activePill,searchBox
local st={god=false,noclip=false,fly=false,invis=false,fire=false,fps=false,money=false,wall=false,kill=false,esp=false,cross=false,aim=false,trig=false,ammo=false,hammer=false,noRec=false,rapid=false,hit=false,dedAim=false,dedTrig=false,dGold=false,dSilver=false,dBond=false,dEnt=false,full=false,noW=false,freecam=false,unlock=false,afk=false,autoClick=false,speed=16,jump=50,flySpd=65,fov=70,clickMs=100,aimFilter="all",flyV=nil,flyF=nil,flyG=nil,nc=nil,fireE=nil,espO={},dEspO={},invS={},hamCd=0,wSave={},upH=false,dnH=false,killCd=0,fcO={},camCF=nil}
local controls=nil

-- КЛЮЧ
local function showPass()
    if keyOK or (ps and ps.Parent) then return end
    blur.Enabled=true
    ps=Instance.new("ScreenGui",uiParent); ps.Name="PasswordScreen"; ps.ResetOnSpawn=false; ps.DisplayOrder=999
    local pf=Instance.new("Frame",ps); pf.AnchorPoint=Vector2.new(0.5,0.5); pf.Position=UDim2.new(0.5,0,0.5,0)
    pf.Size=UDim2.new(0,240,0,110); pf.BackgroundColor3=C.BG; pf.BorderSizePixel=0; mkCorner(pf,10); mkStroke(pf)
    local tl=Instance.new("TextLabel",pf); tl.Size=UDim2.new(1,0,0,30); tl.BackgroundTransparency=1
    tl.Text="Введите ключ:"; tl.Font=Enum.Font.GothamBold; tl.TextSize=16; tl.TextColor3=C.TXT
    tb=Instance.new("TextBox",pf); tb.Size=UDim2.new(1,-20,0,30); tb.Position=UDim2.new(0,10,0,36)
    tb.PlaceholderText="САНТА_123"; tb.Text=""; tb.ClearTextOnFocus=false
    tb.BackgroundColor3=C.CARD; tb.BorderSizePixel=0; tb.TextColor3=C.TXT; tb.TextSize=14; mkCorner(tb,6)
    il=Instance.new("TextLabel",pf); il.Size=UDim2.new(1,0,0,20); il.Position=UDim2.new(0,0,1,-22)
    il.BackgroundTransparency=1; il.Text=""; il.TextColor3=C.RED; il.TextSize=11
    tb.FocusLost:Connect(function(ep)
        if not ep then return end
        if tb.Text:lower()=="санта_123" then
            keyOK=true; _G.__softKeyOK=true; blur.Enabled=false
            if ps then ps:Destroy(); ps=nil end; openM()
        else
            il.Text="Неверный ключ!"; task.wait(1); if il then il.Text="" end; tb.Text=""
        end
    end)
end

-- МЕНЮ
mGui=Instance.new("ScreenGui",uiParent); mGui.Name="SoftMenu"; mGui.ResetOnSpawn=false
mGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; mGui.DisplayOrder=50; mGui.Enabled=false

mFrame=Instance.new("Frame",mGui)
mFrame.Size=UDim2.new(0,330,0,265); mFrame.Position=UDim2.new(0,10,0,45)
mFrame.BackgroundColor3=C.BG; mFrame.BorderSizePixel=0; mkCorner(mFrame,10); mkStroke(mFrame)

local top=Instance.new("Frame",mFrame); top.Size=UDim2.new(1,0,0,30); top.BackgroundTransparency=1
local title=Instance.new("TextLabel",top); title.Size=UDim2.new(1,-90,1,0); title.Position=UDim2.new(0,10,0,0)
title.BackgroundTransparency=1; title.Text="👑 SOFT MENU"; title.Font=Enum.Font.GothamBold; title.TextSize=12
title.TextColor3=C.TXT; title.TextXAlignment=Enum.TextXAlignment.Left
local clBtn=Instance.new("TextButton",top); clBtn.Size=UDim2.new(0,22,0,22); clBtn.Position=UDim2.new(1,-26,0,4)
clBtn.BackgroundTransparency=1; clBtn.Text="✕"; clBtn.TextColor3=C.SUB; clBtn.TextSize=13; clBtn.AutoButtonColor=false

-- Drag
local function drag(fr,h)
    local t=h or fr; local dn,di,ds,sp
    t.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dn=true; ds=i.Position; sp=fr.Position end end)
    t.InputChanged:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then di=i end end)
    UIS.InputChanged:Connect(function(i) if i==di and dn then local d=i.Position-ds; fr.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end)
end
drag(mFrame,top)

fBtn=Instance.new("TextButton",mGui); fBtn.Size=UDim2.new(0,36,0,36); fBtn.Position=UDim2.new(0,10,0.5,-18)
fBtn.BackgroundColor3=C.CARD; fBtn.BorderSizePixel=0; fBtn.Text="☯"; fBtn.TextColor3=C.TXT; fBtn.TextSize=20
fBtn.Visible=false; mkCorner(fBtn,8); drag(fBtn)

function openM() mGui.Enabled=true; mFrame.Visible=true; fBtn.Visible=false; isOpen=true end
function closeM() mFrame.Visible=false; fBtn.Visible=true; isOpen=false end
clBtn.MouseButton1Click:Connect(closeM)
fBtn.MouseButton1Click:Connect(function() if not keyOK then showPass() else openM() end end)

local SW=96
local side=Instance.new("Frame",mFrame); side.Size=UDim2.new(0,SW,1,-30); side.Position=UDim2.new(0,0,0,30)
side.BackgroundColor3=C.SIDE; side.BorderSizePixel=0

searchBox=Instance.new("TextBox",side); searchBox.Size=UDim2.new(1,-10,0,22); searchBox.Position=UDim2.new(0,5,0,5)
searchBox.PlaceholderText="Search..."; searchBox.Text=""; searchBox.BackgroundColor3=C.CARD
searchBox.BorderSizePixel=0; searchBox.TextColor3=C.TXT; searchBox.TextSize=10; mkCorner(searchBox,5)

local tabHolder=Instance.new("Frame",side); tabHolder.Size=UDim2.new(1,0,1,-62); tabHolder.Position=UDim2.new(0,0,0,32)
tabHolder.BackgroundTransparency=1; tabHolder.ClipsDescendants=true

activePill=Instance.new("Frame",tabHolder); activePill.Size=UDim2.new(1,-6,0,28); activePill.Position=UDim2.new(0,3,0,3)
activePill.BackgroundColor3=C.GOLD; activePill.BackgroundTransparency=0.72; activePill.BorderSizePixel=0; mkCorner(activePill,6)

local themeBtn=Instance.new("TextButton",side); themeBtn.Size=UDim2.new(1,-6,0,24); themeBtn.Position=UDim2.new(0,3,1,-27)
themeBtn.BackgroundColor3=C.CARD; themeBtn.BorderSizePixel=0; themeBtn.Text=" ⚙ Настройки"; themeBtn.TextColor3=C.TXT
themeBtn.TextSize=9; themeBtn.TextXAlignment=Enum.TextXAlignment.Left; mkCorner(themeBtn,5)

contentHeader=Instance.new("TextLabel",mFrame); contentHeader.Size=UDim2.new(1,-(SW+12),0,20)
contentHeader.Position=UDim2.new(0,SW+8,0,32); contentHeader.BackgroundTransparency=1
contentHeader.Text="1. ИГРОК"; contentHeader.Font=Enum.Font.GothamBold; contentHeader.TextSize=10
contentHeader.TextColor3=C.GOLD_TXT; contentHeader.TextXAlignment=Enum.TextXAlignment.Left

contentScroll=Instance.new("ScrollingFrame",mFrame)
contentScroll.Size=UDim2.new(1,-(SW+12),1,-58); contentScroll.Position=UDim2.new(0,SW+8,0,54)
contentScroll.BackgroundTransparency=1; contentScroll.BorderSizePixel=0; contentScroll.ScrollBarThickness=2
contentScroll.CanvasSize=UDim2.new(0,0,0,0)

-- Пересчёт высоты скролла
local function refreshCanvas()
    local activeId=activeTab and activeTab.id or "player"
    local q=searchBox and string.lower(searchBox.Text or "") or ""
    local y=0
    for _,c in ipairs(allCards) do
        local show=(c.tab==activeId) and (q=="" or string.find(low(c.title),q,1,true)~=nil)
        c.card.Visible=show
        if show then
            c.card.Position=UDim2.new(0,0,0,y)
            y=y+36
        end
    end
    contentScroll.CanvasSize=UDim2.new(0,0,0,y+10)
end

-- Тумблер
local function mkToggle(parent,init,cb)
    local tr=Instance.new("Frame",parent); tr.Size=UDim2.new(0,26,0,14); tr.AnchorPoint=Vector2.new(1,0.5)
    tr.Position=UDim2.new(1,-6,0.5,0); tr.BackgroundColor3=init and C.ACCENT or C.OFF; tr.BorderSizePixel=0; mkCorner(tr,7)
    local kn=Instance.new("Frame",tr); kn.Size=UDim2.new(0,10,0,10); kn.AnchorPoint=Vector2.new(0,0.5)
    kn.Position=UDim2.new(0,init and 15 or 2,0.5,0); kn.BackgroundColor3=C.TXT; kn.BorderSizePixel=0; mkCorner(kn,5)
    local state=init; local btn=Instance.new("TextButton",tr); btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""
    btn.MouseButton1Click:Connect(function()
        state=not state; tr.BackgroundColor3=state and C.ACCENT or C.OFF
        kn.Position=UDim2.new(0,state and 15 or 2,0.5,0); cb(state)
    end)
end

local function addCard(tabId,titleTxt,descTxt,init,cb,isAction,btnTxt)
    local card=Instance.new("Frame",contentScroll)
    card.Size=UDim2.new(1,-6,0,32); card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; mkCorner(card,6)
    local tl=Instance.new("TextLabel",card); tl.Size=UDim2.new(1,-36,0,16); tl.Position=UDim2.new(0,7,0,3)
    tl.BackgroundTransparency=1; tl.Text=titleTxt; tl.Font=Enum.Font.GothamBold; tl.TextSize=9; tl.TextColor3=C.TXT; tl.TextXAlignment=Enum.TextXAlignment.Left
    local dl=nil
    if descTxt then
        dl=Instance.new("TextLabel",card); dl.Size=UDim2.new(1,-36,0,12); dl.Position=UDim2.new(0,7,0,17)
        dl.BackgroundTransparency=1; dl.Text=descTxt; dl.TextSize=7; dl.TextColor3=C.SUB; dl.TextXAlignment=Enum.TextXAlignment.Left
    end
    if isAction then
        local b=Instance.new("TextButton",card); b.Size=UDim2.new(0,52,0,18); b.Position=UDim2.new(1,-56,0.5,-9)
        b.BackgroundColor3=C.ACCENT; b.BorderSizePixel=0; b.Text=btnTxt or "Go"; b.TextSize=8; b.TextColor3=C.TXT; mkCorner(b,5)
        b.MouseButton1Click:Connect(cb)
    else
        mkToggle(card,init,cb)
    end
    table.insert(allCards,{card=card,title=titleTxt,tab=tabId})
    card.Visible=false
end

local function addTab(id,emoji,label)
    local idx=#tabs
    local btn=Instance.new("TextButton",tabHolder); btn.Size=UDim2.new(1,-6,0,28); btn.Position=UDim2.new(0,3,0,idx*30+3)
    btn.BackgroundTransparency=1; btn.Text=""; btn.TextColor3=C.TXT
    local lb=Instance.new("TextLabel",btn); lb.Size=UDim2.new(1,-6,1,0); lb.Position=UDim2.new(0,6,0,0)
    lb.BackgroundTransparency=1; lb.Text=emoji.." "..label; lb.TextSize=9; lb.Font=Enum.Font.GothamBold
    lb.TextColor3=C.SUB; lb.TextXAlignment=Enum.TextXAlignment.Left
    local t={id=id,btn=btn,lb=lb,emoji=emoji,label=label}
    table.insert(tabs,t)
    btn.MouseButton1Click:Connect(function()
        activeTab=t; btn.Position=UDim2.new(0,3,0,idx*30+3)
        tw(activePill,0.15,{Position=UDim2.new(0,3,0,idx*30+3)})
        for _,x in ipairs(tabs) do
            local on=(x==t); tw(x.lb,0.12,{TextColor3=on and C.GOLD_TXT or C.SUB})
        end
        contentHeader.Text=emoji.." "..label
        gearPanel.Visible=false; contentScroll.Visible=true; contentHeader.Visible=true
        refreshCanvas()
    end)
    return t
end

local p1=addTab("player","👤","1. ИГРОК")
local p2=addTab("soft","🎯","2. СОФТ")
local p3=addTab("secret","😈","3. СЕКРЕТ")
local p4=addTab("ded","🚂","4. DED RAILS")
local p5=addTab("world","🌍","5. МИР / УТИЛ.")

-- ФУНКЦИИ
local function setNoclip(s)
    st.noclip=s
    if s then
        if st.nc then return end
        st.nc=RS.Stepped:Connect(function()
            if not st.noclip then return end
            local c=LP.Character; if not c then return end
            for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
        end)
    else
        if st.nc then st.nc:Disconnect(); st.nc=nil end
        local c=LP.Character; if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end
    end
end

local function setInvis(s)
    st.invis=s; local c=LP.Character; if not c then return end
    if s then
        st.invS={}
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") or p:IsA("Decal") then st.invS[p]=p.Transparency; p.Transparency=1 end end
    else
        for p,tr in pairs(st.invS) do if p and p.Parent then p.Transparency=tr end end; st.invS={}
    end
end

local function setFly(s)
    local c=LP.Character; if not c then return end
    local rp=c:FindFirstChild("HumanoidRootPart"); local h=c:FindFirstChildOfClass("Humanoid")
    if not rp or not h then return end
    st.fly=s
    if s then
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
        st.flyF=Instance.new("BodyForce",rp); st.flyF.Force=Vector3.new(0,rp.AssemblyMass*WS.Gravity,0)
        st.flyV=Instance.new("BodyVelocity",rp); st.flyV.Velocity=Vector3.new(0,0,0); st.flyV.MaxForce=Vector3.new(5e4,5e4,5e4)
        st.flyG=Instance.new("BodyGyro",rp); st.flyG.P=3e3; st.flyG.MaxTorque=Vector3.new(0,5e4,0); st.flyG.CFrame=rp.CFrame
        h.WalkSpeed=0
    else
        if st.flyF then st.flyF:Destroy(); st.flyF=nil end
        if st.flyV then st.flyV:Destroy(); st.flyV=nil end
        if st.flyG then st.flyG:Destroy(); st.flyG=nil end
        h.WalkSpeed=st.speed
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end
    end
end

-- Полёт-цикл
RS.Heartbeat:Connect(function()
    if st.fly and st.flyV and st.flyG then
        local c=LP.Character; local rp=c and c:FindFirstChild("HumanoidRootPart"); local cam=WS.CurrentCamera
        if not rp or not cam then return end
        local mv=Vector3.new(0,0,0)
        if controls then local ok,v=pcall(function() return controls:GetMoveVector() end); if ok and v then mv=v end end
        local wm=cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X,0,mv.Z))
        if wm.Magnitude>0.05 then wm=wm.Unit*st.flySpd else wm=Vector3.new(0,0,0) end
        local vert=(st.upH or UIS:IsKeyDown(Enum.KeyCode.Space)) and 1 or ((st.dnH or UIS:IsKeyDown(Enum.KeyCode.LeftControl)) and -1 or 0)
        st.flyV.Velocity=wm+Vector3.new(0,vert*45,0)
        local pos=rp.Position; local fl=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)
        if fl.Magnitude<0.01 then fl=Vector3.new(0,0,-1) end
        st.flyG.CFrame=CFrame.lookAt(pos,pos+fl.Unit)
    end
    local c=LP.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
    if h then
        if st.god then h.Health=h.MaxHealth; h.BreakJointsOnDeath=false end
        if not st.fly then h.WalkSpeed=st.speed end
        if h.UseJumpPower then h.JumpPower=st.jump end
    end
    local cam=WS.CurrentCamera; if cam and cam.FieldOfView~=st.fov then cam.FieldOfView=st.fov end
end)

-- Карточки 1. ИГРОК
addCard("player","Бессмертие","Health=MaxHealth",false,function(v) st.god=v end)
addCard("player","Ноуклип","Проход сквозь объекты",false,function(v) setNoclip(v) end)
addCard("player","Полёт","Джойстик по камере",false,function(v) setFly(v) end)
addCard("player","Невидимость","Прозрачность частей",false,function(v) setInvis(v) end)
addCard("player","+500 валюты/сек","Cash/Coins/Money/Diamonds",false,function(v)
    st.money=v
    task.spawn(function()
        while st.money do
            task.wait(1)
            for _,root in ipairs({LP,LP:FindFirstChild("leaderstats"),LP:FindFirstChild("Stats")}) do
                if root then for _,d in ipairs(root:GetDescendants()) do
                    if d:IsA("IntValue") or d:IsA("NumberValue") then
                        if hasAny(d.Name,{"cash","coin","money","diamond","gem","gold","bond"}) then pcall(function() d.Value=d.Value+500 end) end
                    end
                end end
            end
        end
    end)
end)
addCard("player","Буст ФПС","Отключить частицы",false,function(v)
    st.fps=v
    for _,d in ipairs(WS:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Trail") then pcall(function() d.Enabled=not v end) end
    end
end)

-- Карточки 2. СОФТ
addCard("soft","Аим бот","500 studs",false,function(v) st.aim=v end)
addCard("soft","Триггер бот","300 studs",false,function(v) st.trig=v end)
addCard("soft","ESP игроков","Белая обводка",false,function(v) st.esp=v end)
addCard("soft","Стрельба сквозь стены","CanCollide=false",false,function(v) st.wall=v end)
addCard("soft","Без отдачи","Recoil/Spread=0",false,function(v) st.noRec=v end)
addCard("soft","Скорострельность","FireRate=0.01",false,function(v) st.rapid=v end)

-- Карточки 3. СЕКРЕТ
addCard("secret","ТП по прицелу","Клик -> телепорт",false,function()
    local cam=WS.CurrentCamera; local c=LP.Character
    if not cam or not c then return end
    local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
    local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances={c}
    local hit=WS:Raycast(ray.Origin,ray.Direction*2000,rp)
    if hit then local hrp=c:FindFirstChild("HumanoidRootPart"); if hrp then pcall(function() c:PivotTo(CFrame.new(hit.Position+Vector3.new(0,3,0))) end) end end
end,true,"ТП")
addCard("secret","Выйти с сервера","Kick",false,function() pcall(function() LP:Kick("Выход") end) end,true,"Выйти")

-- Карточки 4. DED RAILS
addCard("ded","Аим сущности","500 studs",false,function(v) st.dedAim=v end)
addCard("ded","Триггер сущности","500 studs",false,function(v) st.dedTrig=v end)
addCard("ded","ESP Золото","Красным",false,function(v) st.dGold=v end)
addCard("ded","ESP Сущности","Красным",false,function(v) st.dEnt=v end)

-- Карточки 5. МИР
addCard("world","Фуллбрайт","Яркий свет",false,function(v)
    st.full=v
    Lighting.Brightness=v and 2 or 1
    Lighting.Ambient=v and Color3.fromRGB(200,200,200) or Color3.fromRGB(70,70,70)
end)
addCard("world","Свободная камера","Откреплена",false,function(v)
    st.freecam=v
    local cam=WS.CurrentCamera
    if cam then cam.CameraType=v and Enum.CameraType.Scriptable or Enum.CameraType.Custom end
end)
addCard("world","FOV 70-120",nil,false,function() end)

-- Шестерёнка/настройки (упрощённая панель)
gearPanel=Instance.new("Frame",mFrame); gearPanel.Size=UDim2.new(1,-(SW+12),1,-58)
gearPanel.Position=UDim2.new(0,SW+8,0,54); gearPanel.BackgroundTransparency=1; gearPanel.Visible=false
local gLbl=Instance.new("TextLabel",gearPanel); gLbl.Size=UDim2.new(1,0,0,20); gLbl.BackgroundTransparency=1
gLbl.Text="⚙ Настройки"; gLbl.TextColor3=C.GOLD_TXT; gLbl.TextSize=10; gLbl.Font=Enum.Font.GothamBold; gLbl.TextXAlignment=Enum.TextXAlignment.Left
local gFps=Instance.new("TextButton",gearPanel); gFps.Size=UDim2.new(1,0,0,24); gFps.Position=UDim2.new(0,0,0,24)
gFps.BackgroundColor3=C.CARD; gFps.BorderSizePixel=0; gFps.Text="ФПС/Пинг: ВЫКЛ"; gFps.TextColor3=C.TXT; gFps.TextSize=9; mkCorner(gFps,5)
gFps.MouseButton1Click:Connect(function()
    fpsOn=not fpsOn; gFps.Text="ФПС/Пинг: "..(fpsOn and "ВКЛ" or "ВЫКЛ")
    if not infoB and fpsOn then
        infoB=Instance.new("Frame",mGui); infoB.Size=UDim2.new(0,130,0,22); infoB.Position=UDim2.new(1,-140,0,8)
        infoB.BackgroundColor3=C.CARD; infoB.BorderSizePixel=0; mkCorner(infoB,5)
        infoB._l=Instance.new("TextLabel",infoB); infoB._l.Size=UDim2.new(1,0,1,0); infoB._l.BackgroundTransparency=1
        infoB._l.Text="FPS -- | Ping --"; infoB._l.TextColor3=C.TXT; infoB._l.TextSize=10
    end
    if infoB then infoB.Visible=fpsOn end
end)
task.spawn(function() while true do task.wait(0.5); if fpsOn and infoB and infoB._l then infoB._l.Text="FPS "..math.floor(1/RS.RenderStepped:Wait()).." | "..game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue().." ms" end end end)

local gBack=Instance.new("TextButton",gearPanel); gBack.Size=UDim2.new(0,50,0,18); gBack.Position=UDim2.new(1,-50,0,0)
gBack.BackgroundColor3=C.CARD2; gBack.BorderSizePixel=0; gBack.Text="Назад"; gBack.TextColor3=C.TXT; gBack.TextSize=8; mkCorner(gBack,4)
gBack.MouseButton1Click:Connect(function() gearPanel.Visible=false; contentScroll.Visible=true end)

themeBtn.MouseButton1Click:Connect(function() gearPanel.Visible=true; contentScroll.Visible=false end)

searchBox:GetPropertyChangedSignal("Text"):Connect(function() refreshCanvas() end)

-- Плавный ресайз/закрытие и запуск
clBtn.MouseButton1Click:Connect(closeM)
LP.CharacterAdded:Connect(function(ch) ch:WaitForChild("HumanoidRootPart",5); task.wait(0.2); if st.noclip then setNoclip(true) end; if st.fly then setFly(true) end end)
UIS.InputBegan:Connect(function(i,gp) if gp or not keyOK then return end; if i.KeyCode==Enum.KeyCode.RightControl then if isOpen then closeM() else openM() end end end)

activeTab=p1
tw(activePill,0.15,{Position=UDim2.new(0,3,0,3)})
refreshCanvas()

if keyOK then openM() else showPass() end
print("[SOFT v17] OK")
