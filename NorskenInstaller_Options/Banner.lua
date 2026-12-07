---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller
local MEDIA = NRSKNUI.Media.GUITextures
local theme = NRSKNUI.GUI.theme
local Kaji = NRSKNUI.Kaji
local GUI = NRSKNUI.GUI
local L = NRSKNUI.L

local CreateFrame = CreateFrame
local Mixin = Mixin

local BANNER_TYPE = 'InstallerBanner'
local ICON_SIZE = 40
local BADGE_SIZE = 14
local COG_SIZE = 10
local NAME_SIZE = 20
local TEXT_GAP = 7
local SKIP_WIDTH = 40
local SKIP_HEIGHT = 24

local BannerMixin = {}

-- A glow in the addon's color while the icon is hovered
---@param hovered boolean
function BannerMixin:PaintIcon(hovered)
    GUI:SetFrameGlow(self.glow, hovered and 1 or 0, self._color)
end

---@param parent Frame
---@param _ any unused, as a widget takes (parent, label, config)
---@param config NorskenInstaller.BannerConfig
function BannerMixin:OnAcquire(parent, _, config)
    self:SetParent(parent)
    self:ClearAllPoints()

    local color = config.color
    self._color = color
    self._onOpen = config.onOpen
    self.texture:SetTexture(config.texture)
    self.texture:SetDesaturated(config.disabled)
    self.icon:SetAlpha(config.disabled and theme.disabledAlpha or 1)
    self.icon:EnableMouse(not config.disabled)
    self.iconEdge:SetBackdropBorderColor(color[1], color[2], color[3], 1)
    GUI:SetTooltip(self.icon, nil, config.tooltip)
    self:PaintIcon(false)

    self.name:SetText(config.name)
    self.name:SetTextColor(color[1], color[2], color[3], 1)
    self.status:SetText(config.status)

    self.skip:SetShown(config.onSkip ~= nil)
    self.skip:SetCallback(config.onSkip)
    self.skip:SetTooltip(config.skipTooltip)
    self:Show()
end

function BannerMixin:OnRelease()
    self._onOpen = nil
    self.skip:SetCallback(nil)
    Kaji.ClearTooltip(self.icon)
end

Kaji:RegisterWidgetType(BANNER_TYPE, function()
    local frame = Mixin(CreateFrame('Frame'), BannerMixin)

    -- The addon's icon, a click opens its settings
    local icon = CreateFrame('Button', nil, frame)
    icon:NCSetSize(ICON_SIZE, ICON_SIZE)
    icon:NCSetPoint('LEFT', frame, 'LEFT', 0, 0)
    frame.icon = icon

    local texture = icon:CreateTexture(nil, 'ARTWORK')
    texture:NCSetPoint('TOPLEFT', icon, 'TOPLEFT', 1, -1)
    texture:NCSetPoint('BOTTOMRIGHT', icon, 'BOTTOMRIGHT', -1, 1)
    texture:NCDisablePixelSnap()
    texture:NCSetZoom()
    frame.texture = texture

    local iconEdge = CreateFrame('Frame', nil, icon, 'BackdropTemplate')
    iconEdge:NCSetInside(icon, 0, 0)
    GUI:SetBackdrop(iconEdge, { border = { 0, 0, 0 }, borderAlpha = 1 })
    frame.iconEdge = iconEdge

    frame.glow = GUI:CreateFrameGlow(icon, theme.glowReach)

    -- The cog in the corner says the icon opens something
    local badge = CreateFrame('Frame', nil, icon, 'BackdropTemplate')
    badge:SetFrameLevel(iconEdge:GetFrameLevel() + 1)
    badge:NCSetSize(BADGE_SIZE, BADGE_SIZE)
    badge:NCSetPoint('BOTTOMRIGHT', icon, 'BOTTOMRIGHT', 1, -1)
    GUI:SetBackdrop(badge, { bg = 'bgMedium', border = 'widgetBorder', edgeSize = 'borderSize' })

    local cog = badge:CreateTexture(nil, 'ARTWORK')
    cog:NCSetSize(COG_SIZE, COG_SIZE)
    cog:NCSetPoint('CENTER', badge, 'CENTER', 0, 0)
    cog:SetTexture(MEDIA .. 'cogwheel.png')
    cog:NCDisablePixelSnap()

    icon:SetScript('OnEnter', function(self)
        frame:PaintIcon(true)
        Kaji.ShowTooltip(self)
    end)
    icon:SetScript('OnLeave', function()
        frame:PaintIcon(false)
        Kaji.HideTooltip()
    end)
    icon:SetScript('OnClick', function()
        NRSKNUI:SafeCall(frame._onOpen)
    end)

    -- The name over the step's status, on the icon's middle
    local name = frame:CreateFontString(nil, 'OVERLAY')
    name:SetJustifyH('LEFT')
    GUI:ApplyFont(name, NAME_SIZE)
    name:NCSetPoint('BOTTOMLEFT', icon, 'RIGHT', TEXT_GAP, -4)
    frame.name = name

    local status = frame:CreateFontString(nil, 'OVERLAY')
    status:SetJustifyH('LEFT')
    GUI:ApplyFont(status, 'small')
    status:NCSetPoint('TOPLEFT', icon, 'RIGHT', TEXT_GAP, -4)
    frame.status = status

    local skip = GUI:CreateButton(frame, L['Skip'], { bare = true, width = SKIP_WIDTH, height = SKIP_HEIGHT })
    skip:NCSetPoint('TOPRIGHT', frame, 'TOPRIGHT', 0, 0)
    frame.skip = skip

    local function Restyle()
        Kaji.RefreshBackdrop(badge)
        local accent = theme.accent
        cog:SetVertexColor(accent[1], accent[2], accent[3], 1)
    end
    Restyle()
    GUI.RegisterCallback(frame, 'ThemeChanged', Restyle)

    return frame
end)

NRSKNUI.BANNER_TYPE = BANNER_TYPE
