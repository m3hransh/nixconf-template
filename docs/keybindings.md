# Key bindings

## Hyprland

<kbd>Super</kbd> is the Windows key. Defined in
[`modules/home/desktop/hyprland/hyprland.lua`](../modules/home/desktop/hyprland/hyprland.lua).

| Keys | Action |
|---|---|
| <kbd>Super</kbd>+<kbd>Return</kbd> | Terminal (Ghostty) |
| <kbd>Super</kbd>+<kbd>D</kbd> | App launcher (Rofi) |
| <kbd>Super</kbd>+<kbd>G</kbd> | Browser |
| <kbd>Super</kbd>+<kbd>E</kbd> | File manager |
| <kbd>Super</kbd>+<kbd>C</kbd> | VS Code (if enabled) |
| <kbd>Super</kbd>+<kbd>V</kbd> | Clipboard history |
| <kbd>Super</kbd>+<kbd>;</kbd> | Emoji picker |
| <kbd>Super</kbd>+<kbd>[</kbd> / <kbd>]</kbd> | Screenshot of a region: save to ~/Pictures and copy / only copy |
| <kbd>Super</kbd>+<kbd>Q</kbd> | Close window |
| <kbd>Super</kbd>+<kbd>F</kbd> | Fullscreen |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>Space</kbd> | Float / tile window |
| <kbd>Super</kbd>+<kbd>T</kbd> | Split horizontally / vertically |
| <kbd>Super</kbd>+<kbd>Y</kbd> | Pin floating window on every workspace |
| <kbd>Super</kbd>+<kbd>H</kbd> <kbd>J</kbd> <kbd>K</kbd> <kbd>L</kbd> | Focus left / down / up / right |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>H</kbd> <kbd>J</kbd> <kbd>K</kbd> <kbd>L</kbd> | Move window |
| <kbd>Super</kbd>+<kbd>1</kbd>…<kbd>0</kbd> | Go to workspace 1–10 |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>1</kbd>…<kbd>0</kbd> | Send window to workspace (stay) |
| <kbd>Super</kbd>+<kbd>Ctrl</kbd>+<kbd>1</kbd>…<kbd>0</kbd> | Send window to workspace (follow) |
| <kbd>Super</kbd>+<kbd>/</kbd> | Previous workspace |
| <kbd>Super</kbd>+<kbd>-</kbd> / <kbd>=</kbd> | Send to / show scratchpad |
| <kbd>Super</kbd>+<kbd>M</kbd> | Move workspace to next monitor |
| <kbd>Super</kbd>+mouse drag | Left: move window, right: resize |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>I</kbd> | Lock screen |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>E</kbd> | Power menu |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>R</kbd> | Reload Hyprland config |
| <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>Q</kbd> | Log out |
| <kbd>Alt</kbd>+<kbd>Shift</kbd> | Next keyboard layout |

## Neovim

Leader is <kbd>Space</kbd>. Press it and wait: which-key lists everything. The most used:

| Keys | Action |
|---|---|
| <kbd>Space</kbd> <kbd>a</kbd> | Find files |
| <kbd>Space</kbd> <kbd>e</kbd> | File tree |
| <kbd>Space</kbd> <kbd>Space</kbd> | Previous file |
| <kbd>Space</kbd> <kbd>c</kbd> | Close buffer |
| <kbd>Space</kbd> <kbd>l</kbd> … | LSP: <kbd>a</kbd> code action, <kbd>f</kbd> format, <kbd>R</kbd> references, <kbd>s</kbd> symbols |
| <kbd>Space</kbd> <kbd>g</kbd> … | Git: <kbd>s</kbd> stage hunk, <kbd>p</kbd> preview hunk, <kbd>tb</kbd> blame |
| <kbd>Space</kbd> <kbd>d</kbd> … | Debugger |
| <kbd>Space</kbd> <kbd>z</kbd> | Plugin manager (lazy.nvim) |

## tmux

Prefix is <kbd>Ctrl</kbd>+<kbd>A</kbd>. Then <kbd>h</kbd> <kbd>j</kbd> <kbd>k</kbd> <kbd>l</kbd> moves between
panes and <kbd>H</kbd> <kbd>J</kbd> <kbd>K</kbd> <kbd>L</kbd> resizes. Config: [`modules/home/tmux.nix`](../modules/home/tmux.nix).
