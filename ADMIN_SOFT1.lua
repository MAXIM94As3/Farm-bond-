-- ============================================================
-- ADMIN_SOFT1 v26 | Часть 1/3 (логика)
-- Ключ: САНТА_123 | ☯ | RightCtrl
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

for _,n in ipairs({"PasswordScreen","SoftMenu","SnowGui","CrosshairGui","FovCircleGui","AimLineGui","EspOverlayGui","RainGui"}) do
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
    BG=Color3.fromRGB(24,28,38), SIDE=Color3.fromRGB(18,22,31),
    CARD=Color3.fromRGB(33,38,52), CARD2=Color3.fromRGB(42,48,64),
    STROKE=Color3.fromRGB(52,60,80), TXT=Color3.fromRGB(240,244,255),
    SUB=Color3.fromRGB(145,155,175), ACCENT=Color3.fromRGB(70,130,240),
    OFF=Color3.fromRGB(65,72,90), RED=Color3.fromRGB(220,60,70),
    GOLD=Color3.fromRGB(255,195,55), GOLD_TXT=Color3.fromRGB(255,232,145),
}

local origLight={
    Brightness=Lighting.Brightness, Ambient=Lighting.Ambient,
    OutdoorAmbient=Lighting.OutdoorAmbient, FogEnd=Lighting.FogEnd,
    FogStart=Lighting.FogStart, ClockTime=Lighting.ClockTime,
}
local origEffects,origAtmo={},{}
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

local mGui,mFrame,fBtn,infoB,ps,tb,il,flyU,flyD,gearPanel,activePill,searchBox,contentScroll,contentHeader
local aimLineGui,aimLine,fovGui,fovFrame,plPanel
local tabs={}
local activeTab=nil
local allCards={}
local isOpen=false
local keyOK=_G.__softKeyOK==true
local uiscale=nil
local applySearch
local fpsEnabled=false

local st={
    god=false,noclip=false,fly=false,invis=false,smoke=false,fps=false,
    farmKill=false,esp=false,cross=false,aim=false,aimSmooth=false,trig=false,
    ammo=false,noRecoil=false,rapidFire=false,
    dedAim=false,dedTrig=false,dedEspGold=false,dedEspSilver=false,dedEspBonds=false,dedEspEnt=false,
    fullbright=false,noWeather=false,freecam=false,unlockCam=false,antiAfk=false,autoClick=false,
    autoHeal=false,doubleJump=false,aimLineOn=false,fovCircle=false,hideWeaponFx=false,
    aimFilter="all",clickDelay=100,speed=16,jump=50,flySpd=65,fov=70,
    aimRadius=500,trigRadius=300,aimSmoothVal=0.18,aimPart="head",
    statsTime=tick(),killCount=0,
    flyVel=nil,flyForce=nil,flyGyro=nil,noclipConn=nil,smokeEmit=nil,
    espObjs={},dedEspObjs={},savedP={},invisSaved={},
    upH=false,dnH=false,killCd=0,
    fcOrigType=nil,fcOrigSubject=nil,fcCF=nil,
    menuTrans=0,menuScale=1,controls=nil,dblJumpUsed=false,
}
local controls=nil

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
local function isAllyPlayer(p)
    if p==LP then return true end
    if LP.Team and p.Team and p.Team==LP.Team then return true end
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

local function setSmoke(s)
    st.smoke=s
    local c=LP.Character; if not c then return end
    local rp=c:FindFirstChild("HumanoidRootPart"); if not rp then return end
    if s then
        if st.smokeEmit then st.smokeEmit:Destroy() end
        local att=Instance.new("Attachment",rp); att.Position=Vector3.new(0,0,2.5)
        local f=Instance.new("ParticleEmitter",att)
        f.Texture="rbxassetid://241876428"; f.Rate=25
        f.Lifetime=NumberRange.new(0.8,1.5); f.Speed=NumberRange.new(2,4)
        f.SpreadAngle=Vector2.new(20,20)
        f.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.5),NumberSequenceKeypoint.new(0.5,3),NumberSequenceKeypoint.new(1,4)})
        f.Color=ColorSequence.new(Color3.fromRGB(120,120,120),Color3.fromRGB(60,60,60))
        f.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.3),NumberSequenceKeypoint.new(1,1)})
        f.LightEmission=0; f.RotSpeed=NumberRange.new(-30,30)
        st.smokeEmit=f
    else
        if st.smokeEmit then st.smokeEmit:Destroy(); st.smokeEmit=nil end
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

local function setHideWeaponFx(s)
    for _,d in ipairs(WS:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
            if LP.Character and d:IsDescendantOf(LP.Character) then
                pcall(function() d.Enabled = not s end)
            end
        end
        if d:IsA("PointLight") or d:IsA("SpotLight") then
            if d.Parent and LP.Character and d.Parent:IsDescendantOf(LP.Character) then
                pcall(function() d.Enabled = not s end)
            end
        end
    end
end

local function setFly(s)
    local c=LP.Character; if not c then return end
    local rp=c:FindFirstChild("HumanoidRootPart"); local h=c:FindFirstChildOfClass("Humanoid")
    if not rp or not h then return end
    st.fly=s
    if flyU then flyU.Visible=s end
    if flyD then flyD.Visible=s end
    if s then
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
        st.flyForce=Instance.new("BodyForce",rp); st.flyForce.Force=Vector3.new(0,rp.AssemblyMass*WS.Gravity,0)
        st.flyVel=Instance.new("BodyVelocity",rp); st.flyVel.Velocity=Vector3.new(0,0,0); st.flyVel.MaxForce=Vector3.new(5e4,5e4,5e4)
        st.flyGyro=Instance.new("BodyGyro",rp); st.flyGyro.P=3e3; st.flyGyro.MaxTorque=Vector3.new(0,5e4,0); st.flyGyro.CFrame=rp.CFrame
        h.WalkSpeed=0
    else
        if st.flyForce then st.flyForce:Destroy(); st.flyForce=nil end
        if st.flyVel then st.flyVel:Destroy(); st.flyVel=nil end
        if st.flyGyro then st.flyGyro:Destroy(); st.flyGyro=nil end
        h.WalkSpeed=st.speed
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end
    end
end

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

local DED_ENT={"оборот","werewolf","зомби","zombie","медлен","slow","быстр","fast","вампир","vampire","enemy","враг","монстр","monster","сущност","undead","walker","horde"}
local DED_FR={"friendly","trader","торгов","ally","союз","kid","child","ребен","horse","лошад","train","поезд","camp","лагер","npc_friendly"}
local DED_G={"gold","золот"}
local DED_S={"silver","серебр"}
local DED_B={"bond","облигац"}

local function isDedEntity(model)
    if not model or model==LP.Character then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if isPlayerOrChar(model) then return false end
    if hasAny(model.Name,DED_FR) then return false end
    local hum=model:FindFirstChildOfClass("Humanoid")
    local head=model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
    if not head or not head:IsA("BasePart") then return false end
    if hum and hum.Health<=0 then return false end
    if hasAny(model.Name,DED_ENT) then return true end
    return hum~=nil
end

local function aimName(f)
    if f=="players" then return "ИГРОКИ"
    elseif f=="entities" then return "СУЩНОСТИ"
    else return "ВСЕ" end
end

local function pickPart(char)
    if st.aimPart=="body" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
    else
        return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    end
end

local function getTarget(maxD, needVisible)
    local cam=WS.CurrentCamera; if not cam then return nil end
    local org=cam.CFrame.Position; local lk=cam.CFrame.LookVector
    local best,bd=nil,-1
    local function check(hd)
        if not hd or not hd:IsA("BasePart") then return end
        local d=(hd.Position-org).Magnitude
        if d<=maxD and d>0.5 then
            local dot=(hd.Position-org).Unit:Dot(lk)
            if dot>bd and dot>0.80 then
                if needVisible then
                    local rp=RaycastParams.new()
                    rp.FilterType=Enum.RaycastFilterType.Exclude
                    rp.FilterDescendantsInstances={LP.Character,hd.Parent}
                    local hit=WS:Raycast(org,hd.Position-org,rp)
                    if not hit then best,bd=hd,dot end
                else
                    best,bd=hd,dot
                end
            end
        end
    end
    if st.aimFilter=="all" or st.aimFilter=="players" then
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and p.Character and not (LP.Team and p.Team and p.Team==LP.Team) then
                check(pickPart(p.Character))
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
                elseif st.dedEspGold and hasAny(d.Name,DED_G) then match=true
                elseif st.dedEspSilver and hasAny(d.Name,DED_S) then match=true
                elseif st.dedEspBonds and hasAny(d.Name,DED_B) then match=true end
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

local function updateEnv()
    local off=st.fullbright or st.noWeather
    for eff,orig in pairs(origEffects) do
        if eff and eff.Parent then pcall(function() eff.Enabled=(not off) and orig or false end) end
    end
    for atmo,data in pairs(origAtmo) do
        if atmo and atmo.Parent then
            pcall(function()
                if off then atmo.Density=0; atmo.Offset=0; atmo.Glare=0; atmo.Haze=0
                else atmo.Density=data.Density; atmo.Offset=data.Offset; atmo.Glare=data.Glare; atmo.Haze=data.Haze; atmo.Color=data.Color; atmo.Decay=data.Decay end
            end)
        end
    end
    pcall(function()
        if off then Lighting.FogEnd=100000; Lighting.FogStart=0 else Lighting.FogEnd=origLight.FogEnd; Lighting.FogStart=origLight.FogStart end
        if st.fullbright then
            Lighting.Brightness=2; Lighting.Ambient=Color3.fromRGB(200,200,200); Lighting.OutdoorAmbient=Color3.fromRGB(200,200,200); Lighting.ClockTime=14
        else
            Lighting.Brightness=origLight.Brightness; Lighting.Ambient=origLight.Ambient; Lighting.OutdoorAmbient=origLight.OutdoorAmbient; Lighting.ClockTime=origLight.ClockTime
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
        if origMaxZoom==nil then origMaxZoom=LP.CameraMaxZoomDistance; origMinZoom=LP.CameraMinZoomDistance end
        pcall(function() LP.CameraMaxZoomDistance=1000; LP.CameraMinZoomDistance=0.5 end)
    else
        pcall(function() LP.CameraMaxZoomDistance=origMaxZoom or 128; LP.CameraMinZoomDistance=origMinZoom or 0.5 end)
    end
end
local function setFov(v)
    st.fov=math.clamp(math.floor(v),70,120)
    local cam=WS.CurrentCamera; if cam then cam.FieldOfView=st.fov end
end
local function rejoin() pcall(function() TS:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end) end
local function serverHop()
    local done=false
    pcall(function()
        local url=string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",game.PlaceId)
        local data=Http:JSONDecode(Http:GetAsync(url))
        if data and data.data then
            for _,s in ipairs(data.data) do
                if s.id~=game.JobId and s.playing<s.maxPlayers then TS:TeleportToPlaceInstance(game.PlaceId,s.id,LP); done=true; break end
            end
        end
    end)
    if not done then pcall(function() TS:Teleport(game.PlaceId,LP) end) end
end
local function copyJob()
    local text=game.JobId.."\nhttps://www.roblox.com/games/"..game.PlaceId
    local ok=pcall(function()
        if setclipboard then setclipboard(text) elseif toclipboard then toclipboard(text) elseif Clipboard then Clipboard.set(text) end
    end)
    if not ok then print("[ADMIN_SOFT1] JobId: "..text) end
end

local function tpAllToCursor()
    local cam=WS.CurrentCamera; if not cam then return end
    local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
    local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances={LP.Character}
    local hit=WS:Raycast(ray.Origin,ray.Direction*2000,rp)
    local pos=hit and hit.Position or (ray.Origin+ray.Direction*500)
    for _,p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            pcall(function()
                p.Character:PivotTo(CFrame.new(pos+Vector3.new(math.random(-4,4),3,math.random(-4,4))))
            end)
        end
    end
end

local function freezePlayer(p)
    if not p or not p.Character then return end
    local h=p.Character:FindFirstChildOfClass("Humanoid")
    if h then pcall(function() h.WalkSpeed=0; h.JumpPower=0 end) end
end
local function watchPlayer(p)
    if not p or not p.Character then return end
    local cam=WS.CurrentCamera
    local h=p.Character:FindFirstChildOfClass("Humanoid")
    if cam and h then pcall(function() cam.CameraSubject=h end) end
end

task.spawn(function()
    while true do
        task.wait(1)
        if st.autoHeal then
            local c=LP.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
            if h and h.Health/h.MaxHealth<0.35 then
                local bp=LP:FindFirstChildOfClass("Backpack")
                if bp then
                    for _,t in ipairs(bp:GetChildren()) do
                        if t:IsA("Tool") and hasAny(t.Name,{"аптеч","heal","med","bandag","бинт","ед","food"}) then
                            pcall(function() h:EquipTool(t); task.wait(0.1); t:Activate() end)
                            break
                        end
                    end
                end
            end
        end
    end
end)

UIS.JumpRequest:Connect(function()
    if st.doubleJump and not st.fly then
        local c=LP.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
        if h and h:GetState()==Enum.HumanoidStateType.Freefall and not st.dblJumpUsed then
            st.dblJumpUsed=true
            local rp=c:FindFirstChild("HumanoidRootPart")
            if rp then rp.Velocity=Vector3.new(rp.Velocity.X,60,rp.Velocity.Z) end
            task.delay(0.3,function() st.dblJumpUsed=false end)
        end
    end
end)
RS.Heartbeat:Connect(function()
    if st.doubleJump then
        local c=LP.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
        if h and h:GetState()==Enum.HumanoidStateType.Landed then st.dblJumpUsed=false end
    end
end)

task.spawn(function()
    for _=1,15 do
        local ok,res=pcall(function()
            local ps2=LP:FindFirstChild("PlayerScripts"); if not ps2 then return nil end
            local pm=ps2:FindFirstChild("PlayerModule"); if not pm then return nil end
            return require(pm):GetControls()
        end)
        if ok and res then controls=res; st.controls=res; break end
        task.wait(0.5)
    end
end)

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
    local c=LP.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
    if h then
        if st.god then h.Health=h.MaxHealth; h.BreakJointsOnDeath=false end
        if h.WalkSpeed~=st.speed and not st.fly then h.WalkSpeed=st.speed end
        if st.fly and h.WalkSpeed~=0 then h.WalkSpeed=0 end
        if h.UseJumpPower and h.JumpPower~=st.jump then h.JumpPower=st.jump end
    end
    local cam=WS.CurrentCamera
    if cam and cam.FieldOfView~=st.fov then cam.FieldOfView=st.fov end
end)

RS.RenderStepped:Connect(function(dt)
    if st.aim then
        local t=getTarget(st.aimRadius or 500)
        if t then
            local cam=WS.CurrentCamera
            if cam then
                local targetCF=CFrame.lookAt(cam.CFrame.Position,t.Position)
                if st.aimSmooth then
                    cam.CFrame=cam.CFrame:Lerp(targetCF, st.aimSmoothVal or 0.18)
                else
                    cam.CFrame=targetCF
                end
            end
        end
    end
    if st.dedAim then
        local target=getDedEntityTarget(500,0.70)
        if target then
            local part=target:FindFirstChild("Head") or target:FindFirstChild("HumanoidRootPart")
                or target:FindFirstChild("UpperTorso") or target:FindFirstChild("Torso")
            if part and part:IsA("BasePart") and WS.CurrentCamera then
                local targetCF=CFrame.lookAt(WS.CurrentCamera.CFrame.Position,part.Position)
                if st.aimSmooth then
                    WS.CurrentCamera.CFrame=WS.CurrentCamera.CFrame:Lerp(targetCF, st.aimSmoothVal or 0.18)
                else
                    WS.CurrentCamera.CFrame=targetCF
                end
            end
        end
    end
    if st.aimLineOn and aimLine then
        local cam=WS.CurrentCamera
        if cam then
            local t=getTarget(st.aimRadius or 500)
            if t then
                local pos,onScreen=cam:WorldToViewportPoint(t.Position)
                if onScreen then
                    local cx,cy=cam.ViewportSize.X/2,cam.ViewportSize.Y/2
                    local dx=pos.X-cx; local dy=pos.Y-cy
                    local len=math.sqrt(dx*dx+dy*dy)
                    local ang=math.deg(math.atan2(dy,dx))
                    aimLine.Position=UDim2.new(0,cx,0,cy)
                    aimLine.Size=UDim2.new(0,len,0,2)
                    aimLine.Rotation=ang
                    aimLine.Visible=true
                else
                    aimLine.Visible=false
                end
            else
                aimLine.Visible=false
            end
        else
            aimLine.Visible=false
        end
    elseif aimLine then
        aimLine.Visible=false
    end
    if st.fovCircle and fovFrame then
        local cam=WS.CurrentCamera
        if cam then
            local size=math.clamp(math.floor(300*70/math.max(cam.FieldOfView,70)),120,600)
            fovFrame.Size=UDim2.new(0,size,0,size)
        end
    end
    if st.freecam then
        local cam=WS.CurrentCamera; if not cam or not st.fcCF then return end
        local mv=Vector3.new(0,0,0)
        if controls then local ok,v=pcall(function() return controls:GetMoveVector() end); if ok and v then mv=v end end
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
            local d=UIS:GetMouseDelta(); st.fcCF=st.fcCF*CFrame.Angles(-d.Y*0.005,-d.X*0.005,0)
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
UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then fcTouchLast=nil end end)

RS.Heartbeat:Connect(function()
    if st.trig then
        local t=getTarget(st.trigRadius or 300, true)
        if t then local c=LP.Character; local tl=c and c:FindFirstChildOfClass("Tool"); if tl then pcall(function() tl:Activate() end) end end
    end
    if st.dedTrig then
        local target=getDedEntityTarget(500,0.90)
        if target then local c=LP.Character; local tl=c and c:FindFirstChildOfClass("Tool"); if tl then pcall(function() tl:Activate() end) end end
    end
end)

task.spawn(function() while true do task.wait(1); if st.esp then updESP() end end end)
task.spawn(function() while true do task.wait(1); if st.dedEspGold or st.dedEspSilver or st.dedEspBonds or st.dedEspEnt then updDedESP() end end end)

task.spawn(function()
    while true do
        task.wait(0.05)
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
                if pressed then
                    for _=1,3 do pcall(function() tl:Activate() end) end
                end
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if st.ammo then
            local c=LP.Character; local conts={}
            if c then table.insert(conts,c) end
            local bp=LP:FindFirstChildOfClass("Backpack"); if bp then table.insert(conts,bp) end
            for _,co in ipairs(conts) do
                for _,d in ipairs(co:GetDescendants()) do
                    if d:IsA("IntValue") or d:IsA("NumberValue") then
                        local n=low(d.Name)
                        if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("bullet") or n:find("patron") or n:find("патрон") then
                            pcall(function() if d.Value<999 then d.Value=9999 end end)
                        end
                    end
                end
                if co:IsA("Tool") then
                    for _,at in ipairs({"Ammo","AmmoCount","Clip","ClipSize","Bullets","Mag","CurrentAmmo"}) do
                        pcall(function()
                            local v=co:GetAttribute(at)
                            if type(v)=="number" and v<999 then co:SetAttribute(at,9999) end
                        end)
                    end
                end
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
                            LP.Character:PivotTo(CFrame.new(dest)); myHrp.CFrame=CFrame.new(dest)
                        end)
                        if ok then
                            task.wait(0.05); pcall(function() t.hum:TakeDamage(999999); t.hum.Health=0 end)
                            local tool=LP.Character:FindFirstChildOfClass("Tool"); if tool then pcall(function() tool:Activate() end) end
                            st.killCd=tick()
                        end
                    end
                end
            end
        end
    end
end)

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

local function hookChar(char)
    if not char then return end
    local h=char:FindFirstChildOfClass("Humanoid")
    if h and not h:GetAttribute("SOFT24_KILL") then
        h:SetAttribute("SOFT24_KILL", true)
        h.Died:Connect(function()
            if LP.Character and char~=LP.Character then
                st.killCount=(st.killCount or 0)+1
            end
        end)
    end
end
for _,p in ipairs(Players:GetPlayers()) do
    if p~=LP then
        if p.Character then hookChar(p.Character) end
        p.CharacterAdded:Connect(hookChar)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p~=LP then p.CharacterAdded:Connect(hookChar) end
end)
task.spawn(function()
    while true do
        task.wait(2)
        for _,d in ipairs(WS:GetDescendants()) do
            if d:IsA("Model") and d~=LP.Character and d:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(d) then
                hookChar(d)
            end
        end
    end
end)

_G.ADMIN24={
    Players=Players, LP=LP, WS=WS, UIS=UIS, RS=RS, Stats=Stats, Lighting=Lighting,
    C=C, st=st, uiParent=uiParent, blur=blur, keyOK=keyOK,
    hasAny=hasAny, isAllyPlayer=isAllyPlayer, aimName=aimName,
    mkCorner=mkCorner, mkStroke=mkStroke, tween=tween, drag=drag,
    setNoclip=setNoclip, setInvis=setInvis, setSmoke=setSmoke, setFpsBoost=setFpsBoost,
    setHideWeaponFx=setHideWeaponFx, setFly=setFly, setCross=setCross,
    updESP=updESP, updDedESP=updDedESP, updateEnv=updateEnv,
    setFreecam=setFreecam, setUnlockCam=setUnlockCam, setFov=setFov,
    rejoin=rejoin, serverHop=serverHop, copyJob=copyJob,
    tpAllToCursor=tpAllToCursor, freezePlayer=freezePlayer, watchPlayer=watchPlayer,
    fixClouds=fixClouds, Http=Http,
}
-- ============================================================
-- ADMIN_SOFT1 v26 | Часть 2/3 (UI + вкладки + карточки)
-- ============================================================

aimLineGui=Instance.new("ScreenGui",uiParent)
aimLineGui.Name="AimLineGui"; aimLineGui.ResetOnSpawn=false
aimLineGui.IgnoreGuiInset=true; aimLineGui.DisplayOrder=58
aimLine=Instance.new("Frame",aimLineGui)
aimLine.AnchorPoint=Vector2.new(0,0.5); aimLine.Size=UDim2.new(0,0,0,2)
aimLine.BackgroundColor3=Color3.fromRGB(255,60,60); aimLine.BorderSizePixel=0
aimLine.Visible=false

fovGui=Instance.new("ScreenGui",uiParent)
fovGui.Name="FovCircleGui"; fovGui.ResetOnSpawn=false
fovGui.IgnoreGuiInset=true; fovGui.DisplayOrder=55
fovFrame=Instance.new("Frame",fovGui)
fovFrame.AnchorPoint=Vector2.new(0.5,0.5)
fovFrame.Position=UDim2.new(0.5,0,0.5,0)
fovFrame.Size=UDim2.new(0,300,0,300)
fovFrame.BackgroundTransparency=1; fovFrame.BorderSizePixel=0
fovFrame.Visible=false
local fovCorner=Instance.new("UICorner",fovFrame); fovCorner.CornerRadius=UDim.new(0.5,0)
local fovStroke=Instance.new("UIStroke",fovFrame)
fovStroke.Color=C.ACCENT; fovStroke.Thickness=1.5; fovStroke.Transparency=0.35

local snow=Instance.new("ScreenGui",uiParent)
snow.Name="SnowGui"; snow.ResetOnSpawn=false
snow.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
snow.IgnoreGuiInset=true; snow.DisplayOrder=0
local flakes={}
for i=1,60 do
    local f=Instance.new("Frame",snow)
    local sz=math.random(2,4)
    f.Size=UDim2.new(0,sz,0,sz); f.BackgroundColor3=C.TXT
    f.BorderSizePixel=0; f.BackgroundTransparency=math.random(20,50)/100
    f.Position=UDim2.new(math.random(),0,-0.05,0)
    mkCorner(f,4)
    flakes[i]={f=f,vy=math.random(50,110)/100,dx=math.random(-15,15)/100}
end
RS.RenderStepped:Connect(function(dt)
    for _,s in ipairs(flakes) do
        local p=s.f.Position
        local y=p.Y.Scale+s.vy*dt; local x=p.X.Scale+s.dx*dt
        if y>1.05 then y=-0.05; x=math.random() end
        if x>1.05 then x=0 elseif x<-0.05 then x=1 end
        s.f.Position=UDim2.new(x,0,y,0)
    end
end)

mGui=Instance.new("ScreenGui",uiParent)
mGui.Name="SoftMenu"; mGui.ResetOnSpawn=false
mGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
mGui.DisplayOrder=50; mGui.Enabled=false

flyU=Instance.new("TextButton",mGui)
flyU.Size=UDim2.new(0,38,0,38); flyU.Position=UDim2.new(1,-86,1,-104)
flyU.BackgroundColor3=C.CARD; flyU.BorderSizePixel=0; flyU.Text="⬆"
flyU.Font=Enum.Font.GothamBold; flyU.TextSize=18; flyU.TextColor3=C.TXT
flyU.Visible=false; flyU.Active=true; flyU.ZIndex=5
mkCorner(flyU,19); mkStroke(flyU)

flyD=Instance.new("TextButton",mGui)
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

mFrame=Instance.new("Frame",mGui)
mFrame.Size=UDim2.new(0,336,0,272); mFrame.Position=UDim2.new(0,12,0,45)
mFrame.BackgroundColor3=C.BG; mFrame.BorderSizePixel=0; mFrame.Active=true; mFrame.ZIndex=1
mkCorner(mFrame,12); mkStroke(mFrame)
uiscale=Instance.new("UIScale",mFrame); uiscale.Scale=1

local top=Instance.new("Frame",mFrame)
top.Size=UDim2.new(1,0,0,32); top.BackgroundColor3=C.BG; top.BorderSizePixel=0; top.ZIndex=1
local topLine=Instance.new("Frame",top)
topLine.Size=UDim2.new(1,-16,0,1); topLine.Position=UDim2.new(0,8,1,-1)
topLine.BackgroundColor3=C.STROKE; topLine.BorderSizePixel=0; topLine.ZIndex=2

local title=Instance.new("TextLabel",top)
title.Size=UDim2.new(1,-60,1,0); title.Position=UDim2.new(0,10,0,0)
title.BackgroundTransparency=1; title.Text="👑 SOFT MENU"
title.Font=Enum.Font.GothamBold; title.TextSize=12; title.TextColor3=C.TXT
title.TextXAlignment=Enum.TextXAlignment.Left; title.ZIndex=2

local clBtn=Instance.new("TextButton",top)
clBtn.Size=UDim2.new(0,22,0,22); clBtn.Position=UDim2.new(1,-26,0,4)
clBtn.BackgroundTransparency=1; clBtn.Text="✕"; clBtn.TextColor3=C.SUB
clBtn.Font=Enum.Font.GothamBold; clBtn.TextSize=13; clBtn.AutoButtonColor=false; clBtn.ZIndex=2
drag(mFrame,top)

fBtn=Instance.new("TextButton",mGui)
fBtn.Size=UDim2.new(0,36,0,36); fBtn.Position=UDim2.new(0,10,0.5,-18)
fBtn.BackgroundColor3=C.CARD; fBtn.BorderSizePixel=0; fBtn.Text="☯"
fBtn.Font=Enum.Font.GothamBold; fBtn.TextSize=20; fBtn.TextColor3=C.TXT
fBtn.Visible=false; fBtn.Active=true; fBtn.ZIndex=2
mkCorner(fBtn,9); mkStroke(fBtn); drag(fBtn)

local function openM() mGui.Enabled=true; mFrame.Visible=true; fBtn.Visible=false; isOpen=true end
local function closeM() mFrame.Visible=false; fBtn.Visible=true; isOpen=false end
clBtn.MouseButton1Click:Connect(closeM)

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
mkCorner(searchFrame,6); mkStroke(searchFrame)

searchBox=Instance.new("TextBox",searchFrame)
searchBox.Size=UDim2.new(1,-24,1,0); searchBox.Position=UDim2.new(0,22,0,0)
searchBox.BackgroundTransparency=1; searchBox.PlaceholderText="Search..."
searchBox.PlaceholderColor3=C.SUB; searchBox.Text=""; searchBox.ClearTextOnFocus=false
searchBox.Font=Enum.Font.Gotham; searchBox.TextSize=10; searchBox.TextColor3=C.TXT
searchBox.TextXAlignment=Enum.TextXAlignment.Left; searchBox.ZIndex=2

local tabScroll=Instance.new("ScrollingFrame",side)
tabScroll.Size=UDim2.new(1,0,1,-70); tabScroll.Position=UDim2.new(0,0,0,34)
tabScroll.BackgroundTransparency=1; tabScroll.BorderSizePixel=0
tabScroll.ScrollBarThickness=2; tabScroll.ScrollBarImageColor3=C.GOLD
tabScroll.CanvasSize=UDim2.new(0,0,0,0); tabScroll.ZIndex=1

activePill=Instance.new("Frame",tabScroll)
activePill.Size=UDim2.new(1,-8,0,32); activePill.Position=UDim2.new(0,4,0,4)
activePill.BackgroundColor3=C.GOLD; activePill.BackgroundTransparency=0.72
activePill.BorderSizePixel=0; activePill.ZIndex=1
mkCorner(activePill,7)
local pillStroke=Instance.new("UIStroke",activePill)
pillStroke.Color=C.GOLD; pillStroke.Thickness=1; pillStroke.Transparency=0.35
local pillGrad=Instance.new("UIGradient",activePill)
pillGrad.Color=ColorSequence.new(Color3.fromRGB(255,220,110),Color3.fromRGB(235,155,35))

local themeBtn=Instance.new("TextButton",side)
themeBtn.Size=UDim2.new(1,-8,0,26); themeBtn.Position=UDim2.new(0,4,1,-30)
themeBtn.BackgroundColor3=C.CARD; themeBtn.BorderSizePixel=0
themeBtn.Text="  ⚙  Настройки"; themeBtn.Font=Enum.Font.Gotham
themeBtn.TextSize=10; themeBtn.TextColor3=C.TXT; themeBtn.TextXAlignment=Enum.TextXAlignment.Left
themeBtn.AutoButtonColor=false; themeBtn.ZIndex=2
mkCorner(themeBtn,7); mkStroke(themeBtn)

contentHeader=Instance.new("TextLabel",mFrame)
contentHeader.Size=UDim2.new(1,-(SW+16),0,22)
contentHeader.Position=UDim2.new(0,SW+8,0,36)
contentHeader.BackgroundTransparency=1; contentHeader.Text="👤 1. ИГРОК"
contentHeader.Font=Enum.Font.GothamBold; contentHeader.TextSize=11
contentHeader.TextColor3=C.GOLD_TXT; contentHeader.TextXAlignment=Enum.TextXAlignment.Left
contentHeader.ZIndex=2

contentScroll=Instance.new("ScrollingFrame",mFrame)
contentScroll.Size=UDim2.new(1,-(SW+16),1,-68)
contentScroll.Position=UDim2.new(0,SW+8,0,60)
contentScroll.BackgroundTransparency=1; contentScroll.BorderSizePixel=0
contentScroll.ScrollBarThickness=2; contentScroll.ScrollBarImageColor3=C.GOLD
contentScroll.CanvasSize=UDim2.new(0,0,0,0); contentScroll.ZIndex=2

plPanel=Instance.new("ScrollingFrame",mFrame)
plPanel.Size=UDim2.new(1,-(SW+16),1,-68)
plPanel.Position=UDim2.new(0,SW+8,0,60)
plPanel.BackgroundTransparency=1; plPanel.BorderSizePixel=0
plPanel.ScrollBarThickness=2; plPanel.ScrollBarImageColor3=C.GOLD
plPanel.CanvasSize=UDim2.new(0,0,0,0); plPanel.ZIndex=2
plPanel.Visible=false

function refreshPlayerList()
    for _,c in ipairs(plPanel:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    local y=0
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP then
            local row=Instance.new("Frame",plPanel)
            row.Size=UDim2.new(1,-8,0,32); row.Position=UDim2.new(0,0,0,y); y=y+36
            row.BackgroundColor3=C.CARD; row.BorderSizePixel=0
            mkCorner(row,7); mkStroke(row)
            local nm=Instance.new("TextLabel",row)
            nm.Size=UDim2.new(1,-250,1,0); nm.Position=UDim2.new(0,8,0,0)
            nm.BackgroundTransparency=1; nm.Text=p.Name..(p.Team and (" ["..p.Team.Name.."]") or "")
            nm.Font=Enum.Font.GothamBold; nm.TextSize=9; nm.TextColor3=C.TXT
            nm.TextXAlignment=Enum.TextXAlignment.Left
            local function btn(txt,x,w,cb)
                local b=Instance.new("TextButton",row)
                b.Size=UDim2.new(0,w,0,22); b.Position=UDim2.new(1,-x,0.5,-11)
                b.BackgroundColor3=C.ACCENT; b.BorderSizePixel=0; b.Text=txt
                b.Font=Enum.Font.GothamBold; b.TextSize=8; b.TextColor3=C.TXT
                b.AutoButtonColor=false; mkCorner(b,5)
                b.MouseButton1Click:Connect(cb)
                return b
            end
            btn("ТП",248,44,function()
                local c=LP.Character; local hr=c and c:FindFirstChild("HumanoidRootPart")
                if hr and p.Character then
                    pcall(function() p.Character:PivotTo(hr.CFrame*CFrame.new(0,0,-4)) end)
                end
            end)
            btn("Заморозить",200,44,function() freezePlayer(p) end)
            btn("Разморозить",152,44,function()
                if p.Character then
                    local h=p.Character:FindFirstChildOfClass("Humanoid")
                    if h then pcall(function() h.WalkSpeed=16; h.JumpPower=50 end) end
                end
            end)
            btn("Следить",104,44,function() watchPlayer(p) end)
            btn("Кик",56,44,function() pcall(function() p:Kick("Bye") end) end)
        end
    end
    plPanel.CanvasSize=UDim2.new(0,0,0,y+10)
end

local function mkToggle(parent,init,cb)
    local tr=Instance.new("Frame",parent)
    tr.Size=UDim2.new(0,28,0,14); tr.AnchorPoint=Vector2.new(1,0.5)
    tr.Position=UDim2.new(1,-8,0.5,0)
    tr.BackgroundColor3=init and C.ACCENT or C.OFF; tr.BorderSizePixel=0; tr.ZIndex=2
    mkCorner(tr,7)
    local knob=Instance.new("Frame",tr)
    knob.Size=UDim2.new(0,10,0,10); knob.AnchorPoint=Vector2.new(0,0.5)
    knob.Position=UDim2.new(0,init and 17 or 2,0.5,0)
    knob.BackgroundColor3=C.TXT; knob.BorderSizePixel=0; knob.ZIndex=3
    mkCorner(knob,5)
    local state=init
    local btn=Instance.new("TextButton",tr)
    btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""; btn.ZIndex=4
    btn.MouseButton1Click:Connect(function()
        state=not state
        tween(tr,0.14,{BackgroundColor3=state and C.ACCENT or C.OFF})
        tween(knob,0.14,{Position=UDim2.new(0,state and 17 or 2,0.5,0)})
        cb(state)
    end)
end

local function addToggle(tabId,titleTxt,descTxt,init,cb)
    local card=Instance.new("Frame",contentScroll)
    card.Size=UDim2.new(1,-8,0,descTxt and 40 or 32)
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card); card.Visible=false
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
    mkToggle(card,init,cb)
    table.insert(allCards,{card=card,title=titleTxt,desc=dl,tab=tabId})
end

local function addAction(tabId,titleTxt,descTxt,btnTxt,cb)
    local card=Instance.new("Frame",contentScroll)
    card.Size=UDim2.new(1,-8,0,descTxt and 40 or 32)
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card); card.Visible=false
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
    b.AutoButtonColor=false; b.ZIndex=3; mkCorner(b,6)
    b.MouseButton1Click:Connect(function()
        tween(b,0.1,{BackgroundColor3=C.CARD2})
        task.delay(0.15,function() if b and b.Parent then tween(b,0.12,{BackgroundColor3=C.ACCENT}) end end)
        cb()
    end)
    table.insert(allCards,{card=card,title=titleTxt,desc=dl,tab=tabId})
    return b
end

local function addInput(tabId,titleTxt,defVal,cb)
    local card=Instance.new("Frame",contentScroll)
    card.Size=UDim2.new(1,-8,0,32)
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card); card.Visible=false
    local tl=Instance.new("TextLabel",card)
    tl.Size=UDim2.new(1,-70,1,0); tl.Position=UDim2.new(0,8,0,0)
    tl.BackgroundTransparency=1; tl.Text=titleTxt..": "..tostring(defVal)
    tl.Font=Enum.Font.GothamBold; tl.TextSize=9; tl.TextColor3=C.TXT
    tl.TextXAlignment=Enum.TextXAlignment.Left; tl.ZIndex=3
    local box=Instance.new("TextBox",card)
    box.Size=UDim2.new(0,50,0,20); box.Position=UDim2.new(1,-56,0.5,-10)
    box.BackgroundColor3=C.CARD2; box.BorderSizePixel=0; box.PlaceholderText="..."
    box.PlaceholderColor3=C.SUB; box.Text=""; box.ClearTextOnFocus=false
    box.Font=Enum.Font.GothamBold; box.TextSize=9; box.TextColor3=C.TXT
    box.ZIndex=3; mkCorner(box,5); mkStroke(box)
    box.FocusLost:Connect(function()
        local v=tonumber(box.Text)
        if v then
            local res=cb(v)
            tl.Text=titleTxt..": "..tostring(res~=nil and res or v); box.Text=""
        end
    end)
    table.insert(allCards,{card=card,title=titleTxt,desc=tl,tab=tabId})
    return tl
end

applySearch=function()
    local q=""
    if searchBox and searchBox.Parent then q=string.lower(searchBox.Text or "") end
    local activeId=(activeTab and activeTab.id) or "player"
    local y=0
    for _,c in ipairs(allCards) do
        if c and c.card then
            local title=c.title or ""
            local match=(q=="") or (string.find(string.lower(title),q,1,true)~=nil)
            local show=match and (c.tab==activeId)
            c.card.Visible=show
            if show then c.card.Position=UDim2.new(0,0,0,y); y=y+36 end
        end
    end
    contentScroll.CanvasSize=UDim2.new(0,0,0,y+10)
end

local function selectTab(t)
    if not t then return end
    activeTab=t
    tween(activePill,0.2,{Position=t.btn.Position,Size=UDim2.new(1,-8,0,32)},Enum.EasingStyle.Back,Enum.EasingDirection.Out)
    for _,x in ipairs(tabs) do
        local on=(x==t)
        tween(x.lb,0.16,{TextColor3=on and C.GOLD_TXT or C.SUB})
        tween(x.ic,0.16,{TextColor3=on and C.GOLD_TXT or C.SUB})
        tween(x.ul,0.16,{BackgroundTransparency=on and 0 or 1})
        x.ul.BackgroundColor3=C.GOLD
    end
    contentHeader.Text=t.emoji.." "..t.label
    if gearPanel then gearPanel.Visible=false end
    if plPanel then plPanel.Visible=false end
    contentScroll.Visible=true; contentHeader.Visible=true
    applySearch()
end

local function addTab(id,emoji,label)
    local idx=#tabs
    local btn=Instance.new("TextButton",tabScroll)
    btn.Size=UDim2.new(1,-8,0,32); btn.Position=UDim2.new(0,4,0,idx*34+4)
    btn.BackgroundTransparency=1; btn.BorderSizePixel=0
    btn.Text=""; btn.AutoButtonColor=false; btn.ZIndex=2
    local ul=Instance.new("Frame",btn)
    ul.Name="UL"; ul.Size=UDim2.new(0,3,0.55,0); ul.Position=UDim2.new(0,0,0.22,0)
    ul.BackgroundColor3=C.GOLD; ul.BorderSizePixel=0; ul.BackgroundTransparency=1; ul.ZIndex=3
    mkCorner(ul,2)
    local ic=Instance.new("TextLabel",btn)
    ic.Size=UDim2.new(0,24,1,0); ic.Position=UDim2.new(0,6,0,0)
    ic.BackgroundTransparency=1; ic.Text=emoji
    ic.Font=Enum.Font.GothamBold; ic.TextSize=13; ic.TextColor3=C.SUB; ic.ZIndex=3
    local lb=Instance.new("TextLabel",btn)
    lb.Size=UDim2.new(1,-32,1,0); lb.Position=UDim2.new(0,30,0,0)
    lb.BackgroundTransparency=1; lb.Text=label
    lb.Font=Enum.Font.GothamBold; lb.TextSize=9; lb.TextColor3=C.SUB
    lb.TextXAlignment=Enum.TextXAlignment.Left; lb.ZIndex=3
    local t={id=id,btn=btn,ic=ic,lb=lb,ul=ul,emoji=emoji,label=label}
    table.insert(tabs,t)
    btn.MouseButton1Click:Connect(function()
        tween(btn,0.06,{Size=UDim2.new(1,-12,0,31)})
        task.delay(0.06,function() if btn and btn.Parent then tween(btn,0.12,{Size=UDim2.new(1,-8,0,32)}) end end)
        selectTab(t)
    end)
    return t
end

local pPlayer=addTab("player","👤","1. ИГРОК")
local pSoft=addTab("soft","🎯","2. СОФТ")
local pSecret=addTab("secret","😈","3. СЕКРЕТ")
local pDed=addTab("ded","🚂","4. DED RAILS")
local pWorld=addTab("world","🌍","5. МИР / УТИЛ.")
local pStats=addTab("stats","📊","6. СТАТИСТИКА")
local pFast=addTab("fast","⚡","7. БЫСТРЫЕ ДЕЙСТВИЯ")
tabScroll.CanvasSize=UDim2.new(0,0,0,#tabs*34+10)

-- 1. ИГРОК
addToggle("player","Бессмертие","Health=MaxHealth",st.god,function(v) st.god=v end)
addToggle("player","Ноуклип","Проход сквозь объекты",st.noclip,function(v) setNoclip(v) end)
addToggle("player","Полёт","Джойстик + ⬆/⬇",st.fly,function(v) setFly(v) end)
addToggle("player","Невидимость","Прозрачность частей",st.invis,function(v) setInvis(v) end)
addToggle("player","Буст ФПС","Отключить частицы",st.fps,function(v) setFpsBoost(v) end)
addToggle("player","Авто-хил","Лечение при HP<35%",st.autoHeal,function(v) st.autoHeal=v end)
addToggle("player","Двойной прыжок","2-й прыжок в воздухе",st.doubleJump,function(v) st.doubleJump=v end)
addInput("player","Скорость",16,function(v) st.speed=math.clamp(math.floor(v),12,500); return st.speed end)
addInput("player","Прыжок",50,function(v) st.jump=math.clamp(math.floor(v),50,500); return st.jump end)
addInput("player","Скор. полёта",65,function(v) st.flySpd=math.clamp(math.floor(v),20,200); return st.flySpd end)

-- 2. СОФТ
addToggle("soft","Крестный прицел","4 линии",st.cross,function(v) setCross(v) end)
addToggle("soft","Аим бот","Аим по выбранной части",st.aim,function(v) st.aim=v end)
addAction("soft","Аим режим","Плавный / Резкий","РЕЗКИЙ",function()
    st.aimSmooth=not st.aimSmooth
    for _,c in ipairs(allCards) do
        if c.title=="Аим режим" then
            local b=c.card:FindFirstChildOfClass("TextButton")
            if b then b.Text=st.aimSmooth and "ПЛАВНЫЙ" or "РЕЗКИЙ" end
        end
    end
end)
addAction("soft","Часть аима","ГОЛОВА / КОРПУС","ГОЛОВА",function()
    st.aimPart=(st.aimPart=="head") and "body" or "head"
    for _,c in ipairs(allCards) do
        if c.title=="Часть аима" then
            local b=c.card:FindFirstChildOfClass("TextButton")
            if b then b.Text=st.aimPart=="head" and "ГОЛОВА" or "КОРПУС" end
        end
    end
end)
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
addInput("soft","Радиус аима",500,function(v) st.aimRadius=math.clamp(math.floor(v),100,1000); return st.aimRadius end)
addInput("soft","Радиус триггера",300,function(v) st.trigRadius=math.clamp(math.floor(v),100,1000); return st.trigRadius end)
addInput("soft","Плавность (1-100)",18,function(v) st.aimSmoothVal=math.clamp(v/100,0.05,1); return math.floor(st.aimSmoothVal*100) end)
addToggle("soft","Линия до цели","Линия от центра к цели",st.aimLineOn,function(v) st.aimLineOn=v; aimLine.Visible=false end)
addToggle("soft","FOV-круг","Визуальный радиус",st.fovCircle,function(v) st.fovCircle=v; fovFrame.Visible=v end)
addToggle("soft","Триггер бот","Стреляет когда видит",st.trig,function(v) st.trig=v end)
addToggle("soft","ESP (белая обводка)","Подсветка игроков",st.esp,function(v) st.esp=v; updESP() end)
addToggle("soft","Беск. патроны","9999 в ammo/clip/mag",st.ammo,function(v) st.ammo=v end)
addToggle("soft","Без отдачи/разброса","Recoil/Spread=0",st.noRecoil,function(v) st.noRecoil=v end)
addToggle("soft","Скорострельность","FireRate=0.01",st.rapidFire,function(v) st.rapidFire=v end)
addToggle("soft","ФАРМ KILL (игроки-враги)","ТП к врагу и убить",st.farmKill,function(v) st.farmKill=v end)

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
addAction("secret","ТП по прицелу","Клик -> телепорт","ТП",tpCursor)
addAction("secret","ТП всех в точку прицела","Все враги летят в центр экрана","ТП",function() tpAllToCursor() end)
addAction("secret","Всех ко мне","Стягивает врагов к тебе","ТП",function()
    local c=LP.Character; local hrp=c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _,p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            pcall(function() p.Character:PivotTo(hrp.CFrame*CFrame.new(math.random(-4,4),0,math.random(-4,4))) end)
        end
    end
end)
addAction("secret","Убить всех врагов","Health=0","Убить",function()
    for _,p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            local h=p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.Health=0 end) end
        end
    end
end)
addAction("secret","Замедлить всех до 5","WalkSpeed=5","Замед.",function()
    for _,p in ipairs(Players:GetPlayers()) do
        if not isAllyPlayer(p) and p.Character then
            local h=p.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.WalkSpeed=5 end) end
        end
    end
end)
addAction("secret","Список игроков","ТП / Заморозка / Кик / Слежка","Открыть",function()
    contentScroll.Visible=false
    contentHeader.Visible=false
    plPanel.Visible=true
    refreshPlayerList()
end)
addAction("secret","Выйти с сервера","Kick","Выйти",function() pcall(function() LP:Kick("Выход") end) end)

-- 4. DED RAILS
addToggle("ded","Аим бот (сущности, 500)","Оборотень, зомби, вампир",st.dedAim,function(v) st.dedAim=v end)
addToggle("ded","Триггер бот (сущности, 500)","Авто-выстрел",st.dedTrig,function(v) st.dedTrig=v end)
addToggle("ded","Ноуклип (DED)","Синхрон",st.noclip,function(v) setNoclip(v) end)
addAction("ded","ТП к поезду","Train/Locomotive/Поезд","ТП",function()
    local words={"train","locomotive","поезд","вагон","engine","rail"}
    for _,d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and hasAny(d.Name,words) then
            local ok,cf=pcall(function() return d:IsA("Model") and d:GetPivot() or d.CFrame end)
            if ok and cf then
                local c=LP.Character; local hrp=c and c:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local dest=cf.Position+Vector3.new(0,4,0)
                    pcall(function() c:PivotTo(CFrame.new(dest)) end); pcall(function() hrp.CFrame=CFrame.new(dest) end)
                end
                break
            end
        end
    end
end)
addToggle("ded","ESP Золото","Красным",st.dedEspGold,function(v) st.dedEspGold=v; updDedESP() end)
addToggle("ded","ESP Серебро","Красным",st.dedEspSilver,function(v) st.dedEspSilver=v; updDedESP() end)
addToggle("ded","ESP Облигации","Красным",st.dedEspBonds,function(v) st.dedEspBonds=v; updDedESP() end)
addToggle("ded","ESP Сущности","Красным",st.dedEspEnt,function(v) st.dedEspEnt=v; updDedESP() end)

-- 5. МИР / УТИЛИТЫ
addToggle("world","Фуллбрайт","Яркий свет",st.fullbright,function(v) st.fullbright=v; updateEnv() end)
addToggle("world","Убрать туман/погоду","Отключает эффекты",st.noWeather,function(v) st.noWeather=v; updateEnv() end)
addToggle("world","Свободная камера","Откреплена",st.freecam,function(v) setFreecam(v) end)
addToggle("world","Вид от 3-го лица","Лимит 1000",st.unlockCam,function(v) setUnlockCam(v) end)
addInput("world","Поле зрения (FOV)",70,function(v) setFov(v); return st.fov end)
addToggle("world","Авто-кликер","Клик в центр",st.autoClick,function(v) st.autoClick=v end)
addInput("world","Клик (мс)",100,function(v) st.clickDelay=math.clamp(math.floor(v),40,300); return st.clickDelay end)
addToggle("world","Скрыть эффекты оружия","Убирает вспышки/трейлы",st.hideWeaponFx,function(v)
    st.hideWeaponFx=v
    setHideWeaponFx(v)
    if v then
        task.spawn(function()
            while st.hideWeaponFx do task.wait(0.5); setHideWeaponFx(true) end
        end)
    end
end)
addAction("world","Перезаход (Rejoin)","Rejoin","Go",rejoin)
addAction("world","Смена сервера (Server Hop)","Другой сервер","Go",serverHop)
addToggle("world","Анти-АФК","Клик каждые 60 сек",st.antiAfk,function(v) st.antiAfk=v end)
addAction("world","Копировать JobId","В буфер","Copy",copyJob)

-- 6. СТАТИСТИКА
local statTimerLabel=addInput("stats","Таймер сессии (0:00)",0,function(v) return 0 end)
local statKillLabel=addInput("stats","Счётчик убийств",0,function(v) return 0 end)

task.spawn(function()
    while true do
        task.wait(1)
        local elapsed=tick()-(st.statsTime or tick())
        local m=math.floor(elapsed/60); local s=math.floor(elapsed%60)
        if statTimerLabel then statTimerLabel.Text=string.format("Таймер сессии: %d:%02d",m,s) end
        if statKillLabel then statKillLabel.Text="Счётчик убийств: "..tostring(st.killCount or 0) end
    end
end)

-- 7. БЫСТРЫЕ ДЕЙСТВИЯ
addAction("fast","Всё выключить","Отключает все функции","ВЫКЛ",function()
    for k,v in pairs(st) do
        if type(v)=="boolean" then st[k]=false end
    end
    setNoclip(false); setInvis(false); setSmoke(false); setFly(false)
    setFpsBoost(false); setCross(false); updateEnv()
    if aimLine then aimLine.Visible=false end
    if fovFrame then fovFrame.Visible=false end
    if plPanel then plPanel.Visible=false end
end)
addAction("fast","Респавн персонажа","Убить себя для респавна","РЕСПАВН",function()
    local c=LP.Character
    if c then
        local h=c:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h.Health=0 end) end
    end
end)
addAction("fast","ТП в лагерь","Ищет Campfire/Костёр","ТП",function()
    for _,d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and hasAny(d.Name,{"campfire","костер","костёр","camp"}) then
            local ok,cf=pcall(function() return d:IsA("Model") and d:GetPivot() or d.CFrame end)
            if ok and cf then
                local c=LP.Character
                if c then pcall(function() c:PivotTo(CFrame.new(cf.Position+Vector3.new(0,4,0))) end) end
                break
            end
        end
    end
end)
addAction("fast","ТП к поезду","Train/Поезд","ТП",function()
    for _,d in ipairs(WS:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("BasePart")) and hasAny(d.Name,{"train","locomotive","поезд","rail"}) then
            local ok,cf=pcall(function() return d:IsA("Model") and d:GetPivot() or d.CFrame end)
            if ok and cf then
                local c=LP.Character
                if c then pcall(function() c:PivotTo(CFrame.new(cf.Position+Vector3.new(0,4,0))) end) end
                break
            end
        end
    end
end)
-- ============================================================
-- ADMIN_SOFT1 v26 | Часть 3/3 (настройки, пароль, красота, старт)
-- ============================================================

-- Кнопка «Назад» для списка игроков
local plBack=Instance.new("TextButton",mFrame)
plBack.Size=UDim2.new(0,54,0,20)
plBack.Position=UDim2.new(0,SW+8,0,36)
plBack.BackgroundColor3=C.CARD2; plBack.BorderSizePixel=0; plBack.Text="Назад"
plBack.Font=Enum.Font.GothamBold; plBack.TextSize=9; plBack.TextColor3=C.TXT
plBack.AutoButtonColor=false; plBack.ZIndex=5; plBack.Visible=false
mkCorner(plBack,6); mkStroke(plBack)
plBack.MouseButton1Click:Connect(function()
    plPanel.Visible=false; plBack.Visible=false
    contentScroll.Visible=true; contentHeader.Visible=true
    if activeTab then contentHeader.Text=activeTab.emoji.." "..activeTab.label; applySearch() end
end)
plPanel:GetPropertyChangedSignal("Visible"):Connect(function()
    plBack.Visible=plPanel.Visible
    if plPanel.Visible then contentHeader.Visible=false; contentScroll.Visible=false end
end)

-- Пульсация золотой плашки
task.spawn(function()
    while true do
        task.wait(1.0)
        if pillStroke then
            Tw:Create(pillStroke,TweenInfo.new(0.7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Transparency=0.15}):Play()
            task.wait(0.7)
            Tw:Create(pillStroke,TweenInfo.new(0.7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Transparency=0.45}):Play()
        end
    end
end)

-- Плавное открытие меню (масштаб)
mFrame:GetPropertyChangedSignal("Visible"):Connect(function()
    if mFrame.Visible then
        if uiscale then
            uiscale.Scale=0.8
            Tw:Create(uiscale,TweenInfo.new(0.18,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=st.menuScale or 1}):Play()
        end
    end
end)

-- Цветные точки слева от карточек-тумблеров
local function getToggleFrame(card)
    for _,ch in ipairs(card:GetChildren()) do
        if ch:IsA("Frame") and ch.AnchorPoint.X==1 and ch.AnchorPoint.Y==0.5
            and ch.Size.X.Offset==28 and ch.Size.Y.Offset==14 then
            return ch
        end
    end
    return nil
end

for _,c in ipairs(allCards) do
    if c.card then
        local tf=getToggleFrame(c.card)
        if tf then
            local dot=Instance.new("Frame",c.card)
            dot.Size=UDim2.new(0,6,0,6)
            dot.Position=UDim2.new(0,2,0,8)
            dot.BackgroundColor3=C.SUB
            dot.BorderSizePixel=0; dot.ZIndex=4
            mkCorner(dot,3)
            c.dot=dot
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.4)
        for _,c in ipairs(allCards) do
            if c.dot and c.card and c.card.Visible then
                local tf=getToggleFrame(c.card)
                if tf then
                    if tf.BackgroundColor3==C.ACCENT then
                        c.dot.BackgroundColor3=Color3.fromRGB(90,220,110)
                    else
                        c.dot.BackgroundColor3=C.SUB
                    end
                end
            end
        end
    end
end)

-- ============================================================
--  ШЕСТЕРЁНКА / НАСТРОЙКИ
-- ============================================================
gearPanel=Instance.new("Frame",mFrame)
gearPanel.Size=UDim2.new(1,-(SW+16),1,-68)
gearPanel.Position=UDim2.new(0,SW+8,0,60)
gearPanel.BackgroundTransparency=1; gearPanel.Visible=false; gearPanel.ZIndex=2

local gearTop=Instance.new("Frame",gearPanel)
gearTop.Size=UDim2.new(1,-8,0,24); gearTop.Position=UDim2.new(0,0,0,0)
gearTop.BackgroundTransparency=1; gearTop.ZIndex=2

local gHeader=Instance.new("TextLabel",gearTop)
gHeader.Size=UDim2.new(1,-60,1,0); gHeader.BackgroundTransparency=1; gHeader.Text="⚙ Настройки"
gHeader.Font=Enum.Font.GothamBold; gHeader.TextSize=11; gHeader.TextColor3=C.GOLD_TXT
gHeader.TextXAlignment=Enum.TextXAlignment.Left; gHeader.ZIndex=3

local bBack=Instance.new("TextButton",gearTop)
bBack.Size=UDim2.new(0,54,0,20); bBack.Position=UDim2.new(1,-54,0,2)
bBack.BackgroundColor3=C.CARD2; bBack.BorderSizePixel=0; bBack.Text="Назад"
bBack.Font=Enum.Font.GothamBold; bBack.TextSize=9; bBack.TextColor3=C.TXT
bBack.AutoButtonColor=false; bBack.ZIndex=3; mkCorner(bBack,6)
bBack.MouseButton1Click:Connect(function()
    gearPanel.Visible=false; plPanel.Visible=false; plBack.Visible=false
    contentScroll.Visible=true; contentHeader.Visible=true
    if activeTab then contentHeader.Text=activeTab.emoji.." "..activeTab.label; applySearch() end
end)

local gearList=Instance.new("ScrollingFrame",gearPanel)
gearList.Size=UDim2.new(1,-8,1,-28); gearList.Position=UDim2.new(0,0,0,28)
gearList.BackgroundTransparency=1; gearList.BorderSizePixel=0
gearList.ScrollBarThickness=2; gearList.ScrollBarImageColor3=C.GOLD
gearList.CanvasSize=UDim2.new(0,0,0,0); gearList.ZIndex=2

local gY=0
local function mkGearToggle(titleTxt,descTxt,init,cb)
    local card=Instance.new("Frame",gearList)
    card.Size=UDim2.new(1,-8,0,descTxt and 40 or 32)
    card.Position=UDim2.new(0,0,0,gY); gY=gY+36
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card)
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
    local tr=Instance.new("Frame",card)
    tr.Size=UDim2.new(0,28,0,14); tr.AnchorPoint=Vector2.new(1,0.5)
    tr.Position=UDim2.new(1,-8,0.5,0)
    tr.BackgroundColor3=init and C.ACCENT or C.OFF; tr.BorderSizePixel=0; tr.ZIndex=2
    mkCorner(tr,7)
    local knob=Instance.new("Frame",tr)
    knob.Size=UDim2.new(0,10,0,10); knob.AnchorPoint=Vector2.new(0,0.5)
    knob.Position=UDim2.new(0,init and 17 or 2,0.5,0)
    knob.BackgroundColor3=C.TXT; knob.BorderSizePixel=0; knob.ZIndex=3
    mkCorner(knob,5)
    local state=init
    local btn=Instance.new("TextButton",tr)
    btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""; btn.ZIndex=4
    btn.MouseButton1Click:Connect(function()
        state=not state
        tween(tr,0.14,{BackgroundColor3=state and C.ACCENT or C.OFF})
        tween(knob,0.14,{Position=UDim2.new(0,state and 17 or 2,0.5,0)})
        cb(state)
    end)
end
local function mkGearBtn(titleTxt,descTxt,btnTxt,cb)
    local card=Instance.new("Frame",gearList)
    card.Size=UDim2.new(1,-8,0,descTxt and 40 or 32)
    card.Position=UDim2.new(0,0,0,gY); gY=gY+36
    card.BackgroundColor3=C.CARD; card.BorderSizePixel=0; card.ZIndex=2
    mkCorner(card,7); mkStroke(card)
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
        tween(b,0.1,{BackgroundColor3=C.CARD2})
        task.delay(0.15,function() if b and b.Parent then tween(b,0.12,{BackgroundColor3=C.ACCENT}) end end)
        cb()
    end)
end

mkGearToggle("ФПС/Пинг","Окно с FPS и пингом",false,function(v)
    fpsEnabled=v
    if v then
        if not infoB then
            infoB=Instance.new("Frame",mGui)
            infoB.Size=UDim2.new(0,135,0,24); infoB.Position=UDim2.new(1,-145,0,10)
            infoB.BackgroundColor3=C.CARD; infoB.BackgroundTransparency=0.1
            infoB.BorderSizePixel=0; infoB.Active=true; infoB.ZIndex=15
            mkCorner(infoB,7); mkStroke(infoB); drag(infoB)
            local infoL=Instance.new("TextLabel",infoB)
            infoL.Size=UDim2.new(1,-6,1,-2); infoL.Position=UDim2.new(0,3,0,1)
            infoL.BackgroundTransparency=1; infoL.Text="FPS: -- | Ping: -- ms"
            infoL.Font=Enum.Font.GothamBold; infoL.TextSize=11; infoL.TextColor3=C.TXT
            infoB._label=infoL
        end
        infoB.Visible=true
    elseif infoB then infoB.Visible=false end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if fpsEnabled and infoB and infoB._label then
            local ok,ping=pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            infoB._label.Text="FPS: "..math.floor(1/RS.RenderStepped:Wait()).." | Ping: "..(ok and math.floor(ping) or 0).." ms"
        end
    end
end)

mkGearToggle("Антикик","Подмена LP.Kick",false,function(v)
    if v then pcall(function() LP.Kick=function() end end) end
end)

mkGearBtn("Прозрачность","0% / 20% / 40% / 60% / 80%","Next",function()
    local vals={0,0.2,0.4,0.6,0.8}; local nxt=0
    for _,x in ipairs(vals) do if x>st.menuTrans+0.01 then nxt=x; break end end
    if st.menuTrans>=0.79 then nxt=0 end
    st.menuTrans=math.clamp(nxt,0,0.8)
    mFrame.BackgroundTransparency=st.menuTrans
    side.BackgroundTransparency=st.menuTrans
end)

mkGearBtn("Размер меню","80% / 100% / 120%","Next",function()
    local vals={0.8,1.0,1.2}; local nxt=0.8
    for _,x in ipairs(vals) do if x>st.menuScale+0.01 then nxt=x; break end end
    if st.menuScale>=1.19 then nxt=0.8 end
    st.menuScale=math.clamp(nxt,0.8,1.2)
    if uiscale then uiscale.Scale=st.menuScale end
end)

mkGearBtn("Сохранить настройки","Speed, Jump, Fly, FOV, Click, UI","Save",function()
    local cfg={speed=st.speed,jump=st.jump,flySpd=st.flySpd,fov=st.fov,
        clickDelay=st.clickDelay,aimFilter=st.aimFilter,menuTrans=st.menuTrans,menuScale=st.menuScale,
        aimRadius=st.aimRadius,trigRadius=st.trigRadius,aimSmoothVal=st.aimSmoothVal,aimPart=st.aimPart}
    pcall(function() if writefile then writefile("ADMIN_SOFT1_cfg.json",Http:JSONEncode(cfg)) end end)
    _G.__adminSoftCfg=cfg
end)

mkGearBtn("Загрузить настройки","Применить сохранённые","Load",function()
    local cfg=nil
    pcall(function() if isfile and isfile("ADMIN_SOFT1_cfg.json") then cfg=Http:JSONDecode(readfile("ADMIN_SOFT1_cfg.json")) end end)
    if not cfg then cfg=_G.__adminSoftCfg end
    if cfg and type(cfg)=="table" then
        if cfg.speed then st.speed=cfg.speed end
        if cfg.jump then st.jump=cfg.jump end
        if cfg.flySpd then st.flySpd=cfg.flySpd end
        if cfg.fov then setFov(cfg.fov) end
        if cfg.clickDelay then st.clickDelay=cfg.clickDelay end
        if cfg.aimFilter then st.aimFilter=cfg.aimFilter end
        if cfg.aimRadius then st.aimRadius=cfg.aimRadius end
        if cfg.trigRadius then st.trigRadius=cfg.trigRadius end
        if cfg.aimSmoothVal then st.aimSmoothVal=cfg.aimSmoothVal end
        if cfg.aimPart then st.aimPart=cfg.aimPart end
        if cfg.menuTrans then st.menuTrans=cfg.menuTrans; mFrame.BackgroundTransparency=cfg.menuTrans; side.BackgroundTransparency=cfg.menuTrans end
        if cfg.menuScale then st.menuScale=cfg.menuScale; if uiscale then uiscale.Scale=cfg.menuScale end end
    end
end)

gearList.CanvasSize=UDim2.new(0,0,0,gY+10)

themeBtn.MouseButton1Click:Connect(function()
    gearPanel.Visible=true
    plPanel.Visible=false; plBack.Visible=false
    contentScroll.Visible=false; contentHeader.Visible=false
    gearPanel.Position=UDim2.new(0,SW+18,0,60)
    tween(gearPanel,0.16,{Position=UDim2.new(0,SW+8,0,60)})
end)

-- ============================================================
--  ПАРОЛЬ
-- ============================================================
local function showPass()
    if keyOK or (ps and ps.Parent) then return end
    blur.Enabled=true
    ps=Instance.new("ScreenGui",uiParent)
    ps.Name="PasswordScreen"; ps.ResetOnSpawn=false
    ps.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    ps.DisplayOrder=999; ps.IgnoreGuiInset=true

    local pf=Instance.new("Frame",ps)
    pf.AnchorPoint=Vector2.new(0.5,0.5); pf.Position=UDim2.new(0.5,0,0.5,0)
    pf.Size=UDim2.new(0,250,0,120); pf.BackgroundColor3=C.BG; pf.BorderSizePixel=0
    mkCorner(pf,12); mkStroke(pf)

    local tl=Instance.new("TextLabel",pf)
    tl.Size=UDim2.new(1,0,0,32); tl.BackgroundTransparency=1
    tl.Text="Введите ключ:"; tl.Font=Enum.Font.GothamBold; tl.TextSize=18; tl.TextColor3=C.TXT

    tb=Instance.new("TextBox",pf)
    tb.Size=UDim2.new(1,-20,0,32); tb.Position=UDim2.new(0,10,0,40)
    tb.PlaceholderText="САНТА_123"; tb.Text=""; tb.ClearTextOnFocus=false
    tb.BackgroundColor3=C.CARD; tb.BorderSizePixel=0; tb.TextColor3=C.TXT
    tb.Font=Enum.Font.Gotham; tb.TextSize=16
    mkCorner(tb,8); mkStroke(tb)

    il=Instance.new("TextLabel",pf)
    il.Size=UDim2.new(1,0,0,24); il.Position=UDim2.new(0,0,1,-26)
    il.BackgroundTransparency=1; il.Text=""; il.TextColor3=C.RED
    il.TextSize=12; il.Font=Enum.Font.Gotham

    tb.FocusLost:Connect(function(ep)
        if not ep then return end
        if tb.Text:lower()=="санта_123" then
            keyOK=true; _G.__softKeyOK=true; blur.Enabled=false
            if ps then ps:Destroy(); ps=nil end
            openM()
        else
            il.Text="Неверный ключ!"; task.wait(1.2)
            if il then il.Text="" end; if tb then tb.Text="" end
        end
    end)
end

fBtn.MouseButton1Click:Connect(function()
    if not keyOK then showPass() else openM() end
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(function() applySearch() end)

-- Респавн
LP.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart",5); task.wait(0.2)
    if st.noclip then setNoclip(true) end
    if st.fly then st.flyVel,st.flyForce,st.flyGyro=nil,nil,nil; setFly(true) end
end)

-- Хоткей
UIS.InputBegan:Connect(function(i,gp)
    if gp or not keyOK then return end
    if i.KeyCode==Enum.KeyCode.RightControl then
        if isOpen then closeM() else openM() end
    end
end)

-- ============================================================
--  СТАРТ
-- ============================================================
fixClouds(false)

activeTab=pPlayer
selectTab(pPlayer)

if keyOK then
    blur.Enabled=false
    if ps then ps:Destroy(); ps=nil end
    openM()
else
    showPass()
end

print("[ADMIN_SOFT1 v26] Часть 3 OK")
-- ============================================================
--  ПАТЧ v25 | ESP-вкладка + Трассеры + Скелет + Бокс + Предикция
-- ============================================================

st.aimVisible=false
st.aimPredict=false
st.aimPredictStrength=1
st.tracers=false
st.skeleton=false
st.box2d=false
st.espColor=Color3.fromRGB(240,244,255)
st.skelColor=Color3.fromRGB(255,195,55)
st.tracerColor=Color3.fromRGB(255,60,60)
st.lineThick=2

local pEsp=addTab("esp","👁","8. ESP")
tabScroll.CanvasSize=UDim2.new(0,0,0,#tabs*34+10)

addToggle("soft","Аим только по видимым","Raycast: не наводится через стены",st.aimVisible,function(v) st.aimVisible=v end)
addToggle("soft","Предикция цели","Ведёт прицел с опережением",st.aimPredict,function(v) st.aimPredict=v end)
addInput("soft","Сила предикции",1,function(v) st.aimPredictStrength=math.clamp(v,0.1,3); return st.aimPredictStrength end)

addToggle("esp","Трассеры","Линия от тебя до игрока",st.tracers,function(v) st.tracers=v end)
addToggle("esp","Скелет ESP","Кости игроков",st.skeleton,function(v) st.skeleton=v end)
addToggle("esp","Бокс ESP 2D","Прямоугольник вокруг игрока",st.box2d,function(v) st.box2d=v end)

local ESP_COLORS={
    {name="БЕЛЫЙ",col=Color3.fromRGB(240,244,255)},
    {name="КРАСНЫЙ",col=Color3.fromRGB(255,60,60)},
    {name="ЗЕЛЁНЫЙ",col=Color3.fromRGB(90,220,110)},
    {name="ГОЛУБОЙ",col=Color3.fromRGB(80,200,255)},
    {name="ЖЁЛТЫЙ",col=Color3.fromRGB(255,215,60)},
    {name="ФИОЛЕТОВЫЙ",col=Color3.fromRGB(180,90,255)},
}
local espColorIdx=1
local skelColorIdx=1
local tracerColorIdx=2
local thickIdx=2
local THICKS={1,2,4}

addAction("esp","Цвет ESP","Переключить цвет","БЕЛЫЙ",function()
    espColorIdx=espColorIdx%#ESP_COLORS+1
    st.espColor=ESP_COLORS[espColorIdx].col
    for _,c in ipairs(allCards) do
        if c.title=="Цвет ESP" then
            local b=c.card:FindFirstChildOfClass("TextButton")
            if b then b.Text=ESP_COLORS[espColorIdx].name end
        end
    end
end)

addAction("esp","Цвет скелета","Переключить цвет","КРАСНЫЙ",function()
    skelColorIdx=skelColorIdx%#ESP_COLORS+1
    st.skelColor=ESP_COLORS[skelColorIdx].col
    for _,c in ipairs(allCards) do
        if c.title=="Цвет скелета" then
            local b=c.card:FindFirstChildOfClass("TextButton")
            if b then b.Text=ESP_COLORS[skelColorIdx].name end
        end
    end
end)

addAction("esp","Цвет трассера","Переключить цвет","ЗЕЛЁНЫЙ",function()
    tracerColorIdx=tracerColorIdx%#ESP_COLORS+1
    st.tracerColor=ESP_COLORS[tracerColorIdx].col
    for _,c in ipairs(allCards) do
        if c.title=="Цвет трассера" then
            local b=c.card:FindFirstChildOfClass("TextButton")
            if b then b.Text=ESP_COLORS[tracerColorIdx].name end
        end
    end
end)

addAction("esp","Толщина линий","МЕЛКИЙ / СРЕДНИЙ / БОЛЬШОЙ","СРЕДНИЙ",function()
    thickIdx=thickIdx%#THICKS+1
    st.lineThick=THICKS[thickIdx]
    local names={[1]="МЕЛКИЙ",[2]="СРЕДНИЙ",[3]="БОЛЬШОЙ"}
    for _,c in ipairs(allCards) do
        if c.title=="Толщина линий" then
            local b=c.card:FindFirstChildOfClass("TextButton")
            if b then b.Text=names[thickIdx] end
        end
    end
end)

local espGui=Instance.new("ScreenGui",uiParent)
espGui.Name="EspOverlayGui"; espGui.ResetOnSpawn=false
espGui.IgnoreGuiInset=true; espGui.DisplayOrder=57
espGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling

local function createLine()
    local f=Instance.new("Frame",espGui)
    f.AnchorPoint=Vector2.new(0,0.5); f.BorderSizePixel=0
    f.BackgroundColor3=st.tracerColor; f.Visible=false
    return f
end
local function createSkLine()
    local f=Instance.new("Frame",espGui)
    f.AnchorPoint=Vector2.new(0,0.5); f.BorderSizePixel=0
    f.BackgroundColor3=st.skelColor; f.Visible=false
    return f
end
local function createBox()
    local f=Instance.new("Frame",espGui)
    f.AnchorPoint=Vector2.new(0,0); f.BackgroundTransparency=1; f.BorderSizePixel=0
    local s=Instance.new("UIStroke",f); s.Color=st.espColor; s.Thickness=st.lineThick
    return f,s
end

local tracerPool={}
local boxPool={}
local skelPool={}
local function getTracer(i)
    if not tracerPool[i] then tracerPool[i]=createLine() end
    return tracerPool[i]
end
local function getBox(i)
    if not boxPool[i] then
        local f,s=createBox()
        boxPool[i]={f=f,s=s}
    end
    return boxPool[i]
end
local function getSk(i)
    if not skelPool[i] then skelPool[i]=createSkLine() end
    return skelPool[i]
end

local fakePart=Instance.new("Part")
fakePart.Name="SOFT_PREDICT"
fakePart.Anchored=true; fakePart.CanCollide=false; fakePart.Transparency=1
fakePart.Size=Vector3.new(0.1,0.1,0.1)
fakePart.Parent=WS

local _origGetTarget=getTarget
getTarget=function(maxD, needVisible)
    if st.aimVisible and not needVisible then needVisible=true end
    local t=_origGetTarget(maxD, needVisible)
    if not t then return nil end
    if st.aimPredict then
        local char=t.Parent
        local hrp=char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head"))
        local cam=WS.CurrentCamera
        if hrp and cam and hrp:IsA("BasePart") then
            local dist=(hrp.Position-cam.CFrame.Position).Magnitude
            local predict=hrp.Velocity*(dist/1500)*(st.aimPredictStrength or 1)
            fakePart.Position=hrp.Position+predict
            return fakePart
        end
    end
    return t
end

RS.RenderStepped:Connect(function()
    local cam=WS.CurrentCamera
    if not cam then return end
    if not (st.tracers or st.skeleton or st.box2d) then
        for _,c in ipairs(espGui:GetChildren()) do
            if c:IsA("Frame") then c.Visible=false end
        end
        return
    end
    local vpSize=cam.ViewportSize

    local tIdx=0
    if st.tracers then
        local cx,cy=vpSize.X*0.5, vpSize.Y-70
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and p.Character then
                local hrp=p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local pos,onScreen=cam:WorldToViewportPoint(hrp.Position)
                    if onScreen then
                        tIdx=tIdx+1
                        local f=getTracer(tIdx)
                        local dx=pos.X-cx; local dy=pos.Y-cy
                        local len=math.sqrt(dx*dx+dy*dy)
                        local ang=math.deg(math.atan2(dy,dx))
                        f.Position=UDim2.new(0,cx,0,cy)
                        f.Size=UDim2.new(0,len,0,st.lineThick)
                        f.Rotation=ang
                        f.BackgroundColor3=st.tracerColor
                        f.Visible=true
                    end
                end
            end
        end
    end
    for i=tIdx+1,#tracerPool do tracerPool[i].Visible=false end

    local bIdx=0
    local skIdx=0
    if st.box2d or st.skeleton then
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and p.Character then
                local hrp=p.Character:FindFirstChild("HumanoidRootPart")
                local head=p.Character:FindFirstChild("Head")
                if hrp and head then
                    local top,o1=cam:WorldToViewportPoint(head.Position+Vector3.new(0,0.5,0))
                    local bot,o2=cam:WorldToViewportPoint(hrp.Position-Vector3.new(0,2.5,0))
                    if o1 and o2 then
                        local height=math.abs(bot.Y-top.Y)
                        local width=height*0.55
                        local cx=(top.X+bot.X)/2
                        if st.box2d then
                            bIdx=bIdx+1
                            local bx=getBox(bIdx)
                            bx.f.Position=UDim2.new(0,cx-width/2,0,top.Y)
                            bx.f.Size=UDim2.new(0,width,0,height)
                            bx.s.Color=st.espColor
                            bx.s.Thickness=st.lineThick
                            bx.f.Visible=true
                        end
                        if st.skeleton then
                            local torso=p.Character:FindFirstChild("UpperTorso") or p.Character:FindFirstChild("Torso")
                            local lArm=p.Character:FindFirstChild("Left Arm") or p.Character:FindFirstChild("LeftUpperArm")
                            local rArm=p.Character:FindFirstChild("Right Arm") or p.Character:FindFirstChild("RightUpperArm")
                            local lLeg=p.Character:FindFirstChild("Left Leg") or p.Character:FindFirstChild("LeftUpperLeg")
                            local rLeg=p.Character:FindFirstChild("Right Leg") or p.Character:FindFirstChild("RightUpperLeg")
                            local function seg(a,b)
                                if not a or not b then return end
                                local pa,oa=cam:WorldToViewportPoint(a.Position)
                                local pb,ob=cam:WorldToViewportPoint(b.Position)
                                if oa and ob then
                                    local dx=pb.X-pa.X; local dy=pb.Y-pa.Y
                                    local len=math.sqrt(dx*dx+dy*dy)
                                    local ang=math.deg(math.atan2(dy,dx))
                                    skIdx=skIdx+1
                                    local f=getSk(skIdx)
                                    f.Position=UDim2.new(0,pa.X,0,pa.Y)
                                    f.Size=UDim2.new(0,len,0,st.lineThick)
                                    f.Rotation=ang
                                    f.BackgroundColor3=st.skelColor
                                    f.Visible=true
                                end
                            end
                            if torso then
                                if head then seg(head,torso) end
                                if lArm then seg(torso,lArm) end
                                if rArm then seg(torso,rArm) end
                                if lLeg then seg(torso,lLeg) end
                                if rLeg then seg(torso,rLeg) end
                            end
                        end
                    end
                end
            end
        end
    end
    for i=bIdx+1,#boxPool do boxPool[i].f.Visible=false end
    for i=skIdx+1,#skelPool do skelPool[i].Visible=false end
end)

print("[ADMIN_SOFT1 v25] Патч ESP применён")
-- ============================================================
-- ADMIN_SOFT1 v26 | Часть 4/4 (Визуал/Атмосфера + удаление дыма)
-- ============================================================

-- 1) Удаляем "Дым сзади"
for i=#allCards,1,-1 do
    local c=allCards[i]
    if c and c.title=="Дым сзади" then
        if c.card then pcall(function() c.card:Destroy() end) end
        table.remove(allCards,i)
    end
end
st.smoke=false
pcall(function() setSmoke(false) end)
pcall(function() applySearch() end)

-- 2) Состояния
st.fxSnow=true
st.fxRain=false
st.fxFootFire=false
st.fxFootIce=false
st.fxFootGlow=false
st.fxSparks=false
st.fxBubbles=false
st.fxRainbowParticles=false
st.fxAuraGold=false
st.fxAuraRainbow=false
st.fxAuraFire=false
st.fxTrailFire=false
st.fxTrailIce=false
st.fxTrailRainbow=false
st.fxTrailColor=false
st.trailColor=Color3.fromRGB(255,80,200)

local FX={}
local function getHRP()
    local c=LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function rmFx(key)
    local o=FX[key]
    if o then
        for _,x in ipairs(o) do
            if x and x.Parent then pcall(function() x:Destroy() end) end
        end
    end
    FX[key]=nil
end
local function addFx(key, obj)
    if not FX[key] then FX[key]={} end
    table.insert(FX[key], obj)
end

-- 3) Снег / Дождь
local snowGui=uiParent:FindFirstChild("SnowGui") or PG:FindFirstChild("SnowGui")
if snowGui then snowGui.Enabled=true end

local rainGui=uiParent:FindFirstChild("RainGui")
if not rainGui then
    rainGui=Instance.new("ScreenGui", uiParent)
    rainGui.Name="RainGui"; rainGui.ResetOnSpawn=false
    rainGui.IgnoreGuiInset=true; rainGui.DisplayOrder=0; rainGui.Enabled=false
end
if #rainGui:GetChildren()==0 then
    for i=1,120 do
        local f=Instance.new("Frame", rainGui)
        f.Size=UDim2.new(0,1,0,math.random(8,16))
        f.BackgroundColor3=Color3.fromRGB(160,200,255)
        f.BackgroundTransparency=math.random(30,60)/100
        f.BorderSizePixel=0
        f.Position=UDim2.new(math.random(),0,-0.05,0)
    end
end
local rainDrops={}
for _,f in ipairs(rainGui:GetChildren()) do
    if f:IsA("Frame") then
        table.insert(rainDrops,{f=f, vy=math.random(180,280)/100, dx=math.random(-5,5)/100})
    end
end
RS.RenderStepped:Connect(function(dt)
    if not rainGui.Enabled then return end
    for _,d in ipairs(rainDrops) do
        local p=d.f.Position
        local y=p.Y.Scale+d.vy*dt
        local x=p.X.Scale+d.dx*dt
        if y>1.05 then y=-0.05; x=math.random() end
        if x>1.05 then x=0 elseif x<-0.05 then x=1 end
        d.f.Position=UDim2.new(x,0,y,0)
    end
end)

-- 4) Следы под ногами
local function setFootFire(v)
    st.fxFootFire=v; rmFx("footFire"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,-2.6,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://243660358"; e.Rate=60
    e.Lifetime=NumberRange.new(0.4,0.9); e.Speed=NumberRange.new(1,3)
    e.SpreadAngle=Vector2.new(180,180)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.5), NumberSequenceKeypoint.new(1,0)})
    e.Color=ColorSequence.new(Color3.fromRGB(255,180,60), Color3.fromRGB(255,60,10))
    e.LightEmission=1
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2), NumberSequenceKeypoint.new(1,1)})
    e.RotSpeed=NumberRange.new(-120,120)
    addFx("footFire",att); addFx("footFire",e)
end

local function setFootIce(v)
    st.fxFootIce=v; rmFx("footIce"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,-2.6,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://243660358"; e.Rate=50
    e.Lifetime=NumberRange.new(0.5,1.0); e.Speed=NumberRange.new(0.5,2)
    e.SpreadAngle=Vector2.new(180,180)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.3), NumberSequenceKeypoint.new(1,0)})
    e.Color=ColorSequence.new(Color3.fromRGB(180,240,255), Color3.fromRGB(120,200,255))
    e.LightEmission=0.6
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.25), NumberSequenceKeypoint.new(1,1)})
    addFx("footIce",att); addFx("footIce",e)
end

local function setFootGlow(v)
    st.fxFootGlow=v; rmFx("footGlow"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,-2.6,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://241876428"; e.Rate=80
    e.Lifetime=NumberRange.new(0.3,0.6); e.Speed=0
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.2), NumberSequenceKeypoint.new(1,0)})
    e.Color=ColorSequence.new(Color3.fromRGB(255,255,255))
    e.LightEmission=1
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2), NumberSequenceKeypoint.new(1,1)})
    addFx("footGlow",att); addFx("footGlow",e)
end

-- 5) Частицы вокруг
local function setSparks(v)
    st.fxSparks=v; rmFx("sparks"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,0,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://241876428"; e.Rate=40
    e.Lifetime=NumberRange.new(0.4,0.8); e.Speed=NumberRange.new(4,10)
    e.SpreadAngle=Vector2.new(180,180)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.8), NumberSequenceKeypoint.new(1,0)})
    e.Color=ColorSequence.new(Color3.fromRGB(255,230,80), Color3.fromRGB(255,120,30))
    e.LightEmission=1
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.1), NumberSequenceKeypoint.new(1,1)})
    addFx("sparks",att); addFx("sparks",e)
end

local function setBubbles(v)
    st.fxBubbles=v; rmFx("bubbles"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,-2,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://241876428"; e.Rate=15
    e.Lifetime=NumberRange.new(1.2,2.5); e.Speed=NumberRange.new(2,4)
    e.SpreadAngle=Vector2.new(30,30); e.Acceleration=Vector3.new(0,3,0)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4), NumberSequenceKeypoint.new(1,1.2)})
    e.Color=ColorSequence.new(Color3.fromRGB(180,230,255))
    e.LightEmission=0.3
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2), NumberSequenceKeypoint.new(1,0.8)})
    addFx("bubbles",att); addFx("bubbles",e)
end

local RAINBOW_COLS={Color3.fromRGB(255,80,80),Color3.fromRGB(255,200,60),Color3.fromRGB(120,255,120),Color3.fromRGB(90,180,255),Color3.fromRGB(180,120,255)}
local function rainbowSeq()
    local ks={}
    for i,c in ipairs(RAINBOW_COLS) do
        table.insert(ks, ColorSequenceKeypoint.new((i-1)/#RAINBOW_COLS, c))
    end
    table.insert(ks, ColorSequenceKeypoint.new(1, RAINBOW_COLS[1]))
    return ColorSequence.new(ks)
end

local function setRainbowParticles(v)
    st.fxRainbowParticles=v; rmFx("rainbowParts"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,0,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://241876428"; e.Rate=25
    e.Lifetime=NumberRange.new(0.8,1.4); e.Speed=NumberRange.new(1,3)
    e.SpreadAngle=Vector2.new(180,180)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(1,0)})
    e.Color=rainbowSeq(); e.LightEmission=1
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2), NumberSequenceKeypoint.new(1,1)})
    addFx("rainbowParts",att); addFx("rainbowParts",e)
end

-- 6) Ауры
local function setAuraGold(v)
    st.fxAuraGold=v; rmFx("auraGold"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,1,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://241876428"; e.Rate=40
    e.Lifetime=NumberRange.new(0.7,1.2); e.Speed=NumberRange.new(1,3)
    e.SpreadAngle=Vector2.new(180,180)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.2), NumberSequenceKeypoint.new(1,0)})
    e.Color=ColorSequence.new(Color3.fromRGB(255,215,80), Color3.fromRGB(255,170,30))
    e.LightEmission=1
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.15), NumberSequenceKeypoint.new(1,1)})
    addFx("auraGold",att); addFx("auraGold",e)
end

local function setAuraRainbow(v)
    st.fxAuraRainbow=v; rmFx("auraRainbow"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,1,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://241876428"; e.Rate=40
    e.Lifetime=NumberRange.new(0.8,1.4); e.Speed=NumberRange.new(1,3)
    e.SpreadAngle=Vector2.new(180,180)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.3), NumberSequenceKeypoint.new(1,0)})
    e.Color=rainbowSeq(); e.LightEmission=1
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.15), NumberSequenceKeypoint.new(1,1)})
    addFx("auraRainbow",att); addFx("auraRainbow",e)
end

local function setAuraFire(v)
    st.fxAuraFire=v; rmFx("auraFire"); if not v then return end
    local hrp=getHRP(); if not hrp then return end
    local att=Instance.new("Attachment",hrp); att.Position=Vector3.new(0,1,0)
    local e=Instance.new("ParticleEmitter",att)
    e.Texture="rbxassetid://243660358"; e.Rate=50
    e.Lifetime=NumberRange.new(0.5,1.0); e.Speed=NumberRange.new(2,4)
    e.SpreadAngle=Vector2.new(180,180); e.Acceleration=Vector3.new(0,4,0)
    e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.5), NumberSequenceKeypoint.new(1,0)})
    e.Color=ColorSequence.new(Color3.fromRGB(255,200,60), Color3.fromRGB(255,60,10))
    e.LightEmission=1
    e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2), NumberSequenceKeypoint.new(1,1)})
    addFx("auraFire",att); addFx("auraFire",e)
end

-- 7) Трейлы
local function mkTrail(colSeq)
    local hrp=getHRP(); if not hrp then return nil end
    local a0=Instance.new("Attachment",hrp); a0.Position=Vector3.new(0,1.5,0)
    local a1=Instance.new("Attachment",hrp); a1.Position=Vector3.new(0,-1.5,0)
    local t=Instance.new("Trail",hrp)
    t.Attachment0=a0; t.Attachment1=a1
    t.Color=colSeq; t.Lifetime=0.4; t.LightEmission=1
    t.WidthScale=NumberSequence.new(1)
    t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.1), NumberSequenceKeypoint.new(1,1)})
    return t, a0, a1
end

local function setTrailFire(v)
    st.fxTrailFire=v; rmFx("trailFire"); if not v then return end
    local t,a0,a1=mkTrail(ColorSequence.new(Color3.fromRGB(255,180,60), Color3.fromRGB(255,60,10)))
    if t then addFx("trailFire",t); addFx("trailFire",a0); addFx("trailFire",a1) end
end
local function setTrailIce(v)
    st.fxTrailIce=v; rmFx("trailIce"); if not v then return end
    local t,a0,a1=mkTrail(ColorSequence.new(Color3.fromRGB(180,240,255), Color3.fromRGB(120,200,255)))
    if t then addFx("trailIce",t); addFx("trailIce",a0); addFx("trailIce",a1) end
end
local function setTrailRainbow(v)
    st.fxTrailRainbow=v; rmFx("trailRainbow"); if not v then return end
    local t,a0,a1=mkTrail(rainbowSeq())
    if t then addFx("trailRainbow",t); addFx("trailRainbow",a0); addFx("trailRainbow",a1) end
end
local function setTrailColor(v)
    st.fxTrailColor=v; rmFx("trailColor"); if not v then return end
    local col=st.trailColor or Color3.fromRGB(255,80,200)
    local t,a0,a1=mkTrail(ColorSequence.new(col, col))
    if t then addFx("trailColor",t); addFx("trailColor",a0); addFx("trailColor",a1) end
end

-- 8) Новая вкладка
local pVisual=addTab("visual","✨","9. ВИЗУАЛ / АТМОСФЕРА")
tabScroll.CanvasSize=UDim2.new(0,0,0,#tabs*34+10)

addToggle("visual","Снег","Падает снег на экране",st.fxSnow,function(v)
    st.fxSnow=v; if snowGui then snowGui.Enabled=v end
end)
addToggle("visual","Дождь","Падают капли дождя",st.fxRain,function(v)
    st.fxRain=v; rainGui.Enabled=v
end)

addToggle("visual","Огненный след","",st.fxFootFire,function(v) setFootFire(v) end)
addToggle("visual","Ледяной след","",st.fxFootIce,function(v) setFootIce(v) end)
addToggle("visual","Светящийся след","",st.fxFootGlow,function(v) setFootGlow(v) end)

addToggle("visual","Искры вокруг","",st.fxSparks,function(v) setSparks(v) end)
addToggle("visual","Пузыри вокруг","",st.fxBubbles,function(v) setBubbles(v) end)
addToggle("visual","Радужные частицы","",st.fxRainbowParticles,function(v) setRainbowParticles(v) end)

addToggle("visual","Золотая аура","",st.fxAuraGold,function(v) setAuraGold(v) end)
addToggle("visual","Радужная аура","",st.fxAuraRainbow,function(v) setAuraRainbow(v) end)
addToggle("visual","Огненная аура","",st.fxAuraFire,function(v) setAuraFire(v) end)

addToggle("visual","Огненный трейл","",st.fxTrailFire,function(v) setTrailFire(v) end)
addToggle("visual","Ледяной трейл","",st.fxTrailIce,function(v) setTrailIce(v) end)
addToggle("visual","Радужный трейл","",st.fxTrailRainbow,function(v) setTrailRainbow(v) end)
addToggle("visual","Цветной трейл","",st.fxTrailColor,function(v) setTrailColor(v) end)

-- Цвет трейла
local TRAIL_COLORS={
    {name="РОЗОВЫЙ",col=Color3.fromRGB(255,80,200)},
    {name="БЕЛЫЙ",col=Color3.fromRGB(255,255,255)},
    {name="КРАСНЫЙ",col=Color3.fromRGB(255,60,60)},
    {name="ЗЕЛЁНЫЙ",col=Color3.fromRGB(90,220,110)},
    {name="ГОЛУБОЙ",col=Color3.fromRGB(80,200,255)},
    {name="ЖЁЛТЫЙ",col=Color3.fromRGB(255,215,60)},
    {name="ФИОЛЕТОВЫЙ",col=Color3.fromRGB(180,90,255)},
}
local trailColorIdx=1

addAction("visual","Цвет трейла","Переключить цвет","РОЗОВЫЙ",function()
    trailColorIdx=trailColorIdx%#TRAIL_COLORS+1
    st.trailColor=TRAIL_COLORS[trailColorIdx].col
    for _,c in ipairs(allCards) do
        if c.title=="Цвет трейла" then
            local b=c.card:FindFirstChildOfClass("TextButton")
            if b then b.Text=TRAIL_COLORS[trailColorIdx].name end
        end
    end
    if st.fxTrailColor then setTrailColor(true) end
end)

-- 9) Респавн: пересоздать эффекты
LP.CharacterAdded:Connect(function(char)
    char:WaitForChild("HumanoidRootPart",5)
    task.wait(0.3)
    if st.fxFootFire then setFootFire(true) end
    if st.fxFootIce then setFootIce(true) end
    if st.fxFootGlow then setFootGlow(true) end
    if st.fxSparks then setSparks(true) end
    if st.fxBubbles then setBubbles(true) end
    if st.fxRainbowParticles then setRainbowParticles(true) end
    if st.fxAuraGold then setAuraGold(true) end
    if st.fxAuraRainbow then setAuraRainbow(true) end
    if st.fxAuraFire then setAuraFire(true) end
    if st.fxTrailFire then setTrailFire(true) end
    if st.fxTrailIce then setTrailIce(true) end
    if st.fxTrailRainbow then setTrailRainbow(true) end
    if st.fxTrailColor then setTrailColor(true) end
end)

print("[ADMIN_SOFT1 v26] Визуал/Атмосфера + Дым удалён")
-- ============================================================
--  ПАТЧ v27 | Team Check + Ignore Dead/Knocked + Silent Aim + Шанс
-- ============================================================

st.aimTeamCheck=true
st.aimIgnoreDead=true
st.silentAim=false
st.silentFov=140
st.silentChance=100

-- ===== ФИЛЬТР ЦЕЛЕЙ (союзники / мёртвые / нокнутые) =====
local function isTargetValidChar(char)
    if not char or char==LP.Character then return false end
    local p=Players:GetPlayerFromCharacter(char)
    if p then
        if st.aimTeamCheck and isAllyPlayer(p) then return false end
    end
    if st.aimIgnoreDead then
        local h=char:FindFirstChildOfClass("Humanoid")
        if h then
            if h.Health<=0 then return false end
            local s=h:GetState()
            if s==Enum.HumanoidStateType.Dead then return false end
            if h.Sit or h.PlatformStand then return false end
        end
        local attrs={"Knocked","Downed","KO","Dead","IsKnocked","IsDead"}
        for _,a in ipairs(attrs) do
            if char:GetAttribute(a)==true or (p and p:GetAttribute(a)==true) then return false end
        end
    end
    return true
end

-- Оборачиваем getTarget (после v25), чтобы применить фильтр
local _prevGetTarget=getTarget
getTarget=function(maxD, needVisible)
    local t=_prevGetTarget(maxD, needVisible)
    if t and t.Parent and isTargetValidChar(t.Parent) then
        return t
    end
    -- если старая цель отфильтрована, ищем вручную с фильтром
    local cam=WS.CurrentCamera; if not cam then return nil end
    local org=cam.CFrame.Position; local lk=cam.CFrame.LookVector
    local best,bd=nil,-1
    local function check(hd)
        if not hd or not hd:IsA("BasePart") then return end
        if not isTargetValidChar(hd.Parent) then return end
        local d=(hd.Position-org).Magnitude
        if d<=maxD and d>0.5 then
            local dot=(hd.Position-org).Unit:Dot(lk)
            if dot>bd and dot>0.80 then
                if needVisible then
                    local rp=RaycastParams.new()
                    rp.FilterType=Enum.RaycastFilterType.Exclude
                    rp.FilterDescendantsInstances={LP.Character,hd.Parent}
                    local hit=WS:Raycast(org,hd.Position-org,rp)
                    if not hit then best,bd=hd,dot end
                else
                    best,bd=hd,dot
                end
            end
        end
    end
    if st.aimFilter=="all" or st.aimFilter=="players" then
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and p.Character then check(pickPart(p.Character)) end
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

-- ===== КРУЖОК SILENT AIM (возле перекрестия) =====
local silentGui=Instance.new("ScreenGui",uiParent)
silentGui.Name="SilentFovGui"; silentGui.ResetOnSpawn=false
silentGui.IgnoreGuiInset=true; silentGui.DisplayOrder=56
local silentFrame=Instance.new("Frame",silentGui)
silentFrame.AnchorPoint=Vector2.new(0.5,0.5)
silentFrame.Position=UDim2.new(0.5,0,0.5,0)
silentFrame.BackgroundTransparency=1; silentFrame.BorderSizePixel=0
silentFrame.Visible=false
mkCorner(silentFrame,999)
local silentStroke=Instance.new("UIStroke",silentFrame)
silentStroke.Color=Color3.fromRGB(255,80,80); silentStroke.Thickness=1.5; silentStroke.Transparency=0.3

local function updSilentCircle()
    silentFrame.Visible=st.silentAim
    if st.silentAim then
        silentFrame.Size=UDim2.new(0, st.silentFov*2, 0, st.silentFov*2)
    end
end

-- ===== ПОИСК ЦЕЛИ ДЛЯ SILENT AIM =====
local function getSilentTarget()
    if not st.silentAim then return nil end
    if math.random(1,100) > math.clamp(st.silentChance or 100, 10, 100) then return nil end
    local cam=WS.CurrentCamera; if not cam then return nil end
    local vp=cam.ViewportSize
    local cx,cy=vp.X/2, vp.Y/2
    local best,bd=nil, st.silentFov or 140
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character and isTargetValidChar(p.Character) then
            local part=pickPart(p.Character)
            if part and part:IsA("BasePart") then
                local pos,onScreen=cam:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dx=pos.X-cx; local dy=pos.Y-cy
                    local dist=math.sqrt(dx*dx+dy*dy)
                    if dist<=bd then best,bd=part,dist end
                end
            end
        end
    end
    return best
end

-- ===== ХУКИ ДЛЯ SILENT AIM =====
-- 1) Mouse.Hit / Mouse.Target
pcall(function()
    local mouse=LP:GetMouse()
    local oldIndex
    oldIndex=hookmetamethod(game,"__index",function(self,key)
        if st.silentAim and (self==mouse) and (key=="Hit" or key=="Target") then
            local t=getSilentTarget()
            if t then
                if key=="Hit" then return CFrame.new(t.Position) end
                if key=="Target" then return t end
            end
        end
        return oldIndex(self,key)
    end)
end)

-- 2) workspace:Raycast
if hookfunction and getrawmetatable then
    pcall(function()
        local mt=getrawmetatable(WS)
        local oldRaycast=mt.__index
        if oldRaycast then
            hookfunction(oldRaycast,function(self,name)
                local val=oldRaycast(self,name)
                if name=="Raycast" and type(val)=="function" then
                    return newcclosure(function(origin,direction,params)
                        if st.silentAim then
                            local t=getSilentTarget()
                            if t and origin and direction then
                                local newDir=(t.Position-origin)
                                if newDir.Magnitude>0.1 then
                                    return val(self,origin,newDir,params)
                                end
                            end
                        end
                        return val(self,origin,direction,params)
                    end)
                end
                return val
            end)
        end
    end)
end

-- 3) Старые FindPartOnRay / FindPartOnRayWithIgnoreList
pcall(function()
    local old1=WS.FindPartOnRay
    if old1 then
        WS.FindPartOnRay=function(self,ray,ignore)
            if st.silentAim and ray then
                local t=getSilentTarget()
                if t and ray.Origin then
                    local dir=(t.Position-ray.Origin)
                    if dir.Magnitude>0.1 then
                        local r=Ray.new(ray.Origin,dir.Unit*math.max(dir.Magnitude,200))
                        return old1(self,r,ignore)
                    end
                end
            end
            return old1(self,ray,ignore)
        end
    end
    local old2=WS.FindPartOnRayWithIgnoreList
    if old2 then
        WS.FindPartOnRayWithIgnoreList=function(self,ray,list)
            if st.silentAim and ray then
                local t=getSilentTarget()
                if t and ray.Origin then
                    local dir=(t.Position-ray.Origin)
                    if dir.Magnitude>0.1 then
                        local r=Ray.new(ray.Origin,dir.Unit*math.max(dir.Magnitude,200))
                        return old2(self,r,list)
                    end
                end
            end
            return old2(self,ray,list)
        end
    end
end)

RS.RenderStepped:Connect(updSilentCircle)

-- ===== UI ВО ВКЛАДКЕ СОФТ =====
addToggle("soft","Игнор союзников (Team Check)","Аим не берёт союзников по команде",st.aimTeamCheck,function(v) st.aimTeamCheck=v end)
addToggle("soft","Игнор мёртвых/нокнутых","Пропускать мёртвых, лежачих, нокнутых",st.aimIgnoreDead,function(v) st.aimIgnoreDead=v end)
addToggle("soft","Сайлент-аим (кружок у прицела)","Пули летят в цель в круге без поворота камеры",st.silentAim,function(v) st.silentAim=v; updSilentCircle() end)
addInput("soft","Радиус сайлент-аима (px)",140,function(v) st.silentFov=math.clamp(math.floor(v),40,400); updSilentCircle(); return st.silentFov end)
addInput("soft","Шанс попадания сайлент-аима (10-100%)",100,function(v) st.silentChance=math.clamp(math.floor(v),10,100); return st.silentChance end)

print("[ADMIN_SOFT1 v27] Team Check + Ignore Dead + Silent Aim")
