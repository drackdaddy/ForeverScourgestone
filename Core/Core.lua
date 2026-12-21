-- Core
-- Addon namespace, chat output, the single event-dispatch frame and
-- SavedVariables defaults.
-- Events: ADDON_LOADED
-- SavedVariables: ForeverScourgestoneDB (enabled, verbose)

local addonName, ns = ...

local PREFIX = "|cff33ff99Scourgestone|r: "

local DEFAULTS = {
    enabled = true,
    verbose = true,
}

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg)
end

local frame = CreateFrame("Frame")
local handlers = {}

-- Register fn(...) to run when event fires. Features call this at load time.
function ns.On(event, fn)
    handlers[event] = fn
    frame:RegisterEvent(event)
end

frame:SetScript("OnEvent", function(_, event, ...)
    handlers[event](...)
end)

ns.On("ADDON_LOADED", function(name)
    if name ~= addonName then return end
    ForeverScourgestoneDB = ForeverScourgestoneDB or {}
    for key, value in pairs(DEFAULTS) do
        if ForeverScourgestoneDB[key] == nil then ForeverScourgestoneDB[key] = value end
    end
    ns.db = ForeverScourgestoneDB
    frame:UnregisterEvent("ADDON_LOADED")
end)
