---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

-- Commands --

NRSKNUI:RegisterCommands({ '/ninstall' })

function _G.NorskenInstaller_OnCompartmentClick()
    NRSKNUI:ToggleOptions()
end
