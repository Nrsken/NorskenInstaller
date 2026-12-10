---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

local SlashCmdList = SlashCmdList
local tinsert = table.insert

tinsert(NRSKNUI.Imports, {
    key = 'Platynator',
    addon = 'Platynator',
    label = 'Platynator',
    kind = 'profile',
    color = '6dc701',
    Open = function() SlashCmdList.Platynator('') end,
    -- Its profile switch is private, but an import overwrites the profile and switches to it
    Import = function(entry, done)
        _G.Platynator.API.ImportString(entry.text, entry.name)
        done(true)
    end,
    Has = function(entry)
        return _G.PLATYNATOR_CONFIG.Profiles[entry.name] ~= nil
    end,
    IsActive = function(entry)
        return _G.PLATYNATOR_CURRENT_PROFILE == entry.name
    end,
})
