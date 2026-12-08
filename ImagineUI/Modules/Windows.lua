local addonName, ns = ...

ns.WindowSkins = {}

local styledWindows = setmetatable({}, { __mode = "k" })

function ns.RegisterWindowSkin(name, callback)
    ns.WindowSkins[name] = callback
end

function ns.SkinWindow(frame)
    if not frame or styledWindows[frame] then
        return
    end

    local size = ns.DB.appearance.borderSize or 1

    -- Darken the existing window background.
    local bg = frame.Bg
        or _G[frame:GetName() .. "Bg"]

    if bg and bg.SetVertexColor then
        bg:SetVertexColor(ns.GetColor("panel"))
    end

    -- Minimal borders.
    local function CreateBorder()
        local texture = frame:CreateTexture(
            nil, "OVERLAY", nil, 7
        )

        texture:SetColorTexture(ns.GetColor("border"))

        return texture
    end

    local top = CreateBorder()
    top:SetPoint("TOPLEFT")
    top:SetPoint("TOPRIGHT")
    top:SetHeight(size)

    local bottom = CreateBorder()
    bottom:SetPoint("BOTTOMLEFT")
    bottom:SetPoint("BOTTOMRIGHT")
    bottom:SetHeight(size)

    local left = CreateBorder()
    left:SetPoint("TOPLEFT")
    left:SetPoint("BOTTOMLEFT")
    left:SetWidth(size)

    local right = CreateBorder()
    right:SetPoint("TOPRIGHT")
    right:SetPoint("BOTTOMRIGHT")
    right:SetWidth(size)

    styledWindows[frame] = true
end

local function ApplySkins()
    for name, callback in pairs(ns.WindowSkins) do
        if ns.DB.skins[name] then
            local success, err = pcall(callback)

            if not success then
                ns.Error(name .. ": " .. tostring(err))
            end
        end
    end
end

local Windows = {}

function Windows:Initialize()
    ApplySkins()

    -- Support windows loaded later.
    local events = CreateFrame("Frame")
    events:RegisterEvent("ADDON_LOADED")

    events:SetScript("OnEvent", function()
        ns.RunWhenSafe(ApplySkins)
    end)
end

ns.RegisterModule("windows", Windows)