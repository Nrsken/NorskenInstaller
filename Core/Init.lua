---@class NorskenInstaller
local NRSKNUI = select(2, ...)
local addonName = ...

local LibStub = LibStub
local _G = _G

local NorskenCore = _G.NorskenCore --[[@as NorskenCore]]
local ACCENT = { 0.33, 0.52, 1, 1 }

NorskenCore:NewAddon(NRSKNUI, addonName, function()
    return NRSKNUI.db and NRSKNUI.db.global.Theme
end, ACCENT)
_G.NorskenInstaller = NRSKNUI

NRSKNUI:SetLanguage(NRSKNUI:GetSharedSettings().Language)

function NRSKNUI:OnInitialize()
    self.db = LibStub('AceDB-3.0'):New('NorskenInstallerDB', self.Defaults, true) --[[@as NorskenInstaller.DBObject]]
    self.GUI:ApplyTheme()
end
