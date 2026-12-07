---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

local SlashCmdList = SlashCmdList
local tinsert = table.insert

tinsert(NRSKNUI.Imports, {
    key = 'MinimapStats',
    addon = 'MinimapStats',
    label = 'MinimapStats',
    kind = 'settings',
    color = '8080ff',
    Open = function() SlashCmdList.MINIMAPSTATS('') end,
    Import = function(entry, done)
        _G.MSG:ImportSavedVariables(entry.text)
        done(true)
    end,
})
