---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller
local L = NRSKNUI.L

local EditModePresetLayoutManager = EditModePresetLayoutManager
local EditModeManagerFrame = EditModeManagerFrame
local ShowUIPanel = ShowUIPanel
local tinsert = table.insert
local tremove = table.remove
local ipairs = ipairs

local ConvertStringToLayoutInfo = C_EditMode.ConvertStringToLayoutInfo
local SetActiveLayout = C_EditMode.SetActiveLayout
local SaveLayouts = C_EditMode.SaveLayouts
local GetLayouts = C_EditMode.GetLayouts

local EditModeLayoutType = Enum.EditModeLayoutType
local EditModeConsts = Constants.EditModeConsts

-- Presets come first, as SaveLayouts and the active index both count them
local function AllLayouts()
    local info = GetLayouts()
    local layouts = EditModePresetLayoutManager:GetCopyOfPresetLayouts()
    local presetCount = #layouts
    for _, layout in ipairs(info.layouts) do
        tinsert(layouts, layout)
    end
    info.layouts = layouts
    return info, presetCount
end

-- Straight through C_EditMode, as calling EditModeManagerFrame's own import taints it
---@param entry NorskenInstaller.Entry
---@param done fun(ok: boolean)
local function Import(entry, done)
    local info, presetCount = AllLayouts()
    local layouts = info.layouts
    local imported = ConvertStringToLayoutInfo(entry.text)
    imported.layoutName = entry.name
    imported.layoutType = EditModeLayoutType.Account

    -- An update replaces the layout the last import made
    local accountCount = 0
    for i = #layouts, presetCount + 1, -1 do
        if layouts[i].layoutName == entry.name then
            tremove(layouts, i)
        elseif layouts[i].layoutType == EditModeLayoutType.Account then
            accountCount = accountCount + 1
        end
    end
    if accountCount >= EditModeConsts.EditModeMaxLayoutsPerType then
        NRSKNUI:Print(L['Edit Mode has no free account layout. Delete one in Edit Mode and import again.'])
        done(false)
        return
    end

    -- Account layouts sit before the character ones
    local slot = #layouts + 1
    for i = presetCount + 1, #layouts do
        if layouts[i].layoutType == EditModeLayoutType.Character then
            slot = i
            break
        end
    end
    tinsert(layouts, slot, imported)
    info.activeLayout = slot

    SaveLayouts(info)
    SetActiveLayout(slot)
    done(true)
end

-- Its index as SetActiveLayout takes it, nil once the layout is gone
---@param entry NorskenInstaller.Entry
---@return integer?
local function FindLayout(entry)
    for i, layout in ipairs(AllLayouts().layouts) do
        if layout.layoutName == entry.name then
            return i
        end
    end
end

-- As the game menu's Edit Mode button opens it
local function OpenEditMode()
    if not EditModeManagerFrame:CanEnterEditMode() then return end
    ShowUIPanel(EditModeManagerFrame)
end

tinsert(NRSKNUI.Imports, {
    key = 'EditMode',
    addon = 'Blizzard_EditMode',
    label = 'Edit Mode',
    kind = 'layout',
    icon = 'Interface\\Icons\\INV_Misc_Map_01',
    color = 'ffd100',
    Open = OpenEditMode,
    needsReload = true,
    Import = Import,
    Has = function(entry)
        return FindLayout(entry) ~= nil
    end,
    IsActive = function(entry)
        return GetLayouts().activeLayout == FindLayout(entry)
    end,
    Apply = function(entry)
        SetActiveLayout(FindLayout(entry))
    end,
})
