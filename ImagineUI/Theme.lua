
local addonName, ns = ...

local function RGB(hex)
    hex = hex:gsub("#", "")

    return {
        r = tonumber(hex:sub(1, 2), 16) / 255,
        g = tonumber(hex:sub(3, 4), 16) / 255,
        b = tonumber(hex:sub(5, 6), 16) / 255,
    }
end

ns.Theme = {

    -- Backgrounds
    background = RGB("#080808"),
    panel      = RGB("#141414"),
    surface    = RGB("#1C1C1C"),
    hover      = RGB("#252525"),

    -- Borders
    border     = RGB("#303030"),
    divider    = RGB("#242424"),

    -- Pastel accents
    mint       = RGB("#98FFB3"),
    teal       = RGB("#80CBC4"),
    pink       = RGB("#F5BDE6"),
    mauve      = RGB("#C6A0F6"),
    blue       = RGB("#89DDFF"),
    peach      = RGB("#F5C2A7"),
    yellow     = RGB("#F9E2AF"),
    red        = RGB("#F38BA8"),

    -- Typography
    text       = RGB("#E6E6E6"),
    muted      = RGB("#929292"),
    disabled   = RGB("#555555"),
}

-- Semantic colors
ns.Theme.success = ns.Theme.mint
ns.Theme.warning = ns.Theme.peach
ns.Theme.error   = ns.Theme.red
ns.Theme.info    = ns.Theme.blue
ns.Theme.heading = ns.Theme.mauve
ns.Theme.active  = ns.Theme.teal

-- Available accent presets
ns.Accents = {
    "mint",
    "teal",
    "pink",
    "mauve",
    "blue",
    "peach",
    "yellow",
    "red",
}

-- Return individual RGB values
function ns.GetColor(name)
    local color = ns.Theme[name] or ns.Theme.text

    return color.r, color.g, color.b
end

-- Return configured primary accent
function ns.GetAccent()
    local db = ImagineUIDB or ns.Defaults

    return ns.GetColor(db.appearance.accent)
end

-- Return configured secondary accent
function ns.GetSecondaryAccent()
    local db = ImagineUIDB or ns.Defaults

    return ns.GetColor(db.appearance.secondaryAccent)
end

-- Apply color to text using WoW formatting
function ns.ColorText(text, colorName)
    local r, g, b = ns.GetColor(colorName)

    return string.format(
        "|cff%02x%02x%02x%s|r",
        math.floor(r * 255 + 0.5),
        math.floor(g * 255 + 0.5),
        math.floor(b * 255 + 0.5),
        tostring(text)
    )
end
