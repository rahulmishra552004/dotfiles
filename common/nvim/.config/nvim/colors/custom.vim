" took many of these colors from github.com/CosecSecCot/cosec-twilight.nvim.

" ============================================================================
" THEME SNAPSHOT, 2026-11-03: Windows Terminal + tmux + nvim + yazi
" ============================================================================
" The current look of all four, copied from the live config files so it can be
" rebuilt exactly if any of them is lost or changed. Lines starting with "| are
" file contents copied as-is: copy them out and delete the "| prefix (in nvim:
" visually select the lines, then :'<,'>s/^"| \=//).
"
" Shared palette
"   #202020  background: terminal, yazi code preview, tmux bar
"   #C0C0C0  main text: terminal foreground = nvim Normal
"   #C1C88D  olive accent: cursor, directories, active tmux border, yazi hover
"   #454545  selection: terminal, nvim Visual, yazi preview
"   #303030  borders, dark grey (ANSI black)
"   #A2A970  strings, ANSI green        #DEBF7C  operators, ANSI yellow
"   #E3D896  types, bright yellow      #AA9AAC  functions, ANSI purple
"   #8B9698  identifiers, ANSI blue    #6F7B68  comments, numbers, ANSI cyan
"   #C34143  errors, ANSI red          #FFFEDB  titles and messages
"   #FEFEFE  yazi file names and text
" ----------------------------------------------------------------------------
" 1. WINDOWS TERMINAL (profile "Neovim")
" ----------------------------------------------------------------------------
" File: C:\Users\rahul\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json
" From WSL: /mnt/c/Users/rahul/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json
"
"   Background  #202020, with the wallpaper drawn on top at 10% opacity
"               (backgroundImageOpacity 0.1)
"   Foreground  #C0C0C0
"   Cursor      #C1C88D, filled box (nvim changes the shape, never the colour)
"   Selection   #454545
"   Font        IosevkaTerm Nerd Font Mono, size 13, normal weight,
"               grayscale antialiasing; bold text is drawn bold and bright
"   Window      opacity 100, no acrylic, scrollbar hidden,
"               padding 8 left, 10 top, 8 right, 0 bottom
"
" Colour scheme, in "schemes":
"| {
"|     "background": "#202020",
"|     "black": "#303030",
"|     "blue": "#8B9698",
"|     "brightBlack": "#888888",
"|     "brightBlue": "#8B9698",
"|     "brightCyan": "#A2A970",
"|     "brightGreen": "#C1C88D",
"|     "brightPurple": "#AA9AAC",
"|     "brightRed": "#C34143",
"|     "brightWhite": "#C0C0C0",
"|     "brightYellow": "#E3D896",
"|     "cursorColor": "#C1C88D",
"|     "cyan": "#6F7B68",
"|     "foreground": "#C0C0C0",
"|     "green": "#A2A970",
"|     "name": "Neovim Custom",
"|     "purple": "#AA9AAC",
"|     "red": "#C34143",
"|     "selectionBackground": "#454545",
"|     "white": "#CCCCCC",
"|     "yellow": "#DEBF7C"
"| }
" The profile, in "profiles" > "list". Its own background, foreground,
" cursorColor and selectionBackground override the scheme's (same values today):
"| {
"|     "background": "#202020",
"|     "backgroundImageOpacity": 0.1,
"|     "colorScheme": "Neovim Custom",
"|     "cursorColor": "#C1C88D",
"|     "cursorShape": "filledBox",
"|     "experimental.retroTerminalEffect": false,
"|     "foreground": "#C0C0C0",
"|     "guid": "{c08a13a1-35dc-44de-a8c9-57183251889f}",
"|     "hidden": false,
"|     "historySize": 10000,
"|     "intenseTextStyle": "all",
"|     "name": "Neovim",
"|     "opacity": 100,
"|     "padding": "8, 10, 8, 0",
"|     "scrollbarState": "hidden",
"|     "selectionBackground": "#454545",
"|     "useAcrylic": false
"| }
" Font for every profile, in "profiles":
"| "defaults": {
"|     "antialiasingMode": "grayscale",
"|     "font": {
"|         "face": "IosevkaTerm Nerd Font Mono",
"|         "size": 13,
"|         "weight": "normal"
"|     }
"| }
" The default profile is still Windows PowerShell; "Neovim" is opened from the
" new-tab menu. Its commandline opens WSL Ubuntu in ~/projects/ecommerce_project
" and attaches to (or creates) the tmux session "ecommerce".
"
" Wallpaper: C:\Users\rahul\Downloads\sora-wallpaper-3840x2160.png
"   PNG, 3840x2160, 10892160 bytes, md5 1e1347cc44a955a9721970adbaafe046.
"   It exists only in Downloads. If it's moved or deleted, the terminal loses
"   the image and shows plain #202020, so keep a copy somewhere safe.
" Font file: IosevkaTermNerdFontMono-Regular.ttf, installed per user in
"   C:\Users\rahul\AppData\Local\Microsoft\Windows\Fonts (from the IosevkaTerm
"   download at github.com/ryanoasis/nerd-fonts/releases).
" Bash prompt (~/.bashrc): "user@host:" in ANSI bright yellow (\e[93m, shown as
"   #E3D896), then the path in the normal text colour. ls colours are the
"   dircolors defaults (there is no ~/.dircolors), drawn with the scheme's ANSI
"   colours.
" ----------------------------------------------------------------------------
" 2. TMUX 3.4 (~/.tmux.conf)
" ----------------------------------------------------------------------------
" At the top of the file. The RGB override lets nvim inside tmux show the exact
" hex colours; without it they get rounded to the 256-colour palette:
"| # Terminal and color support
"| set -g default-terminal "tmux-256color"
"| set -ag terminal-overrides ",xterm-256color:RGB"
" At the end of the file, after run '~/.tmux/plugins/tpm/tpm'. The bar colours
" are set, but "status off" hides the bar, so what you see is the pane borders
" (#303030, active pane #C1C88D), messages, and the copy-mode selection:
"| # ── Dark status bar with olive active tab ──────────────────────
"|
"| set-option -g status-position top
"| set-option -g status-interval 5
"| set-option -g status-left-length 50
"| set-option -g status-right-length 100
"|
"| # Keep the full horizontal bar dark
"| set-option -g status-style 'bg=#202020,fg=#8B9698'
"|
"| # Session name: plain olive text
"| set-option -g status-left '#[bg=#C1C88D,fg=#202020,bold] #S '
"|
"| # Inactive windows: plain muted text
"| set-window-option -g window-status-format '#[bg=#202020,fg=#8B9698] #I:#W '
"|
"| # Only the active window gets an olive rectangle
"| set-window-option -g window-status-current-format '#[bg=#202020,fg=#8B9698] #I:#W '
"|
"| set-option -g window-status-separator ' '
"|
"| # Right side stays dark
"| set-option -g status-right '#[bg=#202020,fg=#DEBF7C] %d/%m %H:%M #[fg=#8B9698]│ #[fg=#C1C88D]#H '
"|
"| # Pane borders
"| set-option -g pane-border-style 'fg=#303030'
"| set-option -g pane-active-border-style 'fg=#C1C88D'
"|
"| # Messages and copy-mode selection
"| set-option -g message-style 'bg=#C1C88D,fg=#202020,bold'
"| set-option -g message-command-style 'bg=#303030,fg=#DEBF7C'
"| set-window-option -g mode-style 'bg=#C1C88D,fg=#202020,bold'
"|
"| # Hide the status bar
"| set-option -g status off
"|
" Copy-mode search matches, the clock and the pane numbers use tmux's defaults.
" ~/.tmux/plugins/tmux-tokyo-night is installed but never loaded, so it plays no
" part in the look. After restoring, restart tmux (tmux kill-server) so
" default-terminal takes effect.
" ----------------------------------------------------------------------------
" 3. NVIM 0.12.6
" ----------------------------------------------------------------------------
" This file (~/.config/nvim/colors/custom.vim) is the nvim theme: the highlight
" list below. Normal, NormalNC, NormalFloat, SignColumn, FoldColumn, EndOfBuffer
" and the line-number columns have no background (guibg=NONE), so the editor
" sits directly on the terminal's #202020 and wallpaper.
"
" Lines in ~/.config/nvim/init.lua that also shape the look:
"| vim.opt.number = true
"| vim.opt.relativenumber = true
"| vim.opt.termguicolors = true
"| vim.cmd.colorscheme("custom")
"| vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { fg = "#E06C75" })
" DiagnosticVirtualTextError is set in init.lua after the colorscheme, so running
" :colorscheme custom again resets it to the default until nvim restarts.
" Diagnostics (vim.diagnostic.config in init.lua): only errors show, as one
" box at the end of the line; no underline, no sign-column icons.
" Floating windows (diagnostic popup, hover, signature help) have rounded
" borders. yazi.nvim opens yazi in a float: floating_window_scaling_factor =
" 0.80, yazi_floating_window_border = "rounded", yazi_floating_window_winblend = 0.
" Cursor: guicursor is nvim's default,
"   n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20,t:block-blinkon500-blinkoff500-TermCursor
" (block in normal and visual, thin bar in insert, underline in replace). nvim
" sets no cursor colour, so it's always the terminal's #C1C88D.
" C:\Users\rahul\AppData\Local\nvim\colors\custom.vim is an older version
" (solid #202020 background, #FEFEFE text); this WSL file is the current one.
" ----------------------------------------------------------------------------
" 4. YAZI 26.9.1 (~/.config/yazi)
" ----------------------------------------------------------------------------
" theme.toml picks the flavor:
"| [flavor]
"| dark = "custom"
"| light = "custom"
" flavors/custom.yazi/flavor.toml (file list, tabs, modes, status bar, popups):
"| [mgr]
"| cwd = { fg = "#C1C88D" }
"|
"| hovered = { fg = "#202020", bg = "#C1C88D", bold = true }
"| preview_hovered = { underline = true }
"|
"| find_keyword = { fg = "#DEBF7C", bold = true }
"| find_position = { fg = "#AA9AAC" }
"|
"| marker_selected = { fg = "#C1C88D", bg = "#C1C88D" }
"| marker_copied = { fg = "#A2A970", bg = "#A2A970" }
"| marker_cut = { fg = "#C34143", bg = "#C34143" }
"|
"| border_style = { fg = "#303030" }
"|
"|
"| [filetype]
"| rules = [
"|   { url = "*/", fg = "#C1C88D" },
"|
"|   { mime = "text/*", fg = "#FEFEFE" },
"|
"|   { mime = "image/*", fg = "#AA9AAC" },
"|   { mime = "video/*", fg = "#DEBF7C" },
"|   { mime = "audio/*", fg = "#A2A970" },
"|
"|   { mime = "application/json", fg = "#E3D896" },
"|   { mime = "application/zip", fg = "#8B9698" },
"|   { mime = "application/x-tar", fg = "#8B9698" },
"|
"|   { url = "*", fg = "#FEFEFE" },
"| ]
"|
"|
"| [tabs]
"| active = { fg = "#FEFEFE", bg = "#40474F", bold = true }
"| inactive = { fg = "#A09998", bg = "#212121" }
"|
"|
"| [mode]
"| normal_main = { fg = "#202020", bg = "#C1C88D", bold = true }
"| normal_alt = { fg = "#FEFEFE", bg = "#303030" }
"|
"| select_main = { fg = "#202020", bg = "#A2A970", bold = true }
"| select_alt = { fg = "#FEFEFE", bg = "#303030" }
"|
"| unset_main = { fg = "#202020", bg = "#AA9AAC", bold = true }
"| unset_alt = { fg = "#FEFEFE", bg = "#303030" }
"|
"|
"| [status]
"| overall = { fg = "#FEFEFE", bg = "#34383C" }
"|
"| perm_type = { fg = "#C1C88D" }
"| perm_read = { fg = "#E3D896" }
"| perm_write = { fg = "#DEBF7C" }
"| perm_exec = { fg = "#A2A970" }
"| perm_sep = { fg = "#6F7B68" }
"|
"| progress_label = { fg = "#FEFEFE", bold = true }
"| progress_normal = { fg = "#C1C88D", bg = "#303030" }
"| progress_error = { fg = "#C34143", bg = "#303030" }
"|
"|
"| [input]
"| border = { fg = "#303030" }
"| title = { fg = "#FFFEDB" }
"| value = { fg = "#FEFEFE" }
"| selected = { reversed = true }
"|
"|
"| [confirm]
"| border = { fg = "#303030" }
"| title = { fg = "#FFFEDB" }
"| content = { fg = "#FEFEFE" }
"|
"|
"| [tasks]
"| border = { fg = "#303030" }
"| title = { fg = "#FFFEDB" }
"| hovered = { fg = "#FEFEFE", bg = "#454545" }
"|
"|
"| [help]
"| on = { fg = "#C1C88D" }
"| run = { fg = "#AA9AAC" }
"| desc = { fg = "#8B9698" }
"| hovered = { fg = "#FEFEFE", bg = "#454545" }
"| footer = { fg = "#6F7B68", bg = "#202020" }
" flavors/custom.yazi/tmtheme.xml (code colours in the preview pane; same values
" as the original file, with the whitespace compacted):
"| <?xml version="1.0" encoding="UTF-8"?>
"| <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
"|   "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
"| <plist version="1.0"><dict>
"|   <key>name</key><string>Custom</string>
"|   <key>settings</key><array>
"|     <dict><key>settings</key><dict>
"|       <key>background</key><string>#202020</string>
"|       <key>foreground</key><string>#FEFEFE</string>
"|       <key>caret</key><string>#FEFEFE</string>
"|       <key>selection</key><string>#454545</string>
"|     </dict></dict>
"|     <dict><key>scope</key><string>comment</string>
"|       <key>settings</key><dict><key>foreground</key><string>#6F7B68</string></dict></dict>
"|     <dict><key>scope</key><string>string</string>
"|       <key>settings</key><dict><key>foreground</key><string>#A2A970</string></dict></dict>
"|     <dict><key>scope</key><string>constant.numeric, constant.language</string>
"|       <key>settings</key><dict><key>foreground</key><string>#6F7B68</string></dict></dict>
"|     <dict><key>scope</key><string>keyword, storage</string>
"|       <key>settings</key><dict><key>foreground</key><string>#CCCCCC</string></dict></dict>
"|     <dict><key>scope</key><string>entity.name.function, support.function</string>
"|       <key>settings</key><dict><key>foreground</key><string>#AA9AAC</string></dict></dict>
"|     <dict><key>scope</key><string>variable, variable.parameter</string>
"|       <key>settings</key><dict><key>foreground</key><string>#8B9698</string></dict></dict>
"|     <dict><key>scope</key><string>entity.name.type, support.type, storage.type</string>
"|       <key>settings</key><dict><key>foreground</key><string>#E3D896</string></dict></dict>
"|     <dict><key>scope</key><string>keyword.operator</string>
"|       <key>settings</key><dict><key>foreground</key><string>#DEBF7C</string></dict></dict>
"|     <dict><key>scope</key><string>invalid, invalid.illegal</string>
"|       <key>settings</key><dict><key>foreground</key><string>#C34143</string></dict></dict>
"|   </array>
"| </dict></plist>
" yazi inside nvim (<leader>y) uses this same flavor.
" ----------------------------------------------------------------------------
" 5. RESTORE ORDER
" ----------------------------------------------------------------------------
" 1. Install the IosevkaTerm Nerd Font and put the wallpaper back at its path.
" 2. Windows Terminal: paste the scheme, the defaults and the profile into
"    settings.json (it reloads on save), then open a new "Neovim" tab.
" 3. tmux: put both blocks back in ~/.tmux.conf, then tmux kill-server.
" 4. nvim: this file plus the init.lua lines above; restart nvim.
" 5. yazi: write the three files above; restart yazi.
" ============================================================================
" END OF THEME SNAPSHOT. The colorscheme starts below.
" ============================================================================

set bg=dark
hi clear
if exists('syntax_on')
  syntax reset
endif

let g:colors_name = 'custom'

" Define highlight groups
highlight Normal        guifg=#C0C0C0 guibg=NONE
highlight NormalFloat   guifg=#C0C0C0 guibg=NONE
highlight NormalNC      guibg=NONE
highlight SignColumn    guibg=NONE
highlight FoldColumn    guibg=NONE
highlight EndOfBuffer   guibg=NONE
highlight Comment       guifg=#6f7b68
highlight TSComment       guifg=#6f7b68
highlight Conceal       guibg=#262626
highlight Constant      guifg=#cccccc
"highlight CursorColumn
"highlight CursorLine
highlight DiffAdd       guifg=#FFFEDB guibg=#2B3328
highlight DiffChange    guifg=#FFFEDB guibg=#262636
highlight DiffDelete    guifg=#C34143 guibg=#42242B
highlight DiffText      guifg=#FFFEDB guibg=#49443C
highlight Directory     guifg=#C1C88D
highlight Error         guifg=#C34143 gui=undercurl
highlight ErrorMsg      guifg=#FFFEDB
"highlight FoldColumn
"highlight Folded
highlight Function      guifg=#AA9AAC
highlight Identifier    guifg=#8B9698
highlight link @variable Identifier
"highlight LineNr        guifg=#474A4D
highlight LineNrAbove   guifg=#888888 guibg=NONE
highlight LineNrBelow   guifg=#888888 guibg=NONE
highlight LineNr        guifg=#d6d2c8
highlight MatchParen    guifg=#FFFEDB
highlight NonText       guifg=#303030
highlight Operator      guifg=#DEBF7C
highlight Pmenu         guifg=#918988 guibg=#303030
highlight PmenuSbar     guifg=#918988 guibg=#262626
highlight PmenuSel      guifg=#BFBBBA guibg=#303030
highlight PmenuThumb    guifg=#918988 guibg=#262626 gui=reverse
highlight PreProc       guifg=#8B9698
highlight Question      guifg=#9b8d7f
highlight QuickFixLine  guibg=#303030
highlight Search        guibg=#5F5958
"highlight SignColumn
highlight Special       guifg=#cccccc
highlight SpecialChar   guifg=#C1C88D
highlight SpecialKey    guifg=#676767
highlight Statement     guifg=#cccccc
highlight StatusLine    guifg=#FFFEDB guibg=#34383C
highlight String        guifg=#A2A970
highlight Structure     guifg=#AA9AAC
highlight Substitute    guifg=#1A1A1A guibg=#C1C88D
highlight TabLine       guifg=#A09998 guibg=#212121
highlight TabLineFill   guifg=#A09998 guibg=#212121
highlight TabLineSel    guifg=#A09998 guibg=#40474F
highlight Title         guifg=#FFFEDB term=none cterm=none
highlight Todo          guifg=#8B9698
highlight Type          guifg=#E3D896
highlight Underlined    gui=undercurl
highlight VertSplit     guifg=#303030
highlight Visual        guibg=#E5C07B guifg=#252620
highlight WarningMsg    guifg=#FFFEDB
highlight Float         guifg=#6f7b68
highlight Number         guifg=#6f7b68
highlight Boolean         guifg=#6f7b68
highlight WinSeparator         guibg=NONE guifg=#888888

highlight @markup.link.label.markdown_inline cterm=NONE
