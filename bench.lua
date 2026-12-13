--!nocheck
-- bench.lua — single file, paste-and-run
local Players=game:GetService("Players")
local RS=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local WS=game:GetService("Workspace")
local HS=game:GetService("HttpService")
local TS=game:GetService("TweenService")
local VIM=game:GetService("VirtualInputManager")

local LP=Players.LocalPlayer
local CAM=WS.CurrentCamera
WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function() CAM=WS.CurrentCamera or CAM end)

local FL,CLEAN={},{}
local function add(fn) CLEAN[#CLEAN+1]=fn end

local T={bg=Color3.fromRGB(16,16,19),pan=Color3.fromRGB(22,22,26),line=Color3.fromRGB(38,38,44),
	acc=Color3.fromRGB(122,255,181),txt=Color3.fromRGB(232,232,237),sub=Color3.fromRGB(136,136,146),
	off=Color3.fromRGB(64,64,72),fn=Enum.Font.GothamMedium,fb=Enum.Font.GothamBold}

local function mk(c,p,par) local o=Instance.new(c) for k,v in pairs(p or {}) do o[k]=v end if par then o.Parent=par end return o end
local function corner(r,p) mk("UICorner",{CornerRadius=UDim.new(0,r)},p) end
local function tw(o,p) TS:Create(o,TweenInfo.new(0.12),p):Play() end

local holder=LP:WaitForChild("PlayerGui")
if typeof(gethui)=="function" then local ok,h=pcall(gethui) if ok and h then holder=h end end

local GUI=mk("ScreenGui",{Name="b_"..math.random(100000,999999),ResetOnSpawn=false,
	IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=900},holder)

local WIN=mk("Frame",{Size=UDim2.fromOffset(540,368),Position=UDim2.fromScale(0.5,0.5),
	AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=T.bg,BorderSizePixel=0,Active=true},GUI)
corner(9,WIN); mk("UIStroke",{Color=T.line,Thickness=1},WIN)

local BAR=mk("Frame",{Size=UDim2.new(1,0,0,34),BackgroundColor3=T.pan,BorderSizePixel=0},WIN); corner(9,BAR)
mk("TextLabel",{Text="bench",Font=T.fb,TextSize=12,TextColor3=T.txt,BackgroundTransparency=1,
	TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,14,0,0),Size=UDim2.new(1,-40,1,0)},BAR)
local XB=mk("TextButton",{Text="x",Font=T.fb,TextSize=13,TextColor3=T.sub,BackgroundTransparency=1,
	Size=UDim2.fromOffset(30,34),Position=UDim2.new(1,-34,0,0)},BAR)
XB.MouseButton1Click:Connect(function() GUI.Enabled=false end)

do
	local drag,sp,st
	BAR.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			drag,st,sp=true,i.Position,WIN.Position
			i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then drag=false end end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not drag then return end
		if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then
			local d=i.Position-st
			WIN.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
		end
	end)
end

local RAIL=mk("Frame",{Size=UDim2.new(0,128,1,-34),Position=UDim2.new(0,0,0,34),
	BackgroundColor3=T.pan,BorderSizePixel=0},WIN)
mk("UIListLayout",{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},RAIL)
mk("UIPadding",{PaddingTop=UDim.new(0,9),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)},RAIL)
local BODY=mk("Frame",{Size=UDim2.new(1,-128,1,-34),Position=UDim2.new(0,128,0,34),
	BackgroundColor3=T.bg,BorderSizePixel=0},WIN)

local PAGES={}
local function page(name)
	local pg=mk("ScrollingFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,
		CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=2,
		ScrollBarImageColor3=T.off,Visible=false},BODY)
	mk("UIPadding",{PaddingTop=UDim.new(0,12),PaddingLeft=UDim.new(0,14),
		PaddingRight=UDim.new(0,14),PaddingBottom=UDim.new(0,14)},pg)
	mk("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},pg)
	local btn=mk("TextButton",{Text=name,Font=T.fn,TextSize=12,TextColor3=T.sub,BackgroundColor3=T.bg,
		BorderSizePixel=0,Size=UDim2.new(1,0,0,28),AutoButtonColor=false,
		TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=#PAGES+1},RAIL)
	mk("UIPadding",{PaddingLeft=UDim.new(0,10)},btn); corner(6,btn)
	PAGES[#PAGES+1]={b=btn,p=pg}
	if #PAGES==1 then btn.TextColor3=T.txt; btn.BackgroundColor3=T.pan; pg.Visible=true end
	btn.MouseButton1Click:Connect(function()
		for _,e in ipairs(PAGES) do e.p.Visible=false; e.b.TextColor3=T.sub; e.b.BackgroundColor3=T.bg end
		pg.Visible=true; btn.TextColor3=T.txt; btn.BackgroundColor3=T.pan
	end)
	return pg
end

local function sect(p,txt) mk("TextLabel",{Text=string.upper(txt),Font=T.fb,TextSize=10,TextColor3=T.off,
	BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,Size=UDim2.new(1,-28,0,16)},p) end

local function toggle(p,flag,title,def)
	local row=mk("Frame",{Size=UDim2.new(1,-28,0,32),BackgroundColor3=T.pan,BorderSizePixel=0},p); corner(6,row)
	mk("TextLabel",{Text=title,Font=T.fn,TextSize=12,TextColor3=T.txt,BackgroundTransparency=1,
		TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,10,0,0),Size=UDim2.new(1,-60,1,0)},row)
	local pill=mk("Frame",{Size=UDim2.fromOffset(26,14),Position=UDim2.new(1,-36,0.5,0),
		AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=T.off,BorderSizePixel=0},row); corner(7,pill)
	local knob=mk("Frame",{Size=UDim2.fromOffset(10,10),Position=UDim2.new(0,2,0.5,0),
		AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=T.txt,BorderSizePixel=0},pill); corner(5,knob)
	local v=def==true; FL[flag]=v
	local function paint()
		tw(pill,{BackgroundColor3=v and T.acc or T.off})
		tw(knob,{Position=UDim2.new(0,v and 14 or 2,0.5,0)})
	end
	paint()
	mk("TextButton",{Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)},row)
		.MouseButton1Click:Connect(function() v=not v; FL[flag]=v; paint() end)
end

local function slider(p,flag,title,min,max,def)
	local row=mk("Frame",{Size=UDim2.new(1,-28,0,42),BackgroundColor3=T.pan,BorderSizePixel=0},p); corner(6,row)
	mk("TextLabel",{Text=title,Font=T.fn,TextSize=12,TextColor3=T.txt,BackgroundTransparency=1,
		TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,10,0,4),Size=UDim2.new(1,-70,0,15)},row)
	local out=mk("TextLabel",{Text=tostring(def),Font=T.fn,TextSize=11,TextColor3=T.sub,
		BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Right,
		Position=UDim2.new(0,10,0,4),Size=UDim2.new(1,-20,0,15)},row)
	local trk=mk("Frame",{Size=UDim2.new(1,-20,0,3),Position=UDim2.new(0,10,0,30),
		BackgroundColor3=T.off,BorderSizePixel=0},row); corner(2,trk)
	local fil=mk("Frame",{Size=UDim2.new((def-min)/(max-min),0,1,0),BackgroundColor3=T.acc,
		BorderSizePixel=0},trk); corner(2,fil)
	FL[flag]=def
	local function set(x)
		local rel=math.clamp((x-trk.AbsolutePosition.X)/math.max(trk.AbsoluteSize.X,1),0,1)
		local val=math.floor(min+(max-min)*rel+0.5)
		FL[flag]=val; out.Text=tostring(val)
		fil.Size=UDim2.new((val-min)/(max-min),0,1,0)
	end
	local hit=mk("TextButton",{Text="",BackgroundTransparency=1,Size=UDim2.new(1,0,0,26),
		Position=UDim2.new(0,0,0,16)},row)
	hit.MouseButton1Down:Connect(function() set(UIS:GetMouseLocation().X) end)
	hit.MouseButton1Click:Connect(function() set(UIS:GetMouseLocation().X) end)
end

local CAPTURE
local function keybind(p,flag,title,def)
	local row=mk("Frame",{Size=UDim2.new(1,-28,0,32),BackgroundColor3=T.pan,BorderSizePixel=0},p); corner(6,row)
	mk("TextLabel",{Text=title,Font=T.fn,TextSize=12,TextColor3=T.txt,BackgroundTransparency=1,
		TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,10,0,0),Size=UDim2.new(1,-110,1,0)},row)
	local b=mk("TextButton",{Text=def.Name,Font=T.fn,TextSize=11,TextColor3=T.sub,BackgroundColor3=T.bg,
		BorderSizePixel=0,AutoButtonColor=false,Size=UDim2.fromOffset(64,22),
		Position=UDim2.new(1,-74,0.5,0),AnchorPoint=Vector2.new(0,0.5)},row); corner(5,b)
	FL[flag]=def
	b.MouseButton1Click:Connect(function() CAPTURE={f=flag,b=b}; b.Text="..." end)
end

local function button(p,title,cb)
	local row=mk("Frame",{Size=UDim2.new(1,-28,0,28),BackgroundColor3=T.pan,BorderSizePixel=0},p); corner(6,row)
	local b=mk("TextButton",{Text=title,Font=T.fn,TextSize=12,TextColor3=T.txt,BackgroundColor3=T.pan,
		BorderSizePixel=0,AutoButtonColor=false,Size=UDim2.fromScale(1,1)},row); corner(6,b)
	b.MouseButton1Click:Connect(function() task.spawn(cb) end)
end

local TOAST=mk("Frame",{Size=UDim2.fromOffset(200,28),Position=UDim2.new(1,-18,1,-18),
	AnchorPoint=Vector2.new(1,1),BackgroundColor3=T.pan,BorderSizePixel=0,Visible=false},GUI)
corner(6,TOAST); mk("UIStroke",{Color=T.line,Thickness=1},TOAST)
local TL=mk("TextLabel",{Text="",Font=T.fn,TextSize=11,TextColor3=T.txt,BackgroundTransparency=1,
	Size=UDim2.new(1,-16,1,0),Position=UDim2.new(0,8,0,0),TextXAlignment=Enum.TextXAlignment.Left},TOAST)
local function notify(t)
	TL.Text=t; TOAST.Visible=true; TOAST.BackgroundTransparency=0; TL.TextTransparency=0
	task.delay(2,function()
		tw(TOAST,{BackgroundTransparency=1}); tw(TL,{TextTransparency=1})
		task.wait(0.15); TOAST.Visible=false
	end)
end

local PA=page("aim")
sect(PA,"solver")
toggle(PA,"aim_on","enable",false)
keybind(PA,"aim_key","hold key",Enum.KeyCode.E)
slider(PA,"aim_fov","fov px",20,500,110)
slider(PA,"aim_gain","pull strength",5,100,55)
slider(PA,"aim_range","range",50,800,400)
toggle(PA,"aim_walls","line of sight",true)
toggle(PA,"aim_team","team check",true)
toggle(PA,"aim_hear","auto fire on target",false)
sect(PA,"silent")
toggle(PA,"sil_n","silent aim",false)
sect(PA,"trigger")
toggle(PA,"trig","triggerbot",false)
slider(PA,"trig_d","delay ms",0,400,55)
slider(PA,"trig_r","radius px",1,40,4)

local PV=page("visuals")
sect(PV,"players")
toggle(PV,"esp","esp",false)
toggle(PV,"esp_box","boxes",true)
toggle(PV,"esp_name","names",true)
toggle(PV,"esp_team","team check",true)
slider(PV,"esp_r","range",50,1000,500)
sect(PV,"hud")
toggle(PV,"ring","fov ring",true)

local PM=page("misc")
sect(PM,"client")
toggle(PM,"third","third person",false)
slider(PM,"fps","fps cap",30,360,240)
sect(PM,"session")
button(PM,"save",function() if typeof(writefile)=="function" then
	local o={} for k,v in pairs(FL) do o[k]=typeof(v)=="EnumItem" and v.Name or v end
	pcall(writefile,"bench.json",HS:JSONEncode(o)) notify("saved") end end)
button(PM,"unload",function() GUI:Destroy()
	for _,fn in ipairs(CLEAN) do pcall(fn) end
	for _,n in ipairs({"b_aim","b_trig","b_esp","b_ring","b_fps"}) do pcall(function() RS:UnbindFromRenderStep(n) end) end
	local r=getgenv().BenchRing; if r then pcall(function() r:Remove() end) end
	getgenv().Bench={} end)

-- core
local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude; rp.IgnoreWater=true

local function alive(plr)
	local ch=plr.Character
	local hu=ch and ch:FindFirstChildOfClass("Humanoid")
	if ch and hu and hu.Health>0 then return ch,hu end
end
local function team(plr) return FL.aim_team and plr.Team~=nil and plr.Team==LP.Team end

local function pick(ch,head)
	local a=head and ch:FindFirstChild("Head") or ch:FindFirstChild("UpperTorso")
	return a or ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
end

local function target(head)
	local o=CAM.CFrame.Position
	local vp=CAM.ViewportSize; local cx,cy=vp.X*0.5,vp.Y*0.5
	local best,bd
	for _,pl in ipairs(Players:GetPlayers()) do
		if pl~=LP and not team(pl) then
			local ch=alive(pl)
			local pt=ch and pick(ch,head)
			if pt then
				local w=pt.Position+Vector3.new(0,-0.1,0)
				if (o-w).Magnitude<=FL.aim_range then
					local sp,vis=CAM:WorldToViewportPoint(w)
					if vis and sp.Z>0 then
						local d=math.sqrt((sp.X-cx)^2+(sp.Y-cy)^2)
						if d<=FL.aim_fov and (not best or d<bd) then
							if not FL.aim_walls then best,bd=w,d
							else
								rp.FilterDescendantsInstances={LP.Character,ch}
								if WS:Raycast(o,w-o,rp)==nil then best,bd=w,d end
							end
						end
					end
				end
			end
		end
	end
	return best
end

local held=false
local function fire()
	if typeof(mouse1click)=="function" then pcall(mouse1click) return end
	local vp=CAM.ViewportSize
	pcall(function()
		VIM:SendMouseButtonEvent(vp.X*0.5,vp.Y*0.5,0,true,game,1)
		VIM:SendMouseButtonEvent(vp.X*0.5,vp.Y*0.5,0,false,game,1)
	end)
end

RS:BindToRenderStep("b_aim",Enum.RenderPriority.Camera.Value+1,function()
	if not FL.aim_on or not held then return end
	local w=target(true)
	if not w then return end
	local vp=CAM.ViewportSize
	local sp=CAM:WorldToViewportPoint(w)
	local dx,dy=sp.X-vp.X*0.5,sp.Y-vp.Y*0.5
	local s=math.clamp(FL.aim_gain/100,0.05,1)
	dx,dy=dx*s,dy*s
	local m=math.sqrt(dx*dx+dy*dy)
	if m>26 then dx,dy=dx/m*26,dy/m*26 end
	if m>=1.5 then
		if typeof(mousemoverel)=="function" then mousemoverel(dx,dy)
		elseif typeof(mousemoveabs)=="function" then
			local c=UIS:GetMouseLocation(); mousemoveabs(c.X+dx,c.Y+dy)
		end
	end
	if FL.aim_hear and m<7 then fire() end
end)
add(function() RS:UnbindFromRenderStep("b_aim") end)

-- silent
if typeof(hookmetamethod)=="function" then
	local old
	local ok=pcall(function()
		old=hookmetamethod(game,"__namecall",function(self,...)
			if getnamecallmethod()=="FireServer" and FL.sil_n then
				local w=target(true)
				if w then
					local args=table.pack(...)
					for i=1,args.n do
						local v=args[i]
						if typeof(v)=="Vector3" and v.Magnitude>0 then
							local u=v.Unit
							if u:Dot(CAM.CFrame.LookVector)>0.5 then
								args[i]=(w-CAM.CFrame.Position).Unit
							end
						elseif typeof(v)=="Instance" and v:IsA("BasePart") then
							local md=v:FindFirstAncestorOfClass("Model")
							if md and Players:GetPlayerFromCharacter(md) and md~=LP.Character then
								local pt=pick(md,true)
								if pt then args[i]=pt end
							end
						end
					end
					return old(self,table.unpack(args,1,args.n))
				end
			end
			return old(self,...)
		end)
	end)
	if ok then add(function() pcall(function() hookmetamethod(game,"__namecall",old) end) end) end
end

-- trigger
local lastTrig=0
RS:BindToRenderStep("b_trig",Enum.RenderPriority.Camera.Value+2,function()
	if not FL.trig then return end
	if (os.clock()-lastTrig)*1000<FL.trig_d then return end
	local vp=CAM.ViewportSize
	local ray=CAM:ViewportPointToRay(vp.X*0.5+(math.random()-0.5)*FL.trig_r,
		vp.Y*0.5+(math.random()-0.5)*FL.trig_r)
	rp.FilterDescendantsInstances={LP.Character}
	local h=WS:Raycast(ray.Origin,ray.Direction*900,rp)
	if not h then return end
	local md=h.Instance:FindFirstAncestorOfClass("Model")
	local pl=md and Players:GetPlayerFromCharacter(md)
	if pl and pl~=LP and not team(pl) and alive(pl) then
		lastTrig=os.clock(); fire()
	end
end)
add(function() RS:UnbindFromRenderStep("b_trig") end)

-- ring
if Drawing then
	local ring=Drawing.new("Circle")
	ring.Thickness=1; ring.Color=T.acc; ring.Filled=false; ring.Transparency=0.55; ring.Visible=false
	getgenv().BenchRing=ring
	RS:BindToRenderStep("b_ring",Enum.RenderPriority.Camera.Value,function()
		local vp=CAM.ViewportSize
		ring.Visible=FL.ring and FL.aim_on
		ring.Radius=FL.aim_fov
		ring.Position=Vector2.new(vp.X*0.5,vp.Y*0.5)
	end)
	add(function() RS:UnbindFromRenderStep("b_ring"); pcall(function() ring:Remove() end) end)
end

-- esp
local EC={}
RS:BindToRenderStep("b_esp",Enum.RenderPriority.Camera.Value+3,function()
	if not FL.esp then
		for _,o in pairs(EC) do for _,d in pairs(o) do d.Visible=false end end
		return
	end
	local seen={}
	for _,pl in ipairs(Players:GetPlayers()) do
		if pl~=LP and not (FL.esp_team and pl.Team~=nil and pl.Team==LP.Team) then
			local ch=alive(pl); local hd=ch and ch:FindFirstChild("Head"); local rt=ch and ch:FindFirstChild("HumanoidRootPart")
			if hd and rt then
				local dist=(CAM.CFrame.Position-hd.Position).Magnitude
				if dist<=FL.esp_r then
					local a,va=CAM:WorldToViewportPoint(hd.Position+Vector3.new(0,0.6,0))
					local b,vb=CAM:WorldToViewportPoint(rt.Position-Vector3.new(0,2.6,0))
					if va and vb and a.Z>0 then
						seen[pl]=true
						local o=EC[pl]
						if not o then
							o={box=Drawing.new("Square"),nm=Drawing.new("Text")}
							o.box.Thickness=1; o.box.Filled=false; o.box.Color=T.acc
							o.nm.Size=13; o.nm.Center=true; o.nm.Outline=true; o.nm.Color=T.txt
							EC[pl]=o
						end
						local h=math.max(b.Y-a.Y,8); local w=h*0.48
						o.box.Visible=FL.esp_box
						o.box.Size=Vector2.new(w,h)
						o.box.Position=Vector2.new(a.X-w*0.5,a.Y)
						o.nm.Visible=FL.esp_name
						o.nm.Text=string.format("%s [%d]",pl.Name,math.floor(dist))
						o.nm.Position=Vector2.new(a.X,a.Y-16)
					end
				end
			end
		end
	end
	for pl,o in pairs(EC) do if not seen[pl] then for _,d in pairs(o) do d.Visible=false end end end
end)
add(function()
	RS:UnbindFromRenderStep("b_esp")
	for _,o in pairs(EC) do for _,d in pairs(o) do pcall(function() d:Remove() end) end end
end)

-- misc
task.spawn(function()
	while task.wait(2) do
		if typeof(setfpscap)=="function" then pcall(setfpscap,FL.fps) end
		if FL.third then
			pcall(function()
				LP.CameraMode=Enum.CameraMode.Classic
				LP.CameraMinZoomDistance=9; LP.CameraMaxZoomDistance=14
			end)
		end
	end
end)

UIS.InputBegan:Connect(function(i,gp)
	if CAPTURE then
		FL[CAPTURE.f]=i.KeyCode; CAPTURE.b.Text=i.KeyCode.Name; CAPTURE=nil; return
	end
	if gp then return end
	if i.KeyCode==FL.aim_key then held=true end
	if i.KeyCode==Enum.KeyCode.RightShift then GUI.Enabled=not GUI.Enabled end
end)
UIS.InputEnded:Connect(function(i) if i.KeyCode==FL.aim_key then held=false end end)

notify("bench loaded")
