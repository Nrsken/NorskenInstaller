---@meta

---@class NorskenInstaller : NorskenCore
---@field db NorskenInstaller.DBObject
---@field Defaults { global: NorskenInstaller.Global, char: NorskenInstaller.Char }
---@field GUIFrame KajiGUIWindow its window, from NorskenInstaller_Options/Window.lua
---@field Data table<string, NorskenInstaller.Entry[]> by import key, the generated Data files fill it
---@field Imports NorskenInstaller.Import[] in the order the window lists them
---@field BANNER_TYPE string the step banner's Kaji widget type, from NorskenInstaller_Options/Banner.lua
---@field HOME string the home page's sidebar key, which the window's home button opens
---@field reloadPending? boolean something imported this session only shows after a reload
---@field DevExporters? table<string, fun(entry: NorskenInstaller.Entry)> by import key, set by a dev addon, a step shows Export for each

---@class NorskenInstaller.DBObject : AceDBObject-3.0
---@field global NorskenInstaller.Global
---@field char NorskenInstaller.Char

---@class NorskenInstaller.Global
---@field Imported table<string, string> 'key:name' to the version last imported, which no addon can tell us
---@field Theme table
---@field GUIState? table the window's saved position and size

---@class NorskenInstaller.Char
---@field Skipped table<string, true> import keys this character chose to skip

---A step's banner, its widget config
---@class NorskenInstaller.BannerConfig : KajiGUIWidgetConfig
---@field texture? string|number nil for an addon not installed, which shows none
---@field color number[] the addon's own
---@field name string
---@field status string
---@field tooltip string
---@field onOpen fun() the addon's settings
---@field disabled boolean
---@field onSkip? fun() nil hides Skip
---@field skipTooltip? string

---One string the installer ships, written by Tools/build_installer.py
---@class NorskenInstaller.Entry
---@field name string the profile, layout or group name it imports as
---@field version string the first 8 hex of the string's SHA-1
---@field updated { [1]: number, [2]: number, [3]: number } day, month and year this version was built
---@field text string
---@field icon? number|string a NorskenAuras group's display icon

---A NorskenAuras group, which the build script always gives a uid
---@class NorskenInstaller.GroupEntry : NorskenInstaller.Entry
---@field uid string its root display's

---How one addon's strings go in
---@class NorskenInstaller.Import
---@field key string its Data file's name
---@field addon string the folder that has to be loaded
---@field label string
---@field kind 'profile'|'layout'|'settings'|'groups' what it imports, its card's title
---@field color string its theme color as RRGGBB, for the step's title
---@field icon? string its banner icon, else its TOC IconTexture
---@field Open fun() its settings, from a click on the banner icon
---@field needsReload? boolean an import only shows after a reload
---@field Import fun(entry: NorskenInstaller.Entry, done: fun(ok: boolean))
---@field Has? fun(entry: NorskenInstaller.Entry): boolean whether the addon still has it, else only the record says
---@field IsActive? fun(entry: NorskenInstaller.Entry): boolean whether this character uses it, set when each picks its own
---@field Apply? fun(entry: NorskenInstaller.Entry) the switch without importing, else an alt imports again
