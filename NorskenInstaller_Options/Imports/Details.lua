---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

local SlashCmdList = SlashCmdList
local tinsert = table.insert

tinsert(NRSKNUI.Imports, {
    key = 'Details',
    addon = 'Details',
    label = 'Details',
    kind = 'profile',
    color = 'e6cd68',
    Open = function() SlashCmdList.DETAILS('options') end,
    Import = function(entry, done)
        local details = _G.Details
        -- Overwrites a profile of that name, else a second import would make a numbered copy
        local ok = details:ImportProfile(entry.text, entry.name, false, false, true)
        if ok then
            -- One profile for every character, so an alt needs nothing
            details.always_use_profile = true
            details.always_use_profile_name = entry.name
        end
        done(ok)
    end,
    Has = function(entry)
        return _G.DetailsAPI:GetProfileKeys()[entry.name] == true
    end,
    IsActive = function(entry)
        return _G.DetailsAPI:GetCurrentProfileKey() == entry.name
    end,
})
