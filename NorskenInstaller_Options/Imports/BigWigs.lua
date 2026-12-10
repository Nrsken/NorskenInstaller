---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

local SlashCmdList = SlashCmdList
local tinsert = table.insert

tinsert(NRSKNUI.Imports, {
    key = 'BigWigs',
    addon = 'BigWigs',
    label = 'BigWigs',
    kind = 'profile',
    color = 'de4c1e',
    Open = function() SlashCmdList.BigWigs() end,
    -- BigWigs asks the player itself and says whether they took it
    Import = function(entry, done)
        _G.BigWigsAPI.RegisterProfile(NRSKNUI.name, entry.text, entry.name, done)
    end,
    Has = function(entry)
        return _G.BigWigsAPI.IsValidProfile(entry.name)
    end,
    IsActive = function(entry)
        return _G.BigWigsAPI.GetProfileName() == entry.name
    end,
})
