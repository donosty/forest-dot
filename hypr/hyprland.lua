-- Hyprland 0.56.2
-- Migrated from hyprland.conf
--

-- =========================================================
-- MONITOR
-- =========================================================

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

-- =========================================================
-- STARTUP
-- =========================================================

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("waypaper --restore")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("qs -c donosty-power")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

-- =========================================================
-- INPUT
-- =========================================================

hl.config({
    input = {
        kb_layout = "latam",
    },
})

-- =========================================================
-- GENERAL
-- =========================================================

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
	col = {
            active_border = "rgb(7FBE5B)",
            inactive_border = "rgb(304638)",
        },

	layout = "dwindle",
    },
})


-- =========================================================
-- DWINDLE
-- =========================================================

hl.config({
    dwindle = {
        preserve_split = true,
        smart_split = false,
        smart_resizing = true,
        force_split = 0,
        use_active_for_splits = true,
        default_split_ratio = 1.0,
        split_width_multiplier = 1.0,
    },
})



-- =========================================================
-- DECORATION
-- =========================================================

hl.config({
    decoration = {
        rounding = 10,
        active_opacity = 0.98,
        inactive_opacity = 0.94,

        shadow = {
            enabled = true,
            range = 18,
            render_power = 3,
            color = "rgba(0B1710ee)",
        },

        blur = {
            enabled = true,
            size = 5,
            passes = 2,
            vibrancy = 0.18,
        },
    },
})

-- =========================================================
-- ANIMATIONS
-- =========================================================

hl.config({
    animations = {
        enabled = true,
    },
})

-- =========================================================
-- ANIMACIONES — FLUIDAS / 60 FPS
-- =========================================================

hl.curve("smooth_fluid", {
    type = "bezier",
    points = {
        {0.16, 1.0},
        {0.3, 1.0},
    },
})

hl.animation({
    leaf = "global",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
})

hl.animation({
    leaf = "border",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
})

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
    style = "popin 75%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
    style = "popin 75%",
})

hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
})

hl.animation({
    leaf = "fadeIn",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
})

hl.animation({
    leaf = "fadeOut",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
})

hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 4,
    bezier = "smooth_fluid",
})

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 5,
    bezier = "smooth_fluid",
    style = "slide",
})

-- =========================================================
-- WAYPAPER
-- =========================================================

hl.window_rule({
    name = "waypaper",
    match = {
        class = "^waypaper$",
    },

    float = true,
    center = true,
    size = { 900, 600 },

    rounding = 12,
    opacity = "0.96 override 0.96 override",
    border_size = 2,
    border_color = "rgb(7FBE5B)",
    animation = "popin 85%",
})
-- =========================================================
-- SWAYNC - LAYER RULES
-- =========================================================

hl.layer_rule({
    match = { namespace = "swaync-control-center" },
    blur = true,
    ignore_alpha = 0.5,
    animation = "slide right",
})

hl.layer_rule({
    match = { namespace = "swaync-notification-window" },
    blur = true,
    ignore_alpha = 0.5,
    animation = "popin 80%",
})

-- =========================================================
-- AUDIO / MEDIA KEYS
-- =========================================================

-- Volume up: max 150%, increments of 5%
hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"),
    { repeating = true }
)

-- Volume down: decrements of 5%
hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { repeating = true }
)

-- Mute / unmute audio
hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true }
)

-- Mute / unmute microphone
hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true }
)

-- =========================================================
-- KEYBINDS
-- =========================================================

hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + R", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind("SUPER + C", hl.dsp.window.close())
hl.bind("SUPER + W", hl.dsp.exec_cmd("waypaper"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("thunar"))
hl.bind("SUPER + F", hl.dsp.exec_cmd("hyprctl dispatch fullscreen"))
hl.bind("SUPER + M", hl.dsp.exec_cmd("hyprctl dispatch exit"))
hl.bind("SUPER + S", hl.dsp.exec_cmd("~/.local/bin/screenshot"))
hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"))

-- =========================================================
-- CAMBIO DE WORKSPACES
-- =========================================================

hl.bind("SUPER + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind("SUPER + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind("SUPER + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind("SUPER + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind("SUPER + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind("SUPER + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind("SUPER + 7", hl.dsp.focus({ workspace = 7 }))
hl.bind("SUPER + 8", hl.dsp.focus({ workspace = 8 }))
hl.bind("SUPER + 9", hl.dsp.focus({ workspace = 9 }))
hl.bind("SUPER + 0", hl.dsp.focus({ workspace = 10 }))

-- =========================================================
-- MOVER VENTANA A WORKSPACE
-- =========================================================

hl.bind("SUPER + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind("SUPER + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind("SUPER + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind("SUPER + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind("SUPER + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
hl.bind("SUPER + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
hl.bind("SUPER + SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
hl.bind("SUPER + SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
hl.bind("SUPER + SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
hl.bind("SUPER + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))
