
local addonName, ns = ...

ns.Defaults = {
    enabled = true,
    debug = false,

    appearance = {
        accent = "mint",
        secondaryAccent = "pink",
        backgroundOpacity = 1.0,
        borderSize = 1,
        fontSize = 11,
        headerFontSize = 12,
        textureStyle = "flat",
    },

    modules = {
        windows = true,
        unitFrames = false,
        actionBars = false,
        buffs = false,
        castBars = false,
        minimap = false,
        tooltips = true,
    },

    skins = {
        character = true,
        spellbook = true,
        talents = true,
        professions = true,
        questLog = true,
        merchant = true,
        auctionHouse = true,
        options = true,
        buttons = true,
        scrollbars = true,
    },

    integrations = {
        BetterBlizzFrames = true,
        BetterBlizzPlates = true,
        Bartender4 = true,
        Masque = true,
        NeatPlates = true,
        ForeverBuffFrames = true,
        MoveAny = true,
    },
}
