-- ADMIN_SOFT1 v18 | Ключ: САНТА_123 | ☯ | RightCtrl
local P=game:GetService("Players");local U=game:GetService("UserInputService")
local R=game:GetService("RunService");local L=game:GetService("Lighting")
local S=game:GetService("Stats");local W=game:GetService("Workspace")
local T=game:GetService("TeleportService");local H=game:GetService("HttpService")
local Tw=game:GetService("TweenService")
local LP=P.LocalPlayer;local PG=LP:WaitForChild("PlayerGui");local up=PG
pcall(function() if gethui then up=gethui() elseif syn and syn.protect_gui then up=game:GetService("CoreGui") end end)
for _,n in ipairs{"PasswordScreen","SoftMenu","SnowGui","CrosshairGui"} do
  local o=PG:FindFirstChild(n);if o then o:Destroy() end
  if up~=PG then local o2=up:FindFirstChild(n);if o2 then o2:Destroy() end end
end
local ob=L:FindFirstChildOfClass("BlurEffect");if ob then ob:Destroy() end
local blur=Instance.new("BlurEffect",L);blur.Size=18;blur.Enabled=false

local C={BG=Color3.fromRGB(24,28,38),SIDE=Color3.fromRGB(18,22,31),CARD=Color3.fromRGB(33,38,52),CARD2=Color3.fromRGB(42,48,64),STROKE=Color3.fromRGB(52,60,80),TXT=Color3.fromRGB(240,244,255),SUB=Color3.fromRGB(145,155,175),ACC=Color3.fromRGB(70,130,240),OFF=Color3.fromRGB(65,72,90),RED=Color3.fromRGB(220,60,70),GOLD=Color3.fromRGB(255,195,55),GOLDT=Color3.fromRGB(255,232,145)}

local function low(n) return string.lower(tostring(n)) end
local function hasAny(n,t) local l=low(n) for _,k in ipairs(t) do if l:find(k,1,true) then return true end end return false end
local function cr(p,r) Instance.new("UICorner",p).CornerRadius=UDim.new(0,r or 6) end
local function stk(p,c,t,tr) local s=Instance.new("UIStroke",p);s.Color=c or C.STROKE;s.Thickness=t or 1;s.Transparency=tr or 0;return s end
local function tw(o,t,p) Tw:Create(o,TweenInfo.new(t,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),p):Play() end
local function drag(fr,h)
  local t=h or fr;local dn,di,ds,sp
  t.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dn=true;ds=i.Position;sp=fr.Position end end)
  t.InputChanged:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then di=i end end)
  U.InputChanged:Connect(function(i) if i==di and dn then local d=i.Position-ds;fr.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end)
end

-- SNOW
local snow=Instance.new("ScreenGui",up);snow.Name="SnowGui";snow.ResetOnSpawn=false;snow.IgnoreGuiInset=true;snow.DisplayOrder=0
for i=1,60 do local f=Instance.new("Frame",snow);local s=math.random(2,4);f.Size=UDim2.new(0,s,0,s);f.BackgroundColor3=C.TXT;f.BorderSizePixel=0;f.BackgroundTransparency=math.random(20,50)/100;f.Position=UDim2.new(math.random(),0,math.random(),0);cr(f,4) end

local keyOK=_G.__softKeyOK==true
local mGui,mFrame,fBtn,ps,tb,il,infoB,fpsOn=false,isOpen=false
local tabs={},activeTab=nil,allCards={},contentScroll,contentHeader,gearPanel,activePill,searchBox
local st={god=false,noclip=false,fly=false,invis=false,fire=false,fps=false,money=false,wall=false,kill=false,esp=false,cross=false,aim=false,trig=false,ammo=false,hammer=false,noRec=false,rapid=false,hit=false,dedAim=false,dedTrig=false,dGold=false,dSilver=false,dBond=false,dEnt=false,full=false,noW=false,freecam=false,unlock=false,afk=false,autoClick=false,speed=16,jump=50,flySpd=65,fov=70,clickMs=100,aimFilter="all",flyV=nil,flyF=nil,flyG=nil,nc=nil,fireE=nil,espO={},dEspO={},invS={},hamCd=0,wSave={},upH=false,dnH=false,killCd=0,fcO={},camCF=nil}
local controls=nil

-- PASSWORD
local function showPass()
  if keyOK or (ps and ps.Parent) then return end
  blur.Enabled=true
  ps=Instance.new("ScreenGui",up);ps.Name="PasswordScreen";ps.ResetOnSpawn=false;ps.DisplayOrder=999
  local pf=Instance.new("Frame",ps);pf.AnchorPoint=Vector2.new(0.5,0.5);pf.Position=UDim2.new(0.5,0,0.5,0)
  pf.Size=UDim2.new(0,240,0,110);pf.BackgroundColor3=C.BG;pf.BorderSizePixel=0;cr(pf,10);stk(pf)
  local tl=Instance.new("TextLabel",pf);tl.Size=UDim2.new(1,0,0,30);tl.BackgroundTransparency=1;tl.Text="Введите ключ:";tl.Font=Enum.Font.GothamBold;tl.TextSize=16;tl.TextColor3=C.TXT
  tb=Instance.new("TextBox",pf);tb.Size=UDim2.new(1,-20,0,30);tb.Position=UDim2.new(0,10,0,36);tb.PlaceholderText="САНТА_123";tb.Text="";tb.BackgroundColor3=C.CARD;tb.BorderSizePixel=0;tb.TextColor3=C.TXT;tb.TextSize=14;cr(tb,6)
  il=Instance.new("TextLabel",pf);il.Size=UDim2.new(1,0,0,20);il.Position=UDim2.new(0,0,1,-22);il.BackgroundTransparency=1;il.Text="";il.TextColor3=C.RED;il.TextSize=11
  tb.FocusLost:Connect(function(ep) if not ep then return end
    if tb.Text:lower()=="санта_123" then keyOK=true;_G.__softKeyOK=true;blur.Enabled=false;if ps then ps:Destroy();ps=nil end;openM()
    else il.Text="Неверный ключ!";task.wait(1);if il then il.Text="" end;tb.Text="" end end)
end

-- MENU
mGui=Instance.new("ScreenGui",up);mGui.Name="SoftMenu";mGui.ResetOnSpawn=false;mGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;mGui.DisplayOrder=50;mGui.Enabled=false
mFrame=Instance.new("Frame",mGui);mFrame.Size=UDim2.new(0,330,0,265);mFrame.Position=UDim2.new(0,10,0,45);mFrame.BackgroundColor3=C.BG;mFrame.BorderSizePixel=0;cr(mFrame,10);stk(mFrame)
local top=Instance.new("Frame",mFrame);top.Size=UDim2.new(1,0,0,30);top.BackgroundTransparency=1
local title=Instance.new("TextLabel",top);title.Size=UDim2.new(1,-90,1,0);title.Position=UDim2.new(0,10,0,0);title.BackgroundTransparency=1;title.Text="👑 SOFT MENU";title.Font=Enum.Font.GothamBold;title.TextSize=12;title.TextColor3=C.TXT;title.TextXAlignment=Enum.TextXAlignment.Left
local clBtn=Instance.new("TextButton",top);clBtn.Size=UDim2.new(0,22,0,22);clBtn.Position=UDim2.new(1,-26,0,4);clBtn.BackgroundTransparency=1;clBtn.Text="✕";clBtn.TextColor3=C.SUB;clBtn.TextSize=13;clBtn.AutoButtonColor=false
drag(mFrame,top)
fBtn=Instance.new("TextButton",mGui);fBtn.Size=UDim2.new(0,36,0,36);fBtn.Position=UDim2.new(0,10,0.5,-18);fBtn.BackgroundColor3=C.CARD;fBtn.BorderSizePixel=0;fBtn.Text="☯";fBtn.TextColor3=C.TXT;fBtn.TextSize=20;fBtn.Visible=false;cr(fBtn,8);drag(fBtn)
function openM() mGui.Enabled=true;mFrame.Visible=true;fBtn.Visible=false;isOpen=true end
function closeM() mFrame.Visible=false;fBtn.Visible=true;isOpen=false end
clBtn.MouseButton1Click:Connect(closeM)
fBtn.MouseButton1Click:Connect(function() if not keyOK then showPass() else openM() end end)

local SW=96
local side=Instance.new("Frame",mFrame);side.Size=UDim2.new(0,SW,1,-30);side.Position=UDim2.new(0,0,0,30);side.BackgroundColor3=C.SIDE;side.BorderSizePixel=0
searchBox=Instance.new("TextBox",side);searchBox.Size=UDim2.new(1,-10,0,22);searchBox.Position=UDim2.new(0,5,0,5);searchBox.PlaceholderText="Search...";searchBox.Text="";searchBox.BackgroundColor3=C.CARD;searchBox.BorderSizePixel=0;searchBox.TextColor3=C.TXT;searchBox.TextSize=10;cr(searchBox,5)
local tabHolder=Instance.new("Frame",side);tabHolder.Size=UDim2.new(1,0,1,-62);tabHolder.Position=UDim2.new(0,0,0,32);tabHolder.BackgroundTransparency=1;tabHolder.ClipsDescendants=true
activePill=Instance.new("Frame",tabHolder);activePill.Size=UDim2.new(1,-6,0,28);activePill.Position=UDim2.new(0,3,0,3);activePill.BackgroundColor3=C.GOLD;activePill.BackgroundTransparency=0.72;activePill.BorderSizePixel=0;cr(activePill,6)
local themeBtn=Instance.new("TextButton",side);themeBtn.Size=UDim2.new(1,-6,0,24);themeBtn.Position=UDim2.new(0,3,1,-27);themeBtn.BackgroundColor3=C.CARD;themeBtn.BorderSizePixel=0;themeBtn.Text=" ⚙ Настройки";themeBtn.TextColor3=C.TXT;themeBtn.TextSize=9;themeBtn.TextXAlignment=Enum.TextXAlignment.Left;cr(themeBtn,5)
contentHeader=Instance.new("TextLabel",mFrame);contentHeader.Size=UDim2.new(1,-(SW+12),0,20);contentHeader.Position=UDim2.new(0,SW+8,0,32);contentHeader.BackgroundTransparency=1;contentHeader.Text="1. ИГРОК";contentHeader.Font=Enum.Font.GothamBold;contentHeader.TextSize=10;contentHeader.TextColor3=C.GOLDT;contentHeader.TextXAlignment=Enum.TextXAlignment.Left
contentScroll=Instance.new("ScrollingFrame",mFrame);contentScroll.Size=UDim2.new(1,-(SW+12),1,-58);contentScroll.Position=UDim2.new(0,SW+8,0,54);contentScroll.BackgroundTransparency=1;contentScroll.BorderSizePixel=0;contentScroll.ScrollBarThickness=2;contentScroll.CanvasSize=UDim2.new(0,0,0,0)

local function refreshCanvas()
  local activeId=activeTab and activeTab.id or "player";local q=searchBox and string.lower(searchBox.Text or "") or "";local y=0
  for _,c in ipairs(allCards) do
    local show=(c.tab==activeId) and (q=="" or string.find(low(c.title),q,1,true)~=nil)
    c.card.Visible=show
    if show then c.card.Position=UDim2.new(0,0,0,y);y=y+36 end
  end
  contentScroll.CanvasSize=UDim2.new(0,0,0,y+10)
end

local function mkToggle(parent,init,cb)
  local tr=Instance.new("Frame",parent);tr.Size=UDim2.new(0,26,0,14);tr.AnchorPoint=Vector2.new(1,0.5);tr.Position=UDim2.new(1,-6,0.5,0);tr.BackgroundColor3=init and C.ACC or C.OFF;tr.BorderSizePixel=0;cr(tr,7)
  local kn=Instance.new("Frame",tr);kn.Size=UDim2.new(0,10,0,10);kn.AnchorPoint=Vector2.new(0,0.5);kn.Position=UDim2.new(0,init and 15 or 2,0.5,0);kn.BackgroundColor3=C.TXT;kn.BorderSizePixel=0;cr(kn,5)
  local state=init;local btn=Instance.new("TextButton",tr);btn.Size=UDim2.new(1,0,1,0);btn.BackgroundTransparency=1;btn.Text=""
  btn.MouseButton1Click:Connect(function() state=not state;tr.BackgroundColor3=state and C.ACC or C.OFF;kn.Position=UDim2.new(0,state and 15 or 2,0.5,0);cb(state) end)
end

local function addCard(tabId,titleTxt,descTxt,init,cb,isAction,btnTxt)
  local card=Instance.new("Frame",contentScroll);card.Size=UDim2.new(1,-6,0,32);card.BackgroundColor3=C.CARD;card.BorderSizePixel=0;cr(card,6)
  local tl=Instance.new("TextLabel",card);tl.Size=UDim2.new(1,-36,0,16);tl.Position=UDim2.new(0,7,0,3);tl.BackgroundTransparency=1;tl.Text=titleTxt;tl.Font=Enum.Font.GothamBold;tl.TextSize=9;tl.TextColor3=C.TXT;tl.TextXAlignment=Enum.TextXAlignment.Left
  if descTxt then local dl=Instance.new("TextLabel",card);dl.Size=UDim2.new(1,-36,0,12);dl.Position=UDim2.new(0,7,0,17);dl.BackgroundTransparency=1;dl.Text=descTxt;dl.TextSize=7;dl.TextColor3=C.SUB;dl.TextXAlignment=Enum.TextXAlignment.Left end
  if isAction then
    local b=Instance.new("TextButton",card);b.Size=UDim2.new(0,52,0,18);b.Position=UDim2.new(1,-56,0.5,-9);b.BackgroundColor3=C.ACC;b.BorderSizePixel=0;b.Text=btnTxt or "Go";b.TextSize=8;b.TextColor3=C.TXT;cr(b,5);b.MouseButton1Click:Connect(cb)
  else mkToggle(card,init,cb) end
  table.insert(allCards,{card=card,title=titleTxt,tab=tabId});card.Visible=false
end

local function addTab(id,emoji,label)
  local idx=#tabs
  local btn=Instance.new("TextButton",tabHolder);btn.Size=UDim2.new(1,-6,0,28);btn.Position=UDim2.new(0,3,0,idx*30+3);btn.BackgroundTransparency=1;btn.Text=""
  local lb=Instance.new("TextLabel",btn);lb.Size=UDim2.new(1,-6,1,0);lb.Position=UDim2.new(0,6,0,0);lb.BackgroundTransparency=1;lb.Text=emoji.." "..label;lb.TextSize=9;lb.Font=Enum.Font.GothamBold;lb.TextColor3=C.SUB;lb.TextXAlignment=Enum.TextXAlignment.Left
  local t={id=id,btn=btn,lb=lb,emoji=emoji,label=label};table.insert(tabs,t)
  btn.MouseButton1Click:Connect(function()
    activeTab=t;tw(activePill,0.15,{Position=UDim2.new(0,3,0,idx*30+3)})
    for _,x in ipairs(tabs) do tw(x.lb,0.12,{TextColor3=(x==t) and C.GOLDT or C.SUB}) end
    contentHeader.Text=emoji.." "..label;gearPanel.Visible=false;contentScroll.Visible=true;contentHeader.Visible=true;refreshCanvas()
  end)
  return t
end

local p1=addTab("player","👤","1. ИГРОК")
local p2=addTab("soft","🎯","2. СОФТ")
local p3=addTab("secret","😈","3. СЕКРЕТ")
local p4=addTab("ded","🚂","4. DED RAILS")
local p5=addTab("world","🌍","5. МИР / УТИЛ.")

-- LOGIC
local function setNoclip(s)
  st.noclip=s
  if s then if st.nc then return end;st.nc=R.Stepped:Connect(function() if not st.noclip then return end;local c=LP.Character;if not c then return end;for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end)
  else if st.nc then st.nc:Disconnect();st.nc=nil end;local c=LP.Character;if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end end
end
local function setInvis(s)
  st.invis=s;local c=LP.Character;if not c then return end
  if s then st.invS={};for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") or p:IsA("Decal") then st.invS[p]=p.Transparency;p.Transparency=1 end end
  else for p,tr in pairs(st.invS) do if p and p.Parent then p.Transparency=tr end end;st.invS={} end
end
local function setFly(s)
  local c=LP.Character;if not c then return end;local rp=c:FindFirstChild("HumanoidRootPart");local h=c:FindFirstChildOfClass("Humanoid");if not rp or not h then return end
  st.fly=s
  if s then
    for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
    st.flyF=Instance.new("BodyForce",rp);st.flyF.Force=Vector3.new(0,rp.AssemblyMass*W.Gravity,0)
    st.flyV=Instance.new("BodyVelocity",rp);st.flyV.Velocity=Vector3.new(0,0,0);st.flyV.MaxForce=Vector3.new(5e4,5e4,5e4)
    st.flyG=Instance.new("BodyGyro",rp);st.flyG.P=3e3;st.flyG.MaxTorque=Vector3.new(0,5e4,0);st.flyG.CFrame=rp.CFrame;h.WalkSpeed=0
  else
    if st.flyF then st.flyF:Destroy();st.flyF=nil end;if st.flyV then st.flyV:Destroy();st.flyV=nil end;if st.flyG then st.flyG:Destroy();st.flyG=nil end
    h.WalkSpeed=st.speed;for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end
  end
end
local function setFire(s)
  st.fire=s;local c=LP.Character;if not c then return end;local rp=c:FindFirstChild("HumanoidRootPart");if not rp then return end
  if s then if st.fireE then st.fireE:Destroy() end;local a=Instance.new("Attachment",rp);a.Position=Vector3.new(0,0,2.5);local f=Instance.new("ParticleEmitter",a);f.Texture="rbxassetid://243660358";f.Rate=45;f.Lifetime=NumberRange.new(0.4,0.8);f.Speed=NumberRange.new(2,5);st.fireE=f
  else if st.fireE then st.fireE:Destroy();st.fireE=nil end end
end

-- Fly loop + main loop
R.Heartbeat:Connect(function()
  if st.fly and st.flyV and st.flyG then
    local c=LP.Character;local rp=c and c:FindFirstChild("HumanoidRootPart");local cam=W.CurrentCamera;if not rp or not cam then return end
    local mv=Vector3.new(0,0,0);if controls then local ok,v=pcall(function() return controls:GetMoveVector() end);if ok and v then mv=v end end
    local wm=cam.CFrame:VectorToWorldSpace(Vector3.new(mv.X,0,mv.Z));if wm.Magnitude>0.05 then wm=wm.Unit*st.flySpd else wm=Vector3.new(0,0,0) end
    local vert=(st.upH or U:IsKeyDown(Enum.KeyCode.Space)) and 1 or ((st.dnH or U:IsKeyDown(Enum.KeyCode.LeftControl)) and -1 or 0)
    st.flyV.Velocity=wm+Vector3.new(0,vert*45,0)
    local pos=rp.Position;local fl=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z);if fl.Magnitude<0.01 then fl=Vector3.new(0,0,-1) end;st.flyG.CFrame=CFrame.lookAt(pos,pos+fl.Unit)
  end
  local c=LP.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
  if h then if st.god then h.Health=h.MaxHealth;h.BreakJointsOnDeath=false end;if not st.fly then h.WalkSpeed=st.speed end;if h.UseJumpPower then h.JumpPower=st.jump end end
  local cam=W.CurrentCamera;if cam and cam.FieldOfView~=st.fov then cam.FieldOfView=st.fov end
end)

-- Player scripts
task.spawn(function() for _=1,15 do local ok,r=pcall(function() local ps=LP:FindFirstChild("PlayerScripts");if not ps then return nil end;local pm=ps:FindFirstChild("PlayerModule");if not pm then return nil end;return require(pm):GetControls() end);if ok and r then controls=r;break end;task.wait(0.5) end end)

-- ESP
local function updESP()
  for _,o in ipairs(st.espO) do if o and o.Destroy then o:Destroy() end end;st.espO={}
  if not st.esp then return end
  for _,p in ipairs(P:GetPlayers()) do if p~=LP and p.Character then local hl=Instance.new("Highlight",mGui);hl.Adornee=p.Character;hl.FillTransparency=1;hl.OutlineTransparency=0;hl.OutlineColor=C.TXT;table.insert(st.espO,hl) end end
end
task.spawn(function() while true do task.wait(1);if st.esp then updESP() end end end)

-- Crosshair
local chGui
local function setCross(s)
  st.cross=s
  if s then if chGui then chGui:Destroy() end;chGui=Instance.new("ScreenGui",up);chGui.Name="CrosshairGui";chGui.ResetOnSpawn=false;chGui.IgnoreGuiInset=true;chGui.DisplayOrder=60
    for _,d in ipairs{{2,10,0.5,-1,0.5,-16},{2,10,0.5,-1,0.5,6},{10,2,0.5,-16,0.5,-1},{10,2,0.5,6,0.5,-1}} do local f=Instance.new("Frame",chGui);f.Size=UDim2.new(0,d[1],0,d[2]);f.Position=UDim2.new(d[3],d[4],d[5],d[6]);f.BackgroundColor3=C.TXT;f.BorderSizePixel=0 end
  elseif chGui then chGui:Destroy();chGui=nil end
end

-- Ded entities
local DE={"оборот","werewolf","зомби","zombie","медлен","slow","быстр","fast","вампир","vampire","enemy","враг","монстр","monster","сущност","undead","walker","horde"}
local DF={"friendly","trader","торгов","ally","союз","kid","child","ребен","horse","лошад","train","поезд","camp","лагер","npc_friendly"}
local DG={"gold","золот"};local DSi={"silver","серебр"};local DB={"bond","облигац"}
local function isDed(m) if not m or m==LP.Character then return false end;if P:GetPlayerFromCharacter(m) then return false end;if hasAny(m.Name,DF) then return false end;local h=m:FindFirstChildOfClass("Humanoid");local hd=m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Torso");if not hd or not hd:IsA("BasePart") then return false end;if h and h.Health<=0 then return false end;if hasAny(m.Name,DE) then return true end;return h~=nil end
local function aimName(f) return f=="players" and "ИГРОКИ" or f=="entities" and "СУЩНОСТИ" or "ВСЕ" end
local function getTarget(maxD)
  local cam=W.CurrentCamera;if not cam then return nil end;local org=cam.CFrame.Position;local lk=cam.CFrame.LookVector;local best,bd=nil,-1
  local function chk(hd) if not hd or not hd:IsA("BasePart") then return end;local d=(hd.Position-org).Magnitude;if d<=maxD and d>0.5 then local dot=(hd.Position-org).Unit:Dot(lk);if dot>bd and dot>0.80 then best,bd=hd,dot end end end
  if st.aimFilter=="all" or st.aimFilter=="players" then for _,p in ipairs(P:GetPlayers()) do if p~=LP and p.Character and not (LP.Team and p.Team and p.Team==LP.Team) then chk(p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")) end end end
  if st.aimFilter=="all" or st.aimFilter=="entities" then for _,d in ipairs(W:GetDescendants()) do if d:IsA("Model") and isDed(d) then chk(d:FindFirstChild("Head") or d:FindFirstChild("HumanoidRootPart") or d:FindFirstChild("UpperTorso") or d:FindFirstChild("Torso")) end end end
  return best
end
local function getDedTarget(maxD,dm)
  local cam=W.CurrentCamera;if not cam then return nil end;local org=cam.CFrame.Position;local lk=cam.CFrame.LookVector;local best,bs=nil,-1
  for _,d in ipairs(W:GetDescendants()) do if d:IsA("Model") and isDed(d) then local pt=d:FindFirstChild("Head") or d:FindFirstChild("HumanoidRootPart") or d:FindFirstChild("UpperTorso") or d:FindFirstChild("Torso");if pt and pt:IsA("BasePart") then local df=pt.Position-org;local di=df.Magnitude;if di<=maxD and di>0.5 then local dot=df.Unit:Dot(lk);if dot>=(dm or 0.75) and dot>bs then bs=dot;best=d end end end end end
  return best
end
R.RenderStepped:Connect(function() if st.aim then local t=getTarget(500);if t then local cam=W.CurrentCamera;cam.CFrame=CFrame.lookAt(cam.CFrame.Position,t.Position) end end
  if st.dedAim then local t=getDedTarget(500,0.7);if t then local pt=t:FindFirstChild("Head") or t:FindFirstChild("HumanoidRootPart");if pt and pt:IsA("BasePart") and W.CurrentCamera then W.CurrentCamera.CFrame=CFrame.lookAt(W.CurrentCamera.CFrame.Position,pt.Position) end end end end)
R.Heartbeat:Connect(function()
  if st.trig then local t=getTarget(300);if t then local c=LP.Character;local tl=c and c:FindFirstChildOfClass("Tool");if tl then pcall(function() tl:Activate() end) end end end
  if st.dedTrig then local t=getDedTarget(500,0.9);if t then local c=LP.Character;local tl=c and c:FindFirstChildOfClass("Tool");if tl then pcall(function() tl:Activate() end) end end end
end)

-- Recoil / Rapid
task.spawn(function() while true do task.wait(0.12)
  if st.noRec or st.rapid then local c=LP.Character;local cs={};if c then table.insert(cs,c) end;local bp=LP:FindFirstChildOfClass("Backpack");if bp then table.insert(cs,bp) end
    for _,co in ipairs(cs) do for _,d in ipairs(co:GetDescendants()) do if d:IsA("NumberValue") or d:IsA("IntValue") then local n=low(d.Name);if st.noRec and (n:find("recoil") or n:find("spread") or n:find("отдач")) then pcall(function() d.Value=0 end) end;if st.rapid and (n:find("firerate") or n:find("cooldown") or n:find("delay")) then pcall(function() d.Value=0.01 end) end end end end
  end
  if st.rapid then local c=LP.Character;local tl=c and c:FindFirstChildOfClass("Tool");if tl then pcall(function() if U:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or U.TouchEnabled then tl:Activate() end end) end end
end end)

-- Hitbox
local hbS={}
local function clearHit() for p,d in pairs(hbS) do if p and p.Parent then pcall(function() p.Size=d.s;p.CanCollide=d.c;p.Transparency=d.t end) end end;hbS={} end
local function applyHit()
  local function ex(m) if not m or m==LP.Character then return end;for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and (p.Name=="Head" or p.Name=="HumanoidRootPart" or p.Name=="UpperTorso" or p.Name=="Torso") then if not hbS[p] then hbS[p]={s=p.Size,c=p.CanCollide,t=p.Transparency};pcall(function() p.Size=Vector3.new(12,12,12);p.CanCollide=false;p.Transparency=0.55 end) end end end end
  for _,p in ipairs(P:GetPlayers()) do if p~=LP and p.Character then ex(p.Character) end end
  for _,d in ipairs(W:GetDescendants()) do if d:IsA("Model") and d~=LP.Character and d:FindFirstChildOfClass("Humanoid") and not P:GetPlayerFromCharacter(d) then ex(d) end end
end
task.spawn(function() while true do task.wait(0.4);if st.hit then applyHit() end end end)

-- Ammo / Money
task.spawn(function() while true do task.wait(0.2)
  if st.ammo then local c=LP.Character;local cs={};if c then table.insert(cs,c) end;local bp=LP:FindFirstChildOfClass("Backpack");if bp then table.insert(cs,bp) end;for _,co in ipairs(cs) do for _,d in ipairs(co:GetDescendants()) do if d:IsA("IntValue") or d:IsA("NumberValue") then local n=low(d.Name);if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("bullet") then pcall(function() d.Value=9999 end) end end end end end
end end)
task.spawn(function() while true do task.wait(1)
  if st.money then local nm={"cash","coins","coin","money","diamond","gem","gold","bond","рубл","деньг"};for _,r in ipairs{LP,LP:FindFirstChild("leaderstats"),LP:FindFirstChild("Stats"),LP:FindFirstChild("Values"),LP.Character,PG,W} do if r then for _,d in ipairs(r:GetDescendants()) do if d:IsA("IntValue") or d:IsA("NumberValue") then for _,k in ipairs(nm) do if low(d.Name):find(k,1,true) then pcall(function() d.Value=d.Value+500 end);break end end end end end end end
end end)

-- Wallbang
local function isG(p) local n=low(p.Name);return n:find("ground") or n:find("floor") or n:find("baseplate") or n:find("земл") or n:find("пол") end
local function applyWall() for _,d in ipairs(W:GetDescendants()) do if d:IsA("BasePart") and d~=LP.Character and not isG(d) then if st.wSave[d]==nil then st.wSave[d]={c=d.CanCollide,l=d.LocalTransparencyModifier} end;pcall(function() d.CanCollide=false;if d.Size.X>2 or d.Size.Y>2 then d.LocalTransparencyModifier=math.max(d.LocalTransparencyModifier,0.55) end end) end end end
local function clearWall() for p,d in pairs(st.wSave) do if p and p.Parent then pcall(function() p.CanCollide=d.c;p.LocalTransparencyModifier=d.l end) end end;st.wSave={} end
task.spawn(function() while true do task.wait(0.5);if st.wall then applyWall() end end end)

-- Farm kill
local function isAlly(p) return p==LP or (LP.Team and p.Team and p.Team==LP.Team) end
task.spawn(function() while true do task.wait(0.15)
  if st.kill then local myPos=Vector3.zero;if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then myPos=LP.Character.HumanoidRootPart.Position end;local best,bd=nil,1e9
    for _,p in ipairs(P:GetPlayers()) do if p~=LP and not isAlly(p) and p.Character then local v=true;if LP.Team and p.Team then if p.Team==LP.Team then v=false end elseif LP.Team and not p.Team then v=false end
      if v then local h=p.Character:FindFirstChildOfClass("Humanoid");local hr=p.Character:FindFirstChild("HumanoidRootPart");if h and hr and h.Health>0 then local d=(hr.Position-myPos).Magnitude;if d<bd then bd=d;best={c=p.Character,h=h,hr=hr} end end end end end
    if best and LP.Character then local my=LP.Character:FindFirstChild("HumanoidRootPart");if my then local ok=pcall(function() local tp=best.hr.Position+best.hr.CFrame.LookVector*-3+Vector3.new(0,2,0);LP.Character:PivotTo(CFrame.new(tp));my.CFrame=CFrame.new(tp) end);if ok then task.wait(0.05);pcall(function() best.h:TakeDamage(999999);best.h.Health=0 end);local tl=LP.Character:FindFirstChildOfClass("Tool");if tl then pcall(function() tl:Activate() end) end end end end
  end
end end)

-- Ded ESP
local function updDed()
  for _,o in ipairs(st.dEspO) do if o and o.Parent then o:Destroy() end end;st.dEspO={}
  if not (st.dGold or st.dSilver or st.dBond or st.dEnt) then return end
  local seen={}
  for _,d in ipairs(W:GetDescendants()) do if (d:IsA("Model") or d:IsA("BasePart")) and d~=LP.Character then local root=d:IsA("Model") and d or (d.Parent or d);if not seen[root] then local m=false
    if st.dEnt and d:IsA("Model") and isDed(d) then m=true
    elseif st.dGold and hasAny(d.Name,DG) then m=true
    elseif st.dSilver and hasAny(d.Name,DSi) then m=true
    elseif st.dBond and hasAny(d.Name,DB) then m=true end
    if m then local hl=Instance.new("Highlight",mGui);hl.Adornee=(d:IsA("Model") and d) or d;hl.FillTransparency=1;hl.OutlineColor=C.RED;hl.OutlineTransparency=0;table.insert(st.dEspO,hl);seen[root]=true end
  end end end
end
task.spawn(function() while true do task.wait(1);if st.dGold or st.dSilver or st.dBond or st.dEnt then updDed() end end end)

-- Environment / Weather
local origL={Br=L.Brightness,Am=L.Ambient,OAm=L.OutdoorAmbient,FE=L.FogEnd,FS=L.FogStart,CT=L.ClockTime}
local function setEnv()
  local off=st.full or st.noW
  pcall(function()
    if off then L.FogEnd=100000;L.FogStart=0 else L.FogEnd=origL.FE;L.FogStart=origL.FS end
    if st.full then L.Brightness=2;L.Ambient=Color3.fromRGB(200,200,200);L.OutdoorAmbient=Color3.fromRGB(200,200,200);L.ClockTime=14
    else L.Brightness=origL.Br;L.Ambient=origL.Am;L.OutdoorAmbient=origL.OAm;L.ClockTime=origL.CT end
  end)
  for _,d in ipairs(L:GetDescendants()) do if d:IsA("Atmosphere") then pcall(function() d.Density=off and 0 or d.Density end) end end
end

-- Freecam
local lastTouch=nil
local function setFC(s)
  local cam=W.CurrentCamera;if not cam then return end;st.freecam=s
  if s then st.fcO={t=cam.CameraType,s=cam.CameraSubject};st.camCF=cam.CFrame;cam.CameraType=Enum.CameraType.Scriptable
  else pcall(function() cam.CameraType=st.fcO.t or Enum.CameraType.Custom;cam.CameraSubject=st.fcO.s or (LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")) end);lastTouch=nil end
end
R.RenderStepped:Connect(function(dt)
  if st.freecam then local cam=W.CurrentCamera;if not cam or not st.camCF then return end;local mv=Vector3.new(0,0,0);if controls then local ok,v=pcall(function() return controls:GetMoveVector() end);if ok and v then mv=v end end
    if mv.Magnitude>0.05 then local d=st.camCF:VectorToWorldSpace(Vector3.new(mv.X,0,mv.Z));st.camCF=st.camCF+d.Unit*60*dt end
    if U:IsKeyDown(Enum.KeyCode.Space) then st.camCF=st.camCF+Vector3.new(0,60*dt,0) elseif U:IsKeyDown(Enum.KeyCode.LeftControl) then st.camCF=st.camCF-Vector3.new(0,60*dt,0) end
    cam.CFrame=st.camCF end
end)
U.InputChanged:Connect(function(i) if st.freecam and i.UserInputType==Enum.UserInputType.Touch then if lastTouch then local d=i.Position-lastTouch;st.camCF=st.camCF*CFrame.Angles(-d.Y*0.003,-d.X*0.003,0) end;lastTouch=i.Position end end)
U.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then lastTouch=nil end end)

-- Unlock cam / FOV / Rejoin / Hop / Copy
local oMax,oMin=nil,nil
local function setUnlock(s) st.unlock=s;if s then if not oMax then oMax=LP.CameraMaxZoomDistance;oMin=LP.CameraMinZoomDistance end;pcall(function() LP.CameraMaxZoomDistance=1000;LP.CameraMinZoomDistance=0.5 end) else pcall(function() LP.CameraMaxZoomDistance=oMax or 128;LP.CameraMinZoomDistance=oMin or 0.5 end) end end
local function setFov(v) st.fov=math.clamp(math.floor(v),70,120);local cam=W.CurrentCamera;if cam then cam.FieldOfView=st.fov end end
local function doRejoin() pcall(function() T:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end) end
local function doHop() local done=false;pcall(function() local d=H:JSONDecode(H:GetAsync(string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",game.PlaceId)));if d and d.data then for _,s in ipairs(d.data) do if s.id~=game.JobId and s.playing<s.maxPlayers then T:TeleportToPlaceInstance(game.PlaceId,s.id,LP);done=true;break end end end end);if not done then pcall(function() T:Teleport(game.PlaceId,LP) end) end end
local function doCopy() local t=game.JobId.."\nhttps://www.roblox.com/games/"..game.PlaceId;pcall(function() if setclipboard then setclipboard(t) elseif toclipboard then toclipboard(t) end end);print("[JobId] "..t) end

-- Auto click / AntiAFK
task.spawn(function() local vu=game:GetService("VirtualUser");while true do task.wait(math.clamp(st.clickMs,40,300)/1000);if st.autoClick then pcall(function() vu:CaptureController();local cam=W.CurrentCamera;vu:ClickButton1(cam and Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2) or Vector2.new(400,300)) end) end end end)
task.spawn(function() while true do task.wait(60);if st.afk then pcall(function() local vu=game:GetService("VirtualUser");vu:CaptureController();vu:ClickButton1(Vector2.new(math.random(50,500),math.random(50,500))) end) end end end)

-- Ban Hammer (упрощённый, по клику)
local function giveHammer() pcall(function() local bp=LP:FindFirstChildOfClass("Backpack");if not bp then return end;local old=bp:FindFirstChild("Бан Хаммер");if old then old:Destroy() end;local t=Instance.new("Tool",bp);t.Name="Бан Хаммер";t.RequiresHandle=true;t.CanBeDropped=false;local p=Instance.new("Part",t);p.Size=Vector3.new(1,4,1);p.Color=Color3.fromRGB(35,80,190);p.Material=Enum.Material.Metal;local w=Instance.new("Weld");w.Part0=p;t.Activated:Connect(function() if st.hammer then local c=LP.Character;local hr=c and c:FindFirstChild("HumanoidRootPart");if hr then for _,pl in ipairs(P:GetPlayers()) do if pl~=LP and pl.Character then local th=pl.Character:FindFirstChild("HumanoidRootPart");if th and (th.Position-hr.Position).Magnitude<=15 then local h=pl.Character:FindFirstChildOfClass("Humanoid");if h then pcall(function() h.Health=0 end) end end end end end end end) end)

-- CARDS
addCard("player","Бессмертие","Health=MaxHealth",false,function(v) st.god=v end)
addCard("player","Ноуклип","Проход сквозь объекты",false,function(v) setNoclip(v) end)
addCard("player","Полёт","Джойстик по камере",false,function(v) setFly(v) end)
addCard("player","Невидимость","Прозрачность частей",false,function(v) setInvis(v) end)
addCard("player","Огонь сзади","Частицы пламени",false,function(v) setFire(v) end)
addCard("player","Буст ФПС","Отключить частицы",false,function(v) st.fps=v;for _,d in ipairs(W:GetDescendants()) do if d:IsA("ParticleEmitter") or d:IsA("Trail") then pcall(function() d.Enabled=not v end) end end end)
addCard("player","Бан Хаммер","Урон по зоне 15 studs",false,function(v) st.hammer=v;if v then giveHammer() end end)
addCard("player","+500 валюты/сек","Cash/Coins/Money/Diamonds",false,function(v) st.money=v end)
addCard("soft","Аим бот","500 studs, игроки/сущности",false,function(v) st.aim=v end)
addCard("soft","Триггер бот","300 studs, авто-выстрел",false,function(v) st.trig=v end)
addCard("soft","Фильтр аимбота","ВСЕ / ИГРОКИ / СУЩНОСТИ",false,function() end,true,"ВСЕ")
addCard("soft","ESP игроков","Белая обводка",false,function(v) st.esp=v;updESP() end)
addCard("soft","Беск. патроны","9999",false,function(v) st.ammo=v end)
addCard("soft","Стрельба сквозь стены","CanCollide=false",false,function(v) st.wall=v;if not v then clearWall() end end)
addCard("soft","Без отдачи","Recoil/Spread=0",false,function(v) st.noRec=v end)
addCard("soft","Скорострельность","FireRate=0.01",false,function(v) st.rapid=v end)
addCard("soft","Хитбокс 12x12x12","Увеличенная зона",false,function(v) st.hit=v;if not v then clearHit() end end)
addCard("soft","ФАРМ KILL","ТП к врагу + убийство",false,function(v) st.kill=v end)
addCard("secret","ТП по прицелу","Клик -> телепорт",false,function() local cam=W.CurrentCamera;local c=LP.Character;if not cam or not c then return end;local ray=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2);local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={c};local hit=W:Raycast(ray.Origin,ray.Direction*2000,rp);if hit then pcall(function() c:PivotTo(CFrame.new(hit.Position+Vector3.new(0,3,0))) end) end end,true,"ТП")
addCard("secret","Всех ко мне","Стягивает врагов",false,function() local c=LP.Character;local hr=c and c:FindFirstChild("HumanoidRootPart");if not hr then return end;for _,p in ipairs(P:GetPlayers()) do if not isAlly(p) and p.Character then pcall(function() p.Character:PivotTo(hr.CFrame*CFrame.new(math.random(-4,4),0,math.random(-4,4))) end) end end end,true,"ТП")
addCard("secret","Убить всех врагов","Health=0",false,function() for _,p in ipairs(P:GetPlayers()) do if not isAlly(p) and p.Character then local h=p.Character:FindFirstChildOfClass("Humanoid");if h then pcall(function() h.Health=0 end) end end end end,true,"Убить")
addCard("secret","Замедлить до 5","WalkSpeed=5",false,function() for _,p in ipairs(P:GetPlayers()) do if not isAlly(p) and p.Character then local h=p.Character:FindFirstChildOfClass("Humanoid");if h then pcall(function() h.WalkSpeed=5 end) end end end end,true,"Замед.")
addCard("secret","Выйти с сервера","Kick",false,function() pcall(function() LP:Kick("Выход") end) end,true,"Выйти")
addCard("ded","Аим сущности","500 studs",false,function(v) st.dedAim=v end)
addCard("ded","Триггер сущности","500 studs",false,function(v) st.dedTrig=v end)
addCard("ded","ТП к поезду","Train/Locomotive/Поезд",false,function() for _,d in ipairs(W:GetDescendants()) do if (d:IsA("Model") or d:IsA("BasePart")) and hasAny(d.Name,{"train","locomotive","поезд","вагон","rail"}) then local ok,cf=pcall(function() return d:IsA("Model") and d:GetPivot() or d.CFrame end);if ok and cf then local c=LP.Character;if c then pcall(function() c:PivotTo(CFrame.new(cf.Position+Vector3.new(0,4,0))) end) end;break end end end end,true,"ТП")
addCard("ded","ESP Золото","Красным",false,function(v) st.dGold=v;updDed() end)
addCard("ded","ESP Серебро","Красным",false,function(v) st.dSilver=v;updDed() end)
addCard("ded","ESP Облигации","Красным",false,function(v) st.dBond=v;updDed() end)
addCard("ded","ESP Сущности","Красным",false,function(v) st.dEnt=v;updDed() end)
addCard("world","Фуллбрайт","Яркий свет",false,function(v) st.full=v;setEnv() end)
addCard("world","Убрать туман","FogEnd=100000",false,function(v) st.noW=v;setEnv() end)
addCard("world","Свободная камера","Откреплена",false,function(v) setFC(v) end)
addCard("world","Вид от 3-го лица","Лимит 1000",false,function(v) setUnlock(v) end)
addCard("world","FOV 70-120","Поле зрения",false,function() end,true,"70")
addCard("world","Авто-кликер","Клик в центр",false,function(v) st.autoClick=v end)
addCard("world","Клик мс 40-300","Задержка",false,function() end,true,"100")
addCard("world","Перезаход","Rejoin",false,doRejoin,true,"Go")
addCard("world","Смена сервера","Server Hop",false,doHop,true,"Go")
addCard("world","Анти-АФК","Клик каждые 60 сек",false,function(v) st.afk=v end)
addCard("world","Копировать JobId","В буфер обмена",false,doCopy,true,"Copy")

-- GEAR PANEL
gearPanel=Instance.new("Frame",mFrame);gearPanel.Size=UDim2.new(1,-(SW+12),1,-58);gearPanel.Position=UDim2.new(0,SW+8,0,54);gearPanel.BackgroundTransparency=1;gearPanel.Visible=false
local gLbl=Instance.new("TextLabel",gearPanel);gLbl.Size=UDim2.new(1,-60,0,20);gLbl.BackgroundTransparency=1;gLbl.Text="⚙ Настройки";gLbl.TextColor3=C.GOLDT;gLbl.TextSize=10;gLbl.Font=Enum.Font.GothamBold;gLbl.TextXAlignment=Enum.TextXAlignment.Left
local gBack=Instance.new("TextButton",gearPanel);gBack.Size=UDim2.new(0,52,0,20);gBack.Position=UDim2.new(1,-52,0,0);gBack.BackgroundColor3=C.CARD2;gBack.BorderSizePixel=0;gBack.Text="Назад";gBack.TextColor3=C.TXT;gBack.TextSize=9;cr(gBack,5)
gBack.MouseButton1Click:Connect(function() gearPanel.Visible=false;contentScroll.Visible=true;contentHeader.Visible=true end)
local gFps=Instance.new("TextButton",gearPanel);gFps.Size=UDim2.new(1,0,0,26);gFps.Position=UDim2.new(0,0,0,26);gFps.BackgroundColor3=C.CARD;gFps.BorderSizePixel=0;gFps.Text="ФПС/Пинг: ВЫКЛ";gFps.TextColor3=C.TXT;gFps.TextSize=9;cr(gFps,5)
gFps.MouseButton1Click:Connect(function() fpsOn=not fpsOn;gFps.Text="ФПС/Пинг: "..(fpsOn and "ВКЛ" or "ВЫКЛ")
  if not infoB and fpsOn then infoB=Instance.new("Frame",mGui);infoB.Size=UDim2.new(0,130,0,22);infoB.Position=UDim2.new(1,-140,0,8);infoB.BackgroundColor3=C.CARD;infoB.BorderSizePixel=0;cr(infoB,5);infoB._l=Instance.new("TextLabel",infoB);infoB._l.Size=UDim2.new(1,0,1,0);infoB._l.BackgroundTransparency=1;infoB._l.Text="FPS --";infoB._l.TextColor3=C.TXT;infoB._l.TextSize=10 end
  if infoB then infoB.Visible=fpsOn end end)
task.spawn(function() while true do task.wait(0.5);if fpsOn and infoB and infoB._l then local ok,pg=pcall(function() return S.Network.ServerStatsItem["Data Ping"]:GetValue() end);infoB._l.Text="FPS "..math.floor(1/R.RenderStepped:Wait()).." | "..math.floor(ok and pg or 0).."ms" end end end)
local gAntik=Instance.new("TextButton",gearPanel);gAntik.Size=UDim2.new(1,0,0,26);gAntik.Position=UDim2.new(0,0,0,56);gAntik.BackgroundColor3=C.CARD;gAntik.BorderSizePixel=0;gAntik.Text="Антикик: ВЫКЛ";gAntik.TextColor3=C.TXT;gAntik.TextSize=9;cr(gAntik,5)
local akOn=false;gAntik.MouseButton1Click:Connect(function() akOn=not akOn;gAntik.Text="Антикик: "..(akOn and "ВКЛ" or "ВЫКЛ");if akOn then pcall(function() LP.Kick=function() end end) end end)
themeBtn.MouseButton1Click:Connect(function() gearPanel.Visible=true;contentScroll.Visible=false;contentHeader.Visible=false end)

-- Input & start
searchBox:GetPropertyChangedSignal("Text"):Connect(function() refreshCanvas() end)
U.InputBegan:Connect(function(i,gp) if gp or not keyOK then return end;if i.KeyCode==Enum.KeyCode.RightControl then if isOpen then closeM() else openM() end end end)
LP.CharacterAdded:Connect(function() task.wait(0.3);if st.noclip then setNoclip(true) end;if st.fly then setFly(true) end;if st.fire then setFire(true) end;if st.hammer then giveHammer() end end)

activeTab=p1
tw(activePill,0.15,{Position=UDim2.new(0,3,0,3)})
refreshCanvas()
if keyOK then openM() else showPass() end
print("[ADMIN_SOFT1 v18] OK")
