local function hostname()
	local f = io.open("/etc/hostname", "r")
	if not f then
		return "unknown"
	end
	local h = f:read("*l") or "unknown"
	f:close()
	return h
end

local host = hostname()
local ok, cfg = pcall(require, "host-" .. host)
if not ok then
	hl.notification.create({ text = "No host config for " .. host .. ": " .. tostring(cfg), timeout = 5000 })
	-- On failure `cfg` is the error string, and indexing it yields nil rather than
	-- raising, so fall back explicitly instead of configuring a nil monitor.
	cfg = {}
end
local INTERNAL = cfg.INTERNAL or ""
local EXTERNAL = cfg.EXTERNAL or ""
local mirrored = false

-- EXTERNAL == "" is Hyprland's catch-all rule: it matches every monitor that has
-- no rule of its own, which is exactly what we want for "whatever gets plugged in".
local function applyMirror()
	if INTERNAL == "" then
		return
	end
	if mirrored then
		hl.monitor({ output = EXTERNAL, mode = "preferred", position = "auto", scale = 1, mirror = INTERNAL })
	else
		hl.monitor({ output = EXTERNAL, mode = "preferred", position = "auto-right", scale = 1, mirror = "" })
	end
end

local function toggleMirror()
	mirrored = not mirrored
	applyMirror()
end

if INTERNAL == "" then
	-- No host config: let Hyprland autodetect rather than forcing a mode.
	hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
else
	hl.monitor({ output = INTERNAL, mode = "1920x1080@60", position = "0x0", scale = 1 })
end
-- Boot extended, not mirrored; SUPER+F8 switches to mirroring.
applyMirror()
---arrows
---
------------------------
---- VARIABLES ---------
------------------------
local terminal = "kitty"
local fileManager = "nemo"
local menu = "rofi -show drun"
local browser = "firefox"
local ai = browser .. " --new-window https://chat.openai.com"
local reload_waybar = "pkill waybar; waybar &"
local mainMod = "SUPER"

hl.bind(mainMod .. " + F8", toggleMirror, { description = "Monitor: Toggle external mirroring" })
------------------------
---- CONFIG ------------
------------------------
hl.config({
	gestures = {
		workspace_swipe_distance = 700,
		workspace_swipe_cancel_ratio = 0.2,
		workspace_swipe_min_speed_to_force = 5,
		workspace_swipe_direction_lock = true,
		workspace_swipe_direction_lock_threshold = 10,
		workspace_swipe_create_new = true,
	},
	general = {
		-- Gaps and border
		gaps_in = 4,
		gaps_out = 5,
		-- Only renders during the workspace-switch animation, so inert while
		-- animations.enabled is false. Uncomment if you turn animations back on.
		-- gaps_workspaces = 50,

		border_size = 1,

		col = {
			active_border = "rgba(0DB7D455)",
			inactive_border = "rgba(31313600)",
		},
		resize_on_border = true,

		no_focus_fallback = true,
		allow_tearing = true, -- This just allows the `immediate` window rule to work
		snap = {
			enabled = true,
			window_gap = 4,
			monitor_gap = 5,
			respect_gaps = true,
		},
	},
	decoration = {
		-- 2 = circle, higher = squircle, 4 = very obvious squircle
		-- Fuck clearly visible squircles. 100% Apple brainrot.
		rounding_power = 2.5,
		rounding = 18,

		blur = {
			enabled = true,
			xray = true,
			special = false,
			-- Caches blur for static surfaces, so idle cost is ~0 and what remains
			-- is paid during drags, resizes and video.
			new_optimizations = true,
			-- 10/3 is deliberate, not untuned. Dual-kawase halves resolution each
			-- pass, so pass 1 dominates and the 3rd only touches ~1/16 of the
			-- pixels: dropping a pass saves far less than it looks like it should.
			-- size is nearly free (sample offset, not pixel count). Effective
			-- radius ~= size * 2^passes, so a lighter preset costs little and
			-- visibly flattens the frost. Tried 14/2 and preferred this.
			-- To A/B live (hyprctl keyword does NOT work with a lua config):
			--   hyprctl eval 'hl.config({ decoration = { blur = { passes = 2 } } })'
			-- hyprctl reload discards any such experiment.
			size = 10,
			passes = 3,
			brightness = 1,
			noise = 0.05,
			contrast = 0.89,
			vibrancy = 0.5,
			vibrancy_darkness = 0.5,
			popups = false,
			popups_ignorealpha = 0.6,
			input_methods = true,
			input_methods_ignorealpha = 0.8,
		},
		shadow = {
			enabled = false,
			range = 20,
			offset = { 0, 2 },
			render_power = 10,
			color = "rgba(00000020)",
		},
		-- Dim
		dim_inactive = true,
		dim_strength = 0.05,
		dim_special = 0.2,
	},
	animations = {
		enabled = false,
	},
	dwindle = {
		preserve_split = true,
		smart_split = false,
		smart_resizing = false,
		-- precise_mouse_move = true,
	},
	input = {
		kb_layout = "us,cz,eg",
		kb_variant = ",qwerty",
		kb_options = "grp:alt_shift_toggle",

		numlock_by_default = true,
		repeat_delay = 250,
		repeat_rate = 35,

		follow_mouse = 1,
		off_window_axis_events = 2,

		touchpad = {
			natural_scroll = true,
			disable_while_typing = true,
			clickfinger_behavior = true,
			scroll_factor = 0.7,
		},
	},

	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		vrr = 0,
		mouse_move_enables_dpms = true,
		key_press_enables_dpms = true,
		animate_manual_resizes = false,
		animate_mouse_windowdragging = false,
		enable_swallow = false,
		-- Only consulted when enable_swallow is true.
		-- swallow_regex = "(foot|kitty|alacritty|Alacritty)",
		on_focus_under_fullscreen = 2,
		allow_session_lock_restore = true,
		session_lock_xray = false,
		initial_workspace_tracking = false,
		focus_on_activate = true,
	},

	binds = {
		scroll_event_delay = 0,
		hide_special_on_workspace_change = true,
	},

	cursor = {
		zoom_factor = 1,
		zoom_rigid = false,
		zoom_disable_aa = true,
		hotspot_padding = 1,
		-- Hide the pointer when it is idle or while typing.
		inactive_timeout = 5,
		hide_on_key_press = true,
	},

	ecosystem = {
		-- Suppress the post-update news and donation popups.
		no_update_news = true,
		no_donation_nag = true,
		-- NOTE: deliberately leaving enforce_permissions off. Turning it on
		-- requires hl.permission() entries for grim, or the screenshot binds
		-- below stop working.
	},

	render = {
		-- Lets a fullscreen surface go straight to the display, skipping
		-- composition: helps fullscreen video and games on this iGPU.
		direct_scanout = true,
	},

	xwayland = {
		-- No-op while every monitor rule here uses scale = 1; it only bites once
		-- something runs fractionally scaled. Kept as insurance, costs nothing.
		force_zero_scaling = true,
	},
})

------------------------
---- ENVIRONMENT -------
------------------------
-- Only the sizes: cursor:sync_gsettings_theme is already true, so Hyprland
-- picks the theme up from gsettings on its own. These exist for XWayland
-- clients, which read the env vars instead. 24 matches
-- org.gnome.desktop.interface cursor-size.
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

------------------------
---- AUTOSTART ---------
------------------------
-- exec-once has no direct keyword anymore; hook the session-start event instead
hl.on("hyprland.start", function()
	hl.exec_cmd("waybar")
	hl.exec_cmd("hyprpaper")
	hl.exec_cmd("hypridle")
	-- Clipboard history daemon. cliphist only records what this watcher feeds it,
	-- so without this the SUPER+V picker below would always come up empty.
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd(terminal)
end)

------------------------
---- KEYBINDS ----------
------------------------
hl.bind("SUPER + Return", hl.dsp.exec_cmd(terminal), { description = "Launch: Terminal" })
hl.bind("SUPER + B", hl.dsp.exec_cmd(browser), { description = "Launch: Browser" })
hl.bind("SUPER + A", hl.dsp.exec_cmd(ai), { description = "Launch: AI chat" })
hl.bind("SUPER + E", hl.dsp.exec_cmd(fileManager), { description = "Launch: File manager" })
hl.bind("SUPER + R", hl.dsp.exec_cmd(reload_waybar), { description = "Waybar: Restart" })
hl.bind("SUPER + O", hl.dsp.exec_cmd("obsidian"), { description = "Launch: Obsidian" })

hl.bind("SUPER + space", hl.dsp.exec_cmd(menu), { description = "Launch: App menu" })
hl.bind("SUPER + CTRL + Q", hl.dsp.exec_cmd("wlogout"), { description = "Session: Logout menu" })
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }), { description = "Window: Toggle floating" })
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = 0 }), { description = "Window: Fullscreen" })

local function zoomfunction(value)
	local zoomvalue = hl.get_config("cursor:zoom_factor")
	if (zoomvalue + value) > 3.0 then
		hl.config({ cursor = { zoom_factor = 3.0 } })
	elseif (zoomvalue + value) < 1.0 then
		hl.config({ cursor = { zoom_factor = 1.0 } })
	else
		hl.config({ cursor = { zoom_factor = zoomvalue + value } })
	end
end

hl.bind("SUPER + Minus", function()
	zoomfunction(-0.3)
end, { repeating = true, description = "Screen: Zoom out" })
hl.bind("SUPER + Equal", function()
	zoomfunction(0.3)
end, { repeating = true, description = "Screen: Zoom in" })

-- Zoom with keypad. `code:N` is not parsed inside a combined bind string, so use
-- key names: code 82 is KP_Subtract, code 86 is KP_Add.
hl.bind("SUPER + KP_Subtract", function()
	zoomfunction(-0.3)
end, { repeating = true, description = "Screen: Zoom out (keypad)" })
hl.bind("SUPER + KP_Add", function()
	zoomfunction(0.3)
end, { repeating = true, description = "Screen: Zoom in (keypad)" })
-- Cursor zoom in/out (SUPER + scroll)
hl.bind("SUPER + mouse_down", function()
	zoomfunction(0.3)
end, { description = "Screen: Zoom in (scroll)" })
hl.bind("SUPER + mouse_up", function()
	zoomfunction(-0.3)
end, { description = "Screen: Zoom out (scroll)" })

hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock"), { description = "Session: Lock" })

-- Laptop multimedia and brightness keys. `locked = true` keeps them working while
-- hyprlock is up.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true, description = "Audio: Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true, description = "Audio: Volume down" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, description = "Audio: Mute" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, description = "Audio: Mic mute" })

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true, description = "Screen: Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true, description = "Screen: Brightness down" })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Media: Play/pause" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Media: Play/pause" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "Media: Next" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Media: Previous" })

------------------------
---- CLIPBOARD ---------
------------------------
hl.bind(
	"SUPER + V",
	hl.dsp.exec_cmd([[cliphist list | rofi -dmenu -p "Clipboard" | cliphist decode | wl-copy]]),
	{ description = "Clipboard: History" }
)
hl.bind(
	"SUPER + SHIFT + V",
	hl.dsp.exec_cmd(
		[[cliphist list | rofi -dmenu -p "Delete" | cliphist delete && notify-send "Clipboard" "Entry deleted" -a Hyprland]]
	),
	{ description = "Clipboard: Delete an entry" }
)

------------------------
---- SCREENSHOTS -------
------------------------
-- `slurp || exit 0` so cancelling the region selection with ESC is silent instead
-- of handing grim an empty geometry.
local shotDir = '"$HOME/Pictures/Screenshots"'
local shotFile = '"$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"'

hl.bind(
	"SUPER + P",
	hl.dsp.exec_cmd(
		[[g=$(slurp) || exit 0; grim -g "$g" - | wl-copy && notify-send "Screenshot" "Region copied to clipboard" -a Hyprland]]
	),
	{ description = "Screenshot: Region to clipboard" }
)
hl.bind(
	"SUPER + SHIFT + P",
	hl.dsp.exec_cmd(
		"mkdir -p "
			.. shotDir
			.. [[; g=$(slurp) || exit 0; f=]]
			.. shotFile
			.. [[; grim -g "$g" "$f" && wl-copy < "$f" && notify-send "Screenshot" "Saved $f" -a Hyprland]]
	),
	{ description = "Screenshot: Region to file" }
)
hl.bind(
	"Print",
	hl.dsp.exec_cmd(
		"mkdir -p "
			.. shotDir
			.. [[; f=]]
			.. shotFile
			.. [[; grim "$f" && wl-copy < "$f" && notify-send "Screenshot" "Saved $f" -a Hyprland]]
	),
	{ description = "Screenshot: Whole screen to file" }
)

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Window: Move" })
hl.bind("SUPER + mouse:274", hl.dsp.window.drag(), { mouse = true, description = "Window: Move (middle-drag)" })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Window: Resize" })

-- Focus with arrow keys
local arrows = { "Left", "Right", "Up", "Down" }
local dirs = { "l", "r", "u", "d" }
for i = 1, 4 do
	hl.bind(
		"SUPER + " .. arrows[i],
		hl.dsp.focus({ direction = dirs[i] }),
		{ description = "Window: Focus " .. arrows[i] }
	)
end

-- Focus left/right with brackets
local brackets = { "BracketLeft", "BracketRight" }
for i = 1, 2 do
	hl.bind(
		"SUPER + " .. brackets[i],
		hl.dsp.focus({ direction = dirs[i] }),
		{ description = "Window: Focus " .. (i == 1 and "Left" or "Right") .. " (bracket)" }
	)
end

-- Move windows with arrow keys
for i = 1, 4 do
	hl.bind(
		"SUPER + SHIFT + " .. arrows[i],
		hl.dsp.window.move({ direction = dirs[i] }),
		{ description = "Window: Move " .. arrows[i] }
	)
end

hl.bind("ALT + F4", function()
	hl.exec_cmd('notify-send "Wrong close keybind" "Super+Q to close. Use Alt+F4 for Windows VMs" -a Hyprland')
end, { non_consuming = true, description = "Window: Close reminder (use SUPER+Q)" })
hl.bind("SUPER + Q", hl.dsp.window.close(), { description = "Window: Close" })
hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd("hyprctl kill"), { description = "Window: Forcefully zap a window" })

-- Workspaces 1-10 (key 0 = workspace 10), plus numpad
local numpadkey = {
	"KP_End",
	"KP_Down",
	"KP_Next",
	"KP_Left",
	"KP_Begin",
	"KP_Right",
	"KP_Home",
	"KP_Up",
	"KP_Prior",
	"KP_Insert",
}
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	local npkey = numpadkey[i]
	local n = tostring(i)
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }), {
		description = "Workspace: Switch to " .. n,
	})
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), {
		description = "Window: Move to workspace " .. n,
	})
	hl.bind(mainMod .. " + " .. npkey, hl.dsp.focus({ workspace = i }), {
		description = "Workspace: Switch to " .. n .. " (keypad)",
	})
	hl.bind(mainMod .. " + SHIFT + " .. npkey, hl.dsp.window.move({ workspace = i }), {
		description = "Window: Move to workspace " .. n .. " (keypad)",
	})
end

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("scratch"), { description = "Scratchpad: Toggle" })
hl.bind(
	mainMod .. " + SHIFT + S",
	hl.dsp.window.move({ workspace = "special:scratch" }),
	{ description = "Window: Move to scratchpad" }
)
hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "e+1" }), { description = "Workspace: Next" })

--------------------------------------
---- WORKSPACE -> MONITOR MAPPING ----
--------------------------------------
-- Workspaces 1-5 land on the primary monitor, 6-10 on the secondary. A workspace
-- rule matches on a monitor *name*, so the catch-all "" is no use here: when the
-- host declares no EXTERNAL, everything goes to the primary.
local wsPrimary = INTERNAL
local wsSecondary = (EXTERNAL ~= "" and EXTERNAL) or INTERNAL
local twoMonitors = wsSecondary ~= wsPrimary

if wsPrimary ~= "" then
	for i = 1, 10 do
		hl.workspace_rule({
			workspace = tostring(i),
			monitor = (i <= 5) and wsPrimary or wsSecondary,
			-- Only one default per monitor.
			default = (i == 1) or (i == 6 and twoMonitors),
		})
	end
end

-------------------------
---- WINDOW RULES  ------
-------------------------
-- Verify class names with `hyprctl clients`

-- Both of the following ship in /usr/share/hypr/hyprland.lua and upstream
-- recommends them for everyone. Named so they can be toggled via :set_enabled().
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})
hl.window_rule({
	-- Fixes drag-and-drop in XWayland apps.
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

hl.window_rule({ match = { class = "^(pavucontrol)$" }, float = true })
hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true })
hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, float = true })
hl.window_rule({ match = { class = "(?i)^(qalculate-gtk)$" }, float = true })
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, float = true })
hl.window_rule({ match = { class = "ModernGL" }, workspace = "9" })
hl.window_rule({ match = { class = "mpv" }, workspace = "9" })
