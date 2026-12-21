require("hs.ipc")

local function isUsLayoutKeyboard(productName)
  if not productName then return false end
  return productName:match("^Keychron") ~= nil
      or productName:match("^NuPhy") ~= nil
end

-- kanata sometimes fails to grab a keyboard, the internal one as often as an external, and it does
-- not exit when that happens, so launchd's KeepAlive never restarts it. The line it writes to its
-- error log is the only signal that it went half-deaf. Needs the NOPASSWD rule in
-- /etc/sudoers.d/kanata; without it sudo has no tty here and the kickstart is a no-op.
local kanataErrLog = "/private/tmp/kanata.err"

local function restartKanata()
  hs.execute("/usr/bin/sudo /bin/launchctl kickstart -k system/com.kanata")
end

local function setInputSourceForCurrentKeyboards()
  for _, device in ipairs(hs.usb.attachedDevices()) do
    if isUsLayoutKeyboard(device.productName) then
      hs.keycodes.setLayout("U.S. International – PC")
      return
    end
  end
  hs.keycodes.setLayout("French")
end

setInputSourceForCurrentKeyboards()

local usbWatcher = hs.usb.watcher.new(function(event)
  if isUsLayoutKeyboard(event.productName) then
    if event.eventType == "added" then
      hs.keycodes.setLayout("U.S. International – PC")
      restartKanata()
    elseif event.eventType == "removed" then
      hs.keycodes.setLayout("French")
    end
  end
end)

usbWatcher:start()

local function kanataErrLogSize()
  local attributes = hs.fs.attributes(kanataErrLog)
  return attributes and attributes.size or 0
end

local kanataErrLogOffset = kanataErrLogSize()
local kanataRestarts = 0
local kanataLastFailureAt = 0

local kanataWatcher = hs.pathwatcher.new(kanataErrLog, function()
  local size = kanataErrLogSize()
  if size < kanataErrLogOffset then kanataErrLogOffset = 0 end
  if size <= kanataErrLogOffset then return end

  local file = io.open(kanataErrLog, "r")
  if not file then return end
  file:seek("set", kanataErrLogOffset)
  local appended = file:read("*a") or ""
  file:close()
  kanataErrLogOffset = size

  if not appended:find("IOHIDDeviceOpen error", 1, true) then return end

  -- A restart cannot fix a permission grant macOS dropped, and the restart writes the same line
  -- again, so cap the burst rather than loop on one.
  local now = hs.timer.secondsSinceEpoch()
  if now - kanataLastFailureAt > 300 then kanataRestarts = 0 end
  kanataLastFailureAt = now

  kanataRestarts = kanataRestarts + 1
  if kanataRestarts > 3 then
    hs.notify.show("kanata", "", "Still cannot grab a keyboard after 3 restarts.")
    return
  end
  restartKanata()
end)

kanataWatcher:start()

-- Rectangle binds maximize to keyCode 41 (M on AZERTY) and takes one key per action, so the M of
-- the U.S. layout (keyCode 46) goes through Rectangle's URL scheme to trigger the same action.
hs.hotkey.bind({ "ctrl", "alt" }, 46, function()
  hs.task.new("/usr/bin/open", nil, { "-g", "rectangle://execute-action?name=maximize" }):start()
end)
