---@class NorskenInstaller
local NRSKNUI = _G.NorskenInstaller
local MEDIA = NRSKNUI.Media.GUITextures
local Imports = NRSKNUI.Imports
local theme = NRSKNUI.GUI.theme
local window = NRSKNUI.GUIFrame
local Data = NRSKNUI.Data
local HOME = NRSKNUI.HOME
local PAGE = NRSKNUI.PAGE
local GUI = NRSKNUI.GUI
local L = NRSKNUI.L

local FormatShortDate = FormatShortDate
local CreateFrame = CreateFrame
local format = string.format
local tinsert = table.insert
local ReloadUI = ReloadUI
local ipairs = ipairs
local unpack = unpack

local GetAddOnMetadata = C_AddOns.GetAddOnMetadata
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded

local FINISH = 'finish'
local BUTTON_WIDTH = 140
local NAV_WIDTH = 100
local PROGRESS_HEIGHT = 2
local BUTTON_HEIGHT = 28
local BANNER_HEIGHT = 48
local GROUP_ICON = 28
local EXPORT_ICON = 16

local BUTTON_Y = (BUTTON_HEIGHT - theme.rowHeight) / 2

-- Worst first, as a step reads as its worst entry
local RANK = { missing = 1, new = 2, outdated = 3, apply = 4, done = 5 }
-- What an Import or Update would change
local NEEDS = { new = true, outdated = true, apply = true }
local STATUS = {
    missing = L['Not loaded'],
    new = L['Not imported'],
    outdated = L['Update available'],
    apply = L['Not on this character'],
    done = L['Imported'],
    skipped = L['Skipped'],
}
local STATUS_COLOR = {
    missing = 'textMuted',
    new = 'error',
    outdated = 'warning',
    apply = 'warning',
    done = 'success',
    skipped = 'textMuted',
}
local ACTION = {
    missing = L['Import'],
    new = L['Import'],
    outdated = L['Update'],
    apply = L['Apply'],
    done = L['Import Again'],
}
local UPDATE_MARK = { texture = MEDIA .. 'arrow-down-to-line.png', color = 'warning' }
local MARKS = {
    missing = { texture = MEDIA .. 'box.png', color = 'textMuted' },
    outdated = UPDATE_MARK,
    apply = UPDATE_MARK,
    done = { texture = MEDIA .. 'check.png', color = 'success' },
    skipped = { texture = MEDIA .. 'cross-small.png', color = 'textMuted' },
}

-- An addon with nothing shipped gets no step
---@type NorskenInstaller.Import[]
local STEPS = {}
local STEP_INDEX = {}
local STEP_COLOR = {}
local STEP_ICON = {}
for _, import in ipairs(Imports) do
    if Data[import.key][1] then
        tinsert(STEPS, import)
        STEP_INDEX[import.key] = #STEPS
        STEP_COLOR[import.key] = { NRSKNUI:CreateColor(import.color):GetRGB() }
        -- Edit Mode names its own, an addon not installed has none
        STEP_ICON[import.key] = import.icon or GetAddOnMetadata(import.addon, 'IconTexture')
    end
end
local LAST = #STEPS + 1

-- One import at a time, as some ask the player first
local running = false

---@param import NorskenInstaller.Import
---@param entry NorskenInstaller.Entry
local function RecordKey(import, entry)
    return import.key .. ':' .. entry.name
end

-- Asks the addon each time, as a profile can be deleted or switched off after the import
---@param import NorskenInstaller.Import
---@param entry NorskenInstaller.Entry
local function StateOf(import, entry)
    local imported = NRSKNUI.db.global.Imported[RecordKey(import, entry)]
    if not IsAddOnLoaded(import.addon) then
        return 'missing'
    elseif not imported or import.Has and not import.Has(entry) then
        return 'new'
    elseif imported ~= entry.version then
        return 'outdated'
    elseif import.IsActive and not import.IsActive(entry) then
        return 'apply'
    end
    return 'done'
end

---@param import NorskenInstaller.Import
local function StepState(import)
    if NRSKNUI.db.char.Skipped[import.key] then
        return 'skipped'
    end

    local worst = 'done'
    for _, entry in ipairs(Data[import.key]) do
        local state = StateOf(import, entry)
        if RANK[state] < RANK[worst] then
            worst = state
        end
    end
    return worst
end

local function CountWaiting()
    local waiting = 0
    for _, import in ipairs(STEPS) do
        if NEEDS[StepState(import)] then
            waiting = waiting + 1
        end
    end
    return waiting
end

local function StatusText(state)
    return NRSKNUI:ColorText(STATUS[state], theme[STATUS_COLOR[state]])
end

local function ShowStep(key)
    window:ShowPage(PAGE, { itemKey = key })
end

-- Only a dev addon fills DevExporters, so players never see it
---@param row KajiGUIFluentRow
---@param import NorskenInstaller.Import
---@param entry NorskenInstaller.Entry
---@param yOffset number
local function AddExportButton(row, import, entry, yOffset)
    local export = NRSKNUI.DevExporters and NRSKNUI.DevExporters[import.key]
    if not export then return end

    row:Button('', {
        fixedWidth = BUTTON_HEIGHT,
        height = BUTTON_HEIGHT,
        yOffset = yOffset,
        image = MEDIA .. 'external-link.png',
        imageSize = EXPORT_ICON,
        tooltip = L['Export'],
        callback = function() export(entry) end,
    })
end

-- Import --

---@param import NorskenInstaller.Import
---@param entry NorskenInstaller.Entry
---@param done fun(ok: boolean)
local function Run(import, entry, done)
    local function Finish(ok)
        if ok then
            NRSKNUI.db.global.Imported[RecordKey(import, entry)] = entry.version
            NRSKNUI.db.char.Skipped[import.key] = nil
            NRSKNUI.reloadPending = NRSKNUI.reloadPending or import.needsReload
        end
        done(ok)
    end

    -- An alt only switches to what the account already has
    if import.Apply and StateOf(import, entry) == 'apply' then
        import.Apply(entry)
        Finish(true)
        return
    end

    -- One addon's broken import mustn't stop the rest of Import All
    if not NRSKNUI:SafeCall(import.Import, entry, Finish) then
        done(false)
    end
end

---@param queue { import: NorskenInstaller.Import, entry: NorskenInstaller.Entry }[]
---@param index integer
---@param after? string the step to show once all ran, else the open one again
local function RunQueue(queue, index, after)
    local item = queue[index]
    if not item then
        running = false
        window:ShowPage(PAGE, after and { itemKey = after } or nil)
        return
    end

    -- Profile switches rebuild frames that can't change in combat
    NRSKNUI:RunWhenSafe(function()
        Run(item.import, item.entry, function()
            RunQueue(queue, index + 1, after)
        end)
    end)
end

---@param queue { import: NorskenInstaller.Import, entry: NorskenInstaller.Entry }[]
---@param after? string
local function Start(queue, after)
    if running then return end
    running = true
    RunQueue(queue, 1, after)
end

-- Every entry of a step an Import or Update would change
---@param queue { import: NorskenInstaller.Import, entry: NorskenInstaller.Entry }[]
---@param import NorskenInstaller.Import
local function QueueStep(queue, import)
    for _, entry in ipairs(Data[import.key]) do
        if NEEDS[StateOf(import, entry)] then
            tinsert(queue, { import = import, entry = entry })
        end
    end
end

local function ImportAll()
    local queue = {}
    for _, import in ipairs(STEPS) do
        if not NRSKNUI.db.char.Skipped[import.key] then
            QueueStep(queue, import)
        end
    end
    Start(queue, FINISH)
end

-- Step bar --

-- Where you are with Back and Next, in the same spot on every page
local bar = CreateFrame('Frame', nil, window.content.frame)
local barLine = bar:CreateTexture(nil, 'BORDER')
barLine:NCSetHeight(theme.borderSize)
barLine:NCSetPoint('TOPLEFT', bar, 'TOPLEFT', 0, 0)
barLine:NCSetPoint('TOPRIGHT', bar, 'TOPRIGHT', 0, 0)

local counter = bar:CreateFontString(nil, 'OVERLAY')
counter:NCSetPoint('LEFT', bar, 'LEFT', theme.paddingLarge, 0)
GUI:ApplyFont(counter, 'normal')

local forward = GUI:CreateButton(bar, nil, { width = NAV_WIDTH, height = BUTTON_HEIGHT })
forward:NCSetPoint('RIGHT', bar, 'RIGHT', -theme.paddingLarge, 0)
local back = GUI:CreateButton(bar, L['Back'], { width = NAV_WIDTH, height = BUTTON_HEIGHT })
back:NCSetPoint('RIGHT', forward, 'LEFT', -theme.paddingMedium, 0)

local header = window.header
local progress = CreateFrame('StatusBar', nil, header)
-- Above the header's border, which the scrollbar's top edge shares
progress:NCSetPoint('BOTTOMLEFT', header, 'BOTTOMLEFT', 0, theme.borderSize)
progress:NCSetPoint('BOTTOMRIGHT', header, 'BOTTOMRIGHT', 0, theme.borderSize)
progress:NCSetHeight(PROGRESS_HEIGHT)
progress:SetStatusBarTexture(NRSKNUI.WhiteTexture)
progress:SetMinMaxValues(0, LAST)

local function RestyleBar()
    local border, muted, accent = theme.border, theme.textMuted, theme.accent
    barLine:SetColorTexture(border[1], border[2], border[3], border[4])
    counter:SetTextColor(muted[1], muted[2], muted[3], 1)
    progress:SetStatusBarColor(accent[1], accent[2], accent[3], 1)
end
RestyleBar()
GUI.RegisterCallback(bar, 'ThemeChanged', RestyleBar)

window.content:SetFooter(bar, theme.rowHeight)

---@param index integer
---@param backKey? string
---@param forwardText string
---@param onForward fun()
local function SetStepBar(index, backKey, forwardText, onForward)
    counter:SetText(format('%d / %d', index, LAST))
    progress:SetValue(index)
    back:SetShown(backKey ~= nil)
    back:SetCallback(function() ShowStep(backKey) end)
    forward:SetLabel(forwardText)
    forward:SetCallback(onForward)
end

-- Pages --

local function SidebarItems()
    local items = {
        { key = HOME, text = L['Home'], hidden = true },
        { type = 'label', key = 'steps', text = L['Steps'] },
    }
    for index, import in ipairs(STEPS) do
        tinsert(items, {
            key = import.key,
            text = format('%02d  %s', index, import.label),
            mark = MARKS[StepState(import)],
        })
    end
    tinsert(items, { key = FINISH, text = format('%02d  %s', LAST, L['Finish']) })
    return items
end

---@param waiting integer
local function StepsLeft(waiting)
    return NRSKNUI:ColorText(format(L['%d of %d steps left'], waiting, #STEPS), theme.warning)
end

-- Home and Finish open on a card titled for the page, its status the first line
---@param page KajiGUIPage
---@param title string
---@param status string
---@return KajiGUIFluentCard
local function StatusCard(page, title, status)
    local card = page:Card(title, 'all')
    card:Row(theme.rowHeight):Text(nil, { width = 1, text = status, bgMode = 'hide' })
    return card
end

local function StartSteps()
    ShowStep(STEPS[1] and STEPS[1].key or FINISH)
end

---@param page KajiGUIPage
local function BuildHome(page)
    local waiting = CountWaiting()
    page:SetCondition('waiting', function() return waiting > 0 end)

    local status = NRSKNUI:ColorText(L["Everything's imported"], theme.success)
    if waiting > 0 then
        status = StepsLeft(waiting)
    end
    local card = StatusCard(page, L['Norsken UI Installer'], status)

    card:Separator()

    -- Two ways in, side by side
    local about = card:Row(theme.rowHeight)
    about:Text(GUI:AccentText(L['All at once']), {
        width = 0.5,
        text = waiting > 0 and L["Imports everything you don't have yet, one addon after the other."]
            or L['Nothing left to import.'],
        bgMode = 'hide',
        autoHeight = true,
    })
    about:Text(GUI:AccentText(L['Step by step']), {
        width = 0.5,
        text = L['Go through the addons one by one and choose what you want.'],
        bgMode = 'hide',
        autoHeight = true,
    })
    local buttons = card:Row(BUTTON_HEIGHT)
    buttons:Button(L['Import All'], {
        width = 0.5,
        height = BUTTON_HEIGHT,
        conditions = { 'waiting' },
        callback = ImportAll,
    })
    buttons:Button(L['Start'], {
        width = 0.5,
        height = BUTTON_HEIGHT,
        callback = StartSteps,
    })

    page:Card(L['Good to know'], 'all'):Row(theme.rowHeight):Text(nil, {
        width = 1,
        text = {
            L['Your own profiles stay, mine are added beside them and switched to.'],
            L['Running a step again only updates what it added.'],
            L['On an alt, a step just switches that character over.'],
        },
        bgMode = 'hide',
        autoHeight = true,
    })

    SetStepBar(0, nil, L['Start'], StartSteps)
end

---@param page KajiGUIPage
---@param import NorskenInstaller.Import
local function BuildStep(page, import)
    local index = STEP_INDEX[import.key]
    local forwardKey = STEPS[index + 1] and STEPS[index + 1].key or FINISH
    page:SetCondition(import.key, function() return IsAddOnLoaded(import.addon) end)

    local entries = Data[import.key]
    local stepState = StepState(import)
    local status = StatusText(stepState)
    if import.kind == 'groups' then
        local imported = 0
        for _, entry in ipairs(entries) do
            if StateOf(import, entry) == 'done' then
                imported = imported + 1
            end
        end
        status = NRSKNUI:ColorText(format(L['%d of %d groups imported'], imported, #entries), theme[STATUS_COLOR[stepState]])
    end
    local skip
    if NEEDS[stepState] then
        skip = function()
            NRSKNUI.db.char.Skipped[import.key] = true
            ShowStep(forwardKey)
        end
    end
    local card = page:Card('', 'all')
    card:Row(BANNER_HEIGHT, 0):Widget(NRSKNUI.BANNER_TYPE, nil, {
        width = 'fill',
        texture = STEP_ICON[import.key],
        color = STEP_COLOR[import.key],
        name = import.label,
        status = status,
        tooltip = format(L['Open %s'], import.label),
        onOpen = import.Open,
        disabled = not IsAddOnLoaded(import.addon),
        onSkip = skip,
        skipTooltip = L['Leave this step out, its Import still works later.'],
    })

    card:Separator()

    if import.kind == 'groups' then
        for _, entry in ipairs(entries) do
            local state = StateOf(import, entry)
            local row = card:Row(theme.rowHeight)
            row:Icon({
                width = 'fill',
                size = GROUP_ICON,
                rowHeight = theme.rowHeight,
                texture = entry.icon,
                yOffset = BUTTON_Y,
                showBorder = true,
                text = {
                    text = entry.name,
                    color = theme.accent,
                    description = format(L['%s · Updated %s'], StatusText(state), FormatShortDate(unpack(entry.updated))),
                },
            })
            AddExportButton(row, import, entry, BUTTON_Y)
            row:Button(ACTION[state], {
                width = 0.4,
                height = BUTTON_HEIGHT,
                yOffset = BUTTON_Y,
                conditions = { import.key },
                callback = function()
                    Start({ {
                        import = import,
                        entry = entry
                    } })
                end,
            })
        end
    else
        local entry = entries[1]
        local state = StateOf(import, entry)

        local row = card:Row(theme.rowHeight)
        row:Text(nil, {
            width = 'fill',
            autoHeight = true,
            text = NRSKNUI:ColorText(L['Latest Update: '], theme.textMuted) .. FormatShortDate(unpack(entry.updated)),
            bgMode = 'hide',
        })

        AddExportButton(row, import, entry, -3)
        row:Button(ACTION[state], {
            width = 0.4,
            height = BUTTON_HEIGHT,
            yOffset = -3,
            conditions = { import.key },
            callback = function()
                Start({ {
                    import = import,
                    entry = entry
                } })
            end,
        })

        local configName = import.kind ~= 'settings' and entry.name or L['Global']
        local rowTwo = card:Row(theme.rowHeight)
        rowTwo:Text(nil, {
            width = 1,
            autoHeight = true,
            text = NRSKNUI:ColorText(L['Imports as: '], theme.textMuted) .. configName,
            bgMode = 'hide',
        })
    end

    local backKey = index > 1 and STEPS[index - 1].key or HOME
    SetStepBar(index, backKey, L['Next'], function() ShowStep(forwardKey) end)
end

---@param page KajiGUIPage
local function BuildFinish(page)
    local waiting = CountWaiting()
    local name = L['All set']
    local status = NRSKNUI:ColorText(L["Everything's in place"], theme.success)
    if waiting > 0 then
        name = L['Almost there']
        status = StepsLeft(waiting)
    elseif NRSKNUI.reloadPending then
        status = NRSKNUI:ColorText(L["Reload and you're good to go"], theme.warning)
    end
    local card = StatusCard(page, name, status)

    card:Separator()

    -- Every step, what's left with the button that does it
    for _, import in ipairs(STEPS) do
        local state = StepState(import)
        local row = card:Row(theme.rowHeight)
        row:Icon({
            width = 'fill',
            size = GROUP_ICON,
            rowHeight = theme.rowHeight,
            texture = STEP_ICON[import.key],
            yOffset = BUTTON_Y,
            showBorder = true,
            text = {
                text = import.label,
                color = STEP_COLOR[import.key],
                description = StatusText(state),
            },
        })
        if NEEDS[state] or state == 'skipped' then
            row:Button(state == 'skipped' and L['Go to Step'] or ACTION[state], {
                fixedWidth = BUTTON_WIDTH,
                height = BUTTON_HEIGHT,
                yOffset = BUTTON_Y,
                callback = function()
                    if state == 'skipped' then
                        ShowStep(import.key)
                        return
                    end
                    local queue = {}
                    QueueStep(queue, import)
                    Start(queue, FINISH)
                end,
            })
        end
    end

    local backKey = STEPS[#STEPS] and STEPS[#STEPS].key or HOME
    if NRSKNUI.reloadPending then
        SetStepBar(LAST, backKey, L['Reload'], ReloadUI)
    else
        SetStepBar(LAST, backKey, L['Close'], function() window:Hide() end)
    end
end

GUI:RegisterPage(PAGE, {
    mode = 'clean',
    sidebar = { items = SidebarItems, default = HOME },
    build = function(page, _, itemKey)
        if itemKey == HOME then
            BuildHome(page)
        elseif itemKey == FINISH then
            BuildFinish(page)
        else
            BuildStep(page, STEPS[STEP_INDEX[itemKey]])
        end
    end,
})
