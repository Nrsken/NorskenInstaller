---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

-- Keyed 'Addon:name' to the version that went in, so a newer Data entry reads as an update
NRSKNUI.Defaults = {
    global = {
        Imported = {},
        Theme = NRSKNUI.GUI:NewThemeStore(),
    },
    char = {
        Applied = {}, -- For addons that pick their profile per character
        Skipped = {},
    },
}
