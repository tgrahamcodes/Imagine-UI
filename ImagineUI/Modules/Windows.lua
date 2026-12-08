local addonName, ns = ...

ns.WindowSkins = {}

local styledWindows = setmetatable({}, { __mode = "k" })

function ns.RegisterWindowSkin(name, callback)
    ns.WindowSkins[name] = callback
end

function ns.SkinWindow(frame)
	
	-- Remove decorative character model backgrounds.
	local corners = {
		"TopLeft",
		"TopRight",
		"BotLeft",
		"BotRight",
	}

	for _, corner in ipairs(corners) do
    	local texture = _G[
			"CharacterModelFrameBackground" .. corner
		]

		if texture then
			texture:SetAlpha(0)
		end
	end

	-- Remove model background overlay.
	if CharacterModelScene and CharacterModelScene.BackgroundOverlay then
		CharacterModelScene.BackgroundOverlay:SetAlpha(0)
	end

    if not frame or styledWindows[frame] then
        return
    end

    -- Remove Blizzard borders.
    if frame.NineSlice then
        frame.NineSlice:SetAlpha(0)
    end

    -- Replace the original background.
    if frame.Bg then
        frame.Bg:SetColorTexture(ns.GetColor("background"))
    end

    -- Create a solid background and thin border.
    local backdrop = CreateFrame(
        "Frame", nil, frame, "BackdropTemplate"
    )

    backdrop:SetAllPoints(frame)
    backdrop:SetFrameLevel(
        math.max(0, frame:GetFrameLevel() - 1)
    )

    backdrop:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })

    backdrop:SetBackdropColor(ns.GetColor("background"))
    backdrop:SetBackdropBorderColor(ns.GetColor("border"))

    styledWindows[frame] = backdrop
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