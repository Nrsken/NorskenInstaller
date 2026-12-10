---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

-- Commands --

NRSKNUI:RegisterCommands({ '/ninstall' })

NRSKNUI:RegisterBindings({
    NORSKENINSTALLER_TOGGLE = 'Toggle Options',
})

function _G.NorskenInstaller_OnCompartmentClick()
    NRSKNUI:ToggleOptions()
end
