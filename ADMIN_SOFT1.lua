-- ============================================================
--  ADMIN_SOFT1.lua v20 | Полная версия + KIXDEV UI
--  Ключ: САНТА_123 | Иконка: ☯ | RightCtrl
--  Фикс: flyU/flyD создаются после mGui, tabs={}, showPass до fBtn
-- ============================================================

local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RS=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local Stats=game:GetService("Stats")
local WS=game:GetService("Workspace")
local Rep=game:GetService("ReplicatedStorage")
local TS=game:GetService("TeleportService")
local Http=game:GetService("HttpService")
local Tw=game:GetService("TweenService")

local LP=Players.LocalPlayer
local PG=LP:WaitForChild("PlayerGui")

local uiParent=PG
pcall(function()
    if gethui then uiParent=gethui()
    elseif syn and syn.protect_gui then uiParent=game:GetService("CoreGui")
    else
        local ok,cg=pcall(function() return game:GetService("CoreGui") end)
        if ok and cg then uiParent=cg end
    end
end)

for _,n in ipairs({"PasswordScreen","SoftMenu","SnowGui","CrosshairGui"}) do
    local o=PG:FindFirstChild(n); if o then o:Destroy() end
    if uiParent and uiParent~=PG then
        local o2=uiParent:FindFirstChild(n); if o2 then o2:Destroy() end
    end
end

local oldBlur=Lighting:FindFirstChildOfClass("BlurEffect")
if oldBlur then oldBlur:Destroy() end
local blur=Instance.new("BlurEffect",Lighting)
blur.Size=18; blur.Enabled=false

local C={
    BG=Color3.fromRGB(24,28,38),
    SIDE=Color3.fromRGB(18,22,31),
    CARD=Color3.fromRGB(33,38,52),
    CARD2=Color3.fromRGB(42,48,64),
    STROKE=Color3.fromRGB(52,60,80),
    TXT=Color3.fromRGB(240,244,255),
    SUB=Color3.fromRGB(145,155,175),
    ACCENT=Color3.fromRGB(70,130,240),
    OFF=Color3.fromRGB(65,72,90),
    RED=Color3.fromRGB(220,60,70),
    GOLD=Color3.fromRGB(255,195,55),
    GOLD_TXT=Color3.fromRGB(255,232,145),
}

local origLight={
    Brightness=Lighting.Brightness, Ambient=Lighting.Ambient,
    OutdoorAmbient=Lighting.OutdoorAmbient, FogEnd=Lighting.FogEnd,
    FogStart=Lighting.FogStart, ClockTime=Lighting.ClockTime,
}
local origEffects, origAtmo = {}, {}
for _,d in ipairs(Lighting:GetDescendants()) do
    if d~=blur then
        if d:IsA("BlurEffect") or d:IsA("ColorCorrectionEffect")
            or d:IsA("SunRaysEffect") or d:IsA("DepthOfFieldEffect") then
            origEffects[d]=d.Enabled
        elseif d:IsA("Atmosphere") then
            origAtmo[d]={Density=d.Density,Offset=d.Offset,Glare=d.Glare,Haze=d.Haze,Color=d.Color,Decay=d.Decay}
        end
    end
end

local function fixClouds(disable)
    local terrain=WS:FindFirstChildOfClass("Terrain")
    local function h(c)
        if not c:IsA("Cloud") then return end
        if disable then pcall(function() c.Enabled=false end)
        elseif terrain and c.Parent~=terrain then pcall(function() c.Parent=terrain end) end
    end
    for _,d in ipairs(Lighting:GetDescendants()) do h(d) end
    for _,d in ipairs(WS:GetDescendants()) do h(d) end
end

local function low(n) return string.lower(tostring(n)) end
local function hasAny(n,list)
    local l=low(n)
    for _,k in ipairs(list) do if l:find(k,1,true) then return true end end
    return false
end
local function mkCorner(p,r) Instance.new("UICorner",p).CornerRadius=UDim.new(0,r or 8) end
local function mkStroke(p,c,t,tr)
    local s=Instance.new("UIStroke",p)
    s.Color=c or C.STROKE; s.Thickness=t or 1; s.Transparency=tr or 0
    return s
end
local function tween(o,t,p,st,dir)
    local ti=TweenInfo.new(t,st or Enum.EasingStyle.Quad,dir or Enum.EasingDirection.Out)
    local tw=Tw:Create(o,ti,p); tw:Play(); return tw
end
local function drag(fr,h)
    local t=h or fr; local dn,di,ds,sp
    t.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dn=true; ds=i.Position; sp=fr.Position
            i.Changed:Connect(function()
                if i.UserInputState==Enum.UserInputState.End then dn=false end
            end)
        end
    end)
    t.InputChanged:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then di=i end
    end)
    UIS.InputChanged:Connect(function(i)
        if i==di and dn then
            local d=i.Position-ds
            fr.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
        end
    end)
end

-- СНЕГ
local snow=Instance.new("ScreenGui")
snow.Name="SnowGui"; snow.ResetOnSpawn=false
snow.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
snow.IgnoreGuiInset=true; snow.DisplayOrder=0; snow.Parent=uiParent
local flakes={}
for i=1,70 do
    local f=Instance.new("Frame",snow)
    local s=math.random(2,4)
    f.Size=UDim2.new(0,s,0,s); f.BackgroundColor3=C.TXT
    f.BorderSizePixel=0; f.BackgroundTransparency=math.random(20,50)/100
    f.Position=UDim2.new(math.random(),0,-0.05,0)
    mkCorner(f,4)
    flakes[i]={f=f,v=math.random(50,110)/100,dx=math.random(-15,15)/100}
end
RS.RenderStepped:Connect(function(dt)
    for _,s in ipairs(flakes) do
        local p=s.f.Position
        local y=p.Y.Scale+s.v*dt; local x=p.X.Scale+s.dx*dt
        if y>1.05 then y=-0.05; x=math.random() end
        if x>1.05 then x=0 elseif x<-0.05 then x=1 end
        s.f.Position=UDim2.new(x,0,y,0)
    end
end)

-- ГЛАВНЫЕ ПЕРЕМЕННЫЕ (все объявлены сразу, ничего не nil)
local keyOK=_G.__softKeyOK==true
local mGui,mFrame,fBtn,infoB,ps,tb,il
local isOpen=false
local uiscale
local tabs={}
local activeTab=nil
local allCards={}
local contentScroll,contentHeader,gearPanel,activePill,searchBox
local applySearch
local fpsEnabled=false
local controls=nil

local st={
    god=false, noclip=false, fly=false, invis=false, fire=false, fps=false,
    moneyFarm=false, wallbang=false, farmKill=false,
    esp=false, cross=false, aim=false, trig=false, ammo=false, hammer=false,
    noRecoil=false, rapidFire=false, hitbox=false,
    dedAim=false, dedTrig=false, dedEspGold=false, dedEspSilver=false, dedEspBonds=false, dedEspEnt=false,
    fullbright=false, noWeather=false, freecam=false, unlockCam=false, antiAfk=false, autoClick=false,
    aimFilter="all", clickDelay=100,
    speed=16, jump=50, flySpd=65, fov=70,
    flyVel=nil, flyForce=nil, flyGyro=nil, noclipConn=nil, fireEmit=nil,
    espObjs={}, dedEspObjs={}, savedP={}, invisSaved={}, hammerCd=0,
    wallSaved={}, upH=false, dnH=false, killCd=0,
    fcOrigType=nil, fcOrigSubject=nil, fcCF=nil,
    menuTrans=0, menuScale=1
}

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

-- ФУНКЦИИ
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
        if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end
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
        st.savedP={}; fixClouds(false)
    end
end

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

-- ESP
local function updESP()
    for _,o in ipairs(st.espObjs) do if o and o.Destroy then o:Destroy() end end
    st.espObjs={}
    if not st.esp or not mGui then return end
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            local hl=Instance.new("Highlight",mGui)
            hl.Adornee=p.Character; hl.FillTransparency=1
            hl.OutlineTransparency=0; hl.OutlineColor=C.TXT
            table.insert(st.espObjs,hl)
        end
    end
end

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
    elseif chGui then chGui:Destroy(); chGui=nil end
end

-- DED СУЩНОСТИ
local DED_ENT_WORDS={"оборот","werewolf","зомби","zombie","медлен","slow","быстр","fast","вампир","vampire","enemy","враг","монстр","monster","сущност","undead","walker","horde"}
local DED_FRIENDLY_WORDS={"friendly","trader","торгов","ally","союз","kid","child","ребен","horse","лошад","train","поезд","camp","лагер","npc_friendly"}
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
    return hum~=nil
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
    if not mGui or not (st.dedEspGold or st.dedEspSilver or st.dedEspBonds or st.dedEspEnt) then return end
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

-- ФАРМ KILL
local function isAllyPlayer(p)
    if p==LP then return true end
    if LP.Team and p.Team and p.Team==LP.Team then return true end
    return false
end

local function getEnemyPlayer()
    local cands={}; local myPos=Vector3.zero
    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        myPos=LP.Character.HumanoidRootPart.Position
    end
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and not isAllyPlayer(p) and p.Character then
            local valid=true
            if LP.Team and p.Team then if p.Team==LP.Team then valid=false end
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
    for _,p in ipairs(Players:GetPlayers()) do if p~=LP and p.Character then expand(p.Character) end end
    for _,d in ipairs(WS:GetDescendants()) do
        if d:IsA("Model") and d~=LP.Character and d:FindFirstChildOfClass("Humanoid")
            and not Players:GetPlayerFromCharacter(d) then expand(d) end
    end
end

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

-- МИР / КАМЕРА
local function updateEnv()
    local off=st.fullbright or st.noWeather
    for eff,orig in pairs(origEffects) do
        if eff and eff.Parent then
            pcall(function() eff.Enabled=(not off) and orig or false end)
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

local origMaxZoom,origMinZoom=nil,nil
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

-- ЦИКЛЫ
task.spawn(function()
    for _=1,15 do
        local ok,res=pcall(function()
            local ps2=LP:FindFirstChild("PlayerScripts"); if not ps2 then return nil end
            local pm=ps2:FindFirstChild("PlayerModule"); if not pm then return nil end
            return require(pm):GetControls()
        end)
        if ok and res then controls=res; break end
        task.wait(0.5)
    end
end)

task.spawn(function() while true do task.wait(1); if st.esp then updESP() end end end)
task.spawn(function() while true do task.wait(0.4); if st.hitbox then applyHitbox() end end end)
task.spawn(function() while true do task.wait(0.5); if st.wallbang then applyWallbang() end end end)
task.spawn(function() while true do task.wait(1); if st.dedEspGold or st.dedEspSilver or st.dedEspBonds or st.dedEspEnt then updDedESP() end end end)

task.spawn(function()
    while true do
        task.wait(0.12)
        if st.noRecoil or st.rapidFire then
            local c=LP.Character; local conts={}
            if c then table.insert(conts,c) end
            local bp=LP:FindFirstChildOfClass("Backpack"); if bp then table.insert(conts,bp) end
            for _,co in ipairs(conts) do
                for _,d in ipairs(co:GetDescendants()) do
                    if d:IsA("NumberValue") or d:IsA("IntValue") then
                        local n=low(d.Name)
                        if st.noRecoil and (n:find("recoil") or n:find("spread") or n:find("отдач") or n:find("разброс")) then pcall(function() d.Value=0 end) end
                        if st.rapidFire and (n:find("firerate") or n:find("cooldown") or n:find("delay") or n:find("reload")) then pcall(function() d.Value=0.01 end) end
                    end
                end
            end
        end
        if st.rapidFire then
            local c=LP.Character; local tl=c and c:FindFirstChildOfClass("Tool")
            if tl then
                local pressed=false
                pcall(function() pressed=UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1); if not pressed and UIS.TouchEnabled then pressed=true end end)
                if pressed then pcall(function() tl:Activate() end) end
            end
        end
    end
end)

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
                        if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("bullet") then pcall(function() d.Value=9999 end) end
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
            local names={"cash","coins","coin","money","diamond","gem","рубл","деньг","бабк","gold","золот","bond","dollar","доллар","$"}
            local function addVal(d)
                if d:IsA("IntValue") or d:IsA("NumberValue") then
                    local n=low(d.Name)
                    for _,k in ipairs(names) do if n:find(k,1,true) then pcall(function() d.Value=d.Value+500 end); break end end
                end
            end
            for _,root in ipairs({LP,LP:FindFirstChild("leaderstats"),LP:FindFirstChild("Stats"),LP:FindFirstChild("Values"),LP.Character,PG,WS,Rep}) do
                if root then for _,d in ipairs(root:GetDescendants()) do addVal(d) end end
            end
        end
    end
end)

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

-- АВТО-КЛИКЕР / АНТИ-АФК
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
--  ИНТЕРФЕЙС (mGui создаётся ДО кнопок полёта)
-- ============================================================
mGui=Instance.new("ScreenGui")
mGui.Name="SoftMenu"; mGui.ResetOnSpawn=false
mGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
mGui.DisplayOrder=50; mGui.Enabled=false; mGui.Parent=uiParent

-- КНОПКИ ПОЛЁТА (теперь mGui уже существует!)
local flyU=Instance.new("TextButton",mGui)
flyU.Size=UDim2.new(0,38,0,38); flyU.Position=UDim2.new(1,-86,1,-104)
flyU.BackgroundColor3=C.CARD; flyU.BorderSizePixel=0; flyU.Text="⬆"
flyU.Font=Enum.Font.GothamBold; flyU.TextSize=18; flyU.TextColor3=C.TXT
flyU.Visible=false; flyU.Active=true; flyU.ZIndex=5
mkCorner(flyU,19); mkStroke(flyU)

local flyD=Instance.new("TextButton",mGui)
flyD.Size=UDim2.new(0,38,0,38); flyD.Position=UDim2.new(1,-86,1,-60)
flyD.BackgroundColor3=C.CARD; flyD.BorderSizePixel=0; flyD.Text="⬇"
flyD.Font=Enum.Font.GothamBold; flyD.TextSize=18; flyD.TextColor3=C.TXT
flyD.Visible=false; flyD.Active=true; flyD.ZIndex=5
mkCorner(flyD,19); mkStroke(flyD)

flyU.MouseButton1Down:Connect(function() st.upH=true end)
flyU.MouseButton1Up:Connect(function() st.upH=false end)
flyU.MouseLeave:Connect(function() st.upH=false end)
flyD.MouseButton1Down:Connect(function() st.dnH=true end)
flyD.MouseButton1Up:Connect(function() st.dnH=false end)
flyD.MouseLeave:Connect(function() st.dnH=false end)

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
    local c=LP.Character; local h=c and c:FindFirstChildOfClass("
