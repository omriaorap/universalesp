--!nonstrict
--[[
	Remnant Utility - Arsenal (PlaceId 286090429)
	Hexium UI style + features ported from Constipated Hub | Arsenal
]]

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local env = (typeof(getgenv) == "function" and getgenv()) or _G
env.__RemnantArsenalGen = (env.__RemnantArsenalGen or 0) + 1
local GEN = env.__RemnantArsenalGen
local function alive() return env.__RemnantArsenalGen == GEN end

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
	if not alive() then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end)

-- ===================== CONFIG =====================
local CFG = {
	Aimbot = false,
	AimbotHold = true,
	AimbotToggleMobile = false,
	AimbotSmooth = 0.22,
	AimbotFOV = 160,
	AimbotPart = "Head",
	AimbotTeamCheck = true,
	AimbotWallCheck = false,
	AimbotPrediction = 0.12,
	ShowFOV = true,

	SilentAim = false,
	SilentFOV = 220,
	SilentPart = "Head",
	SilentTeamCheck = true,
	SilentChance = 100,
	SilentPrediction = 0.14,
	SilentWallCheck = false,

	Triggerbot = false,
	TriggerDelay = 0.04,

	EspEnabled = true,
	EspChams = true,
	EspBox = true,
	EspNames = true,
	EspHealth = true,
	EspDistance = true,
	EspTracers = false,
	EspSkeleton = false,
	EspTeamCheck = true,
	EspMaxDist = 800,

	NoRecoil = false,
	NoSpread = false,
	InfAmmo = false,
	RapidFire = false,
	AlwaysAuto = false,

	HitboxExpand = false,
	HitboxSize = 8,

	WalkSpeedOn = false,
	WalkSpeed = 22,
	JumpPowerOn = false,
	JumpPower = 60,
	InfJump = false,
	Noclip = false,
	Fly = false,
	FlySpeed = 50,

	Fullbright = false,
}

-- ===================== HEXIUM UI =====================
local function buildHexium()
	local Config = {
		MenuName = "Remnant Utility | Arsenal",
		ToggleKey = Enum.KeyCode.RightShift,
		Width = 760, Height = 490, MinWidth = 560, MinHeight = 380, SidebarWidth = 186, CornerRadius = 12,
		Intro = true, IntroText = "Powered by Hexium", ShowStatus = true, StatusTitle = "Arsenal", StatusText = "286090429",
		Particles = true, ParticleCount = 36, Font = "rbxassetid://12187365364",
	}
	local rgb = Color3.fromRGB
	local Theme = {
		Accent = rgb(238, 238, 240), OnAccent = rgb(14, 14, 14), Background = rgb(12, 12, 13),
		Sidebar = rgb(14, 14, 14), Panel = rgb(22, 22, 24), Popup = rgb(24, 24, 27),
		Text = rgb(240, 240, 242), Muted = rgb(138, 138, 145), Dim = rgb(100, 100, 106),
		Tint = rgb(255, 255, 255), Danger = rgb(255, 110, 110),
	}
	Theme.Soft = Theme.Text:Lerp(Theme.Muted, 0.45)
	Theme.Track = Theme.Background:Lerp(Theme.Text, 0.16)
	local Fonts = {
		Regular = Font.new(Config.Font, Enum.FontWeight.Regular),
		Medium = Font.new(Config.Font, Enum.FontWeight.Medium),
		SemiBold = Font.new(Config.Font, Enum.FontWeight.SemiBold),
	}

	local function create(class, props, children)
		local inst = Instance.new(class)
		if inst:IsA("GuiObject") then inst.BorderSizePixel = 0; inst.BackgroundTransparency = 1 end
		if inst:IsA("GuiButton") then inst.AutoButtonColor = false end
		if inst:IsA("TextButton") then inst.Text = "" end
		local parent = props and props.Parent
		for k, v in pairs(props or {}) do if k ~= "Parent" then inst[k] = v end end
		for _, c in ipairs(children or {}) do c.Parent = inst end
		inst.Parent = parent
		return inst
	end
	local function corner(p, r) return create("UICorner", { CornerRadius = UDim.new(0, r or 10), Parent = p }) end
	local function stroke(p, a, c, t) return create("UIStroke", { Color = c or Theme.Tint, Transparency = 1 - a / 255, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p }) end
	local function fill(p, a, c) p.BackgroundColor3 = c or Theme.Tint; p.BackgroundTransparency = 1 - a / 255 end
	local function padding(p, x, y) return create("UIPadding", { PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x), PaddingTop = UDim.new(0, y or x), PaddingBottom = UDim.new(0, y or x), Parent = p }) end
	local function list(p, gap, h) return create("UIListLayout", { Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = h and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical, Parent = p }) end
	local function label(p, text, size, color, font, props)
		local inst = create("TextLabel", { Text = text, TextSize = size or 15, TextColor3 = color or Theme.Text, FontFace = font or Fonts.Regular, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, (size or 15) + 5), Parent = p })
		for k, v in pairs(props or {}) do inst[k] = v end
		return inst
	end
	local function frame(p, size, props) local inst = create("Frame", { Size = size, Parent = p }); for k, v in pairs(props or {}) do inst[k] = v end; return inst end
	local function tween(inst, t, props) local tw = TweenService:Create(inst, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props); tw:Play(); return tw end
	local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
	local function dot(p, d, c)
		local f = frame(p, UDim2.fromOffset(d, d), { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 0, BackgroundColor3 = c or Theme.Tint })
		corner(f, d)
		return f
	end

	local Widget = {}; Widget.__index = Widget
	function Widget:Set(v)
		self.value = v
		if self.render then self.render(v) end
		for _, fn in ipairs(self.listeners) do pcall(fn, v) end
		return self
	end
	function Widget:OnChange(fn) table.insert(self.listeners, fn); return self end

	local Section = {}; Section.__index = Section
	function Section:_row(h)
		self.order += 1
		local row = frame(self.card, UDim2.new(1, 0, 0, h), { LayoutOrder = self.order })
		self.column.weight += h + 10
		return row
	end
	function Section:Toggle(text, init, fn)
		local row = self:_row(34)
		local w = setmetatable({ value = init == true, listeners = {} }, Widget)
		local hit = create("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = 4, Active = true, Parent = row })
		label(hit, text, 14, Theme.Text, Fonts.Regular, { Size = UDim2.new(1, -54, 1, 0) })
		local track = frame(hit, UDim2.fromOffset(44, 24), { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), BackgroundTransparency = 0 })
		corner(track, 12); stroke(track, 40); local knob = dot(track, 16)
		w.render = function(on)
			track.BackgroundColor3 = on and Theme.Accent or Theme.Track
			knob.Position = UDim2.new(0, on and 32 or 12, 0.5, 0)
			knob.BackgroundColor3 = on and Theme.OnAccent or Theme.Soft
		end
		hit.Activated:Connect(function() w:Set(not w.value) end)
		w.render(w.value); if fn then w:OnChange(fn) end; return w
	end
	function Section:Slider(text, min, max, init, step, fn, fmt)
		local row = self:_row(48)
		local w = setmetatable({ value = init, listeners = {} }, Widget)
		label(row, text, 14, Theme.Text)
		local readout = label(row, "", 14, Theme.Muted, Fonts.Regular, { TextXAlignment = Enum.TextXAlignment.Right })
		local hit = create("TextButton", { Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 24), Parent = row })
		local track = frame(hit, UDim2.new(1, 0, 0, 4), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) }); fill(track, 22); corner(track, 2)
		local bar = frame(track, UDim2.fromScale(0, 1), { BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent }); corner(bar, 2)
		local knob = dot(track, 14, Theme.Accent)
		local dragging = false
		w.render = function(v)
			local t = math.clamp((v - min) / math.max(1e-6, max - min), 0, 1)
			bar.Size = UDim2.fromScale(t, 1); knob.Position = UDim2.fromScale(t, 0.5)
			readout.Text = string.format(fmt or "%.0f", v)
		end
		local function updateFromMouse()
			local rel = (UserInputService:GetMouseLocation().X - hit.AbsolutePosition.X) / math.max(1, hit.AbsoluteSize.X)
			local raw = min + (max - min) * math.clamp(rel, 0, 1)
			local snapped = math.clamp(math.round(raw / step) * step, min, max)
			if snapped ~= w.value then w:Set(snapped) end
		end
		hit.InputBegan:Connect(function(i) if isPress(i) then dragging = true; updateFromMouse() end end)
		UserInputService.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then updateFromMouse() end end)
		UserInputService.InputEnded:Connect(function(i) if isPress(i) then dragging = false end end)
		w.render(init); if fn then w:OnChange(fn) end; return w
	end
	function Section:Dropdown(text, opts, init, fn)
		local row = self:_row(38)
		local w = setmetatable({ value = init or opts[1], listeners = {} }, Widget)
		label(row, text, 14, Theme.Text, Fonts.Regular, { Size = UDim2.new(0.45, 0, 1, 0) })
		local btn = create("TextButton", { Text = tostring(w.value), FontFace = Fonts.Medium, TextSize = 13, TextColor3 = Theme.Text, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.52, 0, 0, 32), Parent = row })
		fill(btn, 14); corner(btn, 8); stroke(btn, 36)
		local idx = 1; for i, o in ipairs(opts) do if o == w.value then idx = i; break end end
		w.render = function(v) btn.Text = tostring(v) end
		btn.Activated:Connect(function() idx = (idx % #opts) + 1; w:Set(opts[idx]) end)
		if fn then w:OnChange(fn) end; return w
	end
	function Section:Button(text, fn, danger)
		local row = self:_row(38)
		local btn = create("TextButton", { Text = text, FontFace = Fonts.Medium, TextSize = 14, TextColor3 = danger and Theme.Danger or Theme.Text, Size = UDim2.fromScale(1, 1), Parent = row })
		fill(btn, danger and 22 or 12, danger and Theme.Danger or Theme.Tint); corner(btn, 10); stroke(btn, danger and 70 or 30, danger and Theme.Danger or Theme.Tint)
		btn.Activated:Connect(function() if fn then pcall(fn) end end)
	end
	function Section:Label(text)
		local row = self:_row(22); row.AutomaticSize = Enum.AutomaticSize.Y
		label(row, text, 13, Theme.Muted, Fonts.Regular, { TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y })
	end

	local parentGui = (typeof(gethui) == "function" and gethui()) or CoreGui
	local old = parentGui:FindFirstChild("HexiumArsenalUI"); if old then old:Destroy() end
	local gui = create("ScreenGui", { Name = "HexiumArsenalUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 9999, Parent = parentGui })
	local TITLE_H, SIDEBAR_W, MARGIN = 38, Config.SidebarWidth, 16
	local vp = Camera and Camera.ViewportSize or Vector2.new(1920, 1080)
	local window = frame(gui, UDim2.fromOffset(Config.Width, Config.Height), { Position = UDim2.fromOffset(MARGIN, math.max(MARGIN, vp.Y - MARGIN - Config.Height)), BackgroundTransparency = 0, BackgroundColor3 = Theme.Background, ClipsDescendants = true, Active = true })
	corner(window, Config.CornerRadius); stroke(window, 30)
	local scale = create("UIScale", { Parent = window })
	local content = frame(window, UDim2.new(1, -SIDEBAR_W, 1, -TITLE_H), { Position = UDim2.fromOffset(SIDEBAR_W, TITLE_H), ClipsDescendants = true, ZIndex = 2 })
	local bar = frame(window, UDim2.new(1, 0, 0, TITLE_H), { Active = true, ZIndex = 4 }); fill(bar, 200, Theme.Sidebar)
	label(bar, Config.MenuName, 15, Theme.Text, Fonts.SemiBold, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -140, 1, 0) })
	local reopen = create("TextButton", { Text = Config.MenuName, TextSize = 14, FontFace = Fonts.Medium, TextColor3 = Theme.Text, Visible = false, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 34), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, MARGIN, 1, -MARGIN), BackgroundTransparency = 0, BackgroundColor3 = Theme.Panel, Parent = gui })
	padding(reopen, 16, 0); corner(reopen, 10); stroke(reopen, 40)
	reopen.Activated:Connect(function() window.Visible = true end)
	window:GetPropertyChangedSignal("Visible"):Connect(function() reopen.Visible = not window.Visible end)

	local function chrome(txt, off, fn)
		local b = create("TextButton", { Text = txt, TextSize = 16, TextColor3 = Theme.Muted, Size = UDim2.fromOffset(46, TITLE_H), Position = UDim2.new(1, off, 0, 0), ZIndex = 6, Parent = bar })
		b.Activated:Connect(fn)
	end
	chrome("−", -92, function() window.Visible = false end)
	chrome("×", -46, function() gui:Destroy() end)

	local draggingWin, dragStart, origPos = false, nil, nil
	bar.InputBegan:Connect(function(i) if isPress(i) then draggingWin = true; dragStart = UserInputService:GetMouseLocation(); origPos = window.Position end end)
	UserInputService.InputChanged:Connect(function(i) if draggingWin and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then local d = UserInputService:GetMouseLocation() - dragStart; window.Position = UDim2.fromOffset(origPos.X.Offset + d.X, origPos.Y.Offset + d.Y) end end)
	UserInputService.InputEnded:Connect(function(i) if isPress(i) then draggingWin = false end end)

	local side = frame(window, UDim2.new(0, SIDEBAR_W, 1, -TITLE_H), { Position = UDim2.fromOffset(0, TITLE_H), ZIndex = 3 }); fill(side, 225, Theme.Sidebar)
	local nav = create("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -76), Position = UDim2.fromOffset(8, 8), ScrollBarThickness = 0, CanvasSize = UDim2.new(), Parent = side })
	local pill = frame(nav, UDim2.new(1, 0, 0, 36), {}); fill(pill, 18); corner(pill, 10)
	local statusCard = frame(side, UDim2.new(1, -16, 0, 52), { Position = UDim2.new(0, 8, 1, -60) }); fill(statusCard, 8); corner(statusCard, 10); stroke(statusCard, 22)
	dot(statusCard, 7, Theme.Accent).Position = UDim2.fromOffset(16, 18)
	label(statusCard, Config.StatusTitle, 13, Theme.Text, Fonts.Medium, { Position = UDim2.fromOffset(28, 9) })
	label(statusCard, Config.StatusText, 11, Theme.Dim, Fonts.Regular, { Position = UDim2.fromOffset(28, 28) })

	local tabs, currentIdx = {}, 0
	local function selectTab(idx)
		local prev = tabs[currentIdx]; if prev then prev.page.Visible = false; prev.btn.TextColor3 = Theme.Muted end
		currentIdx = idx; local cur = tabs[idx]; cur.page.Visible = true; cur.btn.TextColor3 = Theme.Text
		tween(pill, 0.2, { Position = UDim2.fromOffset(0, (idx - 1) * 40) })
	end
	local ui = { gui = gui, Theme = Theme, Fonts = Fonts }
	function ui:Tab(name)
		local page = create("ScrollingFrame", { Size = UDim2.fromScale(1, 1), Visible = false, ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = content }); padding(page, 14); list(page, 10)
		local idx = #tabs + 1
		local btn = create("TextButton", { Text = name, FontFace = Fonts.Medium, TextSize = 14, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 36), Position = UDim2.fromOffset(0, (idx - 1) * 40), ZIndex = 2, Parent = nav })
		padding(btn, 12, 0); btn.Activated:Connect(function() selectTab(idx) end)
		nav.CanvasSize = UDim2.fromOffset(0, idx * 40)
		local col = frame(page, UDim2.new(1, 0, 0, 0), { AutomaticSize = Enum.AutomaticSize.Y }); list(col, 14)
		local tab = { page = page, col = { frame = col, weight = 0 } }
		function tab:Section(title)
			col.weight += 60
			local card = frame(col, UDim2.fromScale(1, 0), { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = col.weight }); fill(card, 215, Theme.Panel); corner(card, 12); stroke(card, 22); padding(card, 14); list(card, 10)
			label(card, string.upper(title), 11, Theme.Muted, Fonts.SemiBold, { LayoutOrder = 0 })
			return setmetatable({ card = card, column = tab.col, order = 0 }, Section)
		end
		tabs[idx] = { page = page, btn = btn }
		if idx == 1 then selectTab(1) end
		return tab
	end
	function ui:Notify(text)
		local toast = frame(gui, UDim2.fromOffset(TextService:GetTextSize(text, 14, Enum.Font.GothamMedium, Vector2.new(420, 40)).X + 36, 42), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 24), BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent, ZIndex = 60 })
		corner(toast, 10); label(toast, text, 14, Theme.OnAccent, Fonts.Medium, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0) })
		task.delay(2.6, function() if toast.Parent then toast:Destroy() end end)
	end
	UserInputService.InputBegan:Connect(function(i, gp)
		if not gp and i.KeyCode == Config.ToggleKey then window.Visible = not window.Visible end
	end)
	RunService.Heartbeat:Connect(function()
		local c = Workspace.CurrentCamera
		if c then local s = c.ViewportSize; scale.Scale = math.min(1, (s.X - MARGIN * 2) / Config.Width, (s.Y - MARGIN * 2) / Config.Height) end
	end)
	if Config.Intro then
		local intro = frame(window, UDim2.fromScale(1, 1), { BackgroundTransparency = 0, BackgroundColor3 = Theme.Background, ZIndex = 50 })
		local t = label(intro, Config.IntroText, 18, Theme.Text, Fonts.Medium, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), TextXAlignment = Enum.TextXAlignment.Center })
		task.delay(1.1, function() if intro.Parent then intro:Destroy() end end)
	end
	return ui
end

local ui = buildHexium()

-- ===================== ARSENAL HELPERS =====================
local FOVCircle
local aimActive = false
local origHeadSizes = {}
local espFolder = Instance.new("Folder"); espFolder.Name = "HexiumArsenalESP"; espFolder.Parent = (typeof(gethui) == "function" and gethui()) or CoreGui
local tracerLines = {}

local function getChar(p) return (p or LocalPlayer).Character end
local function getHRP(ch) ch = ch or getChar(); return ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso")) end
local function getHum(ch) ch = ch or getChar(); return ch and ch:FindFirstChildOfClass("Humanoid") end
local function isAlive(p) local ch = getChar(p); local hum = getHum(ch); return ch and hum and hum.Health > 0 end
local function isEnemy(p) if not LocalPlayer.Team or not p.Team then return true end; return p.Team ~= LocalPlayer.Team end
local function getPart(ch, name)
	if not ch then return nil end
	if name == "Hitbox" then return ch:FindFirstChild("Hitbox") or ch:FindFirstChild("Head") or getHRP(ch) end
	return ch:FindFirstChild(name) or ch:FindFirstChild("Head") or getHRP(ch)
end
local function getAimOrigin()
	local vs = Camera.ViewportSize
	if IS_MOBILE then return Vector2.new(vs.X * 0.5, vs.Y * 0.5) end
	return UserInputService:GetMouseLocation()
end
local function visibleCheck(part)
	local origin = Camera.CFrame.Position
	local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = { getChar(), Camera }
	local res = Workspace:Raycast(origin, part.Position - origin, params)
	return not res or res.Instance:IsDescendantOf(part.Parent)
end
local function predictPos(part, pred)
	if not part or pred <= 0 then return part and part.Position end
	local vel = part.AssemblyLinearVelocity
	if not vel then local r = getHRP(part.Parent); vel = r and r.AssemblyLinearVelocity or Vector3.zero end
	return part.Position + vel * pred
end
local function getClosest(maxFOV, partName, teamCheck, doWall, pred)
	local origin2d = getAimOrigin()
	local best, bestScore = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and isAlive(plr) and (not teamCheck or isEnemy(plr)) then
			local ch = plr.Character; local part = getPart(ch, partName)
			if part and (not doWall or visibleCheck(part)) then
				local worldPos = predictPos(part, pred or 0)
				local sp, onScreen = Camera:WorldToViewportPoint(worldPos)
				if onScreen and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - origin2d).Magnitude
					if d <= maxFOV then
						local root = getHRP(ch); local wd = root and (root.Position - Camera.CFrame.Position).Magnitude or 0
						local score = d + wd * 0.015
						if score < bestScore then bestScore = score; best = plr end
					end
				end
			end
		end
	end
	return best
end

-- FOV Circle
if typeof(Drawing) == "table" or typeof(Drawing) == "userdata" then
	pcall(function()
		FOVCircle = Drawing.new("Circle")
		FOVCircle.Thickness = 1.5; FOVCircle.NumSides = 64; FOVCircle.Filled = false; FOVCircle.Transparency = 0.65
		FOVCircle.Color = Color3.fromRGB(238, 238, 240); FOVCircle.Visible = false
	end)
end

-- Aim input
UserInputService.InputBegan:Connect(function(input, gp)
	if gp or not alive() then return end
	if IS_MOBILE then
		if (input.KeyCode == Enum.KeyCode.ButtonR2 or input.KeyCode == Enum.KeyCode.ButtonL2) and CFG.Aimbot and CFG.AimbotHold then aimActive = true end
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 and CFG.Aimbot and CFG.AimbotHold then
		aimActive = true
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if not alive() then return end
	if IS_MOBILE then
		if (input.KeyCode == Enum.KeyCode.ButtonR2 or input.KeyCode == Enum.KeyCode.ButtonL2) and CFG.AimbotHold then aimActive = false end
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 and CFG.AimbotHold then
		aimActive = false
	end
end)

-- Silent Aim hook
if typeof(hookmetamethod) == "function" then
	local old; old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		local method = getnamecallmethod(); local args = { ... }
		if checkcaller and checkcaller() then return old(self, ...) end
		if not alive() or not CFG.SilentAim or method ~= "FireServer" then return old(self, ...) end
		if CFG.SilentChance < 100 and math.random(1, 100) > CFG.SilentChance then return old(self, ...) end
		local tgt = getClosest(CFG.SilentFOV, CFG.SilentPart, CFG.SilentTeamCheck, CFG.SilentWallCheck, CFG.SilentPrediction)
		local hb = tgt and getPart(tgt.Character, CFG.SilentPart)
		if not hb then return old(self, ...) end
		local predPos = predictPos(hb, CFG.SilentPrediction); local name = tostring(self)
		if name == "HitPart" then args[1] = hb; return old(self, unpack(args))
		elseif name == "Fire" then args[1] = predPos; return old(self, unpack(args))
		elseif name == "CreateProjectile" then
			pcall(function() args[18]=hb; args[19]=predPos; args[17]=predPos; args[4]=CFrame.new(predPos); args[10]=predPos; args[3]=predPos end)
			return old(self, unpack(args))
		elseif name == "Trail" then
			pcall(function() if type(args[1])=="table" then args[1][6]=hb; args[1][2]=predPos end end)
			return old(self, unpack(args))
		elseif name == "ReplicateProjectile" then
			pcall(function() if type(args[1])=="table" then args[1][3]=predPos; args[1][4]=predPos; args[1][10]=predPos end end)
			return old(self, unpack(args))
		end
		return old(self, ...)
	end))
end

-- Triggerbot
task.spawn(function()
	while alive() do
		if CFG.Triggerbot then
			local o = getAimOrigin(); local unit = Camera:ViewportPointToRay(o.X, o.Y)
			local params = RaycastParams.new(); params.FilterDescendantsInstances = { getChar() }; params.FilterType = Enum.RaycastFilterType.Exclude
			local hit = Workspace:Raycast(unit.Origin, unit.Direction * 600, params)
			if hit and hit.Instance then
				local m = hit.Instance:FindFirstAncestorOfClass("Model"); local plr = m and Players:GetPlayerFromCharacter(m)
				if plr and plr ~= LocalPlayer and isAlive(plr) and isEnemy(plr) then
					task.wait(CFG.TriggerDelay)
					pcall(function() if mouse1press then mouse1press(); task.wait(0.03); mouse1release() end end)
				end
			end
		end
		task.wait(0.03)
	end
end)

-- ESP
local SKELETON = { {"Head","UpperTorso"},{"Head","Torso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"UpperTorso","RightUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"RightUpperArm","RightLowerArm"},{"LowerTorso","LeftUpperLeg"},{"LowerTorso","RightUpperLeg"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"} }
local function clearTracers() for _, l in ipairs(tracerLines) do pcall(function() l:Remove() end) end; table.clear(tracerLines) end
local function refreshESP()
	espFolder:ClearAllChildren(); clearTracers()
	if not CFG.EspEnabled then return end
	local myRoot = getHRP(); if not myRoot then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and isAlive(plr) and (not CFG.EspTeamCheck or isEnemy(plr)) then
			local ch = plr.Character; local hrp = getHRP(ch); local hum = getHum(ch)
			if hrp and hum then
				local dist = (hrp.Position - myRoot.Position).Magnitude
				if dist <= CFG.EspMaxDist then
					local col = Color3.fromRGB(255, 80, 80)
					if CFG.EspChams or CFG.EspBox then
						local h = Instance.new("Highlight"); h.Adornee = ch; h.FillColor = col; h.OutlineColor = col; h.FillTransparency = 0.55; h.OutlineTransparency = 0.15; h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; h.Parent = espFolder
					end
					if CFG.EspSkeleton then
						for _, link in ipairs(SKELETON) do
							local a, b = ch:FindFirstChild(link[1]), ch:FindFirstChild(link[2])
							if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
								local a0, a1 = Instance.new("Attachment", a), Instance.new("Attachment", b)
								local beam = Instance.new("Beam"); beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1, beam.FaceCamera, beam.Color, beam.Transparency, beam.Parent = a0, a1, 0.07, 0.07, true, ColorSequence.new(col), NumberSequence.new(0.25), espFolder
							end
						end
					end
					local lines = {}
					if CFG.EspNames then table.insert(lines, plr.Name) end
					if CFG.EspHealth then table.insert(lines, string.format("%.0f/%.0f", hum.Health, hum.MaxHealth)) end
					if CFG.EspDistance then table.insert(lines, string.format("%.0fm", dist)) end
					if #lines > 0 then
						local bb = Instance.new("BillboardGui"); bb.Adornee = hrp; bb.Size = UDim2.fromOffset(140, 42); bb.StudsOffset = Vector3.new(0, 3.2, 0); bb.AlwaysOnTop = true; bb.Parent = espFolder
						local tl = Instance.new("TextLabel"); tl.BackgroundTransparency = 1; tl.Size = UDim2.fromScale(1, 1); tl.Font = Enum.Font.GothamBold; tl.TextSize = 12; tl.TextColor3 = col; tl.TextStrokeTransparency = 0.4; tl.Text = table.concat(lines, "\n"); tl.Parent = bb
					end
					if CFG.EspTracers and (typeof(Drawing) == "table" or typeof(Drawing) == "userdata") then
						local sp, on = Camera:WorldToViewportPoint(hrp.Position)
						if on and sp.Z > 0 then
							local line = Drawing.new("Line"); line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y); line.To = Vector2.new(sp.X, sp.Y); line.Color = col; line.Thickness = 1; line.Transparency = 0.4; line.Visible = true; table.insert(tracerLines, line)
						end
					end
				end
			end
		end
	end
end
task.spawn(function() while alive() do pcall(refreshESP); task.wait(0.55) end; espFolder:ClearAllChildren(); clearTracers() end)

-- Gun mods & Hitbox
task.spawn(function()
	while alive() do
		if CFG.NoRecoil or CFG.NoSpread or CFG.InfAmmo or CFG.RapidFire or CFG.AlwaysAuto then
			local gun = getChar() and (getChar():FindFirstChild("Gun") or getChar():FindFirstChildOfClass("Tool"))
			if gun then
				pcall(function()
					for _, v in ipairs(gun:GetDescendants()) do
						local n = v.Name:lower()
						if CFG.NoRecoil and n:find("recoil") and (v:IsA("NumberValue") or v:IsA("IntValue")) then v.Value = 0 end
						if CFG.NoSpread and n:find("spread") and (v:IsA("NumberValue") or v:IsA("IntValue")) then v.Value = 0 end
						if CFG.InfAmmo and (v.Name=="Ammo" or v.Name=="StoredAmmo" or v.Name=="MaxAmmo") and (v:IsA("NumberValue") or v:IsA("IntValue")) then v.Value = 999 end
						if CFG.RapidFire and (v.Name=="FireRate" or v.Name=="ShootRate" or v.Name=="Cooldown") and (v:IsA("NumberValue") or v:IsA("IntValue")) then v.Value = 0.01 end
					end
					if CFG.AlwaysAuto then local mode = gun:FindFirstChild("FireMode") or gun:FindFirstChild("Mode"); if mode and mode:IsA("StringValue") then mode.Value = "Auto" end end
				end)
			end
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and isAlive(plr) and isEnemy(plr) then
				local head = plr.Character and plr.Character:FindFirstChild("Head")
				if head then
					if CFG.HitboxExpand then
						if not origHeadSizes[head] then origHeadSizes[head] = head.Size end
						head.Size = Vector3.new(CFG.HitboxSize, CFG.HitboxSize, CFG.HitboxSize); head.Transparency = 0.6; head.CanCollide = false; head.Massless = true
					elseif origHeadSizes[head] then
						head.Size = origHeadSizes[head]; head.Transparency = 0; origHeadSizes[head] = nil
					end
				end
			end
		end
		task.wait(0.45)
	end
end)

-- Movement & Aimbot loop
RunService.Stepped:Connect(function()
	if not alive() or not CFG.Noclip then return end
	local c = getChar(); if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
end)
RunService.Heartbeat:Connect(function()
	if not alive() then return end
	local hum = getHum()
	if hum then
		if CFG.WalkSpeedOn then hum.WalkSpeed = CFG.WalkSpeed end
		if CFG.JumpPowerOn then hum.UseJumpPower = true; hum.JumpPower = CFG.JumpPower end
	end
	if CFG.Fly then
		local root = getHRP()
		if root then
			local dir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
			root.AssemblyLinearVelocity = dir.Magnitude > 0 and (dir.Unit * CFG.FlySpeed) or Vector3.zero
		end
	end
end)
UserInputService.JumpRequest:Connect(function()
	if CFG.InfJump and alive() then local h = getHum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end)
RunService.RenderStepped:Connect(function(dt)
	if not alive() then return end
	if FOVCircle then
		local show = CFG.ShowFOV and (CFG.Aimbot or CFG.SilentAim)
		FOVCircle.Visible = show
		if show then FOVCircle.Position = getAimOrigin(); FOVCircle.Radius = CFG.Aimbot and CFG.AimbotFOV or CFG.SilentFOV end
	end
	if CFG.Aimbot then
		local active = CFG.AimbotHold and aimActive or (not CFG.AimbotHold and (IS_MOBILE and CFG.AimbotToggleMobile or true))
		if active then
			local tgt = getClosest(CFG.AimbotFOV, CFG.AimbotPart, CFG.AimbotTeamCheck, CFG.AimbotWallCheck, CFG.AimbotPrediction)
			local part = tgt and getPart(tgt.Character, CFG.AimbotPart)
			if part then
				local goal = CFrame.new(Camera.CFrame.Position, predictPos(part, CFG.AimbotPrediction))
				local alpha = math.clamp(1 - math.exp(-CFG.AimbotSmooth * 12 * dt), 0.05, 1)
				Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
			end
		end
	end
end)

-- ===================== TABS =====================
local tAim = ui:Tab("Aim")
local sAim = tAim:Section("Aimbot")
sAim:Toggle("Aimbot", false, function(v) CFG.Aimbot = v end)
sAim:Toggle(IS_MOBILE and "Hold Mode (R2)" or "Hold RMB", true, function(v) CFG.AimbotHold = v; if not v then aimActive = CFG.Aimbot end end)
if IS_MOBILE then sAim:Toggle("Toggle Aim (Mobile)", false, function(v) CFG.AimbotToggleMobile = v end) end
sAim:Toggle("Show FOV Circle", true, function(v) CFG.ShowFOV = v end)
sAim:Slider("Smoothness", 0.05, 1, 0.22, 0.01, function(v) CFG.AimbotSmooth = v end, "%.2f")
sAim:Slider("FOV", 40, 400, 160, 5, function(v) CFG.AimbotFOV = v end)
sAim:Slider("Prediction", 0, 0.35, 0.12, 0.01, function(v) CFG.AimbotPrediction = v end, "%.2f")
sAim:Dropdown("Aim Part", { "Head", "UpperTorso", "HumanoidRootPart", "Hitbox" }, "Head", function(v) CFG.AimbotPart = v end)
sAim:Toggle("Team Check", true, function(v) CFG.AimbotTeamCheck = v end)
sAim:Toggle("Wall Check", false, function(v) CFG.AimbotWallCheck = v end)
sAim:Toggle("Triggerbot", false, function(v) CFG.Triggerbot = v end)
sAim:Slider("Trigger Delay", 0, 0.3, 0.04, 0.01, function(v) CFG.TriggerDelay = v end, "%.2f s")

local tSil = ui:Tab("Silent")
local sSil = tSil:Section("Silent Aim")
sSil:Toggle("Silent Aim", false, function(v) CFG.SilentAim = v end)
sSil:Slider("Silent FOV", 50, 500, 220, 10, function(v) CFG.SilentFOV = v end)
sSil:Slider("Prediction", 0, 0.35, 0.14, 0.01, function(v) CFG.SilentPrediction = v end, "%.2f")
sSil:Dropdown("Silent Part", { "Head", "Hitbox", "UpperTorso" }, "Head", function(v) CFG.SilentPart = v end)
sSil:Slider("Hit Chance %", 10, 100, 100, 5, function(v) CFG.SilentChance = v end)
sSil:Toggle("Team Check", true, function(v) CFG.SilentTeamCheck = v end)
sSil:Toggle("Wall Check", false, function(v) CFG.SilentWallCheck = v end)

local tEsp = ui:Tab("ESP")
local sEsp = tEsp:Section("Player ESP")
sEsp:Toggle("ESP Master", true, function(v) CFG.EspEnabled = v end)
sEsp:Toggle("Chams", true, function(v) CFG.EspChams = v end)
sEsp:Toggle("Box / Highlight", true, function(v) CFG.EspBox = v end)
sEsp:Toggle("Names", true, function(v) CFG.EspNames = v end)
sEsp:Toggle("Health", true, function(v) CFG.EspHealth = v end)
sEsp:Toggle("Distance", true, function(v) CFG.EspDistance = v end)
sEsp:Toggle("Tracers", false, function(v) CFG.EspTracers = v; if not v then clearTracers() end end)
sEsp:Toggle("Skeleton", false, function(v) CFG.EspSkeleton = v end)
sEsp:Toggle("Team Check", true, function(v) CFG.EspTeamCheck = v end)
sEsp:Slider("Max Distance", 100, 2000, 800, 50, function(v) CFG.EspMaxDist = v end)

local tGun = ui:Tab("Gun Mods")
local sGun = tGun:Section("Weapons & Hitbox")
sGun:Toggle("No Recoil", false, function(v) CFG.NoRecoil = v end)
sGun:Toggle("No Spread", false, function(v) CFG.NoSpread = v end)
sGun:Toggle("Infinite Ammo", false, function(v) CFG.InfAmmo = v end)
sGun:Toggle("Rapid Fire", false, function(v) CFG.RapidFire = v end)
sGun:Toggle("Always Auto", false, function(v) CFG.AlwaysAuto = v end)
sGun:Toggle("Hitbox Expand", false, function(v) CFG.HitboxExpand = v end)
sGun:Slider("Hitbox Size", 2, 20, 8, 1, function(v) CFG.HitboxSize = v end)

local tPlr = ui:Tab("Player")
local sPlr = tPlr:Section("Movement")
sPlr:Toggle("WalkSpeed", false, function(v) CFG.WalkSpeedOn = v end)
sPlr:Slider("WalkSpeed Value", 16, 40, 22, 1, function(v) CFG.WalkSpeed = v end)
sPlr:Toggle("JumpPower", false, function(v) CFG.JumpPowerOn = v end)
sPlr:Slider("JumpPower Value", 50, 120, 60, 5, function(v) CFG.JumpPower = v end)
sPlr:Toggle("Infinite Jump", false, function(v) CFG.InfJump = v end)
sPlr:Toggle("Noclip", false, function(v) CFG.Noclip = v end)
sPlr:Toggle("Fly (WASD+Space/Ctrl)", false, function(v) CFG.Fly = v end)
sPlr:Slider("Fly Speed", 20, 120, 50, 5, function(v) CFG.FlySpeed = v end)

local tMisc = ui:Tab("Misc")
local sMisc = tMisc:Section("World & Cleanup")
sMisc:Toggle("Fullbright", false, function(v)
	CFG.Fullbright = v
	Lighting.Brightness = v and 2 or 1
	Lighting.ClockTime = v and 14 or 12
	Lighting.FogEnd = v and 1e6 or 1000
	Lighting.GlobalShadows = not v
end)
sMisc:Button("Unload Hub", function()
	env.__RemnantArsenalGen = GEN + 1
	espFolder:ClearAllChildren(); clearTracers()
	if FOVCircle then pcall(function() FOVCircle:Remove() end) end
	if ui.gui and ui.gui.Parent then ui.gui:Destroy() end
end, true)

ui:Notify("Arsenal ready (" .. (IS_MOBILE and "center FOV" or "cursor FOV") .. ")")
