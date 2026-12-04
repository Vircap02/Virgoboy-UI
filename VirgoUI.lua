--// VirgoUI Library
--// Usage: local VirgoUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Vircap02/Virgoboy-UI/refs/heads/main/VirgoUI.lua"))()

local cloneref = cloneref or function(x) return x end
local coreGui = cloneref(game:GetService("CoreGui"))
local userInputService = cloneref(game:GetService("UserInputService"))
local runService = cloneref(game:GetService("RunService"))
local tweenService = cloneref(game:GetService("TweenService"))

local Library = {}
Library.__index = Library

local THEME = {
    BG = Color3.fromRGB(15, 12, 22),
    MIN_NORMAL = Color3.fromRGB(45, 25, 15),
    MIN_HOVER = Color3.fromRGB(70, 35, 18),
    CLOSE_NORMAL = Color3.fromRGB(45, 15, 15),
    CLOSE_HOVER = Color3.fromRGB(80, 20, 20),
}

local STROKE_CS = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 15, 60)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(220, 100, 0)),
    ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 140, 0)),
    ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 140, 0)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(220, 100, 0)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 15, 60)),
})

local FULL_W, FULL_H = 290, 42
local MINI_W, MINI_H = 42, 42

function Library.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Library)

    local guiName = opts.Name or "VirgoUI"
    local titleText = opts.Title or "VIRGOBOY UI"
    local descText = opts.Description or "Made By Virgoboy"
    local logo = opts.Logo or "rbxassetid://134667732794034"

    self.Minimized = false
    self._grads = {}
    self._conns = {}

    local function connect(signal, fn)
        local c = signal:Connect(fn)
        table.insert(self._conns, c)
        return c
    end

    if coreGui:FindFirstChild(guiName) then
        coreGui[guiName]:Destroy()
    end

    local function animStroke(parent, thick)
        local s = Instance.new("UIStroke")
        s.Thickness = thick or 1
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Color = Color3.new(1, 1, 1)
        s.Parent = parent
        local g = Instance.new("UIGradient")
        g.Color = STROKE_CS
        g.Rotation = 45
        g.Parent = s
        table.insert(self._grads, g)
        return s
    end

    local function pressTween(btn, scale, normal)
        tweenService:Create(btn, TweenInfo.new(0.05), {BackgroundColor3 = Color3.fromRGB(20, 8, 5)}):Play()
        tweenService:Create(scale, TweenInfo.new(0.07, Enum.EasingStyle.Linear), {Scale = 0.93}):Play()
        task.delay(0.07, function()
            if not btn.Parent then return end
            tweenService:Create(btn, TweenInfo.new(0.18), {BackgroundColor3 = normal}):Play()
            tweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        end)
    end

    local function makeButton(text, color, textColor, size, posX)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 22, 0, 22)
        b.Position = UDim2.new(1, posX, 0, 8)
        b.BackgroundColor3 = color
        b.Text = text
        b.TextColor3 = textColor
        b.Font = Enum.Font.GothamBlack
        b.TextSize = size
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
        animStroke(b, 1)
        local sc = Instance.new("UIScale")
        sc.Scale = 1
        sc.Parent = b
        return b, sc
    end

    -- ScreenGui
    local gui = Instance.new("ScreenGui")
    gui.Name = guiName
    gui.ResetOnSpawn = false
    gui.Parent = coreGui
    self.Gui = gui

    -- Main panel
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, FULL_W, 0, FULL_H)
    main.Position = UDim2.new(0.5, -FULL_W // 2, 0.4, -FULL_H // 2)
    main.BackgroundColor3 = THEME.BG
    main.BackgroundTransparency = 0.15
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Active = true
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
    animStroke(main, 1.5)
    self.Main = main

    local logoImg = Instance.new("ImageLabel")
    logoImg.Size = UDim2.new(0, 24, 0, 24)
    logoImg.Position = UDim2.new(0, 10, 0, 9)
    logoImg.BackgroundTransparency = 1
    logoImg.Image = logo
    logoImg.Parent = main

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -96, 0, 16)
    title.Position = UDim2.new(0, 40, 0, 8)
    title.BackgroundTransparency = 1
    title.Text = titleText
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 11.5
    title.TextColor3 = Color3.fromRGB(255, 140, 0)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = main
    self.TitleLabel = title

    local tGrad = Instance.new("UIGradient")
    tGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 170, 50)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 50)),
    })
    tGrad.Parent = title

    local desc = Instance.new("TextLabel")
    desc.Size = UDim2.new(1, -96, 0, 10)
    desc.Position = UDim2.new(0, 40, 0, 22)
    desc.BackgroundTransparency = 1
    desc.Text = descText
    desc.Font = Enum.Font.GothamMedium
    desc.TextSize = 8.5
    desc.TextColor3 = Color3.fromRGB(180, 130, 220)
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.Parent = main
    self.DescLabel = desc

    -- Buttons
    local closeBtn, closeScale = makeButton("X", THEME.CLOSE_NORMAL, Color3.fromRGB(255, 120, 120), 11, -30)
    closeBtn.Parent = main
    local minBtn, minScale = makeButton("-", THEME.MIN_NORMAL, Color3.fromRGB(255, 200, 100), 13, -56)
    minBtn.Parent = main

    -- Floating icon
    local floatingIcon = Instance.new("ImageButton")
    floatingIcon.Size = UDim2.new(0, MINI_W, 0, MINI_H)
    floatingIcon.Position = main.Position
    floatingIcon.BackgroundColor3 = THEME.BG
    floatingIcon.BackgroundTransparency = 0.15
    floatingIcon.Image = logo
    floatingIcon.Visible = false
    floatingIcon.AutoButtonColor = false
    floatingIcon.BorderSizePixel = 0
    floatingIcon.Parent = gui
    Instance.new("UICorner", floatingIcon).CornerRadius = UDim.new(0, 10)
    animStroke(floatingIcon, 1.5)

    -- Hover / press
    connect(minBtn.MouseEnter, function()
        tweenService:Create(minBtn, TweenInfo.new(0.15), {BackgroundColor3 = THEME.MIN_HOVER}):Play()
    end)
    connect(minBtn.MouseLeave, function()
        tweenService:Create(minBtn, TweenInfo.new(0.15), {BackgroundColor3 = THEME.MIN_NORMAL}):Play()
    end)
    connect(minBtn.MouseButton1Down, function()
        pressTween(minBtn, minScale, THEME.MIN_NORMAL)
    end)

    connect(closeBtn.MouseEnter, function()
        tweenService:Create(closeBtn, TweenInfo.new(0.15), {BackgroundColor3 = THEME.CLOSE_HOVER}):Play()
    end)
    connect(closeBtn.MouseLeave, function()
        tweenService:Create(closeBtn, TweenInfo.new(0.15), {BackgroundColor3 = THEME.CLOSE_NORMAL}):Play()
    end)
    connect(closeBtn.MouseButton1Down, function()
        pressTween(closeBtn, closeScale, THEME.CLOSE_NORMAL)
    end)

    -- Actions
    connect(closeBtn.MouseButton1Click, function()
        self:Destroy()
    end)
    connect(minBtn.MouseButton1Click, function()
        self:Minimize()
    end)
    connect(floatingIcon.MouseButton1Click, function()
        self:Restore()
    end)

    self.FloatingIcon = floatingIcon

    -- Dragging
    local dragging, dragStart, startPos = false, nil, nil
    local function applyDrag(obj)
        connect(obj.InputBegan, function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                local abs = obj.AbsolutePosition
                obj.Position = UDim2.new(0, abs.X, 0, abs.Y)
                dragging = true
                dragStart = i.Position
                startPos = obj.Position
            end
        end)
    end
    applyDrag(main)
    applyDrag(floatingIcon)

    connect(userInputService.InputChanged, function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - dragStart
            local vp = workspace.CurrentCamera.ViewportSize
            local target = self.Minimized and floatingIcon or main
            local gs = target.AbsoluteSize
            target.Position = UDim2.new(
                0, math.clamp(startPos.X.Offset + d.X, 0, vp.X - gs.X),
                0, math.clamp(startPos.Y.Offset + d.Y, 0, vp.Y - gs.Y)
            )
        end
    end)
    connect(userInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- Stroke animation
    connect(runService.RenderStepped, function()
        local off = Vector2.new(math.sin(tick() * 2.8), 0)
        for _, g in ipairs(self._grads) do
            g.Offset = off
        end
    end)

    self._onClose = opts.OnClose
    return self
end

function Library:Minimize()
    if self.Minimized or not self.Main then return end
    self.Minimized = true
    self.FloatingIcon.Position = self.Main.Position
    local t = tweenService:Create(self.Main, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
        Size = UDim2.new(0, MINI_W, 0, MINI_H),
        BackgroundTransparency = 1,
    })
    t:Play()
    t.Completed:Connect(function()
        if self.Minimized and self.Main then
            self.Main.Visible = false
            self.FloatingIcon.Visible = true
        end
    end)
end

function Library:Restore()
    if not self.Minimized or not self.Main then return end
    self.Minimized = false
    self.Main.Position = self.FloatingIcon.Position
    self.Main.Visible = true
    self.FloatingIcon.Visible = false
    self.Main.Size = UDim2.new(0, MINI_W, 0, MINI_H)
    self.Main.BackgroundTransparency = 1
    tweenService:Create(self.Main, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {
        Size = UDim2.new(0, FULL_W, 0, FULL_H),
        BackgroundTransparency = 0.15,
    }):Play()
end

function Library:SetTitle(text)
    self.TitleLabel.Text = text
end

function Library:SetDescription(text)
    self.DescLabel.Text = text
end

function Library:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    if self._onClose then pcall(self._onClose) end
    local main, gui = self.Main, self.Gui
    local t = tweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
    })
    t:Play()
    t.Completed:Connect(function()
        for _, c in ipairs(self._conns) do c:Disconnect() end
        table.clear(self._conns)
        gui:Destroy()
    end)
end

return Library
