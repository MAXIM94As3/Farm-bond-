-- ADMIN_SOFT1 v21 | Ключ: САНТА_123 | ☯ | RightCtrl
local Plr=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RS=game:GetService("RunService")
local Lig=game:GetService("Lighting")
local WS=game:GetService("Workspace")
local TS=game:GetService("TeleportService")
local H=game:GetService("HttpService")
local Tw=game:GetService("TweenService")
local LP=Plr.LocalPlayer
local PG=LP:WaitForChild("PlayerGui")
local up=PG
pcall(function() if gethui then up=gethui() elseif syn and syn.protect_gui then up=game:GetService("CoreGui") end end)

for _,n in ipairs{"PasswordScreen","SoftMenu","SnowGui","CrosshairGui"} do
  local a=PG:FindFirstChild(n);if a then a:Destroy() end
  if up~=PG then local b=up:FindFirstChild(n);if b then b:Destroy() end end
end
local oldB=Lig:FindFirstChildOfClass("BlurEffect");if oldB then oldB:Destroy() end
local blur=Instance.new("BlurEffect",Lig);blur.Size=18;blur.Enabled=false

local C={BG=Color3.fromRGB(24,28,38),SIDE=Color3.fromRGB(18,22,31),CARD=Color3.fromRGB(33,38,52),CARD2=Color3.fromRGB(42,48,64),STROKE=Color3.fromRGB(52,60,80),TXT=Color3.fromRGB(240,244,255),SUB=Color3.fromRGB(145,155,175),ACC=Color3.fromRGB(70,130,240),OFF=Color3.fromRGB(65,72,90),RED=Color3.fromRGB(220,60,70),GOLD=Color3.fromRGB(255,195,55),GOLDT=Color3.fromRGB(255,232,145)}

local origL={Br=Lig.Brightness,Am=Lig.Ambient,OAm=Lig.OutdoorAmbient,FE=Lig.FogEnd,FS=Lig.FogStart,CT=Lig.ClockTime}
local origE,origA={},{}
for _,d in ipairs(Lig:GetDescendants()) do
  if d~=blur then
    if d:IsA("BlurEffect") or d:IsA("ColorCorrectionEffect") or d:IsA("SunRaysEffect") or d:IsA("DepthOfFieldEffect") then origE[d]=d.Enabled
    elseif d:IsA("Atmosphere") then origA[d]={D=d.Density,O=d.Offset,G=d.Glare,H=d.Haze,Co=d.Color,De=d.Decay} end
  end
end

local function low(s) return string.lower(tostring(s)) end
local function hasAny(s,t) local l=low(s);for _,k in ipairs(t) do if l:find(k,1,true) then return true end end return false end
local function cr(p,r) Instance.new("UICorner",p).CornerRadius=UDim.new(0,r or 6) end
local function stk(p,c,t,tr) local s=Instance.new("UIStroke",p);s.Color=c or C.STROKE;s.Thickness=t or 1;s.Transparency=tr or 0;return s end
local function tw(o,t,p,st,dr) Tw:Create(o,TweenInfo.new(t,st or Enum.EasingStyle.Quad,dr or Enum.EasingDirection.Out),p):Play() end
local function drag(fr,h)
  local t=h or fr;local dn,di,ds,sp
  t.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dn=true;ds=i.Position;sp=fr.Position end end)
  t.InputChanged:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then di=i end end)
  UIS.InputChanged:Connect(function(i) if i==di and dn then local d=i.Position-ds;fr.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end)
end

-- СНЕГ
local snow=Instance.new("ScreenGui",up);snow.Name="SnowGui";snow.ResetOnSpawn=false;snow.IgnoreGuiInset=true;snow.DisplayOrder=0
for i=1,70 do local f=Instance.new("Frame",snow);local s=math.random(2,4);f.Size=UDim2.new(0,s,0,s);f.BackgroundColor3=C.TXT;f.BorderSizePixel=0;f.BackgroundTransparency=math.random(20,50)/100;f.Position=UDim2.new(math.random(),0,math.random(),0);cr(f,4) end

local keyOK=_G.__softKeyOK==true
local mGui,mFrame,fBtn,ps,tb,il,infoB,fpsOn=false,isOpen=false
local tabs={}
local activeTab=nil
local allCards={}
local contentScroll,contentHeader,gearPanel,activePill,searchBox
local controls=nil

local st={god=false,noclip=false,fly=false,invis=false,fire=false,fps=false,money=false,wall=false,kill=false,esp=false,cross=false,aim=false,trig=false,ammo=false,hammer=false,noRec=false,rapid=false,hit=false,dAim=false,dTrig=false,dG=false,dS=false,dB=false,dE=false,full=false,noW=false,fc=false,unlock=false,afk=false,auto=false,speed=16,jump=50,flySpd=65,fov=70,clickMs=100,filter="all",flyV=nil,flyF=nil,flyG=nil,nc=nil,fireE=nil,espO={},dO={},inv={},hamCd=0,wS={},upH=false,dnH=false,killCd=0,fcO={},camCF=nil}

local function isPC(o) local p=o;while p and p~=WS do if p==LP or p==LP.Character then return true end;local ok,r=pcall(function() return Plr:GetPlayerFromCharacter(p) end);if ok and r then return true end;p=p.Parent end;return false end

-- mGui СНАЧАЛА
mGui=Instance.new("ScreenGui",up);mGui.Name="SoftMenu";mGui.ResetOnSpawn=false;mGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;mGui.DisplayOrder=50;mGui.Enabled=false

-- КНОПКИ ПОЛЁТА
local flyU=Instance.new("TextButton",mGui);flyU.Size=UDim2.new(0,38,0,38);flyU.Position=UDim2.new(1,-86,1,-104);flyU.BackgroundColor3=C.CARD;flyU.BorderSizePixel=0;flyU.Text="⬆";flyU.TextSize=18;flyU.TextColor3=C.TXT;flyU.Visible=false;cr(flyU,19);stk(flyU)
local flyD=Instance.new("TextButton",mGui);flyD.Size=UDim2.new(0,38,0,38);flyD.Position=UDim2.new(1,-86,1,-60);flyD.BackgroundColor3=C.CARD;flyD.BorderSizePixel=0;flyD.Text="⬇";flyD.TextSize=18;flyD.TextColor3=C.TXT;flyD.Visible=false;cr(flyD,19);stk(flyD)
flyU.MouseButton1Down:Connect(function() st.upH=true end);flyU.MouseButton1Up:Connect(function() st.upH=false end);flyU.MouseLeave:Connect(function() st.upH=false end)
flyD.MouseButton1Down:Connect(function() st.dnH=true end);flyD.MouseButton1Up:Connect(function() st.dnH=false end);flyD.MouseLeave:Connect(function() st.dnH=false end)

local function setNoclip(s) st.noclip=s;if s then if st.nc then return end;st.nc=RS.Stepped:Connect(function() if not st.noclip then return end;local c=LP.Character;if not c then return end;for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end) else if st.nc then st.nc:Disconnect();st.nc=nil end;local c=LP.Character;if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end end end
local function setInvis(s) st.invis=s;local c=LP.Character;if not c then return end;if s then st.inv={};for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") or p:IsA("Decal") then st.inv[p]=p.Transparency;p.Transparency=1 end end else for p,tr in pairs(st.inv) do if p and p.Parent then p.Transparency=tr end end;st.inv={} end end
local function setFire(s) st.fire=s;local c=LP.Character;if not c then return end;local rp=c:FindFirstChild("HumanoidRootPart");if not rp then return end;if s then if st.fireE then st.fireE:Destroy() end;local a=Instance.new("Attachment",rp);a.Position=Vector3.new(0,0,2.5);local f=Instance.new("ParticleEmitter",a);f.Texture="rbxassetid://243660358";f.Rate=45;f.Lifetime=NumberRange.new(0.4,0.8);f.Speed=NumberRange.new(2,5);f.Color=ColorSequence.new(Color3.fromRGB(255,200,50),Color3.fromRGB(255,60,0));st.fireE=f else if st.fireE then st.fireE:Destroy();st.fireE=nil end end end
local function setFps(s) st.fps=s;if s then st.sP={};for _,d in ipairs(WS:GetDescendants()) do if d:IsA("ParticleEmitter") or d:IsA("Trail") then table.insert(st.sP,{o=d,e=d.Enabled});pcall(function() d.Enabled=false end) end end else for _,i in ipairs(st.sP or {}) do if i.o and i.o.Parent then pcall(function() i.o.Enabled=i.e end) end end;st.sP={} end end
local function setFly(s) local c=LP.Character;if not c then return end;local rp=c:FindFirstChild("HumanoidRootPart");local h=c:FindFirstChildOfClass("Humanoid");if not rp or not h then return end;st.fly=s;flyU.Visible=s;flyD.Visible=s;if s then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end;st.flyF=Instance.new("BodyForce",rp);st.flyF.Force=Vector3.new(0,rp.AssemblyMass*WS.Gravity,0);st.flyV=Instance.new("BodyVelocity",rp);st.flyV.MaxForce=Vector3.new(5e4,5e4,5e4);st.flyG=Instance.new("BodyGyro",rp);st.flyG.P=3e3;st.flyG.MaxTorque=Vector3.new(0,5e4,0);h.WalkSpeed=0 else if st.flyF then st.flyF:Destroy();st.flyF=nil end;if st.flyV then st.flyV:Destroy();st.flyV=nil end;if st.flyG then st.flyG:Destroy();st.flyG=nil end;h.WalkSpeed=st.speed;for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end end

local function giveHammer() pcall(function() local bp=LP:FindFirstChildOfClass("Backpack");if not bp then return end;local old=bp:FindFirstChild("Бан Хаммер");if old then old:Destroy() end;local t=Instance.new("Tool",bp);t.Name="Бан Хаммер";t.RequiresHandle=true;t.CanBeDropped=false;local p=Instance.new("Part",t);p.Size=Vector3.new(1,4,1);p.Color=Color3.fromRGB(35,80,190);p.Material=Enum.Material.Metal;t.Activated:Connect(function() if st.hammer then local c=LP.Character;local hr=c and c:FindFirstChild("HumanoidRootPart");if hr then for _,pl in ipairs(Plr:GetPlayers()) do if pl~=LP and pl.Character then local th=pl.Character:FindFirstChild("HumanoidRootPart");if th and (th.Position-hr.Position).Magnitude<=15 then local h=pl.Character:FindFirstChildOfClass("Humanoid");if h then pcall(function() h.Health=0 end) end end end end end end end) end) end
local function updESP() for _,o in ipairs(st.espO) do if o and o.Destroy then o:Destroy() end end;st.espO={};if not st.esp or not mGui then return end;for _,p in ipairs(Plr:GetPlayers()) do if p~=LP and p.Character then local hl=Instance.new("Highlight",mGui);hl.Adornee=p.Character;hl.FillTransparency=1;hl.OutlineTransparency=0;hl.OutlineColor=C.TXT;table.insert(st.espO,hl) end end end
local chGui
local function setCross(s) st.cross=s;if s then if chGui then chGui:Destroy() end;chGui=Instance.new("ScreenGui",up);chGui.Name="CrosshairGui";chGui.ResetOnSpawn=false;chGui.IgnoreGuiInset=true;chGui.DisplayOrder=60;for _,d in ipairs{{2,10,0.5,-1,0.5,-16},{2,10,0.5,-1,0.5,6},{10,2,0.5,-16,0.5,-1},{10,2,0.5,6,0.5,-1}} do local f=Instance.new("Frame",chGui);f.Size=UDim2.new(0,d[1],0,d[2]);f.Position=UDim2.new(d[3],d[4],d[5],d[6]);f.BackgroundColor3=C.TXT;f.BorderSizePixel=0 end elseif chGui then chGui:Destroy();chGui=nil end end

local DE={"оборот","werewolf","зомби","zombie","медлен","slow","быстр","fast","вампир","vampire","enemy","враг","монстр","monster","сущност","undead","walker","horde"}
local DF={"friendly","trader","торгов","ally","союз","kid","child","ребен","horse","лошад","train","поезд","camp","лагер"}
local function isDed(m) if not m or m==LP.Character then return false end;if Plr:GetPlayerFromCharacter(m) or isPC(m) then return false end;if hasAny(m.Name,DF) then return false end;local h=m:FindFirstChildOfClass("Humanoid");local hd=m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Torso");if not hd or not hd:IsA("BasePart") then return false end;if h and h.Health<=0 then return false end;return hasAny(m.Name,DE) or h~=nil end
local function getTarget(md) local cam=WS.CurrentCamera;if not cam then return nil end;local o=cam.CFrame.Position;local lk=cam.CFrame.LookVector;local b,bd=nil,-1;local function chk(hd) if not hd or not hd:IsA("BasePart") then return end;local d=(hd.Position-o).Magnitude;if d<=md and d>0.5 then local dot=(hd.Position-o).Unit:Dot(lk);if dot>bd and dot>0.8 then b,bd=hd,dot end end end;if st.filter=="all" or st.filter=="players" then for _,p in ipairs(Plr:GetPlayers()) do if p~=LP and p.Character and not (LP.Team and p.Team and p.Team==LP.Team) then chk(p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")) end end end;if st.filter=="all" or st.filter=="entities" then for _,d in ipairs(WS:GetDescendants()) do if d:IsA("Model") and isDed(d) then chk(d:FindFirstChild("Head") or d:FindFirstChild("HumanoidRootPart")) end end end;return b end
local function getDTarget(md,dm) local cam=WS.CurrentCamera;if not cam then return nil end;local o=cam.CFrame.Position;local lk=cam.CFrame.LookVector;local b,bs=nil,-1;for _,d in ipairs(WS:GetDescendants()) do if d:IsA("Model") and isDed(d) then local pt=d:FindFirstChild("Head") or d:FindFirstChild("HumanoidRootPart");if pt and pt:IsA("BasePart") then local df=pt.Position-o;local di=df.Magnitude;if di<=md and di>0.5 then local dot=df.Unit:Dot(lk);if dot>=(dm or 0.75) and dot>bs then bs=dot;b=d end end end end end;return b end
local function updDed() for _,o in ipairs(st.dO) do if o and o.Parent then o:Destroy() end end;st.dO={};if not mGui or not(st.dG or st.dS or st.dB or st.dE) then return end;local seen={};for _,d in ipairs(WS:GetDescendants()) do if (d:IsA("Model") or d:IsA("BasePart")) and not isPC(d) then local root=d:IsA("Model") and d or(d.Parent or d);if not seen[root] then local m=false;if st.dE and d:IsA("Model") and isDed(d) then m=true elseif st.dG and hasAny(d.Name,{"gold","золот"}) then m=true elseif st.dS and hasAny(d.Name,{"silver","серебр"}) then m=true elseif st.dB and hasAny(d.Name,{"bond","облигац"}) then m=true end;if m then local hl=Instance.new("Highlight",mGui);hl.Adornee=d:IsA("Model") and d or d;hl.FillTransparency=1;hl.OutlineColor=C.RED;hl.OutlineTransparency=0;table.insert(st.dO,hl);seen[root]=true end end end end end

local function isAlly(p) return p==LP or (LP.Team and p.Team and p.Team==LP.Team) end
local hbS={}
local function clrHit() for p,d in pairs(hbS) do if p and p.Parent then pcall(function() p.Size=d.s;p.CanCollide=d.c;p.Transparency=d.t end) end end;hbS={} end
local function appHit() local function ex(m) if not m or m==LP.Character then return end;for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and (p.Name=="Head" or p.Name=="HumanoidRootPart" or p.Name=="UpperTorso" or p.Name=="Torso") then if not hbS[p] then hbS[p]={s=p.Size,c=p.CanCollide,t=p.Transparency};pcall(function() p.Size=Vector3.new(12,12,12);p.CanCollide=false;p.Transparency=0.55 end) end end end end;for _,p in ipairs(Plr:GetPlayers()) do if p~=LP and p.Character then ex(p.Character) end end;for _,d in ipairs(WS:GetDescendants()) do if d:IsA("Model") and d~=LP.Character and d:FindFirstChildOfClass("Humanoid") and not Plr:GetPlayerFromCharacter(d) then ex(d) end end end
local function isGr(p) local n=low(p.Name);return n:find("ground") or n:find("floor") or n:find("baseplate") or n:find("земл") or n:find("пол") end
local function appWall() for _,d in ipairs(WS:GetDescendants()) do if d:IsA("BasePart") and d~=LP.Character and not isGr(d) then if not st.wS[d] then st.wS[d]={c=d.CanCollide,l=d.LocalTransparencyModifier} end;pcall(function() d.CanCollide=false;if d.Size.X>2 or d.Size.Y>2 then d.LocalTransparencyModifier=math.max(d.LocalTransparencyModifier,0.55) end end) end end end
local function clrWall() for p,d in pairs(st.wS) do if p and p.Parent then pcall(function() p.CanCollide=d.c;p.LocalTransparencyModifier=d.l end) end end;st.wS={} end
local function env() local off=st.full or st.noW;for e,o in pairs(origE) do if e and e.Parent then pcall(function() e.Enabled=(not off) and o or false end) end end;for a,d in pairs(origA) do if a and a.Parent then pcall(function() if off then a.Density=0;a.Offset=0;a.Glare=0;a.Haze=0 else a.Density=d.D;a.Offset=d.O;a.Glare=d.G;a.Haze=d.H;a.Color=d.Co;a.Decay=d.De end end) end end;pcall(function() Lig.FogEnd=off and 100000 or origL.FE;Lig.FogStart=off and 0 or origL.FS;Lig.Brightness=st.full and 2 or origL.Br;Lig.Ambient=st.full and Color3.fromRGB(200,200,200) or origL.Am;Lig.OutdoorAmbient=st.full and Color3.fromRGB(200,200,200) or origL.OAm;Lig.ClockTime=st.full and 14 or origL.CT end) end

local oMZ,oNZ
local function setUnlock(s) st.unlock=s;if s then if not oMZ then oMZ=LP.CameraMaxZoomDistance;oNZ=LP.CameraMinZoomDistance end;pcall(function() LP.CameraMaxZoomDistance=1000;LP.CameraMinZoomDistance=0.5 end) else pcall(function() LP.CameraMaxZoomDistance=oMZ or 128;LP.CameraMinZoomDistance=oNZ or 0.5 end) end end
local function setFov(v) st.fov=math.clamp(math.floor(v),70,120);local cam=WS.CurrentCamera;if cam then cam.FieldOfView=st.fov end end
local function doRe() pcall(function() TS:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end) end
local function doHop() pcall(function() local d=H:JSONDecode(H:GetAsync(string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",game.PlaceId)));if d and d.data then for _,s in ipairs(d.data) do if s.id~=game.JobId and s.playing<s.maxPlayers then TS:TeleportToPlaceInstance(game.PlaceId,s.id,LP);return end end end end) end
local function doCopy() local t=game.JobId.."\nhttps://www.roblox.com/games/"..game.PlaceId;pcall(function() if setclipboard then setclipboard(t) end end);print("[JobId] "..t) end

-- ЦИКЛЫ
task.spawn(function() for _=1,15 do local ok,r=pcall(function() local ps=LP:FindFirstChild("PlayerScripts");if not ps then return nil end;local pm=ps:FindFirstChild("PlayerModule");if not pm then return nil end;return require(pm):GetControls() end);if ok and r then controls=r;break end;task.wait(0.5) end end)
task.spawn(function() while true do task.wait(1);if st.esp then updESP() end end end)
task.spawn(function() while true do task.wait(0.4);if st.hit then appHit() end end end)
task.spawn(function() while true do task.wait(0.5);if st.wall then appWall() end end end)
task.spawn(function() while true do task.wait(1);if st.dG or st.dS or st.dB or st.dE then updDed() end end end)
task.spawn(function() while true do task.wait(0.12);if st.noRec or st.rapid then local c=LP.Character;local cs={};if c then table.insert(cs,c) end;local bp=LP:FindFirstChildOfClass("Backpack");if bp then table.insert(cs,bp) end;for _,co in ipairs(cs) do for _,d in ipairs(co:GetDescendants()) do if d:IsA("NumberValue") or d:IsA("IntValue") then local n=low(d.Name);if st.noRec and (n:find("recoil") or n:find("spread") or n:find("отдач")) then pcall(function() d.Value=0 end) end;if st.rapid and (n:find("firerate") or n:find("cooldown") or n:find("delay")) then pcall(function() d.Value=0.01 end) end end end end end;if st.rapid then local c=LP.Character;local tl=c and c:FindFirstChildOfClass("Tool");if tl then pcall(function() if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or UIS.TouchEnabled then tl:Activate() end end) end end end end)
task.spawn(function() while true do task.wait(0.2);if st.ammo then local c=LP.Character;local cs={};if c then table.insert(cs,c) end;local bp=LP:FindFirstChildOfClass("Backpack");if bp then table.insert(cs,bp) end;for _,co in ipairs(cs) do for _,d in ipairs(co:GetDescendants()) do if d:IsA("IntValue") or d:IsA("NumberValue") then local n=low(d.Name);if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("bullet") then pcall(function() d.Value=9999 end) end end end end end end end)
task.spawn(function() while true do task.wait(1);if st.money then local nm={"cash","coins","coin","money","diamond","gem","gold","bond","рубл","деньг"};for _,r in ipairs{LP,LP:FindFirstChild("leaderstats"),LP:FindFirstChild("Stats"),LP:FindFirstChild("Values"),LP.Character,PG,WS} do if r then for _,d in ipairs(r:GetDescendants()) do if d:IsA("IntValue") or d:IsA("NumberValue") then for _,k in ipairs(nm) do if low(d.Name):find(k,1,true) then pcall(function() d.Value=d.Value+500 end);break end end end end end end end end)
task.spawn(function() while true do task.wait(0.15);if st.kill then local mp=Vector3.zero;if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then mp=LP.Character.HumanoidRootPart.Position end;local b,bd=nil,1e9;for _,p in ipairs(Plr:GetPlayers()) do if p~=LP and not isAlly(p) and p.Character then local v=true;if LP.Team and p.Team then if p.Team==LP.Team then v=false end elseif LP.Team and not p.Team then v=false end;if v then local h=p.Character:FindFirstChildOfClass("Humanoid");local hr=p.Character:FindFirstChild("HumanoidRootPart");if h and hr and h.Health>0 then local d=(hr.Position-mp).Magnitude;if d<bd then bd=d;b={h=h,hr=hr} end end end end end;if b and LP.Character then local my=LP.Character:FindFirstChild("HumanoidRootPart");if my then pcall(function() local tp=b.hr.Position+b.hr.CFrame.LookVector*-3+Vector3.new(0,2,0);LP.Character:PivotTo(CFrame.new(tp));my.CFrame=CFrame.new(tp);task.wait(0.05);b.h:TakeDamage(999999);b.h.Health=0 end);local tl=LP.Character:FindFirstChildOfClass("Tool");if tl then pcall(function() tl:Activate() end) end end end end end end)
task.spawn(function() local vu=game:GetService("VirtualUser");while true do task.wait(math.clamp(st.clickMs,40,300)/1000);if st.auto then pcall(function() vu:CaptureController();local cam=WS.CurrentCamera;vu:ClickButton1(cam and Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2) or Vector2.new(400,300)) end) end end end)
task.spawn(function() while true do task.wait(60);if st.afk then pcall(function() local vu=game:GetService("VirtualUser");vu:CaptureController();vu:ClickButton1(Vector2.new(math.random(50,500),math.random(50,500))) end) end end end)

RS.Heartbeat:Connect(function() if st.fly and st.flyV and st.flyG then local c=LP.Character;local rp=c and c:FindFirstChild("HumanoidRootPart");local cam=WS.CurrentCamera;if rp and cam then local mv=Vector3.new(0,0,0);if controls then local ok,v=pcall(function() return controls:GetMoveVector() end);if ok and v then mv=v end end;local wm=cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X,0,mv.Z));wm=wm.Magnitude>0.05 and wm.Unit*st.flySpd or Vector3.new(0,0,0);local vt=(st.upH or UIS:IsKeyDown(Enum.KeyCode.Space)) and 1 or((st.dnH or UIS:IsKeyDown(Enum.KeyCode.LeftControl)) and -1 or 0);st.flyV.Velocity=wm+Vector3.new(0,vt*45,0);local fl=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z);if fl.Magnitude<0.01 then fl=Vector3.new(0,0,-1) end;st.flyG.CFrame=CFrame.lookAt(rp.Position,rp.Position+fl.Unit) end end;local c=LP.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if h then if st.god then h.Health=h.MaxHealth;h.BreakJointsOnDeath=false end;if not st.fly then h.WalkSpeed=st.speed end;if h.UseJumpPower then h.JumpPower=st.jump end end;local cam=WS.CurrentCamera;if cam and cam.FieldOfView~=st.fov then cam.FieldOfView=st.fov end end)
RS.RenderStepped:Connect(function() if st.aim then local t=getTarget(500);if t then local cam=WS.CurrentCamera;cam.CFrame=CFrame.lookAt(cam.CFrame.Position,t.Position) end end;if st.dAim then local t=getDTarget(500,0.7);if t then local pt=t:FindFirstChild("Head") or t:FindFirstChild("HumanoidRootPart");if pt and pt:IsA("BasePart") and WS.CurrentCamera then WS.CurrentCamera.CFrame=CFrame.lookAt(WS.CurrentCamera.CFrame.Position,pt.Position) end end end end)
RS.Heartbeat:Connect(function() if st.trig then local t=getTarget(300);if t then local c=LP.Character;local tl=c and c:FindFirstChildOfClass("Tool");if tl then pcall(function() tl:Activate() end) end end end;if st.dTrig then local t=getDTarget(500,0.9);if t then local c=LP.Character;local tl=c and c:FindFirstChildOfClass("Tool");if tl then pcall(function() tl:Activate() end) end end end end)

-- ИНТЕРФЕЙС
mFrame=Instance.new("Frame",mGui);mFrame.Size=UDim2.new(0,330,0,265);mFrame.Position=UDim2.new(0,10,0,45);mFrame.BackgroundColor3=C.BG;mFrame.BorderSizePixel=0;cr(mFrame,10);stk(mFrame)
local top=Instance.new("Frame",mFrame);top.Size=UDim2.new(1,0,0,30);top.BackgroundTransparency=1
local ttl=Instance.new("TextLabel",top);ttl.Size=UDim2.new(1,-60,1,0);ttl.Position=UDim2.new(0,10,0,0);ttl.BackgroundTransparency=1;ttl.Text="👑 SOFT MENU";ttl.Font=Enum.Font.GothamBold;ttl.TextSize=12;ttl.TextColor3=C.TXT;ttl.TextXAlignment=Enum.TextXAlignment.Left
local clB=Instance.new("TextButton",top);clB.Size=UDim2.new(0,22,0,22);clB.Position=UDim2.new(1,-26,0,4);clB.BackgroundTransparency=1;clB.Text="✕";clB.TextColor3=C.SUB;clB.TextSize=13;clB.AutoButtonColor=false
drag(mFrame,top)
fBtn=Instance.new("TextButton",mGui);fBtn.Size=UDim2.new(0,36,0,36);fBtn.Position=UDim2.new(0,10,0.5,-18);fBtn.BackgroundColor3=C.CARD;fBtn.BorderSizePixel=0;fBtn.Text="☯";fBtn.TextColor3=C.TXT;fBtn.TextSize=20;fBtn.Visible=false;cr(fBtn,8);drag(fBtn)
local function openM() mGui.Enabled=true;mFrame.Visible=true;fBtn.Visible=false;isOpen=true end
local function closeM() mFrame.Visible=false;fBtn.Visible=true;isOpen=false end
clB.MouseButton1Click:Connect(closeM)
local SW=96
local side=Instance.new("Frame",mFrame);side.Size=UDim2.new(0,SW,1,-30);side.Position=UDim2.new(0,0,0,30);side.BackgroundColor3=C.SIDE;side.BorderSizePixel=0
searchBox=Instance.new("TextBox",side);searchBox.Size=UDim2.new(1,-10,0,22);searchBox.Position=UDim2.new(0,5,0,5);searchBox.PlaceholderText="Search...";searchBox.Text="";searchBox.BackgroundColor3=C.CARD;searchBox.BorderSizePixel=0;searchBox.TextColor3=C.TXT;searchBox.TextSize=10;cr(searchBox,5)
local tabH=Instance.new("Frame",side);tabH.Size=UDim2.new(1,0,1,-62);tabH.Position=UDim2.new(0,0,0,32);tabH.BackgroundTransparency=1;tabH.ClipsDescendants=true
activePill=Instance.new("Frame",tabH);activePill.Size=UDim2.new(1,-6,0,28);activePill.Position=UDim2.new(0,3,0,3);activePill.BackgroundColor3=C.GOLD;activePill.BackgroundTransparency=0.72;activePill.BorderSizePixel=0;cr(activePill,6)
local thB=Instance.new("TextButton",side);thB.Size=UDim2.new(1,-6,0,24);thB.Position=UDim2.new(0,3,1,-27);thB.BackgroundColor3=C.CARD;thB.BorderSizePixel=0;thB.Text=" ⚙ Настройки";thB.TextColor3=C.TXT;thB.TextSize=9;thB.TextXAlignment=Enum.TextXAlignment.Left;cr(thB,5)
contentHeader=Instance.new("TextLabel",mFrame);contentHeader.Size=UDim2.new(1,-(SW+12),0,20);contentHeader.Position=UDim2.new(0,SW+8,0,32);contentHeader.BackgroundTransparency=1;contentHeader.Text="1. ИГРОК";contentHeader.Font=Enum.Font.GothamBold;contentHeader.TextSize=10;contentHeader.TextColor3=C.GOLDT;contentHeader.TextXAlignment=Enum.TextXAlignment.Left
contentScroll=Instance.new("ScrollingFrame",mFrame);contentScroll.Size=UDim2.new(1,-(SW+12),1,-58);contentScroll.Position=UDim2.new(0,SW+8,0,54);contentScroll.BackgroundTransparency=1;contentScroll.BorderSizePixel=0;contentScroll.ScrollBarThickness=2;contentScroll.CanvasSize=UDim2.new(0,0,0,0)
local function refresh() local id=activeTab and activeTab.id or "player";local q=searchBox and string.lower(searchBox.Text or "") or "";local y=0;for _,c in ipairs(allCards) do local sh=(c.tab==id) and(q=="" or string.find(low(c.title),q,1,true)~=nil);c.card.Visible=sh;if sh then c.card.Position=UDim2.new(0,0,0,y);y=y+36 end end;contentScroll.CanvasSize=UDim2.new(0,0,0,y+10) end
local function mkTog(p,init,cb) local tr=Instance.new("Frame",p);tr.Size=UDim2.new(0,26,0,14);tr.AnchorPoint=Vector2.new(1,0.5);tr.Position=UDim2.new(1,-6,0.5,0);tr.BackgroundColor3=init and C.ACC or C.OFF;tr.BorderSizePixel=0;cr(tr,7);local kn=Instance.new("Frame",tr);kn.Size=UDim2.new(0,10,0,10);kn.AnchorPoint=Vector2.new(0,0.5);kn.Position=UDim2.new(0,init and 15 or 2,0.5,0);kn.BackgroundColor3=C.TXT;kn.BorderSizePixel=0;cr(kn,5);local s=init;local b=Instance.new("TextButton",tr);b.Size=UDim2.new(1,0,1,0);b.BackgroundTransparency=1;b.Text="";b.MouseButton1Click:Connect(function() s=not s;tr.BackgroundColor3=s and C.ACC or C.OFF;kn.Position=UDim2.new(0,s and 15 or 2,0.5,0);cb(s) end) end
local function addC(tid,txt,dsc,init,cb,act,bt) local card=Instance.new("Frame",contentScroll);card.Size=UDim2.new(1,-6,0,32);card.BackgroundColor3=C.CARD;card.BorderSizePixel=0;cr(card,6);local tl=Instance.new("TextLabel",card);tl.Size=UDim2.new(1,-36,0,16);tl.Position=UDim2.new(0,7,0,3);tl.BackgroundTransparency=1;tl.Text=txt;tl.Font=Enum.Font.GothamBold;tl.TextSize=9;tl.TextColor3=C.TXT;tl.TextXAlignment=Enum.TextXAlignment.Left;if dsc then local dl=Instance.new("TextLabel",card);dl.Size=UDim2.new(1,-36,0,12);dl.Position=UDim2.new(0,7,0,17);dl.BackgroundTransparency=1;dl.Text=dsc;dl.TextSize=7;dl.TextColor3=C.SUB;dl.TextXAlignment=Enum.TextXAlignment.Left end;if act then local b=Instance.new("TextButton",card);b.Size=UDim2.new(0,52,0,18);b.Position=UDim2.new(1,-56,0.5,-9);b.BackgroundColor3=C.ACC;b.BorderSizePixel=0;b.Text=bt or "Go";b.TextSize=8;b.TextColor3=C.TXT;cr(b,5);b.MouseButton1Click:Connect(cb) else mkTog(card,init,cb) end;table.insert(allCards,{card=card,title=txt,tab=tid});card.Visible=false end
local function addT(id,em,lbl) local i=#tabs;local b=Instance.new("TextButton",tabH);b.Size=UDim2.new(1,-6,0,28);b.Position=UDim2.new(0,3,0,i*30+3);b.BackgroundTransparency=1;b.Text="";local lb=Instance.new("TextLabel",b);lb.Size=UDim2.new(1,-6,1,0);lb.Position=UDim2.new(0,6,0,0);lb.BackgroundTransparency=1;lb.Text=em.." "..lbl;lb.TextSize=9;lb.Font=Enum.Font.GothamBold;lb.TextColor3=C.SUB;lb.TextXAlignment=Enum.TextXAlignment.Left;local t={id=id,btn=b,lb=lb,em=em,lbl=lbl};table.insert(tabs,t);b.MouseButton1Click:Connect(function() activeTab=t;tw(activePill,0.15,{Position=UDim2.new(0,3,0,i*30+3)});for _,x in ipairs(tabs) do tw(x.lb,0.12,{TextColor3=(x==t) and C.GOLDT or C.SUB}) end;contentHeader.Text=em.." "..lbl;gearPanel.Visible=false;contentScroll.Visible=true;contentHeader.Visible=true;refresh() end);return t end

local p1=addT("player","👤","1. ИГРОК")
local p2=addT("soft","🎯","2. СОФТ")
local p3=addT("secret","😈","3. СЕКРЕТ")
local p4=addT("ded","🚂","4. DED RAILS")
local p5=addT("world","🌍","5. МИР / УТИЛ.")

-- КАРТОЧКИ
addC("player","Бессмертие","Health=MaxHealth",false,function(v) st.god=v end)
addC("player","Ноуклип","Проход сквозь объекты",false,function(v) setNoclip(v) end)
addC("player","Полёт","Джойстик + ⬆/⬇",false,function(v) setFly(v) end)
addC("player","Невидимость","Прозрачность частей",false,function(v) setInvis(v) end)
addC("player","Огонь сзади","Частицы пламени",false,function(v) setFire(v) end)
addC("player","Буст ФПС","Отключить частицы",false,function(v) setFps(v) end)
addC("player","Бан Хаммер","Зона 15 studs",false,function(v) st.hammer=v;if v then giveHammer() end end)
addC("player","+500 валюты/сек","Cash/Coins/Diamonds",false,function(v) st.money=v end)
addC("soft","Аим бот","500 studs",false,function(v) st.aim=v end)
addC("soft","Триггер бот","300 studs",false,function(v) st.trig=v end)
addC("soft","Фильтр аимбота","ВСЕ/ИГРОКИ/СУЩНОСТИ",false,function() st.filter=st.filter=="all" and "players" or(st.filter=="players" and "entities" or "all");for _,c in ipairs(allCards) do if c.title=="Фильтр аимбота" then local b=c.card:FindFirstChildOfClass("TextButton");if b then b.Text=st.filter=="all" and "ВСЕ" or(st.filter=="players" and "ИГРОКИ" or "СУЩНОСТИ") end end end end,true,"ВСЕ")
addC("soft","ESP игроков","Белая обводка",false,function(v) st.esp=v;updESP() end)
addC("soft","Беск. патроны","9999",false,function(v) st.ammo=v end)
addC("soft","Стрельба сквозь стены","CanCollide=false",false,function(v) st.wall=v;if not v then clrWall() end end)
addC("soft","Без отдачи","Recoil=0",false,function(v) st.noRec=v end)
addC("soft","Скорострельность","FireRate=0.01",false,function(v) st.rapid=v end)
addC("soft","Хитбокс 12x12x12","Увеличенная зона",false,function(v) st.hit=v;if not v then clrHit() end end)
addC("soft","ФАРМ KILL","ТП к врагу + убить",false,function(v) st.kill=v end)
addC("secret","ТП по прицелу","Рейкаст",false,function() local cam=WS.CurrentCamera;local c=LP.Character;if not cam or not c then return end;local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2);local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={c};local h=WS:Raycast(ray.Origin,ray.Direction*2000,rp);if h then pcall(function() c:PivotTo(CFrame.new(h.Position+Vector3.new(0,3,0))) end) end end,true,"ТП")
addC("secret","Всех ко мне","Стягивает врагов",false,function() local c=LP.Character;local hr=c and c:FindFirstChild("HumanoidRootPart");if not hr then return end;for _,p in ipairs(Plr:GetPlayers()) do if not isAlly(p) and p.Character then pcall(function() p.Character:PivotTo(hr.CFrame*CFrame.new(math.random(-4,4),0,math.random(-4,4))) end) end end end,true,"ТП")
addC("secret","Убить всех врагов","Health=0",false,function() for _,p in ipairs(Plr:GetPlayers()) do if not isAlly(p) and p.Character then local h=p.Character:FindFirstChildOfClass("Humanoid");if h then pcall(function() h.Health=0 end) end end end end,true,"Убить")
addC("secret","Замедлить до 5","WalkSpeed=5",false,function() for _,p in ipairs(Plr:GetPlayers()) do if not isAlly(p) and p.Character then local h=p.Character:FindFirstChildOfClass("Humanoid");if h then pcall(function() h.WalkSpeed=5 end) end end end end,true,"Замед.")
addC("secret","Выйти с сервера","Kick",false,function() pcall(function() LP:Kick("Выход") end) end,true,"Выйти")
addC("ded","Аим сущности","500 studs",false,function(v) st.dAim=v end)
addC("ded","Триггер сущности","500 studs",false,function(v) st.dTrig=v end)
addC("ded","Ноуклип DED","Синхрон",false,function(v) setNoclip(v) end)
addC("ded","ТП к поезду","Train/Поезд",false,function() for _,d in ipairs(WS:GetDescendants()) do if (d:IsA("Model") or d:IsA("BasePart")) and hasAny(d.Name,{"train","locomotive","поезд","вагон","rail"}) then local ok,cf=pcall(function() return d:IsA("Model") and d:GetPivot() or d.CFrame end);if ok and cf then local c=LP.Character;if c then pcall(function() c:PivotTo(CFrame.new(cf.Position+Vector3.new(0,4,0))) end) end;break end end end end,true,"ТП")
addC("ded","ESP Золото","Красным",false,function(v) st.dG=v;updDed() end)
addC("ded","ESP Серебро","Красным",false,function(v) st.dS=v;updDed() end)
addC("ded","ESP Облигации","Красным",false,function(v) st.dB=v;updDed() end)
addC("ded","ESP Сущности","Красным",false,function(v) st.dE=v;updDed() end)
addC("world","Фуллбрайт","Яркий свет",false,function(v) st.full=v;env() end)
addC("world","Убрать туман","FogEnd=100000",false,function(v) st.noW=v;env() end)
addC("world","Свободная камера","Откреплена",false,function(v) st.fc=v;local cam=WS.CurrentCamera;if cam then if v then st.fcO={t=cam.CameraType,s=cam.CameraSubject};st.camCF=cam.CFrame;cam.CameraType=Enum.CameraType.Scriptable else pcall(function() cam.CameraType=st.fcO.t or Enum.CameraType.Custom;cam.CameraSubject=st.fcO.s end) end end end)
addC("world","Вид от 3-го лица","Лимит 1000",false,function(v) setUnlock(v) end)
addC("world","FOV 70-120","Поле зрения",false,function() end,true,"70")
addC("world","Авто-кликер","Клик в центр",false,function(v) st.auto=v end)
addC("world","Клик мс 40-300","Задержка",false,function() end,true,"100")
addC("world","Перезаход","Rejoin",false,doRe,true,"Go")
addC("world","Смена сервера","Server Hop",false,doHop,true,"Go")
addC("world","Анти-АФК","Каждые 60 сек",false,function(v) st.afk=v end)
addC("world","Копировать JobId","В буфер",false,doCopy,true,"Copy")

gearPanel=Instance.new("Frame",mFrame);gearPanel.Size=UDim2.new(1,-(SW+12),1,-58);gearPanel.Position=UDim2.new(0,SW+8,0,54);gearPanel.BackgroundTransparency=1;gearPanel.Visible=false
local gT=Instance.new("TextLabel",gearPanel);gT.Size=UDim2.new(1,-60,0,20);gT.BackgroundTransparency=1;gT.Text="⚙ Настройки";gT.TextColor3=C.GOLDT;gT.TextSize=10;gT.Font=Enum.Font.GothamBold;gT.TextXAlignment=Enum.TextXAlignment.Left
local gB=Instance.new("TextButton",gearPanel);gB.Size=UDim2.new(0,52,0,20);gB.Position=UDim2.new(1,-52,0,0);gB.BackgroundColor3=C.CARD2;gB.BorderSizePixel=0;gB.Text="Назад";gB.TextColor3=C.TXT;gB.TextSize=9;cr(gB,5);gB.MouseButton1Click:Connect(function() gearPanel.Visible=false;contentScroll.Visible=true;contentHeader.Visible=true end)
local gF=Instance.new("TextButton",gearPanel);gF.Size=UDim2.new(1,0,0,26);gF.Position=UDim2.new(0,0,0,26);gF.BackgroundColor3=C.CARD;gF.BorderSizePixel=0;gF.Text="ФПС/Пинг: ВЫКЛ";gF.TextColor3=C.TXT;gF.TextSize=9;cr(gF,5);gF.MouseButton1Click:Connect(function() fpsOn=not fpsOn;gF.Text="ФПС/Пинг: "..(fpsOn and "ВКЛ" or "ВЫКЛ");if not infoB and fpsOn then infoB=Instance.new("Frame",mGui);infoB.Size=UDim2.new(0,130,0,22);infoB.Position=UDim2.new(1,-140,0,8);infoB.BackgroundColor3=C.CARD;infoB.BorderSizePixel=0;cr(infoB,5);infoB._l=Instance.new("TextLabel",infoB);infoB._l.Size=UDim2.new(1,0,1,0);infoB._l.BackgroundTransparency=1;infoB._l.Text="FPS --";infoB._l.TextColor3=C.TXT;infoB._l.TextSize=10 end;if infoB then infoB.Visible=fpsOn end end)
task.spawn(function() while true do task.wait(0.5);if fpsOn and infoB and infoB._l then local ok,pg=pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end);infoB._l.Text="FPS "..math.floor(1/RS.RenderStepped:Wait()).." | "..math.floor(ok and pg or 0).."ms" end end end)
local gA=Instance.new("TextButton",gearPanel);gA.Size=UDim2.new(1,0,0,26);gA.Position=UDim2.new(0,0,0,56);gA.BackgroundColor3=C.CARD;gA.BorderSizePixel=0;gA.Text="Антикик: ВЫКЛ";gA.TextColor3=C.TXT;gA.TextSize=9;cr(gA,5);local ak=false;gA.MouseButton1Click:Connect(function() ak=not ak;gA.Text="Антикик: "..(ak and "ВКЛ" or "ВЫКЛ");if ak then pcall(function() LP.Kick=function() end end) end end)
thB.MouseButton1Click:Connect(function() gearPanel.Visible=true;contentScroll.Visible=false;contentHeader.Visible=false end)

-- КЛЮЧ
local function showPass()
  if keyOK or (ps and ps.Parent) then return end
  blur.Enabled=true
  ps=Instance.new("ScreenGui",up);ps.Name="PasswordScreen";ps.ResetOnSpawn=false;ps.DisplayOrder=999
  local pf=Instance.new("Frame",ps);pf.AnchorPoint=Vector2.new(0.5,0.5);pf.Position=UDim2.new(0.5,0,0.5,0);pf.Size=UDim2.new(0,240,0,110);pf.BackgroundColor3=C.BG;pf.BorderSizePixel=0;cr(pf,10);stk(pf)
  local tl=Instance.new("TextLabel",pf);tl.Size=UDim2.new(1,0,0,30);tl.BackgroundTransparency=1;tl.Text="Введите ключ:";tl.Font=Enum.Font.GothamBold;tl.TextSize=16;tl.TextColor3=C.TXT
  tb=Instance.new("TextBox",pf);tb.Size=UDim2.new(1,-20,0,30);tb.Position=UDim2.new(0,10,0,36);tb.PlaceholderText="САНТА_123";tb.Text="";tb.BackgroundColor3=C.CARD;tb.BorderSizePixel=0;tb.TextColor3=C.TXT;tb.TextSize=14;cr(tb,6)
  il=Instance.new("TextLabel",pf);il.Size=UDim2.new(1,0,0,20);il.Position=UDim2.new(0,0,1,-22);il.BackgroundTransparency=1;il.Text="";il.TextColor3=C.RED;il.TextSize=11
  tb.FocusLost:Connect(function(ep) if not ep then return end;if tb.Text:lower()=="санта_123" then keyOK=true;_G.__softKeyOK=true;blur.Enabled=false;if ps then ps:Destroy();ps=nil end;openM() else il.Text="Неверный ключ!";task.wait(1);if il then il.Text="" end;tb.Text="" end end)
end
fBtn.MouseButton1Click:Connect(function() if not keyOK then showPass() else openM() end end)
searchBox:GetPropertyChangedSignal("Text"):Connect(function() refresh() end)
UIS.InputBegan:Connect(function(i,gp) if gp or not keyOK then return end;if i.KeyCode==Enum.KeyCode.RightControl then if isOpen then closeM() else openM() end end end)
LP.CharacterAdded:Connect(function() task.wait(0.3);if st.noclip then setNoclip(true) end;if st.fly then setFly(true) end;if st.fire then setFire(true) end;if st.hammer then giveHammer() end end)

activeTab=p1
refresh()
if keyOK then openM() else showPass() end
print("[ADMIN_SOFT1 v21] OK")
