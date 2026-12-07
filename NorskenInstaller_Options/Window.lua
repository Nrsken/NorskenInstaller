---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller
local SharedPages = NRSKNUI.GUISharedPages
local GUI = NRSKNUI.GUI
local L = NRSKNUI.L

local window = GUI:CreateGUIWindow({
    name = 'NorskenInstallerFrame',
    size = { 650, 450 },
    resizable = false,
    defaultPage = NRSKNUI.PAGE,
    logo = {
        layers = {
            {
                texture = NRSKNUI.Media.Logo,
                glow = NRSKNUI.Media.LogoGlow,
                size = 40,
                anchor = { 'LEFT', 'LEFT', -8, 1 },
                color = 'accent',
                alpha = 1,
            },
        },
        title = 'Norsken',
        titleAccent = NRSKNUI.shortName,
        version = NRSKNUI:GetVersionText(),
    },
    state = {
        load = function()
            return NRSKNUI.db.global.GUIState
        end,
        save = function(data)
            data.currentPage = nil
            NRSKNUI.db.global.GUIState = data
        end,
    },
    onClose = function()
        if NRSKNUI.reloadPending then
            GUI:ReloadPrompt(L['Some of what you imported only shows after a reload. Reload now?'])
        end
    end,
    onCombatDefer = function()
        NRSKNUI:Print(L['Options will open after combat ends.'])
    end,
})

window:AddHeaderButton(SharedPages:HeaderButton('close', function() window:Hide() end))
window:AddHeaderButton(SharedPages:HeaderButton('home', function()
    window:ShowPage(NRSKNUI.PAGE, { itemKey = NRSKNUI.HOME })
end))

SharedPages:AddSupportFooter(window, NRSKNUI)

NRSKNUI.GUIFrame = window
