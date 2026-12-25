-- SOFT3.lua — WALLBANG + фикс полёта с джойстика
local P=game:GetService("Players") local U=game:GetService("UserInputService") local R=game:GetService("RunService") local L=game:GetService("Lighting") local S=game:GetService("Stats") local W=game:GetService("Workspace")
local lp=P.LocalPlayer local pg=lp:WaitForChild("PlayerGui")
for _,n in ipairs({"PasswordScreen","SoftMenu","CrosshairGui"}) do local o=pg:FindFirstChild(n) if o then o:Destroy() end end
local ob=L:FindFirstChildOfClass("BlurEffect") if ob then ob:Destroy() end
local blur=Instance.new("BlurEffect") blur.Size=20 blur.Parent=L
local function crn(p,r) local c=Instance.new("UICorner",p) c.CornerRadius=UDim.new(0,r) return c end
local function drag(fr,h)
 h=h or fr local d,di,ds,sp=false,nil,nil,nil
 h.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then d=true ds=i.Position sp=fr.Position i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then d=false end end) end end)
 h.InputChanged:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then di=i end end)
 U.InputChanged:Connect(function(i) if d and i==di then local dl=i.Position-ds fr.Position=UDim2.new(sp.X.Scale,sp.X.Offset+dl.X,sp.Y.Scale,sp.Y.Offset+dl.Y) end end)
end
-- ПАРОЛЬ
local ps=Instance.new("ScreenGui",pg) ps.Name="PasswordScreen" ps.ResetOnSpawn=false
local pf=Instance.new("Frame",ps) pf.AnchorPoint=Vector2.new(.5,.5) pf.Position=UDim2.new(.5,0,.5,0) pf.Size=UDim2.new(0,250,0,120) pf.BackgroundColor3=Color3.fromRGB(30,30,30) pf.BorderSizePixel=0 crn(pf,12)
local tl=Instance.new("TextLabel",pf) tl.Size=UDim2.new(1,0,0,36) tl.BackgroundTransparency=1 tl.Text="Введите ключ:" tl.Font=Enum.Font.SourceSansBold tl.TextSize=20 tl.TextColor3=Color3.new(1,1,1)
local tb=Instance.new("TextBox",pf) tb.Size=UDim2.new(1,-20,0,34) tb.Position=UDim2.new(0,10,0,42) tb.ClearTextOnFocus=false tb.PlaceholderText="САНТА_123" tb.Font=Enum.Font.SourceSans tb.TextSize=18 tb.TextColor3=Color3.new(1,1,1) tb.BackgroundColor3=Color3.fromRGB(50,50,50) tb.BorderSizePixel=0 crn(tb,8)
local il=Instance.new("TextLabel",pf) il.Size=UDim2.new(1,0,0,30) il.Position=UDim2.new(0,0,1,-30) il.BackgroundTransparency=1 il.Font=Enum.Font.SourceSansItalic il.TextSize=15 il.TextColor3=Color3.fromRGB(220,100,100)
local accepted=_G.__softKeyAccepted==true
local mg=Instance.new("ScreenGui",pg) mg.Name="SoftMenu" mg.ResetOnSpawn=false mg.Enabled=false
local mf,fb,gp,open=nil,nil,nil,false
local function show() mg.Enabled=true if mf then mf.Visible=true end if fb then fb.Visible=false end open=true end
local function hide() if mf then mf.Visible=false end if gp then gp.Visible=false end if fb then fb.Visible=true end open=false end
tb.FocusLost:Connect(function(e) if not e then return end local t=tb.Text if t=="САНТА_123" or t=="санта_123" then accepted=true _G.__softKeyAccepted=true blur.Enabled=false ps:Destroy() show() else il.Text="Неверный ключ!" task.wait(1.5) il.Text="" tb.Text="" end end)
-- ГЛАВНОЕ МЕНЮ
local MW,MH=300,360
mf=Instance.new("Frame",mg) mf.Size=UDim2.new(0,MW,0,MH) mf.Position=UDim2.new(0,12,0,35) mf.BackgroundColor3=Color3.fromRGB(22,22,26) mf.BorderSizePixel=0 mf.Active=true crn(mf,12)
local top=Instance.new("Frame",mf) top.Size=UDim2.new(1,0,0,30) top.BackgroundColor3=Color3.fromRGB(30,30,36) top.BorderSizePixel=0 crn(top,12) drag(mf,top)
local ttl=Instance.new("TextLabel",top) ttl.Size=UDim2.new(1,-70,1,0) ttl.Position=UDim2.new(0,10,0,0) ttl.BackgroundTransparency=1 ttl.Font=Enum.Font.SourceSansBold ttl.TextSize=15 ttl.TextColor3=Color3.new(1,1,1) ttl.TextXAlignment=Enum.TextXAlignment.Left ttl.Text="SOFT Menu"
local gb=Instance.new("TextButton",top) gb.Size=UDim2.new(0,22,0,22) gb.Position=UDim2.new(1,-50,0,4) gb.BackgroundColor3=Color3.fromRGB(55,55,65) gb.BorderSizePixel=0 gb.Text="⚙" gb.Font=Enum.Font.SourceSansBold gb.TextSize=14 gb.TextColor3=Color3.new(1,1,1) crn(gb,6)
local cb=Instance.new("TextButton",top) cb.Size=UDim2.new(0,22,0,22) cb.Position=UDim2.new(1,-25,0,4) cb.BackgroundColor3=Color3.fromRGB(185,50,50) cb.BorderSizePixel=0 cb.Text="✕" cb.Font=Enum.Font.SourceSansBold cb.TextSize=13 cb.TextColor3=Color3.new(1,1,1) crn(cb,6) cb.Activated:Connect(hide)
fb=Instance.new("TextButton",mg) fb.Size=UDim2.new(0,34,0,34) fb.Position=UDim2.new(0,8,.5,-17) fb.BackgroundColor3=Color3.fromRGB(45,45,50) fb.BorderSizePixel=0 fb.Text="S" fb.Font=Enum.Font.SourceSansBold fb.TextSize=16 fb.TextColor3=Color3.new(1,1,1) fb.Visible=false fb.Active=true crn(fb,17) fb.Activated:Connect(show)
-- ВКЛАДКИ
local SW=88
local sb=Instance.new("Frame",mf) sb.Size=UDim2.new(0,SW,1,-30) sb.Position=UDim2.new(0,0,0,30) sb.BackgroundColor3=Color3.fromRGB(18,18,22) sb.BorderSizePixel=0
local ct=Instance.new("Frame",mf) ct.Size=UDim2.new(1,-SW,1,-30) ct.Position=UDim2.new(0,SW,0,30) ct.BackgroundColor3=Color3.fromRGB(26,26,32) ct.BorderSizePixel=0
local tabs={}
local function sel(id) for _,t in ipairs(tabs) do local on=t.id==id t.p.Visible=on t.b.BackgroundColor3=on and Color3.fromRGB(35,35,45) or Color3.fromRGB(18,18,22) end end
local function tab(id,ic,tx)
 local b=Instance.new("TextButton",sb) local i=#tabs b.Size=UDim2.new(1,0,0,66) b.Position=UDim2.new(0,0,0,i*66+2) b.BackgroundColor3=Color3.fromRGB(18,18,22) b.BorderSizePixel=0 b.AutoButtonColor=false b.Text="" b.Active=true
 local a=Instance.new("TextLabel",b) a.Size=UDim2.new(1,0,0,32) a.Position=UDim2.new(0,0,0,6) a.BackgroundTransparency=1 a.Font=Enum.Font.SourceSansBold a.TextSize=24 a.TextColor3=Color3.fromRGB(235,235,235) a.Text=ic a.Active=false
 local l=Instance.new("TextLabel",b) l.Size=UDim2.new(1,-4,0,24) l.Position=UDim2.new(0,2,0,40) l.BackgroundTransparency=1 l.Font=Enum.Font.SourceSansBold l.TextSize=10 l.TextColor3=Color3.fromRGB(220,220,220) l.Text=tx l.TextWrapped=true l.Active=false
 local p=Instance.new("Frame",ct) p.Size=UDim2.new(1,0,1,0) p.BackgroundTransparency=1 p.Visible=false
 table.insert(tabs,{id=id,b=b,p=p}) b.Activated:Connect(function() sel(id) end) return p
end
local p1=tab("player","👤","1. ИГРОК") local p2=tab("soft","🎯","2. СОФТ") local p3=tab("secret","😈","3. СЕКРЕТ")
local function btn(par,txt,x,y,w,h) local b=Instance.new("TextButton",par) b.Size=UDim2.new(0,w or 100,0,h or 22) b.Position=UDim2.new(0,x or 4,0,y or 4) b.BackgroundColor3=Color3.fromRGB(50,50,58) b.BorderSizePixel=0 b.Font=Enum.Font.SourceSansBold b.TextSize=10 b.TextColor3=Color3.new(1,1,1) b.Text=txt b.Active=true crn(b,6) return b end
local function st(b,on) b.BackgroundColor3=on and Color3.fromRGB(35,145,75) or Color3.fromRGB(50,50,58) end
local function bind(b,fn) b.Activated:Connect(fn) end
-- СОСТОЯНИЯ
local god,noc,fly,invis,fire,fpsOn=false,false,false,false,false,false
local esp,cross,aim,trig,ammo,wb=false,false,false,false,false,false
local hammer=false local ws,jp=16,50 local ncConn local fVel,fForce,fGyro local fU,fD=false,false local fireEm local espObj={} local savedP={} local crossGui local invSaved={}
-- АНТИКИК
local ak=false local akInst=false
local function instAK() if akInst then return end akInst=true pcall(function() if hookmetamethod and getnamecallmethod then local old old=hookmetamethod(game,"__namecall",function(self,...) local m=getnamecallmethod() if ak and (m=="Kick" or m=="kick") then return end return old(self,...) end) end end) pcall(function() lp.Kick=function() end end) end
-- ФПС/ПИНГ
local fps,fc,lft=0,0,tick()
R.RenderStepped:Connect(function() fc+=1 local n=tick() if n-lft>=1 then fps=fc fc=0 lft=n end end)
local function ping() local ok,v=pcall(function() return S.Network.ServerStatsItem["Data Ping"]:GetValue() end) return ok and type(v)=="number" and math.floor(v) or 0 end
-- КНОПКИ ВВЕРХ/ВНИЗ
local up=Instance.new("TextButton",mg) up.Size=UDim2.new(0,40,0,40) up.Position=UDim2.new(1,-90,1,-110) up.BackgroundColor3=Color3.fromRGB(50,120,200) up.BorderSizePixel=0 up.Text="⬆" up.Font=Enum.Font.SourceSansBold up.TextSize=20 up.TextColor3=Color3.new(1,1,1) up.Visible=false up.Active=true crn(up,20)
local dn=Instance.new("TextButton",mg) dn.Size=UDim2.new(0,40,0,40) dn.Position=UDim2.new(1,-90,1,-60) dn.BackgroundColor3=Color3.fromRGB(50,120,200) dn.BorderSizePixel=0 dn.Text="⬇" dn.Font=Enum.Font.SourceSansBold dn.TextSize=20 dn.TextColor3=Color3.new(1,1,1) dn.Visible=false dn.Active=true crn(dn,20)
up.MouseButton1Down:Connect(function() fU=true end) up.MouseButton1Up:Connect(function() fU=false end) up.MouseLeave:Connect(function() fU=false end)
dn.MouseButton1Down:Connect(function() fD=true end) dn.MouseButton1Up:Connect(function() fD=false end) dn.MouseLeave:Connect(function() fD=false end)
up.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then fU=true end end)
up.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then fU=false end end)
dn.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then fD=true end end)
dn.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then fD=false end end)
local controls=nil
task.spawn(function() for _=1,8 do local ok,pm=pcall(function() return require(lp.PlayerScripts:WaitForChild("PlayerModule",1)) end) if ok and pm and pm.GetControls then local ok2,c=pcall(function() return pm:GetControls() end) if ok2 and c then controls=c break end end task.wait(1) end end)
local function setFly(s)
 local c=lp.Character if not c then return end local rp=c:FindFirstChild("HumanoidRootPart") local h=c:FindFirstChildOfClass("Humanoid") if not rp or not h then return end
 fly=s
 if s then up.Visible=true dn.Visible=true for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end
  fForce=Instance.new("BodyForce",rp) fForce.Force=Vector3.new(0,rp.AssemblyMass*W.Gravity,0)
  fVel=Instance.new("BodyVelocity",rp) fVel.Velocity=Vector3.new() fVel.MaxForce=Vector3.new(4e4,4e4,4e4)
  fGyro=Instance.new("BodyGyro",rp) fGyro.P=2e3 fGyro.MaxTorque=Vector3.new(0,4e4,0) fGyro.CFrame=rp.CFrame
 else up.Visible=false dn.Visible=false if fForce then fForce:Destroy() fForce=nil end if fVel then fVel:Destroy() fVel=nil end if fGyro then fGyro:Destroy() fGyro=nil end h.WalkSpeed=ws for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end
end
R.Heartbeat:Connect(function()
 if fly and fVel then
  local c=lp.Character if not c then return end
  local rp=c:FindFirstChild("HumanoidRootPart") if not rp then return end
  local h=c:FindFirstChildOfClass("Humanoid")
  local cam=W.CurrentCamera if not cam then return end
  local dir=Vector3.new()
  -- 1. Главный источник: PlayerModule (реакция на джойстик телефона)
  if controls then local ok,v=pcall(function() return controls:GetMoveVector() end) if ok and v and v.Magnitude>0.05 then dir=cam.CFrame:VectorToWorldSpace(Vector3.new(v.X,0,v.Z)) end end
  -- 2. Резерв: Humanoid.MoveDirection
  if dir.Magnitude<=0.05 and h and h.MoveDirection.Magnitude>0.05 then dir=Vector3.new(h.MoveDirection.X,0,h.MoveDirection.Z) end
  -- 3. Резерв: WASD
  if dir.Magnitude<=0.05 then local x=(U:IsKeyDown(Enum.KeyCode.D) and 1 or 0)-(U:IsKeyDown(Enum.KeyCode.A) and 1 or 0) local z=(U:IsKeyDown(Enum.KeyCode.S) and 1 or 0)-(U:IsKeyDown(Enum.KeyCode.W) and 1 or 0) if x~=0 or z~=0 then dir=cam.CFrame:VectorToWorldSpace(Vector3.new(x,0,z)) end end
  if dir.Magnitude>0.05 then dir=dir.Unit*50 else dir=Vector3.new() end
  local vv=0 if fU or U:IsKeyDown(Enum.KeyCode.Space) then vv=1 elseif fD or U:IsKeyDown(Enum.KeyCode.LeftControl) then vv=-1 end
  fVel.Velocity=dir+Vector3.new(0,vv*40,0)
  if fGyro then local pos=rp.Position local fl=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z) if fl.Magnitude<0.01 then fl=Vector3.new(0,0,-1) end fGyro.CFrame=CFrame.lookAt(pos,pos+fl.Unit) end
 end
end)
-- NOCLIP
local function setNoc(s)
 noc=s
 if s then if ncConn then return end ncConn=R.Stepped:Connect(function() if not noc then return end local c=lp.Character if not c then return end for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide=false end end end)
 else if ncConn then ncConn:Disconnect() ncConn=nil end local c=lp.Character if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end end end
end
-- НЕВИДИМОСТЬ
local function setInv(s)
 invis=s local c=lp.Character if not c then return end
 if s then invSaved={} for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") or p:IsA("Decal") then invSaved[p]=p.Transparency p.Transparency=1 end end
 else for p,t in pairs(invSaved) do if p and p.Parent then p.Transparency=t end end invSaved={} end
end
-- ОГОНЬ
local function setFire(s)
 fire=s local c=lp.Character if not c then return end local rp=c:FindFirstChild("HumanoidRootPart") if not rp then return end
 if s then if fireEm then fireEm:Destroy() end local att=Instance.new("Attachment",rp) att.Position=Vector3.new(0,0,2.5) local f=Instance.new("ParticleEmitter") f.Texture="rbxassetid://243660358" f.Rate=45 f.Lifetime=NumberRange.new(.4,.8) f.Speed=NumberRange.new(2,5) f.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.5),NumberSequenceKeypoint.new(1,0)}) f.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,200,50)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,60,0))}) f.LightEmission=1 f.Parent=att fireEm=f
 else if fireEm then fireEm:Destroy() fireEm=nil end end
end
-- ФПС БУСТ
local function setFpsB(s)
 fpsOn=s
 if s then savedP={} for _,d in ipairs(W:GetDescendants()) do if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then table.insert(savedP,{o=d,e=d.Enabled}) pcall(function() d.Enabled=false end) end end
 else for _,i in ipairs(savedP) do if i.o and i.o.Parent then pcall(function() i.o.Enabled=i.e end) end end savedP={} end
end
-- БАН ХАММЕР
local function makeHammer()
 local bp=lp:FindFirstChildOfClass("Backpack") if not bp then return end local ex=bp:FindFirstChild("Бан Хаммер") if ex then ex:Destroy() end
 local t=Instance.new("Tool") t.Name="Бан Хаммер" t.RequiresHandle=true t.CanBeDropped=false
 local h=Instance.new("Part") h.Name="Handle" h.Size=Vector3.new(1,1,4) h.Color=Color3.fromRGB(255,20,20) h.Material=Enum.Material.Neon h.Parent=t t.Parent=bp
 t.Activated:Connect(function() if not hammer then return end local c=lp.Character local hrp=c and c:FindFirstChild("HumanoidRootPart") if not hrp then return end for _,p in ipairs(P:GetPlayers()) do if p~=lp and p.Character then local th=p.Character:FindFirstChild("HumanoidRootPart") if th and (th.Position-hrp.Position).Magnitude<=30 then local hh=p.Character:FindFirstChildOfClass("Humanoid") if hh then pcall(function() hh.Health=0 end) end end end end end)
end
local function strike()
 if not hammer then return end local c=lp.Character local hrp=c and c:FindFirstChild("HumanoidRootPart") if not hrp then return end for _,p in ipairs(P:GetPlayers()) do if p~=lp and p.Character then local th=p.Character:FindFirstChild("HumanoidRootPart") if th and (th.Position-hrp.Position).Magnitude<=30 then local hh=p.Character:FindFirstChildOfClass("Humanoid") if hh then pcall(function() hh.Health=0 end) end end end end
end
U.InputBegan:Connect(function(i,g) if g then return end if hammer and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then strike() end end)
-- WALLBANG: пули сквозь стены
local hookFn=hookfunction or replacefunc
if hookFn then
 pcall(function()
  local orig=W.Raycast
  hookFn(orig,function(self,origin,direction,params)
   local res=orig(self,origin,direction,params)
   if not wb then return res end
   if not res then return nil end
   local part=res.Instance
   if part then local m=part:FindFirstAncestorOfClass("Model") if m and P:GetPlayerFromCharacter(m) then return res end end
   local curO=origin local curD=direction
   for i=1,40 do
    local u=curD.Unit local newO=res.Position+u*0.1 local remain=curD-(newO-curO)
    if remain.Magnitude<1 then return nil end
    curO=newO curD=remain
    res=orig(self,curO,curD,params)
    if not res then return nil end
    part=res.Instance
    if not part then return res end
    local m=part:FindFirstAncestorOfClass("Model")
    if m and P:GetPlayerFromCharacter(m) then return res end
   end
   return nil
  end)
 end)
 pcall(function()
  local orig=W.FindPartOnRay
  if not orig then return end
  hookFn(orig,function(self,ray,ignoreDesc,terrain,ignoreWater)
   local part,pos=orig(self,ray,ignoreDesc,terrain,ignoreWater)
   if not wb then return part,pos end
   if not part then return nil,pos end
   local m=part:FindFirstAncestorOfClass("Model") if m and P:GetPlayerFromCharacter(m) then return part,pos end
   local curRay=ray
   for i=1,40 do
    local u=curRay.Direction.Unit local newO=pos+u*0.1 local remain=curRay.Direction-(newO-curRay.Origin)
    if remain.Magnitude<1 then return nil,pos end
    curRay=Ray.new(newO,remain)
    part,pos=orig(self,curRay,ignoreDesc,terrain,ignoreWater)
    if not part then return nil,pos end
    m=part:FindFirstAncestorOfClass("Model")
    if m and P:GetPlayerFromCharacter(m) then return part,pos end
   end
   return nil,pos
  end)
 end)
else
 warn("[SOFT3] hookfunction недоступен — wallbang не активен")
end
-- ESP КРАСНЫЙ СКВОЗЬ СТЕНЫ
local RED=Color3.fromRGB(255,0,0)
local function clearESP() for _,o in pairs(espObj) do if o and o.Destroy then o:Destroy() end end espObj={} end
local function updESP()
 clearESP() if not esp then return end
 for _,p in ipairs(P:GetPlayers()) do if p~=lp and p.Character then
  local hl=Instance.new("Highlight",mg) hl.Adornee=p.Character hl.FillColor=RED hl.FillTransparency=0 hl.OutlineColor=RED hl.OutlineTransparency=0 hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop table.insert(espObj,hl)
  for _,pt in ipairs(p.Character:GetDescendants()) do if pt:IsA("BasePart") then local bx=Instance.new("BoxHandleAdornment",mg) bx.Adornee=pt bx.Size=pt.Size+Vector3.new(.2,.2,.2) bx.AlwaysOnTop=true bx.Transparency=0 bx.Color3=RED table.insert(espObj,bx) end end
 end end
end
task.spawn(function() while true do task.wait(1) if esp then updESP() end end end)
-- ПРИЦЕЛ
local function setCross(s)
 cross=s if s then if crossGui then crossGui:Destroy() end crossGui=Instance.new("ScreenGui",pg) crossGui.Name="CrosshairGui" crossGui.ResetOnSpawn=false crossGui.IgnoreGuiInset=true local function ln(w,h,x,y) local f=Instance.new("Frame",crossGui) f.Size=UDim2.new(0,w,0,h) f.Position=UDim2.new(.5,x,.5,y) f.BackgroundColor3=Color3.new(1,1,1) f.BorderSizePixel=0 f.BackgroundTransparency=.1 end ln(2,10,-1,-16) ln(2,10,-1,6) ln(10,2,-16,-1) ln(10,2,6,-1)
 else if crossGui then crossGui:Destroy() crossGui=nil end end
end
-- АИМ/ТРИГГЕР
local function near(maxd)
 local cam=W.CurrentCamera if not cam then return nil end
 local ctr=cam.CFrame.Position local look=cam.CFrame.LookVector
 local best,bd=nil,-1
 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude
 if lp.Character then rp.FilterDescendantsInstances={lp.Character} else rp.FilterDescendantsInstances={} end
 for _,p in ipairs(P:GetPlayers()) do if p~=lp and p.Character then
  local hd=p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
  if hd then
   local d=(hd.Position-ctr).Magnitude
   if d<=maxd then
    local dr=hd.Position-ctr
    if dr.Magnitude>0.01 then
     local dot=dr.Unit:Dot(look)
     if dot>bd and dot>0.2 then
      local visible=esp
      if not visible then
       local hit=W:Raycast(ctr,dr,rp)
       if hit and hit.Instance then visible=(hit.Instance==hd) or (hit.Instance:IsDescendantOf(p.Character)) else visible=true end
      end
      if visible then best,bd=hd,dot end
     end
    end
   end
  end
 end end
 return best
end
R.RenderStepped:Connect(function() if aim then local t=near(800) if t then local cam=W.CurrentCamera cam.CFrame=CFrame.lookAt(cam.CFrame.Position,t.Position) end end end)
R.Heartbeat:Connect(function() if trig then local t=near(300) if t then local c=lp.Character local tl=c and c:FindFirstChildOfClass("Tool") if tl then pcall(function() tl:Activate() end) end end end end)
-- БЕСК. ПАТРОНЫ
task.spawn(function() while true do task.wait(.2) if ammo then local c=lp.Character local cts={} if c then table.insert(cts,c) end local bp=lp:FindFirstChildOfClass("Backpack") if bp then table.insert(cts,bp) end for _,ct2 in ipairs(cts) do for _,d in ipairs(ct2:GetDescendants()) do if d:IsA("IntValue") or d:IsA("NumberValue") then local n=d.Name:lower() if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("patron") or n:find("бк") or n:find("bullet") then pcall(function() d.Value=9999 end) end end end end local tl=c and c:FindFirstChildOfClass("Tool") if tl then for attr in pairs(tl:GetAttributes()) do local la=attr:lower() if la:find("ammo") or la:find("clip") or la:find("mag") then pcall(function() tl:SetAttribute(attr,9999) end) end end end end end end)
-- ОСНОВНОЙ ЦИКЛ
R.Heartbeat:Connect(function()
 local h=lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
 if h then if god then h.Health=h.MaxHealth h.BreakJointsOnDeath=false end
  if not fly and h.WalkSpeed~=ws then h.WalkSpeed=ws end
  if h.UseJumpPower then if h.JumpPower~=jp then h.JumpPower=jp end else local jh=math.sqrt(2*W.Gravity*(jp/50)) if h.JumpHeight~=jh then h.JumpHeight=jh end end
 end
end)
-- ТЕЛЕПОРТЫ
local function tp(dest) local c=lp.Character local hrp=c and c:FindFirstChild("HumanoidRootPart") if not hrp or not c then return end local cf=CFrame.new(dest) pcall(function() c:PivotTo(cf) end) pcall(function() hrp.CFrame=cf end) task.wait(.05) if (hrp.Position-dest).Magnitude>10 then pcall(function() c:PivotTo(cf) end) pcall(function() hrp.CFrame=cf end) end end
local function tpcursor() local cam=W.CurrentCamera local c=lp.Character if not cam or not c then return end local ry=cam:ViewportPointToRay(cam.ViewportSize.X/2,cam.ViewportSize.Y/2) local pr=RaycastParams.new() pr.FilterType=Enum.RaycastFilterType.Exclude pr.FilterDescendantsInstances={c} local hit=W:Raycast(ry.Origin,ry.Direction*2000,pr) if hit then tp(hit.Position+Vector3.new(0,3,0)) end end
local function tpall() local c=lp.Character local hrp=c and c:FindFirstChild("HumanoidRootPart") if not hrp then return end for _,p in ipairs(P:GetPlayers()) do if p~=lp and p.Character then local th=p.Character:FindFirstChild("HumanoidRootPart") if th then local d=hrp.CFrame*CFrame.new(math.random(-4,4),0,math.random(-4,4)) pcall(function() p.Character:PivotTo(d) end) pcall(function() th.CFrame=d end) end end end end
local function killall() for _,p in ipairs(P:GetPlayers()) do if p~=lp and p.Character then local h=p.Character:FindFirstChildOfClass("Humanoid") if h then pcall(function() h.Health=0 end) end end end end
local function slowall() for _,p in ipairs(P:GetPlayers()) do if p~=lp and p.Character then local h=p.Character:FindFirstChildOfClass("Humanoid") if h then pcall(function() h.WalkSpeed=5 end) end end end end
-- ВКЛАДКА 1
local CW=MW-SW-8 local hw=math.floor(CW/2)-4 local y=6
local bGod=btn(p1,"Бессмертие: ВЫКЛ",4,y,hw,22) local bNoc=btn(p1,"Ноуклип: ВЫКЛ",4+hw+4,y,hw,22) y+=25
local bFly=btn(p1,"Полёт: ВЫКЛ",4,y,hw,22) local bInv=btn(p1,"Невидимость: ВЫКЛ",4+hw+4,y,hw,22) y+=25
local bFire=btn(p1,"Огонь сзади: ВЫКЛ",4,y,hw,22) local bFpsB=btn(p1,"Буст ФПС: ВЫКЛ",4+hw+4,y,hw,22) y+=25
local bHam=btn(p1,"Бан Хаммер: НЕ ПОЛУЧЕН",4,y,CW-8,22) y+=25
local sL=Instance.new("TextLabel",p1) sL.Size=UDim2.new(0,hw,0,22) sL.Position=UDim2.new(0,4,0,y) sL.BackgroundColor3=Color3.fromRGB(40,40,48) sL.BorderSizePixel=0 sL.Font=Enum.Font.SourceSansBold sL.TextSize=10 sL.TextColor3=Color3.new(1,1,1) sL.Text="Скорость: 16" crn(sL,6)
local sB=Instance.new("TextBox",p1) sB.Size=UDim2.new(0,hw,0,22) sB.Position=UDim2.new(0,4+hw+4,0,y) sB.BackgroundColor3=Color3.fromRGB(45,45,52) sB.BorderSizePixel=0 sB.PlaceholderText="12-500" sB.ClearTextOnFocus=false sB.Font=Enum.Font.SourceSans sB.TextSize=10 sB.TextColor3=Color3.new(1,1,1) crn(sB,6) y+=25
sB.FocusLost:Connect(function() local v=tonumber(sB.Text) if v then ws=math.clamp(math.floor(v),12,500) sL.Text="Скорость: "..ws sB.Text="" end end)
local jL=Instance.new("TextLabel",p1) jL.Size=UDim2.new(0,hw,0,22) jL.Position=UDim2.new(0,4,0,y) jL.BackgroundColor3=Color3.fromRGB(40,40,48) jL.BorderSizePixel=0 jL.Font=Enum.Font.SourceSansBold jL.TextSize=10 jL.TextColor3=Color3.new(1,1,1) jL.Text="Прыжок: 50" crn(jL,6)
local jB=Instance.new("TextBox",p1) jB.Size=UDim2.new(0,hw,0,22) jB.Position=UDim2.new(0,4+hw+4,0,y) jB.BackgroundColor3=Color3.fromRGB(45,45,52) jB.BorderSizePixel=0 jB.PlaceholderText="50-500" jB.ClearTextOnFocus=false jB.Font=Enum.Font.SourceSans jB.TextSize=10 jB.TextColor3=Color3.new(1,1,1) crn(jB,6)
jB.FocusLost:Connect(function() local v=tonumber(jB.Text) if v then jp=math.clamp(math.floor(v),50,500) jL.Text="Прыжок: "..jp jB.Text="" end end)
bind(bGod,function() god=not god bGod.Text="Бессмертие: "..(god and "ВКЛ" or "ВЫКЛ") st(bGod,god) end)
bind(bNoc,function() setNoc(not noc) bNoc.Text="Ноуклип: "..(noc and "ВКЛ" or "ВЫКЛ") st(bNoc,noc) end)
bind(bFly,function() setFly(not fly) bFly.Text="Полёт: "..(fly and "ВКЛ" or "ВЫКЛ") st(bFly,fly) end)
bind(bInv,function() setInv(not invis) bInv.Text="Невидимость: "..(invis and "ВКЛ" or "ВЫКЛ") st(bInv,invis) end)
bind(bFire,function() setFire(not fire) bFire.Text="Огонь сзади: "..(fire and "ВКЛ" or "ВЫКЛ") st(bFire,fire) end)
bind(bFpsB,function() setFpsB(not fpsOn) bFpsB.Text="Буст ФПС: "..(fpsOn and "ВКЛ" or "ВЫКЛ") st(bFpsB,fpsOn) end)
bind(bHam,function() hammer=not hammer if hammer then makeHammer() bHam.Text="Бан Хаммер: ПОЛУЧЕН (клик в радиусе 30)" st(bHam,true) else bHam.Text="Бан Хаммер: НЕ ПОЛУЧЕН" st(bHam,false) end end)
-- ВКЛАДКА 2
local y2=6
local bCr=btn(p2,"Крестный прицел: ВЫКЛ",4,y2,CW-8,22) y2+=25
local bAi=btn(p2,"Аим бот: ВЫКЛ",4,y2,hw,22) local bTr=btn(p2,"Триггер бот: ВЫКЛ",4+hw+4,y2,hw,22) y2+=25
local bEs=btn(p2,"ESP (красный): ВЫКЛ",4,y2,CW-8,22) y2+=25
local bWb=btn(p2,"Стрелять сквозь стены: ВЫКЛ",4,y2,CW-8,22) y2+=25
local bAm=btn(p2,"Беск. патроны: ВЫКЛ",4,y2,CW-8,22)
bind(bCr,function() setCross(not cross) bCr.Text="Крестный прицел: "..(cross and "ВКЛ" or "ВЫКЛ") st(bCr,cross) end)
bind(bAi,function() aim=not aim bAi.Text="Аим бот: "..(aim and "ВКЛ" or "ВЫКЛ") st(bAi,aim) end)
bind(bTr,function() trig=not trig bTr.Text="Триггер бот: "..(trig and "ВКЛ" or "ВЫКЛ") st(bTr,trig) end)
bind(bEs,function() esp=not esp bEs.Text="ESP: "..(esp and "ВКЛ" or "ВЫКЛ") st(bEs,esp) updESP() end)
bind(bWb,function() wb=not wb bWb.Text="Стрелять сквозь стены: "..(wb and "ВКЛ" or "ВЫКЛ") st(bWb,wb) end)
bind(bAm,function() ammo=not ammo bAm.Text="Беск. патроны: "..(ammo and "ВКЛ" or "ВЫКЛ") st(bAm,ammo) end)
-- ВКЛАДКА 3
local y3=6
local bTc=btn(p3,"ТП по прицелу",4,y3,CW-8,22) y3+=25
local bTa=btn(p3,"Телепортировать всех ко мне",4,y3,CW-8,22) y3+=25
local bKa=btn(p3,"Убить всех",4,y3,CW-8,22) y3+=25
local bSl=btn(p3,"Замедлить всех до 5",4,y3,CW-8,22) y3+=25
local bLv=btn(p3,"Выйти с сервера",4,y3,CW-8,22)
bind(bTc,tpcursor) bind(bTa,tpall) bind(bKa,killall) bind(bSl,slowall) bind(bLv,function() pcall(function() lp:Kick("Выход через меню") end) end)
-- ШЕСТЕРЁНКА
gp=Instance.new("Frame",mg) gp.Size=UDim2.new(0,140,0,82) gp.Position=UDim2.new(0,MW+16,0,35) gp.BackgroundColor3=Color3.fromRGB(24,24,30) gp.BorderSizePixel=0 gp.Visible=false crn(gp,8) drag(gp)
local gT=Instance.new("TextLabel",gp) gT.Size=UDim2.new(1,0,0,18) gT.Position=UDim2.new(0,6,0,2) gT.BackgroundTransparency=1 gT.Font=Enum.Font.SourceSansBold gT.TextSize=12 gT.TextColor3=Color3.new(1,1,1) gT.Text="Настройки"
local bFp=btn(gp,"ФПС/Пинг: ВЫКЛ",4,22,132,22) local bAk=btn(gp,"Антикик: ВЫКЛ",4,48,132,22)
gb.Activated:Connect(function() gp.Visible=not gp.Visible end)
local ib=Instance.new("Frame",mg) ib.Size=UDim2.new(0,135,0,24) ib.Position=UDim2.new(1,-145,0,10) ib.BackgroundColor3=Color3.fromRGB(18,18,22) ib.BackgroundTransparency=.2 ib.BorderSizePixel=0 ib.Visible=false crn(ib,7) drag(ib)
local iL=Instance.new("TextLabel",ib) iL.Size=UDim2.new(1,-6,1,-2) iL.Position=UDim2.new(0,3,0,1) iL.BackgroundTransparency=1 iL.Text="FPS: -- | Ping: -- ms" iL.Font=Enum.Font.SourceSansBold iL.TextSize=12 iL.TextColor3=Color3.new(1,1,1)
local fpOn=false
task.spawn(function() while true do task.wait(.5) if fpOn then iL.Text="FPS: "..fps.." | Ping: "..ping().." ms" end end end)
bind(bFp,function() fpOn=not fpOn bFp.Text="ФПС/Пинг: "..(fpOn and "ВКЛ" or "ВЫКЛ") st(bFp,fpOn) ib.Visible=fpOn end)
bind(bAk,function() ak=not ak bAk.Text="Антикик: "..(ak and "ВКЛ" or "ВЫКЛ") st(bAk,ak) if ak then instAK() end end)
-- РЕСПАВН
lp.CharacterAdded:Connect(function(ch) ch:WaitForChild("HumanoidRootPart",5) task.wait(.2) if noc then for _,p in ipairs(ch:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false end end end if fire then fireEm=nil task.wait(.1) setFire(true) end if fly then fVel,fForce,fGyro=nil,nil,nil setFly(true) end end)
U.InputBegan:Connect(function(i,g) if g then return end if not accepted then return end if i.KeyCode==Enum.KeyCode.RightControl then if open then hide() else show() end end end)
sel("player")
if accepted then blur.Enabled=false ps:Destroy() show() end
print("[SOFT3] Загружен. Ключ: САНТА_123.")
