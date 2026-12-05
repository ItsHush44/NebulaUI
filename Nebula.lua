--[[
	Nebula UI Library
	Modern, animated UI library for Roblox executors.

	Elements: Section, Label, Button, Toggle, Slider, Dropdown, TextBox, Keybind, ColorPicker
	Extras:   Notifications, animated background, draggable window, tab animations,
	          toggle key, mobile button, config save/load.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Library = { Flags = {}, Windows = {}, _setters = {} }

local Theme = {
	Background = Color3.fromRGB(16, 16, 22),
	Topbar = Color3.fromRGB(22, 22, 30),
	Sidebar = Color3.fromRGB(20, 20, 27),
	Element = Color3.fromRGB(30, 30, 40),
	ElementHover = Color3.fromRGB(40, 40, 54),
	Outline = Color3.fromRGB(52, 52, 70),
	Accent = Color3.fromRGB(124, 92, 255),
	Accent2 = Color3.fromRGB(70, 160, 255),
	Text = Color3.fromRGB(240, 240, 248),
	SubText = Color3.fromRGB(150, 150, 172),
	Danger = Color3.fromRGB(230, 70, 80),
}
Library.Theme = Theme

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------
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

local function corner(r) return create("UICorner", { CornerRadius = UDim.new(0, r) }) end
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
	-- Some executors (e.g. Potassium) return CoreGui.RobloxGui from gethui(),
	-- which is itself a ScreenGui. A ScreenGui parented under another ScreenGui
	-- does not render, so only reuse gethui() when it is a Folder.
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
