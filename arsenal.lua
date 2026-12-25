--!nonstrict
--[[
	Remnant Utility | Arsenal (PlaceId 286090429)
	Full HEXIUM UI + Arsenal features
]]

repeat task.wait() until game:IsLoaded()

--==============================================================================
-- CONFIG  -  edit me
--==============================================================================
local Config = {
	MenuName = "Remnant | Arsenal",
	ToggleKey = Enum.KeyCode.RightShift,

	Width = 720,
	Height = 460,
	SidebarWidth = 170,
	CornerRadius = 12,

	Intro = true,
	IntroText = "Powered by Hexium",

	ShowStatus = true,
	StatusTitle = "Arsenal",
	StatusText = "286090429",

	Particles = true,
	ParticleCount = 40,

	Font = "rbxassetid://12187365364",
	Preset = "Greyscale",
}

local rgb = Color3.fromRGB

local Presets = {
	Greyscale = {
		Accent = rgb(238, 238, 240),
		OnAccent = rgb(14, 14, 14),
		Background = rgb(12, 12, 13),
		Sidebar = rgb(14, 14, 14),
		Panel = rgb(22, 22, 24),
		Popup = rgb(24, 24, 27),
		Text = rgb(240, 240, 242),
		Muted = rgb(138, 138, 145),
		Dim = rgb(100, 100, 106),
		Tint = rgb(255, 255, 255),
		Danger = rgb(255, 110, 110),
	},
	Midnight = {
		Accent = rgb(110, 140, 255),
		OnAccent = rgb(255, 255, 255),
		Background = rgb(10, 12, 22),
		Sidebar = rgb(13, 15, 28),
		Panel = rgb(19, 23, 40),
		Popup = rgb(23, 27, 48),
	},
	Custom = {},
}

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

LocalPlayer.Idled:Connect(function()
	if not alive() then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end)

--==============================================================================
-- THEME + HELPERS
--==============================================================================
local Theme = table.clone(Presets.Greyscale)
for name, color in Presets[Config.Preset] or {} do
	Theme[name] = color
end
Theme.Soft = Theme.Text:Lerp(Theme.Muted, 0.45)
Theme.Track = Theme.Background:Lerp(Theme.Text, 0.16)

local INTER = Config.Font
local Fonts = {
	Regular = Font.new(INTER, Enum.FontWeight.Regular),
	Medium = Font.new(INTER, Enum.FontWeight.Medium),
	SemiBold = Font.new(INTER, Enum.FontWeight.SemiBold),
	Light = Font.new(INTER, Enum.FontWeight.Light),
}

local function create(class, props, children)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		inst.BackgroundTransparency = 1
	end
	if inst:IsA("GuiButton") then
		inst.AutoButtonColor = false
	end
	if inst:IsA("TextButton") then
		inst.Text = ""
	end
	local parent = props and props.Parent
	for key, value in props or {} do
		if key ~= "Parent" then inst[key] = value end
	end
	for _, child in children or {} do child.Parent = inst end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 10), Parent = parent })
end

local function stroke(parent, alpha, color, thickness)
	return create("UIStroke", {
		Color = color or Theme.Tint, Transparency = 1 - alpha / 255, Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent,
	})
end

local function fill(parent, alpha, color)
	parent.BackgroundColor3 = color or Theme.Tint
	parent.BackgroundTransparency = 1 - alpha / 255
end

local function padding(parent, x, y)
	return create("UIPadding", {
		PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y or x), PaddingBottom = UDim.new(0, y or x), Parent = parent,
	})
end

local function list(parent, gap, horizontal)
	return create("UIListLayout", {
		Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		Parent = parent,
	})
end

local function label(parent, text, size, color, font, props)
	local inst = create("TextLabel", {
		Text = text, TextSize = size or 15, TextColor3 = color or Theme.Text, FontFace = font or Fonts.Regular,
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, (size or 15) + 5), Parent = parent,
	})
	for key, value in props or {} do inst[key] = value end
	return inst
end

local function frame(parent, size, props)
	local inst = create("Frame", { Size = size, Parent = parent })
	for key, value in props or {} do inst[key] = value end
	return inst
end

local function tween(inst, time, props, style, direction)
	local t = TweenService:Create(inst,
		TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function hover(button, onChange)
	button.MouseEnter:Connect(function() onChange(true) end)
	button.MouseLeave:Connect(function() onChange(false) end)
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function line(parent, thickness, color)
	return create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 0,
		BackgroundColor3 = color or Theme.Tint, Size = UDim2.fromOffset(0, thickness or 1), Parent = parent,
	})
end

local function placeLine(f, a, b)
	local d = b - a
	f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
	f.Size = UDim2.fromOffset(d.Magnitude, f.Size.Y.Offset)
	f.Rotation = math.deg(math.atan2(d.Y, d.X))
end

local function dot(parent, diameter, color)
	local f = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(diameter, diameter),
		BackgroundTransparency = 0, BackgroundColor3 = color or Theme.Tint, Parent = parent,
	})
	create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
	return f
end

local reported = {}
local function safeCall(context, fn, ...)
	if not fn then return end
	local ok, err = xpcall(fn, debug.traceback, ...)
	if ok then return end
	warn(`[{Config.MenuName}] "{context.name}" failed:\n{err}`)
	if not reported[context.name] then
		reported[context.name] = true
		context.ui:Notify(`{context.name} failed (see console)`)
	end
end

--==============================================================================
-- LOGO & ICONS
--==============================================================================
local Logo = {}
do
	local PIECES = {
		{ {222,178},{268,176},{322,216},{385,127},{442,115},{350,238},{354,268},{280,270},{296,240} },
		{ {208,357},{232,310},{296,297},{268,340} },
		{ {343,290},{385,283},{423,322},{398,333} },
	}
	local CX, CY, H, ASPECT = 325, 236, 242, 234 / 242

	function Logo.mark(parent, size, color)
		local s = size / H
		local width = size * ASPECT
		local root = frame(parent, UDim2.fromOffset(width, size))
		local pieces = {}
		for index, raw in PIECES do
			local points, minY, maxY, sx, sy = {}, math.huge, -math.huge, 0, 0
			for _, p in raw do
				local v = Vector2.new((p[1] - CX) * s + width / 2, (p[2] - CY) * s + size / 2)
				table.insert(points, v)
				minY, maxY = math.min(minY, v.Y), math.max(maxY, v.Y)
				sx += v.X; sy += v.Y
			end
			local piece = frame(root, UDim2.fromScale(1, 1))
			for y = math.floor(minY), math.ceil(maxY) do
				local scan, hits = y + 0.5, {}
				for i = 1, #points do
					local a, b = points[i], points[i % #points + 1]
					if (a.Y <= scan) ~= (b.Y <= scan) then
						table.insert(hits, a.X + (scan - a.Y) / (b.Y - a.Y) * (b.X - a.X))
					end
				end
				table.sort(hits)
				for i = 1, #hits - 1, 2 do
					frame(piece, UDim2.fromOffset(math.max(1, hits[i + 1] - hits[i]), 1), {
						Position = UDim2.fromOffset(hits[i], y), BackgroundTransparency = 0,
						BackgroundColor3 = color or Theme.Tint,
					})
				end
			end
			pieces[index] = {
				frame = piece,
				dir = (Vector2.new(sx, sy) / #points - Vector2.new(width / 2, size / 2)).Unit,
			}
		end
		return root, pieces
	end
end

local function drawIcon(parent, name)
	local root = frame(parent, UDim2.fromOffset(18, 18))
	local fills, strokes = {}, {}
	local function L(x1, y1, x2, y2, th)
		local f = line(root, th or 1.5)
		placeLine(f, Vector2.new(x1, y1), Vector2.new(x2, y2))
		table.insert(fills, f)
	end
	local function D(x, y, d)
		local f = dot(root, d)
		f.Position = UDim2.fromOffset(x, y)
		table.insert(fills, f)
	end
	local function R(x, y, w, h, r)
		local f = frame(root, UDim2.fromOffset(w, h), { Position = UDim2.fromOffset(x, y) })
		corner(f, r or 2)
		table.insert(strokes, stroke(f, 255, Theme.Tint, 1.4))
	end
	local function poly(pts)
		for i = 1, #pts, 2 do
			local j = (i + 1) % #pts + 1
			L(pts[i], pts[i + 1], pts[j], pts[j + 1], 1.3)
		end
	end

	if name == "Home" then L(2, 8, 9, 1); L(9, 1, 16, 8); R(4, 7, 10, 9)
	elseif name == "Grid" then R(2, 2, 5, 5); R(11, 2, 5, 5); R(2, 11, 5, 5); R(11, 11, 5, 5)
	elseif name == "Notes" then R(3, 1, 12, 16); L(6, 6, 12, 6); L(6, 9, 12, 9); L(6, 12, 12, 12)
	elseif name == "Gear" then
		R(5, 5, 8, 8, 8)
		for i = 0, 7 do
			local c, s = math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)
			L(9 + c * 6, 9 + s * 6, 9 + c * 8.5, 9 + s * 8.5, 2)
		end
	elseif name == "Sliders" then L(1, 4, 17, 4); D(6, 4, 5); L(1, 9, 17, 9); D(12, 9, 5); L(1, 14, 17, 14); D(8, 14, 5)
	elseif name == "Bolt" then poly({ 11,1, 4,10, 9,10, 7,17, 14,8, 9,8 })
	elseif name == "Star" then poly({ 9,1, 11,7, 17,7, 12,11, 14,16, 9,13, 4,16, 6,11, 1,7, 7,7 })
	elseif name == "User" then R(6, 2, 6, 6, 6); R(3, 11, 12, 6, 6)
	else R(2, 2, 14, 14, 14) end

	return function(color)
		for _, f in fills do f.BackgroundColor3 = color end
		for _, s in strokes do s.Color = color end
	end
end

--==============================================================================
-- WIDGET BASE & SECTION
--==============================================================================
local Widget = {}
Widget.__index = Widget
function Widget:Get() return self.bound and self.bound[self.key] or self.value end
function Widget:Set(value, silent)
	if self.bound then self.bound[self.key] = value else self.value = value end
	self.shown = value
	if self.render then self.render(value) end
	if not silent then
		for _, fn in self.listeners do safeCall({ ui = self.ui, name = self.name }, fn, value) end
	end
	return self
end
function Widget:OnChange(fn) table.insert(self.listeners, fn); return self end
function Widget:Bind(tbl, key) self.bound, self.key = tbl, key; self.shown = tbl[key]; if self.render then self.render(self.shown) end; return self end
function Widget:Tooltip(text) self.tooltip = text; return self end
function Widget:Description(text) label(self.body, text, 13, Theme.Dim, Fonts.Regular, { LayoutOrder = 2, TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y }); return self end
function Widget:EnabledIf(fn) self.enabledIf = fn; return self end
function Widget:VisibleIf(fn) self.visibleIf = fn; return self end

local Section = {}
Section.__index = Section

function Section:_widget(name, height, initial)
	local ui = self.ui
	self.order += 1
	local holder = frame(self.card, UDim2.fromScale(1, 0), { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self.order })
	local body = frame(holder, UDim2.fromScale(1, 0), { AutomaticSize = Enum.AutomaticSize.Y })
	list(body, 4)
	local row = frame(body, UDim2.new(1, 0, 0, height), { LayoutOrder = 1 })
	local w = setmetatable({ ui = ui, name = name, value = initial, shown = initial, holder = holder, body = body, listeners = {} }, Widget)
	self.column.weight += height + 10
	table.insert(ui.widgets, w)
	holder.MouseEnter:Connect(function()
		local token = {}; ui.tipToken = token
		task.delay(0.4, function() if ui.tipToken == token and w.tooltip then ui:_showTip(w.tooltip) end end)
	end)
	holder.MouseLeave:Connect(function() ui.tipToken = nil; ui.tip.Visible = false end)
	return w, row
end

local function styledButton(parent, text, variant)
	local styles = {
		Primary   = { bg = Theme.Accent, rest = 0, over = 0, text = Theme.OnAccent, line = 0 },
		Secondary = { bg = Theme.Tint, rest = 8, over = 22, text = Theme.Text, line = 30 },
		Ghost     = { bg = Theme.Tint, rest = 0, over = 14, text = Theme.Soft, line = 0 },
		Danger    = { bg = Theme.Danger, rest = 16, over = 40, text = Theme.Danger:Lerp(Theme.Text, 0.4), line = 70 },
	}
	local s = styles[variant or "Secondary"] or styles.Secondary
	local button = create("TextButton", { Text = text, FontFace = Fonts.Medium, TextSize = 15, TextColor3 = s.text, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Parent = parent })
	corner(button, 10)
	fill(button, variant == "Primary" and 255 or s.rest, s.bg)
	if s.line > 0 then stroke(button, s.line, variant == "Danger" and Theme.Danger or Theme.Tint) end
	local scale = create("UIScale", { Parent = button })
	hover(button, function(on)
		tween(button, 0.15, {
			BackgroundTransparency = variant == "Primary" and 0 or 1 - (on and s.over or s.rest) / 255,
			BackgroundColor3 = variant == "Primary" and (on and s.bg:Lerp(Color3.new(1, 1, 1), 0.2) or s.bg) or s.bg,
		})
		if not on then tween(scale, 0.1, { Scale = 1 }) end
	end)
	button.InputBegan:Connect(function(i) if isPress(i) then tween(scale, 0.08, { Scale = 0.97 }) end end)
	button.InputEnded:Connect(function(i) if isPress(i) then tween(scale, 0.12, { Scale = 1 }) end end)
	return button
end

function Section:Button(text, fn, variant)
	local w, row = self:_widget(text, 40)
	styledButton(row, text, variant).Activated:Connect(function() safeCall({ ui = self.ui, name = text }, fn) end)
	return w
end

function Section:Toggle(text, initial, fn)
	local w, row = self:_widget(text, 34, initial == true)
	local hit = create("TextButton", { Size = UDim2.fromScale(1, 1), Parent = row })
	label(hit, text, 15, Theme.Text, Fonts.Regular, { Size = UDim2.new(1, -54, 1, 0) })
	local track = frame(hit, UDim2.fromOffset(44, 24), { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), BackgroundTransparency = 0 })
	corner(track, 12); stroke(track, 40)
	local knob = dot(track, 16)
	w.render = function(on)
		tween(track, 0.2, { BackgroundColor3 = on and Theme.Accent or Theme.Track })
		tween(knob, 0.25, { Position = UDim2.new(0, on and 32 or 12, 0.5, 0), BackgroundColor3 = on and Theme.OnAccent or Theme.Soft }, Enum.EasingStyle.Back)
	end
	hit.Activated:Connect(function() w:Set(not w:Get()) end)
	w.render(w.value)
	if fn then w:OnChange(fn) end
	return w
end

local function draggable(ui, area, onMove, onRelease)
	area.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		local function send(pos, first)
			local rel = Vector2.new(pos.X, pos.Y) - area.AbsolutePosition
			onMove(math.clamp(rel.X / area.AbsoluteSize.X, 0, 1), math.clamp(rel.Y / area.AbsoluteSize.Y, 0, 1), pos, first)
		end
		ui.drag = { move = send, release = onRelease }
		send(input.Position, true)
	end)
end

function Section:Slider(text, min, max, initial, fn, fmt)
	local w, row = self:_widget(text, 48, initial)
	label(row, text, 15, Theme.Text)
	local readout = label(row, "", 15, Theme.Muted, Fonts.Regular, { TextXAlignment = Enum.TextXAlignment.Right })
	local hit = create("TextButton", { Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 24), Parent = row })
	local track = frame(hit, UDim2.new(1, 0, 0, 4), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) }); fill(track, 22); corner(track, 2)
	local bar = frame(track, UDim2.fromScale(0, 1), { BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent }); corner(bar, 2)
	local knob = dot(track, 14, Theme.Accent)
	w.render = function(v)
		local t = math.clamp((v - min) / (max - min), 0, 1)
		tween(bar, 0.1, { Size = UDim2.fromScale(t, 1) })
		tween(knob, 0.1, { Position = UDim2.fromScale(t, 0.5) })
		readout.Text = string.format(fmt or "%.0f", v)
	end
	local step = (max - min) > 10 and 1 or 0.01
	function w:Step(s) step = s; return self end
	draggable(self.ui, hit, function(x)
		local v = math.clamp(math.round((min + (max - min) * x) / step) * step, min, max)
		if v ~= w:Get() then w:Set(v) end
	end)
	w.render(initial)
	if fn then w:OnChange(fn) end
	return w
end

function Section:Dropdown(text, options, initial, fn)
	local w, row = self:_widget(text, 66, initial or 1)
	row.AutomaticSize = Enum.AutomaticSize.Y; list(row, 6)
	label(row, text, 15, Theme.Text, Fonts.Regular, { LayoutOrder = 1 })
	local field = create("TextButton", { Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 2, Parent = row }); fill(field, 8); corner(field, 10); stroke(field, 28)
	local current = label(field, "", 15, Theme.Text, Fonts.Regular, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -48, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	local chevron = label(field, "⌄", 18, Theme.Soft, Fonts.Regular, { Position = UDim2.new(1, -30, 0, -3), Size = UDim2.new(0, 18, 1, 0) })
	local menu = frame(row, UDim2.new(1, 0, 0, 0), { LayoutOrder = 3, ClipsDescendants = true, Visible = false, BackgroundTransparency = 0, BackgroundColor3 = Theme.Popup }); corner(menu, 10); stroke(menu, 30); padding(menu, 6); list(menu, 2)
	local open = false
	local function setOpen(v)
		open = v; if open then menu.Visible = true end
		local t = tween(menu, 0.18, { Size = UDim2.new(1, 0, 0, open and #options * 34 + 10 or 0) })
		chevron.Rotation = open and 180 or 0
		t.Completed:Connect(function() if not open then menu.Visible = false end end)
	end
	field.Activated:Connect(function() setOpen(not open) end)
	local rows = {}
	for i, option in options do
		local item = create("TextButton", { Size = UDim2.new(1, 0, 0, 32), LayoutOrder = i, Parent = menu }); corner(item, 7)
		rows[i] = label(item, option, 15, Theme.Soft, Fonts.Regular, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -12, 1, 0) })
		hover(item, function(on) fill(item, on and 14 or 0) end)
		item.Activated:Connect(function() setOpen(false); if i ~= w:Get() then w:Set(i) end end)
	end
	w.render = function(index) current.Text = options[index] or ""; for i, r in rows do r.TextColor3 = i == index and Theme.Text or Theme.Soft end end
	w.render(w.value)
	if fn then w:OnChange(function(i) fn(i, options[i]) end) end
	return w
end

function Section:Label(text, muted)
	local w, row = self:_widget(text, 20)
	row.AutomaticSize = Enum.AutomaticSize.Y
	label(row, text, 15, muted and Theme.Muted or Theme.Text, Fonts.Regular, { TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y })
	return w
end

--==============================================================================
-- HEXIUM WINDOW
--==============================================================================
local Hexium = {}
Hexium.__index = Hexium
local Tab = {}
Tab.__index = Tab
local WIDTH, HEIGHT, TITLE_H, SIDEBAR_W = Config.Width, Config.Height, 38, Config.SidebarWidth

function Hexium.new()
	local parentGui
	if typeof(gethui) == "function" then
		pcall(function() parentGui = gethui() end)
	end
	if not parentGui then
		parentGui = CoreGui
	end
	local old = parentGui:FindFirstChild("HexiumUI"); if old then old:Destroy() end

	local self = setmetatable({
		tabs = {}, widgets = {}, keybinds = {}, connections = {}, current = 0,
		toggleKey = Config.ToggleKey,
		Visuals = { particles = Config.Particles, mouseInteraction = true, reduceMotion = false, count = Config.ParticleCount, linkDistance = 90, force = 1, brightness = 1 },
	}, Hexium)

	self.gui = create("ScreenGui", { Name = "HexiumUI", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 500, Parent = parentGui })
	self.window = frame(self.gui, UDim2.fromOffset(WIDTH, HEIGHT), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 0, BackgroundColor3 = Theme.Background, ClipsDescendants = true, Active = true })
	corner(self.window, Config.CornerRadius); stroke(self.window, 30)
	self.scale = create("UIScale", { Parent = self.window })

	self.particleLayer = frame(self.window, UDim2.fromScale(1, 1))
	self:_buildTitleBar()
	self:_buildSidebar()
	self.content = frame(self.window, UDim2.new(1, -SIDEBAR_W, 1, -TITLE_H), { Position = UDim2.fromOffset(SIDEBAR_W, TITLE_H), ClipsDescendants = true })

	self.tip = label(self.gui, "", 13, Theme.Text, Fonts.Regular, { Visible = false, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(), ZIndex = 20, BackgroundTransparency = 0, BackgroundColor3 = Theme.Popup })
	padding(self.tip, 12, 8); corner(self.tip, 8); stroke(self.tip, 30)

	self.toasts = frame(self.gui, UDim2.new(0, 320, 1, -48), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 24), ZIndex = 30 })
	local toastLayout = list(self.toasts, 10); toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom; toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

	self:_startInput(); self:_startParticles(); self:_startLoop()
	self.gui.Destroying:Connect(function() for _, c in self.connections do c:Disconnect() end; table.clear(self.connections) end)
	if Config.Intro then self:_playIntro() end
	return self
end

function Hexium:_connect(signal, fn) table.insert(self.connections, signal:Connect(fn)) end

function Hexium:_buildTitleBar()
	local bar = frame(self.window, UDim2.new(1, 0, 0, TITLE_H), { Active = true, ZIndex = 3 })
	fill(bar, 200, Theme.Sidebar)
	label(bar, Config.MenuName, 15, Theme.Text, Fonts.SemiBold, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -120, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	fill(frame(bar, UDim2.new(1, 0, 0, 1), { Position = UDim2.new(0, 0, 1, -1) }), 22)

	local function chrome(text, offset, onClick)
		local button = create("TextButton", { Text = text, TextSize = 18, TextColor3 = Theme.Muted, FontFace = Fonts.Regular, Size = UDim2.fromOffset(46, TITLE_H), Position = UDim2.new(1, offset, 0, 0), Parent = bar })
		hover(button, function(on) button.TextColor3 = on and Theme.Text or Theme.Muted; fill(button, on and 20 or 0) end)
		button.Activated:Connect(onClick)
	end
	local reopen = create("TextButton", { Text = Config.MenuName, TextSize = 14, FontFace = Fonts.Medium, TextColor3 = Theme.Text, Visible = false, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 34), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), BackgroundTransparency = 0, BackgroundColor3 = Theme.Panel, Parent = self.gui })
	padding(reopen, 16, 0); corner(reopen, 10); stroke(reopen, 40)
	reopen.Activated:Connect(function() self.window.Visible = true end)
	self:_connect(self.window:GetPropertyChangedSignal("Visible"), function() reopen.Visible = not self.window.Visible end)

	chrome("−", -92, function() self.window.Visible = false end)
	chrome("×", -46, function() self:Destroy() end)

	bar.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		local start, origin = input.Position, self.window.Position
		self.drag = { move = function(pos) local d = pos - start; self.window.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y) end }
	end)
end

function Hexium:_buildSidebar()
	local side = frame(self.window, UDim2.new(0, SIDEBAR_W, 1, -TITLE_H), { Position = UDim2.fromOffset(0, TITLE_H) })
	fill(side, 225, Theme.Sidebar); fill(frame(side, UDim2.new(0, 1, 1, 0), { Position = UDim2.new(1, -1, 0, 0) }), 22)
	self.nav = create("ScrollingFrame", { Size = UDim2.new(1, -16, 1, Config.ShowStatus and -76 or -16), Position = UDim2.fromOffset(8, 8), ScrollBarThickness = 0, CanvasSize = UDim2.new(), Parent = side })
	self.pill = frame(self.nav, UDim2.new(1, 0, 0, 36), {}); fill(self.pill, 18); corner(self.pill, 10)
	local accent = frame(self.pill, UDim2.new(0, 3, 0, 18), { Position = UDim2.new(0, 1, 0, 9), BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent }); corner(accent, 2)
	if not Config.ShowStatus then return end
	local card = frame(side, UDim2.new(1, -16, 0, 52), { Position = UDim2.new(0, 8, 1, -60) }); fill(card, 8); corner(card, 10); stroke(card, 22)
	dot(card, 7, Theme.Accent).Position = UDim2.fromOffset(16, 18)
	label(card, Config.StatusTitle, 13, Theme.Text, Fonts.Medium, { Position = UDim2.fromOffset(28, 9) })
	label(card, Config.StatusText, 11, Theme.Dim, Fonts.Regular, { Position = UDim2.fromOffset(28, 28) })
end

function Hexium:Tab(name, icon, subtitle, columns)
	local page = create("ScrollingFrame", { Size = UDim2.fromScale(1, 1), Visible = false, ScrollBarThickness = 4, ScrollBarImageTransparency = 0.8, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Parent = self.content })
	padding(page, 16); list(page, 10)
	local tab = setmetatable({ ui = self, name = name, page = page, columns = {} }, Tab)
	table.insert(self.tabs, tab)
	local index = #self.tabs
	local button = create("TextButton", { Size = UDim2.new(1, 0, 0, 36), Position = UDim2.fromOffset(0, (index - 1) * 40), ZIndex = 2, Parent = self.nav })
	local recolor = drawIcon(button, icon)
	button:FindFirstChildOfClass("Frame").Position = UDim2.fromOffset(10, 9)
	local caption = label(button, name, 14, Theme.Muted, Fonts.Medium, { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36, 1, 0) })
	tab.highlight = function(color) caption.TextColor3 = color; recolor(color) end
	tab.highlight(Theme.Muted)
	hover(button, function(on) if self.current ~= index then tab.highlight(on and Theme.Soft or Theme.Muted) end end)
	button.Activated:Connect(function() self:Select(index) end)
	self.nav.CanvasSize = UDim2.fromOffset(0, index * 40)
	label(page, name, 20, Theme.Text, Fonts.SemiBold, { LayoutOrder = 1 })
	if subtitle then label(page, subtitle, 13, Theme.Muted, Fonts.Regular, { LayoutOrder = 2 }) end
	local body = frame(page, UDim2.fromScale(1, 0), { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3 })
	local count = columns or 2
	for i = 1, count do
		local column = frame(body, UDim2.new(1 / count, -16 * (count - 1) / count, 0, 0), { AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new((i - 1) / count, (i - 1) * 16 / count, 0, 0) })
		list(column, 16); tab.columns[i] = { frame = column, weight = 0 }
	end
	if index == 1 then self:Select(1) end
	return tab
end

function Tab:Section(title, columnIndex)
	local column = columnIndex and self.columns[columnIndex] or self.columns[1]
	column.weight += 80
	local card = frame(column.frame, UDim2.fromScale(1, 0), { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = column.weight })
	fill(card, 215, Theme.Panel); corner(card, 12); stroke(card, 22); padding(card, 16); list(card, 10)
	if title and title ~= "" then label(card, string.upper(title), 11, Theme.Muted, Fonts.SemiBold, { LayoutOrder = 0 }) end
	return setmetatable({ ui = self.ui, card = card, column = column, order = 0 }, Section)
end

function Hexium:Select(target)
	local tab = self.tabs[target]; if not tab or target == self.current then return end
	local prev = self.tabs[self.current]; if prev then prev.page.Visible = false; prev.highlight(Theme.Muted) end
	self.current = target; tab.highlight(Theme.Text); tab.page.Visible = true
	tween(self.pill, 0.25, { Position = UDim2.fromOffset(0, (target - 1) * 40) }, Enum.EasingStyle.Cubic)
end

function Hexium:Notify(text)
	local slot = frame(self.toasts, UDim2.fromOffset(TextService:GetTextSize(text, 15, Enum.Font.GothamMedium, Vector2.new(1000, 40)).X + 70, 50))
	local toast = frame(slot, UDim2.fromScale(1, 1), { Position = UDim2.fromScale(1.3, 0), BackgroundTransparency = 0, BackgroundColor3 = Theme.Accent })
	corner(toast, 12); Logo.mark(toast, 16, Theme.OnAccent).Position = UDim2.fromOffset(16, 17)
	label(toast, text, 15, Theme.OnAccent, Fonts.Medium, { Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -44, 1, 0) })
	tween(toast, 0.45, { Position = UDim2.new() }, Enum.EasingStyle.Back)
	task.delay(2.4, function() tween(toast, 0.35, { Position = UDim2.fromScale(1.3, 0) }); task.wait(0.4); slot:Destroy() end)
end

function Hexium:_showTip(text)
	local m = UserInputService:GetMouseLocation()
	self.tip.Text = text; self.tip.Position = UDim2.fromOffset(m.X + 14, m.Y + 14); self.tip.Visible = true
end

function Hexium:_startInput()
	self:_connect(UserInputService.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			self.mouse = Vector2.new(input.Position.X, input.Position.Y)
			if self.drag then self.drag.move(input.Position) end
		end
	end)
	self:_connect(UserInputService.InputEnded, function(input)
		if isPress(input) and self.drag then if self.drag.release then self.drag.release() end; self.drag = nil end
	end)
	self:_connect(UserInputService.InputBegan, function(input, processed)
		if not processed and input.KeyCode == self.toggleKey then self.window.Visible = not self.window.Visible end
	end)
end

function Hexium:_startParticles()
	local V, layer, dots, lines, rng = self.Visuals, self.particleLayer, {}, {}, Random.new()
	self:_connect(RunService.RenderStepped, function(dt)
		layer.Visible = V.particles
		if not (V.particles and self.window.Visible) then return end
		local count = math.floor(V.count)
		while #dots < count do
			local a, sp = rng:NextNumber(0, math.pi * 2), rng:NextNumber(6, 20)
			local g = dot(layer, rng:NextNumber(2, 4), Theme.Accent); g.BackgroundTransparency = rng:NextNumber(0.4, 0.7)
			table.insert(dots, { gui = g, v = Vector2.new(math.cos(a), math.sin(a)) * sp, p = Vector2.new(rng:NextNumber(0, WIDTH), rng:NextNumber(0, HEIGHT)) })
		end
		while #dots > count do table.remove(dots).gui:Destroy() end
		for _, d in dots do d.p += d.v * dt; d.p = Vector2.new(d.p.X % WIDTH, d.p.Y % HEIGHT); d.gui.Position = UDim2.fromOffset(d.p.X, d.p.Y) end
		local used = 0
		for i = 1, #dots do for j = i + 1, #dots do
			local dist = (dots[i].p - dots[j].p).Magnitude
			if dist < V.linkDistance and used < 120 then
				used += 1; local l = lines[used] or line(layer, 1, Theme.Accent); lines[used] = l
				l.Visible = true; l.BackgroundTransparency = 1 - (1 - dist / V.linkDistance) * 0.22; placeLine(l, dots[i].p, dots[j].p)
			end
		end end
		for i = used + 1, #lines do lines[i].Visible = false end
	end)
end

function Hexium:_startLoop()
	self:_connect(RunService.Heartbeat, function()
		local c = Workspace.CurrentCamera
		if c then local s = c.ViewportSize; self.scale.Scale = math.min(1, (s.X - 24) / WIDTH, (s.Y - 24) / HEIGHT) end
	end)
end

function Hexium:_playIntro()
	local screen = create("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Theme.Background, ZIndex = 50, Parent = self.window })
	corner(screen, Config.CornerRadius)
	local caption = label(screen, Config.IntroText, 18, Theme.Text, Fonts.Medium, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), TextXAlignment = Enum.TextXAlignment.Center })
	task.delay(1.1, function() if screen.Parent then tween(screen, 0.4, { GroupTransparency = 1 }); task.wait(0.45); if screen.Parent then screen:Destroy() end end end)
end

function Hexium:Destroy() self.gui:Destroy() end

--==============================================================================
-- ARSENAL CONFIG & LOGIC
--==============================================================================
local CFG = {
	Aimbot = false, AimbotHold = true, AimbotToggleMobile = false, AimbotSmooth = 0.22, AimbotFOV = 160,
	AimbotPart = "Head", AimbotTeamCheck = true, AimbotWallCheck = false, AimbotPrediction = 0.12, ShowFOV = true,
	SilentAim = false, SilentFOV = 220, SilentPart = "Head", SilentTeamCheck = true, SilentChance = 100, SilentPrediction = 0.14, SilentWallCheck = false,
	Triggerbot = false, TriggerDelay = 0.04,
	EspEnabled = true, EspChams = true, EspBox = true, EspNames = true, EspHealth = true, EspDistance = true, EspTracers = false, EspSkeleton = false, EspTeamCheck = true, EspMaxDist = 800,
	NoRecoil = false, NoSpread = false, InfAmmo = false, RapidFire = false, AlwaysAuto = false,
	HitboxExpand = false, HitboxSize = 8,
	WalkSpeedOn = false, WalkSpeed = 22, JumpPowerOn = false, JumpPower = 60, InfJump = false, Noclip = false, Fly = false, FlySpeed = 50,
	Fullbright = false,
}

local aimActive, origHeadSizes, tracerLines, FOVCircle = false, {}, {}, nil
local espParent = (typeof(gethui) == "function" and gethui()) or CoreGui
local espFolder = espParent:FindFirstChild("HexiumArsenalESP") or Instance.new("Folder")
espFolder.Name = "HexiumArsenalESP"; espFolder:ClearAllChildren(); espFolder.Parent = espParent

local function getChar(p) return (p or LocalPlayer).Character end
local function getHRP(ch) ch = ch or getChar(); return ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso")) end
local function getHum(ch) ch = ch or getChar(); return ch and ch:FindFirstChildOfClass("Humanoid") end
local function isAlive(p) local ch, h = getChar(p), getHum(getChar(p)); return ch and h and h.Health > 0 end
local function isEnemy(p) if not LocalPlayer.Team or not p.Team then return true end; return p.Team ~= LocalPlayer.Team end
local function getPart(ch, name) if not ch then return nil end; return name == "Hitbox" and (ch:FindFirstChild("Hitbox") or ch:FindFirstChild("Head") or getHRP(ch)) or (ch:FindFirstChild(name) or ch:FindFirstChild("Head") or getHRP(ch)) end
local function getAimOrigin() local vs = Camera.ViewportSize; return IS_MOBILE and Vector2.new(vs.X * 0.5, vs.Y * 0.5) or UserInputService:GetMouseLocation() end
local function visibleCheck(part)
	local o = Camera.CFrame.Position; local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.FilterDescendantsInstances = { getChar(), Camera }
	local r = Workspace:Raycast(o, part.Position - o, p); return not r or r.Instance:IsDescendantOf(part.Parent)
end
local function predictPos(part, pred)
	if not part or pred <= 0 then return part and part.Position end
	local vel = part.AssemblyLinearVelocity or (getHRP(part.Parent) and getHRP(part.Parent).AssemblyLinearVelocity) or Vector3.zero
	return part.Position + vel * pred
end
local function getClosest(maxFOV, partName, teamCheck, doWall, pred)
	local o, best, bestScore = getAimOrigin(), nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and isAlive(plr) and (not teamCheck or isEnemy(plr)) then
			local ch = plr.Character; local part = getPart(ch, partName)
			if part and (not doWall or visibleCheck(part)) then
				local sp, on = Camera:WorldToViewportPoint(predictPos(part, pred or 0))
				if on and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - o).Magnitude
					if d <= maxFOV then
						local root = getHRP(ch); local score = d + (root and (root.Position - Camera.CFrame.Position).Magnitude * 0.015 or 0)
						if score < bestScore then bestScore = score; best = plr end
					end
				end
			end
		end
	end
	return best
end

if typeof(Drawing) == "table" or typeof(Drawing) == "userdata" then
	pcall(function() FOVCircle = Drawing.new("Circle"); FOVCircle.Thickness = 1.5; FOVCircle.NumSides = 64; FOVCircle.Filled = false; FOVCircle.Transparency = 0.65; FOVCircle.Color = Color3.fromRGB(238, 238, 240); FOVCircle.Visible = false end)
end

UserInputService.InputBegan:Connect(function(i, gp)
	if gp or not alive() then return end
	if IS_MOBILE then if (i.KeyCode == Enum.KeyCode.ButtonR2 or i.KeyCode == Enum.KeyCode.ButtonL2) and CFG.Aimbot and CFG.AimbotHold then aimActive = true end
	elseif i.UserInputType == Enum.UserInputType.MouseButton2 and CFG.Aimbot and CFG.AimbotHold then aimActive = true end
end)
UserInputService.InputEnded:Connect(function(i)
	if not alive() then return end
	if IS_MOBILE then if (i.KeyCode == Enum.KeyCode.ButtonR2 or i.KeyCode == Enum.KeyCode.ButtonL2) and CFG.AimbotHold then aimActive = false end
	elseif i.UserInputType == Enum.UserInputType.MouseButton2 and CFG.AimbotHold then aimActive = false end
end)

if typeof(hookmetamethod) == "function" then
	local old; old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		local method, args = getnamecallmethod(), { ... }
		if checkcaller and checkcaller() then return old(self, ...) end
		if not alive() or not CFG.SilentAim or method ~= "FireServer" then return old(self, ...) end
		if CFG.SilentChance < 100 and math.random(1, 100) > CFG.SilentChance then return old(self, ...) end
		local tgt = getClosest(CFG.SilentFOV, CFG.SilentPart, CFG.SilentTeamCheck, CFG.SilentWallCheck, CFG.SilentPrediction)
		local hb = tgt and getPart(tgt.Character, CFG.SilentPart); if not hb then return old(self, ...) end
		local predPos, name = predictPos(hb, CFG.SilentPrediction), tostring(self)
		if name == "HitPart" then args[1] = hb; return old(self, unpack(args))
		elseif name == "Fire" then args[1] = predPos; return old(self, unpack(args))
		elseif name == "CreateProjectile" then pcall(function() args[18]=hb; args[19]=predPos; args[17]=predPos; args[4]=CFrame.new(predPos); args[10]=predPos; args[3]=predPos end); return old(self, unpack(args))
		elseif name == "Trail" then pcall(function() if type(args[1])=="table" then args[1][6]=hb; args[1][2]=predPos end end); return old(self, unpack(args))
		elseif name == "ReplicateProjectile" then pcall(function() if type(args[1])=="table" then args[1][3]=predPos; args[1][4]=predPos; args[1][10]=predPos end end); return old(self, unpack(args)) end
		return old(self, ...)
	end))
end

task.spawn(function()
	while alive() do
		if CFG.Triggerbot then
			local o = getAimOrigin(); local u = Camera:ViewportPointToRay(o.X, o.Y)
			local p = RaycastParams.new(); p.FilterDescendantsInstances = { getChar() }; p.FilterType = Enum.RaycastFilterType.Exclude
			local hit = Workspace:Raycast(u.Origin, u.Direction * 600, p)
			if hit and hit.Instance then
				local plr = Players:GetPlayerFromCharacter(hit.Instance:FindFirstAncestorOfClass("Model"))
				if plr and plr ~= LocalPlayer and isAlive(plr) and isEnemy(plr) then
					task.wait(CFG.TriggerDelay)
					pcall(function() if mouse1press then mouse1press(); task.wait(0.03); mouse1release() end end)
				end
			end
		end
		task.wait(0.03)
	end
end)

local SKELETON = { {"Head","UpperTorso"},{"Head","Torso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"UpperTorso","RightUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"RightUpperArm","RightLowerArm"},{"LowerTorso","LeftUpperLeg"},{"LowerTorso","RightUpperLeg"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"} }
local function clearTracers() for _, l in ipairs(tracerLines) do pcall(function() l:Remove() end) end; table.clear(tracerLines) end
local function refreshESP()
	espFolder:ClearAllChildren(); clearTracers()
	if not CFG.EspEnabled then return end
	local myRoot = getHRP(); if not myRoot then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and isAlive(plr) and (not CFG.EspTeamCheck or isEnemy(plr)) then
			local ch, hrp, hum = plr.Character, getHRP(plr.Character), getHum(plr.Character)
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
								local beam = Instance.new("Beam"); beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1, beam.FaceCamera, beam.Color, beam.Transparency, beam.Parent = Instance.new("Attachment", a), Instance.new("Attachment", b), 0.07, 0.07, true, ColorSequence.new(col), NumberSequence.new(0.25), espFolder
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

task.spawn(function()
	while alive() do
		if CFG.NoRecoil or CFG.NoSpread or CFG.InfAmmo or CFG.RapidFire or CFG.AlwaysAuto then
			local gun = getChar() and (getChar():FindFirstChild("Gun") or getChar():FindFirstChildOfClass("Tool"))
			if gun then pcall(function()
				for _, v in ipairs(gun:GetDescendants()) do
					local n = v.Name:lower()
					if CFG.NoRecoil and n:find("recoil") and (v:IsA("NumberValue") or v:IsA("IntValue")) then v.Value = 0 end
					if CFG.NoSpread and n:find("spread") and (v:IsA("NumberValue") or v:IsA("IntValue")) then v.Value = 0 end
					if CFG.InfAmmo and (v.Name=="Ammo" or v.Name=="StoredAmmo" or v.Name=="MaxAmmo") and (v:IsA("NumberValue") or v:IsA("IntValue")) then v.Value = 999 end
					if CFG.RapidFire and (v.Name=="FireRate" or v.Name=="ShootRate" or v.Name=="Cooldown") and (v:IsA("NumberValue") or v:IsA("IntValue")) then v.Value = 0.01 end
				end
				if CFG.AlwaysAuto then local mode = gun:FindFirstChild("FireMode") or gun:FindFirstChild("Mode"); if mode and mode:IsA("StringValue") then mode.Value = "Auto" end end
			end) end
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

RunService.Stepped:Connect(function()
	if not alive() or not CFG.Noclip then return end
	local c = getChar(); if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
end)
RunService.Heartbeat:Connect(function()
	if not alive() then return end
	local hum = getHum()
	if hum then if CFG.WalkSpeedOn then hum.WalkSpeed = CFG.WalkSpeed end; if CFG.JumpPowerOn then hum.UseJumpPower = true; hum.JumpPower = CFG.JumpPower end end
	if CFG.Fly and getHRP() then
		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
		getHRP().AssemblyLinearVelocity = dir.Magnitude > 0 and (dir.Unit * CFG.FlySpeed) or Vector3.zero
	end
end)
UserInputService.JumpRequest:Connect(function() if CFG.InfJump and alive() and getHum() then getHum():ChangeState(Enum.HumanoidStateType.Jumping) end end)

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
				Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, predictPos(part, CFG.AimbotPrediction)), math.clamp(1 - math.exp(-CFG.AimbotSmooth * 12 * dt), 0.05, 1))
			end
		end
	end
end)

--==============================================================================
-- MENU
--==============================================================================
local ui = Hexium.new()

local tAim = ui:Tab("Aim", "Bolt", "Aimbot & triggerbot")
local sAim = tAim:Section("Aimbot", 1)
sAim:Toggle("Aimbot", false, function(v) CFG.Aimbot = v end)
sAim:Toggle(IS_MOBILE and "Hold Mode (R2)" or "Hold RMB", true, function(v) CFG.AimbotHold = v; if not v then aimActive = CFG.Aimbot end end)
if IS_MOBILE then sAim:Toggle("Toggle Aim (Mobile)", false, function(v) CFG.AimbotToggleMobile = v end) end
sAim:Toggle("Show FOV Circle", true, function(v) CFG.ShowFOV = v end)
sAim:Slider("Smoothness", 0.05, 1, 0.22, function(v) CFG.AimbotSmooth = v end, "%.2f")
sAim:Slider("FOV", 40, 400, 160, function(v) CFG.AimbotFOV = v end)
sAim:Slider("Prediction", 0, 0.35, 0.12, function(v) CFG.AimbotPrediction = v end, "%.2f")
local aimParts = { "Head", "UpperTorso", "HumanoidRootPart", "Hitbox" }
sAim:Dropdown("Aim Part", aimParts, 1, function(i) CFG.AimbotPart = aimParts[i] end)

local sAim2 = tAim:Section("Checks & Trigger", 2)
sAim2:Toggle("Team Check", true, function(v) CFG.AimbotTeamCheck = v end)
sAim2:Toggle("Wall Check", false, function(v) CFG.AimbotWallCheck = v end)
sAim2:Toggle("Triggerbot", false, function(v) CFG.Triggerbot = v end)
sAim2:Slider("Trigger Delay", 0, 0.3, 0.04, function(v) CFG.TriggerDelay = v end, "%.2f s")

local tSil = ui:Tab("Silent", "Grid", "Silent aim settings")
local sSil = tSil:Section("Silent Aim", 1)
sSil:Toggle("Silent Aim", false, function(v) CFG.SilentAim = v end)
sSil:Slider("Silent FOV", 50, 500, 220, function(v) CFG.SilentFOV = v end)
sSil:Slider("Prediction", 0, 0.35, 0.14, function(v) CFG.SilentPrediction = v end, "%.2f")
local silParts = { "Head", "Hitbox", "UpperTorso" }
sSil:Dropdown("Silent Part", silParts, 1, function(i) CFG.SilentPart = silParts[i] end)
sSil:Slider("Hit Chance %", 10, 100, 100, function(v) CFG.SilentChance = v end)
sSil:Toggle("Team Check", true, function(v) CFG.SilentTeamCheck = v end)
sSil:Toggle("Wall Check", false, function(v) CFG.SilentWallCheck = v end)

local tEsp = ui:Tab("ESP", "Star", "Player visuals")
local sEsp1 = tEsp:Section("Overlays", 1)
sEsp1:Toggle("ESP Master", true, function(v) CFG.EspEnabled = v end)
sEsp1:Toggle("Chams", true, function(v) CFG.EspChams = v end)
sEsp1:Toggle("Box / Highlight", true, function(v) CFG.EspBox = v end)
sEsp1:Toggle("Names", true, function(v) CFG.EspNames = v end)
sEsp1:Toggle("Health", true, function(v) CFG.EspHealth = v end)
sEsp1:Toggle("Distance", true, function(v) CFG.EspDistance = v end)

local sEsp2 = tEsp:Section("Lines & Limits", 2)
sEsp2:Toggle("Tracers", false, function(v) CFG.EspTracers = v; if not v then clearTracers() end end)
sEsp2:Toggle("Skeleton", false, function(v) CFG.EspSkeleton = v end)
sEsp2:Toggle("Team Check", true, function(v) CFG.EspTeamCheck = v end)
sEsp2:Slider("Max Distance", 100, 2000, 800, function(v) CFG.EspMaxDist = v end)

local tGun = ui:Tab("Gun Mods", "Sliders", "Weapon & hitbox mods")
local sGun = tGun:Section("Weapons", 1)
sGun:Toggle("No Recoil", false, function(v) CFG.NoRecoil = v end)
sGun:Toggle("No Spread", false, function(v) CFG.NoSpread = v end)
sGun:Toggle("Infinite Ammo", false, function(v) CFG.InfAmmo = v end)
sGun:Toggle("Rapid Fire", false, function(v) CFG.RapidFire = v end)
sGun:Toggle("Always Auto", false, function(v) CFG.AlwaysAuto = v end)
sGun:Toggle("Hitbox Expand", false, function(v) CFG.HitboxExpand = v end)
sGun:Slider("Hitbox Size", 2, 20, 8, function(v) CFG.HitboxSize = v end)

local tPlr = ui:Tab("Player", "User", "Movement")
local sPlr = tPlr:Section("Character", 1)
sPlr:Toggle("WalkSpeed", false, function(v) CFG.WalkSpeedOn = v end)
sPlr:Slider("WalkSpeed Value", 16, 40, 22, function(v) CFG.WalkSpeed = v end)
sPlr:Toggle("JumpPower", false, function(v) CFG.JumpPowerOn = v end)
sPlr:Slider("JumpPower Value", 50, 120, 60, function(v) CFG.JumpPower = v end)
sPlr:Toggle("Infinite Jump", false, function(v) CFG.InfJump = v end)
sPlr:Toggle("Noclip", false, function(v) CFG.Noclip = v end)
sPlr:Toggle("Fly (WASD+Space/Ctrl)", false, function(v) CFG.Fly = v end)
sPlr:Slider("Fly Speed", 20, 120, 50, function(v) CFG.FlySpeed = v end)

local tMisc = ui:Tab("Misc", "Gear", "World & cleanup")
local sMisc = tMisc:Section("World", 1)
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
	ui:Destroy()
end, "Danger")

ui:Notify("Arsenal ready (" .. (IS_MOBILE and "center FOV" or "cursor FOV") .. ")")
