local addonName, ns = ...

print("ImagineUI: Character.lua loaded")

ns.RegisterWindowSkin("character", function()

	print("ImagineUI: Character skin executing")

    if not CharacterFrame then
        return
    end

    -- Remove Blizzard's decorative border.
    if CharacterFrame.NineSlice then
        CharacterFrame.NineSlice:SetAlpha(0)
    end

    -- Apply ImagineUI styling.
    ns.SkinWindow(CharacterFrame)

    -- Apply accent color to the title.
    if CharacterFrameTitleText then
        CharacterFrameTitleText:SetTextColor(
            ns.GetAccent()
        )
    end
end)