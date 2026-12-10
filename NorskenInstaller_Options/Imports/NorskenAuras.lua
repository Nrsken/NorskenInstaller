---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller
local GUI = NRSKNUI.GUI
local L = NRSKNUI.L

local tinsert = table.insert

-- Asks for a group the player has, so their own changes are never replaced unasked
---@param entry NorskenInstaller.Entry
---@param done fun(ok: boolean)
local function Import(entry, done)
    local api = _G.NorskenAurasAPI
    local state, err = api:CheckImport(entry.text)
    if not state then
        NRSKNUI:Print(err)
        done(false)
        return
    end
    if state == 'current' then
        done(true)
        return
    elseif state == 'new' then
        done(api:ImportDisplay(entry.text, 'copy') == true)
        return
    end

    GUI:Prompt({
        title = entry.name,
        text = L['You already have this group. Update it, or import a copy beside it?'],
        acceptText = L['Update'],
        onAccept = function() done(api:ImportDisplay(entry.text, 'update') == true) end,
        altText = L['Copy'],
        onAlt = function() done(api:ImportDisplay(entry.text, 'copy') == true) end,
        onCancel = function() done(false) end,
    })
end

tinsert(NRSKNUI.Imports, {
    key = 'NorskenAuras',
    addon = 'NorskenAuras',
    label = 'NorskenAuras',
    kind = 'groups',
    color = 'd9ff63',
    Open = function() _G.NorskenAuras:OpenOptions() end,
    Import = Import,
    ---@param entry NorskenInstaller.GroupEntry
    Has = function(entry)
        return _G.NorskenAurasAPI:HasDisplay(entry.uid)
    end,
})
