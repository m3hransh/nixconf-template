-- Hyprland configuration (Lua). `settings` is defined just above this file by
-- default.nix, from hosts/<name>/settings.toml: terminal, browser, kbLayout, kbVariant, vscode.
--
-- Cheat sheet (SUPER = the Windows key):
--   SUPER+Return terminal       SUPER+D app launcher     SUPER+G browser
--   SUPER+Q close window        SUPER+F fullscreen       SUPER+SHIFT+Space float
--   SUPER+H/J/K/L focus         SUPER+SHIFT+H/J/K/L move window
--   SUPER+1..0 workspace        SUPER+SHIFT+1..0 send window to workspace
--   SUPER+[ screenshot region   SUPER+V clipboard history  SUPER+; emoji
--   SUPER+SHIFT+I lock          SUPER+SHIFT+E power menu   SUPER+SHIFT+R reload config

-- Monitors: run `nwg-displays` to arrange them; it writes ~/.config/hypr/monitors.lua,
-- which is loaded here. Without it, every screen uses its preferred mode.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
local configDir = (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/hypr/"
local function loadLocalConfig(name)
    local path = configDir .. name .. ".lua"
    local file = io.open(path, "r")
    if file then
        file:close()
        dofile(path)
    end
end
loadLocalConfig("monitors")

hl.config({
    input = {
        kb_layout = settings.kbLayout,
        kb_variant = settings.kbVariant,
        kb_options = "grp:alt_shift_toggle", -- Alt+Shift switches layout when you have several
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            disable_while_typing = true,
            natural_scroll = true,
            clickfinger_behavior = true,
            tap_to_click = true,
        },
    },
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 10,
        blur = { enabled = true, size = 5, passes = 3, new_optimizations = true },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    binds = { workspace_back_and_forth = true, allow_workspace_cycles = true },
})

hl.curve("overshot", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.curve("smoothOut", { type = "bezier", points = { {0.36, 0}, {0.66, -0.56} } })
hl.curve("smoothIn", { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "smoothOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 10, bezier = "smoothIn" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 10, bezier = "smoothIn" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default" })

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 22")
    hl.exec_cmd("uwsm app -- nm-applet --indicator")
end)

local dsp = hl.dsp
local scripts = "~/.config/hypr/scripts/"
local function bind(keys, action, options)
    hl.bind("SUPER + " .. keys, action, options)
end

-- Apps
bind("Return", dsp.exec_cmd(settings.terminal))
bind("D", dsp.exec_cmd("pkill rofi || rofi -show drun"))
bind("G", dsp.exec_cmd(settings.browser))
bind("E", dsp.exec_cmd("nautilus"))
bind("V", dsp.exec_cmd("cliphist list | rofi -dmenu -p Clipboard | cliphist decode | wl-copy"))
bind("SEMICOLON", dsp.exec_cmd("rofimoji"))
if settings.vscode then bind("C", dsp.exec_cmd("code")) end

-- Session
bind("Q", dsp.window.close())
bind("SHIFT + Q", dsp.exec_cmd("uwsm stop"))
bind("SHIFT + I", dsp.exec_cmd("hyprlock"))
bind("SHIFT + R", dsp.reload_config())
bind("SHIFT + E", dsp.exec_cmd(scripts .. "powermenu.sh"))

-- Screenshots: [ saves to ~/Pictures and copies, ] only copies
bind("bracketleft", dsp.exec_cmd([[grimblast --notify copysave area ~/Pictures/$(date +%Y-%m-%dT%H:%M:%S).png]]))
bind("bracketright", dsp.exec_cmd("grimblast --notify copy area"))

-- Windows
bind("SHIFT + Space", dsp.window.float())
bind("F", dsp.window.fullscreen({ mode = "fullscreen" }))
bind("Y", dsp.window.pin())
bind("P", dsp.window.pseudo())
bind("T", dsp.layout("togglesplit"))
bind("Tab", dsp.group.next())
bind("mouse:272", dsp.window.drag(), { mouse = true })
bind("mouse:273", dsp.window.resize(), { mouse = true })

for key, direction in pairs({ H = "left", L = "right", K = "up", J = "down" }) do
    bind(key, dsp.focus({ direction = direction }))
    bind("SHIFT + " .. key, dsp.window.move({ direction = direction }))
end

-- Workspaces
for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    local target = tostring(workspace)
    bind(key, dsp.focus({ workspace = target }))
    bind("CTRL + " .. key, dsp.window.move({ workspace = target, follow = true }))
    bind("SHIFT + " .. key, dsp.window.move({ workspace = target, follow = false }))
end
bind("ALT + L", dsp.focus({ workspace = "m+1" }))
bind("ALT + H", dsp.focus({ workspace = "m-1" }))
bind("mouse_down", dsp.focus({ workspace = "m+1" }))
bind("mouse_up", dsp.focus({ workspace = "m-1" }))
bind("slash", dsp.focus({ workspace = "previous" }))
bind("minus", dsp.window.move({ workspace = "special:scratchpad", follow = true }))
bind("equal", dsp.workspace.toggle_special("scratchpad"))
bind("M", dsp.workspace.move({ monitor = "+1" }))
bind("SHIFT + M", dsp.workspace.move({ monitor = "-1" }))

-- Media keys
hl.bind("XF86AudioRaiseVolume", dsp.exec_cmd(scripts .. "volume --inc"))
hl.bind("XF86AudioLowerVolume", dsp.exec_cmd(scripts .. "volume --dec"))
hl.bind("XF86AudioMicMute", dsp.exec_cmd(scripts .. "volume --toggle-mic"))
hl.bind("XF86AudioMute", dsp.exec_cmd(scripts .. "volume --toggle"))
hl.bind("XF86MonBrightnessDown", dsp.exec_cmd(scripts .. "brightness --dec"))
hl.bind("XF86MonBrightnessUp", dsp.exec_cmd(scripts .. "brightness --inc"))
hl.bind("XF86AudioPlay", dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", dsp.exec_cmd("playerctl previous"))

-- Per-machine workspace rules from nwg-displays (~/.config/hypr/workspaces.lua), if any.
loadLocalConfig("workspaces")

-- Window rules: send apps to a workspace by their class (`hyprctl clients` shows it).
hl.window_rule({ match = { class = ".*com[.]obs.*" }, workspace = "9" })
hl.window_rule({ match = { class = ".*(pavucontrol|nm-connection-editor|blueman).*" }, float = true })
hl.layer_rule({ match = { namespace = "waybar" }, blur = true })
