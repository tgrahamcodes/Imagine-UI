
local addonName, ns = ...

-- ==========================================
-- ImagineUI Core
-- ==========================================

ns.Name = addonName
ns.Version = "0.1.0"
ns.Modules = {}
ns.Integrations = {}
ns.Initialized = false

-- ==========================================
-- Utilities
-- ==========================================

function ns.Print(message)
    print(
        ns.ColorText("Imagine", "mint") ..
        ns.ColorText("UI", "pink") ..
        ": " .. tostring(message)
    )
end

function ns.Debug(message)
    if ns.DB and ns.DB.debug then
        ns.Print(ns.ColorText("[DEBUG] ", "mauve") .. tostring(message))
    end
end

function ns.Error(message)
    ns.Print(ns.ColorText("[ERROR] ", "red") .. tostring(message))
end

-- ==========================================
-- Saved Variables
-- ==========================================

local function CopyDefaults(defaults, target)
    if type(target) ~= "table" then
        target = {}
    end

    for key, value in pairs(defaults) do
        if type(value) == "table" then
            target[key] = CopyDefaults(value, target[key])
        elseif type(target[key]) ~= type(value) then
            target[key] = value
        end
    end

    return target
end

function ns.InitializeDatabase()
    ImagineUIDB = CopyDefaults(ns.Defaults, ImagineUIDB)
    ns.DB = ImagineUIDB

    ns.Debug("Database initialized.")
end

function ns.ResetDatabase()
    ImagineUIDB = CopyDefaults(ns.Defaults, {})
    ns.DB = ImagineUIDB

    ns.Print("Settings reset. Reload the UI to apply changes.")
end

-- ==========================================
-- Addon Detection
-- ==========================================

function ns.IsAddonLoaded(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        return C_AddOns.IsAddOnLoaded(name)
    elseif IsAddOnLoaded then
        return IsAddOnLoaded(name)
    end

    return false
end

-- ==========================================
-- Module Registration
-- ==========================================

function ns.RegisterModule(name, module)
    if type(name) ~= "string" or type(module) ~= "table" then
        return
    end

    ns.Modules[name] = module
end

function ns.RegisterIntegration(name, integration)
    if type(name) ~= "string" or type(integration) ~= "table" then
        return
    end

    ns.Integrations[name] = integration
end

-- ==========================================
-- Module Initialization
-- ==========================================

local function InitializeComponent(name, component)
    if component.initialized then
        return
    end

    if type(component.Initialize) ~= "function" then
        return
    end

    local success, err = pcall(component.Initialize, component)

    if success then
        component.initialized = true
        ns.Debug("Initialized: " .. name)
    else
        ns.Error(name .. ": " .. tostring(err))
    end
end

function ns.InitializeModules()
    if not ns.DB.enabled then
        return
    end

    for name, module in pairs(ns.Modules) do
        if ns.DB.modules[name] then
            InitializeComponent(name, module)
        end
    end
end

function ns.InitializeIntegrations()
    if not ns.DB.enabled then
        return
    end

    for name, integration in pairs(ns.Integrations) do
        if ns.DB.integrations[name] and ns.IsAddonLoaded(name) then
            InitializeComponent(name, integration)
        end
    end
end

-- ==========================================
-- Combat Safety
-- ==========================================

local pendingActions = {}

function ns.RunWhenSafe(callback)
    if type(callback) ~= "function" then
        return
    end

    if InCombatLockdown() then
        table.insert(pendingActions, callback)
        ns.Debug("Action deferred until combat ends.")
        return
    end

    local success, err = pcall(callback)

    if not success then
        ns.Error(err)
    end
end

function ns.ProcessPendingActions()
    local actions = pendingActions
    pendingActions = {}

    for _, callback in ipairs(actions) do
        ns.RunWhenSafe(callback)
    end
end

-- ==========================================
-- Event Handling
-- ==========================================

local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")

eventFrame:SetScript("OnEvent", function(self, event, ...)

    if event == "ADDON_LOADED" then
        local loadedAddon = ...

        if loadedAddon == addonName then
            ns.InitializeDatabase()
        elseif ns.Initialized then
            ns.RunWhenSafe(ns.InitializeIntegrations)
        end

    elseif event == "PLAYER_LOGIN" then
        if not ns.DB then
            ns.InitializeDatabase()
        end

        ns.Initialized = true

        if ns.DB.enabled then
            ns.RunWhenSafe(ns.InitializeModules)
            ns.RunWhenSafe(ns.InitializeIntegrations)

            ns.Print(
                ns.ColorText("v" .. ns.Version, "teal") ..
                " loaded. Type /imagine for settings."
            )
        else
            ns.Print("ImagineUI is disabled.")
        end

    elseif event == "PLAYER_REGEN_ENABLED" then
        ns.ProcessPendingActions()
    end
end)
