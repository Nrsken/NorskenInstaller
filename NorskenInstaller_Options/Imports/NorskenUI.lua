---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

local tinsert = table.insert

tinsert(NRSKNUI.Imports, {
    key = 'NorskenUI',
    addon = 'NorskenUI',
    label = 'NorskenUI',
    kind = 'profile',
    color = 'c70000',
    Open = function() _G.NorskenUI:OpenOptions() end,
    -- A profile switch can take settings a module only reads at login, as UI Scale
    needsReload = true,
    perCharacter = true,
    Import = function(entry, done)
        _G.NorskenUIAPI.ImportProfile(entry.text, entry.name)
        done(true)
    end,
    Apply = function(entry)
        _G.NorskenUIAPI:SetProfile(entry.name)
    end,
})
