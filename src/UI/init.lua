local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Theme = require_module("Theme")
local Icons = require_module("Icons")
local Components = require_module("Components")
local Diagnostics = require_module("Diagnostics")

local S1X = {
    Version = "dev",
    Theme = Theme,
    Icons = Icons,
    Diagnostics = Diagnostics
}

local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = Tab

local Section = {}
Section.__index = Section

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function makeParent()
    local hiddenGetter = gethui

    if type(hiddenGetter) == "function" then
        local ok, result = pcall(hiddenGetter)
        if ok and result then
            return result
        end
    end

    local player = Players.LocalPlayer
    if player then
        return player:WaitForChild("PlayerGui")
    end

    error("S1X requires a client runtime with a local player")
end

local function createLabel(parent, text, size, color, font, properties)
    return Components.Text(parent, text, size, color, font, properties)
end

local function addRow(section, height)
    local row = Components.Create("Frame", section._content, {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    })

    return row
end

local function makeControl(section, name, getter, setter)
    local control = {
        Name = name,
        Get = getter,
        Set = setter
    }

    table.insert(section._window._controls, control)
    return control
end

local function makeButton(parent, text, width, theme)
    local button = Components.Create("TextButton", parent, {
        Size = UDim2.fromOffset(width or 104, 28),
        BackgroundColor3 = theme.SurfaceRaised,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = tostring(text or ""),
        TextColor3 = theme.Text,
        Font = theme.FontMedium,
        TextSize = 11
    })

    Components.Corner(button, 6)
    Components.Stroke(button, theme.Border, 0.18, 1)

    button.MouseEnter:Connect(function()
        Components.Tween(button, {BackgroundColor3 = theme.SurfaceHover})
    end)

    button.MouseLeave:Connect(function()
        Components.Tween(button, {BackgroundColor3 = theme.SurfaceRaised})
    end)

    return button
end

function Section:AddLabel(text)
    local row = addRow(self, 22)
    local label = createLabel(row, text, 11, self._theme.Muted, self._theme.Font, {
        Size = UDim2.new(1, 0, 1, 0)
    })

    return {
        Set = function(_, value)
            label.Text = tostring(value)
        end,
        Get = function()
            return label.Text
        end,
        Destroy = function()
            row:Destroy()
        end
    }
end

function Section:AddParagraph(title, content)
    local row = addRow(self, 64)
    local heading = createLabel(row, title, 12, self._theme.Text, self._theme.FontBold, {
        Position = UDim2.fromOffset(0, 1),
        Size = UDim2.new(1, 0, 0, 20)
    })
    local body = createLabel(row, content, 10, self._theme.Muted, self._theme.Font, {
        Position = UDim2.fromOffset(0, 23),
        Size = UDim2.new(1, 0, 0, 38),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top
    })

    return {
        SetTitle = function(_, value)
            heading.Text = tostring(value)
        end,
        SetContent = function(_, value)
            body.Text = tostring(value)
        end,
        Destroy = function()
            row:Destroy()
        end
    }
end

function Section:AddDivider()
    local row = addRow(self, 9)
    Components.Create("Frame", row, {
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = self._theme.Border,
        BorderSizePixel = 0
    })
end

function Section:AddButton(text, callback)
    local row = addRow(self, 34)
    local button = makeButton(row, text, self._window._compact and 116 or 136, self._theme)
    button.AnchorPoint = Vector2.new(1, 0.5)
    button.Position = UDim2.new(1, 0, 0.5, 0)

    self._window:_Connect(button.Activated, function()
        Components.SafeCall(callback)
    end)

    return {
        SetText = function(_, value)
            button.Text = tostring(value)
        end,
        SetEnabled = function(_, enabled)
            button.Active = enabled
            button.TextTransparency = enabled and 0 or 0.45
            button.BackgroundTransparency = enabled and 0 or 0.45
        end,
        Destroy = function()
            row:Destroy()
        end
    }
end

function Section:AddToggle(text, default, callback, id)
    local row = addRow(self, 34)
    local value = default == true
    local name = id or text
    createLabel(row, text, 11, self._theme.Text, self._theme.FontMedium, {
        Size = UDim2.new(1, -78, 1, 0)
    })
    local button = Components.Create("TextButton", row, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(48, 24),
        BackgroundColor3 = value and self._theme.AccentSoft or self._theme.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false
    })
    Components.Corner(button, 12)
    local knob = Components.Create("Frame", button, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = value and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
        Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = value and self._theme.Accent or self._theme.Muted,
        BorderSizePixel = 0
    })
    Components.Corner(knob, 10)

    local function setValue(nextValue, fire)
        value = nextValue == true
        Components.Tween(button, {
            BackgroundColor3 = value and self._theme.AccentSoft or self._theme.SurfaceRaised
        })
        Components.Tween(knob, {
            Position = value and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            BackgroundColor3 = value and self._theme.Accent or self._theme.Muted
        })

        if fire then
            Components.SafeCall(callback, value)
        end
    end

    self._window:_Connect(button.Activated, function()
        setValue(not value, true)
    end)

    return makeControl(self, name, function()
        return value
    end, function(_, nextValue)
        setValue(nextValue, true)
    end)
end

function Section:AddSlider(text, minimum, maximum, default, callback, step, id)
    local row = addRow(self, 54)
    local minValue = tonumber(minimum) or 0
    local maxValue = tonumber(maximum) or 100
    if maxValue < minValue then
        minValue, maxValue = maxValue, minValue
    end

    local increment = math.max(tonumber(step) or 1, 0.000001)
    local value = clamp(tonumber(default) or minValue, minValue, maxValue)
    createLabel(row, text, 11, self._theme.Text, self._theme.FontMedium, {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -72, 0, 20)
    })
    local valueLabel = createLabel(row, tostring(value), 10, self._theme.Muted, self._theme.FontMedium, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.fromOffset(68, 20),
        TextXAlignment = Enum.TextXAlignment.Right
    })
    local track = Components.Create("TextButton", row, {
        Position = UDim2.new(0, 0, 0, 31),
        Size = UDim2.new(1, 0, 0, 7),
        BackgroundColor3 = self._theme.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false
    })
    Components.Corner(track, 8)
    local fill = Components.Create("Frame", track, {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = self._theme.Accent,
        BorderSizePixel = 0
    })
    Components.Corner(fill, 8)
    local dragging = false
    local activeTouch

    local function formatValue(number)
        if increment < 1 then
            return string.format("%.2f", number)
        end
        return tostring(math.floor(number + 0.5))
    end

    local function setValue(nextValue, fire)
        local numeric = clamp(tonumber(nextValue) or minValue, minValue, maxValue)
        numeric = minValue + math.floor(((numeric - minValue) / increment) + 0.5) * increment
        numeric = clamp(numeric, minValue, maxValue)
        value = numeric
        local ratio = maxValue == minValue and 0 or (value - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        valueLabel.Text = formatValue(value)

        if fire then
            Components.SafeCall(callback, value)
        end
    end

    local function updateFromX(x)
        local width = math.max(track.AbsoluteSize.X, 1)
        local ratio = clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        setValue(minValue + ((maxValue - minValue) * ratio), true)
    end

    self._window:_Connect(track.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            updateFromX(input.Position.X)
        elseif input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            activeTouch = input
            updateFromX(input.Position.X)
        end
    end)

    self._window:_Connect(UserInputService.InputChanged, function(input)
        if not dragging then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromX(input.Position.X)
        elseif input.UserInputType == Enum.UserInputType.Touch and activeTouch then
            updateFromX(input.Position.X)
        end
    end)

    self._window:_Connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or (activeTouch and input == activeTouch) then
            dragging = false
            activeTouch = nil
        end
    end)

    setValue(value, false)

    return makeControl(self, id or text, function()
        return value
    end, function(_, nextValue)
        setValue(nextValue, true)
    end)
end

function Section:AddDropdown(text, options, default, callback, id)
    local row = addRow(self, 38)
    local choices = options or {}
    local index = 1

    for position, option in ipairs(choices) do
        if option == default then
            index = position
            break
        end
    end

    local dropdownWidth = self._window._compact and 104 or 132
    createLabel(row, text, 11, self._theme.Text, self._theme.FontMedium, {
        Size = UDim2.new(1, -(dropdownWidth + 10), 1, 0)
    })
    local button = makeButton(row, choices[index] or "None", dropdownWidth, self._theme)
    button.AnchorPoint = Vector2.new(1, 0.5)
    button.Position = UDim2.new(1, 0, 0.5, 0)

    local function setValue(nextValue, fire)
        local found
        for position, option in ipairs(choices) do
            if option == nextValue then
                index = position
                found = true
                break
            end
        end

        if not found then
            return
        end

        button.Text = tostring(choices[index])
        if fire then
            Components.SafeCall(callback, choices[index])
        end
    end

    self._window:_Connect(button.Activated, function()
        if #choices == 0 then
            return
        end
        index = (index % #choices) + 1
        setValue(choices[index], true)
    end)

    return makeControl(self, id or text, function()
        return choices[index]
    end, function(_, nextValue)
        setValue(nextValue, true)
    end)
end

function Section:AddInput(text, default, callback, placeholder, id)
    local row = addRow(self, 38)
    local inputWidth = self._window._compact and 104 or 140
    createLabel(row, text, 11, self._theme.Text, self._theme.FontMedium, {
        Size = UDim2.new(1, -(inputWidth + 10), 1, 0)
    })
    local box = Components.Create("TextBox", row, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(inputWidth, 28),
        BackgroundColor3 = self._theme.SurfaceRaised,
        BorderSizePixel = 0,
        Text = tostring(default or ""),
        PlaceholderText = tostring(placeholder or "Enter value"),
        PlaceholderColor3 = self._theme.Muted,
        TextColor3 = self._theme.Text,
        Font = self._theme.Font,
        TextSize = 10,
        ClearTextOnFocus = false
    })
    Components.Corner(box, 6)
    Components.Stroke(box, self._theme.Border, 0.2, 1)
    Components.Padding(box, 8, 0, 8, 0)

    self._window:_Connect(box.FocusLost, function()
        Components.SafeCall(callback, box.Text)
    end)

    return makeControl(self, id or text, function()
        return box.Text
    end, function(_, nextValue)
        box.Text = tostring(nextValue or "")
        Components.SafeCall(callback, box.Text)
    end)
end

function Section:AddKeybind(text, default, callback, id)
    local row = addRow(self, 36)
    local keyWidth = self._window._compact and 88 or 108
    createLabel(row, text, 11, self._theme.Text, self._theme.FontMedium, {
        Size = UDim2.new(1, -(keyWidth + 10), 1, 0)
    })
    local key = typeof(default) == "EnumItem" and default or nil
    local listening = false
    local button = makeButton(row, key and key.Name or "Unbound", keyWidth, self._theme)
    button.AnchorPoint = Vector2.new(1, 0.5)
    button.Position = UDim2.new(1, 0, 0.5, 0)

    local function setKey(nextKey, fire)
        key = nextKey
        button.Text = key and key.Name or "Unbound"
        if fire then
            Components.SafeCall(callback, key)
        end
    end

    self._window:_Connect(button.Activated, function()
        listening = true
        button.Text = "Press key"
    end)

    self._window:_Connect(UserInputService.InputBegan, function(input, processed)
        if listening then
            if input.KeyCode == Enum.KeyCode.Escape then
                listening = false
                setKey(nil, true)
            elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                listening = false
                setKey(input.KeyCode, true)
            end
            return
        end

        if not processed and key and input.KeyCode == key then
            Components.SafeCall(callback, key, true)
        end
    end)

    return makeControl(self, id or text, function()
        return key
    end, function(_, nextValue)
        setKey(nextValue, true)
    end)
end

function Section:AddColorPicker(text, default, callback, id)
    local row = addRow(self, 36)
    local colors = {
        Color3.fromRGB(126, 92, 255),
        Color3.fromRGB(66, 180, 255),
        Color3.fromRGB(83, 205, 143),
        Color3.fromRGB(255, 174, 82),
        Color3.fromRGB(239, 93, 108),
        Color3.fromRGB(235, 238, 245)
    }
    local value = typeof(default) == "Color3" and default or colors[1]
    local index = 1
    createLabel(row, text, 11, self._theme.Text, self._theme.FontMedium, {
        Size = UDim2.new(1, -72, 1, 0)
    })
    local button = Components.Create("TextButton", row, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(52, 22),
        BackgroundColor3 = value,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false
    })
    Components.Corner(button, 6)
    Components.Stroke(button, self._theme.Border, 0.1, 1)

    local function setValue(nextValue, fire)
        if typeof(nextValue) ~= "Color3" then
            return
        end
        value = nextValue
        button.BackgroundColor3 = value
        if fire then
            Components.SafeCall(callback, value)
        end
    end

    self._window:_Connect(button.Activated, function()
        index = (index % #colors) + 1
        setValue(colors[index], true)
    end)

    return makeControl(self, id or text, function()
        return value
    end, function(_, nextValue)
        setValue(nextValue, true)
    end)
end

function Section:AddSpacer(height)
    addRow(self, math.max(tonumber(height) or 8, 1))
end

function Tab:AddSection(name)
    local frame = Components.Create("Frame", self._page, {
        Size = UDim2.new(1, -8, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = self._theme.Surface,
        BorderSizePixel = 0
    })
    Components.Corner(frame, 9)
    Components.Stroke(frame, self._theme.Border, 0.35, 1)
    Components.Padding(frame, 12, 10, 12, 11)
    Components.List(frame, 7)

    createLabel(frame, name, 11, self._theme.Text, self._theme.FontBold, {
        Size = UDim2.new(1, 0, 0, 21)
    })

    local content = Components.Create("Frame", frame, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1
    })
    Components.List(content, 4)

    local section = setmetatable({
        _window = self._window,
        _theme = self._theme,
        _content = content
    }, Section)

    return section
end

function Window:_Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self._connections, connection)
    return connection
end

function Window:_RegisterCleanup(callback)
    if type(callback) == "function" then
        table.insert(self._cleanups, callback)
    end
end

function Window:AddTab(name, icon)
    local tabName = tostring(name or "Tab")
    local page = Components.Create("ScrollingFrame", self._pages, {
        Name = "Page_" .. tabName:gsub("%W", ""),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = self._theme.Muted,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    })
    Components.Padding(page, 2, 2, 8, 12)
    Components.List(page, 10)

    local button = Components.Create("TextButton", self._sidebar, {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = self._theme.Surface,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false
    })
    Components.Corner(button, 7)

    local iconValue = Icons.Resolve(icon or "circle")
    local iconObject
    local compact = self._compact

    if string.sub(iconValue, 1, 13) == "rbxassetid://" then
        iconObject = Components.Create("ImageLabel", button, {
            Position = UDim2.fromOffset(compact and 7 or 14, 9),
            Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1,
            Image = iconValue,
            ImageColor3 = self._theme.Muted
        })
    else
        iconObject = createLabel(button, iconValue, 16, self._theme.Muted, self._theme.FontMedium, {
            Position = UDim2.fromOffset(compact and 4 or 11, 0),
            Size = UDim2.fromOffset(22, 36),
            TextXAlignment = Enum.TextXAlignment.Center
        })
    end
    local titleText = createLabel(button, tabName, 11, self._theme.Muted, self._theme.FontMedium, {
        Position = UDim2.fromOffset(compact and 30 or 41, 0),
        Size = UDim2.new(1, compact and -36 or -48, 1, 0)
    })

    local tab = setmetatable({
        Name = tabName,
        _window = self,
        _theme = self._theme,
        _page = page,
        _button = button,
        _iconObject = iconObject,
        _titleText = titleText
    }, Tab)

    table.insert(self._tabs, tab)

    local function selectTab()
        if self._destroyed then
            return
        end

        self._activeTab = tab

        for _, current in ipairs(self._tabs) do
            local active = current == tab
            current._page.Visible = active
            current._button.BackgroundColor3 = active and self._theme.AccentSoft or self._theme.Surface
            current._titleText.TextColor3 = active and self._theme.Text or self._theme.Muted
            if current._iconObject:IsA("TextLabel") then
                current._iconObject.TextColor3 = active and self._theme.Accent or self._theme.Muted
            else
                current._iconObject.ImageColor3 = active and self._theme.Accent or self._theme.Muted
            end
        end
    end

    self:_Connect(button.Activated, selectTab)

    if #self._tabs == 1 then
        selectTab()
    end

    return tab
end

function Window:SetTitle(title)
    self._titleLabel.Text = tostring(title)
end

function Window:SetVisible(visible)
    self._main.Visible = visible == true
end

function Window:Toggle()
    self:SetVisible(not self._main.Visible)
end

function Window:GetConfig()
    local values = {}

    for _, control in ipairs(self._controls) do
        values[control.Name] = control.Get()
    end

    return values
end

function Window:Notify(title, message, duration)
    if self._destroyed then
        return
    end

    local toast = Components.Create("Frame", self._toastHolder, {
        Size = UDim2.fromOffset(270, 66),
        BackgroundColor3 = self._theme.SurfaceRaised,
        BorderSizePixel = 0
    })
    Components.Corner(toast, 9)
    Components.Stroke(toast, self._theme.Border, 0.1, 1)
    createLabel(toast, title, 11, self._theme.Text, self._theme.FontBold, {
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.new(1, -24, 0, 20)
    })
    createLabel(toast, message, 10, self._theme.Muted, self._theme.Font, {
        Position = UDim2.fromOffset(12, 29),
        Size = UDim2.new(1, -24, 0, 28),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top
    })

    task.delay(duration or 3, function()
        if toast.Parent then
            Components.Tween(toast, {BackgroundTransparency = 1}, 0.18)
            task.wait(0.2)
            toast:Destroy()
        end
    end)

    return toast
end

function Window:Destroy()
    if self._destroyed then
        return
    end

    self._destroyed = true

    for _, connection in ipairs(self._connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    for _, cleanup in ipairs(self._cleanups) do
        Components.SafeCall(cleanup)
    end

    table.clear(self._connections)
    table.clear(self._cleanups)

    if self._gui then
        self._gui:Destroy()
    end
end

local function createWindow(options)
    local settings = options or {}
    local theme = settings.Theme or Theme
    local gui = Components.Create("ScreenGui", nil, {
        Name = "S1X_" .. HttpService:GenerateGUID(false):gsub("-", ""),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 9000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })

    local parent = makeParent()
    local parentOk, parentError = pcall(function()
        gui.Parent = parent
    end)

    if not parentOk then
        gui:Destroy()
        error("S1X could not create its screen interface: " .. tostring(parentError))
    end

    local main = Components.Create("Frame", gui, {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = settings.Size or UDim2.fromOffset(690, 478),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true
    })
    Components.Corner(main, 11)
    Components.Stroke(main, theme.Border, 0.08, 1)

    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local compact = viewport.X < 620 or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
    local sidebarWidth = compact and 112 or 154
    if compact and not settings.Size then
        main.Size = UDim2.new(0.94, 0, 0.84, 0)
    end

    local topbar = Components.Create("Frame", main, {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0
    })

    local brandMark = Components.Create("Frame", topbar, {
        Position = UDim2.fromOffset(13, 10),
        Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = theme.AccentSoft,
        BorderSizePixel = 0
    })
    Components.Corner(brandMark, 7)
    createLabel(brandMark, "S", 15, theme.Text, theme.FontBold, {
        Size = UDim2.fromScale(1, 1),
        TextXAlignment = Enum.TextXAlignment.Center
    })

    local titleLabel = createLabel(topbar, settings.Title or "S1X", 12, theme.Text, theme.FontBold, {
        Position = UDim2.fromOffset(48, 0),
        Size = UDim2.new(1, -128, 1, 0)
    })

    local minimize = Components.Create("TextButton", topbar, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -44, 0.5, 0),
        Size = UDim2.fromOffset(27, 27),
        BackgroundColor3 = theme.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "−",
        TextColor3 = theme.Muted,
        Font = theme.FontMedium,
        TextSize = 16,
        AutoButtonColor = false
    })
    Components.Corner(minimize, 6)

    local close = Components.Create("TextButton", topbar, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(27, 27),
        BackgroundColor3 = theme.SurfaceRaised,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = theme.Muted,
        Font = theme.FontMedium,
        TextSize = 16,
        AutoButtonColor = false
    })
    Components.Corner(close, 6)

    local body = Components.Create("Frame", main, {
        Position = UDim2.fromOffset(0, 46),
        Size = UDim2.new(1, 0, 1, -46),
        BackgroundTransparency = 1
    })

    local sidebar = Components.Create("Frame", body, {
        Size = UDim2.new(0, sidebarWidth, 1, 0),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0
    })
    Components.Padding(sidebar, 10, 12, 10, 10)
    Components.List(sidebar, 6)

    createLabel(sidebar, "WORKSPACE", 9, theme.Muted, theme.FontBold, {
        Size = UDim2.new(1, 0, 0, 18)
    })

    local sidebarTabs = Components.Create("Frame", sidebar, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1
    })
    Components.List(sidebarTabs, 5)

    local pages = Components.Create("Frame", body, {
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        Size = UDim2.new(1, -sidebarWidth, 1, 0),
        BackgroundTransparency = 1
    })

    local toastHolder = Components.Create("Frame", gui, {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.fromOffset(280, 220),
        BackgroundTransparency = 1
    })
    local toastLayout = Components.List(toastHolder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right)
    toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

    local window = setmetatable({
        _gui = gui,
        _main = main,
        _body = body,
        _titleLabel = titleLabel,
        _sidebar = sidebarTabs,
        _pages = pages,
        _toastHolder = toastHolder,
        _theme = theme,
        _compact = compact,
        _sidebarWidth = sidebarWidth,
        _tabs = {},
        _activeTab = nil,
        _controls = {},
        _connections = {},
        _cleanups = {},
        _destroyed = false
    }, Window)

    window:_Connect(close.Activated, function()
        window:Destroy()
    end)

    window:_Connect(minimize.Activated, function()
        body.Visible = not body.Visible
        main.Size = body.Visible and (settings.Size or (compact and UDim2.new(0.94, 0, 0.84, 0) or UDim2.fromOffset(690, 478))) or UDim2.new(main.Size.X.Scale, main.Size.X.Offset, 0, 46)
    end)

    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    window:_Connect(topbar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = main.Position
            dragInput = input
        end
    end)

    window:_Connect(UserInputService.InputChanged, function(input)
        if not dragging then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    window:_Connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or (dragInput and input == dragInput) then
            dragging = false
            dragInput = nil
        end
    end)

    return window
end

function S1X.CreateWindow(options)
    return createWindow(options)
end

function S1X.GetCapabilities()
    return {
        HiddenGui = type(gethui) == "function",
        HttpGet = type(game.HttpGet) == "function",
        Loadstring = type(loadstring) == "function",
        Touch = UserInputService.TouchEnabled,
        Keyboard = UserInputService.KeyboardEnabled
    }
end

return S1X
