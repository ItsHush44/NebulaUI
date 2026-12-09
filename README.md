# Nebula UI Library

![Banner](https://img.shields.io/badge/Nebula-UI%20Library-7C5CE6?style=for-the-badge&logo=roblox&logoColor=white)

> A lightweight, themeable Roblox UI library with a modern dark aesthetic. Built for scripts that need clean, configurable interfaces without the bloat.

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| **Tabs & Sidebar** | Organized navigation with smooth transitions |
| **Rich Elements** | Button, Toggle, Slider, Dropdown, TextBox, Keybind, ColorPicker |
| **Custom Branding** | Logo, title, subtitle — all configurable per-window |
| **Theming** | Centralized color palette, easy accent overrides |
| **Persistence** | Save/Load config to JSON (flags auto-bound) |
| **Notifications** | Toast-style alerts with progress bars |
| **Mobile Ready** | Touch support, draggable, toggle button on mobile |
| **Zero Dependencies** | Pure Luau, no external modules required |

---

## 📦 Installation

### Via `require` (Roblox)

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USER/NebulaUI/main/NebulaUI.luau"))()
```

### As ModuleScript

1. Create a `ModuleScript` named `NebulaUI`
2. Paste the library source
3. Require it:

```lua
local Library = require(path.to.NebulaUI)
```

---

## 🚀 Quick Start

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USER/NebulaUI/main/NebulaUI.luau"))()

local Window = Library:CreateWindow({
    Name = "Nebula",
    Subtitle = "Universal Script Hub",  -- shown under the title
    Size = UDim2.fromOffset(600, 420),
    ToggleKey = Enum.KeyCode.RightShift,
    Accent = Color3.fromRGB(120, 90, 220),   -- optional accent override
    Accent2 = Color3.fromRGB(90, 100, 200),  -- secondary accent
})

local Tab = Window:CreateTab("Main")

Tab:AddSection("Combat")

Tab:AddToggle({
    Name = "Auto Attack",
    Flag = "AutoAttack",
    Default = false,
    Callback = function(state)
        print("Auto Attack:", state)
    end,
})

Tab:AddSlider({
    Name = "Attack Range",
    Flag = "AttackRange",
    Min = 10,
    Max = 100,
    Default = 25,
    Suffix = " studs",
    Increment = 1,
    Callback = function(v)
        print("Range set to", v)
    end,
})

Tab:AddDropdown({
    Name = "Target Mode",
    Flag = "TargetMode",
    Options = { "Closest", "Lowest HP", "Random" },
    Default = "Closest",
    Callback = function(opt)
        print("Mode:", opt)
    end,
})

Tab:AddKeybind({
    Name = "Toggle UI",
    Flag = "UIKeybind",
    Default = Enum.KeyCode.RightShift,
    Changed = function(key)
        print("Keybind changed to", key and key.Name or "None")
    end,
})

Tab:AddColorPicker({
    Name = "ESP Color",
    Flag = "ESPColor",
    Default = Color3.fromRGB(120, 90, 220),
    Callback = function(c)
        print("Color:", c)
    end,
})

-- Persist settings
Library:SaveConfig("myconfig")
Library:LoadConfig("myconfig")

-- Notify
Window:Notify({
    Title = "Loaded",
    Content = "Nebula UI ready.",
    Duration = 4,
})
```

---

## 🎨 Theming

The library exposes a global `Theme` table. Override before or during `CreateWindow`:

```lua
local Library = loadstring(...)()

-- Global overrides (affect all future windows)
Library.Theme.Accent = Color3.fromRGB(180, 60, 200)
Library.Theme.Background = Color3.fromRGB(10, 10, 16)

-- Or per-window
local Window = Library:CreateWindow({
    Name = "Custom",
    Accent = Color3.fromRGB(200, 120, 60),
    Accent2 = Color3.fromRGB(220, 160, 80),
})
```

### Default Palette

| Key | Default | Use |
|-----|---------|-----|
| `Background` | `#0E0E14` | Window base |
| `Topbar` | `#121218` | Top bar |
| `Sidebar` | `#101016` | Sidebar |
| `Element` | `#16161E` | Input backgrounds |
| `ElementHover` | `#1E1E2A` | Hover state |
| `Outline` | `#323246` | Borders, dividers |
| `Accent` | `#785ADC` | Primary accent (purple) |
| `Accent2` | `#5A64C8` | Secondary accent |
| `Text` | `#EBEBF5` | Primary text |
| `SubText` | `#8C8CA5` | Secondary text |
| `Danger` | `#DC4646` | Destructive actions |
| `Success` | `#32C65E` | Success states |

---

## 🧩 Element API Reference

All elements return an **API table** with at minimum:

```lua
api:Set(value, silent?)  -- Update value (silent = skip callback)
api:Get()                -- Retrieve current value
```

### Button

```lua
Tab:AddButton({
    Name = "Execute",
    Callback = function() print("Clicked") end,
})
```

### Toggle

```lua
local api = Tab:AddToggle({
    Name = "Enabled",
    Flag = "MyToggle",           -- auto-saves to Library.Flags
    Default = false,
    Callback = function(state) end,
})

api:Set(true)    -- programmatic
api:Get()        -- current bool
```

### Slider

```lua
Tab:AddSlider({
    Name = "Speed",
    Flag = "WalkSpeed",
    Min = 16,
    Max = 100,
    Default = 16,
    Increment = 1,
    Suffix = " wp/s",
    Callback = function(v) end,
})
```

### Dropdown

```lua
local api = Tab:AddDropdown({
    Name = "Mode",
    Flag = "Mode",
    Options = { "Legit", "Rage", "Blatant" },
    Default = "Legit",
    Callback = function(opt) end,
})

api:Refresh({ "New", "Options" })  -- replace at runtime
```

### TextBox

```lua
Tab:AddTextBox({
    Name = "Webhook URL",
    Flag = "Webhook",
    Placeholder = "https://discord.com/api/webhooks/...",
    Default = "",
    Numeric = false,
    Callback = function(text, enterPressed) end,
})
```

### Keybind

```lua
Tab:AddKeybind({
    Name = "Fly Key",
    Flag = "FlyKey",
    Default = Enum.KeyCode.F,
    Callback = function(key) end,        -- fired on key press
    Changed = function(key) end,         -- fired when user rebinds
})
```

### ColorPicker

```lua
Tab:AddColorPicker({
    Name = "Box Color",
    Flag = "BoxColor",
    Default = Color3.fromRGB(120, 90, 220),
    Callback = function(color) end,
})
```

### Section & Label

```lua
Tab:AddSection("Visuals")

local label = Tab:AddLabel("Status: Idle")
label:Set("Status: Running")
```

---

## 💾 Config System

Flags registered via `Flag = "name"` are stored in `Library.Flags` and persisted via:

```lua
Library:SaveConfig("config_name")   -- writes Nebula_config_name.json
Library:LoadConfig("config_name")   -- reads & applies setters
```

Supported types: `boolean`, `number`, `string`, `Color3`, `Enum.KeyCode` (stored as name).

---

## 🪟 Window Methods

```lua
Window:Toggle()                    -- show/hide
Window:SetVisible(true/false)
Window:SetSubtitle("New subtitle") -- update subtitle at runtime
Window:Notify({ Title, Content, Duration })
Window:Destroy()                   -- cleanup
```

---

## 📱 Mobile Support

- Touch dragging on titlebar
- Floating toggle button (auto-created on touch devices)
- All inputs work with touch

---

## 🛠️ Advanced: Custom Accent Per Script

```lua
local Library = loadstring(...)()

local Window = Library:CreateWindow({
    Name = "My Script",
    Subtitle = "v2.4.1 • Premium",
    Accent = Color3.fromHex("#A855F7"),
    Accent2 = Color3.fromHex("#7C3AED"),
})
```

---

## 📄 License

MIT — do whatever you want, just keep the header.

---

## 🤝 Credits

- **Hush** — architecture & design
- AI-assisted implementation

---

<p align="center">
  <b>Nebula UI</b> — clean, configurable, yours.
</p>
