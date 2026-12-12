---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller

local SlashCmdList = SlashCmdList
local strcmputf8i = strcmputf8i
local tinsert = table.insert
local tremove = table.remove
local sort = table.sort
local ipairs = ipairs

local Base64Variant = Enum.Base64Variant

local function ByName(a, b)
    return strcmputf8i(a.name, b.name) < 0
end

-- HidingBar has no import API, so this does what its own Import button does
---@param entry NorskenInstaller.Entry
---@param done fun(ok: boolean)
local function Import(entry, done)
    local hidingBar = _G.HidingBarAddon
    local profile = NRSKNUI:DecodeTable(entry.text, Base64Variant.StandardUrlSafe)
    profile.name = entry.name
    profile.isDefault = nil

    -- An update replaces the profile the last import made, keeping its default mark
    -- as a character with no profile picked loads the default and errors without one
    for i, existing in ipairs(hidingBar.profiles) do
        if existing.name == entry.name then
            profile.isDefault = existing.isDefault
            tremove(hidingBar.profiles, i)
            break
        end
    end
    hidingBar:checkProfile(profile)
    tinsert(hidingBar.profiles, profile)
    sort(hidingBar.profiles, ByName)
    hidingBar:setProfile(entry.name)
    done(true)
end

tinsert(NRSKNUI.Imports, {
    key = 'HidingBar',
    addon = 'HidingBar',
    label = 'HidingBar',
    kind = 'profile',
    color = 'FF6C89D9',
    Open = function() SlashCmdList.HIDINGBAR() end,
    Import = Import,
    Has = function(entry)
        for _, profile in ipairs(_G.HidingBarAddon.profiles) do
            if profile.name == entry.name then
                return true
            end
        end
        return false
    end,
    IsActive = function(entry)
        return _G.HidingBarAddon.charDB.currentProfileName == entry.name
    end,
    Apply = function(entry)
        _G.HidingBarAddon:setProfile(entry.name)
    end,
})
