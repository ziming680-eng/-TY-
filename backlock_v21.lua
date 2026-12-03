local __G = (type(getfenv) == "function" and getfenv(0)) or _G
local __BL = setmetatable({}, {__index = __G})
if type(setfenv) == "function" then setfenv(1, __BL) end

Players    = game:GetService("Players")
RunService = game:GetService("RunService")
UIS        = game:GetService("UserInputService")
LP         = Players.LocalPlayer
PlayerGui  = LP:WaitForChild("PlayerGui")


function alive()
	return gui ~= nil and gui.Parent ~= nil
end

function purgeSoulRings()
	for _, o in ipairs(workspace:GetChildren()) do
		if o.Name == "SoulRing" or o.Name == "BackLockDraw" then
			pcall(function() o:Destroy() end)
		end
	end
end

do
	local old = PlayerGui:FindFirstChild("BackLockPanel")
	if old then pcall(function() old:Destroy() end) end
end
purgeSoulRings()

DEFAULTS = {
	Distance       = 3.5,
	Range          = 10,
	Interval       = 0.18,
	TeleportSpeed  = 120,
	HueSpeed       = 0.12,
	RingHeight     = 0.12,
	RingAlpha      = 0.55,
	ShowRing       = true,
	UseDisplayName = false,
	IgnoreRange    = false,
	AimRadius      = 120,
	AimSmooth      = 0.2,
	AimDist        = 200,
	AimSpeed       = 12,
	CrossSize      = 1,
	CrossThick     = 1.5,
	CrossLen       = 6,
	FlySpeed       = 50,
}
Config = {}
for k, v in pairs(DEFAULTS) do Config[k] = v end

BASE_W, BASE_H = 470, 330

ACCENT = Color3.fromRGB(0, 200, 255)
C = {
	BG    = Color3.fromRGB(14, 18, 26),
	PANEL = Color3.fromRGB(23, 29, 41),
	ROW   = Color3.fromRGB(32, 41, 58),
	LINE  = Color3.fromRGB(52, 66, 90),
	TXT   = Color3.fromRGB(228, 236, 248),
	DIM   = Color3.fromRGB(132, 148, 172),
}

State = {
	Master       = false,
	Outfit       = false,
	OutfitOpen   = false,
	OutfitLocked = true,
	Target       = nil,
	Locked       = nil,
	Hue          = 0,
	KeepReopen   = false,
	NoFallDamage = true,
	AntiFling    = true,
	DrawInit     = false,
	DrawHL       = false,
	DrawRay      = false,
	DrawName     = false,
	DrawDispName = false,
	DrawTeam     = false,
	Aim          = false,
	AimMode      = "cross",
	AimTouch     = false,
	AimTouchPos  = nil,
	AimHolding   = false,
	AimTarget    = nil,
	AimRec       = nil,
	AimCamCF     = nil,
	AimCamDist   = nil,
	AimCamLift   = nil,
	AimPart      = "body",
	AimCurR      = 120,
	Fly          = false,
	FlyVert      = false,
	FlyAdvY      = 0,
	FlyJoyPos    = nil,
	AimCover     = false,
}

SEGMENTS   = 32
ringParts  = {}
ringFolder = nil
destroyRing = function() end
resizing  = false
scale     = 1
folded    = false

function active() return State.Master and State.Outfit end
function char() return LP.Character end
function hrp()
	local c = char()
	return c and c:FindFirstChild("HumanoidRootPart")
end
function targetHrp(p)
	local c = p and p.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

function corner(p, r)
	local u = Instance.new("UICorner")
	u.CornerRadius = UDim.new(0, r or 6)
	u.Parent = p
	return u
end
function stroke(p, col)
	local u = Instance.new("UIStroke")
	u.Color = col or C.LINE
	u.Thickness = 1
	u.Parent = p
	return u
end
function pad(p, l, r, t, b)
	local u = Instance.new("UIPadding")
	u.PaddingLeft   = UDim.new(0, l or 6)
	u.PaddingRight  = UDim.new(0, r or 6)
	u.PaddingTop    = UDim.new(0, t or 6)
	u.PaddingBottom = UDim.new(0, b or 6)
	u.Parent = p
end

function label(parent, text, h, size, dim)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, 0, 0, h or 18)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.Gotham
	t.TextSize = size or 10
	t.TextColor3 = dim and C.DIM or C.TXT
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.Text = text
	t.Parent = parent
	return t
end

function caption(parent, text)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 16)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 2, 0, 11)
	bar.Position = UDim2.new(0, 0, 0, 2)
	bar.BackgroundColor3 = ACCENT
	corner(bar, 1)
	bar.Parent = f
	local t = label(f, "  " .. text, 16, 9, true)
	t.TextColor3 = ACCENT
	t.Font = Enum.Font.GothamBold
	return f
end

function button(parent, text, size, bg)
	local b = Instance.new("TextButton")
	b.Size = size or UDim2.new(1, 0, 0, 26)
	b.BackgroundColor3 = bg or C.ROW
	b.TextColor3 = C.TXT
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 10
	b.Text = text
	b.AutoButtonColor = true
	corner(b, 5)
	b.Parent = parent
	return b
end

function row(parent, h)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, h)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.Padding = UDim.new(0, 5)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = f
	return f
end

function group(parent)
	local g = Instance.new("Frame")
	g.BackgroundColor3 = C.BG
	corner(g, 7)
	pad(g, 7, 7, 6, 6)
	g.Parent = parent
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 5)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = g
	return g
end

function toggle(parent, text, default, cb)
	local b = button(parent, "○  " .. text, UDim2.new(1, 0, 0, 26), C.ROW)
	local on = default
	local function paint()
		b.Text = (on and "●  " or "○  ") .. text
		b.BackgroundColor3 = on and ACCENT or C.ROW
		b.TextColor3 = on and Color3.fromRGB(8, 16, 24) or C.TXT
	end
	local function set(v, fire)
		on = v
		paint()
		if fire and cb then cb(on) end
	end
	b.MouseButton1Click:Connect(function() set(not on, true) end)
	paint()
	return { Frame = b, Set = set, Get = function() return on end }
end

function slider(parent, cap, min, max, default, fmt, cb)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 38)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local head = row(f, 16)
	local t = label(head, cap, 16, 10, false)
	t.Size = UDim2.new(1, -72, 0, 16)

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, 66, 0, 18)
	box.BackgroundColor3 = C.BG
	box.TextColor3 = ACCENT
	box.Font = Enum.Font.GothamBold
	box.TextSize = 10
	box.TextXAlignment = Enum.TextXAlignment.Right
	box.ClearTextOnFocus = false
	box.ZIndex = 5
	corner(box, 4)
	box.Parent = head
	box.Focused:Connect(function()
		box.SelectionStart = 1
		box.CursorPosition = #box.Text + 1
	end)

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 2, 0, 20)
	track.Size = UDim2.new(1, -4, 0, 6)
	track.BackgroundColor3 = C.BG
	track.ZIndex = 1
	corner(track, 3)
	track.Parent = f
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0.5, 0, 1, 0)
	fill.BackgroundColor3 = ACCENT
	corner(fill, 3)
	fill.Parent = track

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, 0, 0, 24)
	hit.Position = UDim2.new(0, 0, 0, -8)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.ZIndex = 1
	hit.Parent = track

	local val = default
	local dragging = false
	local function apply(v, fire)
		val = math.clamp(tonumber(v) or val, min, max)
		box.Text = string.format(fmt or "%.2f", val)
		fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
		if fire and cb then cb(val) end
	end
	local function fromX(x)
		local r = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		apply(min + r * (max - min), true)
	end
	hit.MouseButton1Down:Connect(function()
		if resizing then return end
		dragging = true
		fromX(UIS:GetMouseLocation().X)
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and not resizing and i.UserInputType == Enum.UserInputType.MouseMovement then
			fromX(i.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)
	box.FocusLost:Connect(function() apply(box.Text, true) end)
	apply(default, false)
	return { Frame = f, Set = function(v) apply(v, true) end, Get = function() return val end }
end

function numberInput(parent, cap, default, cb)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 22)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local head = row(f, 18)
	local t = label(head, cap, 18, 10, false)
	t.Size = UDim2.new(1, -100, 0, 18)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, 96, 0, 18)
	box.BackgroundColor3 = C.BG
	box.TextColor3 = ACCENT
	box.Font = Enum.Font.GothamBold
	box.TextSize = 10
	box.TextXAlignment = Enum.TextXAlignment.Right
	box.PlaceholderText = "任意数值"
	box.ClearTextOnFocus = false
	box.ZIndex = 5
	corner(box, 4)
	stroke(box, ACCENT)
	box.Parent = head
	box.Focused:Connect(function()
		box.SelectionStart = 1
		box.CursorPosition = #box.Text + 1
	end)
	local val = default
	local function apply(v, fire)
		local n = tonumber(v)
		if not n then n = val end
		val = math.max(n, 0)
		box.Text = tostring(val)
		if fire and cb then cb(val) end
	end
	box.FocusLost:Connect(function() apply(box.Text, true) end)
	apply(default, false)
	return { Frame = f, Set = function(v) apply(v, true) end, Get = function() return val end }
end

gui = Instance.new("ScreenGui")
gui.Name = "BackLockPanel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 100
gui.Parent = PlayerGui

reopen = button(gui, "背", UDim2.new(0, 38, 0, 38), ACCENT)
reopen.AnchorPoint = Vector2.new(0.5, 0.5)
reopen.Position = UDim2.new(0.5, 0, 0.5, 0)
reopen.TextSize = 14
reopen.TextColor3 = Color3.fromRGB(8, 16, 24)
reopen.Visible = false
corner(reopen, 19)

main = Instance.new("Frame")
main.Size = UDim2.new(0, BASE_W, 0, BASE_H)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.Active = true
main.BackgroundColor3 = C.PANEL
corner(main, 10)
stroke(main)
main.Parent = gui

title = Instance.new("Frame")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = C.BG
title.Active = true
corner(title, 10)
title.Parent = main
tLabel = label(title, "  菜单", 30, 11)
tLabel.Size = UDim2.new(1, -60, 0, 30)
bFold = button(title, "—", UDim2.new(0, 26, 0, 22), C.ROW)
bFold.Position = UDim2.new(1, -56, 0, 4)
bClose = button(title, "×", UDim2.new(0, 26, 0, 22), C.ROW)
bClose.Position = UDim2.new(1, -30, 0, 4)
bClose.TextSize = 13

nav = Instance.new("Frame")
nav.Position = UDim2.new(0, 0, 0, 30)
nav.Size = UDim2.new(1, 0, 0, 28)
nav.BackgroundTransparency = 1
nav.Parent = main
bDraw = button(nav, "绘制", UDim2.new(0.25, -10, 0, 22), ACCENT)
bDraw.Position = UDim2.new(0, 6, 0, 3)
bDraw.TextColor3 = Color3.fromRGB(8, 16, 24)
bFunc = button(nav, "功能", UDim2.new(0.25, -10, 0, 22), C.ROW)
bFunc.Position = UDim2.new(0.25, 2, 0, 3)
bAim = button(nav, "辅描", UDim2.new(0.25, -10, 0, 22), C.ROW)
bAim.Position = UDim2.new(0.5, -2, 0, 3)
bSet = button(nav, "设置", UDim2.new(0.25, -10, 0, 22), C.ROW)
bSet.Position = UDim2.new(0.75, -6, 0, 3)

body = Instance.new("Frame")
body.Position = UDim2.new(0, 0, 0, 58)
body.Size = UDim2.new(1, 0, 1, -58)
body.BackgroundTransparency = 1
body.ClipsDescendants = true
body.Parent = main

ScrollCols = {}

function dualPage()
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Parent = body
	local function col(x)
		local s = Instance.new("ScrollingFrame")
		s.Position = UDim2.new(0, x, 0, 0)
		s.Size = UDim2.new(0, 100, 1, 0)
		s.BackgroundTransparency = 1
		s.ScrollBarThickness = 2
		s.ScrollBarImageColor3 = C.LINE
		s.BorderSizePixel = 0
		s.ClipsDescendants = true
		s.Parent = holder
		table.insert(ScrollCols, s)
		return s
	end
	local L = col(7)
	local R = col(120)
	return holder, L, R
end

hDraw, pDrawL, pDrawR = dualPage()
hFunc, pFuncL, pFuncR = dualPage()
hAim,  pAimL,  pAimR  = dualPage()
hSet,  pSetL,  pSetR  = dualPage()
hFunc.Visible = false
hAim.Visible = false
hSet.Visible = false

function switch(which)
	hDraw.Visible = which == "draw"
	hFunc.Visible = which == "func"
	hAim.Visible  = which == "aim"
	hSet.Visible  = which == "set"
	for _, s in ipairs(ScrollCols) do
		s.CanvasPosition = Vector2.new(0, 0)
	end
	bDraw.BackgroundColor3 = which == "draw" and ACCENT or C.ROW
	bDraw.TextColor3 = which == "draw" and Color3.fromRGB(8,16,24) or C.TXT
	bFunc.BackgroundColor3 = which == "func" and ACCENT or C.ROW
	bFunc.TextColor3 = which == "func" and Color3.fromRGB(8,16,24) or C.TXT
	bAim.BackgroundColor3  = which == "aim"  and ACCENT or C.ROW
	bAim.TextColor3  = which == "aim"  and Color3.fromRGB(8,16,24) or C.TXT
	bSet.BackgroundColor3  = which == "set"  and ACCENT or C.ROW
	bSet.TextColor3  = which == "set"  and Color3.fromRGB(8,16,24) or C.TXT
end
bDraw.MouseButton1Click:Connect(function() switch("draw") end)
bFunc.MouseButton1Click:Connect(function() switch("func") end)
bAim.MouseButton1Click:Connect(function() switch("aim") end)
bSet.MouseButton1Click:Connect(function() switch("set") end)

gMain     = group(pFuncL)
gTarget   = group(pFuncR)
gTune     = group(pSetL)
gFlags    = group(pSetR)
gDraw     = group(pDrawL)
gDrawTeam = group(pDrawR)
gAim      = group(pAimL)
gAimTeam  = group(pAimR)

caption(gMain, "主控")
r1 = row(gMain, 28)
tgMaster = toggle(r1, "锁定玩家背身", false, function(v)
	State.Master = v
	if not v then destroyRing(); State.Locked = nil end
end)
tgMaster.Frame.Size = UDim2.new(1, -62, 0, 26)
bQuick = button(r1, "快捷", UDim2.new(0, 58, 0, 26), C.ROW)

caption(gMain, "参数")
sDist  = slider(gMain, "贴背距离", 0.5, 20, Config.Distance, "%.1f", function(v) Config.Distance = v end)
sRange = slider(gMain, "魂环范围（半径）", 3, 80, Config.Range, "%.0f", function(v) Config.Range = v end)
nSpeed = numberInput(gMain, "瞬移速度", Config.TeleportSpeed,
	function(v) Config.TeleportSpeed = v end)

caption(gMain, "飞行")
bFly = button(gMain, "飞行", UDim2.new(1, 0, 0, 28), C.ROW)

caption(gTarget, "目标玩家")
tRow = row(gTarget, 96)
list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -62, 0, 96)
list.BackgroundColor3 = C.BG
list.ScrollBarThickness = 2
list.ScrollBarImageColor3 = C.LINE
list.BorderSizePixel = 0
list:SetAttribute("NoDrag", true)
corner(list, 5)
list.Parent = tRow
lList = Instance.new("UIListLayout")
lList.Padding = UDim.new(0, 2)
lList.SortOrder = Enum.SortOrder.LayoutOrder
lList.Parent = list
pad(list, 3, 3, 3, 3)
function resizeList()
	list.CanvasSize = UDim2.new(0, 0, 0, lList.AbsoluteContentSize.Y + 6)
end
lList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeList)
task.defer(resizeList)
bRefresh = button(tRow, "刷新\n玩家", UDim2.new(0, 56, 0, 96), C.ROW)
bRefresh.TextSize = 10

function pname(p)
	local ok, s = pcall(function()
		return Config.UseDisplayName and p.DisplayName or p.Name
	end)
	return ok and s or "?"
end
function refreshPlayers()
	for _, c in ipairs(list:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local function add(text, player)
		local b = button(list, text, UDim2.new(1, -6, 0, 22), C.ROW)
		b.TextXAlignment = Enum.TextXAlignment.Left
		local sel = (player == nil and State.Target == nil)
			or (player ~= nil and State.Target == player)
		if sel then
			b.BackgroundColor3 = ACCENT
			b.TextColor3 = Color3.fromRGB(8, 16, 24)
			b.Font = Enum.Font.GothamBold
		end
		b.MouseButton1Click:Connect(function()
			State.Target = player
			refreshPlayers()
		end)
	end
	add("无 · 自动选范围内最近", nil)
	local names = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then table.insert(names, p) end
	end
	table.sort(names, function(a, b) return pname(a):lower() < pname(b):lower() end)
	for _, p in ipairs(names) do add("●  " .. pname(p), p) end
end
bRefresh.MouseButton1Click:Connect(refreshPlayers)
Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(function(p)
	if State.Target == p then State.Target = nil end
	refreshPlayers()
end)
refreshPlayers()

caption(gTune, "运行调参")
sInt   = slider(gTune, "目标刷新间隔 (s)", 0.05, 1.5, Config.Interval, "%.2f", function(v) Config.Interval = v end)
sHue   = slider(gTune, "变色速度", 0.01, 1.0, Config.HueSpeed, "%.2f", function(v) Config.HueSpeed = v end)
sHigh  = slider(gTune, "魂环离地", -1, 3, Config.RingHeight, "%.2f", function(v) Config.RingHeight = v end)
sAlpha = slider(gTune, "魂环不透明度", 0.1, 1.0, Config.RingAlpha, "%.2f", function(v) Config.RingAlpha = v end)

caption(gFlags, "开关")

tgNoFall = toggle(gFlags, "删除坠落伤害", true, function(v)
	State.NoFallDamage = v
	setAntiFall(v)
end)

tgFling = toggle(gFlags, "防甩飞", true, function(v)
	State.AntiFling = v
	setAntiFling(v)
end)
tgRing = toggle(gFlags, "显示魂环", true, function(v) Config.ShowRing = v end)
tgName = toggle(gFlags, "列表用显示名 DisplayName", false, function(v)
	Config.UseDisplayName = v
	refreshPlayers()
end)
tgIgnore = toggle(gFlags, "锁定目标无视范围", false, function(v) Config.IgnoreRange = v end)
tgReopen = toggle(gFlags, "关闭后显示唤出球", false, function(v) State.KeepReopen = v end)
bReset = button(gFlags, "恢复默认配置", UDim2.new(1, 0, 0, 28), C.ROW)
bReset.MouseButton1Click:Connect(function()
	for k, v in pairs(DEFAULTS) do Config[k] = v end
	sInt.Set(DEFAULTS.Interval);    sHue.Set(DEFAULTS.HueSpeed)
	sHigh.Set(DEFAULTS.RingHeight); sAlpha.Set(DEFAULTS.RingAlpha)
	sDist.Set(DEFAULTS.Distance);   sRange.Set(DEFAULTS.Range)
	nSpeed.Set(DEFAULTS.TeleportSpeed)
	sAimR.Set(DEFAULTS.AimRadius); sAimS.Set(DEFAULTS.AimSmooth)
	sAimD.Set(DEFAULTS.AimDist);  sAimSpeed.Set(DEFAULTS.AimSpeed)
	sCrossSize.Set(DEFAULTS.CrossSize); sCrossThick.Set(DEFAULTS.CrossThick)
	sCrossLen.Set(DEFAULTS.CrossLen)
	nFlySpeed.Set(DEFAULTS.FlySpeed)
	updateCross()
	tgNoFall.Set(true, false); tgFling.Set(true, false); tgRing.Set(true, false)
	tgName.Set(false, false);  tgIgnore.Set(false, false)
	tgReopen.Set(false, false)
	tgDrawInit.Set(false, false); tgDrawHL.Set(false, false)
	tgDrawRay.Set(false, false);  tgDrawName.Set(false, false)
	tgDrawDispName.Set(false, false); tgDrawTeam.Set(false, false)
	tgAim.Set(false, false); tgAimTouch.Set(false, false); tgAimTeam.Set(false, false)
	tgAimCover.Set(false, false)
	tgFly.Set(false, false); tgFlyVert.Set(false, false)
	State.AimMode = "cross"
	State.AimPart = "body"
	paintMode()
	paintAimPart()
	State.NoFallDamage = true
	State.AntiFling = true
	State.KeepReopen = false
	State.DrawInit = false
	State.DrawHL = false
	State.DrawRay = false
	State.DrawName = false
	State.DrawDispName = false
	State.DrawTeam = false
	State.Aim = false
	State.AimTouch = false
	State.AimHolding = false
	State.AimTarget = nil
	State.AimRec = nil
	State.AimCamCF = nil
	State.AimCamDist = nil
	State.AimCamLift = nil
	State.AimCurR = DEFAULTS.AimRadius
	State.AimCover = false
	State.Fly = false
	State.FlyVert = false
	bFlySetPos.Visible = false
	State.FlyAdvY = 0
	joyKnobY = 0
	joyDragging = false
	aimRing.Visible = false
	crossHolder.Visible = false
	aimTouchDot.Visible = false
	aimSetLayer.Visible = false
	flyJoy.Visible = false
	flySetLayer.Visible = false
	flyWin.Visible = false
	clearDraw()
	setAntiFall(true)
	setAntiFling(true)
	refreshPlayers()
end)

bPurge = button(gFlags, "清除上次残骸", UDim2.new(1, 0, 0, 28), C.ROW)
bPurge.MouseButton1Click:Connect(function()
	purgeRemnants()
	bPurge.Text = "已清理"
	task.delay(1.2, function()
		if bPurge and bPurge.Parent then bPurge.Text = "清除上次残骸" end
	end)
end)

caption(gDraw, "初始优化")
tgDrawInit = toggle(gDraw, "初始优化", false, function(v)
	State.DrawInit = v
	if not v then clearDraw() end
end)
caption(gDraw, "绘制项")
tgDrawHL = toggle(gDraw, "高光", false, function(v) State.DrawHL = v end)
tgDrawRay = toggle(gDraw, "射线", false, function(v) State.DrawRay = v end)
tgDrawName = toggle(gDraw, "显示用户名", false, function(v) State.DrawName = v end)
tgDrawDispName = toggle(gDraw, "名字", false, function(v) State.DrawDispName = v end)

caption(gDrawTeam, "队伍")
tgDrawTeam = toggle(gDrawTeam, "队伍判定", false, function(v)
	State.DrawTeam = v
	if tgAimTeam then tgAimTeam.Set(v, false) end
end)

caption(gAim, "辅瞄")
tgAim = toggle(gAim, "开启辅瞄", false, function(v)
	State.Aim = v
	State.AimTarget = nil
	State.AimRec = nil
	State.AimCamCF = nil
	State.AimCamDist = nil
	State.AimCamLift = nil
	State.AimCurR = Config.AimRadius
	aimRing.Visible = v
	crossHolder.Visible = v
	aimTouchDot.Visible = State.AimTouch and v and State.AimTouchPos ~= nil
end)
tgAimTouch = toggle(gAim, "触摸功能", false, function(v)
	State.AimTouch = v
	State.AimHolding = false
	if v and not State.AimTouchPos then
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
		setTouchPos(vp and Vector2.new(vp.X * 0.78, vp.Y * 0.7) or Vector2.new(500, 400))
	end
	aimTouchDot.Visible = v and State.Aim and State.AimTouchPos ~= nil
end)
bAimTouchSet = button(gAim, "触摸设置", UDim2.new(1, 0, 0, 28), C.ROW)

caption(gAim, "锁定目标方式")
modeRow = row(gAim, 28)
bModeCross = button(modeRow, "准星", UDim2.new(0.5, -4, 0, 26), ACCENT)
bModeCross.TextColor3 = Color3.fromRGB(8, 16, 24)
bModeNear = button(modeRow, "最近玩家", UDim2.new(0.5, -4, 0, 26), C.ROW)
paintMode = function()
	local a = State.AimMode == "cross"
	bModeCross.BackgroundColor3 = a and ACCENT or C.ROW
	bModeCross.TextColor3 = a and Color3.fromRGB(8, 16, 24) or C.TXT
	bModeNear.BackgroundColor3 = (not a) and ACCENT or C.ROW
	bModeNear.TextColor3 = (not a) and Color3.fromRGB(8, 16, 24) or C.TXT
	State.AimTarget = nil
end
bModeCross.MouseButton1Click:Connect(function() State.AimMode = "cross"; paintMode() end)
bModeNear.MouseButton1Click:Connect(function() State.AimMode = "near"; paintMode() end)

caption(gAim, "锁定部位")
partRow = row(gAim, 28)
bAimPartHead = button(partRow, "头部", UDim2.new(0.5, -4, 0, 26), C.ROW)
bAimPartBody = button(partRow, "身体", UDim2.new(0.5, -4, 0, 26), ACCENT)
bAimPartBody.TextColor3 = Color3.fromRGB(8, 16, 24)
paintAimPart = function()
	local a = State.AimPart == "head"
	bAimPartHead.BackgroundColor3 = a and ACCENT or C.ROW
	bAimPartHead.TextColor3 = a and Color3.fromRGB(8, 16, 24) or C.TXT
	bAimPartBody.BackgroundColor3 = (not a) and ACCENT or C.ROW
	bAimPartBody.TextColor3 = (not a) and Color3.fromRGB(8, 16, 24) or C.TXT
	State.AimTarget = nil
end
bAimPartHead.MouseButton1Click:Connect(function() State.AimPart = "head"; paintAimPart() end)
bAimPartBody.MouseButton1Click:Connect(function() State.AimPart = "body"; paintAimPart() end)

caption(gAim, "参数")
sAimR = slider(gAim, "圈大小", 30, 400, Config.AimRadius, "%.0f", function(v) Config.AimRadius = v end)
sAimS = slider(gAim, "平滑度", 0.01, 1.0, Config.AimSmooth, "%.2f", function(v) Config.AimSmooth = v end)
sAimD = slider(gAim, "距离", 10, 1000, Config.AimDist, "%.0f", function(v) Config.AimDist = v end)
sAimSpeed = slider(gAim, "锁定速度", 1, 60, Config.AimSpeed, "%.0f", function(v) Config.AimSpeed = v end)

caption(gAimTeam, "队伍")
tgAimTeam = toggle(gAimTeam, "队伍判定", false, function(v)
	State.DrawTeam = v
	if tgDrawTeam then tgDrawTeam.Set(v, false) end
end)
caption(gAimTeam, "判定")
tgAimCover = toggle(gAimTeam, "掩体判断", false, function(v)
	State.AimCover = v
	State.AimTarget = nil
end)
caption(gAimTeam, "准星")
sCrossSize = slider(gAimTeam, "准星大小", 0.4, 3, Config.CrossSize, "%.2f", function(v) Config.CrossSize = v; if updateCross then updateCross() end end)
sCrossThick = slider(gAimTeam, "准星粗度", 1, 8, Config.CrossThick, "%.1f", function(v) Config.CrossThick = v; if updateCross then updateCross() end end)
sCrossLen = slider(gAimTeam, "准星长度", 3, 40, Config.CrossLen, "%.0f", function(v) Config.CrossLen = v; if updateCross then updateCross() end end)

aimRing = Instance.new("Frame")
aimRing.Name = "AimRing"
aimRing.AnchorPoint = Vector2.new(0.5, 0.5)
aimRing.Position = UDim2.new(0.5, 0, 0.5, 0)
aimRing.Size = UDim2.new(0, 240, 0, 240)
aimRing.BackgroundTransparency = 1
aimRing.ZIndex = 40
aimRing.Visible = false
aimRing.Parent = gui
aimCorner = Instance.new("UICorner")
aimCorner.CornerRadius = UDim.new(0.5, 0)
aimCorner.Parent = aimRing
aimStroke = Instance.new("UIStroke")
aimStroke.Thickness = 2
aimStroke.Color = ACCENT
aimStroke.Parent = aimRing

crossHolder = Instance.new("Frame")
crossHolder.Name = "AimCross"
crossHolder.AnchorPoint = Vector2.new(0.5, 0.5)
crossHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
crossHolder.Size = UDim2.new(0, 0, 0, 0)
crossHolder.BackgroundTransparency = 1
crossHolder.ZIndex = 42
crossHolder.Visible = false
crossHolder.Parent = gui
crossH = Instance.new("Frame")
crossH.AnchorPoint = Vector2.new(0.5, 0.5)
crossH.Position = UDim2.new(0.5, 0, 0.5, 0)
crossH.BackgroundColor3 = ACCENT
crossH.ZIndex = 42
crossH.Parent = crossHolder
crossV = Instance.new("Frame")
crossV.AnchorPoint = Vector2.new(0.5, 0.5)
crossV.Position = UDim2.new(0.5, 0, 0.5, 0)
crossV.BackgroundColor3 = ACCENT
crossV.ZIndex = 42
crossV.Parent = crossHolder
updateCross = function()
	local L = Config.CrossLen * Config.CrossSize * 2
	local T = math.max(Config.CrossThick * Config.CrossSize, 1)
	crossH.Size = UDim2.new(0, L, 0, T)
	crossV.Size = UDim2.new(0, T, 0, L)
end
updateCross()

aimTouchDot = Instance.new("Frame")
aimTouchDot.Name = "AimTouchDot"
aimTouchDot.AnchorPoint = Vector2.new(0.5, 0.5)
aimTouchDot.Position = UDim2.new(0.5, 0, 0.5, 0)
aimTouchDot.Size = UDim2.new(0, 110, 0, 110)
aimTouchDot.BackgroundColor3 = ACCENT
aimTouchDot.BackgroundTransparency = 0.78
aimTouchDot.Active = true
aimTouchDot.ZIndex = 43
aimTouchDot.Visible = false
aimTouchDot.Parent = gui
touchCorner = Instance.new("UICorner")
touchCorner.CornerRadius = UDim.new(0.5, 0)
touchCorner.Parent = aimTouchDot

aimSetLayer = Instance.new("Frame")
aimSetLayer.Name = "AimTouchSet"
aimSetLayer.Size = UDim2.new(1, 0, 1, 0)
aimSetLayer.BackgroundTransparency = 1
aimSetLayer.ZIndex = 50
aimSetLayer.Visible = false
aimSetLayer.Parent = gui
aimSetDot = Instance.new("Frame")
aimSetDot.AnchorPoint = Vector2.new(0.5, 0.5)
aimSetDot.Size = UDim2.new(0, 110, 0, 110)
aimSetDot.BackgroundColor3 = ACCENT
aimSetDot.BackgroundTransparency = 0.65
aimSetDot.Active = true
aimSetDot.ZIndex = 51
aimSetDot.Parent = aimSetLayer
setCorner = Instance.new("UICorner")
setCorner.CornerRadius = UDim.new(0.5, 0)
setCorner.Parent = aimSetDot
bAimLockPos = button(aimSetLayer, "锁定", UDim2.new(0, 76, 0, 30), ACCENT)
bAimLockPos.Position = UDim2.new(1, -164, 0, 12)
bAimLockPos.ZIndex = 52
bAimLockPos.TextColor3 = Color3.fromRGB(8, 16, 24)
bAimDone = button(aimSetLayer, "完成", UDim2.new(0, 76, 0, 30), C.ROW)
bAimDone.Position = UDim2.new(1, -84, 0, 12)
bAimDone.ZIndex = 52

setTouchPos = function(p)
	State.AimTouchPos = p
	aimTouchDot.Position = UDim2.new(0, p.X, 0, p.Y)
	aimSetDot.Position = UDim2.new(0, p.X, 0, p.Y)
end
if State.AimTouchPos then setTouchPos(State.AimTouchPos) end

bAimTouchSet.MouseButton1Click:Connect(function()
	main.Visible = false
	outfit.Visible = false
	aimRing.Visible = false
	crossHolder.Visible = false
	aimTouchDot.Visible = false
	State.AimHolding = false
	aimSetLayer.Visible = true
	if not State.AimTouchPos then
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
		setTouchPos(vp and Vector2.new(vp.X * 0.78, vp.Y * 0.7) or Vector2.new(500, 400))
	end
end)
bAimLockPos.MouseButton1Click:Connect(function()
	setTouchPos(Vector2.new(aimSetDot.Position.X.Offset, aimSetDot.Position.Y.Offset))
	bAimLockPos.Text = "已保存"
	task.delay(1, function()
		if bAimLockPos and bAimLockPos.Parent then bAimLockPos.Text = "锁定" end
	end)
end)
bAimDone.MouseButton1Click:Connect(function()
	aimSetLayer.Visible = false
	main.Visible = true
	aimRing.Visible = State.Aim
	crossHolder.Visible = State.Aim
	aimTouchDot.Visible = State.AimTouch and State.Aim and State.AimTouchPos ~= nil
	outfit.Visible = State.OutfitOpen
end)

draggingSet, setStart, setOrigin = false, nil, nil
aimSetDot.InputBegan:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	draggingSet, setStart, setOrigin = true, i.Position, aimSetDot.Position
end)
UIS.InputChanged:Connect(function(i)
	if not draggingSet or not aimSetLayer.Visible then return end
	if i.UserInputType ~= Enum.UserInputType.MouseMovement
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	local d = i.Position - setStart
	aimSetDot.Position = UDim2.new(0, setOrigin.X.Offset + d.X, 0, setOrigin.Y.Offset + d.Y)
end)
UIS.InputEnded:Connect(function() draggingSet = false end)

UIS.InputBegan:Connect(function(i)
	if aimSetLayer.Visible then return end
	if not State.AimTouch or not State.Aim or not State.AimTouchPos then return end
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	local ap, sz = aimTouchDot.AbsolutePosition, aimTouchDot.AbsoluteSize
	local c = Vector2.new(ap.X + sz.X / 2, ap.Y + sz.Y / 2)
	if (Vector2.new(i.Position.X, i.Position.Y) - c).Magnitude <= sz.X / 2 then
		State.AimHolding = true
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then
		State.AimHolding = false
	end
end)

function speedStepper(parent, cap, default, onChange)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 28)
	f.BackgroundTransparency = 1
	f.Parent = parent
	local t = label(f, cap, 28, 10, false)
	t.Size = UDim2.new(0, 66, 0, 28)
	local minus = button(f, "-", UDim2.new(0, 28, 0, 24), C.ROW)
	minus.Position = UDim2.new(0, 68, 0, 2)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0, 58, 0, 24)
	box.Position = UDim2.new(0, 100, 0, 2)
	box.BackgroundColor3 = C.BG
	box.TextColor3 = ACCENT
	box.Font = Enum.Font.GothamBold
	box.TextSize = 10
	box.TextXAlignment = Enum.TextXAlignment.Center
	box.ClearTextOnFocus = false
	box.ZIndex = 5
	corner(box, 4)
	stroke(box, ACCENT)
	box.Parent = f
	local plus = button(f, "+", UDim2.new(0, 28, 0, 24), C.ROW)
	plus.Position = UDim2.new(0, 162, 0, 2)
	box.Focused:Connect(function()
		box.SelectionStart = 1
		box.CursorPosition = #box.Text + 1
	end)
	local val = default
	local function apply(v, fire)
		local n = tonumber(v)
		if not n then n = val end
		val = math.clamp(n, 0, 100000)
		box.Text = tostring(val)
		if fire and onChange then onChange(val) end
	end
	box.FocusLost:Connect(function() apply(box.Text, true) end)
	minus.MouseButton1Click:Connect(function() apply(val - 10, true) end)
	plus.MouseButton1Click:Connect(function() apply(val + 10, true) end)
	apply(default, false)
	return { Set = function(v) apply(v, true) end, Get = function() return val end }
end

function winDrag(w, bar)
	local d, sP, sW = false, nil, nil
	bar.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local ok, objs = pcall(function()
			return PlayerGui:GetGuiObjectsAtPosition(i.Position.X, i.Position.Y)
		end)
		if ok and objs then
			for _, o in ipairs(objs) do
				if (o == bar or o:IsDescendantOf(bar))
					and (o:IsA("TextButton") or o:IsA("TextBox")
						or o:GetAttribute("NoDrag")) then return end
			end
		end
		d, sP, sW = true, i.Position, w.Position
	end)
	UIS.InputChanged:Connect(function(i)
		if not d then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local dd = i.Position - sP
		w.Position = UDim2.new(sW.X.Scale, sW.X.Offset + dd.X,
			sW.Y.Scale, sW.Y.Offset + dd.Y)
	end)
	UIS.InputEnded:Connect(function() d = false end)
end

function makeFlyWindow(txt)
	local w = Instance.new("Frame")
	w.Name = "FlyWin"
	w.Size = UDim2.new(0, 198, 0, 158)
	w.AnchorPoint = Vector2.new(0.5, 0.5)
	w.Position = UDim2.new(0.5, 280, 0.5, 20)
	w.Active = true
	w.BackgroundColor3 = C.PANEL
	w.Visible = false
	corner(w, 10)
	stroke(w, ACCENT)
	w.Parent = gui
	local t = Instance.new("Frame")
	t.Size = UDim2.new(1, 0, 0, 30)
	t.BackgroundColor3 = C.BG
	t.Active = true
	corner(t, 10)
	t.Parent = w
	label(t, "  " .. txt, 30, 11).Size = UDim2.new(1, -60, 0, 30)
	local bf = button(t, "—", UDim2.new(0, 26, 0, 22), C.ROW)
	bf.Position = UDim2.new(1, -56, 0, 4)
	bf:SetAttribute("NoDrag", true)
	local bc = button(t, "×", UDim2.new(0, 26, 0, 22), C.ROW)
	bc.Position = UDim2.new(1, -30, 0, 4)
	bc.TextSize = 13
	bc:SetAttribute("NoDrag", true)
	local body = Instance.new("Frame")
	body.Position = UDim2.new(0, 0, 0, 30)
	body.Size = UDim2.new(1, 0, 1, -30)
	body.BackgroundTransparency = 1
	body.ClipsDescendants = true
	body.Parent = w
	pad(body, 7, 7, 7, 7)
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 6)
	lay.Parent = body
	local isFold = false
	local fullH = 158
	bf.MouseButton1Click:Connect(function()
		isFold = not isFold
		body.Visible = not isFold
		local delta = (fullH - 30) / 2 * (isFold and -1 or 1)
		w.Position = UDim2.new(w.Position.X.Scale, w.Position.X.Offset,
			w.Position.Y.Scale, w.Position.Y.Offset + delta)
		w.Size = UDim2.new(0, 198, 0, isFold and 30 or fullH)
		bf.Text = isFold and "+" or "—"
	end)
	bc.MouseButton1Click:Connect(function() w.Visible = false end)
	winDrag(w, t)
	return w, body
end

flyWin, flyBody = makeFlyWindow("飞行")

tgFly = toggle(flyBody, "开启飞行", false, function(v)
	State.Fly = v
	State.FlyAdvY = 0
	joyKnobY = 0
	joyDragging = false
	flyJoy.Visible = v and State.FlyVert
end)
nFlySpeed = speedStepper(flyBody, "速度", Config.FlySpeed,
	function(v) Config.FlySpeed = v end)
tgFlyVert = toggle(flyBody, "高级控制", false, function(v)
	State.FlyVert = v
	State.FlyAdvY = 0
	joyKnobY = 0
	joyDragging = false
	flyJoy.Visible = v and State.Fly
	bFlySetPos.Visible = v
end)
bFlySetPos = button(flyBody, "调整按键位置", UDim2.new(1, 0, 0, 28), C.ROW)
bFlySetPos.Visible = false

bFly.MouseButton1Click:Connect(function() flyWin.Visible = true end)

flyJoy = Instance.new("Frame")
flyJoy.Name = "FlyJoy"
flyJoy.AnchorPoint = Vector2.new(0.5, 0.5)
flyJoy.Size = UDim2.new(0, 48, 0, 170)
flyJoy.BackgroundColor3 = C.BG
flyJoy.BackgroundTransparency = 0.45
flyJoy.Active = true
flyJoy.ZIndex = 44
flyJoy.Visible = false
flyJoy.Parent = gui
joyCorner = Instance.new("UICorner")
joyCorner.CornerRadius = UDim.new(0.5, 0)
joyCorner.Parent = flyJoy
joyStroke = Instance.new("UIStroke")
joyStroke.Thickness = 2
joyStroke.Color = ACCENT
joyStroke.Parent = flyJoy
flyJoyKnob = Instance.new("Frame")
flyJoyKnob.AnchorPoint = Vector2.new(0.5, 0.5)
flyJoyKnob.Position = UDim2.new(0.5, 0, 0.5, 0)
flyJoyKnob.Size = UDim2.new(0, 40, 0, 54)
flyJoyKnob.BackgroundColor3 = ACCENT
flyJoyKnob.BackgroundTransparency = 0.3
flyJoyKnob.Active = true
flyJoyKnob.ZIndex = 45
flyJoyKnob.Parent = flyJoy
knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(0.5, 0)
knobCorner.Parent = flyJoyKnob
local joyCap = Instance.new("Frame")
joyCap.AnchorPoint = Vector2.new(0.5, 0.5)
joyCap.Position = UDim2.new(0.5, 0, 0.5, 0)
joyCap.Size = UDim2.new(0, 22, 0, 4)
joyCap.BackgroundColor3 = Color3.fromRGB(8, 16, 24)
joyCap.BackgroundTransparency = 0.4
joyCap.ZIndex = 46
joyCap.Parent = flyJoyKnob
local capCorner = Instance.new("UICorner")
capCorner.CornerRadius = UDim.new(0.5, 0)
capCorner.Parent = joyCap

joyKnobY = 0
joyDragging = false
joyStartY, joyStartKnob = 0, 0

flyJoyKnob.InputBegan:Connect(function(i)
	if not (State.Fly and State.FlyVert) then return end
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	joyDragging = true
	joyStartY = i.Position.Y
	joyStartKnob = joyKnobY
end)
UIS.InputChanged:Connect(function(i)
	if not joyDragging or not (State.Fly and State.FlyVert) then return end
	if i.UserInputType ~= Enum.UserInputType.MouseMovement
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	joyKnobY = math.clamp(joyStartKnob + (i.Position.Y - joyStartY), -52, 52)
end)
UIS.InputEnded:Connect(function() joyDragging = false end)

flySetLayer = Instance.new("Frame")
flySetLayer.Name = "FlyJoySet"
flySetLayer.Size = UDim2.new(1, 0, 1, 0)
flySetLayer.BackgroundTransparency = 1
flySetLayer.ZIndex = 50
flySetLayer.Visible = false
flySetLayer.Parent = gui
flySetJoy = Instance.new("Frame")
flySetJoy.AnchorPoint = Vector2.new(0.5, 0.5)
flySetJoy.Size = UDim2.new(0, 48, 0, 170)
flySetJoy.BackgroundColor3 = ACCENT
flySetJoy.BackgroundTransparency = 0.65
flySetJoy.Active = true
flySetJoy.ZIndex = 51
flySetJoy.Parent = flySetLayer
setJoyCorner = Instance.new("UICorner")
setJoyCorner.CornerRadius = UDim.new(0.5, 0)
setJoyCorner.Parent = flySetJoy
bFlySetLock = button(flySetLayer, "锁定", UDim2.new(0, 76, 0, 30), ACCENT)
bFlySetLock.Position = UDim2.new(1, -164, 0, 12)
bFlySetLock.ZIndex = 52
bFlySetLock.TextColor3 = Color3.fromRGB(8, 16, 24)
bFlySetDone = button(flySetLayer, "完成", UDim2.new(0, 76, 0, 30), C.ROW)
bFlySetDone.Position = UDim2.new(1, -84, 0, 12)
bFlySetDone.ZIndex = 52

draggingFlySet, flySetStart, flySetOrigin = false, nil, nil
flySetJoy.InputBegan:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	draggingFlySet, flySetStart, flySetOrigin = true, i.Position, flySetJoy.Position
end)
UIS.InputChanged:Connect(function(i)
	if not draggingFlySet or not flySetLayer.Visible then return end
	if i.UserInputType ~= Enum.UserInputType.MouseMovement
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
	local d = i.Position - flySetStart
	flySetJoy.Position = UDim2.new(0, flySetOrigin.X.Offset + d.X,
		0, flySetOrigin.Y.Offset + d.Y)
end)
UIS.InputEnded:Connect(function() draggingFlySet = false end)

bFlySetPos.MouseButton1Click:Connect(function()
	main.Visible = false
	flyWin.Visible = false
	outfit.Visible = false
	flyJoy.Visible = false
	flySetLayer.Visible = true
end)
bFlySetLock.MouseButton1Click:Connect(function()
	setFlyJoyPos(Vector2.new(flySetJoy.Position.X.Offset, flySetJoy.Position.Y.Offset))
	bFlySetLock.Text = "已保存"
	task.delay(1, function()
		if bFlySetLock and bFlySetLock.Parent then bFlySetLock.Text = "锁定" end
	end)
end)
bFlySetDone.MouseButton1Click:Connect(function()
	flySetLayer.Visible = false
	main.Visible = true
	flyWin.Visible = true
	flyJoy.Visible = State.Fly and State.FlyVert
	bFlySetPos.Visible = State.FlyVert
	outfit.Visible = State.OutfitOpen
end)

setFlyJoyPos = function(p)
	State.FlyJoyPos = p
	flyJoy.Position = UDim2.new(0, p.X, 0, p.Y)
	flySetJoy.Position = UDim2.new(0, p.X, 0, p.Y)
end
if State.FlyJoyPos then
	setFlyJoyPos(State.FlyJoyPos)
else
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
	setFlyJoyPos(vp and Vector2.new(vp.X * 0.9, vp.Y * 0.6) or Vector2.new(900, 500))
end

GH ={ gMain = 272, gTarget = 140, gTune = 204, gFlags = 312, gDraw = 232, gDrawTeam = 72, gAim = 424, gAimTeam = 262 }

function reflow(W)
	local inner = W - 14
	local wa = math.floor(inner * 0.56) - 4
	local wb = math.max(math.floor(inner - wa - 6), 120)

	local function layout(L, R, gl, gr, hl, hr)
		L.Position = UDim2.new(0, 7, 0, 0)
		L.Size = UDim2.new(0, wa, 1, 0)
		R.Position = UDim2.new(0, wa + 13, 0, 0)
		R.Size = UDim2.new(0, wb, 1, 0)
		gl.Size = UDim2.new(0, wa - 14, 0, hl)
		gl.Position = UDim2.new(0, 7, 0, 7)
		gr.Size = UDim2.new(0, wb - 14, 0, hr)
		gr.Position = UDim2.new(0, 7, 0, 7)
		L.CanvasSize = UDim2.new(0, 0, 0, hl + 14)
		R.CanvasSize = UDim2.new(0, 0, 0, hr + 14)
	end

	layout(pDrawL, pDrawR, gDraw, gDrawTeam, GH.gDraw, GH.gDrawTeam)
	layout(pFuncL, pFuncR, gMain, gTarget, GH.gMain, GH.gTarget)
	layout(pAimL,  pAimR,  gAim, gAimTeam, GH.gAim, GH.gAimTeam)
	layout(pSetL,  pSetR,  gTune, gFlags, GH.gTune, GH.gFlags)
end

function applySize()
	local W = math.floor(BASE_W * scale)
	local H = folded and 30 or math.floor(BASE_H * scale)
	main.Size = UDim2.new(0, W, 0, H)
	reflow(W)
end

outfit = Instance.new("Frame")
outfit.Size = UDim2.new(0, 205, 0, 96)
outfit.AnchorPoint = Vector2.new(0.5, 0.5)
outfit.Position = UDim2.new(0.5, 240, 0.5, -20)
outfit.Active = true
outfit.BackgroundColor3 = C.PANEL
outfit.Visible = false
corner(outfit, 10)
stroke(outfit, ACCENT)
outfit.Parent = gui

oTitle = Instance.new("Frame")
oTitle.Size = UDim2.new(1, 0, 0, 30)
oTitle.BackgroundColor3 = C.BG
oTitle.Active = true
corner(oTitle, 10)
oTitle.Parent = outfit
label(oTitle, "  背刺 · 魂环", 30, 11).Size = UDim2.new(1, -32, 0, 30)
oClose = button(oTitle, "×", UDim2.new(0, 24, 0, 22), C.ROW)
oClose.Position = UDim2.new(1, -28, 0, 4)

oBody = Instance.new("Frame")
oBody.Position = UDim2.new(0, 0, 0, 30)
oBody.Size = UDim2.new(1, 0, 1, -30)
oBody.BackgroundTransparency = 1
oBody.Parent = outfit
pad(oBody, 7, 7, 7, 7)
oList = Instance.new("UIListLayout")
oList.Padding = UDim.new(0, 6)
oList.Parent = oBody

tgOutfit = toggle(oBody, "启用背刺", false, function(v)
	State.Outfit = v
	if not v then destroyRing(); State.Locked = nil end
end)
lockBar = button(outfit, "● 已锁定位置", UDim2.new(0, 112, 0, 18), C.ROW)
lockBar.Position = UDim2.new(1, -116, 1, -22)
lockBar.TextSize = 9
lockBar:SetAttribute("NoDrag", true)
function paintLock()
	lockBar.Text = State.OutfitLocked and "● 已锁定位置" or "○ 未锁定 · 可拖动"
	lockBar.BackgroundColor3 = State.OutfitLocked and ACCENT or C.ROW
	lockBar.TextColor3 = State.OutfitLocked and Color3.fromRGB(8, 16, 24) or C.DIM
end
lockBar.MouseButton1Click:Connect(function()
	State.OutfitLocked = not State.OutfitLocked
	paintLock()
end)
paintLock()

bQuick.MouseButton1Click:Connect(function()
	State.OutfitOpen = not State.OutfitOpen
	outfit.Visible = State.OutfitOpen
end)
oClose.MouseButton1Click:Connect(function()
	State.OutfitOpen = false
	outfit.Visible = false
end)

grip = Instance.new("Frame")
grip.Name = "EllipseTriangleGrip"
grip.Size = UDim2.new(0, 26, 0, 26)
grip.Position = UDim2.new(1, -30, 1, -30)
grip.BackgroundColor3 = C.ROW
grip.BackgroundTransparency = 0.35
grip.Active = true
grip.Parent = main
corner(grip, 13)
stroke(grip, ACCENT)
grip:SetAttribute("NoDrag", true)
for i = 1, 3 do
	local ln = Instance.new("Frame")
	ln.Size = UDim2.new(0, 4 + i * 3, 0, 2)
	ln.BackgroundColor3 = ACCENT
	ln.AnchorPoint = Vector2.new(0.5, 0.5)
	ln.Position = UDim2.new(0.5, 0, 0.5, -4 + (i - 1) * 4)
	ln.Rotation = -45
	ln.Parent = grip
	ln:SetAttribute("NoDrag", true)
	corner(ln, 1)
end

function makeTitleDrag(win, bar, gate)
	local dragging, sPos, sStart = false, nil, nil
	bar.InputBegan:Connect(function(i)
		if resizing then return end
		if gate and not gate() then return end
		if i.UserInputType ~= Enum.UserInputType.MouseButton1
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local ok, objs = pcall(function()
			return PlayerGui:GetGuiObjectsAtPosition(i.Position.X, i.Position.Y)
		end)
		if ok and objs then
			for _, o in ipairs(objs) do
				if (o == bar or o:IsDescendantOf(bar))
					and (o:IsA("TextButton") or o:IsA("TextBox")
						or o:IsA("ImageButton") or o:GetAttribute("NoDrag")) then
					return
				end
			end
		end
		dragging, sPos, sStart = true, win.Position, i.Position
	end)
	UIS.InputChanged:Connect(function(i)
		if not dragging or resizing then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = i.Position - sStart
		if d.Magnitude < 3 then return end
		win.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X,
			sPos.Y.Scale, sPos.Y.Offset + d.Y)
	end)
	UIS.InputEnded:Connect(function() dragging = false end)
end

makeTitleDrag(main, title, nil)
makeTitleDrag(outfit, oTitle, function() return not State.OutfitLocked end)

do
	local sStart, sScale = nil, 1
	grip.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			sStart, sScale = i.Position, scale
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if not resizing then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement
			and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = i.Position - sStart
		scale = math.clamp(sScale + (d.X + d.Y) / 2 / 300, 0.72, 1.25)
		applySize()
	end)
	UIS.InputEnded:Connect(function(i)
		if not resizing then return end
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch then
			resizing = false
			if scale <= 0.735 then
				scale = 1
				applySize()
				if not folded then setFolded(true) end
			end
		end
	end)
end

setFolded = function(v)
	folded = v
	body.Visible = not v
	nav.Visible = not v
	grip.Visible = not v
	local W = math.floor(BASE_W * scale)
	local H = math.floor(BASE_H * scale)
	local p = main.Position
	if v then
		local top = p.Y.Offset - H / 2
		main.Size = UDim2.new(0, W, 0, 30)
		main.Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, top + 15)
	else
		local top = p.Y.Offset - 15
		main.Size = UDim2.new(0, W, 0, H)
		main.Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, top + H / 2)
	end
	bFold.Text = v and "+" or "—"
end
bFold.MouseButton1Click:Connect(function() setFolded(not folded) end)

bClose.MouseButton1Click:Connect(function()
	shutdownFeatures()
	main.Visible = false
	outfit.Visible = false
	reopen.Visible = State.KeepReopen
	switch("draw")
end)
reopen.MouseButton1Click:Connect(function()
	main.Visible = true
	outfit.Visible = State.OutfitOpen
	reopen.Visible = false
end)

applySize()

Players = game:GetService("Players")
RunService = game:GetService("RunService")

lp = Players.LocalPlayer
hb = RunService.Heartbeat
rsd = RunService.RenderStepped
z = Vector3.zero
antiFallConns = {}

function applyAntiFall(character)
    if not character then return end
    local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
    if not humanoidRootPart then return end

    local conn = hb:Connect(function()
        if not alive() then return end
        if not humanoidRootPart or not humanoidRootPart.Parent then return end
        local velocity = humanoidRootPart.AssemblyLinearVelocity
        humanoidRootPart.AssemblyLinearVelocity = z
        rsd:Wait()
        humanoidRootPart.AssemblyLinearVelocity = velocity
    end)
    table.insert(antiFallConns, conn)
end

if lp.Character then
    applyAntiFall(lp.Character)
end

lp.CharacterAdded:Connect(function(character)
    if State.NoFallDamage then applyAntiFall(character) end
end)

setAntiFall = function(on)
    for _, c in ipairs(antiFallConns) do
        pcall(function() c:Disconnect() end)
    end
    antiFallConns = {}
    if on and lp.Character then applyAntiFall(lp.Character) end
end

do
local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local CFG = {
    MaxSpeed        = 600,
    FlingSpeed      = 400,
    MaxStepDistance = 25,
    Rollback        = true,
    LockHumanoid    = true,
    CleanInterval   = 0.4,
    SpawnGrace      = 1.0,
    TeleportGrace   = 0.5,
}

local MOVERS = {
    "BodyVelocity", "BodyAngularVelocity", "BodyPosition", "BodyGyro",
    "BodyForce", "VectorForce", "Torque", "LinearVelocity",
    "AngularVelocity", "AlignPosition", "AlignOrientation", "LineForce",
}

local char, hum, hrp
local lastPos
local graceUntil = 0
local cleanTimer = 0
local baseSpeed, baseJumpPower, baseJumpHeight
local antiFlingOn = true

local function isMover(o)
    for _, n in ipairs(MOVERS) do
        if o:IsA(n) then return true end
    end
    return false
end

local function cleanCharacter()
    if not (char and char.Parent and hrp and hrp.Parent) then return end
    if os.clock() < graceUntil then return end

    for _, o in ipairs(char:GetDescendants()) do
        local ok, kill = pcall(function()
            if isMover(o) then return true end

            if o:IsA("Weld") or o:IsA("WeldConstraint") or o:IsA("Motor6D") then
                local a, b = o.Part0, o.Part1
                if not (a and b and a:IsDescendantOf(char) and b:IsDescendantOf(char)) then
                    return true
                end
            elseif o:IsA("Constraint") then
                local a = o.Attachment0 and o.Attachment0.Parent
                local b = o.Attachment1 and o.Attachment1.Parent
                if not (a and b and a:IsDescendantOf(char) and b:IsDescendantOf(char)) then
                    return true
                end
            end

            if o:IsA("BasePart") and o.Anchored then
                o.Anchored = false
            end
            return false
        end)

        if ok and kill then
            pcall(function() o:Destroy() end)
        end
    end
end

RunService.RenderStepped:Connect(function(dt)
    if not alive() then return end
    if not (char and char.Parent and hrp and hrp.Parent) then return end

    local now = os.clock()

    if not antiFlingOn then
        lastPos = hrp.Position
        return
    end

    if CFG.LockHumanoid and hum and hum.Parent then
        if hum.WalkSpeed ~= baseSpeed then hum.WalkSpeed = baseSpeed end
        if hum.JumpPower ~= baseJumpPower then hum.JumpPower = baseJumpPower end
        if hum.JumpHeight ~= baseJumpHeight then hum.JumpHeight = baseJumpHeight end
        if hum.PlatformStand then hum.PlatformStand = false end
    end

    cleanTimer = cleanTimer + dt
    if cleanTimer >= CFG.CleanInterval then
        cleanTimer = 0
        cleanCharacter()
    end

    if now < graceUntil then
        lastPos = hrp.Position
        return
    end

    local v = hrp.AssemblyLinearVelocity
    if v.Magnitude > CFG.MaxSpeed then
        pcall(function()
            hrp.AssemblyLinearVelocity  = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.Velocity    = Vector3.zero
            hrp.RotVelocity = Vector3.zero
        end)
    end

    local p = hrp.Position
    if (p - lastPos).Magnitude > CFG.MaxStepDistance then
        if CFG.Rollback and v.Magnitude > CFG.FlingSpeed then
            pcall(function()
                hrp.CFrame = CFrame.new(lastPos) * (hrp.CFrame - hrp.CFrame.Position)
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.Velocity = Vector3.zero
            end)
        else
            lastPos    = p
            graceUntil = now + CFG.TeleportGrace
        end
    else
        lastPos = p
    end
end)

local function bindCharacter(c)
    char = c
    hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
    hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 10)
    if not (hum and hrp) then return end

    lastPos        = hrp.Position
    graceUntil     = os.clock() + CFG.SpawnGrace
    cleanTimer     = 0
    baseSpeed      = hum.WalkSpeed
    baseJumpPower  = hum.JumpPower
    baseJumpHeight = hum.JumpHeight
end

if LocalPlayer.Character then task.spawn(bindCharacter, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(c)
    if antiFlingOn then task.spawn(bindCharacter, c) end
end)

syncAntiFling = function()
    if hrp and hrp.Parent then
        lastPos    = hrp.Position
        graceUntil = os.clock() + CFG.TeleportGrace
    end
end

setAntiFling = function(on)
    antiFlingOn = on
end

print("[Anti-Fling] 已启动")
end

destroyRing = function()
	if ringFolder then pcall(function() ringFolder:Destroy() end) end
	ringFolder = nil
	ringParts = {}
end
function createRing()
	local folder = Instance.new("Folder")
	folder.Name = "SoulRing"
	folder.Parent = workspace
	for i = 1, SEGMENTS do
		local p = Instance.new("Part")
		p.Name = "Seg" .. i
		p.Shape = Enum.PartType.Block
		p.Material = Enum.Material.Neon
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Transparency = 1 - Config.RingAlpha
		p.Parent = folder
		table.insert(ringParts, p)
	end
	return folder
end

rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
function groundY(h, c)
	rayParams.FilterDescendantsInstances = c and { c } or {}
	local res = workspace:Raycast(h.Position + Vector3.new(0, 2, 0),
		Vector3.new(0, -14, 0), rayParams)
	if res then return res.Position.Y end
	return h.Position.Y - 2.85
end

function updateRing(dt)
	local on = active() and Config.ShowRing
	if not on then
		for _, p in ipairs(ringParts) do p.Transparency = 1 end
		return
	end
	local h = hrp()
	if not h then return end
	if not ringFolder or not ringFolder.Parent then
		destroyRing()
		ringFolder = createRing()
	end
	State.Hue = (State.Hue + dt * Config.HueSpeed) % 1
	local col = Color3.fromHSV(State.Hue, 0.85, 1)
	local R  = Config.Range
	local cx, cz = h.Position.X, h.Position.Z
	local y  = groundY(h, char()) + Config.RingHeight + 0.06
	local segLen = (2 * math.pi * R / SEGMENTS) * 1.12
	for i, p in ipairs(ringParts) do
		local a = (i - 1) * 2 * math.pi / SEGMENTS
		local pos = Vector3.new(cx + math.cos(a) * R, y, cz + math.sin(a) * R)
		local tangent = Vector3.new(-math.sin(a), 0, math.cos(a))
		p.CFrame = CFrame.lookAt(pos, pos + tangent)
		p.Size = Vector3.new(0.35, 0.12, segLen)
		p.Color = col
		p.Transparency = 1 - Config.RingAlpha
	end
end
LP.CharacterRemoving:Connect(destroyRing)

function pickTarget()
	local myH = hrp()
	if not myH then return nil end
	if State.Target then
		if State.Target.Parent ~= Players then return nil end
		local th = targetHrp(State.Target)
		if not th then return nil end
		if Config.IgnoreRange or (th.Position - myH.Position).Magnitude <= Config.Range then
			return State.Target
		end
		return nil
	end
	local best, bestD = nil, Config.Range
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local th = targetHrp(p)
			if th then
				local d = (th.Position - myH.Position).Magnitude
				if d <= Config.Range and d < bestD then best, bestD = p, d end
			end
		end
	end
	return best
end

function goalBehind(p)
	local tH = targetHrp(p)
	if not tH then return nil end
	local look = tH.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 1e-3 then flat = Vector3.new(0, 0, 1) end
	flat = flat.Unit
	local pos = tH.Position - flat * Config.Distance
	pos = Vector3.new(pos.X, tH.Position.Y, pos.Z)
	return CFrame.lookAt(pos, Vector3.new(tH.Position.X, pos.Y, tH.Position.Z))
end

task.spawn(function()
	while alive() do
		task.wait(Config.Interval)
		State.Locked = active() and pickTarget() or nil
	end
end)

function updateMove(dt)
	if not State.Locked then return end
	local g = goalBehind(State.Locked)
	if not g then return end
	local h = hrp()
	if not h then return end
	local s = Config.TeleportSpeed
	if s <= 0 then return end
	local dist = (h.Position - g.Position).Magnitude
	if dist < 0.05 then
		h.CFrame = g
		if syncAntiFling then syncAntiFling() end
		return
	end
	h.CFrame = h.CFrame:Lerp(g, math.clamp(s * dt / dist, 0, 1))

	if syncAntiFling then syncAntiFling() end
end

drawCache = {}
drawAcc = 0

function drawRoot()
	if drawFolder and drawFolder.Parent then return drawFolder end
	drawFolder = Instance.new("Folder")
	drawFolder.Name = "BackLockDraw"
	drawFolder.Parent = workspace
	return drawFolder
end

function linePart()
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Block
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide = false
	p.CastShadow = false
	p.Parent = drawRoot()
	return p
end

function setLine(p, a, b, col, w)
	local d = b - a
	local len = d.Magnitude
	if len < 0.01 then p.Transparency = 1 return end
	local mid = (a + b) / 2
	p.CFrame = CFrame.lookAt(mid, mid + d)
	p.Size = Vector3.new(w, w, len)
	p.Color = col
	p.Transparency = 0.45
end

function nameLabel()
	local t = Instance.new("TextLabel")
	t.Name = "BackLockName"
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 12
	t.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	t.TextStrokeTransparency = 0
	t.ZIndex = 39
	t.Parent = gui
	return t
end

function removeCache(rec)
	if not rec then return end
	pcall(function() if rec.hl and rec.hl.Parent then rec.hl:Destroy() end end)
	pcall(function() if rec.rayHL and rec.rayHL.Parent then rec.rayHL:Destroy() end end)
	pcall(function() if rec.ray and rec.ray.Parent then rec.ray:Destroy() end end)
	pcall(function() if rec.name and rec.name.Parent then rec.name:Destroy() end end)
end

clearDraw = function()
	for _, rec in pairs(drawCache) do removeCache(rec) end
	drawCache = {}
	if drawFolder then pcall(function() drawFolder:Destroy() end) end
	drawFolder = nil
	for _, o in ipairs(workspace:GetChildren()) do
		if o.Name == "BackLockDraw" then
			pcall(function() o:Destroy() end)
		end
	end
	for _, o in ipairs(gui:GetChildren()) do
		if o.Name == "BackLockName" then
			pcall(function() o:Destroy() end)
		end
	end
end

function skipDraw(p)
	if not State.DrawTeam then return false end
	local t = LP.Team
	return t ~= nil and p.Team == t
end

function updateDraw(dt)
	if not State.DrawInit then
		if next(drawCache) then clearDraw() end
		return
	end
	drawAcc = drawAcc + dt
	if drawAcc < 0.06 then return end
	drawAcc = 0
	local myH = hrp()
	local cam = workspace.CurrentCamera
	if not myH or not cam then return end
	local want = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and not skipDraw(p) then
			local c = p.Character
			local tH = c and c:FindFirstChild("HumanoidRootPart")
			if c and tH then
				want[p] = true
				local rec = drawCache[p]
				if not rec or rec.c ~= c then
					if rec then removeCache(rec) end
					rec = { c = c }
					drawCache[p] = rec
				end
				local col = Color3.fromHSV(((p.UserId or 0) % 20) / 20, 0.85, 1)

				if State.DrawHL then
					if not rec.hl or not rec.hl.Parent then
						local h = Instance.new("Highlight")
						h.FillColor = col
						h.OutlineColor = col
						h.FillTransparency = 0.75
						h.OutlineTransparency = 0
						pcall(function() h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
						h.Adornee = c
						h.Parent = drawRoot()
						rec.hl = h
					end
				elseif rec.hl then
					pcall(function() rec.hl:Destroy() end)
					rec.hl = nil
				end

				if State.DrawRay then
					if not rec.ray or not rec.ray.Parent then
						rec.ray = linePart()
						local h = Instance.new("Highlight")
						h.FillTransparency = 1
						h.OutlineColor = col
						h.OutlineTransparency = 0
						pcall(function() h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
						h.Adornee = rec.ray
						h.Parent = drawRoot()
						rec.rayHL = h
					end
					setLine(rec.ray, myH.Position, tH.Position, col, 0.16)
					if rec.rayHL then rec.rayHL.OutlineColor = col end
				elseif rec.ray then
					pcall(function() rec.rayHL:Destroy() end)
					pcall(function() rec.ray:Destroy() end)
					rec.rayHL = nil
					rec.ray = nil
				end

				if State.DrawName or State.DrawDispName then
					if not rec.name or not rec.name.Parent then rec.name = nameLabel() end
					local sp, vis = cam:WorldToViewportPoint(tH.Position + Vector3.new(0, 2.6, 0))
					if vis and sp.Z > 0 then
						local lines = {}
						if State.DrawDispName then table.insert(lines, p.DisplayName) end
						if State.DrawName then table.insert(lines, p.Name) end
						rec.name.Position = UDim2.fromOffset(sp.X, sp.Y)
						rec.name.Text = table.concat(lines, "\n")
						rec.name.TextColor3 = col
						rec.name.Visible = true
					else
						rec.name.Visible = false
					end
				elseif rec.name then
					pcall(function() rec.name:Destroy() end)
					rec.name = nil
				end
			end
		end
	end
	for p, rec in pairs(drawCache) do
		if not want[p] then
			removeCache(rec)
			drawCache[p] = nil
		end
	end
end

aimHue = 0

function aimWorld(c, tH)
	if State.AimPart == "head" then
		local hd = c and c:FindFirstChild("Head")
		if hd and hd.Parent then return hd.Position end
	end
	return tH.Position + Vector3.new(0, 1.2, 0)
end

function targetScreenRadius(rec, cam)
	local c = rec.tH.Position
	local a = cam:WorldToViewportPoint(c)
	local b = cam:WorldToViewportPoint(c + Vector3.new(0, 3, 0))
	local h = math.abs(b.Y - a.Y)
	return math.clamp(h * 0.55, 18, Config.AimRadius)
end

function smoothRing(targetR, dt)
	local a = math.clamp(dt * 7, 0, 1)
	State.AimCurR = State.AimCurR + (targetR - State.AimCurR) * a
	aimRing.Size = UDim2.new(0, State.AimCurR * 2, 0, State.AimCurR * 2)
end

function updateAim(dt)
	if not State.Aim or aimSetLayer.Visible then
		State.AimCamCF = nil
		State.AimCamDist = nil
		return
	end
	local cam = workspace.CurrentCamera
	local h = hrp()
	if not cam or not h then return end

	aimHue = (aimHue + dt * 0.22) % 1
	local t = os.clock()
	aimStroke.Color = Color3.fromHSV(aimHue, 0.85, 1)
	aimStroke.Transparency = 0.2 + 0.25 * math.sin(t * 3)
	aimRing.Rotation = (aimRing.Rotation + dt * 8) % 360

	local maxR = Config.AimRadius
	if State.AimTouch and not State.AimHolding then
		State.AimTarget = nil
		State.AimRec = nil
		State.AimCamCF = nil
		State.AimCamDist = nil
		smoothRing(maxR * (0.97 + 0.03 * math.sin(t * 4)), dt)
		return
	end

	local vp = cam.ViewportSize
	local cx, cy = vp.X / 2, vp.Y / 2

	local function covered(wp, c)
		if not State.AimCover then return false end
		local ok, res = pcall(function()
			local me = char()
			local mh = me and me:FindFirstChild("HumanoidRootPart")
			if not mh then return false end
			local origin = mh.Position + Vector3.new(0, 1.5, 0)
			local dir = wp - origin
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local excl = {}
			if me then table.insert(excl, me) end
			if c then table.insert(excl, c) end
			params.FilterDescendantsInstances = excl
			params.IgnoreWater = true
			local hit = workspace:Raycast(origin, dir, params)
			if hit then
				return (hit.Position - origin).Magnitude < dir.Magnitude - 0.6
			end
			return false
		end)
		return ok and res == true
	end

	local function probe(p, sticky)
		if not p or p == LP or p.Parent ~= Players or skipDraw(p) then return nil end
		local c = p.Character
		local tH = c and c:FindFirstChild("HumanoidRootPart")
		if not tH then return nil end
		local d3 = (tH.Position - h.Position).Magnitude
		if d3 > Config.AimDist then return nil end
		local wp = aimWorld(c, tH)
		local sp, vis = cam:WorldToViewportPoint(wp)
		if not vis or sp.Z <= 0 then return nil end
		local d2 = math.sqrt((sp.X - cx) ^ 2 + (sp.Y - cy) ^ 2)
		if not sticky and d2 > Config.AimRadius then return nil end
		if covered(wp, c) then return nil end
		return { p = p, c = c, tH = tH, wp = wp, d2 = d2, d3 = d3 }
	end

	local cur = probe(State.AimTarget, State.AimTarget ~= nil)
	if not cur then
		State.AimTarget = nil
		local bestKey = math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			local r = probe(p)
			if r then
				local key = State.AimMode == "near" and r.d3 or r.d2
				if key < bestKey then
					bestKey, cur = key, r
				end
			end
		end
		if cur then State.AimTarget = cur.p end
	end
	State.AimRec = cur

	if cur then
		smoothRing(targetScreenRadius(cur, cam), dt)
	else
		State.AimCamCF = nil
		State.AimCamDist = nil
		State.AimCamLift = nil
		smoothRing(maxR * (0.97 + 0.03 * math.sin(t * 4)), dt)
	end
end

RunService:BindToRenderStep("BackLockAimCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if not alive() then return end
	if not State.Aim or aimSetLayer.Visible then
		State.AimCamCF = nil
		State.AimCamDist = nil
		State.AimCamLift = nil
		return
	end
	if State.AimTouch and not State.AimHolding then
		State.AimCamCF = nil
		State.AimCamDist = nil
		return
	end
	local rec = State.AimRec
	local cam = workspace.CurrentCamera
	local h = hrp()
	if not rec or not cam or not h then
		State.AimCamCF = nil
		State.AimCamDist = nil
		return
	end
	local focus = h.Position + Vector3.new(0, 1.5, 0)
	local wp = aimWorld(rec.c, rec.tH)
	if State.AimCamDist == nil then
		local rel = cam.CFrame.Position - focus
		State.AimCamDist = math.clamp(Vector3.new(rel.X, 0, rel.Z).Magnitude, 0.6, 30)
		State.AimCamLift = math.clamp(rel.Y, 0, 6)
		State.AimCamCF = cam.CFrame
	end
	local flat = Vector3.new(wp.X - focus.X, 0, wp.Z - focus.Z)
	if flat.Magnitude < 1e-3 then flat = Vector3.new(0, 0, 1) end
	local camPos = focus - flat.Unit * State.AimCamDist + Vector3.new(0, State.AimCamLift, 0)
	local desired = CFrame.lookAt(camPos, wp)
	local alpha = math.clamp((1 - Config.AimSmooth) * Config.AimSpeed * dt, 0.01, 1)
	State.AimCamCF = State.AimCamCF:Lerp(desired, alpha)
	cam.CFrame = State.AimCamCF
	local f = State.AimCamCF.LookVector
	local f2 = Vector3.new(f.X, 0, f.Z)
	if f2.Magnitude > 1e-3 then
		h.CFrame = CFrame.lookAt(h.Position, h.Position + f2.Unit)
	end
end)

function updateAutoRotate()
	local c = char()
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if hum then hum.AutoRotate = not State.Aim end
end

function updateFly(dt)
	if not joyDragging then
		joyKnobY = joyKnobY * (1 - math.clamp(dt * 12, 0, 1))
	end
	flyJoyKnob.Position = UDim2.new(0.5, 0, 0.5, joyKnobY)
	State.FlyAdvY = -joyKnobY / 52

	if flySetLayer.Visible then return end
	if not State.Fly then return end
	local h = hrp()
	local c = char()
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if not h or not hum then return end
	local sp = Config.FlySpeed
	local vert = 0
	if State.FlyVert then
		vert = State.FlyAdvY
	elseif hum.Jump then
		vert = 1
	end
	local move = hum.MoveDirection * sp + Vector3.new(0, vert * sp, 0)
	h.CFrame = h.CFrame + move * dt
	pcall(function()
		h.AssemblyLinearVelocity = Vector3.zero
		h.AssemblyAngularVelocity = Vector3.zero
	end)
	if syncAntiFling then syncAntiFling() end
end

RunService.RenderStepped:Connect(function(dt)
	if not alive() then return end
	updateAutoRotate()
	updateRing(dt)
	updateMove(dt)
	updateDraw(dt)
	updateAim(dt)
	updateFly(dt)
end)

purgeRemnants = function()

	purgeSoulRings()
	destroyRing()
	clearDraw()
	State.Locked = nil

	for _, g in ipairs(PlayerGui:GetChildren()) do
		if g ~= gui and g.Name == "BackLockPanel" then
			pcall(function() g:Destroy() end)
		end
	end

	setAntiFall(State.NoFallDamage)
	setAntiFling(State.AntiFling)
end

shutdownFeatures = function()

	State.Master = false
	State.Outfit = false
	State.OutfitOpen = false
	State.Locked = nil
	State.Target = nil
	State.NoFallDamage = false
	State.AntiFling = false
	State.DrawInit = false
	State.DrawHL = false
	State.DrawRay = false
	State.DrawName = false
	State.DrawDispName = false
	State.DrawTeam = false
	State.Aim = false
	State.AimTouch = false
	State.AimHolding = false
	State.AimTarget = nil
	State.AimRec = nil
	State.AimCamCF = nil
	State.AimCamDist = nil
	State.AimCamLift = nil
	State.AimCurR = Config.AimRadius
	State.AimCover = false
	State.Fly = false
	State.FlyVert = false
	bFlySetPos.Visible = false
	State.FlyAdvY = 0
	joyKnobY = 0
	joyDragging = false

	tgMaster.Set(false, false)
	tgOutfit.Set(false, false)
	tgNoFall.Set(false, false)
	tgFling.Set(false, false)
	tgDrawInit.Set(false, false)
	tgDrawHL.Set(false, false)
	tgDrawRay.Set(false, false)
	tgDrawName.Set(false, false)
	tgDrawDispName.Set(false, false)
	tgDrawTeam.Set(false, false)
	tgAim.Set(false, false)
	tgAimTouch.Set(false, false)
	tgAimTeam.Set(false, false)
	tgAimCover.Set(false, false)
	tgFly.Set(false, false)
	tgFlyVert.Set(false, false)

	setAntiFall(false)
	setAntiFling(false)

	aimRing.Visible = false
	crossHolder.Visible = false
	aimTouchDot.Visible = false
	aimSetLayer.Visible = false
	flyJoy.Visible = false
	flySetLayer.Visible = false
	flyWin.Visible = false
	destroyRing()
	purgeSoulRings()
	clearDraw()

	outfit.Visible = false
	refreshPlayers()
end
