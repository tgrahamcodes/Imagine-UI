
local addonName, ns = ...

-- ==========================================
-- ImagineUI Configuration
-- ==========================================

local configFrame
local controls = {}

-- ==========================================
-- UI Helpers
-- ==========================================

local function CreatePanel(parent, width, height)
    local panel = CreateFrame(
        "Frame", nil, parent, "BackdropTemplate"
    )

    panel:SetSize(width, height)

    panel:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })

    panel:SetBackdropColor(ns.GetColor("background"))
    panel:SetBackdropBorderColor(ns.GetColor("border"))

    return panel
end

local function CreateLabel(parent, text, color, size)
    local label = parent:CreateFontString(
        nil, "OVERLAY", "GameFontNormal"
    )

    label:SetFont(STANDARD_TEXT_FONT, size or 11)
    label:SetText(text)
    label:SetTextColor(ns.GetColor(color or "text"))
    label:SetJustifyH("LEFT")

    return label
end

local function CreateButton(parent, text, width, height, color)
    local button = CreateFrame(
        "Button", nil, parent, "BackdropTemplate"
    )

    button:SetSize(width, height)

    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })

    button:SetBackdropColor(ns.GetColor("panel"))
    button:SetBackdropBorderColor(ns.GetColor("border"))

    local label = CreateLabel(button, text, color, 11)
    label:SetPoint("CENTER")

    button:SetScript("OnEnter", function(self)
        self:SetBackdropColor(ns.GetColor("hover"))
        self:SetBackdropBorderColor(ns.GetColor("pink"))
    end)

    button:SetScript("OnLeave", function(self)
        self:SetBackdropColor(ns.GetColor("panel"))
        self:SetBackdropBorderColor(ns.GetColor("border"))
    end)

    return button
end

-- ==========================================
-- Toggle Controls
-- ==========================================

local function CreateToggle(parent, text, getter, setter)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(420, 28)

    local label = CreateLabel(row, text, "text", 11)
    label:SetPoint("LEFT", 0, 0)

    local toggle = CreateButton(row, "", 50, 20, "text")
    toggle:SetPoint("RIGHT")

    local indicator = CreateLabel(toggle, "", "mint", 10)
    indicator:SetPoint("CENTER")

    local function Refresh()
        local enabled = getter()

        indicator:SetText(enabled and "ON" or "OFF")

        indicator:SetTextColor(
            ns.GetColor(enabled and "mint" or "muted")
        )
    end

    toggle:SetScript("OnClick", function()
        setter(not getter())
        Refresh()
    end)

    controls[#controls + 1] = Refresh

    Refresh()

    return row
end

local function RefreshControls()
    for _, refresh in ipairs(controls) do
        refresh()
    end
end

-- ==========================================
-- Configuration Window
-- ==========================================

local function CreateConfig()
    if configFrame then
        return configFrame
    end

    local frame = CreatePanel(UIParent, 480, 540)

    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)

    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

    -- Header

    local title = CreateLabel(
        frame,
        ns.ColorText("Imagine", "mint") ..
        ns.ColorText("UI", "pink"),
        "text",
        20
    )

    title:SetPoint("TOPLEFT", 20, -18)

    local version = CreateLabel(
        frame, "v" .. ns.Version, "muted", 10
    )

    version:SetPoint("LEFT", title, "RIGHT", 8, 0)

    local subtitle = CreateLabel(
        frame,
        "Deep blacks, pastel accents, and modern minimalism.",
        "muted",
        10
    )

    subtitle:SetPoint("TOPLEFT", 20, -48)

    -- Accent divider

    local divider = frame:CreateTexture(nil, "ARTWORK")

    divider:SetColorTexture(ns.GetColor("teal"))
    divider:SetHeight(1)
    divider:SetPoint("TOPLEFT", 20, -68)
    divider:SetPoint("TOPRIGHT", -20, -68)

    -- Close button

    local close = CreateButton(frame, "X", 24, 24, "pink")

    close:SetPoint("TOPRIGHT", -12, -12)

    close:SetScript("OnClick", function()
        frame:Hide()
    end)

    -- General settings

    local heading = CreateLabel(
        frame, "GENERAL", "mauve", 12
    )

    heading:SetPoint("TOPLEFT", 20, -85)

    local master = CreateToggle(
        frame,
        "Enable ImagineUI",
        function()
            return ns.DB.enabled
        end,
        function(value)
            ns.DB.enabled = value
        end
    )

    master:SetPoint("TOPLEFT", 30, -105)

    local debugToggle = CreateToggle(
        frame,
        "Debug mode",
        function()
            return ns.DB.debug
        end,
        function(value)
            ns.DB.debug = value
        end
    )

    debugToggle:SetPoint("TOPLEFT", 30, -133)

    -- Native UI modules

    local moduleHeading = CreateLabel(
        frame, "MODULES", "mauve", 12
    )

    moduleHeading:SetPoint("TOPLEFT", 20, -175)

    local modules = {
        {"windows", "Window skins"},
        {"unitFrames", "Unit frames"},
        {"actionBars", "Action bars"},
        {"buffs", "Buffs and debuffs"},
        {"castBars", "Cast bars"},
        {"minimap", "Minimap"},
        {"tooltips", "Tooltips"},
    }

    for index, entry in ipairs(modules) do
        local key = entry[1]

        local row = CreateToggle(
            frame,
            entry[2],
            function()
                return ns.DB.modules[key]
            end,
            function(value)
                ns.DB.modules[key] = value
            end
        )

        row:SetPoint(
            "TOPLEFT", 30, -195 - ((index - 1) * 28)
        )
    end

    -- Footer

    local notice = CreateLabel(
        frame,
        "Reload the UI to apply module changes.",
        "muted",
        10
    )

    notice:SetPoint("BOTTOMLEFT", 20, 65)

    local apply = CreateButton(
        frame, "Apply & Reload", 140, 28, "mint"
    )

    apply:SetPoint("BOTTOMRIGHT", -20, 20)

    apply:SetScript("OnClick", function()
        if InCombatLockdown() then
            ns.Print("Cannot reload during combat.")
            return
        end

        ReloadUI()
    end)

    local reset = CreateButton(
        frame, "Reset Defaults", 140, 28, "pink"
    )

    reset:SetPoint("BOTTOMLEFT", 20, 20)

    reset:SetScript("OnClick", function()
        ns.ResetDatabase()
        RefreshControls()
    end)

    frame:SetScript("OnShow", RefreshControls)

    frame:Hide()

    configFrame = frame

    return frame
end

-- ==========================================
-- Slash Commands
-- ==========================================

SLASH_IMAGINEUI1 = "/iui"
SLASH_IMAGINEUI2 = "/imagineui"
SLASH_IMAGINEUI3 = "/imui"

SlashCmdList["IMAGINEUI"] = function(message)
    if not ns.DB then
        ns.Print("ImagineUI is not initialized.")
        return
    end

    message = (message or ""):lower()

    if message == "help" then
		ns.Print("/iui - Open settings")
		ns.Print("/iui status - Show addon status")
		ns.Print("/iui reset - Reset settings")

    elseif message == "status" then
        ns.Print("Version: " .. ns.Version)
        ns.Print(
            "Enabled: " .. tostring(ns.DB.enabled)
        )

    elseif message == "reset" then
        ns.ResetDatabase()
        RefreshControls()

    else
        local frame = CreateConfig()

        if frame:IsShown() then
            frame:Hide()
        else
            frame:Show()
        end
    end
end
