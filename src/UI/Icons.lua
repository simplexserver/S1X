local Icons = {
    home = "⌂",
    eye = "◉",
    crosshair = "◎",
    activity = "⌁",
    sliders = "☷",
    settings = "⚙",
    user = "♙",
    users = "♧",
    monitor = "▣",
    target = "⊙",
    palette = "◐",
    code = "‹/›",
    terminal = ">_",
    search = "⌕",
    check = "✓",
    close = "×",
    minus = "−",
    plus = "+",
    chevron = "›",
    info = "ⓘ",
    alert = "!",
    bolt = "ϟ",
    menu = "☰",
    github = "⌘",
    chart = "▥",
    clock = "◷",
    wifi = "⌁",
    circle = "○"
}

function Icons.Register(name, value)
    assert(type(name) == "string" and name ~= "", "Icon name must be a non-empty string")
    assert(type(value) == "string" and value ~= "", "Icon value must be a non-empty string")
    Icons[string.lower(name)] = value
end

function Icons.Resolve(name)
    if type(name) ~= "string" then
        return "•"
    end

    if string.sub(name, 1, 13) == "rbxassetid://" then
        return name
    end

    return Icons[string.lower(name)] or name
end

return Icons
