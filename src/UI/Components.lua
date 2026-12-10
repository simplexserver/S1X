local TweenService = game:GetService("TweenService")

local Components = {}

function Components.Create(className, parent, properties)
    local object = Instance.new(className)

    for key, value in pairs(properties or {}) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

function Components.Corner(parent, radius)
    return Components.Create("UICorner", parent, {
        CornerRadius = UDim.new(0, radius or 8)
    })
end

function Components.Stroke(parent, color, transparency, thickness)
    return Components.Create("UIStroke", parent, {
        Color = color,
        Transparency = transparency or 0,
        Thickness = thickness or 1
    })
end

function Components.Padding(parent, left, top, right, bottom)
    return Components.Create("UIPadding", parent, {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingBottom = UDim.new(0, bottom or 0)
    })
end

function Components.List(parent, padding, direction, horizontalAlignment)
    return Components.Create("UIListLayout", parent, {
        Padding = UDim.new(0, padding or 0),
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = horizontalAlignment or Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder
    })
end

function Components.Text(parent, value, size, color, font, properties)
    local defaults = {
        BackgroundTransparency = 1,
        Text = tostring(value or ""),
        TextColor3 = color,
        Font = font or Enum.Font.Gotham,
        TextSize = size or 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd
    }

    for key, property in pairs(properties or {}) do
        defaults[key] = property
    end

    return Components.Create("TextLabel", parent, defaults)
end

function Components.Tween(object, properties, duration)
    local ok, tween = pcall(function()
        return TweenService:Create(object, TweenInfo.new(duration or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties)
    end)

    if ok and tween then
        tween:Play()
        return tween
    end

    for key, value in pairs(properties) do
        pcall(function()
            object[key] = value
        end)
    end
end

function Components.SafeCall(callback, ...)
    if type(callback) ~= "function" then
        return
    end

    local ok, result = pcall(callback, ...)
    if not ok then
        warn("[S1X] " .. tostring(result))
    end

    return result
end

return Components
