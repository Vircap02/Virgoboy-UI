--[[
    Virgoboy UI Library
    Version : 1.0.0
    Author  : Virgoboy
    License : MIT
]]

local Virgoboy = { Version = "1.0.0", Flags = {} }

local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")

----------------------------------------------------------------
-- THEME
----------------------------------------------------------------
local Theme = {
    Background = Color3.fromRGB(18, 18, 26),
    Topbar     = Color3.fromRGB(26, 26, 38),
    Sidebar    = Color3.fromRGB(22, 22, 32),
    Element    = Color3.fromRGB(32, 32, 46),
    Stroke     = Color3.fromRGB(52, 52, 72),
    Accent     = Color3.fromRGB(138, 99, 255),
    Text       = Color3.fromRGB(240, 240, 250),
    SubText    = Color3.fromRGB(150, 150, 175),
}
Virgoboy.Theme = Theme

----------------------------------------------------------------
-- UTILITIES
----------------------------------------------------------------
local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, c in ipairs(children or {}) do c.Parent = o end
    return o
end

local function Tween(o, t, p)
    TweenService:Create(o, TweenInfo.new(t or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p):Play()
end

local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r or 6) }) end
local function Stroke(c) return New("UIStroke", { Color = c or Theme.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
local function Fire(cb, ...) if cb then task.spawn(pcall, cb, ...) end end
local function IsPointer(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function GetParent()
    local ok, ui = pcall(function() return gethui and gethui() end)
    if ok and ui then return ui end
    ok, ui = pcall(function() return game:GetService("CoreGui") end)
    if ok and ui then
        local t = pcall(function() return ui.Name end)
        if t then return ui end
    end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function Draggable(handle, target)
    local dragging, startPos, startInput
    handle.InputBegan:Connect(function(i)
        if IsPointer(i) then
            dragging, startInput, startPos = true, i.Position, target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startInput
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

----------------------------------------------------------------
-- GUI ROOT + NOTIFICATIONS
----------------------------------------------------------------
local Gui, NotifyHolder
local function EnsureGui()
    if Gui and Gui.Parent then return end
    Gui = New("ScreenGui", {
        Name = "VirgoboyUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999, IgnoreGuiInset = true,
    })
    Gui.Parent = GetParent()
    NotifyHolder = New("Frame", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.fromOffset(280, 400), BackgroundTransparency = 1, Parent = Gui,
    }, { New("UIListLayout", {
        Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }) })
end

function Virgoboy:Notify(o)
    EnsureGui()
    o = o or {}
    local f = New("Frame", {
        Size = UDim2.fromOffset(280, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Topbar, Parent = NotifyHolder,
    }, {
        Corner(8), Stroke(Theme.Accent),
        New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
        New("UIListLayout", { Padding = UDim.new(0, 4) }),
    })
    New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold,
        Text = o.Title or "Virgoboy", TextColor3 = Theme.Text, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Parent = f })
    New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.Gotham, Text = o.Content or "", TextColor3 = Theme.SubText, TextSize = 13, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = f })
    task.delay(o.Duration or 4, function()
        if f and f.Parent then f:Destroy() end
    end)
end

----------------------------------------------------------------
-- ELEMENT BUILDER
----------------------------------------------------------------
local function BuildElements(page)
    local E = {}

    local function Base(h)
        return New("Frame", {
            Size = UDim2.new(1, 0, 0, h or 36), BackgroundColor3 = Theme.Element,
            BorderSizePixel = 0, ClipsDescendants = true, Parent = page,
        }, { Corner(6), Stroke() })
    end

    local function Title(parent, text, align)
        return New("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, 36),
            Font = Enum.Font.GothamMedium, Text = text or "", TextColor3 = Theme.Text, TextSize = 13,
            TextXAlignment = align or Enum.TextXAlignment.Left, Parent = parent,
        })
    end

    function E:CreateSection(name)
        New("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.GothamBold,
            Text = string.upper(name or "SECTION"), TextColor3 = Theme.Accent, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, Parent = page,
        })
    end

    function E:CreateLabel(text)
        local f = Base()
        local l = Title(f, text)
        l.TextColor3 = Theme.SubText
        return { Set = function(_, t) l.Text = t end }
    end

    function E:CreateButton(o)
        local f = Base()
        Title(f, o.Name)
        local b = New("TextButton", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", Parent = f })
        b.MouseEnter:Connect(function() Tween(f, 0.15, { BackgroundColor3 = Theme.Stroke }) end)
        b.MouseLeave:Connect(function() Tween(f, 0.15, { BackgroundColor3 = Theme.Element }) end)
        b.MouseButton1Click:Connect(function()
            f.BackgroundColor3 = Theme.Accent
            Tween(f, 0.3, { BackgroundColor3 = Theme.Element })
            Fire(o.Callback)
        end)
    end

    function E:CreateToggle(o)
        local f = Base()
        Title(f, o.Name)
        local sw = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(38, 20), BackgroundColor3 = Theme.Stroke, Parent = f,
        }, { Corner(10) })
        local knob = New("Frame", {
            Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = Theme.Text, Parent = sw,
        }, { Corner(8) })
        local api = { Value = false }
        function api:Set(v)
            api.Value = v and true or false
            Tween(sw, 0.2, { BackgroundColor3 = api.Value and Theme.Accent or Theme.Stroke })
            Tween(knob, 0.2, { Position = api.Value and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2) })
            if o.Flag then Virgoboy.Flags[o.Flag] = api.Value end
            Fire(o.Callback, api.Value)
        end
        New("TextButton", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", Parent = f })
            .MouseButton1Click:Connect(function() api:Set(not api.Value) end)
        api:Set(o.CurrentValue or false)
        return api
    end

    function E:CreateSlider(o)
        local min, max, inc = o.Range[1], o.Range[2], o.Increment or 1
        local f = Base(52)
        Title(f, o.Name)
        local val = Title(f, "", Enum.TextXAlignment.Right)
        val.TextColor3 = Theme.SubText
        local bar = New("Frame", {
            Position = UDim2.new(0, 12, 0, 36), Size = UDim2.new(1, -24, 0, 6),
            BackgroundColor3 = Theme.Stroke, Parent = f,
        }, { Corner(3) })
        local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, Parent = bar }, { Corner(3) })
        local api = { Value = min }
        function api:Set(v)
            v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
            v = tonumber(string.format("%.4f", v))
            api.Value = v
            Tween(fill, 0.08, { Size = UDim2.fromScale((v - min) / (max - min), 1) })
            val.Text = tostring(v) .. (o.Suffix and (" " .. o.Suffix) or "")
            if o.Flag then Virgoboy.Flags[o.Flag] = v end
            Fire(o.Callback, v)
        end
        local dragging = false
        local function update(x)
            local r = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            api:Set(min + (max - min) * r)
        end
        f.InputBegan:Connect(function(i) if IsPointer(i) then dragging = true update(i.Position.X) end end)
        UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                update(i.Position.X)
            end
        end)
        UIS.InputEnded:Connect(function(i) if IsPointer(i) then dragging = false end end)
        api:Set(o.CurrentValue or min)
        return api
    end

    function E:CreateDropdown(o)
        local opts = o.Options or {}
        local f = Base()
        Title(f, o.Name)
        local cur = Title(f, "", Enum.TextXAlignment.Right)
        cur.TextColor3 = Theme.SubText
        local list = New("Frame", {
            Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, Parent = f,
        }, {
            New("UIListLayout", { Padding = UDim.new(0, 2) }),
            New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
        })
        local open = false
        local api = { Value = nil }
        local function resize()
            Tween(f, 0.2, { Size = UDim2.new(1, 0, 0, open and (38 + #opts * 28 + 4) or 36) })
        end
        function api:Set(v)
            api.Value = v
            cur.Text = tostring(v)
            if o.Flag then Virgoboy.Flags[o.Flag] = v end
            Fire(o.Callback, v)
        end
        function api:Refresh(newOpts)
            opts = newOpts
            for _, c in ipairs(list:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
            for _, name in ipairs(opts) do
                local b = New("TextButton", {
                    Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Theme.Background, Font = Enum.Font.Gotham,
                    Text = tostring(name), TextColor3 = Theme.Text, TextSize = 12, AutoButtonColor = false, Parent = list,
                }, { Corner(5) })
                b.MouseEnter:Connect(function() Tween(b, 0.1, { BackgroundColor3 = Theme.Stroke }) end)
                b.MouseLeave:Connect(function() Tween(b, 0.1, { BackgroundColor3 = Theme.Background }) end)
                b.MouseButton1Click:Connect(function() api:Set(name) open = false resize() end)
            end
            resize()
        end
        New("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), Text = "", Parent = f })
            .MouseButton1Click:Connect(function() open = not open resize() end)
        api:Refresh(opts)
        api:Set(o.CurrentOption or opts[1])
        return api
    end

    function E:CreateInput(o)
        local f = Base()
        Title(f, o.Name)
        local box = New("TextBox", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(120, 24),
            BackgroundColor3 = Theme.Background, Font = Enum.Font.Gotham, Text = o.CurrentValue or "",
            PlaceholderText = o.Placeholder or "...", PlaceholderColor3 = Theme.SubText, TextColor3 = Theme.Text,
            TextSize = 12, ClearTextOnFocus = false, Parent = f,
        }, { Corner(5), Stroke() })
        box.FocusLost:Connect(function()
            if o.Flag then Virgoboy.Flags[o.Flag] = box.Text end
            Fire(o.Callback, box.Text)
            if o.ClearOnFocus then box.Text = "" end
        end)
        return { Set = function(_, t) box.Text = t end, Get = function() return box.Text end }
    end

    function E:CreateKeybind(o)
        local f = Base()
        Title(f, o.Name)
        local api = { Value = o.CurrentKeybind or Enum.KeyCode.E }
        local listening = false
        local btn = New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(80, 24),
            BackgroundColor3 = Theme.Background, Font = Enum.Font.GothamMedium, Text = api.Value.Name,
            TextColor3 = Theme.Text, TextSize = 12, Parent = f,
        }, { Corner(5), Stroke() })
        btn.MouseButton1Click:Connect(function() listening = true btn.Text = "..." end)
        UIS.InputBegan:Connect(function(i, gpe)
            if listening and i.UserInputType == Enum.UserInputType.Keyboard then
                listening = false
                api.Value = i.KeyCode
                btn.Text = i.KeyCode.Name
                if o.Flag then Virgoboy.Flags[o.Flag] = i.KeyCode end
            elseif not gpe and i.KeyCode == api.Value then
                Fire(o.Callback)
            end
        end)
        return api
    end

    return E
end

----------------------------------------------------------------
-- WINDOW
----------------------------------------------------------------
function Virgoboy:CreateWindow(o)
    EnsureGui()
    o = o or {}
    local toggleKey = o.ToggleKey or Enum.KeyCode.RightShift

    local main = New("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(540, 340), BackgroundColor3 = Theme.Background, ClipsDescendants = true, Parent = Gui,
    }, { Corner(10), Stroke() })

    local top = New("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.Topbar, BorderSizePixel = 0, Parent = main })
    New("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -90, 1, 0),
        Font = Enum.Font.GothamBold, Text = o.Name or "Virgoboy UI", TextColor3 = Theme.Text, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = top,
    })
    local function TopBtn(txt, x)
        return New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(26, 26),
            BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = txt, TextColor3 = Theme.SubText,
            TextSize = 16, Parent = top,
        })
    end
    local minBtn, closeBtn = TopBtn("-", -40), TopBtn("x", -10)
    Draggable(top, main)

    local sidebar = New("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 36), Size = UDim2.new(0, 130, 1, -36), BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = main,
    }, {
        New("UIListLayout", { Padding = UDim.new(0, 4) }),
        New("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
    })
    local pages = New("Frame", {
        Position = UDim2.fromOffset(130, 36), Size = UDim2.new(1, -130, 1, -36), BackgroundTransparency = 1, Parent = main,
    })

    local Window, tabs, minimized, fullSize = {}, {}, false, main.Size

    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        Tween(main, 0.25, { Size = minimized and UDim2.fromOffset(fullSize.X.Offset, 36) or fullSize })
    end)
    closeBtn.MouseButton1Click:Connect(function() Gui:Destroy() end)
    UIS.InputBegan:Connect(function(i, gpe)
        if not gpe and i.KeyCode == toggleKey then main.Visible = not main.Visible end
    end)

    function Window:CreateTab(name)
        local btn = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Theme.Element, BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium, Text = name, TextColor3 = Theme.SubText, TextSize = 13,
            AutoButtonColor = false, Parent = sidebar,
        }, { Corner(6) })
        local page = New("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false, Parent = pages,
        }, {
            New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
            New("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12) }),
        })
        local entry = { btn = btn, page = page }
        table.insert(tabs, entry)

        local function select()
            for _, t in ipairs(tabs) do
                t.page.Visible = false
                Tween(t.btn, 0.15, { BackgroundTransparency = 1, TextColor3 = Theme.SubText })
            end
            page.Visible = true
            Tween(btn, 0.15, { BackgroundTransparency = 0, TextColor3 = Theme.Accent })
        end
        btn.MouseButton1Click:Connect(select)
        if #tabs == 1 then select() end

        return BuildElements(page)
    end

    function Window:Destroy() Gui:Destroy() end
    function Window:Toggle() main.Visible = not main.Visible end

    return Window
end

return Virgoboy
