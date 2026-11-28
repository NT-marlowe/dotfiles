local function keyCode(key, modifiers)
    modifiers = modifiers or {}
    return function()
       hs.eventtap.event.newKeyEvent(modifiers, string.lower(key), true):post()
       hs.timer.usleep(1000)
       hs.eventtap.event.newKeyEvent(modifiers, string.lower(key), false):post()
    end
 end

local function remapKey(modifiers, key, keyCode)
   hs.hotkey.bind(modifiers, key, keyCode, nil, keyCode)
end

local log = hs.logger.new("keymaps", "debug")

remapKey({'ctrl'}, 'h', keyCode('left'))
remapKey({'ctrl'}, 'j', keyCode('down'))
remapKey({'ctrl'}, 'k', keyCode('up'))
-- Keep strong references to objects like hs.application.watcher in the returned
-- module table (cached in package.loaded) so Lua's GC does not collect and stop
-- them once this file finishes executing.
local M = {}

-- Ctrl+L is special: some terminals use it for "clear screen", so we only remap
-- it outside those apps to avoid breaking the native shortcut.
local ctrlLHotkey = hs.hotkey.new({'ctrl'}, 'l', keyCode('right'), nil, keyCode('right'))
M.ctrlLHotkey = ctrlLHotkey
ctrlLHotkey:enable()

-- We use an application watcher so we don't check the frontmost app on every
-- key press; instead we toggle Ctrl+L once when focus changes.
local ctrlLDisabledBundleIDs = {
   ["com.googlecode.iterm2"] = true,
   ["com.github.wez.wezterm"] = true,
}

local function isCtrlLDisabledForApp(app)
   local bundleID = app and app:bundleID() or ""
   return ctrlLDisabledBundleIDs[bundleID] == true
end

local function updateCtrlLForApp(appName, eventType, app)
   if eventType ~= hs.application.watcher.activated then
      return
   end

   if app then
      log.df("frontmost app: %s (%s)", app:name(), app:bundleID() or "unknown")
   else
      log.d("frontmost app: unknown (nil app)")
   end

   if isCtrlLDisabledForApp(app) then
      ctrlLHotkey:disable()
   else
      ctrlLHotkey:enable()
   end
end

local appWatcher = hs.application.watcher.new(updateCtrlLForApp)
M.appWatcher = appWatcher
appWatcher:start()

local frontmostApp = hs.application.frontmostApplication()
if frontmostApp then
   log.df("frontmost app (initial): %s (%s)", frontmostApp:name(), frontmostApp:bundleID() or "unknown")
else
   log.d("frontmost app (initial): unknown (nil app)")
end
if isCtrlLDisabledForApp(frontmostApp) then
   ctrlLHotkey:disable()
end

remapKey({'ctrl', 'cmd'}, 'h', keyCode('left', {'cmd'}))
remapKey({'ctrl', 'cmd'}, 'j', keyCode('down', {'cmd'}))
remapKey({'ctrl', 'cmd'}, 'k', keyCode('up', {'cmd'}))
remapKey({'ctrl', 'cmd'}, 'l', keyCode('right', {'cmd'}))

remapKey({'ctrl', 'alt'}, 'h', keyCode('left', {'alt'}))
remapKey({'ctrl', 'alt'}, 'j', keyCode('down', {'alt'}))
remapKey({'ctrl', 'alt'}, 'k', keyCode('up', {'alt'}))
remapKey({'ctrl', 'alt'}, 'l', keyCode('right', {'alt'}))

return M
