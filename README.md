# Virgoboy UI

Library UI ringan untuk Roblox (Luau).

## Load

```lua
local Virgoboy = loadstring(game:HttpGet("https://raw.githubusercontent.com/Vircap02/Virgoboy-UI/refs/heads/main/Virgoboy.lua"))()
```

## Contoh

```lua
local Window = Virgoboy:CreateWindow({
    Name = "Virgoboy UI",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Main = Window:CreateTab("Main")

Main:CreateSection("Player")

Main:CreateButton({
    Name = "Hello",
    Callback = function() Virgoboy:Notify({ Title = "Virgoboy", Content = "Halo!", Duration = 3 }) end,
})

Main:CreateToggle({
    Name = "Auto Farm", CurrentValue = false, Flag = "AutoFarm",
    Callback = function(v) print("AutoFarm:", v) end,
})

Main:CreateSlider({
    Name = "WalkSpeed", Range = {16, 200}, Increment = 1, Suffix = "studs", CurrentValue = 16, Flag = "WS",
    Callback = function(v)
        local h = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v end
    end,
})

Main:CreateDropdown({
    Name = "Mode", Options = {"Easy", "Normal", "Hard"}, CurrentOption = "Normal", Flag = "Mode",
    Callback = function(v) print("Mode:", v) end,
})

Main:CreateInput({
    Name = "Nama", Placeholder = "Ketik...", Flag = "Nama",
    Callback = function(t) print("Input:", t) end,
})

Main:CreateKeybind({
    Name = "Aksi", CurrentKeybind = Enum.KeyCode.F, Flag = "Aksi",
    Callback = function() print("Keybind ditekan") end,
})

Main:CreateLabel("Dibuat oleh Virgoboy")
```

## API

| Method | Parameter |
|---|---|
| `Virgoboy:CreateWindow` | `Name`, `ToggleKey` |
| `Virgoboy:Notify` | `Title`, `Content`, `Duration` |
| `Window:CreateTab(name)` | - |
| `Tab:CreateSection(name)` | - |
| `Tab:CreateLabel(text)` | - |
| `Tab:CreateButton` | `Name`, `Callback` |
| `Tab:CreateToggle` | `Name`, `CurrentValue`, `Flag`, `Callback` |
| `Tab:CreateSlider` | `Name`, `Range`, `Increment`, `Suffix`, `CurrentValue`, `Flag`, `Callback` |
| `Tab:CreateDropdown` | `Name`, `Options`, `CurrentOption`, `Flag`, `Callback` |
| `Tab:CreateInput` | `Name`, `Placeholder`, `CurrentValue`, `ClearOnFocus`, `Flag`, `Callback` |
| `Tab:CreateKeybind` | `Name`, `CurrentKeybind`, `Flag`, `Callback` |

Nilai elemen tersimpan di `Virgoboy.Flags[FlagName]`.
Return value Toggle/Slider/Dropdown punya `:Set(value)`; Dropdown punya `:Refresh(options)`.

## Theme

Ubah sebelum `CreateWindow`:

```lua
Virgoboy.Theme.Accent = Color3.fromRGB(255, 80, 120)
```
