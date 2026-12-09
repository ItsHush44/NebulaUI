--[[
	Nebula UI Library
	Made by Hush
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Library = { Flags = {}, Windows = {}, _setters = {}, Theme = nil }

local Theme = {
	Background = Color3.fromRGB(14, 14, 20),
	Topbar = Color3.fromRGB(18, 18, 24),
	Sidebar = Color3.fromRGB(16, 16, 22),
	Element = Color3.fromRGB(22, 22, 30),
	ElementHover = Color3.fromRGB(30, 30, 42),
	Outline = Color3.fromRGB(50, 50, 70),
	Accent = Color3.fromRGB(120, 90, 220),
	Accent2 = Color3.fromRGB(90, 100, 200),
	Text = Color3.fromRGB(235, 235, 245),
	SubText = Color3.fromRGB(140, 140, 165),
	Danger = Color3.fromRGB(220, 70, 70),
	Success = Color3.fromRGB(50, 180, 90),
}
Library.Theme = Theme

---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local function create(class, props, children)
	local obj = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else obj[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = obj end
	if parent then obj.Parent = parent end
	return obj
end

local function tween(obj, props, time, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(time or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function corner(r)
	return create("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function stroke(color, thickness, transparency)
	return create("UIStroke", { Color = color, Thickness = thickness or 1, Transparency = transparency or 0 })
end

local function textLabel(parent, text, size, color, font)
	return create("TextLabel", {
		BackgroundTransparency = 1,
		Text = text,
		TextSize = size or 14,
		TextColor3 = color or Theme.Text,
		Font = font or Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

local function getParent()
	if gethui then
		local ok, h = pcall(gethui)
		if ok and h and h:IsA("Folder") then return h end
	end
	local ok = pcall(function() return game:GetService("CoreGui"):GetChildren() end)
	if ok then return game:GetService("CoreGui") end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function protect(gui)
	if syn and syn.protect_gui then
		pcall(syn.protect_gui, gui)
	elseif protectgui then
		pcall(protectgui, gui)
	end
end

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function ripple(parent, pos)
	local rel = Vector2.new(pos.X, pos.Y) - parent.AbsolutePosition
	local c = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(rel.X, rel.Y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = parent,
	}, { corner(999) })
	local s = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 2.2
	tween(c, { Size = UDim2.fromOffset(s, s), BackgroundTransparency = 1 }, 0.5)
	task.delay(0.5, function() c:Destroy() end)
end

local function hover(frame, onEnterColor, onLeaveColor)
	frame.MouseEnter:Connect(function() tween(frame, { BackgroundColor3 = onEnterColor or Theme.ElementHover }, 0.15) end)
	frame.MouseLeave:Connect(function() tween(frame, { BackgroundColor3 = onLeaveColor or Theme.Element }, 0.15) end)
end

local function newElement(holder, height)
	return create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = Theme.Element,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = holder,
	}, { corner(10), stroke(Theme.Outline, 1, 0.4) })
end

local function registerFlag(flag, default, setter)
	if not flag then return end
	Library.Flags[flag] = default
	Library._setters[flag] = setter
end

---------------------------------------------------------------------
-- Notifications
---------------------------------------------------------------------
local notifyGui, notifyHolder
local function ensureNotify()
	if notifyGui and notifyGui.Parent then return end
	notifyGui = create("ScreenGui", {
		Name = "NebulaNotify", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	protect(notifyGui)
	notifyGui.Parent = getParent()
	notifyHolder = create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(320, 500),
		BackgroundTransparency = 1,
		Parent = notifyGui,
	}, {
		create("UIListLayout", {
			Padding = UDim.new(0, 10),
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
end

function Library:Notify(o)
	o = o or {}
	ensureNotify()
	local duration = o.Duration or 4
	local slot = create("Frame", { Size = UDim2.fromOffset(300, 70), BackgroundTransparency = 1, Parent = notifyHolder })
	local card = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.new(1, 30, 0, 0),
		BackgroundColor3 = Theme.Topbar,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = slot,
	}, { corner(10), stroke(Theme.Outline, 1, 0.3) })
	create("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = card })
	local t = textLabel(card, o.Title or "Notification", 14, Theme.Text, Enum.Font.GothamBold)
	t.Position = UDim2.fromOffset(14, 8)
	t.Size = UDim2.new(1, -24, 0, 20)
	local c = textLabel(card, o.Content or "", 13, Theme.SubText)
	c.Position = UDim2.fromOffset(14, 28)
	c.Size = UDim2.new(1, -24, 0, 34)
	c.TextWrapped = true
	c.TextYAlignment = Enum.TextYAlignment.Top
	local bar = create("Frame", {
		Position = UDim2.new(0, 0, 1, -3), Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = card,
	})
	tween(card, { Position = UDim2.fromOffset(0, 0) }, 0.45, Enum.EasingStyle.Back)
	tween(bar, { Size = UDim2.new(0, 0, 0, 3) }, duration, Enum.EasingStyle.Linear)
	task.delay(duration, function()
		tween(card, { Position = UDim2.new(1, 30, 0, 0) }, 0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.wait(0.4)
		slot:Destroy()
	end)
end

---------------------------------------------------------------------
-- Elements (shared by tabs)
---------------------------------------------------------------------
local Container = {}
Container.__index = Container

function Container:AddSection(name)
	local f = create("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Parent = self.Holder })
	create("Frame", {
		Size = UDim2.fromOffset(3, 12), Position = UDim2.fromOffset(2, 6),
		BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = f,
	}, { corner(2) })
	local l = textLabel(f, string.upper(name or "Section"), 11, Theme.SubText, Enum.Font.GothamBold)
	l.Position = UDim2.fromOffset(12, 0)
	l.Size = UDim2.new(1, -12, 1, 0)
end

function Container:AddLabel(text)
	local f = create("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Parent = self.Holder })
	local l = textLabel(f, text or "", 13, Theme.SubText)
	l.Position = UDim2.fromOffset(4, 0)
	l.Size = UDim2.new(1, -8, 1, 0)
	l.TextWrapped = true
	local api = {}
	function api:Set(t) l.Text = t end
	return api
end

function Container:AddButton(o)
	o = o or {}
	local f = newElement(self.Holder, 38)
	hover(f)
	local l = textLabel(f, o.Name or "Button", 14)
	l.Position = UDim2.fromOffset(14, 0)
	l.Size = UDim2.new(1, -50, 1, 0)
	local arrow = textLabel(f, "›", 18, Theme.Accent, Enum.Font.GothamBold)
	arrow.Size = UDim2.fromOffset(20, 38)
	arrow.Position = UDim2.new(1, -26, 0, -1)
	arrow.TextXAlignment = Enum.TextXAlignment.Center
	local btn = create("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = f,
	})
	btn.InputBegan:Connect(function(i) if isPress(i) then ripple(f, i.Position) end end)
	btn.MouseButton1Click:Connect(function()
		if o.Callback then task.spawn(o.Callback) end
	end)
end

function Container:AddToggle(o)
	o = o or {}
	local state = o.Default or false
	local f = newElement(self.Holder, 38)
	hover(f)
	local l = textLabel(f, o.Name or "Toggle", 14)
	l.Position = UDim2.fromOffset(14, 0)
	l.Size = UDim2.new(1, -70, 1, 0)
	local track = create("Frame", {
		Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -52, 0.5, -11),
		BackgroundColor3 = Theme.Outline, BorderSizePixel = 0, Parent = f,
	}, { corner(11) })
	local knob = create("Frame", {
		Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = track,
	}, { corner(8) })
	local btn = create("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = f,
	})
	local api = {}
	function api:Set(v, silent)
		state = v and true or false
		tween(track, { BackgroundColor3 = state and Theme.Accent or Theme.Outline }, 0.2)
		tween(knob, { Position = state and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3) }, 0.25, Enum.EasingStyle.Back)
		if o.Flag then Library.Flags[o.Flag] = state end
		if not silent and o.Callback then task.spawn(o.Callback, state) end
	end
	function api:Get() return state end
	btn.MouseButton1Click:Connect(function() api:Set(not state) end)
	registerFlag(o.Flag, state, function(v) api:Set(v, true) end)
	api:Set(state, true)
	return api
end

function Container:AddSlider(o)
	o = o or {}
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	if inc <= 0 then inc = 1 end
	local suffix = o.Suffix or ""
	local value = math.clamp(o.Default or min, min, max)
	local f = newElement(self.Holder, 56)
	local title = textLabel(f, o.Name or "Slider", 14)
	title.Size = UDim2.new(0.55, -14, 0, 32)
	title.Position = UDim2.fromOffset(14, 2)
	local valLbl = textLabel(f, "", 13, Theme.SubText)
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.Size = UDim2.new(0.45, -14, 0, 32)
	valLbl.Position = UDim2.new(0.55, 0, 0, 2)
	local track = create("Frame", {
		Size = UDim2.new(1, -28, 0, 6), Position = UDim2.fromOffset(14, 40),
		BackgroundColor3 = Theme.Background, BorderSizePixel = 0, Parent = f,
	}, { corner(3) })
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = track,
	}, { corner(3), create("UIGradient", { Color = ColorSequence.new(Theme.Accent, Theme.Accent2) }) })
	local knob = create("Frame", {
		Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = track,
	}, { corner(7) })
	local hit = create("TextButton", {
		Size = UDim2.new(1, -16, 0, 28), Position = UDim2.fromOffset(8, 38),
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = f,
	})

	local function fmt(v)
		if inc % 1 == 0 then return tostring(math.floor(v + 0.5)) end
		return string.format("%.2f", v)
	end

	local api = {}
	function api:Set(v, silent)
		v = math.clamp(tonumber(v) or min, min, max)
		v = math.floor(v / inc + 0.5) * inc
		v = tonumber(string.format("%.4f", math.clamp(v, min, max)))
		value = v
		local a = (max == min) and 0 or (v - min) / (max - min)
		tween(fill, { Size = UDim2.fromScale(a, 1) }, 0.12)
		tween(knob, { Position = UDim2.fromScale(a, 0.5) }, 0.12)
		valLbl.Text = fmt(v) .. suffix
		if o.Flag then Library.Flags[o.Flag] = v end
		if not silent and o.Callback then task.spawn(o.Callback, v) end
	end
	function api:Get() return value end

	local dragging = false
	local function fromX(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		api:Set(min + (max - min) * rel)
	end
	hit.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging = true
			fromX(i.Position.X)
			tween(knob, { Size = UDim2.fromOffset(18, 18) }, 0.15)
		end
	end)
	self.Window._bind(UserInputService.InputChanged, function(i)
		if dragging and isMove(i) then fromX(i.Position.X) end
	end)
	self.Window._bind(UserInputService.InputEnded, function(i)
		if dragging and isPress(i) then
			dragging = false
			tween(knob, { Size = UDim2.fromOffset(14, 14) }, 0.15)
		end
	end)

	registerFlag(o.Flag, value, function(v) api:Set(v, true) end)
	api:Set(value, true)
	return api
end

function Container:AddDropdown(o)
	o = o or {}
	local options = o.Options or {}
	local selected = o.Default
	local open = false
	local f = newElement(self.Holder, 38)
	local title = textLabel(f, o.Name or "Dropdown", 14)
	title.Size = UDim2.new(0.55, -14, 0, 38)
	title.Position = UDim2.fromOffset(14, 0)
	local valueLbl = textLabel(f, tostring(selected or "Select..."), 13, Theme.SubText)
	valueLbl.TextXAlignment = Enum.TextXAlignment.Right
	valueLbl.Size = UDim2.new(0.45, -34, 0, 38)
	valueLbl.Position = UDim2.new(0.55, 0, 0, 0)
	local arrow = textLabel(f, "▼", 10, Theme.SubText)
	arrow.TextXAlignment = Enum.TextXAlignment.Center
	arrow.Size = UDim2.fromOffset(20, 38)
	arrow.Position = UDim2.new(1, -26, 0, 0)
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, 46), Size = UDim2.new(1, -20, 0, 0),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(), Parent = f,
	}, { create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local header = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = f,
	})
	local buttons = {}

	local function listHeight() return math.min(#options, 6) * 30 end
	local function setOpen(v)
		open = v
		tween(f, { Size = UDim2.new(1, 0, 0, v and (38 + 8 + listHeight() + 8) or 38) }, 0.3)
		tween(arrow, { Rotation = v and 180 or 0 }, 0.3)
	end

	local api = {}
	local function highlight()
		for _, b in ipairs(buttons) do
			local on = selected ~= nil and b.Text == tostring(selected)
			tween(b, { BackgroundTransparency = on and 0.75 or 1, TextColor3 = on and Theme.Text or Theme.SubText }, 0.15)
		end
	end
	function api:Set(v, silent)
		selected = v
		valueLbl.Text = tostring(v or "Select...")
		highlight()
		if o.Flag then Library.Flags[o.Flag] = v end
		if not silent and o.Callback then task.spawn(o.Callback, v) end
	end
	function api:Get() return selected end
	function api:Refresh(newOptions)
		options = newOptions or {}
		for _, b in ipairs(buttons) do b:Destroy() end
		buttons = {}
		for _, opt in ipairs(options) do
			local b = create("TextButton", {
				Size = UDim2.new(1, -4, 0, 26), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1,
				Text = tostring(opt), TextColor3 = Theme.SubText, Font = Enum.Font.Gotham, TextSize = 13,
				AutoButtonColor = false, Parent = list,
			}, { corner(6) })
			b.MouseEnter:Connect(function()
				if tostring(selected) ~= b.Text then tween(b, { TextColor3 = Theme.Text }, 0.12) end
			end)
			b.MouseLeave:Connect(function()
				if tostring(selected) ~= b.Text then tween(b, { TextColor3 = Theme.SubText }, 0.12) end
			end)
			b.MouseButton1Click:Connect(function()
				api:Set(opt)
				setOpen(false)
			end)
			table.insert(buttons, b)
		end
		list.Size = UDim2.new(1, -20, 0, listHeight())
		if open then setOpen(true) end
		highlight()
	end

	header.InputBegan:Connect(function(i) if isPress(i) then ripple(f, i.Position) end end)
	header.MouseButton1Click:Connect(function() setOpen(not open) end)

	registerFlag(o.Flag, selected, function(v) api:Set(v, true) end)
	api:Refresh(options)
	return api
end

function Container:AddTextBox(o)
	o = o or {}
	local f = newElement(self.Holder, 38)
	local l = textLabel(f, o.Name or "TextBox", 14)
	l.Position = UDim2.fromOffset(14, 0)
	l.Size = UDim2.new(1, -160, 1, 0)
	local st = stroke(Theme.Outline, 1, 0.3)
	local box = create("TextBox", {
		Size = UDim2.fromOffset(130, 26), Position = UDim2.new(1, -146, 0.5, -13),
		BackgroundColor3 = Theme.Background, Text = o.Default or "", PlaceholderText = o.Placeholder or "Type here...",
		PlaceholderColor3 = Theme.SubText, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 13,
		ClearTextOnFocus = false, Parent = f,
	}, { corner(8), st })
	box.Focused:Connect(function() tween(st, { Color = Theme.Accent }, 0.2) end)
	local api = {}
	function api:Set(t, silent)
		box.Text = tostring(t)
		if o.Flag then Library.Flags[o.Flag] = box.Text end
	end
	function api:Get() return box.Text end
	box.FocusLost:Connect(function(enter)
		tween(st, { Color = Theme.Outline }, 0.2)
		local val = box.Text
		if o.Numeric then
			val = tonumber(val)
			if not val then box.Text = "" return end
		end
		if o.Flag then Library.Flags[o.Flag] = val end
		if o.Callback then task.spawn(o.Callback, val, enter) end
	end)
	registerFlag(o.Flag, box.Text, function(v) api:Set(v, true) end)
	return api
end

function Container:AddKeybind(o)
	o = o or {}
	local window = self.Window
	local key = o.Default
	local listening = false
	local f = newElement(self.Holder, 38)
	local l = textLabel(f, o.Name or "Keybind", 14)
	l.Position = UDim2.fromOffset(14, 0)
	l.Size = UDim2.new(1, -110, 1, 0)
	local st = stroke(Theme.Outline, 1, 0.3)
	local btn = create("TextButton", {
		Size = UDim2.fromOffset(86, 26), Position = UDim2.new(1, -98, 0.5, -13),
		BackgroundColor3 = Theme.Background, Text = key and key.Name or "None",
		TextColor3 = Theme.SubText, Font = Enum.Font.GothamMedium, TextSize = 12,
		AutoButtonColor = false, Parent = f,
	}, { corner(8), st })
	local api = {}
	function api:Set(k, silent)
		if type(k) == "string" then
			local ok, res = pcall(function() return Enum.KeyCode[k] end)
			k = ok and res or nil
		end
		key = k
		btn.Text = k and k.Name or "None"
		if o.Flag then Library.Flags[o.Flag] = k and k.Name or nil end
		if not silent and o.Changed then task.spawn(o.Changed, k) end
	end
	function api:Get() return key end
	btn.MouseButton1Click:Connect(function()
		listening = true
		window._listening = true
		btn.Text = "..."
		tween(st, { Color = Theme.Accent }, 0.2)
		tween(btn, { TextColor3 = Theme.Text }, 0.2)
	end)
	window._bind(UserInputService.InputBegan, function(input, gp)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				task.defer(function() window._listening = false end)
				tween(st, { Color = Theme.Outline }, 0.2)
				tween(btn, { TextColor3 = Theme.SubText }, 0.2)
				api:Set(input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode or nil)
			end
			return
		end
		if gp then return end
		if key and input.KeyCode == key and o.Callback then task.spawn(o.Callback, key) end
	end)
	registerFlag(o.Flag, key and key.Name, function(v) api:Set(v, true) end)
	return api
end

function Container:AddColorPicker(o)
	o = o or {}
	local color = o.Default or Color3.fromRGB(120, 90, 220)
	local h, s, v = color:ToHSV()
	local open = false
	local f = newElement(self.Holder, 38)
	local title = textLabel(f, o.Name or "Color", 14)
	title.Position = UDim2.fromOffset(14, 0)
	title.Size = UDim2.new(1, -70, 0, 38)
	local swatch = create("Frame", {
		Size = UDim2.fromOffset(36, 20), Position = UDim2.new(1, -48, 0, 9),
		BackgroundColor3 = color, BorderSizePixel = 0, Parent = f,
	}, { corner(6), stroke(Theme.Outline, 1, 0.2) })
	local header = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = f,
	})

	local rows = {}
	for i = 1, 3 do
		local track = create("Frame", {
			Size = UDim2.new(1, -28, 0, 12), Position = UDim2.fromOffset(14, 46 + (i - 1) * 24),
			BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = f,
		}, { corner(6) })
		local grad = create("UIGradient", { Parent = track })
		local knob = create("Frame", {
			Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = track,
		}, { corner(7), stroke(Color3.new(0, 0, 0), 1, 0.5) })
		rows[i] = { track = track, grad = grad, knob = knob }
	end
	rows[1].grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
		ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
		ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
		ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
		ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
		ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)),
	})

	local api = {}
	local function refresh()
		color = Color3.fromHSV(h, s, v)
		swatch.BackgroundColor3 = color
		rows[2].grad.Color = ColorSequence.new(Color3.fromHSV(h, 0, v), Color3.fromHSV(h, 1, v))
		rows[3].grad.Color = ColorSequence.new(Color3.fromHSV(h, s, 0), Color3.fromHSV(h, s, 1))
		rows[1].knob.Position = UDim2.fromScale(h, 0.5)
		rows[2].knob.Position = UDim2.fromScale(s, 0.5)
		rows[3].knob.Position = UDim2.fromScale(v, 0.5)
		if o.Flag then Library.Flags[o.Flag] = color end
	end
	function api:Set(c, silent)
		if type(c) == "table" then c = Color3.new(c.R, c.G, c.B) end
		h, s, v = c:ToHSV()
		refresh()
		if not silent and o.Callback then task.spawn(o.Callback, color) end
	end
	function api:Get() return color end

	local dragging
	local function update(idx, x)
		local tr = rows[idx].track
		local rel = math.clamp((x - tr.AbsolutePosition.X) / math.max(tr.AbsoluteSize.X, 1), 0, 1)
		if idx == 1 then h = math.min(rel, 0.999) elseif idx == 2 then s = rel else v = rel end
		refresh()
		if o.Callback then task.spawn(o.Callback, color) end
	end
	for i = 1, 3 do
		rows[i].track.InputBegan:Connect(function(input)
			if isPress(input) then
				dragging = i
				update(i, input.Position.X)
			end
		end)
	end
	self.Window._bind(UserInputService.InputChanged, function(input)
		if dragging and isMove(input) then update(dragging, input.Position.X) end
	end)
	self.Window._bind(UserInputService.InputEnded, function(input)
		if isPress(input) then dragging = nil end
	end)

	header.MouseButton1Click:Connect(function()
		open = not open
		tween(f, { Size = UDim2.new(1, 0, 0, open and 118 or 38) }, 0.3)
	end)

	registerFlag(o.Flag, color, function(c) api:Set(c, true) end)
	refresh()
	return api
end

---------------------------------------------------------------------
-- Window
---------------------------------------------------------------------
local function makeDraggable(handle, target, bind)
	local dragging, dragStart, startPos
	handle.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging = true
			dragStart = i.Position
			startPos = target.Position
		end
	end)
	bind(UserInputService.InputChanged, function(i)
		if dragging and isMove(i) then
			local d = i.Position - dragStart
			TweenService:Create(target, TweenInfo.new(0.08), {
				Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y),
			}):Play()
		end
	end)
	bind(UserInputService.InputEnded, function(i)
		if isPress(i) then dragging = false end
	end)
end

function Library:CreateWindow(o)
	o = o or {}
	local window = { Tabs = {}, _conns = {}, Visible = true, ToggleKey = o.ToggleKey or Enum.KeyCode.RightShift }
	local function bind(signal, fn)
		local c = signal:Connect(fn)
		table.insert(window._conns, c)
		return c
	end
	window._bind = bind
	if o.Accent then Theme.Accent = o.Accent end
	if o.Accent2 then Theme.Accent2 = o.Accent2 end

	local parent = getParent()
	local old = parent:FindFirstChild("NebulaUI")
	if old then old:Destroy() end

	local gui = create("ScreenGui", {
		Name = "NebulaUI", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	protect(gui)
	gui.Parent = parent

	local root = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = o.Size or UDim2.fromOffset(600, 420), BackgroundTransparency = 1, Parent = gui,
	})
	local scale = create("UIScale", { Scale = 0, Parent = root })

	create("ImageLabel", {
		Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.5,
		ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450),
		BackgroundTransparency = 1, Position = UDim2.fromOffset(-24, -24), Size = UDim2.new(1, 48, 1, 48),
		ZIndex = 0, Parent = root,
	})

	local main = create("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 1, Parent = root,
	}, { corner(14), stroke(Theme.Outline, 1, 0.4) })
	local bg = create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.Background),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 18, 35)),
			ColorSequenceKeypoint.new(1, Theme.Background),
		}),
		Rotation = 35, Parent = main,
	})

	-- Animated background orbs
	local orbLayer = create("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1, Parent = main,
	})
	local orbs = {}
	for i = 1, 4 do
		local colorOrb = (i % 2 == 0) and Theme.Accent2 or Theme.Accent
		local orb = create("Frame", {
			Size = UDim2.fromOffset(240, 240), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = colorOrb, BackgroundTransparency = 0.92, BorderSizePixel = 0, Parent = orbLayer,
		}, { corner(999) })
		create("Frame", {
			Size = UDim2.fromOffset(360, 360), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = colorOrb, BackgroundTransparency = 0.98, BorderSizePixel = 0, Parent = orb,
		}, { corner(999) })
		orbs[i] = orb
	end
	local t0 = os.clock()
	bind(RunService.RenderStepped, function()
		if not window.Visible then return end
		local t = os.clock() - t0
		bg.Rotation = 35 + (t * 4) % 360
		for i, orb in ipairs(orbs) do
			orb.Position = UDim2.new(0.5 + math.sin(t * 0.3 + i * 1.5) * 0.38, 0, 0.5 + math.cos(t * 0.25 + i * 1.3) * 0.38, 0)
		end
	end)

	-- Topbar with logo + title + customizable subtitle
	local topbar = create("Frame", {
		Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Theme.Topbar, BackgroundTransparency = 0.2,
		BorderSizePixel = 0, ZIndex = 2, Parent = main,
	})
	create("Frame", {
		Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Outline, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = topbar,
	})

	-- Logo "N"
	local logo = create("TextLabel", {
		Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1, Text = "N", TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBlack, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Center,
		Parent = topbar,
	})
	create("UIGradient", { Color = ColorSequence.new(Theme.Accent, Theme.Accent2), Parent = logo })

	-- Title "Nebula"
	local title = textLabel(topbar, o.Name or "Nebula", 18, Color3.new(1, 1, 1), Enum.Font.GothamBold)
	title.Position = UDim2.fromOffset(50, 0)
	title.Size = UDim2.new(0, 160, 0, 26)

	-- Subtitle (customizable)
	local subtitle = textLabel(topbar, o.Subtitle or "", 12, Theme.SubText, Enum.Font.GothamMedium)
	subtitle.Position = UDim2.fromOffset(50, 22)
	subtitle.Size = UDim2.new(0, 280, 0, 18)
	subtitle.TextXAlignment = Enum.TextXAlignment.Left

	local function topButton(text, xOff, hoverColor)
		local b = create("TextButton", {
			Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, xOff, 0.5, -15),
			BackgroundColor3 = hoverColor, BackgroundTransparency = 1, Text = text, TextColor3 = Theme.SubText,
			Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false, Parent = topbar,
		}, { corner(8) })
		b.MouseEnter:Connect(function()
			tween(b, { BackgroundTransparency = 0.15, TextColor3 = Theme.Text }, 0.15)
		end)
		b.MouseLeave:Connect(function()
			tween(b, { BackgroundTransparency = 1, TextColor3 = Theme.SubText }, 0.15)
		end)
		return b
	end
	local closeBtn = topButton("✕", -38, Theme.Danger)
	local minBtn = topButton("–", -72, Theme.Accent)
	makeDraggable(topbar, root, bind)

	-- Sidebar
	local sidebar = create("Frame", {
		Position = UDim2.fromOffset(0, 44), Size = UDim2.new(0, 150, 1, -44),
		BackgroundColor3 = Theme.Sidebar, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 2, Parent = main,
	})
	create("Frame", {
		Position = UDim2.new(1, -1, 0, 0), Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = Theme.Outline, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = sidebar,
	})
	local tabList = create("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = sidebar,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
	})

	local content = create("Frame", {
		Position = UDim2.fromOffset(150, 44), Size = UDim2.new(1, -150, 1, -44),
		BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2, Parent = main,
	})

	-- Show / hide
	local function setVisible(vis)
		if window.Visible == vis then return end
		window.Visible = vis
		if vis then
			root.Visible = true
			tween(scale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
		else
			local tw = tween(scale, { Scale = 0 }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			tw.Completed:Connect(function()
				if not window.Visible then root.Visible = false end
			end)
		end
	end
	function window:Toggle() setVisible(not window.Visible) end
	function window:SetVisible(v) setVisible(v) end
	function window:Notify(opts) Library:Notify(opts) end

	-- Allow subtitle update at runtime
	function window:SetSubtitle(text)
		subtitle.Text = text or ""
	end

	function window:Destroy()
		for _, c in ipairs(window._conns) do pcall(function() c:Disconnect() end) end
		gui:Destroy()
		for i, w in ipairs(Library.Windows) do
			if w == window then table.remove(Library.Windows, i) break end
		end
	end

	closeBtn.MouseButton1Click:Connect(function() window:Destroy() end)
	minBtn.MouseButton1Click:Connect(function()
		window:Notify({ Title = "Hidden", Content = "Press " .. window.ToggleKey.Name .. " to reopen.", Duration = 3 })
		setVisible(false)
	end)
	bind(UserInputService.InputBegan, function(i, gp)
		if gp or window._listening then return end
		if i.KeyCode == window.ToggleKey then window:Toggle() end
	end)

	-- Mobile toggle button
	if UserInputService.TouchEnabled then
		local mb = create("TextButton", {
			Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 14, 0.5, -23),
			BackgroundColor3 = Theme.Accent, Text = "N", TextColor3 = Color3.new(1, 1, 1),
			Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false, Parent = gui,
		}, { corner(23), stroke(Theme.Accent2, 1, 0.3) })
		mb.MouseButton1Click:Connect(function() window:Toggle() end)
	end

	-- Tabs
	function window:CreateTab(tabName)
		local active = false
		local btn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1,
			Text = "", AutoButtonColor = false, Parent = tabList,
		}, { corner(10) })
		local indicator = create("Frame", {
			Size = UDim2.fromOffset(3, 0), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
			BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = btn,
		}, { corner(2) })
		local lbl = textLabel(btn, tabName or "Tab", 14, Theme.SubText, Enum.Font.GothamMedium)
		lbl.Position = UDim2.fromOffset(16, 0)
		lbl.Size = UDim2.new(1, -16, 1, 0)

		local page = create("CanvasGroup", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false, Parent = content,
		})
		local scroll = create("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
			Parent = page,
		}, {
			create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
			create("UIPadding", {
				PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
				PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
			}),
		})

		local tab = setmetatable({ Holder = scroll, Window = window, Page = page, Name = tabName }, Container)

		local function setActive(on)
			active = on
			tween(lbl, { TextColor3 = on and Theme.Text or Theme.SubText }, 0.2)
			tween(btn, { BackgroundTransparency = on and 0.85 or 1 }, 0.2)
			tween(indicator, { Size = UDim2.fromOffset(3, on and 18 or 0) }, 0.25)
		end
		tab._setActive = setActive

		function tab:Select()
			local prev = window._current
			if prev == tab then return end
			if prev then
				prev._setActive(false)
				tween(prev.Page, { GroupTransparency = 1 }, 0.15)
				task.delay(0.15, function()
					if window._current ~= prev then prev.Page.Visible = false end
				end)
			end
			window._current = tab
			setActive(true)
			page.Position = UDim2.fromOffset(0, 16)
			page.GroupTransparency = 1
			page.Visible = true
			tween(page, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, 0.4)
		end

		btn.MouseButton1Click:Connect(function() tab:Select() end)
		btn.MouseEnter:Connect(function()
			if not active then tween(lbl, { TextColor3 = Theme.Text }, 0.15) end
		end)
		btn.MouseLeave:Connect(function()
			if not active then tween(lbl, { TextColor3 = Theme.SubText }, 0.15) end
		end)

		table.insert(window.Tabs, tab)
		if #window.Tabs == 1 then tab:Select() end
		return tab
	end

	-- Intro animation
	tween(scale, { Scale = 1 }, 0.6, Enum.EasingStyle.Back)

	table.insert(Library.Windows, window)
	return window
end

---------------------------------------------------------------------
-- Config + unload
---------------------------------------------------------------------
function Library:SaveConfig(name)
	if not writefile then return false end
	local data = {}
	for k, v in pairs(self.Flags) do
		if typeof(v) == "Color3" then
			data[k] = { R = v.R, G = v.G, B = v.B }
		else
			data[k] = v
		end
	end
	writefile(("Nebula_%s.json"):format(name or "default"), HttpService:JSONEncode(data))
	return true
end

function Library:LoadConfig(name)
	if not (isfile and readfile) then return false end
	local file = ("Nebula_%s.json"):format(name or "default")
	if not isfile(file) then return false end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(file)) end)
	if not ok then return false end
	for k, v in pairs(data) do
		local setter = self._setters[k]
		if setter then pcall(setter, v) end
	end
	return true
end

function Library:Unload()
	for i = #self.Windows, 1, -1 do self.Windows[i]:Destroy() end
	if notifyGui then notifyGui:Destroy() end
end

return Library
