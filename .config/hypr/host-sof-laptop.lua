------------------------
---- MONITORS ----------
------------------------
-- Monitor names are returned at the bottom of this file; hyprland.lua does the
-- actual hl.monitor() calls and owns the SUPER+F8 mirror toggle.
-- Check output names with: hyprctl monitors
------------------------
---- GESTURES ----------
------------------------
hl.gesture({
	fingers = 3,
	direction = "swipe",
	action = "move",
})
hl.gesture({
	fingers = 3,
	direction = "pinch",
	action = "fullscreen",
})
-- SUPER + two-finger pinch zooms the cursor. libinput only reports swipe gestures
-- with 3+ fingers (two-finger movement is scroll), so pinch is the one two-finger
-- gesture available here. Requiring SUPER leaves a plain two-finger pinch alone so
-- apps keep their own pinch-to-zoom.
hl.gesture({
	fingers = 2,
	direction = "pinch",
	mods = "SUPER",
	action = "cursor_zoom",
})
hl.gesture({
	fingers = 4,
	direction = "horizontal",
	action = "workspace",
})
-- NOTE: these need quickshell running (it is not started in AUTOSTART below)
hl.gesture({
	fingers = 4,
	direction = "up",
	action = function()
		hl.dispatch(hl.dsp.global("quickshell:overviewWorkspacesToggle"))
	end,
})
hl.gesture({
	fingers = 4,
	direction = "down",
	action = function()
		hl.dispatch(hl.dsp.global("quickshell:overviewWorkspacesToggle"))
	end,
})

return {
	INTERNAL = "eDP-1",
	EXTERNAL = "", -- empty = any monitor without its own rule
}
