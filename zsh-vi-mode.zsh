# zsh-vi-mode.zsh -- A better and friendly vi(vim) mode for Zsh
# https://github.com/jeffreytse/zsh-vi-mode
#
# Copyright (c) 2020 Jeffrey Tse
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#
# All Settings
# Some of these variables should be set before sourcing this file.
#
# ZVM_CONFIG_FUNC
# the config function (default is `zvm_config`), if this config function
# exists, it will be called automatically, you can do some configurations
# in this aspect before you source this plugin.
#
# For example:
#
# ```zsh
# function zvm_config() {
#   ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
#   ZVM_VI_INSERT_ESCAPE_BINDKEY=jk
# }
#
# source ~/zsh-vi-mode.zsh
# ```
#
# ZVM_INIT_MODE
# the plugin initial mode (default is doing the initialization when the first
# new command line is starting. For doing the initialization instantly, you
# can set it to `sourcing`.
#
# ZVM_VI_ESCAPE_BINDKEY
# the vi escape key for all modes (default is ^[ => <ESC>), you can set it
# to whatever you like, such as `jj`, `jk` and so on. Several keys are
# separated by spaces, such as `jk kj` (for this option and the ones of
# each mode below).
#
# ZVM_VI_INSERT_ESCAPE_BINDKEY
# the vi escape key of insert mode (default is $ZVM_VI_ESCAPE_BINDKEY), you
# can set it to whatever, such as `jj`, `jk` and so on.
#
# ZVM_VI_VISUAL_ESCAPE_BINDKEY
# the vi escape key of visual mode (default is $ZVM_VI_ESCAPE_BINDKEY), you
# can set it to whatever, such as `jj`, `jk` and so on.
#
# ZVM_VI_OPPEND_ESCAPE_BINDKEY
# the vi escape key of operator pendding mode (default is
# $ZVM_VI_ESCAPE_BINDKEY), you can set it to whatever, such as `jj`, `jk`
# and so on.
#
# ZVM_VI_SEARCH_IN_BUFFER:
# when true, / and ? in normal and visual mode search the buffer (the
# command being edited, all its lines) as in Vim, and n and N repeat
# that search (default is false: they
# search the history, as in zsh's vi mode; ctrl-r and ctrl-s always do)
#
# ZVM_VI_WORD_CHARS:
# the characters of a word for w, e, b, ge, iw, aw, ctrl-w in insert mode
# and ctrl-r ctrl-w on the : line, as a bracket expression without its
# brackets (default is '[:alnum:]_', letters, digits and _, as Vim's
# 'iskeyword'). E.g. '[:alnum:]' makes _ a word boundary, so w stops at
# each part of FOO_BAR; '[:alnum:]_-' keeps foo-bar one word.
#
# ZVM_NRFORMATS:
# the kinds of number ctrl-a and ctrl-x add to, as Vim's 'nrformats',
# separated by commas: bin (0b101), hex (0x1f), octal (017, a leading
# zero), alpha (a single letter), unsigned (a - is never a sign) and
# blank (a - is a sign only after a blank); decimal numbers always
# (default is 'bin,hex', as Neovim)
#
# ZVM_VI_INSERT_MODE_LEGACY_UNDO:
# using legacy undo behavior in vi insert mode (default is false)
#
# ZVM_VI_HIGHLIGHT_ENABLED:
# enable zsh-vi-mode's highlighting (default is true): the visual
# selection, the text put and the surrounds being changed. When false,
# zle and highlighting plugins draw the selection in their own style
#
# ZVM_VI_HIGHLIGHT_FOREGROUND:
# the text colour of the highlight (selection, surrounds, text put, etc)
# in vi mode (default is empty: the text keeps its own colour, so syntax
# highlighting stays visible in a selection)
#
# ZVM_VI_HIGHLIGHT_BACKGROUND:
# the background colour of the highlight (selection, surrounds, text
# put, etc) in vi mode (default is #4e4e4e, a neutral gray)
#
# ZVM_VI_HIGHLIGHT_EXTRASTYLE:
# the behavior of highlight extra style (i.e. bold, underline) in vi mode
#
# ZVM_VI_HIGHLIGHT_YANK_DURATION:
# highlight the text just yanked for this many seconds, e.g. 0.2 (default
# is 0, off). The highlight also goes at the next change, as the one of
# the text put does
#
# For example:
#   ZVM_VI_HIGHLIGHT_FOREGROUND=green           # Color name
#   ZVM_VI_HIGHLIGHT_FOREGROUND=#008800         # Hex value
#   ZVM_VI_HIGHLIGHT_BACKGROUND=red             # Color name
#   ZVM_VI_HIGHLIGHT_BACKGROUND=#ff0000         # Hex value
#   ZVM_VI_HIGHLIGHT_EXTRASTYLE=bold,underline  # bold and underline
#   ZVM_VI_HIGHLIGHT_BACKGROUND=#d0d0d0         # For a light terminal theme
#
# The visual selection style is also used as the `region` style of
# zle_highlight (unless you set one yourself), so that highlighting
# plugins such as zsh-syntax-highlighting draw the selection in the
# same style.
#
# ZVM_VI_SURROUND_BINDKEY
# the key binding mode for surround operating (default is 'classic')
#
# 1. 'classic' mode (verb->s->surround):
#   S"    Add " for visual selection
#   cs"'  Change " to '
#   ds"   Delete "
#
# 2. 's-prefix' mode (s->verb->surround):
#   sa"   Add " for visual selection
#   sd"   Delete "
#   sr"'  Change " to '
#
# ZVM_VI_SURROUND_PREFIX
# the prefix of the 's-prefix' mode keys (default is 's'), e.g. 'gs' for
# gsa, gsd and gsr, leaving s to substitute as in Vim
#
# How to select surround text object?
#   vi"   Select the text object inside the quotes
#   va(   Select the text object including the brackets
#
# Then you can do any operation for the selection:
#
# 1. Add surrounds for text object
#   vi" -> S[ or sa[ => "object" -> "[object]"
#
# 2. Delete/Yank/Change text object
#   di( or vi( -> d
#   ca( or va( -> c
#   yi( or vi( -> y
#
# ZVM_READKEY_ENGINE
# the readkey engine for reading and processing the key events, and the
# below engines are supported:
#  ZVM_READKEY_ENGINE_NEX (Default)
#  ZVM_READKEY_ENGINE_ZLE
#
# the NEX is a better engine for reading and handling the key events than
# the Zsh's ZLE engine, and you can change to Zsh's ZLE engine if you want.
#
# ZVM_KEYTIMEOUT:
# the key input timeout for waiting for next key (default is 0.4 seconds)
#
# ZVM_LEADER:
# the key <Leader> stands for in the keys of zvm_bindkey (default is \, as
# Vim's mapleader), e.g. ' ' for Space; set it before the keys are bound
# (in zvm_config), as Vim does when a mapping is defined
#
# ZVM_ESCAPE_KEYTIMEOUT:
# the key input timeout for waiting for next key if it is beginning with
# an escape character (default is 0.03 seconds), and this option is just
# available for the NEX readkey engine
#
# ZVM_LINE_INIT_MODE
# the setting for init mode of command line (default is empty), empty will
# keep the last command mode, for the first command line it will be insert
# mode, you can also set it to a specific vi mode to always keep the mode
# for each command line
#
# For example:
#   ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
#   ZVM_LINE_INIT_MODE=$ZVM_MODE_NORMAL
#
# ZVM_LAZY_KEYBINDINGS:
# the setting for lazy keybindings (default is true), and lazy keybindings
# will postpone the keybindings of vicmd and visual keymaps to the first
# time entering normal mode
#
# ZVM_AUTO_COMPILE:
# compile this plugin into zsh-vi-mode.zsh.zwc next to it (default is
# true), in the background once after each update, so it loads several
# times faster: zsh reads the compiled file instead of parsing this one.
# Only where the plugin's directory is writable
#
# ZVM_NORMAL_MODE_CURSOR:
# the prompt cursor in normal mode
#
# ZVM_INSERT_MODE_CURSOR:
# the prompt cursor in insert mode
#
# ZVM_VISUAL_MODE_CURSOR:
# the prompt cursor in visual mode
#
# ZVM_VISUAL_LINE_MODE_CURSOR:
# the prompt cursor in visual line mode
#
# ZVM_VISUAL_BLOCK_MODE_CURSOR:
# the prompt cursor in visual block mode
#
# ZVM_OPPEND_MODE_CURSOR:
# the prompt cursor in operator pending mode
#
# You can change the cursor style by below:
#  ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BLOCK
#
# and the below cursor style are supported:
#  ZVM_CURSOR_USER_DEFAULT
#  ZVM_CURSOR_BLOCK
#  ZVM_CURSOR_UNDERLINE
#  ZVM_CURSOR_BEAM
#  ZVM_CURSOR_BLINKING_BLOCK
#  ZVM_CURSOR_BLINKING_UNDERLINE
#  ZVM_CURSOR_BLINKING_BEAM
#
# ZVM_VI_EDITOR
# the editor to edit your command line (default is $EDITOR)
#
# ZVM_TMPDIR
# the temporary directory (default is $TMPDIR, otherwise it's /tmp)
#
# ZVM_DEBUG
# log each key sequence typed, the widget it ran, who defined it, the
# mode and the time it took, and the extensions set up, to
# ZVM_DEBUG_FILE (default is false)
#
# ZVM_DEBUG_FILE
# the file ZVM_DEBUG logs to (default is $ZVM_TMPDIR/zvm-debug.log)
#
# ZVM_TERM
# the term for handling terminal sequences, it's important for some
# terminal emulators to show cursor properly (default is $TERM)
#
# ZVM_CURSOR_STYLE_ENABLED
# enable the cursor style feature (default is true)
#
# ZVM_SYSTEM_CLIPBOARD_ENABLED
# enable the system clipboard feature (default is false), if you want to enable
# it, you should also set the copy and paste commands below:
#
# ZVM_CLIPBOARD_COPY_CMD
# the command for copying text to system clipboard
#
# ZVM_CLIPBOARD_PASTE_CMD
# the command for pasting text from system clipboard
#
# For example:
# - For macOS, you can set it to `pbcopy` and `pbpaste`
# - For Linux, you can set it to `xclip -selection clipboard` and
#   `xclip -selection clipboard -o`)
# - For Wayland, you can also use `wl-copy` and `wl-paste`, or `waycopy`
#   and `waypaste`
# - For WSL, you can also use `clip.exe`
#
# If you don't set these two commands, the plugin will try to detect them
# automatically for you, in the same order as Neovim: pbcopy, wl-copy,
# waycopy (Wayland), xsel, xclip (X11), lemonade, doitclient, win32yank,
# putclip, clip (WSL, Cygwin), termux-clipboard-set, tmate and tmux (their
# buffer, e.g. on a system without X or Wayland). One set alone
# is kept, and the other detected.
#
# ZVM_CLIPBOARD_USE_OSC52
# use OSC 52 escape sequence for clipboard (default is false), this is useful
# for remote sessions over SSH or when using tmux, it allows copying text to
# the local clipboard without requiring X11 forwarding or other clipboard tools
#
# For example:
#   ZVM_CLIPBOARD_USE_OSC52=true
#
# ZVM_CLIPBOARD_OSC52_TMUX
# auto-detect tmux for OSC 52 wrapping (default is to check TMUX variable),
# you can set this to 'true' to always enable tmux wrapping, or 'false' to
# always disable it
#
# For example:
#   ZVM_CLIPBOARD_OSC52_TMUX=true    # Always use tmux wrapping
#   ZVM_CLIPBOARD_OSC52_TMUX=false   # Never use tmux wrapping
#
# ZVM_OPEN_CMD
# the command for opening URL or file path (e.g. `xdg-open`, `open`, `start`
# and so on)
#
# ZVM_OPEN_URL_CMD
# the command for opening URL (default is $ZVM_OPEN_CMD)
#
# ZVM_OPEN_FILE_CMD
# the command for opening file path (default is $ZVM_OPEN_CMD)
#
# ZVM_VI_MAN_PAGER
# the pager K opens man pages with: a command (with its arguments) or the
# name of a shell function. less, nvim and vim open the page at the option
# under the cursor; a function gets the page, the section, and the option
# patterns (extended regex, Vim regex) to do it itself (default is empty:
# nvim or vim if $MANPAGER or $PAGER is one, else less)
#
# ZVM_VI_INSERT_MAN_BINDKEY
# the key opening the man page in insert mode, as K does in normal mode
# (default is empty: none)
#
# ZVM_EMACS_MAN_BINDKEY
# the key opening the man page in the emacs keymap (default is ^Xk,
# empty for none)
#
# ZVM_DISABLED_EXTENSIONS
# the extensions not to load, by name, or (all) for none of them, to
# find one causing a problem (default is empty)
#
# ZVM_QUIET_CONFLICTS
# don't warn when an extension replaces a key or a : command another
# extension or the user defined (default is false)
#
# ZVM_EXTENSIONS_DIR
# the directory extensions are loaded from: its *.zsh files and its
# <name>/*.plugin.zsh (default is $XDG_CONFIG_HOME/zsh-vi-mode/extensions,
# or ~/.config/zsh-vi-mode/extensions; empty for none)
#
# ZVM_PACKS
# the packs to load, by name: extensions that come with zsh-vi-mode, in
# its packs directory, as Vim's optional packages, e.g. (calc switch);
# one added in a running shell loads at the next prompt (default is
# empty: none)
#

# Avoid sourcing plugin multiple times. Sourced again (e.g. by
# `source ~/.zshrc`), the rest of the .zshrc may have switched to the
# emacs keymap or replaced our zle hooks (oh-my-zsh does both), so take
# them back at the next prompt.
if (( ${+functions[zvm_version]} )); then
  (( ${precmd_functions[(I)zvm_reapply]} )) || precmd_functions+=(zvm_reapply)
  return
fi

# Parse the rest of this file with alias expansion off: aliases defined
# before it, e.g. oh-my-zsh's global G='| grep' and T='| tail', would
# expand in its code. Turned back on before the user's config.
if [[ -o aliases ]]; then
  typeset -g ZVM_RESTORE_ALIASES=true
  setopt no_aliases
fi

# Plugin information
typeset -gr ZVM_NAME='zsh-vi-mode'
typeset -gr ZVM_DESCRIPTION='💻 A better and friendly vi(vim) mode plugin for ZSH.'
typeset -gr ZVM_REPOSITORY='https://github.com/jeffreytse/zsh-vi-mode'
typeset -gr ZVM_VERSION='0.15.0' # x-release-please-version

# The file this plugin is loaded from (for zvm_version and
# zvm_system_report)
typeset -gr ZVM_SOURCE_FILE=${${(%):-%x}:A}
# (and as given, the way $funcfiletrace names it: see zvm_record_definition)
typeset -gr ZVM_SOURCE_TRACE_FILE=${(%):-%x}
# The packs that come with it (see zvm_source_packs)
typeset -gr ZVM_PACKS_DIR=${ZVM_SOURCE_FILE:h}/packs

# Plugin initial status
ZVM_INIT_DONE=false

# Postpone reset prompt (i.e. postpone the widget `reset-prompt`)
# -1 (No postponing)
# >=0 (Postponing, the decimal value stands for calling times of `reset-prompt`)
ZVM_POSTPONE_RESET_PROMPT=-1

# Disable reset prompt (i.e. postpone the widget `reset-prompt`)
ZVM_RESET_PROMPT_DISABLED=false

# Whether a reset-prompt was skipped while it was disabled
ZVM_RESET_PROMPT_SKIPPED=false

# Operator pending mode
ZVM_OPPEND_MODE=false

# Insert mode could be
# `i` (insert)
# `a` (append)
# `I` (insert at the non-blank beginning of current line)
# `A` (append at the end of current line)
ZVM_INSERT_MODE='i'

# The mode could be the below value:
# `n` (normal)
# `i` (insert)
# `v` (visual)
# `vl` (visual-line)
ZVM_MODE=''

# Whether ZVM_MODE was set without running the mode hooks (by zvm_init)
ZVM_MODE_HOOKS_PENDING=false

# The keys typed to invoke this widget, as a literal string
ZVM_KEYS=''

# The region highlight information
ZVM_REGION_HIGHLIGHT=()

# Whether zsh is at least this version, as is-at-least (without loading
# it, which takes a while as zsh starts)
#   zvm_zsh_is_at_least <major> <minor>
function zvm_zsh_is_at_least() {
  local -a v=(${(s:.:)ZSH_VERSION})
  (( v[1] > $1 || v[1] == $1 && ${v[2]%%[^0-9]*} >= $2 ))
}

# Tag for our region_highlight entries, so that we only ever remove
# our own entries and never those of highlighting plugins that happen
# to cover the same range. The memo field needs zsh 5.9 or newer.
ZVM_REGION_HIGHLIGHT_MEMO=
if zvm_zsh_is_at_least 5 9; then
  ZVM_REGION_HIGHLIGHT_MEMO='memo=zsh-vi-mode'
fi

# The zle_highlight `region` entry managed by zsh-vi-mode (empty
# when the user configured the region style themselves)
ZVM_ZLE_HIGHLIGHT_REGION=
ZVM_PUT_HIGHLIGHT_STATE=
# The timer clearing the yank highlight (a file descriptor zle watches)
ZVM_YANK_HIGHLIGHT_FD=

# Default zvm readkey engines
ZVM_READKEY_ENGINE_NEX='nex'
ZVM_READKEY_ENGINE_ZLE='zle'
ZVM_READKEY_ENGINE_DEFAULT=$ZVM_READKEY_ENGINE_NEX

# Default alternative character for escape characters
ZVM_ESCAPE_SPACE='\s'
ZVM_ESCAPE_NEWLINE='^J'

# Default vi modes
ZVM_MODE_LAST=''
ZVM_MODE_NORMAL='n'
ZVM_MODE_INSERT='i'
ZVM_MODE_VISUAL='v'
ZVM_MODE_VISUAL_LINE='vl'
ZVM_MODE_VISUAL_BLOCK='vb'
ZVM_MODE_REPLACE='r'

# Default cursor styles
ZVM_CURSOR_USER_DEFAULT='ud'
ZVM_CURSOR_BLOCK='bl'
ZVM_CURSOR_UNDERLINE='ul'
ZVM_CURSOR_BEAM='be'
ZVM_CURSOR_BLINKING_BLOCK='bbl'
ZVM_CURSOR_BLINKING_UNDERLINE='bul'
ZVM_CURSOR_BLINKING_BEAM='bbe'

# Range handling return values
ZVM_RANGE_HANDLER_RET_OK=0
ZVM_RANGE_HANDLER_RET_CONTINUE=1
ZVM_RANGE_HANDLER_RET_PUSHBACK=2
ZVM_RANGE_HANDLER_RET_CANCEL=3

# Own widgets of keys that also start longer bindings (NEX engine), by
# "<keymap>:<key>"
typeset -gA ZVM_NEX_KEY_WIDGETS

# Keys zvm_bindkey bound to zvm_readkeys_handler (NEX engine), by
# "<keymap>:<key>": "prefix" when the key starts longer bindings, "self"
# when it is bound on its own, empty when no longer bound to it
typeset -gA ZVM_NEX_HANDLER_KEYS

# The count of the insert command (e.g. 3 of 3ia)
ZVM_INSERT_COUNT=1

# Registers: the one named with " for the next command (empty for the
# unnamed register, CUTBUFFER), the one the current command used (so
# that . names it too), how many redraws ago it was named, the unnamed
# register's text when it was named (kept by "_), and their contents
typeset -g ZVM_REGISTER= ZVM_REGISTER_USED= ZVM_REGISTER_SAVED=
typeset -gi ZVM_REGISTER_AGE=0
typeset -gA ZVM_REGISTERS
# The text of the line at its last redraw (for the line_change hooks)
typeset -g ZVM_LINE_LAST=

# Visual block mode: whether the block goes to the end of every line
# (after $), the zle_highlight it replaced (zle draws no block), an insert
# waiting to be done on the other lines of the block when insert mode
# ends, where the cursor goes then, and the texts cut as blocks (a
# register with one of them is put as a block)
typeset -g ZVM_VISUAL_BLOCK_EOL=false ZVM_VISUAL_BLOCK_CUTTING=false
typeset -gi ZVM_VISUAL_BLOCK_CURSOR=-1
typeset -ga ZVM_VISUAL_BLOCK_ZLE_HIGHLIGHT ZVM_VISUAL_BLOCK_INSERT
typeset -ga ZVM_VISUAL_BLOCK_CUTS
# (and where undoing the last change of a block puts the cursor: its top
# left corner, with the text it left, to tell it is the one undone)
typeset -ga ZVM_VISUAL_BLOCK_UNDO

# The last lone Esc read (NEX): when, in which keymap and where the cursor
# was, and the binding of Esc Esc a second one is to run
typeset -gF ZVM_ESCAPE_TIME=0
typeset -g ZVM_ESCAPE_KEYMAP=
typeset -gi ZVM_ESCAPE_CURSOR=0
typeset -ga ZVM_DOUBLE_ESCAPE

# The cursor and line the last ctrl-w of insert mode left, so the next
# one adds to the same kill
typeset -g ZVM_VIINS_KILL_WORD_LAST=

# The command lines run with `:`, and the lines of the last visual
# selection (its '< and '>)
typeset -ga ZVM_EX_HISTORY ZVM_EX_VISUAL

# The user commands of `:` (zvm_define_command): name -> function
typeset -gA ZVM_EX_USER_COMMANDS

# The expression register (=): the function working out its expressions,
# given by an extension (the calc pack), and the expressions read
typeset -g ZVM_EXPRESSION_FUNC=${ZVM_EXPRESSION_FUNC-}
typeset -ga ZVM_EXPRESSION_HISTORY

# The function choosing the directory of `:cd`, given by an extension
# (the jump pack; see zvm_ex_cd)
typeset -g ZVM_CD_FUNC=${ZVM_CD_FUNC-}

# Extensions (see zvm_load_extensions). Set by extensions and the user,
# maybe before this file is sourced (typeset keeps their values):
#   ZVM_EXTENSIONS            "name version setup-function [min-version]"
#   ZVM_DISABLED_EXTENSIONS   the names not to load, or (all)
#   ZVM_PACKS                 the packs to load (see zvm_source_packs)
# and by zvm:
#   ZVM_EXTENSION_STATUS      name -> ok, disabled, failed (...) or
#                             needs zsh-vi-mode >= x.y.z
#   ZVM_EXTENSION_SOURCES     name -> the file its setup function is in
#   ZVM_EXTENSION_TIMES       name -> the milliseconds it took to set up
#                             (or its file to load, in the extensions
#                             directory, if it set itself up then)
#   ZVM_EXTENSION_CURRENT     the extension being set up
#   ZVM_DEFINED_BY            who defined a key ("keymap keys") or a
#                             command (":Name"): owner, file:line, widget or
#                             function, and what it replaced (tab separated)
#   ZVM_CONFLICTS             the keys and commands an extension took from
#                             another extension or the user
typeset -ga ZVM_EXTENSIONS ZVM_DISABLED_EXTENSIONS ZVM_CONFLICTS ZVM_PACKS
typeset -gA ZVM_EXTENSION_STATUS ZVM_EXTENSION_SOURCES ZVM_DEFINED_BY
typeset -gA ZVM_EXTENSION_TIMES
typeset -g ZVM_EXTENSION_CURRENT=
typeset -gi ZVM_EXTENSIONS_DONE=0
zmodload -F zsh/datetime p:EPOCHREALTIME 2>/dev/null

# The last change, for . to do again: the keys of its command (without
# its count), its count, whether it was made in visual mode (a count on
# . doesn't replace one there), and the text its insert mode typed (and
# how many characters it deleted before the cursor first)
typeset -g ZVM_CHANGE_KEYS= ZVM_CHANGE_COUNT= ZVM_CHANGE_VISUAL=false
typeset -g ZVM_CHANGE_TEXT= ZVM_CHANGE_DELETED=0
# Set while the insert mode of the last change is being typed
typeset -g ZVM_CHANGE_INSERT=false ZVM_CHANGE_ENTERS_INSERT=false
# The text before the cursor when insert mode started
typeset -g ZVM_INSERT_START=
# The text (and deletions) for the insert mode of a change . replays
typeset -g ZVM_REPLAY_TEXT= ZVM_REPLAY_DELETED=0
# The keys ending the insert mode of a change . replays (it types keys
# again with zle -U): one types its text, the other leaves insert mode,
# as two widgets so that one u undoes the whole change, as zle merges
# the undo entries of an insert mode when it ends
typeset -g ZVM_REPLAY_INSERT_KEY='^X^_' ZVM_REPLAY_EXIT_KEY='^X^]'
# The same for the copies a count on an insert command asks for (3aX):
# the key typing them before insert mode ends, and how many
typeset -g ZVM_INSERT_COPIES_KEY='^X^^'
typeset -gi ZVM_INSERT_COPIES=0

# Set while the range handler only selects a range (e.g. for ys)
ZVM_RANGE_SELECT_ONLY=false

# URL regex pattern
ZVM_URL_SCHEME='^(http(s)?:\/\/.)?(ftp(s)?:\/\/.)?(file:\/\/.)?(www\.)?'
ZVM_URL_HOST='[-a-zA-Z0-9@:%._\+~#=]{0,255}\.[a-z]{2,6}'
ZVM_URL_PATH='([-a-zA-Z0-9@:%_\+.~#?&\/=]*)$'
ZVM_URL_REGEX="${ZVM_URL_SCHEME}${ZVM_URL_HOST}${ZVM_URL_PATH}"

##########################################
# Initial all default settings

# Default config function
: ${ZVM_CONFIG_FUNC:='zvm_config'}

# Set the readkey engine (default is NEX engine)
: ${ZVM_READKEY_ENGINE:=$ZVM_READKEY_ENGINE_DEFAULT}

# Set key input timeout (default is 0.4 seconds)
: ${ZVM_KEYTIMEOUT:=0.4}
: ${ZVM_LEADER=\\}

# Set the escape key timeout (default is 0.03 seconds)
: ${ZVM_ESCAPE_KEYTIMEOUT:=0.03}

# Don't warn when an extension replaces a key or command (default is false)
: ${ZVM_QUIET_CONFLICTS:=false}

# The extensions directory
: ${ZVM_EXTENSIONS_DIR=${XDG_CONFIG_HOME:-$HOME/.config}/zsh-vi-mode/extensions}

# Set keybindings mode (default is true)
# The lazy keybindings will post the keybindings of vicmd and visual
# keymaps to the first time entering the normal mode
: ${ZVM_LAZY_KEYBINDINGS:=true}
: ${ZVM_AUTO_COMPILE:=true}

# All keybindings for lazy loading
if $ZVM_LAZY_KEYBINDINGS; then
  ZVM_LAZY_KEYBINDINGS_LIST=()
fi

# Set the cursor style in different vi modes, the value you could use
# the predefined value, such as $ZVM_CURSOR_BLOCK, $ZVM_CURSOR_BEAM,
# $ZVM_CURSOR_BLINKING_BLOCK and so on.
: ${ZVM_INSERT_MODE_CURSOR:=$ZVM_CURSOR_BEAM}
: ${ZVM_NORMAL_MODE_CURSOR:=$ZVM_CURSOR_BLOCK}
: ${ZVM_VISUAL_MODE_CURSOR:=$ZVM_CURSOR_BLOCK}
: ${ZVM_VISUAL_LINE_MODE_CURSOR:=$ZVM_CURSOR_BLOCK}
: ${ZVM_VISUAL_BLOCK_MODE_CURSOR:=$ZVM_CURSOR_BLOCK}

# Operator pending mode cursor style (default is underscore)
: ${ZVM_OPPEND_MODE_CURSOR:=$ZVM_CURSOR_UNDERLINE}

# Set the vi escape key (default is ^[ => <ESC>); the one of each mode
# defaults to it after the config function (see the end of this file)
: ${ZVM_VI_ESCAPE_BINDKEY:=^[}

# Set the line init mode (empty will keep the last mode)
# you can also set it to others, such as $ZVM_MODE_INSERT.
: ${ZVM_LINE_INIT_MODE:=$ZVM_MODE_LAST}

: ${ZVM_VI_INSERT_MODE_LEGACY_UNDO:=false}
: ${ZVM_VI_WORD_CHARS:=[:alnum:]_}
: ${ZVM_NRFORMATS=bin,hex}
: ${ZVM_VI_SURROUND_BINDKEY:=classic}
: ${ZVM_VI_SURROUND_PREFIX:=s}
# / ? n N in normal and visual mode search the command line, as in Vim,
# instead of the history (zsh's default; ctrl-r and ctrl-s still do)
: ${ZVM_VI_SEARCH_IN_BUFFER:=false}
: ${ZVM_VI_HIGHLIGHT_ENABLED:=true}
: ${ZVM_VI_HIGHLIGHT_BACKGROUND:=#4e4e4e}
: ${ZVM_VI_HIGHLIGHT_FOREGROUND=}
: ${ZVM_VI_HIGHLIGHT_EXTRASTYLE:=default}
: ${ZVM_VI_HIGHLIGHT_YANK_DURATION:=0}
: ${ZVM_VI_EDITOR:=${EDITOR:-vim}}
: ${ZVM_TMPDIR:=${TMPDIR:-/tmp}}

# Debugging (see zvm_debug_log)
: ${ZVM_DEBUG:=false}
: ${ZVM_DEBUG_FILE:=${ZVM_TMPDIR%/}/zvm-debug.log}

# Set the term for handling terminal sequences, it's important for some
# terminal emulators to show cursor properly (default is $TERM)
: ${ZVM_TERM:=${TERM:-xterm-256color}}

# Enable the cursor style feature
: ${ZVM_CURSOR_STYLE_ENABLED:=true}

# Enable system clipboard feature
: ${ZVM_SYSTEM_CLIPBOARD_ENABLED:=false}
: ${ZVM_CLIPBOARD_COPY_CMD:=}
: ${ZVM_CLIPBOARD_PASTE_CMD:=}
# Use OSC 52 escape sequence for clipboard (useful for SSH/TMUX)
: ${ZVM_CLIPBOARD_USE_OSC52:=false}
# Auto-detect tmux for OSC 52 wrapping (default is to check TMUX variable)
: ${ZVM_CLIPBOARD_OSC52_TMUX:=}

# Open URL or file path feature
: ${ZVM_OPEN_CMD:=}
: ${ZVM_OPEN_URL_CMD:=${ZVM_OPEN_CMD:-}}
: ${ZVM_OPEN_FILE_CMD:=${ZVM_OPEN_CMD:-}}

# Man page feature (K)
: ${ZVM_VI_MAN_PAGER:=}
: ${ZVM_VI_INSERT_MAN_BINDKEY:=}
: ${ZVM_EMACS_MAN_BINDKEY=^Xk}

# All the extra commands
commands_array_names=(
  zvm_before_init_commands
  zvm_after_init_commands
  zvm_before_select_vi_mode_commands
  zvm_after_select_vi_mode_commands
  zvm_before_lazy_keybindings_commands
  zvm_after_lazy_keybindings_commands
)
for commands_array_name in $commands_array_names; do
  # Ensure commands set to an empty array, if not already set.
  if [[ -z "${(P)commands_array_name}" ]]; then
    typeset -g -a $commands_array_name
  fi
done

# All the handlers for switching keyword
# (numbers only, as Vim and Neovim; the switch pack adds words such as
# true/false, &&/||, weekdays and months)
zvm_switch_keyword_handlers=(
  zvm_switch_number
)

# History for switching keyword
zvm_switch_keyword_history=()

# Display version information
function zvm_version() {
  # The commit of this plugin's own checkout (e.g. a plugin manager's
  # clone), not of the repository the shell happens to be in
  local git_info= dir=${ZVM_SOURCE_FILE:h}
  if [[ -e $dir/.git ]] && zvm_exist_command git; then
    git_info=$(git -C $dir show -s --format="(%h, %ci)" 2>/dev/null)
  fi
  echo -e "$ZVM_NAME $ZVM_VERSION $git_info"
  echo -e "\e[4m$ZVM_REPOSITORY\e[0m"
  echo -e "$ZVM_DESCRIPTION"
}

# The widget wrapper: zvm_widget_wrapper <raw function> <zvm's function>
# <true when zvm's function calls the raw one itself> <true to run zvm's
# function first> [args...]
function zvm_widget_wrapper() {
  local rawfunc=$1;
  local func=$2;
  local called=$3;
  local first=$4;
  local -i retval=0
  if $first; then
    $func "${@:5}"
    retval=$?
    if ! $called; then
      $rawfunc "${@:5}"
      [[ $retval -eq 0 ]] && retval=$?
    fi
    return $retval
  fi
  if ! $called; then
    $rawfunc "${@:5}"
    retval=$?
  fi
  $func "${@:5}"
  [[ $retval -eq 0 ]] && retval=$?
  return $retval
}

# Define a command of `:` (Ex command), as Vim's :command. The name starts
# with an uppercase letter, so it never clashes with a built-in command.
# The function runs as part of the widget (it can change BUFFER and
# CURSOR, and show a message with zle -M) and gets:
#   $@                         the arguments, split as the shell does
#   ZVM_EX_ARGS                the arguments as typed
#   ZVM_EX_LINE1, ZVM_EX_LINE2 the range, line numbers from 1 (the
#                              current line when none is given)
#   ZVM_EX_RANGED              1 when a range was given
#   ZVM_EX_BANG                true for :Name!, else false
function zvm_define_command() {
  setopt localoptions extendedglob
  if [[ $# -ne 2 || $1 != [[:upper:]][[:alnum:]]# || -z $2 ]]; then
    print -u2 "zvm_define_command: usage: zvm_define_command <Name> <function>" \
      "(the name starts with an uppercase letter, then letters and digits)"
    return 1
  fi
  zvm_record_definition ":$1" $2
  ZVM_EX_USER_COMMANDS[$1]=$2
}

# Run a command in the background, without blocking the line editor (a
# slow tool, an AI one...), then call back with what it printed:
#   zvm_async [-n <name>] <callback> <command> [args...]
# The command (maybe a function) runs in a subshell, its input from
# /dev/null and its errors discarded. Once it ends, the callback function
# runs as a widget, with the command's output (without its trailing
# newlines) in REPLY and its exit status as $1: it can change BUFFER and
# CURSOR (one change, which one u undoes) or show a message (zle -M).
# Put a result in the line for the user to run, never run it for them.
# One job of each name at a time, and one without a name: starting
# another one of the same name, zvm_async_cancel [name], or the line
# ending (Enter, Ctrl-C: at the latest when the next line starts; all of
# them then) cancels it, with its processes, and its callback isn't
# called. Jobs of other names go on: an extension names its own.
#
# The jobs, by ":" and their name (":" alone without one): the file
# descriptor of their output, their PID and their callback; and the job
# of each file descriptor. ZVM_ASYNC_PID is the PID of the job started
# last.
typeset -gA ZVM_ASYNC_FDS=() ZVM_ASYNC_PIDS=() ZVM_ASYNC_CALLBACKS=()
typeset -gA ZVM_ASYNC_JOBS=()
typeset -g ZVM_ASYNC_PID=
function zvm_async() {
  local name=
  if [[ $1 == -n ]]; then
    name=$2
    shift 2
  fi
  if (( $# < 2 )); then
    print -u2 -r -- "usage: zvm_async [-n <name>] <callback> <command> [args...]"
    return 2
  fi
  local job=:$name fd=
  zvm_async_cancel_job $job
  ZVM_ASYNC_CALLBACKS[$job]=$1
  shift
  zmodload -F zsh/system p:sysparams 2>/dev/null
  # Not a job of its own (MONITOR): its own process group could take the
  # terminal for a moment, and a Ctrl-C then would go to it instead of
  # the shell, which would neither abandon the line nor cancel the job
  setopt localoptions nomonitor
  # (it tells its PID first, to be cancelled; then the status and the
  # output, at once when the command ends)
  exec {fd}< <(
    # Cancelled (TERM), it ends its processes itself, those started after
    # the cancel found them too, and at once, not after its command
    setopt trapsasync
    trap 'zvm_async_kill_children; exit 143' TERM
    print -r -- ${sysparams[pid]:-0}
    local out
    out=$("$@" </dev/null 2>/dev/null)
    print -rn -- "$?"$'\n'"$out"
  )
  read -r ZVM_ASYNC_PID <&$fd
  ZVM_ASYNC_FDS[$job]=$fd ZVM_ASYNC_PIDS[$job]=$ZVM_ASYNC_PID
  ZVM_ASYNC_JOBS[$fd]=$job
  (( ${+widgets[zvm_async_done]} )) || zle -N zvm_async_done
  zle -F -w $fd zvm_async_done
  zvm_debug_log "async: started ${name:+$name: }$* (fd $fd, pid $ZVM_ASYNC_PID)"
}

# The end of a zvm_async job (a widget zle runs when its output comes)
function zvm_async_done() {
  local fd=$1 data= job=${ZVM_ASYNC_JOBS[$1]}
  local callback=${ZVM_ASYNC_CALLBACKS[$job]}
  zle -F $fd
  # (to the end: the job writes it all at once)
  read -r -d '' -u $fd data
  zvm_debug_log "async: done (fd $fd${2:+, $2}, ${#data} bytes)"
  exec {fd}<&-
  [[ -n $job ]] && zvm_async_forget $job
  # Nothing: the job was killed
  [[ -n $data && -n $callback ]] || return 0
  local -i status_=${data%%$'\n'*}
  local REPLY=${data#*$'\n'}
  [[ $data == *$'\n'* ]] || REPLY=
  $callback $status_
  zle -R
}

# Cancel the zvm_async job of a name, or the one without a name, if any:
# its callback won't be called
function zvm_async_cancel() {
  zvm_async_cancel_job ":$1"
}

# Cancel every zvm_async job (when the line ends)
function zvm_async_cancel_all() {
  local job
  for job in ${(k)ZVM_ASYNC_FDS}; do zvm_async_cancel_job $job; done
}

# Forget a job that is over
function zvm_async_forget() {
  local fd=${ZVM_ASYNC_FDS[$1]}
  [[ -n $fd ]] && unset "ZVM_ASYNC_JOBS[$fd]"
  unset "ZVM_ASYNC_FDS[$1]" "ZVM_ASYNC_PIDS[$1]" "ZVM_ASYNC_CALLBACKS[$1]"
}

# Cancel a job (by ":" and its name), with its processes
function zvm_async_cancel_job() {
  local job=$1
  local fd=${ZVM_ASYNC_FDS[$job]} pid=${ZVM_ASYNC_PIDS[$job]}
  [[ -n $fd ]] || return 0
  zvm_async_forget $job
  zvm_debug_log "async: cancelled ${job#:} (fd $fd, pid $pid)"
  if (( pid )); then
    if zvm_zsh_is_at_least 5 7; then
      # Its subshell only, which kills what it started itself (its TERM
      # trap): finding those here (pgrep, some 35 ms a call on macOS)
      # would hold up each key of a line that cancels a job as it changes
      kill -TERM $pid 2>/dev/null ||
        ${commands[kill]:-kill} -TERM $pid 2>/dev/null
      zvm_debug_log "async: killed $pid"
    else
      # Older zsh runs the subshell's trap only when the command it waits
      # for ends: its processes, the command's own too, found here by
      # their parents (the job has no process group of its own)
      local -a reply=()
      zvm_async_processes $pid
      # By the kill program: zsh 5.3's builtin doesn't reach them
      local kill=${commands[kill]:-kill}
      $kill -TERM $reply 2>/dev/null || kill -TERM $reply 2>/dev/null
      zvm_debug_log "async: killed $reply"
    fi
  fi
  zle -F $fd 2>/dev/null
  exec {fd}<&-
}

# Kill the processes this (sub)shell started (see zvm_async)
function zvm_async_kill_children() {
  local -a reply=()
  zvm_async_processes ${sysparams[pid]:-0}
  reply=(${reply[1,-2]})
  (( $#reply )) || return 0
  local kill=${commands[kill]:-kill}
  $kill -TERM $reply 2>/dev/null || kill -TERM $reply 2>/dev/null
}

# A process and the processes it started, theirs first, in reply
function zvm_async_processes() {
  local child
  if (( ${+commands[pgrep]} )); then
    for child in ${(f)"$(pgrep -P $1 2>/dev/null)"}; do
      zvm_async_processes $child
    done
  fi
  reply+=($1)
}

# Define widget function
function zvm_define_widget() {
  local widget=$1
  local func=$2 || $1
  # The existing widget, without a subshell (zvm_init defines dozens of
  # widgets): "user:<function>" for one defined with zle -N
  local current=${widgets[$widget]}

  # Join add-zle-hook-widget's dispatcher rather than wrap it: a wrapper that
  # calls azhw:<hook> loops once the dispatcher lists that wrapper.
  if [[ $current == "user:azhw:${widget}" ]]; then
    add-zle-hook-widget $widget $func
    return
  fi

  # Wrap another function bound to the widget, so it still runs. That
  # includes one with the widget's own name, as Oh My Zsh's
  # `zle-line-init() { echoti smkx }; zle -N zle-line-init`, which puts the
  # terminal in the keypad mode its arrow key bindings are for (#266).
  # Only our own function (the widget defined again) isn't wrapped.
  if [[ $current == user:* && ${current#user:} != ${func:-$widget} ]]; then
    local rawfunc=${current#user:}
    local wrapper="zvm_${widget}-wrapper"

    # To avoid double calling, we need to check if the raw function
    # has been called already in the custom widget function
    local called=false
    [[ ${functions[$func]} == *"\$rawfunc"* ]] && { called=true }

    # (zle-line-init: zvm's part first, so the line starts in its mode
    # even when the other one edits the whole line itself, as transient
    # prompts do with recursive-edit)
    local first=false
    [[ $widget == zle-line-init ]] && first=true

    eval "$wrapper() { zvm_widget_wrapper $rawfunc $func $called $first \"\$@\" }"
    func=$wrapper
  fi

  zle -N $widget $func
}

# Get the keys typed to invoke this widget, as a literal string
function zvm_keys() {
  local REPLY
  zvm_current_keys
  echo $REPLY
}

# The same as zvm_keys, in REPLY (no subshell to read it from)
function zvm_current_keys() {
  local keys=${ZVM_KEYS:-$KEYS}

  # Append the prefix of keys if it is visual or visual-line mode
  case "${ZVM_MODE}" in
    $ZVM_MODE_VISUAL)
      if [[ "$keys" != v* ]]; then
        keys="v${keys}"
      fi
      ;;
    $ZVM_MODE_VISUAL_LINE)
      if [[ "$keys" != V* ]]; then
        keys="V${keys}"
      fi
      ;;
  esac

  # Escape the newline and space characters, otherwise, we can't
  # get the output from subshell correctly.
  keys=${keys//$'\n'/$ZVM_ESCAPE_NEWLINE}
  keys=${keys// /$ZVM_ESCAPE_SPACE}

  REPLY=$keys
}

# Run bindkey with the arguments and put its output in REPLY. A command
# substitution forks, too slow for keys typed (or pasted) fast, so the
# output goes through a file of this shell's own, made once. It's kept
# open (close-on-exec, so commands don't get it) and read back with
# zsh/system, as writing it then reading it with $(<file) takes about 1ms.
# It's made by zsh/system too (a new file only it can read), as mktemp
# would fork as well; mktemp is left for when zsh/system can't. bindkey's
# errors go to /dev/null, kept open too, as opening it on each call takes
# longer than bindkey itself
typeset -g ZVM_BINDKEY_FILE=
typeset -gi ZVM_BINDKEY_FD=0 ZVM_NULL_FD=0
function zvm_bindkey_output() {
  if [[ -z $ZVM_BINDKEY_FILE ]]; then
    ZVM_BINDKEY_FILE=-
    local file= i=
    if zmodload -F zsh/system b:sysopen b:sysread b:sysseek f:systell 2>/dev/null; then
      for i in {1..10}; do
        file=${ZVM_TMPDIR%/}/zvm-bindkey.$$.$RANDOM
        if sysopen -rw -o cloexec,creat,excl -m 600 -u ZVM_BINDKEY_FD \
          $file 2>/dev/null; then
          ZVM_BINDKEY_FILE=$file
          sysopen -w -o cloexec -u ZVM_NULL_FD /dev/null 2>/dev/null ||
            ZVM_NULL_FD=0
          break
        fi
      done
    fi
    if [[ $ZVM_BINDKEY_FILE == - ]] &&
      file=$(mktemp "${ZVM_TMPDIR%/}/zvm-bindkey.XXXXXX" 2>/dev/null); then
      ZVM_BINDKEY_FILE=$file
      ZVM_BINDKEY_FD=0
    fi
    if [[ $ZVM_BINDKEY_FILE != - ]]; then
      typeset -ga zshexit_functions
      zshexit_functions+=(zvm_remove_bindkey_file)
    fi
  fi
  if (( ZVM_BINDKEY_FD )); then
    sysseek -u $ZVM_BINDKEY_FD 0
    if (( ZVM_NULL_FD )); then
      bindkey "$@" >&$ZVM_BINDKEY_FD 2>&$ZVM_NULL_FD
    else
      bindkey "$@" >&$ZVM_BINDKEY_FD 2>/dev/null
    fi
    # (what is left after it from a longer output before isn't read)
    local -i n=$(( systell(ZVM_BINDKEY_FD) ))
    sysseek -u $ZVM_BINDKEY_FD 0
    REPLY=
    (( n )) && sysread -s $n -i $ZVM_BINDKEY_FD REPLY
    REPLY=${REPLY%$'\n'}
  elif [[ $ZVM_BINDKEY_FILE != - ]] &&
    bindkey "$@" >| $ZVM_BINDKEY_FILE 2>/dev/null; then
    REPLY=$(<$ZVM_BINDKEY_FILE)
  else
    REPLY=$(bindkey "$@" 2>/dev/null)
  fi
}

function zvm_remove_bindkey_file() {
  [[ -f $ZVM_BINDKEY_FILE ]] && command rm -f -- $ZVM_BINDKEY_FILE
}

# Find the widget the keys are bound to: retval=(keys widget), and in
# prefix mode the longer bindings starting with the keys after it
# (retval=(keys widget keys widget ...)). The keys are the characters
# typed, here and in what comes back: no notation
function zvm_find_bindkey_widget() {
  local keymap=$1
  local keys=$2
  local prefix_mode=${3:-false}
  # (prefix mode) the widget the keys are bound to when the caller knows
  # it, which saves asking bindkey
  local own=$4
  local REPLY
  retval=()

  # The keys in bindkey's notation, where only \ and ^ are special
  local spec=${keys//\\/\\\\}
  spec=${spec//\^/\\^}

  # Each line bindkey lists is "keys" widget, the keys in its notation
  # quoted as in a double-quoted string: unquote, then turn the notation
  # (^X, \M-x, \\...) into the characters. A macro (bindkey -s, as zsh's
  # own guu: gugu) is "keys" "string": its string stays quoted, which
  # tells it from a widget
  local line= k= lines=
  local -a words
  if $prefix_mode; then
    # The binding of the keys and the longer ones starting with them
    # (bindkey -p leaves out the keys' own)
    if [[ -n $own ]]; then
      retval=("$keys" $own)
    else
      zvm_bindkey_output -M ${keymap} -- "$spec"
      [[ $REPLY == *' undefined-key' ]] || lines=$REPLY
    fi
    zvm_bindkey_output -M ${keymap} -p -- "$spec"
    lines+=$'\n'$REPLY
  else
    zvm_bindkey_output -M ${keymap} -- "$spec"
    [[ $REPLY == *' undefined-key' ]] && return
    lines=$REPLY
  fi

  # The keys taken as plain characters (a substitution isn't a pattern
  # without ~, and ${~${(b)...}} nested doesn't match either)
  local start=${(b)keys}
  for line in ${(f)lines}; do
    [[ $line == \"* ]] || continue
    words=(${(z)line})
    k=${(g:ce:)${(Q)words[1]}}
    [[ $k == ${~start}* ]] || continue
    retval+=("$k" "${words[2]}")
  done
}

# Whether the keys are a whole escape sequence: Esc then a CSI (Esc [,
# parameters, a final character), an SS3 (Esc O and a character) or one
# character (an alt-chord), after any more Escs (alt with a sequence).
# The keys after it (e.g. a paste's text) aren't part of it (#353)
function zvm_escape_sequence_complete() {
  local seq=$1
  while [[ $seq == $'\e\e'* ]]; do seq=${seq:1}; done
  case $seq in
    $'\e'|$'\e['|$'\eO'|$'\e[[') return 1;;
    # (the Linux console's F1-F5: Esc [ [ and a letter)
    $'\e[['?) return 0;;
    $'\e['*) [[ ${seq: -1} == [@-~] ]];;
    *) return 0;;
  esac
}

# Whether the keys are a whole key code a terminal sends for a key (not
# an alt-chord, Esc and a key): a CSI (Esc [, parameters, a final
# character, as for alt-left: Esc [ 1 ; 3 D), the Linux console's F1-F5
# (Esc [ [ and a letter) or an SS3 (Esc O and a capital letter, as for F1)
function zvm_is_key_code() {
  setopt localoptions extendedglob
  local csi=$'\e\\[[0-9:;<=>?]#[ -/]#[@-~]'
  [[ $1 == ${~csi} || $1 == $'\e[['[A-Za-z] || $1 == $'\eO'[A-Z] ]]
}

# A key code nothing is bound to (e.g. alt-left or ctrl-left, when not
# bound) does nothing, rather than run as Esc and the keys after it,
# which in normal mode would be commands (Esc [ 1 ; 3 D: D deletes to
# the end of the line; #288). With the NEX engine zvm_readkeys runs it
# for such a key code; with the ZLE engine it is bound to Esc [ and Esc
# O, the start of every one, and reads the rest: what isn't a key code
# (Esc typed before [ or O) runs as Esc and the keys after it.
function zvm_key_code() {
  local keys=${ZVM_KEYS:-$KEYS} k widget
  while ! zvm_escape_sequence_complete "$keys"; do
    read -t $ZVM_ESCAPE_KEYTIMEOUT -k 1 k || break
    keys+=$k
  done
  zvm_is_key_code "$keys" && return 0
  zle -U -- "${keys:1}"
  local -a words
  zvm_bindkey_output -M $KEYMAP -- $'\e'
  words=(${(z)REPLY})
  widget=${words[-1]}
  [[ -n $widget && $widget != (undefined-key|zvm_key_code) ]] && zle $widget
  return 0
}

# A lone Esc doesn't wait for more keys (see zvm_readkeys), so a binding
# of Esc Esc (e.g. oh-my-zsh's sudo plugin) would only run for two Escs
# arriving at once. As zle and Vim do after waiting for it, an Esc within
# ZVM_KEYTIMEOUT of another one (from when that one was handled) runs the
# binding of Esc Esc in the keymap of the first one, without making any
# Esc wait (#334): it is kept in ZVM_DOUBLE_ESCAPE for zvm_double_escape
# to run.
#   zvm_double_escape_binding <keymap of this Esc>
function zvm_double_escape_binding() {
  local -F now=${EPOCHREALTIME:-0} last=$ZVM_ESCAPE_TIME
  local keymap=$ZVM_ESCAPE_KEYMAP widget=
  local -i cursor=$ZVM_ESCAPE_CURSOR
  ZVM_ESCAPE_TIME=$now ZVM_ESCAPE_KEYMAP=$1 ZVM_ESCAPE_CURSOR=$CURSOR
  (( now > 0 && now - last <= ZVM_KEYTIMEOUT )) || return 1
  local -a retval
  zvm_find_bindkey_widget $keymap $'\e\e'
  [[ ${retval[1]} == $'\e\e' ]] || return 1
  widget=${retval[2]}
  [[ $widget == zvm_readkeys_handler ]] &&
    widget=${ZVM_NEX_KEY_WIDGETS[$keymap:$'\e\e']}
  [[ -n $widget && $widget != (undefined-key|zvm_default_handler) ]] ||
    return 1
  # (a third Esc starts again)
  ZVM_ESCAPE_TIME=0
  ZVM_DOUBLE_ESCAPE=($keymap $widget $cursor)
}

# Run the binding of Esc Esc (see zvm_double_escape_binding): back in
# insert mode, where the first Esc was, when it was typed there
function zvm_double_escape() {
  local keymap=${ZVM_DOUBLE_ESCAPE[1]} widget=${ZVM_DOUBLE_ESCAPE[2]}
  local -i cursor=${ZVM_DOUBLE_ESCAPE[3]}
  ZVM_DOUBLE_ESCAPE=()
  [[ -n $widget ]] || return 1
  if [[ $keymap == viins && $ZVM_MODE != $ZVM_MODE_INSERT ]]; then
    zvm_select_vi_mode $ZVM_MODE_INSERT
    CURSOR=$cursor
  fi
  zle $widget
}

# Read keys for retrieving widget
function zvm_readkeys() {
  local keymap=$1
  local key=$2
  [[ -n $key ]] || { zvm_current_keys; key=$REPLY }
  local keys=
  local widget=
  local -a result=()
  # The length of the keys when they last matched a binding fully, and
  # whether that binding runs a widget of its own (a mapping in Vim's
  # terms) rather than zvm's handling of the keys (e.g. c of ci", which
  # waits for the rest, as an operator does in Vim)
  local -i matched=0
  local mapped=false

  while :; do
    # Keep reading key for escape character, to the end of the escape
    # sequence: keys typed (or pasted) right after it aren't part of it
    if [[ "$key" == $'\e' ]]; then
      while ! zvm_escape_sequence_complete "$key"; do
        local k=
        read -t $ZVM_ESCAPE_KEYTIMEOUT -k 1 k || break
        key="${key}${k}"
      done
    fi

    keys="${keys}${key}"

    # A lone escape never waits for more keys: escape sequences
    # and alt-chords arrive within ZVM_ESCAPE_KEYTIMEOUT and have
    # already been read above, so waiting any longer would only
    # delay leaving insert mode (see #111). Only its exact binding
    # matters, so skip the prefix scan as well.
    if [[ "${keys}" == $'\e' ]]; then
      if zvm_double_escape_binding $keymap; then
        key=; widget=zvm_double_escape
        break
      fi
      zvm_find_bindkey_widget $keymap "$keys"
      key=; widget=${retval[2]}
      break
    fi

    # Find out widgets that match these keys. After the first key,
    # pick them from the ones that matched the keys before, which include
    # every longer binding, rather than asking bindkey again
    if (( $#result )); then
      local -a narrowed=()
      local -i j
      local start=${(b)keys}
      for ((j=1; j<$#result; j+=2)); do
        [[ ${result[j]} == ${~start}* ]] &&
          narrowed+=("${result[j]}" ${result[j+1]})
      done
      result=("${narrowed[@]}")
    else
      # The key that ran the handler in the current keymap is bound to it
      local own=
      [[ $keys == "$KEYS" && $keymap == "$KEYMAP" ]] && own=zvm_readkeys_handler
      zvm_find_bindkey_widget $keymap "$keys" true $own
      result=("${retval[@]}")
    fi

    # No binding starts with the keys: the last key isn't part of one.
    # A terminal's key code that came alone does nothing (see
    # zvm_key_code)
    if (( ! $#result )); then
      if [[ $keys == "$key" ]] && zvm_is_key_code "$keys"; then
        key=; widget=zvm_key_code
      fi
      break
    fi

    key=
    if [[ ${result[1]} == "$keys" ]]; then
      # The keys are bound: keep it as the widget to run
      widget=${result[2]}
      matched=$#keys
      mapped=true
      if [[ $widget == zvm_readkeys_handler ]]; then
        case ${ZVM_NEX_KEY_WIDGETS[$keymap:$keys]} in
          ''|zvm_default_handler) mapped=false;;
        esac
      fi
      # Nothing longer is bound
      (( $#result == 2 )) && break
      if $mapped || [[ $keymap == viins ]]; then
        # Wait for a longer binding, at most ZVM_KEYTIMEOUT (in insert
        # mode the keys are text: j of a jj escape)
        read -t $ZVM_KEYTIMEOUT -k 1 key || break
      else
        # Keys of zvm's own that are not a command yet (g of gu, d of
        # dw, i of a visual iw): wait for the next key, as Vim does, with
        # no time out (else g, then u after a pause, is an undo)
        [[ $keymap == vicmd && $keys == [cdy] ]] && zvm_enter_oppend_mode
        read -k 1 key
      fi
    elif $mapped; then
      # The keys only start longer bindings: wait for the rest at most
      # ZVM_KEYTIMEOUT, as Vim does for a mapping, then run the binding
      # matched last (the keys after it are typed again)
      read -t $ZVM_KEYTIMEOUT -k 1 key || break
    elif [[ $keys == $'\e'* ]] && ! zvm_escape_sequence_complete "$keys"; then
      # Esc read with keys that only start escape sequences (e.g. Esc [
      # of alt-[, or of Esc and [ read together on a busy machine): Esc
      # and those keys, as when no binding starts with them, not keys
      # to wait for the rest of
      break
    elif [[ $keys == $'\e'* ]]; then
      # A whole key (e.g. F2, Esc O Q) that only starts longer bindings
      # (e.g. <F2><F2>): wait for the next key at most ZVM_KEYTIMEOUT,
      # as for a mapping (#18). A terminal's key code alone does nothing
      # (see zvm_key_code), also when another key follows it
      if (( matched == 0 )) && zvm_is_key_code "$keys"; then
        widget=zvm_key_code matched=$#keys mapped=true
      fi
      read -t $ZVM_KEYTIMEOUT -k 1 key || break
    else
      # The rest of an operator (e.g. ci then "): wait for it
      zvm_enter_oppend_mode
      read -k 1 key
    fi
  done

  # Exit operator pending mode
  if $ZVM_OPPEND_MODE; then
    zvm_exit_oppend_mode
  fi

  # The keys the widget runs for, and the keys after them, to be typed
  # again: a mapping runs for the keys it matched, the rest of zvm's
  # handling gets all but the last key (which isn't part of a binding)
  if $mapped && (( matched < $#keys )); then
    retval=("${keys:0:$matched}" "$widget" "${keys:$matched}")
  elif [[ -z "$key" ]]; then
    retval=("${keys}" "$widget")
  else
    retval=("${keys:0:-$#key}" "$widget" "$key")
  fi
  # Quoted, as the keys may hold spaces, but without the empty parts,
  # which move the rest up: no keys bound and no widget (e.g. Esc read
  # with a key typed right after it, as one escape sequence) leave the
  # keys to the default handler
  retval=("${(@)retval:#}")
}

# The bindings other plugins or the user made, to be kept over zvm's
# own defaults: zvm_save_user_bindings <from keymap> [to keymap] appends
# them to reply as "<to keymap> <key> <widget>" or "<to keymap> -s <key>
# <text>" (quoted). Only widgets defined with zle -N, not zvm's own nor
# zle's builtins (also when another plugin, e.g. zsh-autosuggestions,
# wraps one: a builtin has a .name copy), and not Esc alone. In the emacs
# keymap, also a builtin bound since zvm was sourced (see
# ZVM_EMACS_KEYMAP_AT_LOAD), as `bindkey '^w' forward-word` after it.
function zvm_save_user_bindings() {
  local from=$1 to=${2:-$1} line w REPLY
  local -a words
  local -A at_load
  if [[ $from == emacs && -n $ZVM_EMACS_KEYMAP_AT_LOAD ]]; then
    zvm_bindkey_output -L -M $ZVM_EMACS_KEYMAP_AT_LOAD
    # (as the emacs keymap lists them)
    for line in "${(@f)REPLY}"; do
      at_load[${line/#bindkey -M $ZVM_EMACS_KEYMAP_AT_LOAD /bindkey -M emacs }]=1
    done
  fi
  zvm_bindkey_output -L -M $from
  for line in ${(f)REPLY}; do
    if [[ $line == 'bindkey -s '* ]]; then
      words=(${(z)line})
      reply+=("$to -s ${words[-2]} ${words[-1]}")
      continue
    fi
    [[ $line == 'bindkey -R '* ]] && continue
    w=${line##* }
    [[ $w == zvm_* || ${widgets[$w]} == undefined-key ]] && continue
    if (( ! $#at_load || ${+at_load[$line]} )); then
      [[ ${widgets[$w]} != user:* ]] && continue
      (( ${+widgets[.$w]} )) && continue
    fi
    words=(${(z)line})
    [[ ${(Q)words[-2]} == '^[' ]] && continue
    reply+=("$to ${words[-2]} $w")
  done
}

# Bind again what zvm_save_user_bindings saved (in reply)
function zvm_restore_user_bindings() {
  local r
  local -a words
  for r in "${reply[@]}"; do
    words=(${(z)r})
    if [[ ${words[2]} == -s ]]; then
      bindkey -M ${words[1]} -s -- "${(Q)words[3]}" "${(Q)words[4]}"
    else
      zvm_bindkey ${words[1]} "${(Q)words[2]}" ${words[3]}
    fi
  done
}

# Add key bindings
function zvm_bindkey() {
  local keymap=$1
  local keys=$2
  local widget=$3
  local params=$4
  local key=

  # We should bind keys with an existing widget
  [[ -z $widget ]] && return

  # <Leader> is ZVM_LEADER, now (as Vim's mapleader, when a mapping is
  # defined), in bindkey's notation (where \ and ^ are special)
  # (any case: <leader> too, as in Vim)
  if [[ $keys == *'<'[Ll][Ee][Aa][Dd][Ee][Rr]'>'* ]]; then
    local leader=${ZVM_LEADER//'\'/'\\'}
    leader=${leader//'^'/'\^'}
    keys=${keys//'<'[Ll][Ee][Aa][Dd][Ee][Rr]'>'/$leader}
  fi

  # Who binds it, for zvm_whence: an extension or the user, not zvm
  # itself (one test for each of zvm's own hundreds of bindings)
  if [[ -n $ZVM_EXTENSION_CURRENT ||
    ${funcfiletrace[1]%:*} != $ZVM_SOURCE_TRACE_FILE ]] ||
    (( ${+_zvm_hook} )); then
    local REPLY
    zvm_key_bytes "$keys"
    zvm_record_definition "$keymap $REPLY" "$widget${params:+ $params}"
  fi

  # If lazy keybindings is enabled, we need to add to the lazy list
  if [[ ${ZVM_LAZY_KEYBINDINGS_LIST+x} && ${keymap} != viins ]]; then
    # (in single quotes for the eval that binds them: the keys as given,
    # a \ or $ in them too, and no alias expanded, e.g. a global alias P)
    ZVM_LAZY_KEYBINDINGS_LIST+=(
      "${(qq)keymap} ${(qq)keys} ${(qq)widget} ${(qq)params}"
    )
    return
  fi

  # What a recorded binding replaces, when it is bound
  (( $#ZVM_DEFINED_BY )) && zvm_record_replaced $keymap "$keys" \
    "$widget${params:+ $params}"

  # Handle the keybinding of NEX readkey engine (not for operator pending
  # mode: zvm reads its keys itself, see zvm_range_read, and its own text
  # objects start with i and a, which the handler would take)
  if [[ $ZVM_READKEY_ENGINE == $ZVM_READKEY_ENGINE_NEX && $keymap != viopp ]]; then
    # Get the first key, a control character in caret notation (e.g. ^[),
    # as the keys may be written in caret notation (^[f), bindkey's
    # backslash notation (\ef) or with the characters themselves
    if [[ $#keys -gt 1 && "${keys:0:1}" == '^' ]]; then
      # ^x and ^X are the same key: write it the way the readkey handler
      # looks it up (^X)
      key=${(U)keys:0:2}
      keys=$key${keys:2}
    else
      key=${keys:0:1}
      if [[ $#keys -gt 1 && $key == '\' ]]; then
        key=${${(g:oce:)keys}:0:1}
        [[ $key == '\' ]] && key='\\'
      fi

      if [[ $key == [[:cntrl:]] ]]; then
        local -i code=$(( #key == 127 ? 63 : #key + 64 ))
        key="^${(#)code}"
      elif [[ "$keymap" == "viins" ]]; then
        # As any character that is not bound to one of the history control
        # related functions, or self-insert or self-insert-unmeta, will
        # cause the mode to be exited To prevent history search, so that
        # we need to bind keys explicitly.
        bindkey -M isearch "${key}" self-insert
      fi
    fi
    # The first key of a longer binding (e.g. s of sd) goes to the readkey
    # handler, so keep its own widget (e.g. s alone) for the handler to
    # call when no longer binding is typed
    #
    # What the key is bound to now. Asking bindkey for each of the
    # hundreds of bindings zvm makes adds up, so the keys zvm bound to the
    # handler are tracked (ZVM_NEX_HANDLER_KEYS): a key zvm never bound to
    # it isn't. While zvm makes a batch of its own bindings
    # (ZVM_OWN_HANDLER_KEYS set), nothing else binds keys, so what zvm
    # bound in the batch is still bound; otherwise (e.g. a user's call,
    # maybe after a bindkey of their own) ask, without a subshell.
    #
    # The key is recorded as the character typed (^X as the control
    # character, \\ as a backslash), the way the handler looks it up
    local id=$keymap:${(g:ce:)key} current= own= REPLY=
    (( ${+ZVM_OWN_HANDLER_KEYS} )) && own=${ZVM_OWN_HANDLER_KEYS[$id]}
    if [[ -n ${ZVM_NEX_HANDLER_KEYS[$id]} && -n $own ]]; then
      current=zvm_readkeys_handler
    elif [[ -n ${ZVM_NEX_HANDLER_KEYS[$id]} || $keys != "$key" ]]; then
      zvm_bindkey_output -M $keymap -- "${key}"
      current=${${(z)REPLY}[-1]}
    fi
    if [[ $keys == "$key" && $widget == zvm_readkeys_handler ]]; then
      # Emptied rather than unset: zsh < 5.9 can't unset a key like ^[
      ZVM_NEX_KEY_WIDGETS[$id]=
    elif [[ $keys == "$key" ]]; then
      ZVM_NEX_KEY_WIDGETS[$id]=$widget
      # Keep the handler while longer bindings start with the key
      if [[ $current == zvm_readkeys_handler ]]; then
        [[ $own == prefix ]] && return
        zvm_bindkey_output -M $keymap -p -- "${key}"
        [[ $REPLY == *$'\n'?* ]] && return
      fi
    else
      # Only widgets defined with zle -N (not zle's builtin defaults, which
      # zvm handles itself, even when another plugin such as
      # zsh-autosuggestions has wrapped them: a builtin has a .name copy)
      if [[ $current != zvm_readkeys_handler && ${widgets[$current]} == user:* ]] &&
        (( ! ${+widgets[.$current]} )); then
        : ${ZVM_NEX_KEY_WIDGETS[$id]:=$current}
      fi
      bindkey -M $keymap "${key}" zvm_readkeys_handler
      zvm_mark_handler_key $id prefix
    fi
  fi

  # Wrap params to a new widget
  if [[ -n $params ]]; then
    local suffix=$(zvm_string_to_hex $params)
    eval "$widget:$suffix() { $widget $params }"
    widget="$widget:$suffix"
    zvm_define_widget $widget
  fi

  # Bind keys with with a widget
  bindkey -M $keymap "${keys}" $widget

  # Track a key bound to the handler, or no longer bound to it
  if [[ $ZVM_READKEY_ENGINE == $ZVM_READKEY_ENGINE_NEX && $keys == "$key" ]]; then
    if [[ $widget != zvm_readkeys_handler ]]; then
      zvm_mark_handler_key $id ''
    elif [[ ${ZVM_NEX_HANDLER_KEYS[$id]} != prefix ]]; then
      zvm_mark_handler_key $id self
    fi
  fi
}

# Record what zvm_bindkey bound to zvm_readkeys_handler (see there)
function zvm_mark_handler_key() {
  ZVM_NEX_HANDLER_KEYS[$1]=$2
  (( ${+ZVM_OWN_HANDLER_KEYS} )) && ZVM_OWN_HANDLER_KEYS[$1]=$2
}

# A key sequence as the characters typed, in REPLY, however it is written
# (^x, ^X, \e or the characters): how ZVM_DEFINED_BY names keys
function zvm_key_bytes() {
  setopt localoptions extendedglob
  REPLY=$1
  if (( $#REPLY > 1 )); then
    REPLY=${REPLY//(#b)\^([a-z])/^${(U)match[1]}}
    REPLY=${(g:oce:)REPLY}
  fi
}

# The widget a key sequence runs now, in REPLY (empty when none): for a
# key the readkey handler takes, the widget it runs for that key alone
function zvm_binding_of() {
  local keymap=$1 keys=$2
  zvm_bindkey_output -M $keymap -- "$keys"
  REPLY=${${(z)REPLY}[-1]}
  [[ $REPLY == undefined-key ]] && REPLY=
  if [[ $REPLY == zvm_readkeys_handler ]]; then
    local w=$REPLY
    zvm_key_bytes "$keys"
    REPLY=${ZVM_NEX_KEY_WIDGETS[$keymap:$REPLY]:-$w}
  fi
}

# Record who defines a key or a : command (zvm_bindkey and
# zvm_define_command call it, for zvm_whence and the report):
#   zvm_record_definition <"keymap keys" | ":Name"> <widget or function>
# The owner is the extension being set up, the extension or file the
# call is in ("user" for the .zshrc and other files), or "user" for a
# hook's command; zvm's own calls aren't recorded. A definition taking
# one of another owner's warns, unless the user takes it.
function zvm_record_definition() {
  local id=$1 what=$2 site=${funcfiletrace[2]} owner= before=
  local file=${site%:*}
  if [[ $file != $ZVM_SOURCE_TRACE_FILE ]]; then
    file=${file:A}
    owner=${ZVM_EXTENSION_CURRENT:-${(k)ZVM_EXTENSION_SOURCES[(Re)$file]}}
    site=$file:${site##*:}
  elif [[ -n $ZVM_EXTENSION_CURRENT ]]; then
    owner=$ZVM_EXTENSION_CURRENT site=${ZVM_EXTENSION_SOURCES[$owner]}
  elif (( ${+_zvm_hook} )); then
    site="zvm_${_zvm_hook}_commands"
  else
    return 0
  fi
  : ${owner:=user}

  local old=${ZVM_DEFINED_BY[$id]}
  if [[ -n $old ]]; then
    local -a f=("${(@ps:\t:)old}")
    [[ ${f[3]} != "$what" || ${f[1]} != $owner ]] &&
      before="${f[3]} (${f[1]})"
    [[ ${f[1]} == $owner ]] && before=${f[4]}
    if [[ ${f[1]} != $owner && $owner != user ]]; then
      local label=$id
      [[ $id == :* ]] || label="${id%% *} key '${(V)id#* }'"
      ZVM_CONFLICTS+=("$label: $owner replaced ${f[1]}")
      $ZVM_QUIET_CONFLICTS ||
        print -u2 -r -- "zsh-vi-mode: '$owner' replaces $label of '${f[1]}'"
    fi
  fi
  ZVM_DEFINED_BY[$id]="$owner"$'\t'"$site"$'\t'"$what"$'\t'"$before"
}

# When a recorded key is bound, what it replaces (once): zvm's binding,
# or zle's (zvm_bindkey calls it, a lazy binding only now being bound)
function zvm_record_replaced() {
  local keymap=$1 keys=$2 what=$3 REPLY=
  zvm_key_bytes "$keys"
  local id="$keymap $REPLY"
  local rec=${ZVM_DEFINED_BY[$id]}
  [[ $rec == *$'\t'"$what"$'\t' ]] || return 0
  zvm_binding_of $keymap "$keys"
  [[ -n $REPLY && $REPLY != ${what%% *} ]] || return 0
  ZVM_DEFINED_BY[$id]+="$REPLY (zsh-vi-mode)"
}

# Show what a key or a : command runs, and who defined it, as Vim's
# :verbose map does:
#   zvm_whence <keymap> <keys>   e.g. zvm_whence vicmd gA
#   zvm_whence :<Name>           e.g. zvm_whence :Upper
function zvm_whence() {
  local home=${HOME%/} REPLY= rec= what= func=
  if [[ $# == 1 && $1 == :* ]]; then
    func=${ZVM_EX_USER_COMMANDS[${1#:}]}
    if [[ -z $func ]]; then
      print -r -- "$1 is not a user command"
      return 1
    fi
    print -r -- "$1 runs the function $func"
    rec=${ZVM_DEFINED_BY[$1]}
  elif (( $# == 2 )); then
    local keymap=$1 keys=$2
    zvm_key_bytes "$keys"
    rec=${ZVM_DEFINED_BY[$keymap $REPLY]}
    zvm_binding_of $keymap "$keys"
    what=$REPLY
    if [[ -n $rec ]] && (( ${+ZVM_LAZY_KEYBINDINGS_LIST} )) &&
      [[ $keymap != viins ]]; then
      # (not bound yet: on entering normal mode first)
      what=${${(ps:\t:)rec}[3]}
    fi
    if [[ -z $what ]]; then
      print -r -- "$keymap '$keys' is not bound"
      return 1
    fi
    func=${widgets[${what%% *}]}
    print -r -- "$keymap '$keys' runs the widget $what${${func:#user:*}:+ ($func)}"
    func=${func#user:}
  else
    print -u2 -r -- "usage: zvm_whence <keymap> <keys> | zvm_whence :<Name>"
    return 2
  fi

  # Where the function is defined (zsh >= 5.4 knows)
  if [[ -n $func ]] && (( ${+functions_source} )) &&
    [[ -n ${functions_source[$func]} ]]; then
    print -r -- "  function $func, from ${${functions_source[$func]:A}/#$home/~}"
  fi

  if [[ -z $rec ]]; then
    print -r -- "  defined by zsh-vi-mode, zle or a plain bindkey (no record)"
    return 0
  fi
  local -a f=("${(@ps:\t:)rec}")
  print -r -- "  defined by ${f[1]}, at ${f[2]/#$home/~}"
  [[ -n ${f[4]} ]] && print -r -- "  replaced ${f[4]}"
  return 0
}

# Convert string to hexadecimal
function zvm_string_to_hex() {
  local str= c= i=
  for ((i=1;i<=$#1;i++)); do
    c=${1[$i]}
    # (the character's code in lowercase hexadecimal, as printf %x does)
    str+=${(L)$(( [##16] #c ))}
  done
  echo "$str"
}

# Escape non-printed characters
function zvm_escape_non_printed_characters() {
  local REPLY
  zvm_escape_keys "$1"
  echo -n $REPLY
}

# The same as zvm_escape_non_printed_characters, in REPLY (no subshell
# to read it from, a fork is too slow on every key)
function zvm_escape_keys() {
  local str= c=
  local -i i code
  for ((i=1; i<=$#1; i++)); do
    c=${1[i]}
    if [[ "$c" < ' ' ]]; then
      code=$(( #c + 64 ))
      str="${str}^${(#)code}"
    elif [[ "$c" == $'\x7f' ]]; then
      str="${str}^?"
    else
      str="${str}${c}"
    fi
  done

  # Escape the newline and space characters, otherwise, we can't
  # get the output from subshell correctly.
  str=${str// /$ZVM_ESCAPE_SPACE}
  str=${str//$'\n'/$ZVM_ESCAPE_NEWLINE}

  REPLY=$str
}

# Backward remove characters of an emacs region in the line
function zvm_backward_kill_region() {
  local MATCH MBEGIN MEND match mbegin mend
  local bpos=$CURSOR-1 epos=$CURSOR

  # Backward search the boundary of current region
  for ((; bpos >= 0; bpos--)); do
    # Break when cursor is at the beginning of line
    [[ "${BUFFER:$bpos:1}" == $'\n' ]] && break

    # Break when cursor is at the boundary of a word region
    [[ "${BUFFER:$bpos:2}" =~ ^\ [^\ $'\n']$ ]] && break
  done

  bpos=$bpos+1
  CUTBUFFER=${BUFFER:$bpos:$((epos-bpos))}
  BUFFER="${BUFFER:0:$bpos}${BUFFER:$epos}"
  CURSOR=$bpos
  zvm_store_cut kill
}

# Delete the word before the cursor in insert mode (ctrl-w), as Vim:
# the blanks before the cursor, then a run of word characters or a run
# of other ones (punctuation), never across a line; at the start of a
# line, the line break alone. The text goes to the kill ring, as zle's
# own kills, for ctrl-y; one ctrl-w right after another adds to the
# same kill (zle can't tell, since the readkey engine runs the widget)
function zvm_viins_backward_kill_word() {
  setopt localoptions extendedglob
  local left=$LBUFFER nl=$'\n'
  if [[ $left == *$nl ]]; then
    left=${left%$nl}
  else
    left=${left%%[[:blank:]]#}
    local w=${ZVM_VI_WORD_CHARS}
    if [[ $left == *[${~w}] ]]; then
      left=${left%%[${~w}]#}
    elif [[ -n $left && $left != *$nl ]]; then
      left=${left%%[^${~w}[:space:]]#}
    fi
  fi
  (( $#left == CURSOR )) && return
  local text=${LBUFFER:$#left}
  if [[ $ZVM_VIINS_KILL_WORD_LAST == "$CURSOR:$BUFFER" ]]; then
    CUTBUFFER=$text$CUTBUFFER
  else
    zvm_viins_kill "$text"
  fi
  LBUFFER=$left
  ZVM_VIINS_KILL_WORD_LAST="$CURSOR:$BUFFER"
}

# Put text deleted in insert mode in the kill ring, as zle's own kills
# do, for ctrl-y (and the text killed before it for yank-pop)
#   zvm_viins_kill <text>
function zvm_viins_kill() {
  [[ -n $1 ]] || return 0
  [[ -n $CUTBUFFER ]] && killring=("$CUTBUFFER" "${(@)killring[1,7]}")
  CUTBUFFER=$1
}

# Remove all characters between the cursor position and the
# beginning of the line (ctrl-u), into the kill ring.
function zvm_backward_kill_line() {
  zvm_viins_kill "${BUFFER:0:$CURSOR}"
  BUFFER=${BUFFER:$CURSOR:$#BUFFER}
  CURSOR=0
}

# Remove all characters between the cursor position and the
# end of the line (ctrl-k), into the kill ring.
function zvm_forward_kill_line() {
  zvm_viins_kill "${BUFFER:$CURSOR}"
  BUFFER=${BUFFER:0:$CURSOR}
}

# Remove all characters of the line.
function zvm_kill_line() {
  local -a reply; zvm_selection_region $ZVM_MODE_VISUAL_LINE
  local ret=("${reply[@]}")
  local bpos=${ret[1]} epos=${ret[2]}
  CUTBUFFER=${BUFFER:$bpos:$((epos-bpos))}$'\n'
  BUFFER="${BUFFER:0:$bpos}${BUFFER:$epos}"
  CURSOR=$bpos
  zvm_store_cut kill
}

# Remove all characters of the whole line.
function zvm_kill_whole_line() {
  local -a reply; zvm_selection_region $ZVM_MODE_VISUAL_LINE
  local ret=("${reply[@]}")
  local bpos=$ret[1] epos=$ret[2] cpos=$ret[3]
  CUTBUFFER=${BUFFER:$bpos:$((epos-bpos))}$'\n'

  # Adjust region range of deletion
  if (( $epos < $#BUFFER )); then
    epos=$epos+1
  fi

  BUFFER="${BUFFER:0:$bpos}${BUFFER:$epos}"
  CURSOR=$cpos
  zvm_store_cut kill
}

# Exchange the point and mark
function zvm_exchange_point_and_mark() {
  cursor=$MARK
  MARK=$CURSOR CURSOR=$cursor
  zvm_highlight
}

# Open line below
function zvm_open_line_below() {
  local i=$CURSOR
  ZVM_INSERT_COUNT=${NUMERIC:-1}

  # If there is a completion suffix, we should break at the
  # position of suffix begin, otherwise, it should break when
  # forward finding out the first newline character.
  for ((; i<$#BUFFER; i++)); do
    if ((SUFFIX_ACTIVE == 1)) && ((i >= SUFFIX_BEGIN)); then
      break
    fi
    if [[ "${BUFFER[$((i+1))]}" == $'\n' ]]; then
      break
    fi
  done

  CURSOR=$i
  LBUFFER+=$'\n'

  zvm_record_change "${NUMERIC:-}" o true
  zvm_select_vi_mode $ZVM_MODE_INSERT
}

# Open line above
function zvm_open_line_above() {
  local i=$CURSOR
  ZVM_INSERT_COUNT=${NUMERIC:-1}

  # Break when backward finding out the first newline character.
  for ((; i>0; i--)); do
    if [[ "${BUFFER[$i]}" == $'\n' ]]; then
      break
    fi
  done

  CURSOR=$i
  LBUFFER+=$'\n'
  CURSOR=$((CURSOR-1))

  zvm_record_change "${NUMERIC:-}" O true
  zvm_select_vi_mode $ZVM_MODE_INSERT
}

# Add [count] blank lines below ( ]<Space> ) or above ( [<Space> ) the
# cursor line, staying in normal mode on the same text, as Neovim's
# defaults
#   zvm_blank_line <below or above>
function zvm_blank_line() {
  local -i count=${NUMERIC:-1} i=$CURSOR
  (( count > 0 )) || count=1
  local lines=${(pl:$count::\n:)}
  if [[ $1 == below ]]; then
    for ((; i<$#BUFFER; i++)); do
      [[ "${BUFFER[$((i+1))]}" == $'\n' ]] && break
    done
  else
    for ((; i>0; i--)); do
      [[ "${BUFFER[$i]}" == $'\n' ]] && break
    done
  fi
  local -i cursor=$CURSOR
  BUFFER=${BUFFER:0:$i}$lines${BUFFER:$i}
  # (the text the cursor was on moves down when lines go above it)
  [[ $1 == above ]] && (( cursor += count ))
  CURSOR=$cursor
  zvm_record_change "${NUMERIC:-}" "${ZVM_KEYS:-$KEYS}"
}
function zvm_blank_line_below() { zvm_blank_line below }
function zvm_blank_line_above() { zvm_blank_line above }

# Replace characters one by one (Replacing mode)
function zvm_vi_replace() {
  if [[ $ZVM_MODE == $ZVM_MODE_NORMAL ]]; then
    local cursor=$CURSOR
    local cache=()
    local cmds=()
    local key=

    zvm_select_vi_mode $ZVM_MODE_REPLACE

    while :; do
      # Read a character for replacing
      zvm_update_cursor

      # Redisplay the command line, this is to be called from within
      # a user-defined widget to allow changes to become visible
      zle -R

      read -k 1 key

      # Escape key will break the replacing process, and enter key
      # will replace with a newline character.
      local REPLY=; zvm_escape_keys "$key"
      case $REPLY in
        '^['|${~ZVM_ESCAPE_PATTERNS[oppend]}) break;;
        '^M') key=$'\n';;
      esac

      # If the key is backspace, we should move backward the cursor
      if [[ $key == '' ]]; then
        # Cursor position should not be less than zero
        if ((cursor > 0)); then
          cursor=$((cursor-1))
        fi

        # We should recover the character when cache size is not zero
        if ((${#cache[@]} > 0)); then
          key=${cache[-1]}

          if [[ $key == '<I>' ]]; then
            key=
          fi

          cache=(${cache[@]:0:-1})
          BUFFER[$cursor+1]=$key

          # Remove from commands
          cmds=(${cmds[@]:0:-1})
        fi
      else
        # If the key or the character at cursor is a newline character,
        # or the cursor is at the end of buffer, we should insert the
        # key instead of replacing with the key.
        if [[ $key == $'\n' ||
          $BUFFER[$cursor+1] == $'\n' ||
          $BUFFER[$cursor+1] == ''
        ]]; then
          cache+=('<I>')
          LBUFFER+=$key
        else
          cache+=(${BUFFER[$cursor+1]})
          BUFFER[$cursor+1]=$key
        fi

        cursor=$((cursor+1))

        # Push to commands
        cmds+=($key)
      fi

      # Update next cursor position
      CURSOR=$cursor

      zle redisplay
    done

    # The cursor position should go back one character after
    # exiting the replace mode
    zle vi-backward-char

    zvm_select_vi_mode $ZVM_MODE_NORMAL
    zvm_record_change '' "R${(j::)cmds}"$'\e'
  elif [[ $ZVM_MODE == ($ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_BLOCK) ]]; then
    zvm_enter_visual_mode V
    zvm_vi_change
  elif [[ $ZVM_MODE == $ZVM_MODE_VISUAL_LINE ]]; then
    zvm_vi_change
  fi
}

# Replace characters in one time
function zvm_vi_replace_chars() {
  local cmds=()
  local key=

  # Read a character for replacing
  zvm_enter_oppend_mode

  # Redisplay the command line, this is to be called from within
  # a user-defined widget to allow changes to become visible
  zle redisplay
  zle -R

  read -k 1 key

  zvm_exit_oppend_mode

  # Escape key will break the replacing process
  local REPLY=; zvm_escape_keys "$key"
  case $REPLY in
    ${~ZVM_ESCAPE_PATTERNS[oppend]})
      zvm_exit_visual_mode
      return
  esac

  if [[ $ZVM_MODE == $ZVM_MODE_NORMAL ]]; then
    zvm_record_change "${NUMERIC:-}" "${ZVM_KEYS:-$KEYS}$key"
    # A count replaces that many characters, and does nothing when the
    # line doesn't have them
    local count=${NUMERIC:-1} i=
    for ((i=0; i<count; i++)); do
      case ${BUFFER:$((CURSOR+i)):1} in
        ''|$'\n') return;;
      esac
    done
    for ((i=0; i<count; i++)); do
      cmds+=($key)
      BUFFER[$CURSOR+1+i]=$key
    done
    CURSOR=$((CURSOR+count-1))
  elif [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_record_visual_change "${ZVM_KEYS:-$KEYS}$key"
    zvm_visual_block_change_text "r$key"
    zvm_exit_visual_mode
    CURSOR=$ZVM_VISUAL_BLOCK_CURSOR ZVM_VISUAL_BLOCK_CURSOR=-1
  else
    zvm_record_visual_change "${ZVM_KEYS:-$KEYS}$key"
    local -a reply; zvm_selection_region
    local ret=("${reply[@]}")
    local bpos=${ret[1]} epos=${ret[2]}
    for ((bpos=bpos+1; bpos<=epos; bpos++)); do
      # Newline character is no need to be replaced
      if [[ $BUFFER[$bpos] == $'\n' ]]; then
        cmds+=($'\n')
        continue
      fi

      cmds+=($key)
      BUFFER[$bpos]=$key
    done
    zvm_exit_visual_mode
    CURSOR=${ret[1]}
  fi
}

# Move the cursor to the first non-blank character of line number n
# (1-based, clamped to the buffer), like Vim does for gg, G and _
function zvm_goto_line() {
  local n=$1 pos=0 line=1 nl=$'\n' next=
  while (( line < n )); do
    next=${BUFFER[(ib:pos+1:)$nl]}
    (( next > $#BUFFER )) && break
    pos=$next
    ((line++))
  done
  while [[ ${BUFFER:$pos:1} == [[:blank:]] ]]; do ((pos++)); done
  CURSOR=$pos
}

# Get the line number (1-based) of a position and the number of lines
function zvm_line_number() {
  local pos=${1:-$CURSOR}
  local head=${BUFFER:0:$pos}
  local all=${BUFFER//[^$'\n']/}
  head=${head//[^$'\n']/}
  reply=($(( $#head + 1 )) $(( $#all + 1 )))
}

# gg: go to the first line (or line N), at its first non-blank character
function zvm_vi_goto_first_line() {
  zvm_goto_line ${NUMERIC:-1}
}

# gj and gk: down and up a row on the screen (wrapped lines too)
function zvm_vi_screen_line_down() {
  zvm_screen_line_move j ${NUMERIC:-1}
}
function zvm_vi_screen_line_up() {
  zvm_screen_line_move k ${NUMERIC:-1}
}

# G: go to the last line (or line N), at its first non-blank character
function zvm_vi_goto_last_line() {
  local -a reply; zvm_line_number
  local ret=("${reply[@]}")
  zvm_goto_line ${NUMERIC:-${ret[2]}}
}

# _: go to the first non-blank character of the line N-1 lines down
function zvm_vi_first_non_blank_line() {
  local -a reply; zvm_line_number
  local ret=("${reply[@]}")
  zvm_goto_line $(( ret[1] + ${NUMERIC:-1} - 1 ))
}

# Substitute characters of selection
function zvm_vi_substitute() {
  # Substitute one character in normal mode
  if [[ $ZVM_MODE == $ZVM_MODE_NORMAL ]]; then
    # A count substitutes that many characters (up to the end of line)
    local count=${NUMERIC:-1} n=0
    while (( n < count )) && [[ -n ${BUFFER:$((CURSOR+n)):1} &&
      ${BUFFER:$((CURSOR+n)):1} != $'\n' ]]; do
      ((n++))
    done
    CUTBUFFER=${BUFFER:$CURSOR:$n}
    zvm_store_cut delete
    BUFFER="${BUFFER:0:$CURSOR}${BUFFER:$((CURSOR+n))}"
    zvm_record_change "${NUMERIC:-}" s true
    zvm_select_vi_mode $ZVM_MODE_INSERT
  else
    zvm_vi_change
  fi
}

# Run a zle builtin that fills CUTBUFFER (x, X, D), then copy
# CUTBUFFER to the system clipboard as zvm's own widgets do
function zvm_vi_builtin_with_copy() {
  zle $1
  local ret=$?
  zvm_store_cut delete
  zvm_record_widget_repeat $WIDGET
  return $ret
}

function zvm_vi_delete_char() { zvm_vi_builtin_with_copy vi-delete-char }
function zvm_vi_backward_delete_char() { zvm_vi_builtin_with_copy vi-backward-delete-char }
function zvm_vi_kill_eol() {
  # (in visual block mode, the block to the end of every line)
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_to_eol
    zvm_vi_delete
    return
  fi
  zvm_vi_builtin_with_copy vi-kill-eol
}

# Name the register for the next command (", then its name): a-z, A-Z
# to append to a-z, 0 (the last yank), 1-9 (the last deletes), - (the
# last delete within a line), _ (the black hole), + and * (the system
# clipboard), " (the unnamed one) and = (an expression, worked out, with
# an extension that gives ZVM_EXPRESSION_FUNC). A count typed before it
# still counts for the command.
function zvm_vi_set_register() {
  local key=
  read -k 1 key || return 1
  case $key in
    [a-zA-Z0-9_+*-]) ZVM_REGISTER=$key;;
    '"') ZVM_REGISTER=;;
    =)
      ZVM_REGISTER=
      zvm_register_expression || return 1
      ZVM_REGISTER==
      ;;
    *) ZVM_REGISTER=; return 1;;
  esac
  ZVM_REGISTER_AGE=0 ZVM_REGISTER_USED= ZVM_REGISTER_SAVED=$CUTBUFFER
  # A count typed before it multiplies one typed after it (2"a3x deletes
  # 6 characters): read that one, then type the command again with the
  # whole count
  local count=
  while read -k 1 key; do
    [[ $key == [1-9] || ( -n $count && $key == 0 ) ]] || break
    count+=$key
  done
  (( ${+NUMERIC} || $#count )) &&
    count=$(( ${NUMERIC:-1} * ${count:-1} ))
  zle -U -- "$count$key"
  return 0
}

# A command has put text in CUTBUFFER (the unnamed register): put it in
# the register named for it too, as Vim does
#   zvm_store_cut <yank, delete, or kill (insert mode: no register)>
function zvm_store_cut() {
  local reg=$ZVM_REGISTER nl=$'\n' text=$CUTBUFFER
  [[ $1 == kill ]] && reg=
  ZVM_REGISTER= ZVM_REGISTER_USED=$reg
  # (a delete into 1-9 goes to 1, as any delete of lines)
  [[ $1 == delete && $reg == [1-9] ]] && reg=1
  case $reg in
    _) CUTBUFFER=$ZVM_REGISTER_SAVED; return;;
    [a-z0-]|[2-9]) ZVM_REGISTERS[$reg]=$CUTBUFFER;;
    1) [[ $1 == yank ]] && ZVM_REGISTERS[1]=$CUTBUFFER;;
    [A-Z])
      zvm_register_append ${(L)reg} "$CUTBUFFER"
      CUTBUFFER=${ZVM_REGISTERS[${(L)reg}]}
      ;;
    [+*]) ;;
  esac
  if [[ $1 == yank ]]; then
    # Register 0 has the last text yanked into the unnamed register
    [[ -z $reg ]] && ZVM_REGISTERS[0]=$CUTBUFFER
  elif [[ $1 == delete && $reg != [0-]* ]]; then
    # Register 1 has the last delete of lines (the ones before it move
    # on to 2-9), or made with one of the motions Vi puts there however
    # small (zvm_operator_motion sets zvm_cut_motion), even into a named
    # register; register - the last other delete into no named one
    if [[ $reg == 1 || $text == *$nl* ||
      ${zvm_cut_motion-} == [%\(\)\`/?nN{}]* ]]; then
      local -i i
      for (( i = 9; i > 1; i-- )); do
        ZVM_REGISTERS[$i]=${ZVM_REGISTERS[$((i-1))]}
      done
      ZVM_REGISTERS[1]=$text
    fi
    [[ -z $reg && $text != *$nl* ]] && ZVM_REGISTERS[-]=$text
  fi
  # (text cut otherwise is no block any more)
  if (( $#ZVM_VISUAL_BLOCK_CUTS )) && ! $ZVM_VISUAL_BLOCK_CUTTING; then
    ZVM_VISUAL_BLOCK_CUTS=("${(@)ZVM_VISUAL_BLOCK_CUTS:#$CUTBUFFER}")
  fi
  if [[ $reg == [+*] ]]; then
    zvm_clipboard_copy_buffer force
  else
    zvm_clipboard_copy_buffer
  fi
}

# Append text to a register (a-z): appending lines to characters, or the
# other way round, gives lines
function zvm_register_append() {
  local nl=$'\n' old=${ZVM_REGISTERS[$1]} new=$2
  if [[ -n $old && $old != *$nl && $new == *$nl ]]; then
    old+=$nl
  elif [[ $old == *$nl && $new != *$nl ]]; then
    new+=$nl
  fi
  ZVM_REGISTERS[$1]=$old$new
}

# The expression register (=), as Vim's: an expression read on the line
# below (as : is; Up and Down for the ones before, Enter on nothing for
# the last one again), worked out by the function ZVM_EXPRESSION_FUNC
# names, its value in ZVM_REGISTERS[=]. Return 1 when cancelled, without
# such a function, or when it fails (its reason shown). The function
# gets the expression, and puts its value in REPLY, or its reason for
# failing (returning 1) - as the calc pack's does. Public: a widget can
# read an expression with it, then take its value with zvm_register_get =
#   zvm_register_expression
function zvm_register_expression() {
  local REPLY= expr=
  # (read even without such a function: the keys typed are for it)
  zvm_ex_read -p = -h ZVM_EXPRESSION_HISTORY || return 1
  expr=$REPLY
  if [[ -z $ZVM_EXPRESSION_FUNC ]] ||
    (( ! ${+functions[$ZVM_EXPRESSION_FUNC]} )); then
    zle -M "no expression register: no extension works out expressions"
    return 1
  fi
  if [[ -z ${expr//[[:space:]]/} ]]; then
    expr=${ZVM_EXPRESSION_HISTORY[-1]-}
    [[ -n $expr ]] || return 1
  elif [[ $expr != "${ZVM_EXPRESSION_HISTORY[-1]-}" ]]; then
    ZVM_EXPRESSION_HISTORY+=("$expr")
  fi
  REPLY=
  if ! $ZVM_EXPRESSION_FUNC "$expr"; then
    zle -M "${REPLY:-the expression failed}"
    return 1
  fi
  ZVM_REGISTERS[=]=$REPLY
}

# The register named for the command running now ("x before its keys),
# for a widget or operator of yours to use, as Vim's v:register: in REPLY,
# " (the unnamed one) when none was named. It is used then: . repeats the
# change with it (see zvm_repeatable).
function zvm_register_name() {
  local reg=${ZVM_REGISTER:-$ZVM_REGISTER_USED}
  ZVM_REGISTER= ZVM_REGISTER_USED=$reg
  REPLY=${reg:-\"}
}

# The text of a register, as Vim's getreg() and getregtype():
#   zvm_register_get <name>
# puts it in REPLY and its kind in reply: char, or line for whole lines
# (then without the last newline). The name is one of a-z (A-Z is the
# same), 0-9, -, " (the unnamed one), _ (always empty), + and * (the
# system clipboard).
function zvm_register_get() {
  local name=$1 text= nl=$'\n'
  case $name in
    '"') text=$CUTBUFFER;;
    _) ;;
    # (keeping a last newline: the clipboard has lines then)
    [+*]) text=$(zvm_clipboard_get; print -n x); text=${text%x};;
    [a-zA-Z0-9=-]) text=${ZVM_REGISTERS[${(L)name}]};;
    *)
      print -u2 -r -- "usage: zvm_register_get <register>"
      return 2
      ;;
  esac
  if [[ $text == *$nl ]]; then
    REPLY=${text%$nl} reply=(line)
  else
    REPLY=$text reply=(char)
  fi
}

# Put text in a register, as Vim's setreg():
#   zvm_register_set <name> <text> [char|line]
# line puts it as whole lines (p puts them below the line). A-Z appends
# to a-z, _ drops it, + and * copy it to the system clipboard, and "
# (the unnamed one, which p puts) copies it there too when
# ZVM_SYSTEM_CLIPBOARD_ENABLED is on, as a yank does.
function zvm_register_set() {
  local name=$1 text=$2 type=${3:-char}
  if (( $# < 2 || $# > 3 )) || [[ $type != (char|line) ]] ||
    [[ $name != ([a-zA-Z0-9_+*\"-]) ]]; then
    print -u2 -r -- "usage: zvm_register_set <register> <text> [char|line]"
    return 2
  fi
  [[ $type == line ]] && text+=$'\n'
  case $name in
    '"') CUTBUFFER=$text; zvm_clipboard_copy_buffer;;
    _) ;;
    [a-z0-9-]) ZVM_REGISTERS[$name]=$text;;
    [A-Z]) zvm_register_append ${(L)name} "$text";;
    [+*])
      local saved=$CUTBUFFER
      CUTBUFFER=$text
      zvm_clipboard_copy_buffer force
      CUTBUFFER=$saved
      ;;
  esac
}

# The text of the register named for the command to put, in REPLY
function zvm_register_content() {
  local reg=$ZVM_REGISTER
  ZVM_REGISTER= ZVM_REGISTER_USED=$reg
  case $reg in
    '') REPLY=$CUTBUFFER;;
    _) REPLY=;;
    # (keeping a last newline: the clipboard has lines then)
    [+*]) REPLY=$(zvm_clipboard_get; print -n x); REPLY=${REPLY%x};;
    *) REPLY=${ZVM_REGISTERS[${(L)reg}]};;
  esac
}

# Record the widget being run, by the keys that ran it and its count, as
# the last change for . to do again
function zvm_record_widget_repeat() {
  zvm_record_change "${NUMERIC:-}" "${ZVM_KEYS:-$KEYS}"
}

# Record the last change for . to do again:
#   zvm_record_change <count> <keys> [<insert: true or false>]
# The keys are the ones of its command, without the count (empty when
# none). A change that enters insert mode gets the text typed there when
# insert mode ends. Recording again while . replays a change keeps it.
function zvm_record_change() {
  local reg=${ZVM_REGISTER:-$ZVM_REGISTER_USED}
  ZVM_CHANGE_COUNT=$1
  ZVM_CHANGE_KEYS=${reg:+\"$reg}$2
  ZVM_CHANGE_INSERT=${3:-false}
  ZVM_CHANGE_ENTERS_INSERT=$ZVM_CHANGE_INSERT
  ZVM_CHANGE_VISUAL=false
  ZVM_CHANGE_TEXT= ZVM_CHANGE_DELETED=0
}

# Record a change made in visual mode: the keys that select as much text
# from the cursor as the selection, then the keys of the operator (the
# ones that ran the widget, by default), as Vim repeats it: the same
# number of characters on one line, else the same number of lines, up to
# the same column of the last one (or whole lines).
#   zvm_record_visual_change [<keys>] [<insert: true or false>]
# Call it before the selection is gone.
function zvm_record_visual_change() {
  local keys=${1:-${ZVM_KEYS:-$KEYS}}
  local -i from=$MARK to=$CURSOR
  (( from > to )) && from=$CURSOR to=$MARK
  local nl=$'\n' sel
  local nls=${BUFFER:$from:$((to-from))}
  nls=${nls//[^$nl]/}
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    # (as wide, and as many lines, or to the end of every line)
    local -a reply; zvm_visual_block_region
    sel=$'\x16'
    if (( reply[2] < 0 )); then
      (( $#nls )) && sel+=$#nls'j'
      sel+='$'
    else
      (( reply[2] > reply[1] )) && sel+=$(( reply[2] - reply[1] ))'l'
      (( $#nls )) && sel+=$#nls'j'
    fi
  elif [[ $ZVM_MODE == $ZVM_MODE_VISUAL_LINE ]]; then
    sel=V
    (( $#nls )) && sel+=$#nls'j'
  elif (( ! $#nls )); then
    sel=v
    (( to > from )) && sel+=$(( to - from ))'l'
  else
    local head=${BUFFER:0:$to}
    head=${head##*$nl}
    sel=v$#nls'j0'
    (( $#head )) && sel+=$#head'l'
  fi
  zvm_record_change '' "$sel${NUMERIC:-}$keys" ${2:-false}
  ZVM_CHANGE_VISUAL=true
}

# Insert mode ends: get the text typed there (as what changed before the
# cursor since it started), type it again count-1 times for an insert
# command with a count (3ia, 3oa), and keep it with the change that
# entered insert mode, for . to type it again
function zvm_insert_finish() {
  local -i count=${1:-1} k=0
  local start=$ZVM_INSERT_START
  if [[ $LBUFFER == "$start"* ]]; then
    k=$#start
  else
    while (( k < $#start )) && [[ ${start[k+1]} == ${LBUFFER[k+1]} ]]; do
      (( k++ ))
    done
  fi
  local text=${LBUFFER:$k}
  local -i deleted=$(( $#start - k )) i
  if $ZVM_CHANGE_INSERT; then
    if (( count > 1 )) && [[ $ZVM_CHANGE_KEYS == ([aioAIO]|gI) ]]; then
      for (( i = 1; i < count; i++ )); do
        [[ $ZVM_CHANGE_KEYS == [oO] ]] && LBUFFER+=$'\n'
        LBUFFER+=$text
      done
    fi
    ZVM_CHANGE_TEXT=$text ZVM_CHANGE_DELETED=$deleted
    ZVM_CHANGE_INSERT=false
  fi
}

# Type the text of the change . replays, as many times as the count of
# an insert command asks (bound to ZVM_REPLAY_INSERT_KEY, which . types
# after the keys of the change)
function zvm_replay_insert() {
  local text=$ZVM_REPLAY_TEXT
  local -i deleted=$ZVM_REPLAY_DELETED count=$ZVM_INSERT_COUNT i
  ZVM_REPLAY_TEXT= ZVM_REPLAY_DELETED=0
  [[ $ZVM_MODE == $ZVM_MODE_INSERT ]] || return 0
  (( deleted > $#LBUFFER )) && deleted=$#LBUFFER
  (( deleted )) && LBUFFER=${LBUFFER:0:$(( $#LBUFFER - deleted ))}
  LBUFFER+=$text
  if $ZVM_CHANGE_INSERT; then
    if [[ $ZVM_CHANGE_KEYS == ([aioAIO]|gI) ]]; then
      for (( i = 1; i < count; i++ )); do
        [[ $ZVM_CHANGE_KEYS == [oO] ]] && LBUFFER+=$'\n'
        LBUFFER+=$text
      done
    fi
    ZVM_CHANGE_TEXT=$text ZVM_CHANGE_DELETED=$deleted
    ZVM_CHANGE_INSERT=false
  fi
  ZVM_INSERT_COUNT=1
}

# Leave the insert mode of the change . replays (bound to
# ZVM_REPLAY_EXIT_KEY, which . types last)
# Type the copies a count on an insert command asks for (bound to
# ZVM_INSERT_COPIES_KEY, which leaving insert mode types)
function zvm_insert_copies() {
  local -i n=$ZVM_INSERT_COPIES
  ZVM_INSERT_COPIES=0
  [[ $ZVM_MODE == $ZVM_MODE_INSERT ]] || return 0
  zvm_visual_block_insert_finish
  zvm_insert_finish $(( n + 1 ))
  return 0
}

function zvm_replay_exit() {
  [[ $ZVM_MODE == $ZVM_MODE_INSERT ]] && zvm_exit_insert_mode
  return 0
}

# Run zle's case operators and leave repeating them to zle (they read
# their motion themselves, e.g. gUiw)
function zvm_vi_builtin_change() {
  local count=${NUMERIC:-}
  zle $1
  local ret=$?
  zvm_record_change "$count" "${ZVM_KEYS:-$KEYS}"
  return $ret
}

function zvm_vi_swap_case() { zvm_vi_builtin_change vi-swap-case }
function zvm_vi_join() { zvm_vi_builtin_change vi-join }
function zvm_vi_oper_up_case() { zvm_operator gU }
function zvm_vi_oper_down_case() { zvm_operator gu }
function zvm_vi_oper_swap_case() { zvm_operator g~ }

# Shift lines right (>) or left (<): with a motion or text object, or the
# lines of the visual selection, which a count shifts that many times
function zvm_vi_shift_right() { zvm_vi_shift '>' }
function zvm_vi_shift_left() { zvm_vi_shift '<' }
function zvm_vi_shift() {
  local op=$1
  if [[ $ZVM_MODE != ($ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK) ]]; then
    zvm_operator $op
    return
  fi
  local -i amount=${NUMERIC:-1} from=$MARK to=$CURSOR
  (( ${+NUMERIC} )) && unset NUMERIC
  (( from > to )) && from=$CURSOR to=$MARK
  zvm_record_visual_change "${${amount:#1}}$op"
  zvm_exit_visual_mode false
  zvm_shift_lines $op $from $to $amount
}

# An operator (g~, gu, gU, > or <) with its motion or text object, the way
# c, d and y take them
function zvm_operator() {
  zvm_range_handler $1
  if [[ $? != $ZVM_RANGE_HANDLER_RET_OK ]]; then
    # Cancelled (or no such motion): back to normal mode
    [[ $ZVM_MODE == $ZVM_MODE_NORMAL ]] || zvm_exit_visual_mode false
  fi
}

# Let . repeat the widget running now, a change made in normal or visual
# mode: zvm_repeatable [keys]. It records the keys that ran it (or the
# keys given, e.g. with the ones it read itself) and its count, as the
# last change: . types them again, with the count given to . instead if
# any. In visual mode, call it before leaving the mode: the selection is
# recorded too, as . does for the built-in changes.
function zvm_repeatable() {
  local keys=$1
  if [[ -z $keys ]]; then
    if [[ $ZVM_READKEY_ENGINE == $ZVM_READKEY_ENGINE_NEX ]]; then
      keys=${ZVM_KEYS:-$KEYS}
    else
      keys=$KEYS
    fi
  fi
  [[ -n $keys ]] || return 1
  case $ZVM_MODE in
    $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK)
      zvm_record_visual_change "$keys";;
    $ZVM_MODE_NORMAL) zvm_record_change "${NUMERIC:-}" "$keys";;
    *) return 1;;
  esac
}

# The operators defined with zvm_define_operator: their keys and the
# function each one calls
typeset -gA ZVM_OPERATOR_FUNCS=()
# (zsh-vi-mode's own: gc comments out lines, see zvm_comment_operator)
ZVM_OPERATOR_FUNCS[gc]=zvm_comment_operator

# Define an operator, as Vim's operatorfunc and g@ do: after <keys>, a
# motion or text object (counts, forced motions and the keys typed twice
# for lines too, e.g. gcc or gcgc), or in visual mode the selection, then
# <function> runs on it, and . repeats it. See zvm_operator_call for what
# the function gets.
function zvm_define_operator() {
  if (( $# != 2 )) || [[ -z $1 || -z $2 || $1 == [0-9]* ]]; then
    print -u2 -r -- "usage: zvm_define_operator <keys> <function>"
    return 2
  fi
  ZVM_OPERATOR_FUNCS[$1]=$2
  # (before zsh-vi-mode starts, it binds them when it does)
  $ZVM_INIT_DONE && zvm_bind_operator "$1"
}

function zvm_bind_operator() {
  (( ${+widgets[zvm_custom_operator]} )) ||
    zvm_define_widget zvm_custom_operator
  zvm_bindkey vicmd "$1" zvm_custom_operator "${(q)1}"
  zvm_bindkey visual "$1" zvm_custom_operator "${(q)1}"
}

# A custom operator's keys: in visual mode on the selection, else with
# the motion or text object typed next
function zvm_custom_operator() {
  local op=$1
  if [[ $ZVM_MODE == ($ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK) ]]; then
    (( ${+NUMERIC} )) && unset NUMERIC
    zvm_record_visual_change "$op"
    zvm_operator_selection "$op"
    return
  fi
  zvm_operator "$op"
}

# Run a custom operator's function on the visual selection (which a
# motion or text object made), back in normal mode with the cursor at
# its start. The function gets, as local variables:
#   ZVM_OP_KEYS   the operator's keys
#   ZVM_OP_TYPE   char, line or block (characterwise, linewise, blockwise)
#   ZVM_OP_START, ZVM_OP_END
#                 where the text starts and ends in BUFFER (the end is
#                 excluded): whole lines for line, without the last newline
#   ZVM_OP_BLOCK  for block, the start and end of the block on each line
# It can change BUFFER and CURSOR, and show a message with zle -M.
# Comment out lines, as Neovim's gc and gcc: gc{motion} (gcj, gcip),
# gcc (3gcc), and gc in visual mode, on whole lines. The lines are
# commented with "# " at the smallest indent of those not blank (a blank
# one becomes "#" there), unless all of them (blank ones aside) are commented
# already: then the "#" and one space after it are taken out. (For a
# commented line to do nothing when run, setopt interactive_comments.)
function zvm_comment_operator() {
  setopt localoptions extendedglob
  local REPLY
  local -i first last start col
  zvm_ex_line_of $ZVM_OP_START; first=$REPLY
  zvm_ex_line_of $(( ZVM_OP_END > ZVM_OP_START ? ZVM_OP_END - 1 : ZVM_OP_START ))
  last=$REPLY
  # The cursor stays where the operator started in its line, as in
  # Neovim, or (gcc) on the first character not blank of the line before
  local -a lines=("${(@ps:\n:)BUFFER}")
  local before=${(pj:\n:)lines[1,first-1]}
  start=$(( first > 1 ? $#before + 1 : 0 ))
  col=$(( ZVM_OP_START - start ))
  if [[ $ZVM_OP_TYPE == line ]] && (( first == last )); then
    col=$(( $#lines[first] - ${#${lines[first]##[[:blank:]]#}} ))
  fi
  zvm_comment_lines $first $last
  lines=("${(@ps:\n:)BUFFER}")
  (( col >= $#lines[first] )) && col=$(( $#lines[first] > 0 ? $#lines[first] - 1 : 0 ))
  CURSOR=$(( start + col ))
}

# Toggle the comments of lines <first> to <last> (from 1)
#   zvm_comment_lines <first> <last>
function zvm_comment_lines() {
  setopt localoptions extendedglob
  local -a lines=("${(@ps:\n:)BUFFER}") match mbegin mend
  local -i first=$1 last=$2 i commented=1 indent=-1 n
  for (( i = first; i <= last; i++ )); do
    [[ ${lines[i]} == [[:blank:]]# ]] && continue
    [[ ${lines[i]} == [[:blank:]]#\#* ]] || commented=0
    n=$(( $#lines[i] - ${#${lines[i]##[[:blank:]]#}} ))
    (( indent < 0 || n < indent )) && indent=n
  done
  (( indent >= 0 )) || return 0
  for (( i = first; i <= last; i++ )); do
    if (( commented )); then
      [[ ${lines[i]} == (#b)([[:blank:]]#)\#(*) ]] &&
        lines[i]=$match[1]${match[2]#' '}
    elif [[ ${lines[i]} == [[:blank:]]# ]]; then
      lines[i]=${(l:indent:)}\#
    else
      lines[i]="${lines[i]:0:$indent}# ${lines[i]:$indent}"
    fi
  done
  BUFFER=${(pj:\n:)lines}
}

function zvm_operator_call() {
  local ZVM_OP_KEYS=$1 func=$2 ZVM_OP_TYPE=char
  local -i ZVM_OP_START ZVM_OP_END i pos len from to
  local -a ZVM_OP_BLOCK=() reply
  case $ZVM_MODE in
    $ZVM_MODE_VISUAL_LINE) ZVM_OP_TYPE=line;;
    $ZVM_MODE_VISUAL_BLOCK) ZVM_OP_TYPE=block;;
  esac
  if [[ $ZVM_OP_TYPE == block ]]; then
    zvm_visual_block_region
    for (( i = 3; i < $#reply; i += 2 )); do
      pos=${reply[i]} len=${reply[i+1]}
      from=$(( reply[1] < len ? reply[1] : len ))
      to=$(( reply[2] < 0 || reply[2] + 1 > len ? len : reply[2] + 1 ))
      ZVM_OP_BLOCK+=($(( pos + from )) $(( pos + to )))
    done
    ZVM_OP_START=${ZVM_OP_BLOCK[1]} ZVM_OP_END=${ZVM_OP_BLOCK[-1]}
  else
    zvm_selection_region
    ZVM_OP_START=${reply[1]} ZVM_OP_END=${reply[2]}
  fi
  zvm_exit_visual_mode false
  CURSOR=$ZVM_OP_START
  if (( ! ${+functions[$func]} )); then
    zle -M "zsh-vi-mode: no function $func for the operator $ZVM_OP_KEYS"
    return 1
  fi
  $func
}

# Yank the whole line (Y is yy in Vim): linewise like yy, so that p puts
# it on its own line, and copied to the system clipboard
function zvm_vi_yank_whole_line() {
  local cursor=$CURSOR
  zvm_select_vi_mode $ZVM_MODE_VISUAL_LINE false
  zvm_vi_yank
  CURSOR=$cursor
}

# Substitute all characters of a line
function zvm_vi_substitute_whole_line() {
  local count=${NUMERIC:-}
  zvm_select_vi_mode $ZVM_MODE_VISUAL_LINE false
  zvm_vi_substitute
  zvm_record_change "$count" S true
}

# Check if cursor is at an empty line
function zvm_is_empty_line() {
  local cursor=${1:-$CURSOR}
  if [[ ${BUFFER:$cursor:1} == $'\n' &&
    ${BUFFER:$((cursor-1)):1} == $'\n' ]]; then
    return
  fi
  return 1
}

# Get the beginning and end position of selection
function zvm_selection() {
  local -a reply
  zvm_selection_bounds
  echo $reply
}

# The same as zvm_selection, in reply (no subshell to read it from, a
# fork is too slow on every key, e.g. highlighting a selection)
function zvm_selection_bounds() {
  if (( MARK > CURSOR )) ; then
    reply=($CURSOR $((MARK+1)))
  else
    reply=($MARK $((CURSOR+1)))
  fi
}

# Calculate the region of selection
function zvm_calc_selection() {
  local -a reply
  zvm_selection_region "$@"
  echo $reply
}

# The same as zvm_calc_selection, in reply: the beginning and end of the
# selection, and where the cursor goes when it's deleted
function zvm_selection_region() {
  zvm_selection_bounds
  local bpos=${reply[1]} epos=${reply[2]} cpos=

  # Save the current cursor position
  cpos=$bpos

  # Check if it is visual-line mode
  if [[ "${1:-$ZVM_MODE}" == $ZVM_MODE_VISUAL_LINE ]]; then

    # Extend the selection to whole line
    for ((bpos=$bpos-1; $bpos>0; bpos--)); do
      if [[ "${BUFFER:$bpos:1}" == $'\n' ]]; then
        bpos=$((bpos+1))
        break
      fi
    done
    for ((epos=$epos-1; $epos<$#BUFFER; epos++)); do
      if [[ "${BUFFER:$epos:1}" == $'\n' ]]; then
        break
      fi
    done

    # The begin position must not be less than zero
    if (( bpos < 0 )); then
      bpos=0
    fi

    ###########################################
    # Calculate the new cursor position, here we consider that
    # the selection will be delected.

    # Calculate the indent of current cursor line
    for ((cpos=$((CURSOR-1)); $cpos>=0; cpos--)); do
      [[ "${BUFFER:$cpos:1}" == $'\n' ]] && break
    done

    local indent=$((CURSOR-cpos-1))

    # If the selection includes the last line, the cursor
    # will move up to above line. Otherwise the cursor will
    # keep in the same line.

    local hpos= # Line head position
    local rpos= # Reference position

    if (( $epos < $#BUFFER )); then
      # Get the head position of next line
      hpos=$((epos+1))
      rpos=$bpos
    else
      # Get the head position of above line
      for ((hpos=$((bpos-2)); $hpos>=0; hpos--)); do
        if [[ "${BUFFER:$hpos:1}" == $'\n' ]]; then
          break
        fi
      done
      if (( $hpos < -1 )); then
        hpos=-1
      fi
      hpos=$((hpos+1))
      rpos=$hpos
    fi

    # The cursor goes to the first non-blank character of that line, like
    # Vim (with 'startofline')
    for ((cpos=$hpos; $cpos<$#BUFFER; cpos++)); do
      [[ "${BUFFER:$cpos:1}" == [[:blank:]] ]] || break
    done

    cpos=$((rpos+cpos-hpos))
  fi

  reply=($bpos $epos $cpos)
}

# Yank characters of the marked region
function zvm_yank() {
  local -a reply; zvm_selection_region $1
  local ret=("${reply[@]}")
  local bpos=$ret[1] epos=$ret[2] cpos=$ret[3]
  CUTBUFFER=${BUFFER:$bpos:$((epos-bpos))}
  if [[ ${1:-$ZVM_MODE} == $ZVM_MODE_VISUAL_LINE ]]; then
    CUTBUFFER=${CUTBUFFER}$'\n'
  fi
  CURSOR=$bpos MARK=$epos
  zvm_store_cut yank
}

# Up case of the visual selection
# Change the case of the visual selection (whole lines in visual-line
# mode), the cursor moves to the beginning of the selection like Vim
function zvm_vi_change_case() {
  local how=$1 REPLY=
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_change_text $how
    zvm_exit_visual_mode ${2:-true}
    CURSOR=$ZVM_VISUAL_BLOCK_CURSOR ZVM_VISUAL_BLOCK_CURSOR=-1
    return
  fi
  local -a reply; zvm_selection_region
  local ret=("${reply[@]}")
  local bpos=${ret[1]} epos=${ret[2]}
  zvm_change_case_text $how "${BUFFER:$bpos:$((epos-bpos))}"
  BUFFER="${BUFFER:0:$bpos}${REPLY}${BUFFER:$epos}"
  zvm_exit_visual_mode ${2:-true}
  CURSOR=$bpos
}

# The text in upper case (upper), lower case (lower) or the other case
# (toggle), in REPLY: zvm_change_case_text <how> <text>
function zvm_change_case_text() {
  setopt local_options case_match
  local MATCH MBEGIN MEND match mbegin mend
  local content=$2 i=
  case $1 in
    upper) content=${(U)content};;
    lower) content=${(L)content};;
    *)
      for ((i=1; i<=$#content; i++)); do
        if [[ ${content[i]} =~ [A-Z] ]]; then
          content[i]=${(L)content[i]}
        elif [[ ${content[i]} =~ [a-z] ]]; then
          content[i]=${(U)content[i]}
        fi
      done
      ;;
  esac
  REPLY=$content
}

# Upcase the visual selection
function zvm_vi_up_case() {
  zvm_record_visual_change
  zvm_vi_change_case upper
}

# Downcase the visual selection
function zvm_vi_down_case() {
  zvm_record_visual_change
  zvm_vi_change_case lower
}

# Toggle the case of the visual selection
function zvm_vi_opp_case() {
  zvm_record_visual_change
  zvm_vi_change_case toggle
}

# Yank characters of the visual selection
function zvm_vi_yank() {
  local -a ranges=()
  if (( ZVM_VI_HIGHLIGHT_YANK_DURATION > 0 )) && $ZVM_VI_HIGHLIGHT_ENABLED; then
    local -a reply
    zvm_selection_ranges
    ranges=("${reply[@]}")
  fi
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_cut yank
  else
    zvm_yank
  fi
  zvm_exit_visual_mode ${1:-true}
  (( $#ranges )) && zvm_highlight_yank "${ranges[@]}"
  return 0
}

# The ranges of the visual selection in reply, "start end" each: one,
# or one for each line of a visual block
function zvm_selection_ranges() {
  if [[ $ZVM_MODE != $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_selection_region
    reply=("${reply[1]} ${reply[2]}")
    return
  fi
  zvm_visual_block_region
  local -a block=("${reply[@]}") ranges=()
  local -i i
  for ((i=3; i<$#block; i+=2)); do
    zvm_visual_block_part ${block[1]} ${block[2]} ${block[i]} ${block[i+1]}
    (( reply[2] > reply[1] )) && ranges+=("${reply[1]} ${reply[2]}")
  done
  reply=("${ranges[@]}")
}

# Put cutbuffer after the cursor
function zvm_vi_put_after() {
  local count=${NUMERIC:-1}
  local head= foot= REPLY
  zvm_register_content
  local content=$REPLY
  local offset=1

  if zvm_visual_block_text "$content"; then
    zvm_visual_block_put after "$content" $count
    zvm_highlight clear
    zvm_record_widget_repeat zvm_vi_put_after
    return
  fi

  if [[ ${content: -1} == $'\n' ]]; then
    local pos=${CURSOR}

    # Find the end of current line
    for ((; $pos<$#BUFFER; pos++)); do
      if [[ ${BUFFER:$pos:1} == $'\n' ]]; then
        pos=$pos+1
        break
      fi
    done

    head=${BUFFER:0:$pos}
    foot=${BUFFER:$pos}

    # If at end of buffer (no trailing newline), prepend one and drop trailing one
    if ! zvm_is_empty_line; then
      if [[ $pos == $#BUFFER ]]; then
        content=$'\n'${content:0:-1}
        pos=$pos+1
        head=${BUFFER:0:$pos}
        foot=${BUFFER:$pos}
      fi
    fi

    local repeated= i=
    for ((i=1; i<=count; i++)); do
      repeated+="$content"
    done

    offset=0
    BUFFER="${head}${repeated}${foot}"
    CURSOR=$pos
  else
    local char_at_cursor=${BUFFER:$CURSOR:1}

    # Special handling if cursor at an empty line
    if zvm_is_empty_line; then
      head="${BUFFER:0:$((CURSOR-1))}"
      foot="${BUFFER:$CURSOR}"
    else
      head="${BUFFER:0:$CURSOR}"
      foot="${BUFFER:$((CURSOR+1))}"
    fi

    local repeated= i=
    for ((i=1; i<=count; i++)); do
      repeated+="$content"
    done

    BUFFER="${head}${char_at_cursor}${repeated}${foot}"
    CURSOR=$CURSOR+$#repeated
  fi

  # Refresh display and highlight the put text
  zvm_highlight clear
  zvm_highlight_put $(($#head+$offset)) $(($#head+$#repeated+$offset))

  zvm_record_widget_repeat zvm_vi_put_after
}

# Put cutbuffer before the cursor
function zvm_vi_put_before() {
  local count=${NUMERIC:-1}
  local head= foot= REPLY
  zvm_register_content
  local content=$REPLY

  # Nothing to put
  [[ -z $content ]] && return

  if zvm_visual_block_text "$content"; then
    zvm_visual_block_put before "$content" $count
    zvm_highlight clear
    zvm_record_widget_repeat zvm_vi_put_before
    return
  fi

  if [[ ${content: -1} == $'\n' ]]; then
    local pos=$CURSOR

    # Find the beginning of current line
    for ((; $pos>0; pos--)); do
      if [[ "${BUFFER:$pos:1}" == $'\n' ]]; then
        pos=$pos+1
        break
      fi
    done

    # Check if it is an empty line
    if zvm_is_empty_line; then
      head=${BUFFER:0:$((pos-1))}
      foot=$'\n'${BUFFER:$pos}
      pos=$((pos-1))
    else
      head=${BUFFER:0:$pos}
      foot=${BUFFER:$pos}
    fi

    local repeated= i=
    for ((i=1; i<=count; i++)); do
      repeated+="$content"
    done

    BUFFER="${head}${repeated}${foot}"
    CURSOR=$pos
  else
    head="${BUFFER:0:$CURSOR}"
    foot="${BUFFER:$((CURSOR+1))}"

    local repeated= i=
    for ((i=1; i<=count; i++)); do
      repeated+="$content"
    done

    BUFFER="${head}${repeated}${BUFFER:$CURSOR:1}${foot}"
    CURSOR=$CURSOR+$#repeated
    CURSOR=$((CURSOR-1))
  fi

  # Refresh display and highlight the put text
  zvm_highlight clear
  zvm_highlight_put $#head $(($#head+$#repeated))

  zvm_record_widget_repeat zvm_vi_put_before
}

# Replace a selection
function zvm_replace_selection() {
  local -a reply; zvm_selection_region
  local ret=("${reply[@]}")
  local bpos=$ret[1] epos=$ret[2] cpos=$ret[3]
  local cutbuf=$1

  # If there's a replacement, we need to calculate cursor position
  if (( $#cutbuf > 0 )); then
    cpos=$(($bpos + $#cutbuf - 1))
  fi

  CUTBUFFER=${BUFFER:$bpos:$((epos-bpos))}

  # Check if it is visual line mode
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_LINE ]]; then
    if (( $epos < $#BUFFER )); then
      epos=$epos+1
    elif (( $bpos > 0 )); then
      bpos=$bpos-1
    fi
    CUTBUFFER=${CUTBUFFER}$'\n'
  fi

  BUFFER="${BUFFER:0:$bpos}${cutbuf}${BUFFER:$epos}"
  CURSOR=$cpos
  zvm_store_cut delete
}

# Replace characters of the visual selection
function zvm_vi_replace_selection() {
  local REPLY
  zvm_register_content
  zvm_record_visual_change
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_replace "$REPLY"
  else
    zvm_replace_selection "$REPLY"
  fi
  zvm_exit_visual_mode ${1:-true}
}

# Delete characters of the visual selection
function zvm_vi_delete() {
  zvm_record_visual_change
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_cut delete
  else
    zvm_replace_selection
  fi
  zvm_exit_visual_mode ${1:-true}
}

# Yank characters of the visual selection
function zvm_vi_change() {
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_insert c
    return
  fi
  [[ $ZVM_MODE != $ZVM_MODE_NORMAL ]] && zvm_record_visual_change '' true
  local -a reply; zvm_selection_region
  local ret=("${reply[@]}")
  local bpos=$ret[1] epos=$ret[2]

  CUTBUFFER=${BUFFER:$bpos:$((epos-bpos))}

  # Check if it is visual line mode
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_LINE ]]; then
    CUTBUFFER=${CUTBUFFER}$'\n'
  fi

  BUFFER="${BUFFER:0:$bpos}${BUFFER:$epos}"
  CURSOR=$bpos
  zvm_store_cut delete

  zvm_exit_visual_mode false
  zvm_select_vi_mode $ZVM_MODE_INSERT ${1:-true}
}

# Change characters from cursor to the end of current line
function zvm_vi_change_eol() {
  # (in visual block mode, the block to the end of every line)
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_to_eol
    zvm_vi_change
    return
  fi
  local bpos=$CURSOR epos=$CURSOR

  # Find the end of current line
  for ((; $epos<$#BUFFER; epos++)); do
    if [[ "${BUFFER:$epos:1}" == $'\n' ]]; then
      break
    fi
  done

  CUTBUFFER=${BUFFER:$bpos:$((epos-bpos))}
  BUFFER="${BUFFER:0:$bpos}${BUFFER:$epos}"

  zvm_store_cut delete
  zvm_record_change "${NUMERIC:-}" C true
  zvm_select_vi_mode $ZVM_MODE_INSERT
}

# Default handler for unhandled key events
function zvm_default_handler() {
  local MATCH MBEGIN MEND match mbegin mend
  # Filled in by zvm_navigation_handler
  local retval=
  local REPLY
  zvm_current_keys
  local keys=$REPLY
  local extra_keys=$1

  # Exit vi mode if keys is the escape keys (visual block mode's keys
  # have no prefix of the mode)
  zvm_escape_keys "$keys"
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK &&
    $REPLY == ('^['|${~ZVM_ESCAPE_PATTERNS[visual]}) ]]; then
    zvm_exit_visual_mode false
    zvm_reset_prompt
    ZVM_KEYS=${extra_keys}
    return
  fi
  # Esc read together with the keys typed after it (fast typing, a slow
  # machine, a terminal sending them at once) in visual mode: leave
  # visual mode, then handle those keys in normal mode, as in insert mode
  if [[ $ZVM_MODE == ($ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK) ]]; then
    local rest=$keys
    [[ $ZVM_MODE != $ZVM_MODE_VISUAL_BLOCK ]] && rest=${rest#[vV]}
    if [[ $rest == $'\e'?* ]]; then
      zvm_exit_visual_mode false
      zvm_reset_prompt
      ZVM_KEYS=${rest:1}${extra_keys}
      return
    fi
  fi
  case $REPLY in
    '^['|${~ZVM_ESCAPE_PATTERNS[insert]})
      local zvm_insert_keys=
      zvm_exit_insert_mode false
      zvm_reset_prompt
      ZVM_KEYS=${zvm_insert_keys}${extra_keys}
      return
      ;;
    [vV]'^['|[vV]${~ZVM_ESCAPE_PATTERNS[visual]})
      zvm_exit_visual_mode false
      zvm_reset_prompt
      ZVM_KEYS=${extra_keys}
      return
      ;;
  esac

  case "$KEYMAP" in
    vicmd)
      case "$keys" in
        [vV]c) zvm_vi_change false;;
        [vV]d) zvm_vi_delete false;;
        [vV]y) zvm_vi_yank false;;
        [vV]S) zvm_change_surround S;;
        [cdyvV]*)
          # We must loop util we meet a valid range action
          while :; do
            zvm_range_handler "${keys}${extra_keys}"
            case $? in
              $ZVM_RANGE_HANDLER_RET_OK)
                # The range action is handled successfully and exit
                break
                ;;
              $ZVM_RANGE_HANDLER_RET_CONTINUE)
                # Continue to ask to provide the action when we're
                # still in visual mode
                keys='v'; extra_keys=
                ;;
              $ZVM_RANGE_HANDLER_RET_PUSHBACK)
                # Push the keys onto the input stack of ZLE, it's
                # handled in zvm_readkeys_handler function
                zvm_exit_visual_mode false
                zvm_reset_prompt
                return
                ;;
              $ZVM_RANGE_HANDLER_RET_CANCEL)
                # Exit visual mode and cancel the range action
                zvm_exit_visual_mode false
                zvm_reset_prompt
                break
                ;;
            esac
          done
          ;;
        *)
          local i=
          for ((i=0;i<$#keys;i++)) do
            zvm_navigation_handler ${keys:$i:1}
            zvm_highlight
          done
          ;;
      esac
      ;;
    viins|main)
      # Keys that started a longer binding but didn't complete it (e.g.
      # `,` of a `,,` escape key, or `\` of `\ef`) end up here: type
      # them, whatever printable character they are
      if [[ "${keys:0:1}" == [[:print:]] ]]; then
        zvm_self_insert "${keys:0:1}"
        ZVM_KEYS="${keys:1}${extra_keys}"
        return
      elif [[ "${keys:0:1}" == $'\e' ]]; then
        local zvm_insert_keys=
        zvm_exit_insert_mode false
        ZVM_KEYS="${zvm_insert_keys}${keys:1}${extra_keys}"
        return
      fi
      ;;
    visual)
      ;;
  esac

  ZVM_KEYS=
}

# Read keys for retrieving and executing a widget
function zvm_readkeys_handler() {
  local REPLY
  local keymap=${1}
  local keys=${2:-$KEYS}
  local key=
  local widget=
  # Filled in by zvm_readkeys (via zvm_find_bindkey_widget)
  local -a retval=()

  # Get the keymap if keymap is empty
  if [[ -z $keymap ]]; then
    case "$ZVM_MODE" in
      $ZVM_MODE_INSERT) keymap=viins;;
      $ZVM_MODE_NORMAL) keymap=vicmd;;
      $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK) keymap=visual;;
    esac
  fi

  # (the time the keys took, for ZVM_DEBUG)
  [[ $ZVM_DEBUG == true ]] && local -F debug_start=$EPOCHREALTIME

  # Read keys and retrieve the widget
  zvm_readkeys $keymap $keys
  keys=${retval[1]}
  widget=${retval[2]}
  key=${retval[3]}

  ZVM_KEYS="${keys}"

  # If the widget is current handler, use the own widget of the keys when
  # they also start longer bindings (e.g. s of sd), otherwise we should
  # call the default handler
  if [[ "${widget}" == "${funcstack[1]}" ]]; then
    widget=${ZVM_NEX_KEY_WIDGETS[$keymap:$keys]}
    [[ $widget == zvm_default_handler ]] && widget=
  fi

  # If the widget isn't matched, we should call the default handler
  if [[ -z ${widget} ]]; then
    # Disable reset prompt action, as multiple calling this function
    # will cause potential line eaten issue.
    ZVM_RESET_PROMPT_DISABLED=true
    ZVM_RESET_PROMPT_SKIPPED=false

    zle zvm_default_handler -- "$key"

    ZVM_RESET_PROMPT_DISABLED=false

    # The handler may have switched mode (e.g. Esc leaving insert
    # mode), whose reset-prompt was skipped above. Run it once now,
    # so a prompt showing the mode (e.g. starship's) is redrawn.
    if $ZVM_RESET_PROMPT_SKIPPED; then
      ZVM_RESET_PROMPT_SKIPPED=false
      zvm_postpone_reset_prompt false true
    fi

    # Push back to the key input stack, and postpone reset prompt
    if [[ -n "$ZVM_KEYS" ]]; then
      # To prevent ZLE from error "not enough arguments for -U", the
      # parameter should be put after `--` symbols.
      zle -U -- "${ZVM_KEYS}"
    else
      # If there is any reset prompt, we need to execute for
      # prompt resetting.
      zvm_postpone_reset_prompt false
    fi
  elif [[ $widget == \"* ]]; then
    # A macro (bindkey -s): its keys are typed, then the key after them
    zle -U -- "${(g:ce:)${(Q)widget}}$key"
  else
    zle $widget
    # A key that didn't extend the matched keys (e.g. X after s, which
    # also starts sd, sr...) is handled after the widget
    if [[ -n "$key" ]]; then
      zle -U -- "$key"
    fi
  fi

  # A lone Esc is handled: a second one counts from now (leaving insert
  # mode the first time also binds the lazy keybindings, which can take
  # a while on a busy machine; see zvm_double_escape_binding)
  if [[ $keys == $'\e' ]] && (( ZVM_ESCAPE_TIME )); then
    ZVM_ESCAPE_TIME=${EPOCHREALTIME:-0}
  fi

  [[ $ZVM_DEBUG == true ]] &&
    zvm_debug_key $keymap "$keys" "${widget:-zvm_default_handler}" $debug_start

  ZVM_KEYS=
}

# Log a key sequence and the widget it ran (ZVM_DEBUG): the keymap, the
# keys, the widget, who defined it (an extension, "user", or "zvm" when
# not recorded) and, with the readkey handler, the time it took (from
# the first key, including waiting for the next ones)
function zvm_debug_key() {
  local keymap=$1 keys=$2 widget=$3 start=$4 REPLY=
  zvm_key_bytes "$keys"
  local owner=${${ZVM_DEFINED_BY[$keymap $REPLY]}%%$'\t'*}
  local msg="$keymap '${(V)keys}' -> $widget (${owner:-zvm})"
  if [[ -n $start ]]; then
    printf -v REPLY ' %.1fms' $(( (EPOCHREALTIME - start) * 1000 ))
    msg+=$REPLY
  fi
  zvm_debug_log "$msg"
}

# Write a line to ZVM_DEBUG_FILE when ZVM_DEBUG is true, with the time,
# the shell's PID and the vi mode: for extensions too
#   zvm_debug_log <message>
function zvm_debug_log() {
  [[ $ZVM_DEBUG == true ]] || return 0
  local now=${EPOCHREALTIME:-0} time=
  zmodload -F zsh/datetime b:strftime 2>/dev/null &&
    strftime -s time '%H:%M:%S' ${now%.*}
  print -r -- "${time:-${now%.*}}.${${now#*.}[1,3]} $$ [${ZVM_MODE:--}] $*" \
    >> $ZVM_DEBUG_FILE
}

# Paste with bracketed paste. zle's bracketed-paste reads the pasted text
# until a gap of KEYTIMEOUT, which the NEX engine sets to 0.01 seconds
# (and zle reads it once a line, so it can't be raised for a paste):
# text arriving slower (over ssh, or a long paste) would be left to run
# as keys (#353). Read the text up to the end of the paste here, waiting
# ZVM_KEYTIMEOUT as zle does by default, then give it to bracketed-paste
# (whichever widget it is, e.g. bracketed-paste-magic), which reads it
# back without waiting. It runs with -w, as WIDGET=bracketed-paste: one
# that pastes with `zle .$WIDGET` (bracketed-paste-url-magic) would
# otherwise call a widget .zvm_bracketed_paste that doesn't exist
function zvm_bracketed_paste() {
  local text= k=
  while :; do
    read -t $ZVM_KEYTIMEOUT -k 1 k || break
    text+=$k
    [[ $k == '~' && $text == *$'\e[201~' ]] && break
  done
  zle -U -- "$text"
  zle bracketed-paste -w -- "$@"
}

# Find and move cursor to next character
function zvm_find_and_move_cursor() {
  local char=$1
  local count=${2:-1}
  local forward=${3:-true}
  local skip=${4:-false}
  local cursor=$CURSOR

  [[ -z $char ]] && return 1

  # Find the specific character
  while :; do
    if $forward; then
      cursor=$((cursor+1))
      ((cursor > $#BUFFER)) && break
    else
      cursor=$((cursor-1))
      ((cursor < 0)) && break
    fi
    if [[ ${BUFFER[$cursor+1]} == $char ]]; then
      count=$((count-1))
    fi
    ((count == 0)) && break
  done

  [[ $count > 0 ]] && return 1

  # Skip the character
  if $skip; then
    if $forward; then
      cursor=$((cursor-1))
    else
      cursor=$((cursor+1))
    fi
  fi

  CURSOR=$cursor
}

# Handle the navigation action
function zvm_navigation_handler() {
  setopt local_options case_match
  local MATCH MBEGIN MEND match mbegin mend
  # Return if no keys provided
  [[ -z $1 ]] && return 1

  local keys=$1
  local count=
  local cmd=

  # Retrieve the calling command
  if [[ $keys =~ '^([1-9][0-9]*)?([fFtT].?)$' ]]; then
    count=${match[1]:-1}

    # The length of keys must be 2
    if (( ${#match[2]} < 2)); then
      zvm_enter_oppend_mode

      read -k 1 cmd
      keys+=$cmd

      local REPLY=; zvm_escape_keys "${keys[-1]}"
      case "$REPLY" in
        ${~ZVM_ESCAPE_PATTERNS[oppend]}) return 1;;
      esac

      zvm_exit_oppend_mode
    fi

    local forward=true
    local skip=false

    [[ ${keys[-2]} =~ '[FT]' ]] && forward=false
    [[ ${keys[-2]} =~ '[tT]' ]] && skip=true

    # Escape special characters (e.g. ', ", `, ~, ^, |, &, <space>)
    local key=${keys[-1]}
    if [[ $key =~ "['\\\"\`\~\^\|\#\&\*\;\}\(\)\<\>\ ]" ]]; then
      key=\\${key}
    fi

    cmd=(zvm_find_and_move_cursor $key $count $forward $skip)
    count=1
  # Handle G command (line N, or the last line)
  elif [[ $keys =~ '^([1-9][0-9]*)?G$' ]]; then
    local -a reply; zvm_line_number
    local lines=("${reply[@]}")
    cmd=(zvm_goto_line ${match[1]:-${lines[2]}})
    count=1
  # Handle gg command (line N, or the first line)
  elif [[ $keys =~ '^([1-9][0-9]*)?gg$' ]]; then
    cmd=(zvm_goto_line ${match[1]:-1})
    count=1
  # Handle _ command (the first non-blank character N-1 lines down)
  elif [[ $keys =~ '^([1-9][0-9]*)?_$' ]]; then
    local -a reply; zvm_line_number
    local lines=("${reply[@]}")
    cmd=(zvm_goto_line $((lines[1] + ${match[1]:-1} - 1)))
    count=1
  # Handle gj and gk commands (screen rows)
  elif [[ $keys =~ '^([1-9][0-9]*)?g([jk])$' ]]; then
    cmd=(zvm_screen_line_move ${match[2]} ${match[1]:-1})
    count=1
  # Handle ge and gE commands
  elif [[ $keys =~ '^([1-9][0-9]*)?g([eE])$' ]]; then
    count=${match[1]:-1}
    if [[ ${match[2]} == e ]]; then
      cmd=(zvm_vi_word_move ge)
    else
      cmd=(zle vi-backward-blank-word-end)
    fi
  else
    count=${keys:0:-1}
    case ${keys: -1} in
      '^') cmd=(zle vi-first-non-blank);;
      '$') cmd=(zle vi-end-of-line);;
      ' ') cmd=(zle vi-forward-char);;
      '0') cmd=(zle vi-digit-or-beginning-of-line);;
      'h') cmd=(zle vi-backward-char);;
      'j') cmd=(zle down-line-or-history);;
      'k') cmd=(zle up-line-or-history);;
      'l') cmd=(zle vi-forward-char);;
      'w') cmd=(zvm_vi_word_move w);;
      'W') cmd=(zle vi-forward-blank-word);;
      'e') cmd=(zvm_vi_word_move e);;
      'E') cmd=(zle vi-forward-blank-word-end);;
      'b') cmd=(zvm_vi_word_move b);;
      'B') cmd=(zle vi-backward-blank-word);;
      '%') cmd=(zvm_move_around_surround);;
    esac
  fi

  # Check widget if the widget is empty
  if [[ -z $cmd ]]; then
    return 0
  fi

  # Check if keys includes the count
  if [[ ! $count =~ ^[0-9]+$ ]]; then
    count=1
  fi

  zvm_repeat_command "$cmd" $count
  local exit_code=$?

  if [[ $exit_code == 0 ]]; then
    retval=$keys
  fi

  return $exit_code
}

# The motions an operator (c, d, y, g~, gu, gU, >, <) takes, and their type,
# as in Vim: exclusive (the text up to the motion's end, not the
# character there), inclusive (with it) or linewise (whole lines). Run by
# zvm_motion.
typeset -gA ZVM_MOTION_TYPES=(
  w exclusive  W exclusive  b exclusive  B exclusive
  e inclusive  E inclusive  ge inclusive  gE inclusive
  h exclusive  l exclusive  ' ' exclusive
  0 exclusive  '^' exclusive  '|' exclusive  '$' inclusive
  f inclusive  t inclusive  F exclusive  T exclusive
  ';' find  ',' find
  '%' inclusive
  # a search: / or ? and the text typed
  / exclusive  '?' exclusive
  j linewise  k linewise  '+' linewise  '-' linewise  _ linewise
  gj exclusive  gk exclusive
  G linewise  gg linewise
  # the operator typed twice (dd, cc, yy): count lines, the cursor's first
  c linewise  d linewise  y linewise
)

# The motion of the keys (for f, t, F and T, without their character,
# for / and ? without the text searched), in REPLY; returns 1 if they aren't a motion an operator takes
function zvm_motion_name() {
  REPLY=$1
  [[ $REPLY == [fFtT]? || $REPLY == [/?]* ]] && REPLY=${REPLY[1]}
  (( ${+ZVM_MOTION_TYPES[$REPLY]} ))
}

# The line of a position: reply=(start end line), the end being its
# newline (or the end of the buffer), the line counted from 0
function zvm_line_at() {
  local -i pos=$1
  local nl=$'\n' head=${BUFFER:0:$pos} tail=${BUFFER:$pos}
  local nls=${head//[^$nl]/}
  # The parts of the line before and after the position (not measured
  # as ${#${...}}: zsh before 5.7 gives 1 for an empty result)
  head=${head##*$nl} tail=${tail%%$nl*}
  reply=($(( pos - $#head )) $(( pos + $#tail )) ${#nls})
}

# The start of line n (from 0, clamped to the buffer) in REPLY
function zvm_line_start() {
  local -i n=$1 pos=0
  local nl=$'\n'
  while (( n-- > 0 )); do
    local -i next=${BUFFER[(ib:pos+1:)$nl]}
    (( next > $#BUFFER )) && break
    pos=$next
  done
  REPLY=$pos
}

# The first non-blank character of the line starting at a position, in
# REPLY
function zvm_first_non_blank() {
  local nl=$'\n' line=${BUFFER:$1}
  line=${line%%$nl*}
  local blanks=${line%%[^[:blank:]]*}
  REPLY=$(( $1 + $#blanks ))
}

# The width of the prompt's last line as the terminal shows it (without
# its escape sequences), plus $PREDISPLAY: where the buffer starts on the
# screen, in REPLY
function zvm_prompt_width() {
  local MATCH MBEGIN MEND
  setopt localoptions extendedglob
  local nl=$'\n' esc=$'\e' bel=$'\a'
  local p=${(%%)PS1}
  p=${p##*$nl}
  # CSI sequences (colours...), then OSC ones (titles, links...)
  p=${p//$esc\[[0-9:;<=>?]#[ -\/]#[@-~]/}
  p=${p//$esc\][^$bel$esc]#($bel|$esc\\)/}
  REPLY=$(( ${(m)#p} + ${(m)#PREDISPLAY} ))
}

# Where zle draws each position of the buffer (0 to its length) on the
# screen, wrapping at $COLUMNS: in the caller's rows and cols arrays, at
# index position+1, the row counted from the prompt's last line
function zvm_screen_layout() {
  local REPLY ch
  zvm_prompt_width
  local -i width=${COLUMNS:-80} r=0 c=$REPLY w i
  (( width > 0 )) || width=80
  (( c >= width )) && (( r = c / width, c %= width ))
  rows=() cols=()
  for (( i = 1; i <= $#BUFFER; i++ )); do
    ch=${BUFFER[i]}
    if [[ $ch == $'\n' ]]; then
      rows+=($r) cols+=($c)
      (( r++, c = 0 ))
      continue
    fi
    case $ch in
      # (zle draws a tab up to the next tab stop, a control character
      # as ^X)
      $'\t') (( w = 8 - c % 8 ));;
      [[:cntrl:]]) w=2;;
      *) w=${(m)#ch};;
    esac
    # A character that doesn't fit at the end of a row goes on the next
    (( c + w > width )) && (( r++, c = 0 ))
    rows+=($r) cols+=($c)
    (( c += w ))
  done
  (( c >= width )) && (( r++, c = 0 ))
  rows+=($r) cols+=($c)
}

# The screen column gj and gk keep while they follow each other (-1:
# none), the cursor they left, and how many redraws ago (the next command
# but gj and gk forgets the column)
typeset -gi ZVM_SCREEN_COLUMN=-1 ZVM_SCREEN_CURSOR=-1 ZVM_SCREEN_AGE=0

# gj and gk: move the cursor count rows down (j) or up (k) on the screen,
# as zle draws the buffer, wrapped lines too: to the same screen column,
# or the last character of a row that ends before it. As far as there are
# rows; returns 1 when there are none.
#   zvm_screen_line_move <j or k> <count>
function zvm_screen_line_move() {
  local dir=$1
  local -i count=${2:-1}
  local -a rows cols
  zvm_screen_layout
  local -i len=$#BUFFER row=${rows[CURSOR+1]} col=${cols[CURSOR+1]} p
  # Successive gj and gk keep the column they started from
  if (( ZVM_SCREEN_COLUMN >= 0 && ZVM_SCREEN_AGE <= 1 &&
    CURSOR == ZVM_SCREEN_CURSOR )); then
    col=$ZVM_SCREEN_COLUMN
  fi
  # The positions the cursor can be on: a character (not a newline, nor
  # the NUL visual mode puts at the end), or an empty line
  local -a valid
  local nl=$'\n'
  for (( p = 0; p <= len; p++ )); do
    if (( p < len )) && [[ ${BUFFER[p+1]} != ($nl|$'\0') ]]; then
      valid+=($p)
    elif (( p == 0 )) || [[ ${BUFFER[p]} == $nl ]]; then
      (( p == len )) || [[ ${BUFFER[p+1]} == $nl ]] && valid+=($p)
    fi
  done
  (( $#valid )) || return 1
  local -i first=${rows[valid[1]+1]} last=${rows[valid[-1]+1]} target
  if [[ $dir == j ]]; then
    (( target = row + count > last ? last : row + count ))
  else
    (( target = row - count < first ? first : row - count ))
  fi
  (( target == row )) && return 1
  # The last position on the row at or before the column, else the
  # row's first (a column inside the prompt)
  local -i pos=-1
  for p in $valid; do
    (( rows[p+1] < target )) && continue
    (( rows[p+1] > target )) && break
    (( pos < 0 || cols[p+1] <= col )) && pos=$p
  done
  (( pos < 0 )) && return 1
  CURSOR=$pos
  ZVM_SCREEN_COLUMN=$col ZVM_SCREEN_CURSOR=$CURSOR ZVM_SCREEN_AGE=0
  return 0
}

# Whether ZVM_VI_WORD_CHARS isn't zle's own word characters (letters,
# digits and _), so zle's word text objects can't be used
function zvm_custom_word_chars() {
  [[ $ZVM_VI_WORD_CHARS != '[:alnum:]_' ]]
}

# Whether a character is a word character (ZVM_VI_WORD_CHARS)
function zvm_is_word_char() {
  [[ -n $1 && $1 == [${~ZVM_VI_WORD_CHARS}] ]]
}

# The class of a character for the vi word motions, as zle's own:
# 0 blank (space or tab), 1 word (ZVM_VI_WORD_CHARS), 2 punctuation,
# 3 anything else (a newline, the end of the buffer), in REPLY
function zvm_word_class() {
  if [[ $1 == [[:blank:]] ]]; then
    REPLY=0
  elif zvm_is_word_char "$1"; then
    REPLY=1
  elif [[ $1 == [[:punct:]] ]]; then
    REPLY=2
  else
    REPLY=3
  fi
}

# Move the cursor by count words (w, e, b and ge), the same steps as
# zle's vi-forward-word, vi-forward-word-end, vi-backward-word and
# vi-backward-word-end, but with ZVM_VI_WORD_CHARS as the word characters
# (zle's are fixed), and ge with a count going as far as it can, as in
# Vim (zle's doesn't move when the count goes past the start)
#   zvm_vi_word_move <w, e, b or ge> <count>
function zvm_vi_word_move() {
  local -i count=${2:-1}
  local nl=$'\n' REPLY
  local -i p=$CURSOR q n=$#BUFFER lines cc
  while (( count-- > 0 )); do
    case $1 in
      w)
        zvm_word_class "${BUFFER:$p:1}"; cc=$REPLY
        while (( p != n )); do
          zvm_word_class "${BUFFER:$p:1}"
          (( REPLY == cc )) || break
          (( p++ ))
        done
        lines=0
        [[ ${BUFFER:$p:1} == $nl ]] && lines=1
        while (( p != n && lines < 2 )) && [[ ${BUFFER:$p:1} == [[:blank:]$nl] ]]; do
          (( p++ ))
          [[ ${BUFFER:$p:1} == $nl ]] && (( lines++ ))
        done
        ;;
      e)
        while (( p != n )); do
          [[ ${BUFFER:$((p+1)):1} == [[:blank:]$nl] ]] || break
          (( p++ ))
        done
        if (( p != n )); then
          q=$(( p + 1 ))
          zvm_word_class "${BUFFER:$q:1}"; cc=$REPLY
          while :; do
            p=$q
            (( p == n )) && break
            (( q++ ))
            zvm_word_class "${BUFFER:$q:1}"
            (( REPLY == cc )) || break
          done
        fi
        ;;
      b)
        lines=0
        while (( p )); do
          (( p-- ))
          [[ ${BUFFER:$p:1} == [[:blank:]$nl] ]] || break
          [[ ${BUFFER:$p:1} == $nl ]] && (( lines++ ))
          if (( lines == 2 )); then
            (( p++ ))
            break
          fi
        done
        if (( p )); then
          q=$p
          zvm_word_class "${BUFFER:$q:1}"; cc=$REPLY
          while :; do
            p=$q
            (( p == 0 )) && break
            (( q-- ))
            [[ ${BUFFER:$q:1} == [[:blank:]$nl] ]] && break
            zvm_word_class "${BUFFER:$q:1}"
            (( REPLY == cc )) || break
          done
        fi
        ;;
      ge)
        (( p )) || break
        zvm_word_class "${BUFFER:$p:1}"; cc=$REPLY
        (( p-- ))
        while (( p )); do
          [[ ${BUFFER:$p:1} == [[:blank:]] ]] && break
          zvm_word_class "${BUFFER:$p:1}"
          (( REPLY == cc )) || break
          (( p-- ))
        done
        while (( p )) && [[ ${BUFFER:$p:1} == [[:blank:]] ]]; do
          (( p-- ))
        done
        ;;
    esac
  done
  CURSOR=$p
  return 0
}

# The word motions as widgets, for normal and visual mode
function zvm_vi_forward_word() { zvm_vi_word_move w ${NUMERIC:-1} }
function zvm_vi_forward_word_end() { zvm_vi_word_move e ${NUMERIC:-1} }
function zvm_vi_backward_word() { zvm_vi_word_move b ${NUMERIC:-1} }
function zvm_vi_backward_word_end() { zvm_vi_word_move ge ${NUMERIC:-1} }

# Move the cursor by a motion, the way an operator uses it:
#   zvm_motion <motion> <count> [<count given: true or false>]
# The motion's type is put in REPLY. Returns 1 if the motion fails (e.g.
# f with no such character), in which case the operator does nothing.
function zvm_motion() {
  local motion=$1
  local -i count=$2 start=$CURSOR
  local given=${3:-true}
  local -a reply
  zvm_motion_name "$motion" || return 1
  local type=${ZVM_MOTION_TYPES[$REPLY]}
  zvm_line_at $CURSOR
  local -i bol=${reply[1]} eol=${reply[2]} line=${reply[3]}
  case $motion in
    w) zvm_vi_word_move w $count;;
    W) zle vi-forward-blank-word -n $count;;
    e) zvm_vi_word_move e $count;;
    E) zle vi-forward-blank-word-end -n $count;;
    b) zvm_vi_word_move b $count;;
    B) zle vi-backward-blank-word -n $count;;
    ge) zvm_vi_word_move ge $count;;
    gE) zle vi-backward-blank-word-end -n $count;;
    h) (( CURSOR = start - count < bol ? bol : start - count ));;
    l|' ') (( CURSOR = start + count > eol ? eol : start + count ));;
    0) CURSOR=$bol;;
    '^') zvm_first_non_blank $bol; CURSOR=$REPLY;;
    '|')
      # Column count, or the last character of a shorter line
      (( CURSOR = bol + count - 1 ))
      (( CURSOR >= eol )) && (( CURSOR = eol > bol ? eol - 1 : bol ))
      ;;
    '$')
      # The end of the line count-1 lines down
      zvm_line_start $(( line + count - 1 ))
      zvm_line_at $REPLY
      (( reply[3] - line == count - 1 )) || return 1
      if (( reply[2] == reply[1] )); then
        # An empty line: nothing up to its end
        CURSOR=${reply[1]}
        (( count == 1 )) && type=exclusive
      else
        CURSOR=$(( reply[2] - 1 ))
      fi
      ;;
    [fFtT]?)
      # (not named widgets: a local would hide zle's $widgets from the
      # widget called, and a wrapper of it, as zsh-autosuggestions', that
      # looks up the original widget there would find none and do nothing)
      local -A finds=(f vi-find-next-char t vi-find-next-char-skip
        F vi-find-prev-char T vi-find-prev-char-skip)
      # zle's own find, so that ; and , repeat it (it reads the character)
      zle -U -- "${motion[2]}"
      zle ${finds[${motion[1]}]} -n $count || return 1
      ;;
    ';'|',')
      if [[ $motion == ';' ]]; then
        zle vi-repeat-find -n $count || return 1
      else
        zle vi-rev-repeat-find -n $count || return 1
      fi
      # Inclusive as f and t forward, exclusive as F and T backward
      (( CURSOR == start )) && return 1
      (( CURSOR > start )) && type=inclusive || type=exclusive
      ;;
    '%')
      zvm_move_around_surround
      (( CURSOR == start )) && return 1
      ;;
    [/?]*)
      zvm_search ${motion[1]} "${motion:1}" $count || return 1
      ;;
    j|'+'|k|'-'|_|[cdy])
      # Lines down (up), as far as there are (none: the motion fails)
      local nl=$'\n'
      local nls=${BUFFER//[^$nl]/}
      local -i last=$#nls target
      case $motion in
        k|'-') (( target = line - count < 0 ? 0 : line - count ));;
        _|[cdy]) (( target = line + count - 1 ));;
        *) (( target = line + count ));;
      esac
      (( target > last )) && target=last
      [[ $motion == [jk+-] ]] && (( target == line )) && return 1
      zvm_line_start $target
      if [[ $motion == [jk] ]]; then
        # Keep the column, as far as the line goes
        zvm_line_at $REPLY
        (( CURSOR = reply[1] + start - bol ))
        (( CURSOR > reply[2] )) && CURSOR=${reply[2]}
      else
        zvm_first_non_blank $REPLY
        CURSOR=$REPLY
      fi
      type=linewise
      ;;
    gj|gk) zvm_screen_line_move ${motion[2]} $count || return 1;;
    G|gg)
      # Line count when given, else the last (G) or the first (gg)
      local -i target=0
      if $given; then
        target=$(( count - 1 ))
      elif [[ $motion == G ]]; then
        local nl=$'\n'
        local nls=${BUFFER//[^$nl]/}
        target=$#nls
      fi
      zvm_line_start $target
      zvm_first_non_blank $REPLY
      CURSOR=$REPLY
      ;;
    *) return 1;;
  esac
  # A word motion that can't move fails (e.g. b at the start)
  [[ $motion == (w|W|e|E|b|B|ge|gE) ]] && (( CURSOR == start )) && return 1
  REPLY=$type
}

# The pattern searched last by / or ?, and which of them searched it
typeset -g ZVM_SEARCH_TEXT= ZVM_SEARCH_DIR=/

# Turn a Vim search pattern (the default, 'magic' syntax) into an
# extended regular expression matched at the start of a string, in REPLY:
# . * [...] ^ $ \+ \? \= \(\) \| \{n,m} \s \S \d \D \w \W \a \t \n. Other
# characters, and the ones special only in a regular expression (+ ? ( )
# | { }), match themselves.
function zvm_search_regex() {
  local pat=$1 out= c n
  local -i i=1 len=$#pat
  local -A classes=(s '[[:blank:]]' S '[^[:blank:]]' d '[0-9]' D '[^0-9]'
    w '[[:alnum:]_]' W '[^[:alnum:]_]' a '[[:alpha:]]' t $'\t' n $'\n')
  while (( i <= len )); do
    c=${pat[i]}
    if [[ $c == \\ ]] && (( i < len )); then
      (( i++ ))
      n=${pat[i]}
      case $n in
        [+\(\)\|]) out+=$n;;
        [?=]) out+='?';;
        '{')
          # \{n,m}: copied up to its }
          out+='{'
          while (( i < len )) && [[ ${pat[i+1]} != '}' ]]; do
            (( i++ )); out+=${pat[i]}
          done
          (( i < len )) && { (( i++ )); out+='}' }
          ;;
        [\<\>]) ;;
        *)
          if (( ${+classes[$n]} )); then
            out+=${classes[$n]}
          else
            out+=\\$n
          fi
          ;;
      esac
    elif [[ $c == '[' ]] && [[ ${pat:$i} == *']'* ]]; then
      # A bracket expression, copied as it is (] first is one of its
      # characters)
      out+=$c
      (( i++ ))
      [[ ${pat[i]} == '^' ]] && { out+='^'; (( i++ )) }
      [[ ${pat[i]} == ']' ]] && { out+=']'; (( i++ )) }
      while (( i <= len )) && [[ ${pat[i]} != ']' ]]; do
        out+=${pat[i]}; (( i++ ))
      done
      out+=']'
    elif [[ $c == '^' ]] && (( i == 1 )); then
      out+='^'
    elif [[ $c == '$' ]] && (( i == len )); then
      out+='$'
    elif [[ $c == [.*] ]]; then
      out+=$c
    else
      # Literal: escape what is special in a regular expression
      [[ $c == [\^\$+?\(\)\|\{\}\]\\] ]] && out+=\\
      out+=$c
    fi
    (( i++ ))
  done
  REPLY=$out
}

# Whether a Vim search pattern (from zvm_search_regex) matches at a
# position: zvm_search_at <pos> <regex>. ^ and $ match at the start and
# end of a line.
function zvm_search_at() {
  local MATCH MBEGIN MEND match mbegin mend
  local -i pos=$1
  local re=$2
  if [[ $re == '^'* ]]; then
    (( pos == 0 )) || [[ ${BUFFER:$((pos-1)):1} == $'\n' ]] || return 1
    re=${re:1}
  fi
  [[ $re == *'$' && $re != *'\$' ]] && re="${re%\$}(\$|"$'\n'")"
  [[ ${BUFFER:$pos} =~ "^($re)" ]]
}

# Move the cursor to the count-th match of a Vim search pattern forward
# (/) or backward (?), wrapping around the end of the buffer as Vim does
# by default. No pattern searches the last one again. Returns 1 when
# there is no match.
function zvm_search() {
  local dir=$1 text=${2:-$ZVM_SEARCH_TEXT} REPLY
  local -i count=${3:-1} pos=$CURSOR size=$#BUFFER n i k found
  [[ -n $text ]] || return 1
  # n and N search the last pattern again, keeping its direction
  [[ -n $2 ]] && ZVM_SEARCH_DIR=$dir
  ZVM_SEARCH_TEXT=$text
  zvm_search_regex "$text"
  local re=$REPLY
  for (( n = 0; n < count; n++ )); do
    found=0
    for (( k = 1; k <= size; k++ )); do
      if [[ $dir == / ]]; then
        (( i = (pos + k) % size ))
      else
        (( i = (pos - k + size) % size ))
      fi
      zvm_search_at $i "$re" && { found=1; break }
    done
    (( found )) || return 1
    pos=i
  done
  CURSOR=$pos
}

# Read the text to search after / or ?, shown with it below the line:
# zvm_read_search <typed so far, from the / or ?>. The text after the /
# or ? in REPLY, up to Enter; Esc, or Backspace with nothing typed,
# cancels (returns 1).
function zvm_read_search() {
  local text=$1 key
  while :; do
    # (zle -R: show it now, zle only redraws after the widget)
    zle -M "$text"
    zle -R
    zvm_update_cursor
    read -k 1 key
    case $key in
      $'\e') zle -M ''; return 1;;
      $'\r'|$'\n') break;;
      $'\x7f'|$'\b')
        (( $#text > 1 )) || { zle -M ''; return 1 }
        text=${text:0:-1}
        ;;
      *) text+=$key;;
    esac
  done
  zle -M ''
  REPLY=${text:1}
}

# / and ? with ZVM_VI_SEARCH_IN_BUFFER: move to the count-th match of a
# pattern in the buffer (all the lines of the command), forward or
# backward (Enter alone searches the last pattern again)
function zvm_vi_search_forward_in_buffer() {
  local REPLY
  zvm_read_search / || return 0
  zvm_search / "$REPLY" ${NUMERIC:-1}
}

function zvm_vi_search_backward_in_buffer() {
  local REPLY
  zvm_read_search '?' || return 0
  zvm_search '?' "$REPLY" ${NUMERIC:-1}
}

# n and N with ZVM_VI_SEARCH_IN_BUFFER: search the last pattern again, in
# the same (n) or the other (N) direction
function zvm_vi_search_next_in_buffer() {
  zvm_search $ZVM_SEARCH_DIR '' ${NUMERIC:-1}
}

function zvm_vi_search_prev_in_buffer() {
  local dir=/
  [[ $ZVM_SEARCH_DIR == / ]] && dir='?'
  zvm_search $dir '' ${NUMERIC:-1}
}

# The range an operator works on with a motion:
#   zvm_operator_range <operator> <motion> <count> [<count given>]
#     [<force: v, V or CTRL-V>]
# reply=(start end type cursor) in the caller's reply: the text from
# start up to end (not included), whole lines when the type is linewise,
# a block from the cursor to where the motion went when it is block, and
# where the motion moved the cursor. The cursor itself doesn't move.
# Returns 1 when the motion fails; a range that covers nothing (e.g. $ on
# an empty line) has the same start and end. A force makes the motion
# characterwise (v: linewise becomes exclusive, and exclusive and
# inclusive swap), linewise (V) or blockwise (CTRL-V), as in Vim.
function zvm_operator_range() {
  local op=$1 motion=$2
  local -i count=$3 start=$CURSOR end
  local given=${4:-true} force=$5 type REPLY
  local -i size=$#BUFFER

  # cw and cW in a word change up to its end, as ce and cE do, but a
  # word that ends at the cursor counts as one already
  if [[ $op == c && $motion == [wW] && ${BUFFER:$start:1} == [^[:space:]] ]]; then
    local next=${BUFFER:$((start+1)):1} here=${BUFFER:$start:1}
    local -i at_end=0
    if [[ -z $next || $next == [[:space:]] ]]; then
      at_end=1
    elif [[ $motion == w ]]; then
      zvm_is_word_char "$here" && ! zvm_is_word_char "$next" && at_end=1
      ! zvm_is_word_char "$here" && zvm_is_word_char "$next" && at_end=1
    fi
    end=$start
    if (( count - at_end > 0 )); then
      if [[ $motion == w ]]; then
        zvm_vi_word_move e $(( count - at_end ))
      else
        zle vi-forward-blank-word-end -n $(( count - at_end ))
      fi
      end=$CURSOR
      CURSOR=$start
    fi
    type=inclusive
  else
    # Word motions may end past the last character: give them room (it
    # also keeps zsh-autosuggestions' suggestion out of their way)
    local room=false
    [[ $motion == (w|W|e|E|b|B|ge|gE) ]] && room=true
    $room && BUFFER+=$'\0'
    zvm_motion "$motion" $count $given
    local -i ok=$?
    type=$REPLY end=$CURSOR
    $room && BUFFER[-1]=''
    CURSOR=$start
    (( ok == 0 )) || return 1
    (( end > size )) && end=size
  fi

  local -i from=start to=end
  (( end < start )) && from=end to=start
  local nl=$'\n'

  # w and W over the end of a line stop at the end of the last word moved
  # over, not at the first one of the next line
  if [[ $type == exclusive && $motion == [wW] &&
    ${BUFFER:$from:$((to-from))} == *$nl* ]]; then
    local moved=${BUFFER:$from:$((to-from))}
    local rest=${moved##*$nl}
    [[ -z ${rest//[[:blank:]]/} ]] && (( to -= $#rest + 1 ))
  fi

  case $force in
    v)
      if [[ $type != exclusive ]]; then
        type=exclusive
      elif (( to > from )) && [[ ${BUFFER:$((to-1)):1} != $nl ]] &&
        { (( to == size )) || [[ ${BUFFER:$to:1} == $nl ]] }; then
        # (an exclusive end at the end of a line, as l and w get there,
        # is the last character, inclusive, to Vim: now left out)
        (( to-- ))
      else
        type=inclusive
      fi
      ;;
    V) type=linewise;;
    $'\x16') type=block;;
  esac

  case $type in
    inclusive)
      (( to++ ))
      (( to > size )) && to=size
      ;;
    exclusive)
      # Ending at the start of a line, the range ends with the line
      # before; starting at or before its first non-blank character too,
      # it takes whole lines
      if (( to > from )) && [[ ${BUFFER:$((to-1)):1} == $nl ]] &&
        [[ ${BUFFER:$from:$((to-from))} == *$nl* ]]; then
        (( to-- ))
        zvm_line_at $from
        zvm_first_non_blank ${reply[1]}
        (( from <= REPLY )) && type=linewise
      fi
      ;;
  esac

  if [[ $type == linewise ]]; then
    zvm_line_at $from
    from=${reply[1]}
    zvm_line_at $to
    to=${reply[2]}
  fi
  reply=($from $to $type $end)
}

# Apply an operator (c, d or y) with a motion: zvm_operator_motion
# <operator> <motion> <count> [<count given>]. Returns 1 if the motion
# fails (nothing is done), otherwise the operator is done or, while only
# selecting a range (ZVM_RANGE_SELECT_ONLY), the range is selected.
function zvm_operator_motion() {
  local -a reply
  # (for zvm_store_cut)
  local zvm_cut_motion=$2
  zvm_operator_range "$@" || return 1
  zvm_operator_apply $1 ${reply[1]} ${reply[2]} ${reply[3]} ${reply[4]}
}

# Apply an operator to a range: zvm_operator_apply <operator> <start>
# <end> <type> <where the motion went>, the range being from start up to
# end (not included), whole lines when the type is linewise
function zvm_operator_apply() {
  local op=$1 type=$4
  local -i start=$CURSOR from=$2 to=$3 end=$5
  local -a reply

  # Shifting takes the lines of the range, even an empty one (>0 at the
  # start of a line)
  if [[ $op == ('>'|'<') ]]; then
    $ZVM_RANGE_SELECT_ONLY && return 1
    (( to > from )) && (( to-- ))
    zvm_shift_lines $op $from $to
    return 0
  fi

  # A block from the cursor to where the motion went (CTRL-V)
  if [[ $type == block ]]; then
    zvm_select_vi_mode $ZVM_MODE_VISUAL_BLOCK false
    MARK=$start CURSOR=$end
    $ZVM_RANGE_SELECT_ONLY && return 0
    zvm_operator_selection $op
    return 0
  fi

  # Nothing to work on: c still changes (enters insert mode)
  if [[ $type != linewise ]] && (( to <= from )); then
    $ZVM_RANGE_SELECT_ONLY && return 1
    [[ $op == c ]] && zvm_select_vi_mode $ZVM_MODE_INSERT
    return 0
  fi

  if [[ $type == linewise ]]; then
    zvm_select_vi_mode $ZVM_MODE_VISUAL_LINE false
    # (the end of the last line, which visual-line mode takes whole)
    MARK=$from CURSOR=$to
  else
    zvm_select_vi_mode $ZVM_MODE_VISUAL false
    MARK=$from CURSOR=$(( to - 1 ))
  fi

  $ZVM_RANGE_SELECT_ONLY && return 0

  zvm_operator_selection $op
  # Text yanked or whose case changed: the cursor goes to its start. For
  # lines, to where the motion went when it went back (a yank: when it
  # went to a line above), else it stays
  if [[ $op == (y|g~|gu|gU) ]]; then
    if [[ $type == linewise ]]; then
      local -i back=$start
      if [[ $op == y ]]; then
        zvm_line_at $start
        back=${reply[1]}
      fi
      (( end < back )) && CURSOR=$end || CURSOR=$start
    else
      CURSOR=$from
    fi
  fi
  return 0
}

# The class of the character at a position for iw (blank, word or
# other characters) or iW (blank or not), in REPLY
function zvm_char_class() {
  local c=${BUFFER:$1:1}
  if [[ $c == [[:blank:]] ]]; then
    REPLY=0
  elif [[ $2 == W ]] || zvm_is_word_char "$c"; then
    REPLY=1
  else
    REPLY=2
  fi
}

# iw or aw in visual mode with custom word characters: select the object
# at the cursor, or extend the selection by it after the cursor
#   zvm_visual_word_object <iw or aw> <count>
function zvm_visual_word_object() {
  local -a reply
  local -i cursor=$CURSOR mark=$MARK
  (( MARK != CURSOR && CURSOR < $#BUFFER )) && (( CURSOR++ ))
  if ! zvm_text_object $1 $2; then
    CURSOR=$cursor
    return 1
  fi
  (( mark == cursor )) && MARK=${reply[1]}
  CURSOR=$(( reply[2] - 1 ))
  zvm_highlight
  return 0
}

# iw and aw in visual mode: zle's own, unless the word characters are
# custom
function zvm_visual_select_in_word() {
  if zvm_custom_word_chars; then
    zvm_visual_word_object iw ${NUMERIC:-1}
  else
    zle select-in-word
  fi
}
function zvm_visual_select_a_word() {
  if zvm_custom_word_chars; then
    zvm_visual_word_object aw ${NUMERIC:-1}
  else
    zle select-a-word
  fi
}

# The range of a text object worked out here, in the caller's reply as
# (start end type), the end not included: iw and iW with a count (each
# counts a word or the blanks between words, on the cursor's line), ip
# and ap. Returns 1 when there is no such object.
function zvm_text_object() {
  local obj=$1
  local -i count=${2:-1} n cls
  case $obj in
    i[wW])
      zvm_line_at $CURSOR
      local -i bol=${reply[1]} eol=${reply[2]} from=$CURSOR to=$CURSOR
      (( eol > bol )) || return 1
      zvm_char_class $from ${obj[2]}; cls=$REPLY
      while (( from > bol )); do
        zvm_char_class $(( from - 1 )) ${obj[2]}
        (( REPLY == cls )) || break
        (( from-- ))
      done
      for (( n = 0; n < count; n++ )); do
        (( to < eol )) || return 1
        zvm_char_class $to ${obj[2]}; cls=$REPLY
        while (( to < eol )); do
          zvm_char_class $to ${obj[2]}
          (( REPLY == cls )) || break
          (( to++ ))
        done
      done
      reply=($from $to inclusive)
      ;;
    a[wW])
      # A word and the blanks after it (else before it), or blanks and
      # the word after them; a count adds a word and its blanks, as Vim
      zvm_line_at $CURSOR
      local -i bol=${reply[1]} eol=${reply[2]} from=$CURSOR to start trailing=1
      (( eol > bol )) || return 1
      zvm_char_class $from ${obj[2]}; local -i first=$REPLY
      while (( from > bol )); do
        zvm_char_class $(( from - 1 )) ${obj[2]}
        (( REPLY == first )) || break
        (( from-- ))
      done
      to=$from
      for (( n = 0; n < count; n++ )); do
        (( to < eol )) || return 1
        zvm_char_class $to ${obj[2]}; cls=$REPLY start=$to
        while (( to < eol )); do
          zvm_char_class $to ${obj[2]}
          (( REPLY == cls )) || break
          (( to++ ))
        done
        # (a run of blanks goes with the word after it)
        if (( cls == 0 )); then
          (( to < eol )) || break
          zvm_char_class $to ${obj[2]}; cls=$REPLY
          while (( to < eol )); do
            zvm_char_class $to ${obj[2]}
            (( REPLY == cls )) || break
            (( to++ ))
          done
          trailing=0
        else
          trailing=0
          if (( to < eol )); then
            zvm_char_class $to ${obj[2]}
            if (( REPLY == 0 )); then
              while (( to < eol )); do
                zvm_char_class $to ${obj[2]}
                (( REPLY == 0 )) || break
                (( to++ ))
              done
              trailing=1
            fi
          fi
        fi
      done
      # No blanks after a word: take the ones before it
      if (( first != 0 && ! trailing )); then
        while (( from > bol )); do
          zvm_char_class $(( from - 1 )) ${obj[2]}
          (( REPLY == 0 )) || break
          (( from-- ))
        done
      fi
      reply=($from $to inclusive)
      ;;
    [ia]p)
      # Paragraphs are runs of lines with text or of blank lines; ap also
      # takes the blank lines after (else before) the paragraph
      local -a lines
      lines=("${(@ps:\n:)BUFFER}")
      zvm_line_at $CURSOR
      local -i total=$#lines line=$(( reply[3] + 1 ))
      local -i first=line last=$(( line - 1 )) runs=count blank b
      [[ ${obj[1]} == a ]] && (( runs *= 2 ))
      [[ -z ${lines[line]//[[:blank:]]/} ]] && blank=1 || blank=0
      while (( first > 1 )); do
        [[ -z ${lines[first-1]//[[:blank:]]/} ]] && cls=1 || cls=0
        (( cls == blank )) || break
        (( first-- ))
      done
      for (( n = 0; n < runs && last < total; n++ )); do
        [[ -z ${lines[last+1]//[[:blank:]]/} ]] && cls=1 || cls=0
        while (( last < total )); do
          [[ -z ${lines[last+1]//[[:blank:]]/} ]] && b=1 || b=0
          (( b == cls )) || break
          (( last++ ))
        done
      done
      if (( n < runs )); then
        # No blank lines after the last paragraph: those before it
        [[ ${obj[1]} == a ]] && (( blank == 0 && runs - n == 1 )) || return 1
        while (( first > 1 )) && [[ -z ${lines[first-1]//[[:blank:]]/} ]]; do
          (( first-- ))
        done
      fi
      zvm_line_start $(( first - 1 ))
      local -i from=$REPLY
      zvm_line_start $(( last - 1 ))
      zvm_line_at $REPLY
      reply=($from ${reply[2]} linewise)
      ;;
    *) return 1;;
  esac
}

# Shift the lines from offset $2 to offset $3 right (>) or left (<), $4
# times, the way Vim does by default (a shiftwidth and tabstop of 8,
# noexpandtab): each line's indent is made again of tabs, then spaces.
# Empty lines stay empty. The cursor goes to the first non-blank
# character of the first line.
function zvm_shift_lines() {
  local op=$1
  local -i amount=${4:-1} from to i w
  local -a reply lines
  zvm_line_at $2; from=${reply[1]}
  zvm_line_at $3; to=${reply[2]}
  local nl=$'\n' line indent out=
  lines=("${(@ps:\n:)${BUFFER:$from:$((to-from))}}")
  for line in "${lines[@]}"; do
    if [[ -n $line ]]; then
      indent=${line%%[^[:blank:]]*}
      line=${line:$#indent}
      w=0
      for (( i = 1; i <= $#indent; i++ )); do
        [[ ${indent[i]} == $'\t' ]] && (( w = (w / 8 + 1) * 8 )) || (( w++ ))
      done
      [[ $op == '>' ]] && (( w += 8 * amount )) || (( w -= 8 * amount ))
      (( w < 0 )) && w=0
      line=${(pl:w/8::\t:)}${(l:w%8:: :)}$line
    fi
    out+=$nl$line
  done
  BUFFER=${BUFFER:0:$from}${out:1}${BUFFER:$to}
  # (on a line of blanks, its last one)
  zvm_first_non_blank $from
  zvm_line_at $from
  (( REPLY == reply[2] && REPLY > reply[1] )) && (( REPLY-- ))
  CURSOR=$REPLY
}

# Apply an operator (c, d, y, g~, gu, gU, > or <) to the visual selection,
# and leave visual mode
function zvm_operator_selection() {
  case $1 in
    c) zvm_vi_change;;
    d) zvm_vi_delete false;;
    y) zvm_vi_yank false;;
    g~) zvm_vi_change_case toggle false;;
    gu) zvm_vi_change_case lower false;;
    gU) zvm_vi_change_case upper false;;
    '>'|'<')
      local -i from=$MARK to=$CURSOR
      (( from > to )) && from=$CURSOR to=$MARK
      zvm_exit_visual_mode false
      zvm_shift_lines $1 $from $to
      ;;
    *)
      # An operator defined with zvm_define_operator
      [[ -n ${ZVM_OPERATOR_FUNCS[$1]} ]] &&
        zvm_operator_call $1 ${ZVM_OPERATOR_FUNCS[$1]}
      ;;
  esac
}

# Handle a range of characters
# zsh's own bindings in operator pending mode (viopp), which zvm handles
# itself
typeset -gA ZVM_VIOPP_DEFAULT_BINDINGS=(
  '"^["' vi-cmd-mode
  '"^[OA"' up-line '"^[OB"' down-line '"^[[A"' up-line '"^[[B"' down-line
  '"aW"' select-a-blank-word '"aa"' select-a-shell-word '"aw"' select-a-word
  '"iW"' select-in-blank-word '"ia"' select-in-shell-word '"iw"' select-in-word
  '"j"' down-line '"k"' up-line
)

# The motion widgets a key can be bound to in normal mode, by the Vim
# motion they move as (for keys remapped to them, see zvm_vicmd_motion)
typeset -gA ZVM_MOTION_WIDGETS=(
  vi-backward-char h backward-char h
  vi-forward-char l forward-char l
  down-line-or-history j vi-down-line-or-history j down-line j
  down-history j down-line-or-search j down-line-or-beginning-search j
  up-line-or-history k vi-up-line-or-history k up-line k
  up-history k up-line-or-search k up-line-or-beginning-search k
  vi-forward-word w forward-word w zvm_vi_forward_word w
  vi-forward-word-end e zvm_vi_forward_word_end e
  vi-backward-word b backward-word b zvm_vi_backward_word b
  zvm_vi_backward_word_end ge vi-backward-word-end ge
  vi-forward-blank-word W vi-forward-blank-word-end E
  vi-backward-blank-word B vi-backward-blank-word-end gE
  vi-beginning-of-line 0 beginning-of-line 0
  vi-end-of-line '$' end-of-line '$' zvm_vi_end_of_line '$'
  vi-first-non-blank '^'
  zvm_vi_goto_first_line gg zvm_vi_goto_last_line G
)

# zsh's own normal mode bindings of keys to the motion widget of another
# key, which keep their meaning after an operator (y- isn't yk)
typeset -gA ZVM_VICMD_DEFAULT_MOTIONS=(
  $'\b' vi-backward-char $'\x7f' vi-backward-char ' ' vi-forward-char
  $'\x0e' down-history $'\x10' up-history
  + vi-down-line-or-history - vi-up-line-or-history
)

# The Vim motion a key moves as in normal mode when it is bound there to
# a motion widget of another key (e.g. j to vi-backward-char, for other
# keyboard layouts), in REPLY, so that an operator follows it (dj is dh
# then). Returns 1 for any other key. i and a (text objects), g and
# digits keep their meaning after an operator.
function zvm_vicmd_motion() {
  local key=$1
  local -a words
  REPLY=
  [[ $#key == 1 && $key != [iag0-9] ]] || return 1
  zvm_bindkey_output -M vicmd -- "$key"
  words=(${(z)REPLY})
  [[ ${ZVM_VICMD_DEFAULT_MOTIONS[$key]} == ${words[-1]} ]] && { REPLY=; return 1 }
  REPLY=${ZVM_MOTION_WIDGETS[${words[-1]}]}
  [[ -n $REPLY && $REPLY != $key ]] || { REPLY=; return 1 }
}

# The widget bound to keys in operator pending mode (viopp) by a user or
# a plugin (e.g. vi-motions), that is, other than zsh's own bindings, in
# REPLY. Returns 1 when there is none; with a 2nd argument of true,
# returns 0 when longer such bindings start with the keys instead.
function zvm_viopp_widget() {
  local keys=$1 prefix=${2:-false} out line
  local -a words
  # (the keys in bindkey's notation, where only \ and ^ are special: i\w
  # is typed i, \ and w)
  keys=${keys//\\/\\\\}
  keys=${keys//\^/\\^}
  zvm_bindkey_output -M viopp -- "$keys"
  out=$REPLY
  REPLY=
  words=(${(z)out})
  if ! $prefix; then
    [[ ${words[-1]} == (undefined-key|) ]] && return 1
    [[ ${ZVM_VIOPP_DEFAULT_BINDINGS[${words[1]}]} == ${words[-1]} ]] && return 1
    REPLY=${words[-1]}
    return 0
  fi
  local exact=${words[1]}
  zvm_bindkey_output -M viopp -p -- "$keys"
  out=$REPLY
  REPLY=
  for line in ${(f)out}; do
    words=(${(z)line})
    [[ ${words[1]} == $exact ]] && continue
    [[ ${ZVM_VIOPP_DEFAULT_BINDINGS[${words[1]}]} == ${words[-1]} ]] && continue
    return 0
  done
  return 1
}

# Read one more key of an operator's keys, in operator pending mode (for
# zvm_range_read: appends to the caller's keys)
function zvm_range_more() {
  local k
  zvm_update_cursor
  read -k 1 k
  keys+=$k
}

# Read the keys of an operator: zvm_range_read <keys typed so far>, with
# reply=(operator count rest widget force) in the caller's reply: the
# operator (c, d, y, g~, gu, gU, >, <, or v and V in visual mode), the
# count typed after it, the rest (a motion or a text object, not yet with
# the character of f, t, F and T or the text of / and ?), a widget bound
# to the rest in operator pending mode by a user or a plugin (e.g.
# vi-motions), and v, V or CTRL-V when typed before the motion to force
# it characterwise, linewise or blockwise (Vim's o_v, o_V and o_CTRL-V).
# Returns 1 when the keys are cancelled (Esc).
function zvm_range_read() {
  local keys=$1 op typed force= num REPLY=
  local ctrl_v=$'\x16'
  local -i oplen=1 at product=1 counted=0
  zvm_enter_oppend_mode false
  [[ $keys == g* ]] && oplen=2
  (( ${+ZVM_OPERATOR_FUNCS[$keys]} )) && oplen=$#keys
  while (( $#keys <= oplen )); do zvm_range_more; done
  op=${keys:0:$oplen}

  # A count (not starting with 0, which is a motion), then what it counts.
  # v, V or CTRL-V may come before the motion (the last one typed
  # counts), with a count before and after them: the counts multiply.
  at=oplen
  while true; do
    while [[ ${keys:$at} == [1-9]* && ${keys:$at} != *[^0-9]* ]]; do
      zvm_range_more
    done
    if [[ ${keys:$at} == [1-9]* ]]; then
      num=${${keys:$at}%%[^0-9]*}
      (( product *= num, counted = 1, at += $#num ))
    fi
    [[ $op == [vV] ]] && break
    (( $#keys > at )) || zvm_range_more
    [[ ${keys:$at:1} == [vV$ctrl_v] ]] || break
    force=${keys:$at:1}
    (( at++ ))
    (( $#keys > at )) || zvm_range_more
  done
  (( counted )) && typed=$product
  local rest=${keys:$at}

  # A motion or text object bound by a user or a plugin: read on while
  # the keys only start such bindings
  local widget=
  if [[ $op != [vV] ]]; then
    while ! zvm_viopp_widget "$rest" && zvm_viopp_widget "$rest" true; do
      zvm_range_more
      rest+=${keys[-1]}
    done
    zvm_viopp_widget "$rest" && widget=$REPLY
  fi
  # A key remapped in normal mode to another key's motion moves as that
  # one (e.g. dj as dh with j bound to vi-backward-char)
  if [[ -z $widget && $op != [vV] ]] && zvm_vicmd_motion "$rest"; then
    rest=$REPLY
  fi
  # i and a (text objects) and g (gg, ge, gE, and g~ of g~g~...) take
  # one more key
  if [[ -z $widget && $rest == [iag] ]]; then
    zvm_range_more
    rest+=${keys[-1]}
  fi
  zvm_exit_oppend_mode

  zvm_escape_keys "$keys"
  local escaped=$REPLY
  # ((*) and not *: with ksh_glob set, *( starts ksh's "zero or more",
  # and the pattern, in parentheses, would match any keys)
  [[ $escaped == (*)${~ZVM_ESCAPE_PATTERNS[oppend]}* ]] && return 1
  reply=($op "$typed" "$rest" "$widget" "$force")
}

# The range of a text object at the cursor, in the caller's reply as
# (start end type): zvm_range_object <i or a> <object> <count>. Returns 1
# when there is none (or no such object).
function zvm_range_object() {
  local which=$1 obj=$2
  local -i count=$3
  case $obj in
    p) zvm_text_object $which$obj $count;;
    [wW])
      if [[ $which == i ]] || zvm_custom_word_chars; then
        zvm_text_object $which$obj $count
        return
      fi
      # aw and aW: zle's own, from a visual selection at the cursor
      local -i cursor=$CURSOR
      zvm_select_vi_mode $ZVM_MODE_VISUAL false
      if [[ $obj == w ]]; then
        zle select-a-word -n $count
      else
        zle select-a-blank-word -n $count
      fi
      local -i from=$MARK to=$CURSOR
      (( from > to )) && from=$CURSOR to=$MARK
      zvm_exit_visual_mode false
      CURSOR=$cursor
      reply=($from $(( to + 1 )) inclusive)
      ;;
    ['()b[]{}B<>"'"'"'`t'])
      # A count takes the pair around that many: the count-th one out
      local -a range
      local -i cursor=$CURSOR n
      for (( n = 0; n < count; n++ )); do
        zvm_text_object_range $which "$obj"
        range=("${reply[@]}")
        (( $#range )) || { CURSOR=$cursor; return 1 }
        (( n + 1 < count )) || break
        # (from just outside the pair, which must be around this one)
        [[ $obj == [\'\"\`] ]] && break
        zvm_search_surround "$obj"
        local -a pair=("${reply[@]}")
        (( pair[1] > 0 )) || { CURSOR=$cursor; return 1 }
        CURSOR=$(( pair[1] - 1 ))
        zvm_search_surround "$obj"
        local -a outer=("${reply[@]}")
        if (( ! $#outer )) || (( outer[1] > pair[1] || outer[2] < pair[2] )); then
          CURSOR=$cursor
          return 1
        fi
      done
      CURSOR=$cursor
      reply=(${range[1]} ${range[2]} inclusive)
      ;;
    *) return 1;;
  esac
}

# An operator with its motion or text object: zvm_range_handler <keys
# typed so far> reads the rest and applies it. c, d, y, g~, gu, gU, > and
# < take a motion (zvm_motion), a text object (zvm_range_object) or a
# motion bound by a user or a plugin; v and V (keys of visual mode) take
# a motion or text object that changes the selection.
function zvm_range_handler() {
  setopt local_options case_match
  local MATCH MBEGIN MEND match mbegin mend REPLY
  # A count typed before the operator (the 2 in "2cw") arrives as zle's
  # $NUMERIC, not as part of the keys: it multiplies the count typed after
  # it (vim semantics). Cleared, so that the inner zle widget calls don't
  # apply the numeric argument a second time.
  local -i leading=${NUMERIC:-1} leading_given=${+NUMERIC}
  (( ${+NUMERIC} )) && unset NUMERIC

  local -a reply
  zvm_range_read "$1" || return $ZVM_RANGE_HANDLER_RET_CANCEL
  local op=${reply[1]} typed=${reply[2]} rest=${reply[3]} widget=${reply[4]}
  local force=${reply[5]}

  if [[ $op == [vV] ]]; then
    zvm_range_visual "$op$typed$rest" $leading
    return
  fi

  # Changes are recorded for . with the count folded into one, before
  # the operator, and enter insert mode for c
  local insert=false
  [[ $op == c ]] && insert=true
  local -i count=$(( leading * ${typed:-1} ))
  local given=false
  [[ -n $typed ]] || (( leading_given )) && given=true

  # A motion bound by a user or a plugin
  if [[ -n $widget ]]; then
    zvm_range_user_widget $widget $count ||
      return $ZVM_RANGE_HANDLER_RET_CANCEL
    $ZVM_RANGE_SELECT_ONLY && return $ZVM_RANGE_HANDLER_RET_OK
    zvm_operator_selection $op
    [[ $op != y ]] &&
      zvm_record_change "${${given:#false}:+$count}" "$op$rest" $insert
    return $ZVM_RANGE_HANDLER_RET_OK
  fi

  # A text object
  if [[ $rest == [ia]? ]]; then
    zvm_range_object ${rest[1]} "${rest[2]}" $count ||
      return $ZVM_RANGE_HANDLER_RET_CANCEL
    local -i from=${reply[1]} to=${reply[2]}
    local type=${reply[3]}
    # Forced characterwise, a linewise object ends at the start of its
    # last line and an inclusive one leaves its last character out;
    # linewise or blockwise, it takes its lines or the block from its
    # first character to its last
    case $force in
      v)
        if [[ $type == linewise ]]; then
          zvm_line_at $to
          to=${reply[1]}
        else
          (( to > from )) && (( to-- ))
        fi
        type=exclusive
        ;;
      V) type=linewise;;
      $'\x16')
        type=block
        CURSOR=$from
        (( to > from )) && (( to-- ))
        ;;
    esac
    # (where the "motion" went: the block's other corner, else the start)
    local -i went=$from
    [[ $type == block ]] && went=$to
    zvm_operator_apply $op $from $to $type $went ||
      return $ZVM_RANGE_HANDLER_RET_CANCEL
    $ZVM_RANGE_SELECT_ONLY && return $ZVM_RANGE_HANDLER_RET_OK
    [[ $op != y ]] &&
      zvm_record_change "${${given:#false}:+$count}" "$op$force$rest" $insert
    return $ZVM_RANGE_HANDLER_RET_OK
  fi

  # A motion. The operator typed twice works on lines: dd, cc and yy,
  # g~~ or g~g~, guu or gugu, gUU or gUgU, >> and << (_ as a motion)
  local motion=$rest
  if [[ $op == ('>'|'<') && $motion == $op ]] ||
    [[ $op == g? && ( $motion == $op || $motion == ${op[2]} ) ]]; then
    motion=_
  elif (( ${+ZVM_OPERATOR_FUNCS[$op]} )) &&
    [[ $motion == $op || ( $#op > 1 && $motion == ${op[-1]} ) ]]; then
    # (a custom one too: gcc or gcgc, QQ)
    motion=_
  fi
  [[ $motion == [cdy] && $motion != $op ]] &&
    return $ZVM_RANGE_HANDLER_RET_CANCEL
  zvm_motion_name "$motion" || return $ZVM_RANGE_HANDLER_RET_CANCEL

  local key
  # / and ? take the text to search, up to Enter
  if [[ $motion == [/?]* ]]; then
    zvm_enter_oppend_mode
    if zvm_read_search "$motion"; then
      motion=${motion[1]}$REPLY$'\r'
    else
      motion=
    fi
    zvm_exit_oppend_mode
    [[ -n $motion ]] || return $ZVM_RANGE_HANDLER_RET_CANCEL
  fi
  # f, t, F and T take a character
  if [[ $motion == [fFtT] ]]; then
    zvm_enter_oppend_mode
    zvm_update_cursor
    read -k 1 key
    zvm_exit_oppend_mode
    [[ $key == $'\e' ]] && return $ZVM_RANGE_HANDLER_RET_CANCEL
    motion+=$key
  fi

  zvm_operator_motion $op "${motion%$'\r'}" $count $given "$force" ||
    return $ZVM_RANGE_HANDLER_RET_CANCEL
  $ZVM_RANGE_SELECT_ONLY && return $ZVM_RANGE_HANDLER_RET_OK
  if [[ $op != y ]]; then
    local changed=$op$force$motion
    [[ $motion == _ ]] && changed=$op$force$op
    [[ $op == g? && $motion == _ ]] && changed=$op$force${op[2]}
    zvm_record_change "${${given:#false}:+$count}" "$changed" $insert
  fi
  return $ZVM_RANGE_HANDLER_RET_OK
}

# A motion or text object typed in visual mode (keys of v or V, e.g. viw,
# vi", v3w): zvm_range_visual <keys> <count typed before>
function zvm_range_visual() {
  local MATCH MBEGIN MEND match mbegin mend
  local -a reply
  local keys=$1 op=${1[1]} count=1 navkey= cmd=
  local -i leading=$2
  local exit_code=$ZVM_RANGE_HANDLER_RET_OK

  if [[ $ZVM_MODE != $ZVM_MODE_VISUAL &&
    $ZVM_MODE != $ZVM_MODE_VISUAL_LINE ]]; then
    zvm_select_vi_mode $ZVM_MODE_VISUAL false
  fi

  if [[ ${keys:1} =~ '^([1-9][0-9]*)?([^0-9]+)$' ]]; then
    count=${match[1]:-1}
    navkey=${match[2]}
  fi
  # A count before it multiplies, but is the line number of G and gg
  if (( leading > 1 )); then
    case $navkey in
      G|gg|_) navkey=${leading}${navkey};;
      *) (( count = leading * count ));;
    esac
  fi

  case $navkey in
    '') exit_code=$ZVM_RANGE_HANDLER_RET_CONTINUE;;
    [ia]?)
      case $navkey in
        iw) cmd=(zle select-in-word);;
        aw) cmd=(zle select-a-word);;
        iW) cmd=(zle select-in-blank-word);;
        aW) cmd=(zle select-a-blank-word);;
      esac
      if [[ $navkey == [ia]w ]] && zvm_custom_word_chars; then
        zvm_visual_word_object $navkey $count
      elif [[ -n "$cmd" ]]; then
        zvm_repeat_command "$cmd" $count
      elif zvm_match_surround "${keys[-1]}" && (( $#reply )) ||
        [[ "${keys[-1]}" == t ]]; then
        ZVM_KEYS="${keys}"
        exit_code=$ZVM_RANGE_HANDLER_RET_PUSHBACK
      elif [[ $op == v ]]; then
        exit_code=$ZVM_RANGE_HANDLER_RET_CONTINUE
      else
        exit_code=$ZVM_RANGE_HANDLER_RET_CANCEL
      fi
      ;;
    *)
      local retval=
      # Room for word motions past the end (and away from
      # zsh-autosuggestions' suggestion)
      BUFFER+=$'\0'
      zvm_navigation_handler "${count}${navkey}" ||
        exit_code=$ZVM_RANGE_HANDLER_RET_CONTINUE
      BUFFER[-1]=''
      ;;
  esac
  return $exit_code
}

# Select the range of a user widget bound in operator pending mode: run
# it from a visual selection at the cursor. A text object selects the
# range itself (it sets the mark); a motion only moves the cursor, and
# covers the text up to it but not the character under it, as in Vim.
# Returns 1 if nothing is selected.
function zvm_range_user_widget() {
  local widget=$1
  local -i count=$2
  zvm_select_vi_mode $ZVM_MODE_VISUAL false
  local -i mark=$MARK cursor=$CURSOR probe=$#BUFFER
  # The mark at the end of the line, where no text object starts: one
  # that sets it, even where the cursor was, moves it from there
  (( probe == cursor )) && probe=0
  MARK=$probe
  if (( count > 1 )); then
    zle $widget -n $count
  else
    zle $widget
  fi
  (( MARK != probe )) && return 0
  MARK=$mark
  if (( CURSOR > mark )); then
    CURSOR=$((CURSOR-1))
  elif (( CURSOR < mark )); then
    MARK=$((mark-1))
  else
    return 1
  fi
}

# Repeat executing command
function zvm_repeat_command {
  local MATCH MBEGIN MEND match mbegin mend
  local cmd=$1
  local count=${2:-1}

  # check if it's a zle command
  local is_zle_cmd=false
  if [[ ${cmd} =~ '^zle .*' ]]; then
    is_zle_cmd=true
  fi

  # Execute the command for `count` times. We can not use
  # variable `i`, since some widgets will affect the variable
  # `i`, and it will cause an infinite loop.
  local init_cursor=$CURSOR
  local last_cursor=$CURSOR
  local exit_code=0 c=
  for ((c=0; c<count; c++)); do
    eval $cmd

    exit_code=$?

    if $is_zle_cmd; then
      exit_code=0
    elif [[ $exit_code != 0 ]]; then
      CURSOR=$init_cursor
      break
    fi

    # If the cursor position is no change, we can break
    # the loop and no need to loop so many times, thus
    # when the count is quite large, it will not be
    # stuck for a long time.
    [[ $last_cursor == $CURSOR ]] && break

    last_cursor=$CURSOR
  done

  return $exit_code
}

# Edit command line in EDITOR
function zvm_vi_edit_command_line() {
  # Edit the BUFFER in a temporary file created (and deleted
  # afterwards) by zsh itself, like zsh's own edit-command-line.
  # The .zsh suffix lets editors pick the zsh syntax highlighting
  # (TMPSUFFIX needs zsh >= 5.6, older versions just omit it).
  local TMPPREFIX=${ZVM_TMPDIR%/}/zsh TMPSUFFIX=.zsh
  () {
    local -a editor=("${(@Q)${(z)${ZVM_VI_EDITOR}}}")
    local -a lines=("${(@f)LBUFFER}")

    # Open the editor at the cursor, for the editors we know
    # how to tell, like zsh's own edit-command-line. Vim's go
    # takes a byte offset, so count bytes, not characters.
    case ${editor[1]:t} in
      *vim*)
        setopt localoptions nomultibyte
        editor+=(-c "normal! $(( $#LBUFFER + 1 ))go" --)
        ;;
      *emacs*)
        editor+=(+${#lines}:$(( ${#lines[-1]} + 1 )))
        ;;
    esac

    # Edit the file with the specific editor, in case of
    # the warning about input not from a terminal (e.g.
    # vim), we should tell the editor input is from the
    # terminal and not from standard input.
    "${(@)editor}" $1 </dev/tty

    # Reload the content to the BUFFER from the temporary file
    # after editing, avoiding user aliases and functions (cat=bat)
    BUFFER=$(<"$1")
  } =(print -r -- "$BUFFER")

  # Exit the visual mode
  case $ZVM_MODE in
    $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK)
      zvm_exit_visual_mode
      ;;
  esac
}

# Check if content is valid in URL
function zvm_is_url() {
  local MATCH MBEGIN MEND match mbegin mend
  local content="$1"

  # Check if it starts with a valid scheme
  if [[ "$content" =~ $ZVM_URL_REGEX ]]; then
    return 0
  fi

  return 1
}

# Check if content is a valid path (~ and $NAME expanded, see
# zvm_expand_path)
function zvm_is_path() {
  local REPLY
  zvm_expand_path "$1"
  [[ -e $REPLY ]]
}

# A path as the shell would read it, without running anything: a ~ at
# its start, $NAME and ${NAME} expanded, in REPLY
#   zvm_expand_path <path>
function zvm_expand_path() {
  setopt localoptions extendedglob
  local MATCH MBEGIN MEND
  REPLY=$1
  [[ $REPLY == '~' || $REPLY == '~/'* ]] && REPLY=$HOME${REPLY:1}
  REPLY=${REPLY//(#m)\$\{[A-Za-z_][A-Za-z0-9_]#\}/${(P)${MATCH:2:-1}}}
  REPLY=${REPLY//(#m)\$[A-Za-z_][A-Za-z0-9_]#/${(P)${MATCH:1}}}
}

# The URL or path under the cursor, as Vim's gx and gf find it: the shell
# word there (quotes and backslashes taken off, ~ and $NAME expanded), or
# what follows its last = (--file=x, VAR=x), or it without a :line(:col)
# after it (a.c:12). An existing path comes first, then a URL. Its place
# (first and last character) in reply, itself in REPLY; return 1 (the
# word, if any, in REPLY) for none
#   zvm_select_url_or_path [cursor] [buffer]
function zvm_select_url_or_path() {
  setopt localoptions extendedglob
  local cursor=${1:-$CURSOR}
  local buffer=${2:-$BUFFER}
  local -a words=("${(@Z+n+)buffer}") match mbegin mend
  local w rest prefix found= text
  local -i pos=0 start end i
  REPLY= reply=($cursor $cursor)
  # (the word at the cursor, by the shell's own splitting; "$w": as it
  # is, a \ or ~ in it too)
  for w in "${words[@]}"; do
    rest=${buffer:$pos}
    prefix=${rest%%"$w"*}
    start=$(( pos + $#prefix )) end=$(( start + $#w )) pos=end
    (( cursor < start )) && return 1
    (( cursor < end )) && { found=1; break }
  done
  [[ -n $found ]] || return 1
  # (the word, then what follows its last =, if any)
  local -a tries=("$start $w")
  if [[ $w == *=?* ]]; then
    i=$(( $#w - ${#w##*=} ))
    (( start + i <= cursor )) && tries+=("$(( start + i )) ${w:$i}")
  fi
  local t
  for t in "${tries[@]}"; do
    start=${t%% *} w=${t#* }
    text=${(Q)w}
    # (a single-quoted word stays as it is, as the shell keeps it)
    if [[ $w == *\'* ]]; then
      REPLY=$text
    else
      zvm_expand_path "$text"
    fi
    if [[ -e $REPLY ]]; then
      reply=($start $(( start + $#w - 1 )))
      return 0
    fi
    # (without a :line or :line:column after it)
    text=$REPLY
    while [[ $text == *:<-> ]]; do
      text=${text%:*}
      if [[ -e $text ]]; then
        REPLY=$text
        reply=($start $(( start + $#w - 1 )))
        return 0
      fi
    done
    text=${(Q)w}
    if zvm_is_url "$text"; then
      REPLY=$text
      reply=($start $(( start + $#w - 1 )))
      return 0
    fi
  done
  REPLY=${(Q)${tries[1]#* }}
  return 1
}

# Open URL or folder under cursor (gx command)
function zvm_open_under_cursor() {
  local REPLY
  local -a reply cmd
  if ! zvm_select_url_or_path $CURSOR $BUFFER; then
    if [[ -n $REPLY ]]; then
      zle -M "E447: Can't find file \"$REPLY\" in path"
    else
      zle -M "E446: No file name under cursor"
    fi
    return 1
  fi
  local content=$REPLY

  if [[ -e $content ]]; then
    cmd=("${(z)ZVM_OPEN_FILE_CMD}")
  else
    cmd=("${(z)ZVM_OPEN_URL_CMD}")
  fi
  # (unquoted, as the user wrote them: open -a "Visual Studio Code")
  cmd=("${(@Q)cmd}")
  if (( ! $#cmd )); then
    if zvm_exist_command "open"; then
      cmd=(open)
    elif zvm_exist_command "xdg-open"; then
      cmd=(xdg-open)
    else
      zle -M "gx: no open or xdg-open; set ZVM_OPEN_FILE_CMD and ZVM_OPEN_URL_CMD"
      return 1
    fi
  fi
  "${cmd[@]}" "$content"
}

# The substitutions ($(...), <(...), >(...), `...`) around a position of
# the buffer: the innermost one's text (or the whole buffer), in reply as
# (start end), end not included
function zvm_man_page_context() {
  local -i cursor=$1 i=0 n=$#BUFFER
  local quote= ch two
  # The open ones: their start, kind (s: a substitution, p: a plain
  # parenthesis) and the quote outside them
  local -a starts kinds quotes
  local -i best_start=0 best_end=n
  while (( i < n )); do
    ch=${BUFFER:$i:1} two=${BUFFER:$i:2}
    if [[ $quote == "'" ]]; then
      [[ $ch == "'" ]] && quote=
      (( i++ ))
      continue
    fi
    if [[ $ch == \\ ]]; then
      (( i += 2 ))
      continue
    fi
    if [[ $two == ('$('|'<('|'>(') && ( -z $quote || $two == '$(' ) ]]; then
      starts+=($(( i + 2 ))) kinds+=(s) quotes+=("$quote")
      quote=
      (( i += 2 ))
      continue
    fi
    if [[ $ch == '`' ]]; then
      if [[ ${kinds[-1]} == b && -z $quote ]]; then
        ch=')'
      else
        starts+=($(( i + 1 ))) kinds+=(b) quotes+=("$quote")
        quote=
        (( i++ ))
        continue
      fi
    fi
    case $ch in
      "'") [[ -z $quote ]] && quote="'";;
      '"') if [[ $quote == '"' ]]; then quote=; elif [[ -z $quote ]]; then quote='"'; fi;;
      '(') [[ -z $quote ]] && starts+=($i) kinds+=(p) quotes+=('');;
      ')')
        if [[ -z $quote ]] && (( $#starts )); then
          # A substitution around the position, inner than the last one
          if [[ ${kinds[-1]} != p ]] && (( starts[-1] <= cursor && cursor <= i &&
            starts[-1] >= best_start )); then
            best_start=${starts[-1]} best_end=$i
          fi
          quote=${quotes[-1]}
          starts[-1]=() kinds[-1]=() quotes[-1]=()
        fi
        ;;
    esac
    (( i++ ))
  done
  # Substitutions left open (the line isn't finished)
  local -i j
  for (( j = 1; j <= $#starts; j++ )); do
    [[ ${kinds[j]} != p ]] && (( starts[j] <= cursor && starts[j] >= best_start )) &&
      best_start=${starts[j]} best_end=n
  done
  reply=($best_start $best_end)
}

# The command around a position of the buffer (default the cursor) to
# look up in the manual, in reply as (command subcommand option offset):
# the command's name, the word after it if the position is on or after
# it (for a page like git-commit), the option under the position and
# the position's offset in it. Returns 1 if there's no command.
function zvm_man_page_command() {
  local MATCH MBEGIN MEND match mbegin mend
  setopt localoptions extendedglob norematchpcre
  local -i cursor=${1:-$CURSOR}
  zvm_man_page_context $cursor
  local -i start=${reply[1]}
  local ctx=${BUFFER:$start:$(( reply[2] - start ))}
  (( cursor -= start ))
  local -a words=(${(z)ctx})
  local -a wstart wend
  local -i pos=0 w
  local word nl=$'\n'
  # Where each word is in the text
  for word in $words; do
    while [[ ${ctx:$pos:1} == [[:blank:]] ]] ||
      [[ ${ctx:$pos:1} == $nl && $word != ';' ]]; do
      (( pos++ ))
    done
    if [[ ${ctx:$pos:$#word} != $word ]]; then
      # (a newline the shell's lexer gives as ;)
      [[ $word == ';' && ${ctx:$pos:1} == $nl ]] && word=$nl
      if [[ ${ctx:$pos:$#word} != $word ]]; then
        local -i at=${ctx[(ieb:pos+1:)$word]}
        (( at <= $#ctx )) && pos=$(( at - 1 ))
      fi
    fi
    wstart+=($pos) wend+=($(( pos + $#word )))
    (( pos += $#word ))
  done
  (( $#words )) || return 1
  # The word at the position: on it, just after it, the next, the last
  local -i cur=0
  for (( w = 1; w <= $#words; w++ )); do
    (( wstart[w] <= cursor && cursor < wend[w] )) && { cur=$w; break }
  done
  if (( ! cur )); then
    for (( w = 1; w <= $#words; w++ )); do
      (( wend[w] == cursor )) && cur=$w
      (( wstart[w] > cursor )) && { (( cur )) || cur=$w; break }
    done
    (( cur )) || cur=$#words
  fi
  # The simple command it's in: between separators and reserved words
  local -a seps=(';' ';;' ';&' ';|' '|' '||' '&&' '&' '|&' '&!' '&|' '(' ')'
    '()' '{' '}' '!' if then elif else fi do done while until for in case esac
    select repeat time coproc function '[[' ']]')
  if (( ${seps[(Ie)${words[cur]}]} )); then
    # (on a separator: the command after it, else the one before it)
    if (( cur < $#words && ! ${seps[(Ie)${words[cur+1]}]} )); then
      (( cur++ ))
    elif (( cur > 1 && ! ${seps[(Ie)${words[cur-1]}]} )); then
      (( cur-- ))
    else
      return 1
    fi
  fi
  local -i first=cur last=cur
  while (( first > 1 && ! ${seps[(Ie)${words[first-1]}]} )); do (( first-- )); done
  while (( last < $#words && ! ${seps[(Ie)${words[last+1]}]} )); do (( last++ )); done
  # Skip assignments, redirections and precommand modifiers to the command
  local -i c=first
  while (( c <= last )); do
    word=${words[c]}
    if [[ $word =~ '^[A-Za-z_][A-Za-z0-9_]*(\[[^]]*\])?\+?=' ]]; then
      (( c++ ))
    elif [[ $word =~ '^[0-9]*(>|>>|<|<<|<<<|>&|<&|>\||>!|&>|&>>|<>)$' ]]; then
      (( c += 2 ))
    elif [[ $word == (noglob|nocorrect|command|builtin|exec|-) ]] ||
      [[ $word == (sudo|doas|env|nohup) && ${words[c+1]} != -* ]]; then
      (( c == cur )) && break
      (( c++ ))
    else
      break
    fi
  done
  (( c <= last )) || return 1
  local cmd=${(Q)words[c]} sub= opt=
  local -i offset=0
  cmd=${cmd:t}
  [[ $cmd == ('['|'[[') ]] && cmd=test
  # (a plain word: not an option, a redirection, a quoted string...)
  if (( c < last && cur > c )) && [[ ${words[c+1]} == [A-Za-z0-9][A-Za-z0-9_-]# ]]; then
    sub=${words[c+1]}
  fi
  if (( cur > c )) && [[ ${words[cur]} == -* ]]; then
    opt=${(Q)words[cur]}
    (( offset = cursor - wstart[cur] ))
  fi
  reply=("$cmd" "$sub" "$opt" $offset)
}

# The text of a man page, as man formats it for the terminal, in REPLY.
# Returns 1 if there's no such page.
#   zvm_man_page_text <section> <page>
function zvm_man_page_text() {
  # (bold and underline by overstriking, even into a pipe, as pagers
  # show them)
  REPLY=$(MANWIDTH=${MANWIDTH:-$COLUMNS} MAN_KEEP_FORMATTING=1 \
    GROFF_NO_SGR=1 MANPAGER=cat man ${1:+"$1"} "$2" 2>/dev/null) &&
    [[ -n $REPLY ]]
}

# The man page of a command (and the word after it): the subcommand's
# page if there's one (git commit: git-commit), its name in REPLY and its
# text in reply. Returns 1 if there's none. Each page is formatted once:
# man takes a while.
#   zvm_man_page_find <section> <command> [<subcommand>]
function zvm_man_page_find() {
  setopt localoptions extendedglob
  local -a names=()
  local name
  [[ -n $3 && $3 == [A-Za-z0-9]* ]] && names+=("$2-$3")
  names+=("$2")
  for name in $names; do
    # (a page name that is a name: it becomes part of Vim's :Man command)
    [[ $name == [A-Za-z0-9_][A-Za-z0-9_.:+@-]# ]] || continue
    if zvm_man_page_text "$1" "$name"; then
      reply=("$REPLY")
      REPLY=$name
      return 0
    fi
  done
  return 1
}

# The patterns finding where a man page describes an option, in reply as
# (extended regex, Vim regex), for the first of the option's forms its
# text has. For a single dash and several letters, the whole word (find
# -name), then the letter at the offset (ls -la: -l or -a). Returns 1 if
# none is found (or the option isn't one).
#   zvm_man_page_patterns <option> <offset in it> <page text>
function zvm_man_page_patterns() {
  local MATCH MBEGIN MEND match mbegin mend
  setopt localoptions norematchpcre
  local opt=${1%%=*}
  local -i offset=$2
  # (only these characters: nothing typed reaches a pager's command)
  [[ $opt =~ '^--?[A-Za-z0-9][A-Za-z0-9_.-]*$' ]] || return 1
  local -a forms=($opt)
  if [[ $opt =~ '^-[A-Za-z0-9]{2,}$' ]]; then
    (( offset < 1 || offset >= $#opt )) && offset=1
    forms+=(-${opt:$offset:1})
  fi
  local -a lines=("${(@f)3}")
  local form ere esc line
  for form in $forms; do
    esc=${form//./\\.}
    ere="^[[:space:]]*(-[^[:space:],/]*[[:space:]]*[,/][[:space:]]*)*${esc}([[:space:],/=:]|\\[|\$)"
    for line in $lines; do
      if [[ $line =~ $ere ]]; then
        reply=("$ere" "\\v${${ere//\//\\/}}")
        return 0
      fi
    done
  done
  return 1
}

# Open a man page with ZVM_VI_MAN_PAGER, at the option the patterns find.
# A pager is given the text formatted already (no second run of man).
#   zvm_man_page_open <page> <section> <extended regex> <Vim regex> <text>
function zvm_man_page_open() {
  local page=$1 sect=$2 ere=$3 vim=$4 text=$5
  local -a cmd=()
  if [[ -n $ZVM_VI_MAN_PAGER ]]; then
    cmd=("${(@Q)${(z)ZVM_VI_MAN_PAGER}}")
  else
    local auto=${(Q)${(z)${MANPAGER:-$PAGER}}[1]}
    case ${auto:t} in
      nvim|vim) cmd=($auto);;
      *) cmd=(less);;
    esac
  fi
  # A shell function of the user's (not one named as a pager below)
  if (( $#cmd == 1 && ${+functions[${cmd[1]}]} )) &&
    [[ ${cmd[1]} != (less|nvim|vim) ]]; then
    ${cmd[1]} "$page" "$sect" "$ere" "$vim"
    return
  fi
  case ${cmd[1]:t} in
    less)
      # (colors, if man used them)
      [[ $text == *$'\e['* ]] && cmd+=(-R)
      # (case-sensitive even if $LESS ignores case)
      [[ -n $ere ]] && cmd+=(-+i -+I -p "$ere")
      print -r -- "$text" | $cmd
      ;;
    nvim|vim)
      local -a args=(+"Man ${sect:+$sect }$page" +only)
      [[ ${cmd[1]:t} == vim ]] && args=(+'runtime ftplugin/man.vim' $args)
      [[ -n $vim ]] && args+=(+"/$vim")
      MANWIDTH=999 $cmd $args
      ;;
    *) print -r -- "$text" | $cmd;;
  esac
}

# K: open the man page of the command under the cursor, at the option
# under it; with a count, in that section; in visual mode, the page of the
# text selected
function zvm_vi_man() {
  setopt localoptions extendedglob
  local -a reply
  local REPLY page= sect=${NUMERIC:-} opt= sub=
  local -i offset=0
  if [[ $ZVM_MODE == ($ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK) ]]; then
    zvm_selection_bounds
    local -a sel=("${reply[@]}")
    page=${BUFFER:${sel[1]}:$(( sel[2] - sel[1] ))}
    page=${${page##[[:space:]]#}%%[[:space:]]#}
    zvm_exit_visual_mode
  elif zvm_man_page_command; then
    page=${reply[1]} sub=${reply[2]} opt=${reply[3]} offset=${reply[4]}
  fi
  if [[ -z $page ]]; then
    zle -M "No command under the cursor"
    return 1
  fi
  if ! zvm_man_page_find "$sect" "$page" "$sub"; then
    zle -M "No manual entry for ${sect:+$sect }$page"
    return 1
  fi
  page=$REPLY
  local text=${reply[1]} ere= vim=
  if [[ -n $opt ]]; then
    # (no bold or underline by overstriking, or colors)
    local plain=${${text//?$'\b'/}//$'\e'\[[0-9;]#m/}
    if zvm_man_page_patterns "$opt" $offset "$plain"; then
      ere=${reply[1]} vim=${reply[2]}
    fi
  fi
  zle -I
  zvm_man_page_open "$page" "$sect" "$ere" "$vim" "$text" </dev/tty >/dev/tty
  zle reset-prompt
  return 0
}

# The command line of `:`, as in Vim's Ex commands. The line is read by
# zvm_ex_read, then zvm_ex_run parses its range and runs it:
#   :w [file]  :w! file  :w >> file  :w !cmd  :wq  :x
#   :r file  :r !cmd  :s/pattern/replacement/[gi]  :{N}  :q  :q!
# A bare :w adds the lines to the history without running them. Anything
# else runs the widget of that name, as zsh's execute-named-cmd does.

# The word under or after the cursor on its line, in REPLY (empty when
# none), as Vim's Ctrl-R Ctrl-W (a pattern of the word's characters:
# [[:alnum:]_]) and Ctrl-R Ctrl-A ([^[:space:]]) insert it
#   zvm_ex_cursor_word <pattern>
function zvm_ex_cursor_word() {
  local cls=$1 nl=$'\n'
  local -i ls=$CURSOR le=$CURSOR i=$CURSOR s e
  while (( ls > 0 )) && [[ ${BUFFER:$((ls-1)):1} != $nl ]]; do (( ls-- )); done
  while (( le < $#BUFFER )) && [[ ${BUFFER:$le:1} != $nl ]]; do (( le++ )); done
  while (( i < le )) && [[ ${BUFFER:$i:1} != ${~cls} ]]; do (( i++ )); done
  REPLY=
  (( i < le )) || return 1
  s=$i e=$i
  while (( s > ls )) && [[ ${BUFFER:$((s-1)):1} == ${~cls} ]]; do (( s-- )); done
  while (( e < le )) && [[ ${BUFFER:$e:1} == ${~cls} ]]; do (( e++ )); done
  REPLY=${BUFFER:$s:$((e-s))}
}

# Read the command line after `:` (starting with the given text): Enter
# runs it, Esc, Ctrl-C (or Backspace on an empty line) cancel it, Up and
# Down go through the command lines run before that start with what was
# typed. Ctrl-R inserts a register (Ctrl-R ", Ctrl-R a...), the word under
# the cursor (Ctrl-R Ctrl-W) or the WORD (Ctrl-R Ctrl-A), as in Vim. The
# line in REPLY. Another prompt than : (-p) and another history than the
# command lines' (-h, the name of an array) make it read other lines the
# same way, such as the expression of Ctrl-R = (the calc pack).
#   zvm_ex_read [-p prompt] [-h history] [text]
function zvm_ex_read() {
  setopt localoptions extendedglob
  local prompt=: histname=ZVM_EX_HISTORY
  while [[ $1 == -[ph] ]]; do
    case $1 in
      -p) prompt=$2;;
      -h) histname=$2;;
    esac
    shift 2
  done
  local -a history_=("${(@P)histname}")
  local input=$1 typed=$1 key= k= i=
  local ZVM_REGISTER= ZVM_REGISTER_USED=
  local -i hist=$(( $#history_ + 1 )) n
  while :; do
    # (zle -R: shown now, zle only writes it out when it redraws, and
    # where it expects it to be, below the line)
    zle -M "${prompt}${input}_"
    zle -R
    read -k 1 key || return 1
    case $key in
      $'\r'|$'\n') break;;
      $'\x03') zle -M ''; zle -R; return 1;;
      $'\e')
        # (a lone Esc cancels, the escape sequence of Up or Down doesn't)
        k=
        read -t $ZVM_ESCAPE_KEYTIMEOUT -k 1 k
        if [[ $k != ('['|O) ]]; then
          zle -M ''; zle -R
          return 1
        fi
        read -t $ZVM_ESCAPE_KEYTIMEOUT -k 1 k
        (( hist > $#history_ )) && typed=$input
        case $k in
          A)
            for (( n = hist - 1; n > 0; n-- )); do
              [[ ${history_[n]} == "$typed"* ]] || continue
              hist=$n input=${history_[n]}
              break
            done
            ;;
          B)
            for (( n = hist + 1; n <= $#history_; n++ )); do
              [[ ${history_[n]} == "$typed"* ]] && break
            done
            hist=$n
            if (( n > $#history_ )); then
              input=$typed
            else
              input=${history_[n]}
            fi
            ;;
        esac
        ;;
      $'\x7f'|$'\b')
        if [[ -z $input ]]; then
          zle -M ''; zle -R
          return 1
        fi
        input=${input%?}
        ;;
      $'\x15') input=;;
      $'\x17') input=${input%%[^[:space:]]#[[:space:]]#};;
      $'\x16') read -k 1 k && input+=$k;;
      $'\x12')
        # (shown as Vim does while it waits for the register)
        zle -M "${prompt}${input}\""
        zle -R
        read -k 1 k || return 1
        REPLY=
        case $k in
          $'\x17') zvm_ex_cursor_word "[$ZVM_VI_WORD_CHARS]";;
          $'\x01') zvm_ex_cursor_word '[^[:space:]]';;
          [[:alnum:]\"+*_-])
            ZVM_REGISTER=${k:#\"}
            zvm_register_content
            # (no newline a line's text ends with: it would run the line)
            REPLY=${REPLY%$'\n'}
            ;;
          =)
            # (an expression, read below as this line is, then its value)
            REPLY=
            zvm_register_expression && REPLY=${ZVM_REGISTERS[=]}
            ;;
        esac
        input+=$REPLY
        ;;
      *) input+=$key;;
    esac
  done
  zle -M ''; zle -R
  REPLY=$input
}

# The line number (from 1) of a position in the buffer, in REPLY
function zvm_ex_line_of() {
  local head=${BUFFER:0:$1}
  head=${head//[^$'\n']/}
  REPLY=$(( $#head + 1 ))
}

# Move the cursor to the first non-blank character of a line
#   zvm_ex_goto_line <line> <lines...>
function zvm_ex_goto_line() {
  setopt localoptions extendedglob
  local -i line=$1 pos=0 i
  shift
  for (( i = 1; i < line; i++ )); do
    pos+=$(( ${#argv[i]} + 1 ))
  done
  local text=${argv[line]}
  CURSOR=$(( pos + ${#text} - ${#${text##[[:blank:]]#}} ))
}

# Parse the address at the start of cmd, a local of zvm_ex_run (whose
# locals cur and count are the current line and the number of lines),
# and take it off: its line in REPLY. Returns 1 for no address, 2 for a
# wrong one (the message in REPLY).
function zvm_ex_address() {
  setopt localoptions extendedglob
  local -i line=0 n=0
  local found=false sign=
  case $cmd in
    [0-9]*) line=${(M)cmd##[0-9]##}; cmd=${cmd##[0-9]##}; found=true;;
    .*) line=$cur; cmd=${cmd:1}; found=true;;
    \$*) line=$count; cmd=${cmd:1}; found=true;;
    \'[\<\>]*)
      if (( ! $#ZVM_EX_VISUAL )); then
        REPLY="E20: Mark not set"
        return 2
      fi
      [[ $cmd == \'\<* ]] && line=${ZVM_EX_VISUAL[1]} || line=${ZVM_EX_VISUAL[2]}
      cmd=${cmd:2}
      found=true
      ;;
  esac
  while [[ $cmd == [+-]* ]]; do
    $found || line=$cur
    found=true
    sign=${cmd[1]} cmd=${cmd:1} n=1
    if [[ $cmd == [0-9]* ]]; then
      n=${(M)cmd##[0-9]##}
      cmd=${cmd##[0-9]##}
    fi
    [[ $sign == + ]] && line+=$n || line=$(( line - n ))
  done
  $found || return 1
  REPLY=$line
}

# The replacement of a match for :s: & and \0 are the match, \1 to \9 its
# groups, \r and \n a new line, \t a tab, \x the character x. MATCH and
# match are those of the match; the replacement in REPLY.
#   zvm_ex_replacement <replacement>
function zvm_ex_replacement() {
  local rep=$1 out= c=
  local -i i
  for (( i = 1; i <= $#rep; i++ )); do
    c=${rep[i]}
    if [[ $c == '&' ]]; then
      out+=$MATCH
    elif [[ $c == '\' && i -lt $#rep ]]; then
      c=${rep[++i]}
      case $c in
        0) out+=$MATCH;;
        [1-9]) out+=${match[c]};;
        r|n) out+=$'\n';;
        t) out+=$'\t';;
        *) out+=$c;;
      esac
    else
      out+=$c
    fi
  done
  REPLY=$out
}

# :s on a line: the pattern is an extended regular expression, the flags
# g (every match) and i (ignoring case). The line in REPLY; returns 1 for
# no match.
#   zvm_ex_substitute_line <line> <pattern> <replacement> <flags>
function zvm_ex_substitute_line() {
  emulate -L zsh
  [[ $4 == *i* ]] && setopt nocasematch
  local rest=$1 out= MATCH=
  local -a match mbegin mend
  local -i MBEGIN MEND found=0
  while [[ $rest =~ $2 ]]; do
    found=1
    zvm_ex_replacement "$3"
    out+=${rest:0:$(( MBEGIN - 1 ))}$REPLY
    if (( MEND < MBEGIN )); then
      # (an empty match: keep the character after it)
      out+=${rest:$(( MBEGIN - 1 )):1}
      rest=${rest:$MBEGIN}
    else
      rest=${rest:$MEND}
    fi
    # (once only without g, or with a pattern anchored to the start)
    [[ $4 == *g* && $2 != '^'* && -n $rest ]] || break
  done
  (( found )) || return 1
  REPLY=$out$rest
}

# Run a command line of `:` (see above)
#   zvm_ex_run <command line>
function zvm_ex_run() {
  setopt localoptions extendedglob
  local cmd=${1##[[:space:]:]#} name= force=false arg= text= REPLY=
  local -a lines=("${(@ps:\n:)BUFFER}")
  local -i count=$#lines cur l1 l2 ret ranged=0
  zvm_ex_line_of $CURSOR; cur=$REPLY

  # Any widget, by its name (e.g. :backward-kill-word), unless a user
  # command has that name
  name=${cmd%%[[:space:]]*}
  if [[ $name != (w|write|wq|x|xit|r|read|s|substitute|q|quit)(|!) ]] &&
    (( $+widgets[$name] && ! $+ZVM_EX_USER_COMMANDS[${name%!}] )); then
    zle $name -- ${(z)${cmd:$#name}}
    return
  fi

  # The range: none, %, or one or two addresses
  if [[ $cmd == %* ]]; then
    l1=1 l2=$count ranged=1 cmd=${cmd:1}
  else
    zvm_ex_address; ret=$?
    if (( ret == 2 )); then zle -M "$REPLY"; return 1; fi
    if (( ret == 0 )); then
      l1=$REPLY l2=$REPLY ranged=1
      if [[ $cmd == ,* ]]; then
        cmd=${cmd:1}
        zvm_ex_address; ret=$?
        if (( ret == 2 )); then zle -M "$REPLY"; return 1; fi
        (( ret == 0 )) && l2=$REPLY
      fi
    fi
  fi
  cmd=${cmd##[[:space:]]#}
  # (a user command starts with an uppercase letter and may have digits)
  name=${(M)cmd##[[:upper:]][[:alnum:]]#}
  [[ -n $name ]] || name=${(M)cmd##[[:alpha:]]#}
  cmd=${cmd:$#name}
  if [[ $cmd == '!'* && $name != (s|substitute) ]]; then
    force=true cmd=${cmd:1}
  fi
  arg=${cmd##[[:space:]]#}
  if [[ -z $name && -n $arg ]]; then
    zle -M "E492: Not an editor command: ${1##[[:space:]:]#}"
    return 1
  fi

  # A range given (l1), else the default one of the command
  if (( ranged )); then
    if (( l1 > l2 )); then
      ret=$l1 l1=$l2 l2=$ret
    fi
    # (:{N} goes to the first or the last line from further)
    if [[ -z $name ]]; then
      (( l2 < 1 )) && l2=1
      (( l2 > count )) && l2=$count
    elif (( l1 < 0 || l2 > count )) ||
      [[ $l1 == 0 && $name != (r|read) ]]; then
      zle -M "E16: Invalid range"
      return 1
    fi
  else
    case $name in
      w|write|wq|x|xit) l1=1 l2=$count;;
      *) l1=$cur l2=$cur;;
    esac
  fi

  # A user command (zvm_define_command): its function gets the arguments,
  # split as the shell does, and the range, bang and raw arguments
  if [[ -n $name && -n ${ZVM_EX_USER_COMMANDS[$name]} ]]; then
    local func=${ZVM_EX_USER_COMMANDS[$name]}
    if (( ! $+functions[$func] )); then
      zle -M "E117: Unknown function: $func (for :$name)"
      return 1
    fi
    local ZVM_EX_ARGS=$arg ZVM_EX_BANG=$force
    local -i ZVM_EX_LINE1=$l1 ZVM_EX_LINE2=$l2 ZVM_EX_RANGED=$ranged
    local -a args
    # (no arguments: none, not one empty one)
    [[ -n ${arg//[[:space:]]/} ]] && args=("${(@Q)${(z)arg}}")
    $func "${args[@]}"
    return
  fi

  case $name in
    command)
      # The user commands, with the functions they run
      local -a list
      local n
      for n in ${(ko)ZVM_EX_USER_COMMANDS}; do
        [[ $n == ${arg}* ]] && list+=("$n  ${ZVM_EX_USER_COMMANDS[$n]}")
      done
      if (( $#list )); then
        zle -M "${(pj:\n:)list}"
      else
        zle -M "No user-defined commands found"
      fi
      ;;
    verbose)
      # What a key (of normal mode, or of the keymap given first) or a
      # user command runs, and who defined it (zvm_whence)
      local -a words=(${(z)arg})
      local out
      if [[ $words[1] == :* ]]; then
        out=$(zvm_whence $words[1])
      elif (( $#words > 1 )) && (( ${${(f)"$(bindkey -l)"}[(Ie)$words[1]]} )); then
        out=$(zvm_whence $words[1] "${(Q)words[2]}")
      elif (( $#words )); then
        out=$(zvm_whence vicmd "${(Q)words[1]}")
      else
        out="Usage: :verbose <keys> | <keymap> <keys> | :<Name>"
      fi
      zle -M "$out"
      ;;
    '')
      # :{N} goes to the line
      zvm_ex_goto_line $l2 "${lines[@]}"
      ;;
    w|write|wq|x|xit)
      text=${(pj:\n:)lines[l1,l2]}
      if [[ $arg == '!'* ]]; then
        zle -I
        print -r -- "$text" | ( eval "${arg:1}" )
      elif [[ -z $arg ]]; then
        if [[ -n ${text//[[:space:]]/} ]]; then
          print -s -- "$text"
          zle -M "Saved to the history"
          # The whole line: cleared, Up brings it back (from the end of
          # the history, which now has it)
          if (( l1 == 1 && l2 == count )); then
            zle .end-of-history
            BUFFER= CURSOR=0
            return
          fi
        fi
      else
        local append=false file=
        if [[ $arg == '>>'* ]]; then
          append=true arg=${${arg:2}##[[:space:]]#}
        fi
        file=${~${(e)arg}}
        if $append; then
          print -r -- "$text" 2>/dev/null >> $file
        elif [[ -e $file ]] && ! $force; then
          zle -M "E13: File exists (add ! to override)"
          return 1
        else
          print -r -- "$text" 2>/dev/null >| $file
        fi
        if (( $? )); then
          zle -M "E212: Can't open file for writing: $file"
          return 1
        fi
        zle -M "\"$file\" $(( l2 - l1 + 1 ))L written"
      fi
      [[ $name == w(|rite) ]] || zle send-break
      ;;
    r|read)
      if [[ $arg == '!'* ]]; then
        text=$(eval "${arg:1}" 2>&1 </dev/null)
      else
        local file=${~${(e)arg}}
        if [[ -z $arg || ! -f $file || ! -r $file ]]; then
          zle -M "E484: Can't open file ${arg}"
          return 1
        fi
        text=$(<$file)
      fi
      [[ -n $text ]] || return 0
      local -a new=("${(@ps:\n:)text}")
      # (an empty line as the only one: replaced)
      if [[ -z $BUFFER ]]; then
        lines=() l2=0
      fi
      lines[l2+1,l2]=("${new[@]}")
      BUFFER=${(pj:\n:)lines}
      zvm_ex_goto_line $(( l2 + 1 )) "${lines[@]}"
      ;;
    s|substitute)
      local delim=${arg[1]} part= c= pat= rep= flags=
      local -a parts
      local -i i last=0
      if [[ -z $delim || $delim == [[:alnum:]\\\"\|[:space:]] ]]; then
        zle -M "E146: Regular expressions can't be delimited by letters"
        return 1
      fi
      # The parts between the delimiters (\ followed by the delimiter is
      # the delimiter itself, other escapes are kept)
      for (( i = 2; i <= $#arg; i++ )); do
        c=${arg[i]}
        if [[ $c == '\' && ${arg[i+1]} == $delim ]]; then
          part+=$delim
          (( i++ ))
        elif [[ $c == '\' ]]; then
          part+=$c${arg[i+1]}
          (( i++ ))
        elif [[ $c == $delim && $#parts -lt 2 ]]; then
          parts+=("$part")
          part=
        else
          part+=$c
        fi
      done
      parts+=("$part")
      pat=${parts[1]} rep=${parts[2]} flags=${parts[3]}
      if [[ -z $pat ]]; then
        zle -M "E35: No previous regular expression"
        return 1
      fi
      if [[ $flags != [gi]# ]]; then
        zle -M "E488: Trailing characters: $flags"
        return 1
      fi
      # (zsh says it can't compile a wrong one, as an error)
      if [[ -n $( { [[ '' =~ $pat ]] } 2>&1 ) ]]; then
        zle -M "E383: Invalid search string: $pat"
        return 1
      fi
      for (( i = l1; i <= l2; i++ )); do
        zvm_ex_substitute_line "${lines[i]}" "$pat" "$rep" "$flags" ||
          continue
        lines[i]=$REPLY last=$i
      done
      if (( ! last )); then
        zle -M "E486: Pattern not found: $pat"
        return 1
      fi
      BUFFER=${(pj:\n:)lines}
      # (a replacement with new lines: the line where they end)
      local -a before=("${(@ps:\n:)${(pj:\n:)lines[1,last]}}")
      zvm_ex_goto_line $#before "${(@ps:\n:)BUFFER}"
      ;;
    q|quit)
      zle send-break
      ;;
    reg|regi|regis|regist|registe|register|registers|di|dis|disp|displ|displa|display)
      zvm_ex_registers "$arg"
      ;;
    cd|chd|chdir)
      local -a args
      [[ -n ${arg//[[:space:]]/} ]] && args=("${(@Q)${(z)arg}}")
      zvm_ex_cd "${args[@]}"
      ;;
    pw|pwd)
      zle -M "${(D)PWD}"
      ;;
    *)
      zle -M "E492: Not an editor command: ${1##[[:space:]:]#}"
      return 1
      ;;
  esac
}

# :registers (or :display) as Vim's: the registers that have text, with
# their type (c: characters, l: lines) and text (^J for a new line, cut
# to the width of the terminal); only those named when some are (:reg a1
# or :reg a 1)
#   zvm_ex_registers [names]
function zvm_ex_registers() {
  setopt localoptions extendedglob
  local names=${1//[[:space:]]/} name text type REPLY
  local -a reply out=('Type Name Content')
  local -i width=$(( ${COLUMNS:-80} - 11 ))
  (( width < 10 )) && width=10
  for name in '"' {0..9} {a..z} - + '*' =; do
    [[ -z $names || ${(L)names} == *"$name"* ]] || continue
    # (the clipboard only when asked for, or when there is a tool for it)
    if [[ $name == [+*] && -z $names ]]; then
      zvm_clipboard_available 2>/dev/null || continue
    fi
    zvm_register_get $name 2>/dev/null || continue
    [[ -n $REPLY ]] || continue
    type=${reply[1][1]}
    text=$REPLY
    [[ $type == l ]] && text+=$'\n'
    # (control characters as ^X, Vim's way: a new line is ^J)
    text=${text//(#m)[[:cntrl:]]/^${(#)$(( #MATCH == 127 ? 63 : #MATCH + 64 ))}}
    (( $#text > width )) && text=${text[1,width]}
    out+=("  $type  \"$name   $text")
  done
  zle -M "${(pj:\n:)out}"
}

# Change the directory from a widget, as `cd` would at the prompt: the
# prompt shows it at once (its precmd hooks run, then reset-prompt),
# the line being typed stays. Return 1 with the reason shown when it
# can't (Vim's E344)
#   zvm_cd <directory>
function zvm_cd() {
  local dir=$1 f=
  if [[ ! -d $dir ]]; then
    zle -M "E344: Can't find directory \"$dir\""
    return 1
  fi
  if ! builtin cd -- "$dir" >/dev/null 2>&1; then
    zle -M "E472: Command failed (cd $dir)"
    return 1
  fi
  # (zsh-vi-mode's own precmd hooks are for a new prompt only)
  for f in precmd $precmd_functions; do
    [[ $f != zvm_* ]] && (( ${+functions[$f]} )) && $f
  done
  zle reset-prompt
  return 0
}

# :cd as Vim's: no directory goes home, - to the last one, else to the
# directory (~ and parameters expanded, as :w's file). ZVM_CD_FUNC, when
# an extension sets it, chooses first: it gets the arguments and puts a
# directory in REPLY (return 0), fails with its reason in REPLY (return
# 1), or leaves it to :cd (return 2)
#   zvm_ex_cd [arguments...]
function zvm_ex_cd() {
  local REPLY= dir=
  if [[ -n $ZVM_CD_FUNC ]] && (( ${+functions[$ZVM_CD_FUNC]} )); then
    $ZVM_CD_FUNC "$@"
    case $? in
      0) zvm_cd "$REPLY"; return;;
      1) [[ -n $REPLY ]] && zle -M "$REPLY"; return 1;;
    esac
  fi
  case $# in
    0) dir=$HOME;;
    1)
      case $1 in
        -) dir=$OLDPWD;;
        *) dir=${~${(e)1}};;
      esac
      ;;
    *) zle -M "E172: Only one directory name allowed"; return 1;;
  esac
  [[ -n $dir ]] || { zle -M "E186: No previous directory"; return 1; }
  zvm_cd "$dir"
}

# `:` in normal and visual mode: read a command line and run it. From
# visual mode it starts with '<,'> (the lines of the selection), with a
# count with .,.+N (count lines).
function zvm_ex_command() {
  local init= REPLY=
  local -a reply
  if [[ $ZVM_MODE == ($ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK) ]]; then
    zvm_selection_bounds
    local -i l1 end=${reply[2]}
    zvm_ex_line_of ${reply[1]}; l1=$REPLY
    (( end > reply[1] )) && end=$(( end - 1 ))
    zvm_ex_line_of $end
    ZVM_EX_VISUAL=($l1 $REPLY)
    init="'<,'>"
    zvm_exit_visual_mode
  elif (( NUMERIC > 1 )); then
    init=".,.+$(( NUMERIC - 1 ))"
  elif [[ -n $NUMERIC ]]; then
    init=.
  fi
  zvm_ex_read "$init" || return 0
  [[ -n ${REPLY//[[:space:]:]/} ]] || return 0
  [[ ${ZVM_EX_HISTORY[-1]} == $REPLY ]] || ZVM_EX_HISTORY+=("$REPLY")
  zvm_ex_run "$REPLY"
}

# Get the substr position in a string
function zvm_substr_pos() {
  local pos=-1
  local len=${#1}
  local slen=${#2}
  local i=${3:-0}
  local forward=${4:-true}
  local init=${i:-$($forward && echo "$i" || echo "i=$len-1")}
  local condition=$($forward && echo "i<$len" || echo "i>=0")
  local step=$($forward && echo 'i++' || echo 'i--')
  for (($init;$condition;$step)); do
    if [[ ${1:$i:$slen} == "$2" ]]; then
      pos=$i
      break
    fi
  done
  echo $pos
}

# Parse surround from keys
function zvm_parse_surround_keys() {
  local keys=$1 REPLY
  if [[ -z $keys ]]; then
    zvm_current_keys
    keys=${REPLY//$ZVM_ESCAPE_SPACE/ }
  fi
  local action=
  local surround=
  # Keys under another prefix than s (ZVM_VI_SURROUND_PREFIX), read as s
  local p=$ZVM_VI_SURROUND_PREFIX
  if [[ $ZVM_VI_SURROUND_BINDKEY == s-prefix && -n $p && $p != s ]]; then
    if [[ $keys == "$p"[dra]* ]]; then
      keys=s${keys:$#p}
    elif [[ $keys == [vV]"$p"a* ]]; then
      keys=${keys:0:1}s${keys:$(( $#p + 1 ))}
    fi
  fi
  case "${keys}" in
    [vV]S*) action=S; surround=${keys:2};;
    [vV]sa*) action=a; surround=${keys:3};;
    s[dr]*) action=${keys:1:1}; surround=${keys:2};;
    [acd]s*) action=${keys:0:1}; surround=${keys:2};;
    [cdvy][ia]*) action=${keys:0:2}; surround=${keys:2};;
  esac
  reply=()
  [[ -n $action ]] && reply=("$action" "${surround// /$ZVM_ESCAPE_SPACE}")
}

# Jump to the bracket matching the one under or after the cursor on the
# current line (Vim's %)
function zvm_move_around_surround() {
  local i= c= le=$#BUFFER
  for ((i=CURSOR; i<$#BUFFER; i++)); do
    [[ ${BUFFER:$i:1} == $'\n' ]] && { le=$i; break }
  done
  for ((i=CURSOR; i<le; i++)); do
    c=${BUFFER:$i:1}
    [[ $c == [\(\)\[\]\{\}] ]] && break
  done
  (( i < le )) || return 1
  local -a reply; zvm_match_surround "$c"
  local ret=("${reply[@]}")
  zvm_search_bracket ${ret[1]} ${ret[2]} $i
  ret=("${reply[@]}")
  (( $#ret )) || return 1
  if [[ $c == [\(\[\{] ]]; then
    CURSOR=${ret[2]}
  else
    CURSOR=${ret[1]}
  fi
}

# Match the surround pair from the part (b and B are Vim's aliases of
# the parentheses and braces)
function zvm_match_surround() {
  reply=()
  local bchar=${1// /$ZVM_ESCAPE_SPACE}
  local echar=$bchar
  case $bchar in
    '('|')'|b) bchar='('; echar=')';;
    '['|']') bchar='['; echar=']';;
    '{'|'}'|B) bchar='{'; echar='}';;
    '<'|'>') bchar='<'; echar='>';;
    "'") ;;
    '"') ;;
    '`') ;;
    *) return;;
  esac
  reply=("$bchar" "$echar")
}

# Search the surround pair around the cursor, prints the positions of
# the opening and closing surrounds and their lengths:
#   <bpos> <epos> <blen> <elen>
function zvm_search_surround() {
  local c=$1 cursor=${2:-$CURSOR}
  case "$c" in
    t|T) zvm_search_tag $cursor; return;;
    \'|\"|\`) zvm_search_quote "$c" $cursor; return;;
  esac
  zvm_match_surround "$c"
  local ret=("${reply[@]}")
  reply=()
  if (( $#ret )); then
    zvm_search_bracket ${ret[1]} ${ret[2]} $cursor
  elif [[ -n $c ]]; then
    zvm_search_char "$c" $cursor
  fi
}

# Search the innermost bracket pair around the cursor, nested pairs are
# skipped (e.g. `f((a) b)` with the cursor at `b` gets the outer pair).
# Outside any pair, the next one after the cursor, as in Vim (not past a
# closing bracket)
function zvm_search_bracket() {
  reply=()
  local open=$1 close=$2 cursor=${3:-$CURSOR}
  local i= c= depth=0 bpos=-1 epos=-1
  if [[ ${BUFFER:$cursor:1} == "$open" ]]; then
    bpos=$cursor
  else
    for ((i=cursor-1; i>=0; i--)); do
      c=${BUFFER:$i:1}
      if [[ $c == "$close" ]]; then
        ((depth++))
      elif [[ $c == "$open" ]]; then
        (( depth == 0 )) && { bpos=$i; break }
        ((depth--))
      fi
    done
  fi
  if (( bpos < 0 )); then
    for ((i=cursor+1; i<$#BUFFER; i++)); do
      c=${BUFFER:$i:1}
      [[ $c == "$close" ]] && return
      [[ $c == "$open" ]] && { bpos=$i; break }
    done
  fi
  (( bpos >= 0 )) || return
  depth=0
  for ((i=bpos+1; i<$#BUFFER; i++)); do
    c=${BUFFER:$i:1}
    if [[ $c == "$open" ]]; then
      ((depth++))
    elif [[ $c == "$close" ]]; then
      (( depth == 0 )) && { epos=$i; break }
      ((depth--))
    fi
  done
  (( epos >= 0 )) || return
  reply=($bpos $epos 1 1)
}

# Find the next unescaped quote at or after a position, before `end`
function zvm_find_next_quote() {
  local q=$1 i=$2 end=$3
  for ((; i<end; i++)); do
    case ${BUFFER:$i:1} in
      \\) ((i++));;
      "$q") REPLY=$i; return;;
    esac
  done
  REPLY=-1
}

# Find the previous unescaped quote before a position, after `start`
function zvm_find_prev_quote() {
  local q=$1 i=$2 start=$3 n= j=
  while (( i > start )); do
    ((i--))
    n=0
    for ((j=i-1; j>=start; j--)); do
      [[ ${BUFFER:$j:1} == \\ ]] || break
      ((n++))
    done
    (( n % 2 )) && continue
    [[ ${BUFFER:$i:1} == "$q" ]] && { REPLY=$i; return }
  done
  REPLY=-1
}

# Search the quote pair on the cursor line like Vim's quote text objects:
# quotes pair up from the start of the line when the cursor is on one,
# otherwise the quotes around the cursor are used, or the next pair
# after the cursor when there is no quote before it
function zvm_search_quote() {
  reply=()
  local REPLY=
  local q=$1 cursor=${2:-$CURSOR}
  local ls=0 le=$#BUFFER i= bpos=-1 epos=-1
  for ((i=cursor-1; i>=0; i--)); do
    [[ ${BUFFER:$i:1} == $'\n' ]] && { ls=$((i+1)); break }
  done
  for ((i=cursor; i<$#BUFFER; i++)); do
    [[ ${BUFFER:$i:1} == $'\n' ]] && { le=$i; break }
  done
  if [[ ${BUFFER:$cursor:1} == "$q" ]]; then
    bpos=$ls
    while :; do
      zvm_find_next_quote "$q" $bpos $le; bpos=$REPLY
      (( bpos < 0 || bpos > cursor )) && return
      zvm_find_next_quote "$q" $((bpos+1)) $le; epos=$REPLY
      (( epos < 0 )) && return
      (( bpos <= cursor && cursor <= epos )) && break
      bpos=$((epos+1))
    done
  else
    zvm_find_prev_quote "$q" $cursor $ls; bpos=$REPLY
    if (( bpos < 0 )); then
      zvm_find_next_quote "$q" $cursor $le; bpos=$REPLY
      (( bpos < 0 )) && return
    fi
    zvm_find_next_quote "$q" $((bpos+1)) $le; epos=$REPLY
    (( epos < 0 )) && return
  fi
  reply=($bpos $epos 1 1)
}

# Search the innermost tag pair (e.g. <a href="x">...</a>) around the
# cursor
function zvm_search_tag() {
  reply=()
  local MATCH MBEGIN MEND match mbegin mend
  local cursor=${1:-$CURSOR}
  local p= gt= name= i= depth= rest= cend=
  for ((p=cursor; p>=0; p--)); do
    [[ ${BUFFER:$p:1} == '<' && ${BUFFER:$((p+1)):1} == [[:alpha:]] ]] || continue
    rest=${BUFFER:$p}
    [[ $rest =~ '^<([^[:space:]/>]+)[^>]*>' ]] || continue
    [[ $MATCH == */\> ]] && continue
    name=${match[1]}
    gt=$((p+${#MATCH}-1))
    # Find the matching closing tag, skipping nested ones of the same name
    depth=0
    for ((i=gt+1; i<$#BUFFER; i++)); do
      [[ ${BUFFER:$i:1} == '<' ]] || continue
      rest=${BUFFER:$i}
      if [[ $rest =~ "^</${(b)name}[[:space:]]*>" ]]; then
        if (( depth == 0 )); then
          cend=$((i+${#MATCH}))
          if (( cend > cursor )); then
            reply=($p $i $((gt-p+1)) ${#MATCH})
            return
          fi
          break
        fi
        ((depth--))
      elif [[ $rest =~ "^<${(b)name}([[:space:]][^>]*)?>" && $MATCH != */\> ]]; then
        ((depth++))
      fi
    done
  done
}

# Search a pair of any other character (e.g. *, |, a space) around the
# cursor on the current line, like vim-surround
function zvm_search_char() {
  reply=()
  local c=$1 cursor=${2:-$CURSOR}
  local ls=0 le=$#BUFFER i= bpos=-1 epos=-1
  for ((i=cursor-1; i>=0; i--)); do
    [[ ${BUFFER:$i:1} == $'\n' ]] && { ls=$((i+1)); break }
  done
  for ((i=cursor; i<$#BUFFER; i++)); do
    [[ ${BUFFER:$i:1} == $'\n' ]] && { le=$i; break }
  done
  for ((i=cursor-1; i>=ls; i--)); do
    [[ ${BUFFER:$i:1} == "$c" ]] && { bpos=$i; break }
  done
  if (( bpos < 0 )); then
    [[ ${BUFFER:$cursor:1} == "$c" ]] || return
    bpos=$cursor
  fi
  for ((i=bpos+2; i<le; i++)); do
    [[ ${BUFFER:$i:1} == "$c" ]] && { epos=$i; break }
  done
  (( epos >= 0 )) || return
  reply=($bpos $epos 1 1)
}

# Calculate the range of a surround text object (e.g. i", a(, it),
# prints the beginning and end (exclusive) positions
function zvm_text_object_range() {
  local action=$1 surround=$2
  zvm_search_surround "$surround"
  local ret=("${reply[@]}")
  reply=()
  (( $#ret )) || return 1
  local bpos=${ret[1]} epos=${ret[2]} blen=${ret[3]} elen=${ret[4]}
  if [[ $action == i ]]; then
    reply=($((bpos+blen)) $epos)
    return
  fi
  epos=$((epos+elen))
  # a", a' and a` also take the white space after the closing quote, or
  # before the opening quote when there is none after it
  if [[ $surround == [\'\"\`] ]]; then
    if [[ ${BUFFER:$epos:1} == [[:blank:]] ]]; then
      while [[ ${BUFFER:$epos:1} == [[:blank:]] ]]; do ((epos++)); done
    else
      while (( bpos > 0 )) && [[ ${BUFFER:$((bpos-1)):1} == [[:blank:]] ]]; do
        ((bpos--))
      done
    fi
  fi
  reply=($bpos $epos)
}

# Select surround and highlight it in visual mode
function zvm_select_surround() {
  local -a reply; zvm_parse_surround_keys
  local ret=("${reply[@]}")
  local action=${1:-${ret[1]}}
  local surround=${2:-${ret[2]//$ZVM_ESCAPE_SPACE/ }}
  zvm_text_object_range ${action:1:1} "$surround"
  ret=("${reply[@]}")
  if (( ! $#ret )); then
    zvm_exit_visual_mode
    return
  fi
  MARK=${ret[1]}; CURSOR=$((ret[2]-1))

  # refresh for highlight redraw
  zle redisplay
}

# Read one key for a surround command, Esc and Ctrl-C cancel it
function zvm_surround_read_key() {
  local key=
  zvm_enter_oppend_mode
  read -k 1 key
  zvm_exit_oppend_mode
  case "$key" in
    $'\e'|$'\x03') return 1;;
  esac
  local -a escapes=(${=ZVM_VI_ESCAPE_BINDKEY//\^\[/$'\e'})
  (( ${escapes[(Ie)$key]} )) && return 1
  REPLY=$key
}

# Read a line of input (e.g. a tag name), shown after the prompt. Enter
# ends it, so do the given keys (they are kept), Esc cancels it.
function zvm_surround_input() {
  local prompt=$1 enders=$2 input= key=
  while :; do
    zle -M "${prompt}${input}"
    zle -R
    read -k 1 key || return 1
    case "$key" in
      $'\r'|$'\n') break;;
      $'\e'|$'\x03') zle -M ''; zle -R; return 1;;
      $'\x7f'|$'\b') input=${input%?};;
      *)
        input+=$key
        [[ -n $enders && $enders == *"$key"* ]] && break
        ;;
    esac
  done
  zle -M ''; zle -R
  REPLY=$input
}

# Wrap text in a new surround the way vim-surround does, the result is
# in REPLY:
#   ( [ {      add the brackets with a space inside: ( text )
#   ) ] } >    add the brackets without spaces: (text)
#   b B r a    aliases of ) } ] >
#   t < T      a tag, asking for its name (and attributes)
#   f F        a function call, asking for the function name
#   s :        a leading space or colon
#   p          surround with blank lines
#   other      the same character on both sides, letters remove nothing
# The type is v (characters) or V (lines); the removed surround of a
# change keeps its tag attributes.
function zvm_surround_wrap() {
  setopt localoptions extendedglob
  local MATCH MBEGIN MEND match mbegin mend
  local newchar=$1 keeper=$2 type=${3:-v} removed=$4 special=${5:-false}
  local before= after= pairs='b()B{}r[]a<>' initspaces= idx=
  if [[ $type == V ]]; then
    initspaces=${(M)keeper##[[:blank:]]#}
  else
    local ls=${LBUFFER##*$'\n'}
    initspaces=${(M)ls##[[:blank:]]#}
  fi
  idx=${pairs[(i)${(b)newchar}]}
  case "$newchar" in
    ' ') ;;
    p) before=$'\n'; after=$'\n\n';;
    s) before=' ';;
    :) before=':';;
    t|T|'<')
      local default=
      if [[ $newchar == T ]]; then
        default=${${removed#<}%%>*}
      fi
      zvm_surround_input '<' '>' || return 1
      local tag=${REPLY:-$default}
      [[ -z $tag ]] && return 1
      local keep_attributes=true attributes=
      [[ $tag == *'>' ]] && keep_attributes=false
      tag=${tag%%>#}
      if $keep_attributes && [[ $removed =~ '^<[^[:space:]>]+([^>]*)>' ]]; then
        attributes=${match[1]}
      fi
      if [[ $tag == */ ]]; then
        before="<${tag%/}${attributes} />"
      else
        before="<${tag}${attributes}>"
        after="</${tag%% *}>"
      fi
      ;;
    f|F)
      zvm_surround_input 'function: ' || return 1
      [[ -z $REPLY ]] && return 1
      before="${REPLY%\(}("
      after=')'
      if [[ $newchar == F ]]; then
        before+=' '; after=" $after"
      fi
      ;;
    *)
      if (( idx <= $#pairs )); then
        local spc=
        (( (idx - 1) % 3 == 1 )) && spc=' '
        idx=$(( (idx - 1) / 3 * 3 + 1 ))
        before=${pairs[idx+1]}$spc
        after=$spc${pairs[idx+2]}
      elif [[ $newchar != [[:alpha:]] ]]; then
        before=$newchar
        after=$newchar
      fi
      ;;
  esac
  after=${after//$'\n'/$'\n'$initspaces}
  if [[ $type == V ]]; then
    before=${before%%[ ]#}
    after=${after##[ ]#}
    [[ $after != $'\n'* ]] && after=$initspaces$after
    if [[ $keeper != *$'\n' && $after != $'\n'* ]]; then
      keeper+=$'\n'
    elif [[ $keeper == *$'\n' && $after == $'\n'* ]]; then
      after=${after:1}
    fi
    if [[ $keeper != $'\n'* && ! $before =~ $'\n[[:blank:]]*$' ]]; then
      before+=$'\n'
      $special && before+=$'\t'
    elif [[ $keeper == $'\n'* && $before =~ $'\n[[:blank:]]*$' ]]; then
      keeper=${keeper:1}
    fi
    before=$initspaces$before
  fi
  # Indent the text by the white space at the end of before (S in
  # visual-line mode puts a tab there)
  if [[ $before =~ $'\n([[:blank:]]+)$' ]]; then
    local padding=${match[1]}
    before=${before%$padding}
    local -a lines=("${(@f)keeper}")
    local i=
    for ((i=1; i<=$#lines; i++)); do
      [[ -n ${lines[i]} ]] && lines[i]=$padding${lines[i]}
    done
    keeper=${(pj:\n:)lines}
  fi
  REPLY=$before$keeper$after
}

# Add a surround around a range (S and sa in visual mode, ys and sa with
# a motion), the range is the visual selection when not given. Trailing
# white space of a motion range is kept outside of the surround.
function zvm_surround_add() {
  setopt localoptions extendedglob
  local newchar=$1 bpos=$2 epos=$3 type=${4:-v} motion=${5:-false}
  local ret= REPLY=
  if [[ -z $bpos ]]; then
    if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_LINE ]]; then
      type=V
      local -a reply; zvm_selection_region $ZVM_MODE_VISUAL_LINE
      ret=("${reply[@]}")
    else
      local -a reply; zvm_selection_bounds
      ret=("${reply[@]}")
    fi
    bpos=${ret[1]} epos=${ret[2]}
  fi
  if [[ -z $newchar ]]; then
    if ! zvm_surround_read_key; then
      zvm_exit_visual_mode
      return 1
    fi
    newchar=$REPLY
  fi
  local keeper=${BUFFER:$bpos:$((epos-bpos))} append=
  if [[ $type == v ]] && $motion; then
    append=${(M)keeper%%[[:blank:]]#}
    keeper=${keeper%%[[:blank:]]#}
  fi
  # S in visual-line mode also indents the lines
  local special=false
  [[ $type == V ]] && ! $motion && special=true
  if ! zvm_surround_wrap "$newchar" "$keeper" $type "" $special; then
    zvm_exit_visual_mode
    return 1
  fi
  BUFFER="${BUFFER:0:$bpos}${REPLY}${append}${BUFFER:$epos}"
  case $ZVM_MODE in
    $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE)
      zvm_exit_visual_mode false
      ;;
  esac
  CURSOR=$bpos
}

# Add a surround with a motion or text object (ys in classic mode, sa in
# s-prefix mode), yss surrounds the current line
function zvm_surround_operator() {
  local key=
  zvm_enter_oppend_mode
  read -k 1 key
  zvm_exit_oppend_mode
  case "$key" in
    $'\e'|$'\x03') return;;
  esac
  local cursor=$CURSOR
  if [[ $key == s ]]; then
    # The current line without its leading and trailing white space
    local bpos=$CURSOR epos=$CURSOR
    while (( bpos > 0 )) && [[ ${BUFFER:$((bpos-1)):1} != $'\n' ]]; do ((bpos--)); done
    while (( epos < $#BUFFER )) && [[ ${BUFFER:$epos:1} != $'\n' ]]; do ((epos++)); done
    while [[ ${BUFFER:$bpos:1} == [[:blank:]] ]] && (( bpos < epos )); do ((bpos++)); done
    zvm_surround_add "" $bpos $epos v true
    return
  fi
  # Select the range with the motion like the y operator does
  ZVM_RANGE_SELECT_ONLY=true
  zvm_range_handler "y${key}"
  local ret=$?
  ZVM_RANGE_SELECT_ONLY=false
  if [[ $ret != $ZVM_RANGE_HANDLER_RET_OK ]]; then
    zvm_exit_visual_mode false
    CURSOR=$cursor
    return
  fi
  local type=v
  [[ $ZVM_MODE == $ZVM_MODE_VISUAL_LINE ]] && type=V
  local -a range
  if [[ $type == V ]]; then
    local -a reply; zvm_selection_region $ZVM_MODE_VISUAL_LINE
    range=("${reply[@]}")
  else
    local -a reply; zvm_selection_bounds
    range=("${reply[@]}")
  fi
  zvm_exit_visual_mode false
  zvm_surround_add "" ${range[1]} ${range[2]} $type true || CURSOR=$cursor
}

# Change surround in vicmd or visual mode
function zvm_change_surround() {
  setopt localoptions extendedglob
  local REPLY=
  local -a reply; zvm_parse_surround_keys
  local ret=("${reply[@]}")
  local action=${1:-${ret[1]}}
  local surround=${2:-${ret[2]//$ZVM_ESCAPE_SPACE/ }}
  local bpos=${3} epos=${4}

  case $action in
    S|y|a)
      zvm_surround_add "$surround" $bpos $epos
      return
      ;;
  esac

  # The surround to change or delete
  if [[ -z $surround ]]; then
    zvm_surround_read_key || return
    surround=$REPLY
  fi
  local target=$surround spc=false
  if [[ $target == ' '? ]]; then
    target=${target:1}; spc=true
  fi
  case $target in
    a) target='>';;
    r) target=']';;
  esac
  zvm_search_surround "$target"
  ret=("${reply[@]}")
  (( ${#ret[@]} )) || return
  bpos=${ret[1]} epos=${ret[2]}
  local blen=${ret[3]} elen=${ret[4]}
  local head=${BUFFER:0:$bpos}
  local keeper=${BUFFER:$((bpos+blen)):$((epos-bpos-blen))}
  local foot=${BUFFER:$((epos+elen))}
  local removed=${BUFFER:$bpos:$blen}

  # An opening bracket (or T) also removes the white space inside
  if [[ $target == [\[\(\{\<T] ]] || $spc; then
    keeper=${keeper##[[:space:]]#}
    keeper=${keeper%%[[:space:]]#}
  fi

  case $action in
    c|r)
      zvm_highlight custom $bpos $((bpos+blen))
      # (zvm_highlight redraws it: a `zle redisplay` here, before reading
      # the key, made the next redraw of the prompt start a line higher
      # and eat the line above a multi-line prompt)
      zvm_highlight custom $epos $((epos+elen))
      if ! zvm_surround_read_key; then
        zvm_highlight clear
        return
      fi
      if ! zvm_surround_wrap "$REPLY" "$keeper" v "$removed"; then
        zvm_highlight clear
        return
      fi
      keeper=$REPLY
      ;;
  esac

  BUFFER="${head}${keeper}${foot}"

  # Clear highliht
  zvm_highlight clear

  # Like vim-surround, leave the cursor on the opening surround
  CURSOR=$bpos
}


# Repeat the last change (.): type its keys again, with the count given
# to . instead of its own (not for one made in visual mode, which takes
# as much text again), and the text its insert mode typed
function zvm_repeat_change() {
  [[ -n $ZVM_CHANGE_KEYS ]] || return 0
  local count=$ZVM_CHANGE_COUNT
  (( ${+NUMERIC} )) && ! $ZVM_CHANGE_VISUAL && count=$NUMERIC
  # A change naming register 1-8 is repeated with the next one, as in Vim
  # ("1p.. puts registers 1, 2 and 3)
  if [[ $ZVM_CHANGE_KEYS == \"[1-8]* ]]; then
    ZVM_CHANGE_KEYS=\"$(( ${ZVM_CHANGE_KEYS[2]} + 1 ))${ZVM_CHANGE_KEYS:2}
  fi
  local keys=$count$ZVM_CHANGE_KEYS
  # One naming the expression register works out its last expression
  # again (Enter on an empty = line), as in Vim
  [[ $ZVM_CHANGE_KEYS == \"=* ]] && keys=${keys/\"=/\"=$'\r'}
  if $ZVM_CHANGE_ENTERS_INSERT; then
    ZVM_REPLAY_TEXT=$ZVM_CHANGE_TEXT ZVM_REPLAY_DELETED=$ZVM_CHANGE_DELETED
    keys+=${(g:ce:)ZVM_REPLAY_INSERT_KEY}${(g:ce:)ZVM_REPLAY_EXIT_KEY}
  fi
  zle -U -- "$keys"
}

# Select a word under the cursor
function zvm_select_in_word() {
  local MATCH MBEGIN MEND match mbegin mend
  local cursor=${1:-$CURSOR}
  local buffer=${2:-$BUFFER}
  local bpos=$cursor epos=$cursor
  local pattern='[0-9a-zA-Z_]'

  if ! [[ "${buffer:$cursor:1}" =~ $pattern ]]; then
    pattern="[^${pattern:1:-1} ]"
  fi

  for ((; $bpos>=0; bpos--)); do
    [[ "${buffer:$bpos:1}" =~ $pattern ]] || break
  done
  for ((; $epos<$#buffer; epos++)); do
    [[ "${buffer:$epos:1}" =~ $pattern ]] || break
  done

  bpos=$((bpos+1))

  # The ending position must be greater than 0
  if (( epos > 0 )); then
    epos=$((epos-1))
  fi

  reply=($bpos $epos)
}

# Switch keyword
function zvm_switch_keyword() {
  local MATCH MBEGIN MEND match mbegin mend
  local count=${NUMERIC:-1} n=
  local increase=
  case $ZVM_SWITCH_KEYWORD_DIRECTION in
    increase) increase=true;;
    decrease) increase=false;;
    *)
      local REPLY=; zvm_current_keys
      if [[ $REPLY == $'\x01' ]]; then
        increase=true
      else
        increase=false
      fi
      ;;
  esac
  local widget=zvm_switch_keyword_increase
  $increase || widget=zvm_switch_keyword_decrease

  # A keyword under the cursor (of a handler such as the switch pack's),
  # switched count times, or else a number at or after the cursor like Vim
  for ((n=0; n<count; n++)); do
    zvm_switch_keyword_once $increase || break
  done
  if (( n == 0 )); then
    if (( ! ${zvm_switch_keyword_handlers[(Ie)zvm_switch_number]} )) ||
      ! zvm_switch_number_on_line $increase $count; then
      return 1
    fi
  fi

  zvm_record_widget_repeat $widget
  zle reset-prompt
}

# Ctrl-A and Ctrl-X with a direction, for repeating them with .
function zvm_switch_keyword_increase() {
  local ZVM_SWITCH_KEYWORD_DIRECTION=increase
  zvm_switch_keyword
}

function zvm_switch_keyword_decrease() {
  local ZVM_SWITCH_KEYWORD_DIRECTION=decrease
  zvm_switch_keyword
}

# Switch the keyword under the cursor once with the keyword handlers
# (numbers are left to zvm_switch_number_on_line)
function zvm_switch_keyword_once() {
  local MATCH MBEGIN MEND match mbegin mend
  local increase=$1
  local bpos= epos= cpos=$CURSOR

  # Cursor position cases:
  #
  # 1. Cursor on symbol:
  # 2+2   => +
  # 2-2   => -
  # 2 + 2 => +
  # 2 +2  => +2
  # 2 -2  => -2
  # 2 -a  => -a
  #
  # 2. Cursor on number or alpha:
  # 2+2   => +2
  # 2-2   => -2
  # 2 + 2 => 2
  # 2 +2  => +2
  # 2 -2  => -2
  # 2 -a  => -a

  # If cursor is on the `+` or `-`, we need to check if it is a
  # number with a sign or an operator, only the number needs to
  # forward the cursor.
  if [[ ${BUFFER:$cpos:2} =~ [+-][0-9] ]]; then
    if [[ $cpos == 0 || ${BUFFER:$((cpos-1)):1} =~ [^0-9] ]]; then
      cpos=$((cpos+1))
    fi

  # If cursor is on the `+` or `-`, we need to check if it is a
  # short option, only the short option needs to forward the cursor.
  elif [[ ${BUFFER:$cpos:2} =~ [+-][a-zA-Z] ]]; then
    if [[ $cpos == 0 || ${BUFFER:$((cpos-1)):1} == ' ' ]]; then
      cpos=$((cpos+1))
    fi
  fi

  local -a reply; zvm_select_in_word $cpos
  local result=("${reply[@]}")
  bpos=${result[1]} epos=$((${result[2]}+1))

  # Move backward the cursor
  if [[ $bpos != 0 && ${BUFFER:$((bpos-1)):1} == [+-] ]]; then
    bpos=$((bpos-1))
  fi

  local word=${BUFFER:$bpos:$((epos-bpos))}

  # Execute extra commands. (A handler gets the word; one that looks
  # around it, e.g. at a date, finds it in BUFFER from ZVM_SWITCH_START)
  local handler ZVM_SWITCH_START=$bpos
  for handler in $zvm_switch_keyword_handlers; do
    if [[ $handler == zvm_switch_number ]] || ! zvm_exist_command ${handler}; then
      continue
    fi

    result=($($handler $word $increase));

    if (( $#result == 0 )); then
      continue
    fi

    epos=$(( bpos + ${result[3]} ))
    bpos=$(( bpos + ${result[2]} ))

    if (( cpos < bpos )) || (( cpos >= epos )); then
      continue
    fi

    # Save to history and only keep some recent records
    zvm_switch_keyword_history+=("${handler}:${word}")
    zvm_switch_keyword_history=("${zvm_switch_keyword_history[@]: -10}")

    BUFFER="${BUFFER:0:$bpos}${result[1]}${BUFFER:$epos}"
    # (on its last character, or where the handler says, e.g. on the
    # same part of a date for the next of a count)
    CURSOR=$((bpos + ${result[4]:-$(( ${#result[1]} - 1 ))}))
    return 0
  done
  return 1
}

# Add a count to the number at or after the cursor on the line, as Vim's
# Ctrl-A and Ctrl-X with the kinds of number of ZVM_NRFORMATS: decimal (a
# - right before it is its sign), hexadecimal (0x), binary (0b), octal
# (a leading 0) or a single letter, the width of leading zeros kept. It
# finds the number as Vim does (do_addsub in its ops.c).
function zvm_switch_number_on_line() {
  setopt localoptions case_match
  local MATCH MBEGIN MEND match mbegin mend
  local increase=$1
  local -i count=${2:-1}
  local -a nf=(${(s:,:)${ZVM_NRFORMATS// /,}})
  local dobin=false dohex=false dooct=false doalp=false
  local dounsigned=false doblank=false
  (( ${nf[(Ie)bin]} )) && dobin=true
  (( ${nf[(Ie)hex]} )) && dohex=true
  (( ${nf[(Ie)octal]} )) && dooct=true
  (( ${nf[(Ie)alpha]} )) && doalp=true
  (( ${nf[(Ie)unsigned]} )) && dounsigned=true
  (( ${nf[(Ie)blank]} )) && doblank=true

  local -i ls=$CURSOR le=$CURSOR
  while (( ls > 0 )) && [[ ${BUFFER:$((ls-1)):1} != $'\n' ]]; do ((ls--)); done
  while (( le < $#BUFFER )) && [[ ${BUFFER:$le:1} != $'\n' ]]; do ((le++)); done
  local line=${BUFFER:$ls:$((le-ls))}
  local -i pos=$((CURSOR-ls)) col=$((CURSOR-ls))

  # Back to the start of a hexadecimal or binary number the cursor is in
  if $dobin; then
    while (( col > 0 )) && [[ ${line:$col:1} == [01] ]]; do ((col--)); done
  fi
  if $dohex; then
    while (( col > 0 )) && [[ ${line:$col:1} == [0-9a-fA-F] ]]; do
      ((col--))
    done
  fi
  # (on the x of a hexadecimal number)
  local hexstart=false
  if (( col > 0 )) && [[ ${line:$col:1} == [xX] &&
    ${line:$((col-1)):1} == 0 && ${line:$((col+1)):1} == [0-9a-fA-F] ]]; then
    hexstart=true
  fi
  if $dobin && $dohex && ! $hexstart; then
    # (a binary number is hexadecimal digits too: look again)
    col=pos
    while (( col > 0 )) && [[ ${line:$col:1} == [0-9] ]]; do ((col--)); done
  fi
  if { $dohex && (( col > 0 )) && [[ ${line:$col:1} == [xX] &&
      ${line:$((col-1)):1} == 0 && ${line:$((col+1)):1} == [0-9a-fA-F] ]] } ||
    { $dobin && (( col > 0 )) && [[ ${line:$col:1} == [bB] &&
      ${line:$((col-1)):1} == 0 && ${line:$((col+1)):1} == [01] ]] }; then
    ((col--))
  else
    # Forward to a digit (or a letter), then back to the start of its number
    col=pos
    while (( col < $#line )) && [[ ${line:$col:1} != [0-9] ]] &&
      ! { $doalp && [[ ${line:$col:1} == [a-zA-Z] ]] }; do
      ((col++))
    done
    while (( col > 0 )) && [[ ${line:$((col-1)):1} == [0-9] ]] &&
      ! { $doalp && [[ ${line:$col:1} == [a-zA-Z] ]] }; do
      ((col--))
    done
  fi

  local first=${line:$col:1} new= i=
  local -i bpos=col epos=col+1
  if $doalp && [[ $first == [a-zA-Z] ]]; then
    # A letter, which stops at a and z
    local base=a
    [[ $first == [A-Z] ]] && base=A
    local -i ord=$(( #first - #base ))
    if $increase; then
      (( ord = 25 - ord < count ? 25 : ord + count ))
    else
      (( ord = ord < count ? 0 : ord - count ))
    fi
    local -i code=$(( #base + ord ))
    new=${(#)code}
  elif [[ $first == [0-9] ]]; then
    local negative=false blank_unsigned=false
    if (( col > 0 )) && [[ ${line:$((col-1)):1} == - ]] && ! $dounsigned; then
      if $doblank && (( col >= 2 )) &&
        [[ ${line:$((col-2)):1} != [[:blank:]] ]]; then
        # (a - right after a word, as in file-2, is no sign)
        blank_unsigned=true
      else
        negative=true
      fi
    fi

    local rest=${line:$col} pre=
    if $dohex && [[ $rest =~ '^0[xX][0-9a-fA-F]+' ]]; then
      pre=x
    elif $dobin && [[ $rest =~ '^0[bB][01]+' ]]; then
      pre=b
    elif $dooct && [[ $rest =~ '^0[0-7]+' ]] &&
      [[ ${rest:$MEND:1} != [89] ]]; then
      # (only octal digits after the 0: 017, not 019)
      pre=0
    else
      [[ $rest =~ '^[0-9]+' ]]
    fi
    local token=$MATCH
    epos=$((col + $#token))

    case $pre in
      x|b)
        # (no sign: a - before them is left alone)
        local -a ret
        new=$token
        for ((i=0; i<count; i++)); do
          ret=($(zvm_switch_number $new $increase))
          new=${ret[1]}
        done
        ;;
      0)
        local -i n=$(( 8#${token:1} ))
        if $increase; then (( n += count )); else (( n -= count )); fi
        # (below zero, it wraps around as an unsigned 64-bit number)
        local digits=
        printf -v digits '%o' $n
        (( $#digits < $#token - 1 )) && digits=${(l:$(($#token-1))::0:)digits}
        new=0$digits
        ;;
      *)
        local -i n=$(( 10#$token ))
        $negative && (( n = -n ))
        if $increase; then (( n += count )); else (( n -= count )); fi
        # (unsigned: it stops at zero)
        if (( n < 0 )) && { $dounsigned || $blank_unsigned }; then
          n=0
        fi
        local digits=${n#-}
        # (leading zeros, but not where it would look octal)
        if [[ $first == 0 ]] && ! $dooct && (( $#digits < $#token )); then
          digits=${(l:$#token::0:)digits}
        fi
        new=$digits
        (( n < 0 )) && new=-$digits
        $negative && ((bpos--))
        ;;
    esac
  else
    return 1
  fi

  BUFFER="${BUFFER:0:$((ls+bpos))}${new}${BUFFER:$((ls+epos))}"
  CURSOR=$((ls + bpos + ${#new} - 1))
}

# Switch number keyword
function zvm_switch_number {
  setopt local_options case_match
  local MATCH MBEGIN MEND match mbegin mend
  local word=$1
  local increase=${2:-true}
  local result= bpos= epos=

  # Hexadecimal
  if [[ $word =~ [^0-9]?(0[xX][0-9a-fA-F]*) ]]; then
    local number=${match[1]}
    local prefix=${number:0:2}
    bpos=$((mbegin-1)) epos=$mend

    # Hexadecimal cases:
    #
    # 1. Increment:
    # 0xDe => 0xdf
    # 0xdE => 0xDF
    # 0xde0 => 0xddf
    # 0xffffffffffffffff => 0x0000000000000000
    # 0X9 => 0XA
    # 0Xdf => 0Xe0
    #
    # 2. Decrement:
    # 0xdE0 => 0xDDF
    # 0xffFf0 => 0xfffef
    # 0xfffF0 => 0xFFFEF
    # 0x0 => 0xffffffffffffffff
    # 0X0 => 0XFFFFFFFFFFFFFFFF
    # 0Xf => 0Xe

    local lower=true
    if [[ $number =~ [A-Z][0-9]*$ ]]; then
      lower=false
    fi

    # Fix the number truncated after 15 digits issue
    local h=
    if (( $#number > 17 )); then
      local d=$(($#number - 15))
      h=${number:0:$d}
      number="0x${number:$d}"
    fi

    local p=$(($#number - 2))

    if $increase; then
      if (( $number == 0x${(l:15::f:)} )); then
        h=$(([##16]$h+1))
        h=${h: -1}
        number=${(l:15::0:)}
      else
        h=${h:2}
        number=$(([##16]$number + 1))
      fi
    else
      if (( $number == 0 )); then
        if (( ${h:-0} == 0 )); then
          h=f
        else
          h=$(([##16]$h-1))
          h=${h: -1}
        fi
        number=${(l:15::f:)}
      else
        h=${h:2}
        number=$(([##16]$number - 1))
      fi
    fi

    # Padding with zero
    if (( $#number < $p )); then
      number=${(l:$p::0:)number}
    fi

    result="${h}${number}"

    # Transform the case
    if $lower; then
      result="${(L)result}"
    fi

    result="${prefix}${result}"

  # Binary
  elif [[ $word =~ [^0-9]?(0[bB][01]*) ]]; then
    # Binary cases:
    #
    # 1. Increment:
    # 0b1 => 0b10
    # 0x1111111111111111111111111111111111111111111111111111111111111111 =>
    # 0x0000000000000000000000000000000000000000000000000000000000000000
    # 0B0 => 0B1
    #
    # 2. Decrement:
    # 0b1 => 0b0
    # 0b100 => 0b011
    # 0B010 => 0B001
    # 0b0 =>
    # 0x1111111111111111111111111111111111111111111111111111111111111111

    local number=${match[1]}
    local prefix=${number:0:2}
    bpos=$((mbegin-1)) epos=$mend

    # Fix the number truncated after 63 digits issue
    local h=
    if (( $#number > 65 )); then
      local d=$(($#number - 63))
      h=${number:0:$d}
      number="0b${number:$d}"
    fi

    local p=$(($#number - 2))

    if $increase; then
      if (( $number == 0b${(l:63::1:)} )); then
        h=$(([##2]$h+1))
        h=${h: -1}
        number=${(l:63::0:)}
      else
        h=${h:2}
        number=$(([##2]$number + 1))
      fi
    else
      if (( $number == 0b0 )); then
        if (( ${h:-0} == 0 )); then
          h=1
        else
          h=$(([##2]$h-1))
          h=${h: -1}
        fi
        number=${(l:63::1:)}
      else
        h=${h:2}
        number=$(([##2]$number - 1))
      fi
    fi

    # Padding with zero
    if (( $#number < $p )); then
      number=${(l:$p::0:)number}
    fi

    result="${prefix}${number}"

  # Decimal
  elif [[ $word =~ ([-+]?[0-9]+) ]]; then
    # Decimal cases:
    #
    # 1. Increment:
    # 0 => 1
    # 99 => 100
    #
    # 2. Decrement:
    # 0 => -1
    # 10 => 9
    # aa1230xa => aa1231xa
    # aa1230bb => aa1231bb
    # aa123a0bb => aa124a0bb

    local number=${match[1]}
    bpos=$((mbegin-1)) epos=$mend

    if $increase; then
      result=$(($number + 1))
    else
      result=$(($number - 1))
    fi

    # Check if need the plus sign prefix
    if [[ ${word:$bpos:1} == '+' ]]; then
      result="+${result}"
    fi
  fi

  if [[ $result ]]; then
    echo $result $bpos $epos
  fi
}

# Whether zsh takes #rrggbb colours in highlight styles (zsh 5.7+)
ZVM_HIGHLIGHT_TRUE_COLOR=false
if zvm_zsh_is_at_least 5 7; then
  ZVM_HIGHLIGHT_TRUE_COLOR=true
fi

# Set REPLY to the xterm 256-colour index nearest to a #rrggbb colour;
# any other colour (e.g. red, 160) is kept as it is
function zvm_256_color() {
  REPLY=$1
  local x='[0-9a-fA-F]'
  [[ $1 == \#$~x$~x$~x$~x$~x$~x ]] || return 0
  local -a c=($(( 16#${1:1:2} )) $(( 16#${1:3:2} )) $(( 16#${1:5:2} )))
  local -i i= v=
  for i in 1 2 3; do
    v=${c[i]}
    if (( v < 48 )); then
      c[i]=0
    elif (( v < 115 )); then
      c[i]=1
    else
      c[i]=$(( (v - 35) / 40 ))
    fi
  done
  REPLY=$(( 16 + 36 * c[1] + 6 * c[2] + c[3] ))
}

# Build a highlight specification (e.g. "bg=#4e4e4e" or "fg=white,bg=red,bold")
# in REPLY from the given (or the configured) foreground, background
# and extra style. The extra style `default` means no extra style; it is not a
# valid zsh highlight attribute, and as such it would make zsh drop
# the rest of a region_highlight entry (including our memo).
function zvm_highlight_style() {
  local fg=${1:-$ZVM_VI_HIGHLIGHT_FOREGROUND}
  local bg=${2:-$ZVM_VI_HIGHLIGHT_BACKGROUND}
  local es=${3:-$ZVM_VI_HIGHLIGHT_EXTRASTYLE}
  # zsh < 5.7 has no #rrggbb colours and would drop the whole style
  # (the default colours are #rrggbb): use the nearest of 256 colours
  if ! $ZVM_HIGHLIGHT_TRUE_COLOR; then
    [[ -n $fg ]] && { zvm_256_color $fg; fg=$REPLY }
    [[ -n $bg ]] && { zvm_256_color $bg; bg=$REPLY }
  fi
  # An empty colour is left out, so the text keeps its own (the default
  # foreground is empty: syntax highlighting stays visible in a selection)
  local -a parts=(${fg:+fg=$fg} ${bg:+bg=$bg})
  [[ -n $es && $es != default ]] && parts+=($es)
  # Nothing at all would leave the selection invisible
  (( $#parts )) || parts=(standout)
  REPLY=${(j:,:)parts}
}

# Keep the `region` style of zle_highlight in sync with the visual
# selection style, so that zle and highlighting plugins which re-apply
# zle_highlight themselves (e.g. zsh-syntax-highlighting and
# fast-syntax-highlighting) draw the selection in our colours, no
# matter in which order their highlighting runs. A region style that
# the user configured is left untouched.
function zvm_sync_zle_highlight_region() {
  local REPLY=
  zvm_highlight_style
  local entry="region:$REPLY"
  local current=${zle_highlight[(r)region:*]}

  # The region style is configured by the user
  if [[ -n $current && $current != $ZVM_ZLE_HIGHLIGHT_REGION ]]; then
    return
  fi

  # Highlighting off: zle's own region style (taking ours out if it was
  # set before)
  if ! $ZVM_VI_HIGHLIGHT_ENABLED; then
    if [[ -n $current ]]; then
      typeset -ga zle_highlight
      zle_highlight=("${(@)zle_highlight:#region:*}")
      ZVM_ZLE_HIGHLIGHT_REGION=
    fi
    return
  fi

  if [[ $current != $entry ]]; then
    # (zle reads it from the global scope)
    typeset -ga zle_highlight
    zle_highlight=("${(@)zle_highlight:#region:*}" "$entry")
    ZVM_ZLE_HIGHLIGHT_REGION=$entry
  fi
}

# Highlight the text just put (p/P). Like the native vi put, the
# highlight only lasts until the next change (cursor, buffer or mode).
function zvm_highlight_put() {
  # (in place of a yank highlight)
  [[ $ZVM_PUT_HIGHLIGHT_STATE == yank:* ]] && zvm_clear_put_highlight force
  zvm_highlight custom $1 $2
  ZVM_PUT_HIGHLIGHT_STATE="$ZVM_MODE:$CURSOR:$BUFFER"
}

# Highlight the text just yanked: zvm_highlight_yank <"start end"...>.
# It goes at the next change, as the put highlight does, or after
# ZVM_VI_HIGHLIGHT_YANK_DURATION seconds
function zvm_highlight_yank() {
  zvm_highlight ranges "$@"
  # (the state is taken once the widget is done, see
  # zvm_clear_put_highlight: the widget may still move the cursor)
  ZVM_PUT_HIGHLIGHT_STATE=yank:pending
  zvm_yank_highlight_timer_stop
  zmodload zsh/zselect 2>/dev/null || return 0
  local -i cs=$(( ZVM_VI_HIGHLIGHT_YANK_DURATION * 100 ))
  (( cs > 0 )) || cs=1
  # A file descriptor that becomes readable (end of file) when the time
  # is up, without an external command (zselect waits). Not a job of its
  # own (see zvm_async)
  setopt localoptions nomonitor
  exec {ZVM_YANK_HIGHLIGHT_FD}< <(zselect -t $cs)
  (( ${+widgets[zvm_yank_highlight_timeout]} )) ||
    zle -N zvm_yank_highlight_timeout
  zle -F -w $ZVM_YANK_HIGHLIGHT_FD zvm_yank_highlight_timeout
}

# Stop the timer of the yank highlight, if any
function zvm_yank_highlight_timer_stop() {
  [[ -n $ZVM_YANK_HIGHLIGHT_FD ]] || return 0
  local fd=$ZVM_YANK_HIGHLIGHT_FD
  ZVM_YANK_HIGHLIGHT_FD=
  zle -F $fd 2>/dev/null
  exec {fd}<&-
}

# The time of the yank highlight is up (a widget zle runs then): clear
# it, unless something else (e.g. a put) is highlighted since
function zvm_yank_highlight_timeout() {
  zvm_yank_highlight_timer_stop
  [[ $ZVM_PUT_HIGHLIGHT_STATE == yank:* ]] || return 0
  zvm_clear_put_highlight force
  zle -R
}

# Clear the put highlight once anything changed since the put, or
# always with "force"
function zvm_clear_put_highlight() {
  [[ -z $ZVM_PUT_HIGHLIGHT_STATE ]] && return
  # (a yank highlight: changes count from the end of the yank widget)
  if [[ $ZVM_PUT_HIGHLIGHT_STATE == yank:pending && $1 != force ]]; then
    ZVM_PUT_HIGHLIGHT_STATE="yank:$ZVM_MODE:$CURSOR:$BUFFER"
    return
  fi
  if [[ $1 != force &&
    ${ZVM_PUT_HIGHLIGHT_STATE#yank:} == "$ZVM_MODE:$CURSOR:$BUFFER" ]]; then
    return
  fi
  ZVM_PUT_HIGHLIGHT_STATE=
  zvm_yank_highlight_timer_stop
  zvm_highlight clear noredraw
}

# Highlight content
function zvm_highlight() {
  local opt=${1:-mode}
  local region=()
  local redraw=false update=false

  # Handle region by the option
  case "$opt" in
    mode)
      case "$ZVM_MODE" in
        $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE)
          # (highlighting off: zle draws the selection, the region)
          if ! $ZVM_VI_HIGHLIGHT_ENABLED; then
            zvm_sync_zle_highlight_region
            [[ $2 == noredraw ]] || zle -R
            return
          fi
          local -a reply; zvm_selection_region
          local ret=("${reply[@]}")
          local bpos=$((ret[1])) epos=$((ret[2]))
          local REPLY=
          zvm_highlight_style
          region=("$bpos $epos $REPLY${ZVM_REGION_HIGHLIGHT_MEMO:+ $ZVM_REGION_HIGHLIGHT_MEMO}")
          zvm_sync_zle_highlight_region
          ;;
        $ZVM_MODE_VISUAL_BLOCK)
          # The part of each line in the block (zle draws no block: its
          # region is hidden then). Highlighting off: in zle's region
          # style.
          local -a reply; zvm_visual_block_region
          local -a block=("${reply[@]}")
          local -i i
          local REPLY=
          if $ZVM_VI_HIGHLIGHT_ENABLED; then
            zvm_highlight_style
          else
            REPLY=${${ZVM_VISUAL_BLOCK_ZLE_HIGHLIGHT[(r)region:*]}#region:}
            REPLY=${REPLY:-standout}
          fi
          for ((i=3; i<$#block; i+=2)); do
            zvm_visual_block_part ${block[1]} ${block[2]} ${block[i]} ${block[i+1]}
            (( reply[2] > reply[1] )) &&
              region+=("${reply[1]} ${reply[2]} $REPLY${ZVM_REGION_HIGHLIGHT_MEMO:+ $ZVM_REGION_HIGHLIGHT_MEMO}")
          done
          update=true
          ;;
      esac
      # Called from the zle-line-pre-redraw hook, the line is about
      # to be redrawn anyway, an extra redraw here would paint an
      # intermediate frame before the other pre-redraw hooks (e.g.
      # highlighting plugins) run, which makes the selection flicker.
      [[ $2 == noredraw ]] || redraw=true
      ;;
    custom)
      $ZVM_VI_HIGHLIGHT_ENABLED || return
      local bpos=$2 epos=$3
      local REPLY=
      zvm_highlight_style "$5" "$4" "$6"
      region=("${ZVM_REGION_HIGHLIGHT[@]}")
      region+=("$bpos $epos $REPLY${ZVM_REGION_HIGHLIGHT_MEMO:+ $ZVM_REGION_HIGHLIGHT_MEMO}")
      redraw=true
      ;;
    ranges)
      # zvm_highlight ranges <"start end"...>, in the highlight style
      $ZVM_VI_HIGHLIGHT_ENABLED || return
      local REPLY= range=
      zvm_highlight_style
      for range in "${@:2}"; do
        region+=("$range $REPLY${ZVM_REGION_HIGHLIGHT_MEMO:+ $ZVM_REGION_HIGHLIGHT_MEMO}")
      done
      redraw=true
      ;;
    clear)
      # No redraw from the zle-line-pre-redraw hook (see below)
      if [[ $2 != noredraw ]]; then
        zle redisplay
        redraw=true
      fi
      ;;
    redraw) redraw=true;;
  esac

  # Update region highlight
  if (( $#region > 0 )) || [[ "$opt" == 'clear' ]] || $update; then

    # Remove old region highlight
    local rawhighlight=()
    local h=
    if [[ -n $ZVM_REGION_HIGHLIGHT_MEMO ]]; then
      # Remove exactly our own (tagged) entries
      rawhighlight=("${(@)region_highlight:#*${ZVM_REGION_HIGHLIGHT_MEMO}}")
    else
      # Without memo support, match our entries by their range
      local -A ours=()
      for h in "${ZVM_REGION_HIGHLIGHT[@]}"; do
        ours[${${(s: :)h}[1,2]}]=1
      done
      for h in "${region_highlight[@]}"; do
        (( ${+ours[${${(s: :)h}[1,2]}]} )) || rawhighlight+=("$h")
      done
    fi

    # One entry a character: zsh (5.9 too), redrawing the whole line
    # (reset-prompt, as a mode change does), ends a bold character (a
    # syntax highlighter's) with sgr0 and doesn't send the background
    # again, so a selection over it lost its background after it; a new
    # entry starts it again. (Where a highlighter puts bold is unknown
    # here: it may highlight after us. Not for a long selection)
    local -a split=() f=()
    local r= rb= re=
    for r in "${region[@]}"; do
      f=(${=r})
      rb=${f[1]} re=${f[2]} r=${${r#* }#* }
      if (( re - rb > 1 && re - rb <= 512 )); then
        for ((; rb < re; rb++)); do
          split+=("$rb $(( rb + 1 )) $r")
        done
      else
        split+=("$rb $re $r")
      fi
    done
    region=("${split[@]}")

    # Assign new region highlight
    ZVM_REGION_HIGHLIGHT=("${region[@]}")
    region_highlight=("${rawhighlight[@]}" "${ZVM_REGION_HIGHLIGHT[@]}")

    # If zsh dropped our memo (e.g. an invalid extra style was given),
    # fall back to matching our entries by their range from now on
    if [[ -n $ZVM_REGION_HIGHLIGHT_MEMO ]] &&
      (( ${#ZVM_REGION_HIGHLIGHT[@]} > 0 )) &&
      [[ ${region_highlight[-1]} != *${ZVM_REGION_HIGHLIGHT_MEMO} ]]; then
      ZVM_REGION_HIGHLIGHT_MEMO=
    fi
  fi

  # Check if we need to refresh the region highlight
  if $redraw; then
    zle -R
  fi
}

# Enter the visual mode
function zvm_enter_visual_mode() {
  local mode=
  local last_mode=$ZVM_MODE
  local last_region=

  # Exit the visual mode
  case $last_mode in
    $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK)
      last_region=($MARK $CURSOR)
      zvm_exit_visual_mode
      ;;
  esac

  # (by the key typed last: in visual mode, after the key of the mode)
  local REPLY=$1
  [[ -n $REPLY ]] || zvm_current_keys
  case "${REPLY[-1]}" in
    v) mode=$ZVM_MODE_VISUAL;;
    V) mode=$ZVM_MODE_VISUAL_LINE;;
    $'\x16') mode=$ZVM_MODE_VISUAL_BLOCK;;
    *) mode=$last_mode;;
  esac

  # We should just exit the visual mode if current mode
  # is the same with last visual mode
  if [[ $last_mode == $mode ]]; then
    return
  fi

  zvm_select_vi_mode $mode

  # Recover the region when changing to another visual mode
  if [[ -n $last_region ]]; then
    MARK=$last_region[1]
    CURSOR=$last_region[2]
    zle redisplay
  fi
}

# Exit the visual mode
function zvm_exit_visual_mode() {
  case "$ZVM_MODE" in
    $ZVM_MODE_VISUAL) zle visual-mode;;
    $ZVM_MODE_VISUAL_LINE) zle visual-line-mode;;
    $ZVM_MODE_VISUAL_BLOCK) zle visual-mode;;
  esac
  zvm_highlight clear
  zvm_select_vi_mode $ZVM_MODE_NORMAL ${1:-true}
}

# The block of the visual block selection in reply: its left and right
# columns (the right one is -1 when the block goes to the end of every
# line, after $), then the start and the length of each of its lines
function zvm_visual_block_region() {
  local nl=$'\n' head=
  local -i mcol ccol mline cline pos last next eol=0
  zvm_visual_block_check_eol && eol=1
  head=${BUFFER:0:$MARK}; head=${head##*$nl}; mcol=$#head
  head=${BUFFER:0:$CURSOR}; head=${head##*$nl}; ccol=$#head
  mline=$(( MARK - mcol )) cline=$(( CURSOR - ccol ))
  reply=($(( mcol < ccol ? mcol : ccol )) $(( mcol < ccol ? ccol : mcol )))
  (( eol )) && reply[2]=-1
  pos=$(( mline < cline ? mline : cline ))
  last=$(( mline < cline ? cline : mline ))
  while true; do
    next=${BUFFER[(ib:pos+1:)$nl]}
    reply+=($pos $(( next - 1 - pos )))
    (( pos >= last || next > $#BUFFER )) && break
    pos=$next
  done
}

# The part of a line of the visual block in reply (its beginning and
# end): zvm_visual_block_part <left> <right> <line start> <line length>
function zvm_visual_block_part() {
  local -i left=$1 right=$2 start=$3 len=$4
  reply=($(( start + (left < len ? left : len) ))
    $(( start + (right < 0 || right >= len ? len : right + 1) )))
}

# After $, the block goes to the end of every line, while the cursor
# stays on the last character of its line, or moves up or down (to the
# end of the line it moves to, with "move", on every redraw). Vim puts
# the cursor past the end of the line, zle keeps it on the last
# character, so h from there goes one column less far.
function zvm_visual_block_check_eol() {
  $ZVM_VISUAL_BLOCK_EOL || return 1
  local nl=$'\n' head=${BUFFER:0:$CURSOR}
  local -i start=$(( CURSOR - ${#${head##*$nl}} ))
  local -i last=$(( ${BUFFER[(ib:CURSOR+1:)$nl]} - 2 ))
  (( last < start )) && last=$start
  (( CURSOR >= last )) && return 0
  case $LASTWIDGET in
    *up-line*|*down-line*|*-history|vi-goto-line|zvm_vi_goto_*_line|\
    zvm_vi_screen_line_*)
      [[ $1 == move ]] && CURSOR=$last
      return 0
      ;;
    vi-backward-char|backward-char) (( CURSOR++ ));;
  esac
  ZVM_VISUAL_BLOCK_EOL=false
  return 1
}

# $ (bound in visual mode): in visual block mode, the block goes to the
# end of every line then
function zvm_vi_end_of_line() {
  zle vi-end-of-line || return
  [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]] && zvm_visual_block_to_eol
  return 0
}

# The visual block goes to the end of every line ($, D and C), the
# cursor to the end of its line
function zvm_visual_block_to_eol() {
  local nl=$'\n'
  local -i last=$(( ${BUFFER[(ib:CURSOR+1:)$nl]} - 2 ))
  (( last > CURSOR )) && CURSOR=$last
  ZVM_VISUAL_BLOCK_EOL=true
}

# O in visual mode: in visual block mode, the cursor goes to the other
# corner of the block on its line, else (as o) to the other end
function zvm_visual_exchange_corners() {
  if [[ $ZVM_MODE != $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_exchange_point_and_mark
    return
  fi
  local nl=$'\n' head=
  local -i mcol ccol mline cline mlen clen
  head=${BUFFER:0:$MARK}; head=${head##*$nl}; mcol=$#head
  head=${BUFFER:0:$CURSOR}; head=${head##*$nl}; ccol=$#head
  mline=$(( MARK - mcol )) cline=$(( CURSOR - ccol ))
  mlen=$(( ${BUFFER[(ib:mline+1:)$nl]} - 1 - mline ))
  clen=$(( ${BUFFER[(ib:cline+1:)$nl]} - 1 - cline ))
  (( mcol >= clen )) && mcol=$(( clen ? clen - 1 : 0 ))
  (( ccol >= mlen )) && ccol=$(( mlen ? mlen - 1 : 0 ))
  CURSOR=$(( cline + mcol )) MARK=$(( mline + ccol ))
  ZVM_VISUAL_BLOCK_EOL=false
  zvm_highlight
}

# Yank or delete the visual block, its lines as a block for p and P to
# put; the cursor goes to its top left corner
#   zvm_visual_block_cut <yank or delete>
function zvm_visual_block_cut() {
  local -a reply; zvm_visual_block_region
  local -a block=("${reply[@]}") parts=()
  local -i left=block[1] right=block[2] i len
  for ((i=3; i<$#block; i+=2)); do
    zvm_visual_block_part $left $right ${block[i]} ${block[i+1]}
    parts+=("${BUFFER:${reply[1]}:$(( reply[2] - reply[1] ))}")
  done
  CUTBUFFER=${(pj:\n:)parts}
  len=${block[4]}
  if [[ $1 == delete ]]; then
    for ((i=$#block-1; i>=3; i-=2)); do
      zvm_visual_block_part $left $right ${block[i]} ${block[i+1]}
      BUFFER=${BUFFER:0:${reply[1]}}${BUFFER:${reply[2]}}
    done
    len=$(( len - ${#parts[1]} ))
  fi
  CURSOR=$(( block[3] + (left < len ? left : (len ? len - 1 : 0)) ))
  [[ $1 == delete ]] && ZVM_VISUAL_BLOCK_UNDO=($(( block[3] + left )) "$BUFFER")
  ZVM_VISUAL_BLOCK_CUTTING=true
  zvm_store_cut $1
  ZVM_VISUAL_BLOCK_CUTTING=false
  zvm_visual_block_keep_cut
}

# Remember the text just cut as a block (a register with it is put as
# a block), forgetting the ones no register has any more
function zvm_visual_block_keep_cut() {
  [[ -n $CUTBUFFER && $ZVM_REGISTER_USED != _ ]] || return 0
  local t=
  local -a keep=("$CUTBUFFER") texts=("${(@v)ZVM_REGISTERS}")
  for t in "${ZVM_VISUAL_BLOCK_CUTS[@]}"; do
    [[ $t != "$CUTBUFFER" ]] && (( ${texts[(Ie)$t]} )) && keep+=("$t")
  done
  ZVM_VISUAL_BLOCK_CUTS=("${keep[@]}")
}

# Whether the text (of a register) was cut as a block
function zvm_visual_block_text() {
  (( $#ZVM_VISUAL_BLOCK_CUTS && ${ZVM_VISUAL_BLOCK_CUTS[(Ie)$1]} ))
}

# Put a block (text cut in visual block mode): its lines on the lines
# from the cursor's down, at the column after the cursor (after) or of
# it (before), count times side by side, padding short lines with
# spaces and adding lines after the last one as needed
#   zvm_visual_block_put <after or before> <text> [<count>]
function zvm_visual_block_put() {
  local nl=$'\n' head=${BUFFER:0:$CURSOR} line= piece=
  local -a lines=("${(@ps:\n:)2}")
  local -i count=${3:-1} width=0 i j col pos top next len
  for ((i=1; i<=$#lines; i++)); do
    (( ${#lines[i]} > width )) && width=${#lines[i]}
  done
  col=${#${head##*$nl}}
  pos=$(( CURSOR - col )) top=$pos
  if [[ $1 == after && -n ${BUFFER:$CURSOR:1} &&
    ${BUFFER:$CURSOR:1} != $nl ]]; then
    (( col++ ))
  fi
  for ((i=1; i<=$#lines; i++)); do
    if (( pos > $#BUFFER )); then
      BUFFER+=$nl
      pos=$#BUFFER
    fi
    next=${BUFFER[(ib:pos+1:)$nl]}
    len=$(( next - 1 - pos ))
    line=${BUFFER:$pos:$len}
    (( len < col )) && line+=${(l:$(( col - len )):)}
    # (each copy as wide as the block, but the last one when nothing
    # comes after it)
    piece=
    for ((j=1; j<=count; j++)); do
      if (( j < count )) || [[ -n ${line:$col} ]]; then
        piece+=${(r:$width:)lines[i]}
      else
        piece+=${lines[i]}
      fi
    done
    line=${line:0:$col}$piece${line:$col}
    BUFFER=${BUFFER:0:$pos}$line${BUFFER:$(( pos + len ))}
    pos=$(( pos + $#line + 1 ))
  done
  CURSOR=$(( top + col ))
}

# Put over the visual block (p or P): the block is deleted, and the text
# put in its place, as a block (on each of its lines when it is one
# line of characters)
function zvm_visual_block_replace() {
  local text=$1 nl=$'\n'
  local -a reply; zvm_visual_block_region
  local -i top=${reply[3]} left=${reply[1]} n=$(( ($#reply - 2) / 2 ))
  if ! zvm_visual_block_text "$text"; then
    if [[ $text == *$nl ]]; then
      text=${text%$nl}
    elif [[ $text != *$nl* ]]; then
      local -a copies=()
      local -i i
      for ((i=0; i<n; i++)); do copies+=("$text"); done
      text=${(pj:\n:)copies}
    fi
  fi
  zvm_visual_block_cut delete
  CURSOR=$(( top + left ))
  zvm_visual_block_put before "$text"
  ZVM_VISUAL_BLOCK_UNDO=($(( top + left )) "$BUFFER")
}

# Change the text of the visual block: to upper case (upper), lower case
# (lower), the other case (toggle), or one character (r<character>)
function zvm_visual_block_change_text() {
  local -a reply; zvm_visual_block_region
  local -a block=("${reply[@]}")
  local -i left=block[1] right=block[2] i
  local part= REPLY=
  for ((i=$#block-1; i>=3; i-=2)); do
    zvm_visual_block_part $left $right ${block[i]} ${block[i+1]}
    part=${BUFFER:${reply[1]}:$(( reply[2] - reply[1] ))}
    if [[ $1 == r?* ]]; then
      part=${part//?/${1:1}}
    else
      zvm_change_case_text $1 "$part"
      part=$REPLY
    fi
    BUFFER=${BUFFER:0:${reply[1]}}$part${BUFFER:${reply[2]}}
  done
  ZVM_VISUAL_BLOCK_CURSOR=$(( block[3] + left ))
  ZVM_VISUAL_BLOCK_UNDO=($ZVM_VISUAL_BLOCK_CURSOR "$BUFFER")
}

# Insert (I), append (A) or change (c) on every line of the visual block:
# the text typed on its first line, then on the others too when insert
# mode ends (see zvm_visual_block_insert_finish)
#   zvm_visual_block_insert <I, A or c>
function zvm_visual_block_insert() {
  local kind=$1
  local -a reply; zvm_visual_block_region
  local -a block=("${reply[@]}") cols=()
  local -i left=block[1] right=block[2] top=block[3] len i col
  zvm_record_visual_change '' true
  # Where it goes on the other lines: at the left column of the lines
  # reaching it (I and c), after the right column, short lines padded
  # with spaces (A), or at the end of every line (A after $)
  for ((i=5; i<$#block; i+=2)); do
    case $kind in
      A) (( right < 0 )) && col=-2 || col=$(( right + 1 ));;
      *) (( block[i+1] >= left )) && col=$left || col=-1;;
    esac
    cols+=($col)
  done
  [[ $kind == c ]] && zvm_visual_block_cut delete
  zvm_exit_visual_mode false
  len=${block[4]} col=$left
  if [[ $kind == A ]]; then
    (( right < 0 )) && col=$len || col=$(( right + 1 ))
    if (( len < col )); then
      BUFFER=${BUFFER:0:$(( top + len ))}${(l:$(( col - len )):)}${BUFFER:$(( top + len ))}
    fi
  fi
  CURSOR=$(( top + col ))
  zvm_select_vi_mode $ZVM_MODE_INSERT
  # (the cursor goes to the top left corner after I and A)
  local target=-1
  [[ $kind == [IA] ]] && target=$(( top + left ))
  ZVM_VISUAL_BLOCK_INSERT=($kind $target "$RBUFFER" $cols)
  ZVM_VISUAL_BLOCK_UNDO=($(( top + left )) '')
}

# Insert mode ends after I, A or c in visual block mode: the text typed
# on the first line of the block goes on its other lines too, unless it
# went over lines, or the cursor left where it was typed
function zvm_visual_block_insert_finish() {
  (( $#ZVM_VISUAL_BLOCK_INSERT )) || return 1
  local -a ins=("${ZVM_VISUAL_BLOCK_INSERT[@]}")
  ZVM_VISUAL_BLOCK_INSERT=()
  local start=$ZVM_INSERT_START nl=$'\n'
  [[ $LBUFFER == "$start"* && $RBUFFER == "${ins[3]}" ]] || return 1
  local text=${LBUFFER:$#start}
  if [[ -z $text ]]; then
    [[ ${ins[1]} == I ]] && ZVM_VISUAL_BLOCK_UNDO=()
    return 1
  fi
  ZVM_VISUAL_BLOCK_CURSOR=${ins[2]}
  [[ $text != *$nl* && $RBUFFER == *$nl* ]] || return 0
  local first=${RBUFFER%%$nl*}
  local -a cols=("${(@)ins[4,-1]}") lines=("${(@ps:\n:)${RBUFFER#*$nl}}")
  local -i i col len
  for ((i=1; i<=$#cols && i<=$#lines; i++)); do
    col=${cols[i]}
    (( col == -1 )) && continue
    if (( col == -2 )); then
      lines[i]+=$text
      continue
    fi
    len=${#lines[i]}
    (( len < col )) && lines[i]+=${(l:$(( col - len )):)}
    lines[i]=${lines[i]:0:$col}$text${lines[i]:$col}
  done
  RBUFFER=$first$nl${(pj:\n:)lines}
}

# Enter the vi insert mode
function zvm_enter_insert_mode() {
  local keys=$1 REPLY=
  [[ -n $keys ]] || { zvm_current_keys; keys=$REPLY }
  ZVM_INSERT_COUNT=${NUMERIC:-1}

  if [[ $keys == 'i' ]]; then
    ZVM_INSERT_MODE='i'
  elif [[ $keys == 'a' ]]; then
    ZVM_INSERT_MODE='a'
    if ! zvm_is_empty_line; then
      CURSOR=$((CURSOR+1))
    fi
  fi

  zvm_record_change "${NUMERIC:-}" "$keys" true
  zvm_select_vi_mode $ZVM_MODE_INSERT
}

# Exit the vi insert mode
function zvm_exit_insert_mode() {
  # A count before the insert command repeats the insert (e.g. 3ia)
  local count=$ZVM_INSERT_COUNT
  ZVM_INSERT_COUNT=1
  # Type the copies with a widget of their own, then leave insert mode
  # with another, so that zle merges them into the undo entry of the
  # insert: one u undoes all of it. A caller that types keys again
  # itself after this (with zle -U, which would put them first) gets
  # these in its local zvm_insert_keys instead, to type them first.
  # The same for the insert on the other lines of a visual block.
  if (( count > 1 )) && $ZVM_CHANGE_INSERT &&
    [[ $ZVM_CHANGE_KEYS == ([aioAIO]|gI) ]] ||
    (( $#ZVM_VISUAL_BLOCK_INSERT )); then
    ZVM_INSERT_COPIES=$(( count - 1 ))
    local keys=${(g:ce:)ZVM_INSERT_COPIES_KEY}${(g:ce:)ZVM_REPLAY_EXIT_KEY}
    if (( ${+zvm_insert_keys} )); then
      zvm_insert_keys=$keys
    else
      zle -U -- "$keys"
    fi
    return 0
  fi
  ZVM_INSERT_MODE=
  zvm_insert_finish $count
  zvm_select_vi_mode $ZVM_MODE_NORMAL ${1:-true}
  # (after I or A in visual block mode, to the block's top left corner)
  if (( ZVM_VISUAL_BLOCK_CURSOR >= 0 )); then
    CURSOR=$ZVM_VISUAL_BLOCK_CURSOR ZVM_VISUAL_BLOCK_CURSOR=-1
  fi
  if (( $#ZVM_VISUAL_BLOCK_UNDO )) && [[ -z ${ZVM_VISUAL_BLOCK_UNDO[2]} ]]; then
    ZVM_VISUAL_BLOCK_UNDO[2]=$BUFFER
  fi
}

# Enter the vi operator pending mode
function zvm_enter_oppend_mode() {
  ZVM_OPPEND_MODE=true
  ${1:-true} && zvm_update_cursor
}

# Exit the vi operator pending mode
function zvm_exit_oppend_mode() {
  ZVM_OPPEND_MODE=false
  ${1:-true} && zvm_update_cursor
}

# Insert at the beginning of the line
function zvm_insert_bol() {
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_insert I
    return
  fi
  ZVM_INSERT_MODE='I'
  ZVM_INSERT_COUNT=${NUMERIC:-1}
  zle vi-first-non-blank
  zvm_exit_visual_mode false
  zvm_select_vi_mode $ZVM_MODE_INSERT
  zvm_record_change "${NUMERIC:-}" $ZVM_INSERT_MODE true
}

# Insert at the beginning of the line (gI)
function zvm_insert_bol_column0() {
  ZVM_INSERT_MODE='gI'
  ZVM_INSERT_COUNT=${NUMERIC:-1}
  zle beginning-of-line
  zvm_exit_visual_mode false
  zvm_select_vi_mode $ZVM_MODE_INSERT
  zvm_record_change "${NUMERIC:-}" $ZVM_INSERT_MODE true
}

# Append at the end of the line (a count repeats the insert, so it
# mustn't move the cursor down lines as vi-end-of-line takes it). zle's
# own vi-end-of-line: zsh-autosuggestions wraps vi-end-of-line to accept
# its suggestion, leaving the cursor before its last character, as in
# normal mode (#356). A appends to the line typed: the suggestion stays.
function zvm_append_eol() {
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_insert A
    return
  fi
  ZVM_INSERT_MODE='A'
  ZVM_INSERT_COUNT=${NUMERIC:-1}
  zle .vi-end-of-line -n 1
  zvm_exit_visual_mode false
  zvm_select_vi_mode $ZVM_MODE_INSERT
  zvm_record_change "${NUMERIC:-}" $ZVM_INSERT_MODE true
}

# Self insert content to cursor position
function zvm_self_insert() {
  local keys=${1:-$KEYS}

  # Update the autosuggestion
  if [[ ${POSTDISPLAY:0:$#keys} == $keys ]]; then
    POSTDISPLAY=${POSTDISPLAY:$#keys}
  else
    POSTDISPLAY=
  fi

  LBUFFER+=${keys}
}

# Select vi mode
function zvm_select_vi_mode() {
  local mode=$1
  local reset_prompt=${2:-true}

  # Check if current mode is the same with the new mode
  if [[ $mode == "$ZVM_MODE" ]]; then
    zvm_update_cursor
    return
  fi

  zvm_exec_commands 'before_select_vi_mode'

  # Some plugins would reset the prompt when we select the
  # keymap, so here we postpone executing reset-prompt.
  zvm_postpone_reset_prompt true

  # Exit operator pending mode
  if $ZVM_OPPEND_MODE; then
    zvm_exit_oppend_mode false
  fi

  # Leaving visual block mode: zle draws its region again
  if [[ $ZVM_MODE == $ZVM_MODE_VISUAL_BLOCK ]]; then
    typeset -ga zle_highlight
    zle_highlight=("${ZVM_VISUAL_BLOCK_ZLE_HIGHLIGHT[@]}")
    zvm_highlight clear noredraw
    ZVM_VISUAL_BLOCK_EOL=false
  fi

  # Leaving replace mode: back to the command keymap, inserting (before
  # vi-cmd-mode, which moves the cursor when it leaves an insert keymap)
  if [[ $ZVM_MODE == $ZVM_MODE_REPLACE ]]; then
    [[ $ZLE_STATE == *overwrite* ]] && zle overwrite-mode
    zle -K vicmd
  fi

  case $mode in
    $ZVM_MODE_NORMAL)
      ZVM_MODE=$ZVM_MODE_NORMAL
      zvm_update_cursor
      zle vi-cmd-mode
      ;;
    $ZVM_MODE_INSERT)
      ZVM_MODE=$ZVM_MODE_INSERT
      ZVM_INSERT_START=$LBUFFER
      zvm_update_cursor
      zle vi-insert
      ;;
    $ZVM_MODE_VISUAL)
      ZVM_MODE=$ZVM_MODE_VISUAL
      zvm_update_cursor
      zle visual-mode
      ;;
    $ZVM_MODE_VISUAL_LINE)
      ZVM_MODE=$ZVM_MODE_VISUAL_LINE
      zvm_update_cursor
      zle visual-line-mode
      ;;
    $ZVM_MODE_VISUAL_BLOCK)
      # zle's visual mode (for its visual keymap and motions), with its
      # region hidden: we draw the block
      ZVM_MODE=$ZVM_MODE_VISUAL_BLOCK
      typeset -ga zle_highlight
      ZVM_VISUAL_BLOCK_ZLE_HIGHLIGHT=("${zle_highlight[@]}")
      zle_highlight=("${(@)zle_highlight:#region:*}" region:none)
      zvm_update_cursor
      zle visual-mode
      ;;
    $ZVM_MODE_REPLACE)
      ZVM_MODE=$ZVM_MODE_REPLACE
      zvm_enter_oppend_mode
      # The keymap and state of zsh's own replace mode (an insert keymap,
      # overwriting), so that prompts drawn from $KEYMAP and $ZLE_STATE
      # (e.g. Powerlevel10k's) show it. The keys are still read by
      # zvm_vi_replace.
      zle -K viins
      [[ $ZLE_STATE == *insert* ]] && zle overwrite-mode
      ;;
  esac

  # This aspect provides you a moment to do something, such as
  # update the cursor, prompt and so on.
  zvm_exec_commands 'after_select_vi_mode'

  # The selection's highlight before the reset-prompt's redraw (of the
  # whole line), not after it by the redraw hook: drawn by zle's region
  # alone, a bold character in it (a syntax highlighter's) ends its
  # background there (see zvm_highlight), and the highlight set after
  # changes nothing zsh would draw again
  case $ZVM_MODE in
    $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK)
      zvm_highlight mode noredraw
      ;;
  esac

  # Stop postponing reset-prompt, and trigger it if asked. Always stop
  # it, otherwise every later reset-prompt in this line (e.g. from fzf
  # or completion widgets) would be swallowed, leaving a blank prompt.
  if $reset_prompt; then
    zvm_postpone_reset_prompt false true
  else
    ZVM_POSTPONE_RESET_PROMPT=-1
  fi

  # Start the lazy keybindings when the first time entering the
  # normal mode, when the mode is the same as last mode, we get
  # empty value for $mode.
  if [[ $mode == $ZVM_MODE_NORMAL ]] &&
    (( $#ZVM_LAZY_KEYBINDINGS_LIST > 0 )); then

    zvm_exec_commands 'before_lazy_keybindings'

    # Here we should unset the list for normal keybindings
    local list=("${ZVM_LAZY_KEYBINDINGS_LIST[@]}")
    unset ZVM_LAZY_KEYBINDINGS_LIST

    # Bindings made in vicmd since zvm started (e.g. by a plugin loaded
    # after it) are kept over zvm's own, bound again after them
    local -a reply
    zvm_save_user_bindings vicmd

    # A batch of bindings with nothing else binding keys in between, so
    # zvm_bindkey can trust what it binds (see there)
    local r
    local -A ZVM_OWN_HANDLER_KEYS
    # (zvm's replay, even when run from a hook: recorded already)
    local _zvm_hook; unset _zvm_hook
    for r in "${list[@]}"; do
      eval "zvm_bindkey ${r}"
    done
    unset ZVM_OWN_HANDLER_KEYS
    zvm_restore_user_bindings

    zvm_exec_commands 'after_lazy_keybindings'
  fi
}

# Postpone reset prompt
function zvm_postpone_reset_prompt() {
  local toggle=$1
  local force=${2:-false}

  if $force; then
    ZVM_POSTPONE_RESET_PROMPT=1
  fi

  if $toggle; then
    ZVM_POSTPONE_RESET_PROMPT=0
  else
    if (($ZVM_POSTPONE_RESET_PROMPT > 0)); then
      ZVM_POSTPONE_RESET_PROMPT=-1
      # A zle-keymap-select hook run by the mode switch may have shown
      # a message (zle -M). Resetting the prompt in the same widget
      # right after that makes zsh redraw one line too high, eating
      # the line above the prompt, unless the display is flushed first.
      (( ${+widgets[zle-keymap-select]} )) && zle -R
      zle reset-prompt
    else
      ZVM_POSTPONE_RESET_PROMPT=-1
    fi
  fi
}

# Reset prompt
function zvm_reset_prompt() {
  if (($ZVM_POSTPONE_RESET_PROMPT >= 0)); then
    ZVM_POSTPONE_RESET_PROMPT=$(($ZVM_POSTPONE_RESET_PROMPT + 1))
    return
  fi
  if [[ $ZVM_RESET_PROMPT_DISABLED == true ]]; then
    ZVM_RESET_PROMPT_SKIPPED=true
    return
  fi
  local -i retval=0
  # The reset-prompt zvm wrapped, from its wrapper (zvm_widget_wrapper).
  # Not wrapped, a rawfunc seen here is that of another wrapper running
  # (e.g. zle-line-init's, while it selects the mode).
  local raw=$rawfunc
  [[ ${widgets[reset-prompt]} == user:zvm_reset-prompt-wrapper ]] || raw=
  if [[ -z "$raw" ]]; then
    zle .reset-prompt -- "$@"
    retval=$?
  else
    $raw -- "$@"
    retval=$?
  fi
  return $retval
}

# Undo action in vi insert mode
#
# CTRL-U  Remove all characters between the cursor position and
#         the beginning of the line.  Previous versions of vim
#         deleted all characters on the line.
function zvm_viins_undo() {
  if $ZVM_VI_INSERT_MODE_LEGACY_UNDO; then
    zvm_kill_line
  else
    zvm_backward_kill_line
  fi
}

# Undo (u) and redo (Ctrl-R) in normal mode: zle puts the cursor back
# where it was before the change; Vim puts it at the start of the text
# that changed, when the change was within one line
#   zvm_vi_undo_redo <undo or redo>
function zvm_vi_undo_redo() {
  local old=$BUFFER
  local -i cursor=$CURSOR
  zle $1 || return
  [[ $BUFFER == $old ]] && return
  # Undoing a change of a visual block: to its top left corner, as Vim
  if [[ $1 == undo && -n ${ZVM_VISUAL_BLOCK_UNDO[2]} &&
    $old == "${ZVM_VISUAL_BLOCK_UNDO[2]}" ]]; then
    CURSOR=${ZVM_VISUAL_BLOCK_UNDO[1]}
    ZVM_VISUAL_BLOCK_UNDO=()
    return 0
  fi
  # Where the text first differs
  local -i i=0 n=$(( $#old < $#BUFFER ? $#old : $#BUFFER ))
  while (( i < n )) && [[ ${old[i+1]} == ${BUFFER[i+1]} ]]; do
    (( i++ ))
  done
  # (changes of whole lines keep zle's cursor)
  local nl=$'\n'
  local a=${old:$i} b=${BUFFER:$i}
  while [[ -n $a && -n $b && ${a[-1]} == ${b[-1]} ]]; do
    a=${a[1,-2]} b=${b[1,-2]}
  done
  [[ $a == *$nl* || $b == *$nl* ]] && return
  CURSOR=$i
  # (not past the end of the line, in normal mode)
  [[ ${BUFFER:$CURSOR:1} == ($nl|) ]] && (( CURSOR > 0 )) &&
    [[ ${BUFFER:$((CURSOR-1)):1} != $nl ]] && (( CURSOR-- ))
  return 0
}
function zvm_vi_undo() { zvm_vi_undo_redo undo }
function zvm_vi_redo() { zvm_vi_undo_redo redo }

function zvm_set_cursor() {
  # Vim's :terminal before 9.0 may show the sequence as text ("6 q",
  # #41); it exports its version as VIM_TERMINAL (901 for 9.1)
  if [[ $VIM_TERMINAL == <-> ]] && (( VIM_TERMINAL < 900 )); then
    return
  fi

  # (zsh's own print, which interprets the escapes as echo -e: an echo
  # function or alias of the user's or another plugin's, or the echo
  # command, would write "-ne" and the escapes as text)
  builtin print -n -- "$1"
}

# Get the escape sequence of cursor style
function zvm_cursor_style() {
  local REPLY=
  zvm_cursor_sequence "$@"
  echo $REPLY
}

# The same as zvm_cursor_style, in REPLY (no subshell to read it from: a
# fork on each mode change and each line accepted), with its escapes
# (\e...) as they are, for zvm_set_cursor to interpret
function zvm_cursor_sequence() {
  local MATCH MBEGIN MEND match mbegin mend
  local style=${(L)1}
  local term=${2:-$ZVM_TERM}

  case $term in
    # For xterm and rxvt and their derivatives use the same escape
    # sequences as the VT520 terminal. And screen, konsole, alacritty,
    # st and foot implement a superset of VT100 and VT100, they support
    # 256 colors the same way xterm does.
    xterm*|rxvt*|screen*|tmux*|konsole*|alacritty*|st*|foot*|wezterm)
      case $style in
        $ZVM_CURSOR_BLOCK) style='\e[2 q';;
        $ZVM_CURSOR_UNDERLINE) style='\e[4 q';;
        $ZVM_CURSOR_BEAM) style='\e[6 q';;
        $ZVM_CURSOR_BLINKING_BLOCK) style='\e[1 q';;
        $ZVM_CURSOR_BLINKING_UNDERLINE) style='\e[3 q';;
        $ZVM_CURSOR_BLINKING_BEAM) style='\e[5 q';;
        $ZVM_CURSOR_USER_DEFAULT) style='\e[0 q';;
      esac
      ;;
    *) style='\e[0 q';;
  esac

  # Restore default cursor color
  if [[ $style == '\e[0 q' ]]; then
    local old_style=

    case $ZVM_MODE in
      $ZVM_MODE_INSERT) old_style=$ZVM_INSERT_MODE_CURSOR;;
      $ZVM_MODE_NORMAL) old_style=$ZVM_NORMAL_MODE_CURSOR;;
      $ZVM_MODE_VISUAL) old_style=$ZVM_VISUAL_MODE_CURSOR;;
      $ZVM_MODE_VISUAL_LINE) old_style=$ZVM_VISUAL_LINE_MODE_CURSOR;;
      $ZVM_MODE_VISUAL_BLOCK) old_style=$ZVM_VISUAL_BLOCK_MODE_CURSOR;;
    esac

    # Match the literal `\e]<n>;...\a` (OSC) text of a cursor color.
    # `\e` and `\a` are not valid in a POSIX regex, and some regex
    # libraries (e.g. FreeBSD, Cygwin) refuse to compile them.
    if [[ $old_style =~ '\\e\][0-9]+;.+\\a' ]]; then
      style=$style'\e]112\a'
    fi
  fi

  # An OSC after a doubled ESC, as the README's cursor colour recipe had
  # it (`\e\e]12;red\a`): xterm and VTE start the sequence again at the
  # second ESC, but kitty drops it as an unknown escape and the colour
  # never shows (#248). Send one ESC.
  style=${style//'\e\e]'/'\e]'}
  style=${style//$'\e\e]'/$'\e]'}

  # GNU screen doesn't forward cursor style sequences to the outer
  # terminal, so pass them through in a DCS. Only do it in a real GNU
  # screen (which sets STY), as tmux may also report TERM=screen*.
  if [[ -n $style && $term == screen* && -n $STY ]]; then
    style='\eP'"$style"'\e\\'
  fi

  REPLY=$style
}

# Update the cursor according current vi mode
function zvm_update_cursor() {

  # Check if we need to update the cursor style
  $ZVM_CURSOR_STYLE_ENABLED || return

  local mode=$1
  local REPLY=

  # Check if it is operator pending mode
  if $ZVM_OPPEND_MODE; then
    mode=opp
    zvm_cursor_sequence $ZVM_OPPEND_MODE_CURSOR
  fi

  # Get cursor shape by the mode
  case "${mode:-$ZVM_MODE}" in
    $ZVM_MODE_NORMAL)
      zvm_cursor_sequence $ZVM_NORMAL_MODE_CURSOR
      ;;
    $ZVM_MODE_INSERT)
      zvm_cursor_sequence $ZVM_INSERT_MODE_CURSOR
      ;;
    $ZVM_MODE_VISUAL)
      zvm_cursor_sequence $ZVM_VISUAL_MODE_CURSOR
      ;;
    $ZVM_MODE_VISUAL_LINE)
      zvm_cursor_sequence $ZVM_VISUAL_LINE_MODE_CURSOR
      ;;
    $ZVM_MODE_VISUAL_BLOCK)
      zvm_cursor_sequence $ZVM_VISUAL_BLOCK_MODE_CURSOR
      ;;
  esac

  if [[ $REPLY ]]; then
    zvm_set_cursor $REPLY
  fi
}

# Updates highlight region
function zvm_update_highlight() {
  zvm_clear_put_highlight
  case "$ZVM_MODE" in
    $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE)
      zvm_highlight mode noredraw
      ;;
    $ZVM_MODE_VISUAL_BLOCK)
      zvm_visual_block_check_eol move
      zvm_highlight mode noredraw
      ;;
  esac
}

# Clipboard support
function zvm_clipboard_detect() {
  if [[ -n $ZVM_CLIPBOARD_COPY_CMD && -n $ZVM_CLIPBOARD_PASTE_CMD ]]; then
    return
  fi

  # Follow the detection order of Neovim's clipboard provider. The copy
  # command runs synchronously, so tools that would stay in the
  # foreground to serve the selection are left to fork (e.g. no
  # `xsel --nodetach` or `xclip -quiet`).
  local copy= paste=
  if zvm_exist_program pbcopy && zvm_exist_program pbpaste; then
    copy='env -u LC_ALL LC_CTYPE=UTF-8 pbcopy'
    paste='env -u LC_ALL LC_CTYPE=UTF-8 pbpaste'
  elif [[ -n $WAYLAND_DISPLAY ]] &&
    zvm_exist_program wl-copy && zvm_exist_program wl-paste; then
    copy='wl-copy --type text/plain'
    paste='wl-paste --no-newline'
  elif [[ -n $WAYLAND_DISPLAY ]] &&
    zvm_exist_program waycopy && zvm_exist_program waypaste; then
    copy='waycopy'
    paste='waypaste'
  elif [[ -n $DISPLAY ]] && zvm_exist_program xsel &&
    xsel -o -b >/dev/null 2>&1; then
    copy='xsel --clipboard -i'
    paste='xsel --clipboard -o'
  elif [[ -n $DISPLAY ]] && zvm_exist_program xclip; then
    copy='xclip -selection clipboard'
    paste='xclip -selection clipboard -o'
  elif zvm_exist_program lemonade; then
    copy='lemonade copy'
    paste='lemonade paste'
  elif zvm_exist_program doitclient; then
    copy='doitclient wclip'
    paste='doitclient wclip -r'
  elif zvm_exist_program win32yank.exe; then
    copy='win32yank.exe -i --crlf'
    paste='win32yank.exe -o --lf'
  elif zvm_exist_program putclip && zvm_exist_program getclip; then
    copy='putclip'
    paste='getclip'
  elif zvm_exist_program clip.exe && zvm_exist_program powershell.exe; then
    # WSL
    copy='clip.exe'
    paste="powershell.exe -NoProfile -NoLogo -Command Get-Clipboard | tr -d '\\r'"
  elif zvm_exist_program clip && zvm_exist_program powershell; then
    # Cygwin, MSYS2
    copy='clip'
    paste="powershell -NoProfile -NoLogo -Command Get-Clipboard | tr -d '\\r'"
  elif zvm_exist_program termux-clipboard-set &&
    zvm_exist_program termux-clipboard-get; then
    copy='termux-clipboard-set'
    paste='termux-clipboard-get'
  elif [[ -n $TMUX ]] && zvm_exist_program tmate &&
    { [[ ${TMUX%%,*} == */tmate-* ]] || ! zvm_exist_program tmux }; then
    # tmate (a fork of tmux, with a socket of its own): its buffer
    copy='tmate load-buffer -'
    paste='tmate save-buffer -'
  elif [[ -n $TMUX ]] && zvm_exist_program tmux; then
    # tmux >= 3.2 can also forward the buffer to the system clipboard,
    # and fetch the system clipboard into it before pasting; older ones
    # use the buffer alone (they have no load-buffer -w nor
    # refresh-client -l)
    local version=${${(s: :)$(tmux -V 2>/dev/null)}[2]}
    if autoload -Uz is-at-least &&
      is-at-least 3.2 ${version//[^0-9.]/}; then
      copy='tmux load-buffer -w -'
      # (the buffer as it is when the clipboard can't be fetched, e.g. no
      # client attached)
      paste='tmux refresh-client -l && sleep 0.05; tmux save-buffer -'
    else
      copy='tmux load-buffer -'
      paste='tmux save-buffer -'
    fi
  fi

  # A command the user set alone is kept (#349)
  : ${ZVM_CLIPBOARD_COPY_CMD:=$copy}
  : ${ZVM_CLIPBOARD_PASTE_CMD:=$paste}
}

# Check if clipboard is available: for copying (copy), pasting (paste)
# or both (no argument)
function zvm_clipboard_available() {
  zvm_clipboard_detect
  case $1 in
    copy) [[ -n $ZVM_CLIPBOARD_COPY_CMD ]];;
    paste) [[ -n $ZVM_CLIPBOARD_PASTE_CMD ]];;
    *) [[ -n $ZVM_CLIPBOARD_COPY_CMD && -n $ZVM_CLIPBOARD_PASTE_CMD ]];;
  esac
}

# Copy text using OSC 52 escape sequence
function zvm_clipboard_copy_osc52() {
  local text="$1"
  local encoded=$(printf %s "$text" | base64)
  # (GNU base64 breaks its output into lines, which mustn't be in the
  # sequence: some terminals then drop the copy)
  encoded=${encoded//[$'\n\r']/}
  local osc52="\033]52;c;${encoded}\a"

  # Check if we should wrap for tmux
  # true: always wrap, false: never wrap, unset: wrap inside tmux
  if [[ $ZVM_CLIPBOARD_OSC52_TMUX == true ]] ||
    [[ -n $TMUX && $ZVM_CLIPBOARD_OSC52_TMUX != false ]]; then
    osc52="\033Ptmux;\033${osc52}\033\\"
  fi

  printf "$osc52"
}

# Copy CUTBUFFER to system clipboard
# (also when the system clipboard is off, given "force": for "+ and "*)
function zvm_clipboard_copy_buffer() {
  [[ $1 == force ]] || $ZVM_SYSTEM_CLIPBOARD_ENABLED || return

  # Use OSC 52 escape sequence if enabled
  if $ZVM_CLIPBOARD_USE_OSC52; then
    zvm_clipboard_copy_osc52 "$CUTBUFFER"
    return
  fi

  zvm_clipboard_available copy || return
  print -rn -- "$CUTBUFFER" | eval "$ZVM_CLIPBOARD_COPY_CMD" >/dev/null 2>&1
}

# Get content from system clipboard
function zvm_clipboard_get() {
  zvm_clipboard_available paste || return
  eval "$ZVM_CLIPBOARD_PASTE_CMD" 2>/dev/null
}

# Paste content from system clipboard after cursor
function zvm_paste_clipboard_after() {
  local content=$(zvm_clipboard_get)
  [[ -z $content ]] && return
  local saved=$CUTBUFFER
  CUTBUFFER=$content
  zvm_vi_put_after
  CUTBUFFER=$saved
  zvm_record_widget_repeat zvm_paste_clipboard_after
}

# Paste content from system clipboard before cursor
function zvm_paste_clipboard_before() {
  local content=$(zvm_clipboard_get)
  [[ -z $content ]] && return
  local saved=$CUTBUFFER
  CUTBUFFER=$content
  zvm_vi_put_before
  CUTBUFFER=$saved
  zvm_record_widget_repeat zvm_paste_clipboard_before
}

# Paste content from system clipboard in visual mode
function zvm_visual_paste_clipboard() {
  local content=$(zvm_clipboard_get)
  if [[ -z $content ]]; then
    zvm_exit_visual_mode
    return
  fi
  local -a reply; zvm_selection_region
  local ret=("${reply[@]}")
  local bpos=$ret[1] epos=$ret[2]
  local cpos=$((bpos + $#content - 1))
  CUTBUFFER=${BUFFER:$bpos:$((epos-bpos))}
  BUFFER="${BUFFER:0:$bpos}${content}${BUFFER:$epos}"
  CURSOR=$cpos
  zvm_exit_visual_mode
}

# Updates editor information when line pre redraw
function zvm_zle-line-pre-redraw() {
  # Fix cursor style is not updated in tmux environment, when
  # there are one more panel in the same window, the program
  # in other panel could change the cursor shape, we need to
  # update cursor style when line is redrawing.
  if [[ -n $TMUX ]]; then
    zvm_update_cursor
    # Fix display is not updated in the terminal of IntelliJ IDE.
    [[ "$TERMINAL_EMULATOR" == "JetBrains-JediTerm" ]] && zle redisplay
  fi

  # The text of the line changed: the line_change hooks (only then, and
  # not again for what they change themselves)
  if [[ $BUFFER != "$ZVM_LINE_LAST" ]]; then
    if (( ${+functions[zvm_line_change]} || ${+zvm_line_change_commands} )); then
      zvm_exec_commands 'line_change'
    fi
    ZVM_LINE_LAST=$BUFFER
  fi
  zvm_update_highlight

  # The keys typed and the widget they ran (the readkey handler logs
  # the keys it reads itself, with their time)
  [[ $ZVM_DEBUG == true && $LASTWIDGET != zvm_readkeys_handler ]] &&
    zvm_debug_key ${KEYMAP:-main} "$KEYS" "$LASTWIDGET"

  # A register is for the next command only (a count may come between)
  ZVM_REGISTER_USED=
  if [[ -n $ZVM_REGISTER && $KEYS != [0-9] ]] &&
    (( ++ZVM_REGISTER_AGE > 1 )); then
    ZVM_REGISTER=
  fi
  (( ++ZVM_SCREEN_AGE ))

  # Always succeed: add-zle-hook-widget's dispatcher stops running
  # the remaining hooks as soon as one of them returns non-zero.
  return 0
}

# Keep our zle-line-pre-redraw hook the last one run by the
# add-zle-hook-widget dispatcher, so that our visual selection
# highlight is applied on top of the highlights of other plugins
# (e.g. zsh-syntax-highlighting) that are hooked after us.
function zvm_keep_pre_redraw_hook_last() {
  local hook=zle-line-pre-redraw
  local -a hooks
  zstyle -a $hook widgets hooks || return 0

  # Hook entries are "index:widget", run in numeric index order
  local mine=${(M)hooks[@]:#<->:(user:|)zvm_zle-line-pre-redraw}
  [[ -z $mine ]] && return 0
  [[ ${${(@On)hooks[@]}[1]} == $mine ]] && return 0

  add-zle-hook-widget -d $hook ${mine#<->:}
  add-zle-hook-widget $hook ${mine#<->:}
}

# Start every prompt in the correct vi mode
function zvm_zle-line-init() {
  # A background job of the line before (Ctrl-C doesn't run
  # zle-line-finish) is of no use any more
  (( $#ZVM_ASYNC_FDS )) && zvm_async_cancel_all
  zvm_keep_pre_redraw_hook_last
  ZVM_CHANGE_INSERT=false
  ZVM_VISUAL_BLOCK_INSERT=() ZVM_VISUAL_BLOCK_CURSOR=-1

  # Save last mode
  local mode=${ZVM_MODE:-$ZVM_MODE_INSERT}

  # zvm_init set the first mode without running the mode hooks. Forget
  # it, so selecting it below runs them (e.g. to set a vi mode
  # indicator) and redraws the prompt.
  if $ZVM_MODE_HOOKS_PENDING; then
    ZVM_MODE_HOOKS_PENDING=false
    ZVM_MODE=
  fi

  # Select line init mode. The prompt was drawn with the last line's
  # mode, so reset it when the mode changes (the mode hooks run then).
  case ${ZVM_LINE_INIT_MODE:-$mode} in
    $ZVM_MODE_INSERT) zvm_select_vi_mode $ZVM_MODE_INSERT;;
    *)
      # A line starts in insert mode (keymap main), so go through it
      # to really enter normal mode, without resetting the prompt twice
      zvm_select_vi_mode $ZVM_MODE_INSERT false
      zvm_select_vi_mode $ZVM_MODE_NORMAL
      ;;
  esac

  # A new line, as it starts (e.g. with text of print -z)
  ZVM_LINE_LAST=$BUFFER
  zvm_exec_commands 'line_init'

  # Don't stop other zle-line-init hooks (see zvm_zle-line-pre-redraw)
  return 0
}

# Restore the user default cursor style after prompt finish
function zvm_zle-line-finish() {
  # A background job for this line is of no use any more (see
  # zvm_zle-line-init too)
  (( $#ZVM_ASYNC_FDS )) && zvm_async_cancel_all

  # When we start a program (e.g. vim, bash, etc.) from the
  # command line, the cursor style is inherited by other
  # programs, so that we need to reset the cursor style to
  # default before executing a command and set the custom
  # style again when the command exits. This way makes any
  # other interactive CLI application would not be affected
  # by it.
  local REPLY=
  zvm_cursor_sequence $ZVM_CURSOR_USER_DEFAULT
  zvm_set_cursor $REPLY
  zvm_switch_keyword_history=()

  # Don't leave the put highlight on the accepted line
  zvm_clear_put_highlight force

  zvm_exec_commands 'line_finish'

  # Don't stop other zle-line-finish hooks (see zvm_zle-line-pre-redraw)
  return 0
}

# Take back the vi keymap and our zle hooks after the plugin was sourced
# again (once, at the next prompt): see the check at the top of this file
function zvm_reapply() {
  precmd_functions=(${precmd_functions:#zvm_reapply})
  $ZVM_INIT_DONE || return 0
  local widget func
  for widget func in \
    zle-line-pre-redraw zvm_zle-line-pre-redraw \
    zle-line-init zvm_zle-line-init \
    zle-line-finish zvm_zle-line-finish \
    reset-prompt zvm_reset_prompt; do
    case ${widgets[$widget]} in
      user:$func|user:zvm_${widget}-wrapper|user:azhw:$widget) ;;
      *) zvm_define_widget $widget $func;;
    esac
  done
  [[ $(bindkey -lL main) == *' emacs main' ]] && bindkey -v
  return 0
}

# Set up the extensions added to ZVM_EXTENSIONS since the last time (at
# init, then at each prompt for those added later). Each entry is
#   "name version setup-function [min-version]"
# and its setup function defines its widgets, keys, commands and hooks.
# A setup failing (an error, or a non-zero status) is reported and the
# others still load; ZVM_DISABLED_EXTENSIONS skips some, or (all).
function zvm_load_extensions() {
  # (locals here are seen by the setup functions: unusual names)
  local _zvm_entry _zvm_name _zvm_setup _zvm_min
  local -a _zvm_w
  local -i _zvm_ret
  while (( ZVM_EXTENSIONS_DONE < $#ZVM_EXTENSIONS )); do
    _zvm_entry=${ZVM_EXTENSIONS[++ZVM_EXTENSIONS_DONE]}
    _zvm_w=(${=_zvm_entry})
    _zvm_name=${_zvm_w[1]} _zvm_setup=${_zvm_w[3]} _zvm_min=${_zvm_w[4]}
    # (a second entry for one loaded already: e.g. sourced again)
    [[ -n $_zvm_name && -z ${ZVM_EXTENSION_STATUS[$_zvm_name]} ]] || continue

    if (( ${ZVM_DISABLED_EXTENSIONS[(Ie)$_zvm_name]} ||
      ${ZVM_DISABLED_EXTENSIONS[(Ie)all]} )); then
      ZVM_EXTENSION_STATUS[$_zvm_name]=disabled
      continue
    fi
    if [[ -n $_zvm_min ]] && ! is-at-least $_zvm_min $ZVM_VERSION; then
      ZVM_EXTENSION_STATUS[$_zvm_name]="needs zsh-vi-mode >= $_zvm_min"
      print -u2 -r -- "zsh-vi-mode: extension '$_zvm_name' needs zsh-vi-mode" \
        ">= $_zvm_min (this is $ZVM_VERSION), not loaded"
      continue
    fi
    if [[ -z $_zvm_setup ]] || (( ! ${+functions[$_zvm_setup]} )); then
      ZVM_EXTENSION_STATUS[$_zvm_name]="failed (no function ${_zvm_setup:-given})"
      print -u2 -r -- "zsh-vi-mode: extension '$_zvm_name': no setup function" \
        "${_zvm_setup:+'$_zvm_setup'}, not loaded"
      continue
    fi

    # Where it comes from (zsh >= 5.4 knows), for attribution
    if (( ${+functions_source} )) && [[ -n ${functions_source[$_zvm_setup]} ]]; then
      ZVM_EXTENSION_SOURCES[$_zvm_name]=${functions_source[$_zvm_setup]:A}
    fi

    ZVM_EXTENSION_CURRENT=$_zvm_name
    local -F _zvm_start=${EPOCHREALTIME:-0}
    {
      $_zvm_setup
      _zvm_ret=$?
    } always {
      # An error (e.g. a bad substitution) ends the setup, not zvm_init
      if (( TRY_BLOCK_ERROR )); then
        _zvm_ret=1
        TRY_BLOCK_ERROR=0
      fi
      ZVM_EXTENSION_CURRENT=
    }
    if (( _zvm_ret )); then
      ZVM_EXTENSION_STATUS[$_zvm_name]="failed (status $_zvm_ret)"
      print -u2 -r -- "zsh-vi-mode: extension '$_zvm_name' failed to set up" \
        "(status $_zvm_ret)"
    else
      ZVM_EXTENSION_STATUS[$_zvm_name]=ok
    fi
    zvm_extension_time $_zvm_name $_zvm_start
    [[ $ZVM_DEBUG == true ]] &&
      zvm_debug_log "extension $_zvm_name: ${ZVM_EXTENSION_STATUS[$_zvm_name]}," \
        "set up in ${ZVM_EXTENSION_TIMES[$_zvm_name]}ms"
  done
  return 0
}

# Source the extensions in ZVM_EXTENSIONS_DIR, in name order: a local one
# as a file (<dir>/name.zsh), a cloned one as a directory
# (<dir>/name/*.plugin.zsh). A name starting with _ or . is skipped (to
# park one). See zvm_source_extension.
function zvm_source_extensions_dir() {
  [[ -n $ZVM_EXTENSIONS_DIR && -d $ZVM_EXTENSIONS_DIR ]] || return 0
  # (locals here are seen by the files sourced: unusual names)
  local _zvm_dir_file
  for _zvm_dir_file in $ZVM_EXTENSIONS_DIR/[^_.]*.zsh(N-.) \
    $ZVM_EXTENSIONS_DIR/[^_.]*/*.plugin.zsh(N-.); do
    zvm_source_extension \
      ${${_zvm_dir_file#$ZVM_EXTENSIONS_DIR/}%%(/*|.zsh)} $_zvm_dir_file local
  done
  return 0
}

# Source the packs named in ZVM_PACKS (see there) not sourced yet: the
# extensions that come with zsh-vi-mode, in ZVM_PACKS_DIR. A name that
# isn't one is reported once.
function zvm_source_packs() {
  # (locals here are seen by the files sourced: unusual names)
  local _zvm_pack _zvm_pack_file
  local -a _zvm_packs
  for _zvm_pack in $ZVM_PACKS; do
    [[ -z ${ZVM_EXTENSION_STATUS[$_zvm_pack]} ]] || continue
    _zvm_pack_file=$ZVM_PACKS_DIR/$_zvm_pack/$_zvm_pack.plugin.zsh
    if [[ -n $_zvm_pack && $_zvm_pack != *[^[:alnum:]_-]* &&
      -f $_zvm_pack_file ]]; then
      zvm_source_extension $_zvm_pack $_zvm_pack_file pack
      continue
    fi
    ZVM_EXTENSION_STATUS[$_zvm_pack]='failed (no such pack)'
    ZVM_EXTENSIONS+=("$_zvm_pack pack")
    _zvm_packs=($ZVM_PACKS_DIR/*/*.plugin.zsh(N:h:t))
    if (( $#_zvm_packs )); then
      print -u2 -r -- "zsh-vi-mode: no pack '$_zvm_pack' (the packs are" \
        "${(j:, :)_zvm_packs})"
    else
      print -u2 -r -- "zsh-vi-mode: no pack '$_zvm_pack': this zsh-vi-mode" \
        "was installed without its packs ($ZVM_PACKS_DIR)"
    fi
  done
  return 0
}

# Source an extension's file as <name> (with <version> when it doesn't
# add itself to ZVM_EXTENSIONS): one of the extensions directory, or a
# pack. Not when one of that name is there already, nor when it is in
# ZVM_DISABLED_EXTENSIONS. A file not adding itself to ZVM_EXTENSIONS is
# registered under its name: what it defines is set up as it is sourced,
# as that name. A file failing (an error, or its last command failing)
# is reported.
#   zvm_source_extension <name> <file> <version>
function zvm_source_extension() {
  # (locals here are seen by the file sourced: unusual names)
  local _zvm_name=$1 _zvm_file=$2 _zvm_version=$3
  local -i _zvm_count _zvm_error
  [[ -z ${ZVM_EXTENSION_STATUS[$_zvm_name]} ]] || return 0
  # (an entry of that name: (I) gives its index, 0 for none)
  (( ${ZVM_EXTENSIONS[(I)$_zvm_name *]} )) && return 0
  if (( ${ZVM_DISABLED_EXTENSIONS[(Ie)$_zvm_name]} ||
    ${ZVM_DISABLED_EXTENSIONS[(Ie)all]} )); then
    ZVM_EXTENSION_STATUS[$_zvm_name]=disabled
    ZVM_EXTENSIONS+=("$_zvm_name $_zvm_version")
    return 0
  fi

  _zvm_count=$#ZVM_EXTENSIONS
  ZVM_EXTENSION_CURRENT=$_zvm_name
  [[ $ZVM_DEBUG == true ]] && zvm_debug_log "sourcing $_zvm_file"
  local -F _zvm_start=${EPOCHREALTIME:-0}
  {
    # An error in the file ends it and the rest of this block (without
    # setting TRY_BLOCK_ERROR), not zvm_init: then the status isn't
    # stored. A file whose last command fails fails too.
    _zvm_error=1
    source $_zvm_file
    _zvm_error=$?
  } always {
    (( TRY_BLOCK_ERROR )) && _zvm_error=1
    TRY_BLOCK_ERROR=0
    ZVM_EXTENSION_CURRENT=
  }

  if (( _zvm_error )); then
    ZVM_EXTENSION_STATUS[$_zvm_name]="failed (status $_zvm_error)"
    ZVM_EXTENSIONS+=("$_zvm_name $_zvm_version")
    print -u2 -r -- "zsh-vi-mode: extension '$_zvm_name' failed to load" \
      "(status $_zvm_error, $_zvm_file)"
    zvm_extension_time $_zvm_name $_zvm_start
  elif (( $#ZVM_EXTENSIONS == _zvm_count )); then
    # (it set itself up as it was sourced)
    ZVM_EXTENSION_STATUS[$_zvm_name]=ok
    ZVM_EXTENSION_SOURCES[$_zvm_name]=${_zvm_file:A}
    ZVM_EXTENSIONS+=("$_zvm_name $_zvm_version")
    zvm_extension_time $_zvm_name $_zvm_start
  else
    # (it added itself, to be set up next: its file, which zsh older than
    # 5.4 can't tell from its setup function)
    ZVM_EXTENSION_SOURCES[$_zvm_name]=${_zvm_file:A}
  fi
  return 0
}
function zvm_extension_time() {
  (( $2 )) || return 0
  local ms
  printf -v ms '%.1f' $(( (EPOCHREALTIME - $2) * 1000 ))
  ZVM_EXTENSION_TIMES[$1]=$ms
}

# Extensions and packs added after init (e.g. sourced after zsh-vi-mode
# with ZVM_INIT_MODE=sourcing, or ZVM_PACKS+=(name) in a running shell),
# at the next prompt
function zvm_load_later_extensions() {
  (( $#ZVM_PACKS )) && zvm_source_packs
  (( ZVM_EXTENSIONS_DONE < $#ZVM_EXTENSIONS )) && zvm_load_extensions
  return 0
}

# Initialize vi-mode for widgets, keybindings, etc.
# The escape keys of each mode as patterns, matching any of them written
# as zvm_escape_keys writes keys (several keys of a mode are separated by
# spaces in its option, e.g. `jk kj`)
typeset -gA ZVM_ESCAPE_PATTERNS=(insert '\^\[' visual '\^\[' oppend '\^\[')
function zvm_escape_patterns() {
  local mode var
  local -a keys
  for mode var in insert ZVM_VI_INSERT_ESCAPE_BINDKEY \
    visual ZVM_VI_VISUAL_ESCAPE_BINDKEY oppend ZVM_VI_OPPEND_ESCAPE_BINDKEY; do
    keys=(${=${(P)var}})
    (( $#keys )) || keys=('^[')
    ZVM_ESCAPE_PATTERNS[$mode]="(${(j:|:)${(@b)keys}})"
  done
}

# Compile this plugin's file into zsh's wordcode, zsh-vi-mode.zsh.zwc,
# which `source` reads instead of the file while it is newer than the
# file: zsh doesn't parse the file, which takes most of the time loading
# the plugin takes. In the background, when the file is newer than its
# .zwc (or there is none), so once after each update; only where its
# directory is writable. (A zsh of another version reads the file.)
function zvm_compile() {
  local file=$ZVM_SOURCE_FILE
  [[ -f $file && -w ${file:h} && ! $file.zwc -nt $file ]] || return 0
  (
    # (zsh's defaults, without the user's aliases)
    emulate zsh
    # (to a temporary file, renamed after: a shell starting meanwhile
    # never reads half of it)
    local tmp=$file.$$.zwc
    if zcompile -U -- $tmp $file 2>/dev/null; then
      command mv -f -- $tmp $file.zwc 2>/dev/null
    fi
    command rm -f -- $tmp 2>/dev/null
  ) &!
}

function zvm_init() {
  # Check if it has been initialized
  if $ZVM_INIT_DONE; then
    return;
  fi

  # Mark plugin initial status
  ZVM_INIT_DONE=true

  zvm_exec_commands 'before_init'

  # The bindings made so far by other plugins and the .zshrc are kept
  # over zvm's defaults, bound again after them. A plain `bindkey KEY
  # widget` went to the main keymap: when that is still emacs, it applies
  # to insert mode (viins) once zvm switches to the vi keymaps.
  local -a reply
  local REPLY
  zvm_bindkey_output -lL main
  [[ $REPLY == *' emacs main' ]] && zvm_save_user_bindings emacs viins
  zvm_save_user_bindings viins
  zvm_save_user_bindings vicmd
  local -a saved_bindings=("${reply[@]}")
  if [[ -n $ZVM_EMACS_KEYMAP_AT_LOAD ]]; then
    bindkey -D $ZVM_EMACS_KEYMAP_AT_LOAD
    ZVM_EMACS_KEYMAP_AT_LOAD=
  fi

  # zvm's own bindings follow: let zvm_bindkey trust what it binds
  local -A ZVM_OWN_HANDLER_KEYS

  # Correct the readkey engine
  case $ZVM_READKEY_ENGINE in
    $ZVM_READKEY_ENGINE_NEX|$ZVM_READKEY_ENGINE_ZLE);;
    *)
      echo -n "Warning: Unsupported readkey engine! "
      echo "ZVM_READKEY_ENGINE=$ZVM_READKEY_ENGINE"
      ZVM_READKEY_ENGINE=$ZVM_READKEY_ENGINE_DEFAULT
      ;;
  esac

  # Reduce ESC delay (zle default is 0.4 seconds)
  # Set to 0.01 second delay for taking over the key input processing
  case $ZVM_READKEY_ENGINE in
    $ZVM_READKEY_ENGINE_NEX) KEYTIMEOUT=1;;
    $ZVM_READKEY_ENGINE_ZLE) KEYTIMEOUT=$(($ZVM_KEYTIMEOUT*100));;
  esac

  # Create User-defined widgets
  zvm_define_widget zvm_default_handler
  zvm_define_widget zvm_readkeys_handler
  zvm_define_widget zvm_backward_kill_region
  zvm_define_widget zvm_backward_kill_line
  zvm_define_widget zvm_forward_kill_line
  zvm_define_widget zvm_kill_line
  zvm_define_widget zvm_viins_undo
  zvm_define_widget zvm_viins_backward_kill_word
  zvm_define_widget zvm_vi_undo
  zvm_define_widget zvm_vi_redo
  zvm_define_widget zvm_select_surround
  zvm_define_widget zvm_change_surround
  zvm_define_widget zvm_surround_operator
  zvm_define_widget zvm_move_around_surround
  zvm_define_widget zvm_enter_insert_mode
  zvm_define_widget zvm_exit_insert_mode
  zvm_define_widget zvm_enter_visual_mode
  zvm_define_widget zvm_exit_visual_mode
  zvm_define_widget zvm_enter_oppend_mode
  zvm_define_widget zvm_exit_oppend_mode
  zvm_define_widget zvm_exchange_point_and_mark
  zvm_define_widget zvm_visual_exchange_corners
  zvm_define_widget zvm_vi_end_of_line
  zvm_define_widget zvm_double_escape
  zvm_define_widget zvm_key_code
  zvm_define_widget zvm_open_line_below
  zvm_define_widget zvm_open_line_above
  zvm_define_widget zvm_visual_select_in_word
  zvm_define_widget zvm_visual_select_a_word
  zvm_define_widget zvm_vi_forward_word
  zvm_define_widget zvm_vi_forward_word_end
  zvm_define_widget zvm_vi_backward_word
  zvm_define_widget zvm_vi_backward_word_end
  zvm_define_widget zvm_blank_line_below
  zvm_define_widget zvm_blank_line_above
  zvm_define_widget zvm_insert_bol
  zvm_define_widget zvm_append_eol
  zvm_define_widget zvm_self_insert
  zvm_define_widget zvm_vi_replace
  zvm_define_widget zvm_vi_replace_chars
  zvm_define_widget zvm_vi_substitute
  zvm_define_widget zvm_vi_substitute_whole_line
  zvm_define_widget zvm_vi_change
  zvm_define_widget zvm_vi_change_eol
  zvm_define_widget zvm_vi_delete_char
  zvm_define_widget zvm_switch_keyword_increase
  zvm_define_widget zvm_switch_keyword_decrease
  zvm_define_widget zvm_insert_bol_column0
  zvm_define_widget zvm_vi_swap_case
  zvm_define_widget zvm_vi_join
  zvm_define_widget zvm_vi_oper_up_case
  zvm_define_widget zvm_vi_oper_down_case
  zvm_define_widget zvm_vi_oper_swap_case
  zvm_define_widget zvm_vi_shift_right
  zvm_define_widget zvm_replay_insert
  zvm_define_widget zvm_replay_exit
  zvm_define_widget zvm_insert_copies
  zvm_define_widget zvm_vi_shift_left
  zvm_define_widget zvm_vi_goto_first_line
  zvm_define_widget zvm_vi_man
  zvm_define_widget zvm_ex_command
  zvm_define_widget zvm_vi_search_forward_in_buffer
  zvm_define_widget zvm_vi_search_backward_in_buffer
  zvm_define_widget zvm_vi_search_next_in_buffer
  zvm_define_widget zvm_vi_search_prev_in_buffer
  zvm_define_widget zvm_vi_screen_line_down
  zvm_define_widget zvm_vi_screen_line_up
  zvm_define_widget zvm_vi_goto_last_line
  zvm_define_widget zvm_vi_first_non_blank_line
  zvm_define_widget zvm_vi_backward_delete_char
  zvm_define_widget zvm_vi_kill_eol
  zvm_define_widget zvm_vi_yank_whole_line
  zvm_define_widget zvm_vi_delete
  zvm_define_widget zvm_vi_yank
  zvm_define_widget zvm_vi_set_register
  zvm_define_widget zvm_vi_put_after
  zvm_define_widget zvm_vi_put_before
  zvm_define_widget zvm_vi_replace_selection
  zvm_define_widget zvm_vi_up_case
  zvm_define_widget zvm_vi_down_case
  zvm_define_widget zvm_vi_opp_case
  zvm_define_widget zvm_vi_edit_command_line
  zvm_define_widget zvm_repeat_change
  zvm_define_widget zvm_switch_keyword
  zvm_define_widget zvm_paste_clipboard_after
  zvm_define_widget zvm_paste_clipboard_before
  zvm_define_widget zvm_visual_paste_clipboard

  # Open URL under cursor
  zvm_define_widget zvm_open_under_cursor

  # Draw the visual selection region in our highlight style
  zvm_sync_zle_highlight_region

  # Override standard widgets
  zvm_define_widget zle-line-pre-redraw zvm_zle-line-pre-redraw

  # Ensure the correct cursor style when an interactive program
  # (e.g. vim, bash, etc.) starts and exits
  zvm_define_widget zle-line-init zvm_zle-line-init
  zvm_define_widget zle-line-finish zvm_zle-line-finish

  # Override reset-prompt widget
  zvm_define_widget reset-prompt zvm_reset_prompt

  # All Key bindings
  # Emacs-like bindings
  # Normal editing
  zvm_bindkey viins '^A' beginning-of-line
  zvm_bindkey viins '^E' end-of-line
  zvm_bindkey viins '^B' backward-char
  zvm_bindkey viins '^F' forward-char
  zvm_bindkey viins '^K' zvm_forward_kill_line
  zvm_bindkey viins '^W' zvm_viins_backward_kill_word
  zvm_bindkey viins '^U' zvm_viins_undo
  zvm_bindkey viins '^Y' yank
  zvm_bindkey viins '^_' undo

  # Mode agnostic editing
  # Home/End/Delete send different sequences depending on the terminal
  # and on whether keypad mode (smkx) is enabled, so bind the common
  # ones plus whatever terminfo reports for the current terminal.
  local -a home_keys=('^[[H' '^[OH' '^[[1~' '^[[7~')
  local -a end_keys=('^[[F' '^[OF' '^[[4~' '^[[8~')
  local -a del_keys=('^[[3~')
  if zmodload zsh/terminfo 2>/dev/null; then
    [[ -n ${terminfo[khome]} ]] && home_keys+=("${(V)terminfo[khome]}")
    [[ -n ${terminfo[kend]} ]] && end_keys+=("${(V)terminfo[kend]}")
    [[ -n ${terminfo[kdch1]} ]] && del_keys+=("${(V)terminfo[kdch1]}")
  fi
  local k
  for k in ${(u)home_keys}; do
    zvm_bindkey viins "$k" beginning-of-line
    zvm_bindkey vicmd "$k" beginning-of-line
  done
  for k in ${(u)end_keys}; do
    zvm_bindkey viins "$k" end-of-line
    zvm_bindkey vicmd "$k" end-of-line
  done
  for k in ${(u)del_keys}; do
    zvm_bindkey viins "$k" delete-char
    zvm_bindkey vicmd "$k" delete-char
  done

  # History search
  zvm_bindkey viins '^R' history-incremental-search-backward
  zvm_bindkey viins '^S' history-incremental-search-forward
  zvm_bindkey viins '^P' up-line-or-history
  zvm_bindkey viins '^N' down-line-or-history
  zvm_bindkey viins '^X.' insert-last-word

  # Insert mode
  zvm_bindkey vicmd 'i'  zvm_enter_insert_mode
  zvm_bindkey vicmd 'a'  zvm_enter_insert_mode
  zvm_bindkey vicmd 'I'  zvm_insert_bol
  zvm_bindkey vicmd 'gI' zvm_insert_bol_column0
  zvm_bindkey vicmd 'A'  zvm_append_eol

  # Other key bindings
  zvm_bindkey vicmd  'v' zvm_enter_visual_mode
  zvm_bindkey vicmd  'V' zvm_enter_visual_mode
  zvm_bindkey vicmd  '^V' zvm_enter_visual_mode
  zvm_bindkey visual '^V' zvm_enter_visual_mode
  zvm_bindkey visual 'o' zvm_exchange_point_and_mark
  zvm_bindkey visual 'iw' zvm_visual_select_in_word
  zvm_bindkey visual 'aw' zvm_visual_select_a_word
  zvm_bindkey visual 'O' zvm_visual_exchange_corners
  zvm_bindkey visual '$' zvm_vi_end_of_line
  zvm_bindkey vicmd  'o' zvm_open_line_below
  zvm_bindkey vicmd  'O' zvm_open_line_above
  zvm_bindkey vicmd  'w' zvm_vi_forward_word
  zvm_bindkey vicmd  'e' zvm_vi_forward_word_end
  zvm_bindkey vicmd  'b' zvm_vi_backward_word
  zvm_bindkey vicmd  'ge' zvm_vi_backward_word_end
  zvm_bindkey vicmd  '] ' zvm_blank_line_below
  zvm_bindkey vicmd  '[ ' zvm_blank_line_above
  zvm_bindkey vicmd  'r' zvm_vi_replace_chars
  zvm_bindkey vicmd  'R' zvm_vi_replace
  zvm_bindkey vicmd  's' zvm_vi_substitute
  zvm_bindkey vicmd  'S' zvm_vi_substitute_whole_line
  zvm_bindkey vicmd  'C' zvm_vi_change_eol
  zvm_bindkey vicmd  'x' zvm_vi_delete_char
  zvm_bindkey vicmd  '~' zvm_vi_swap_case
  zvm_bindkey vicmd  'J' zvm_vi_join
  zvm_bindkey vicmd  'gU' zvm_vi_oper_up_case
  zvm_bindkey vicmd  'gu' zvm_vi_oper_down_case
  zvm_bindkey vicmd  'g~' zvm_vi_oper_swap_case
  zvm_bindkey vicmd  '>' zvm_vi_shift_right
  zvm_bindkey vicmd  '<' zvm_vi_shift_left
  zvm_bindkey visual '>' zvm_vi_shift_right
  zvm_bindkey visual '<' zvm_vi_shift_left
  zvm_bindkey vicmd  'gg' zvm_vi_goto_first_line
  zvm_bindkey vicmd  'gj' zvm_vi_screen_line_down
  zvm_bindkey vicmd  'gk' zvm_vi_screen_line_up
  zvm_bindkey vicmd  ':' zvm_ex_command
  zvm_bindkey visual ':' zvm_ex_command
  if [[ $ZVM_VI_SEARCH_IN_BUFFER == true ]]; then
    zvm_bindkey vicmd  '/' zvm_vi_search_forward_in_buffer
    zvm_bindkey vicmd  '?' zvm_vi_search_backward_in_buffer
    zvm_bindkey vicmd  'n' zvm_vi_search_next_in_buffer
    zvm_bindkey vicmd  'N' zvm_vi_search_prev_in_buffer
    zvm_bindkey visual '/' zvm_vi_search_forward_in_buffer
    zvm_bindkey visual '?' zvm_vi_search_backward_in_buffer
    zvm_bindkey visual 'n' zvm_vi_search_next_in_buffer
    zvm_bindkey visual 'N' zvm_vi_search_prev_in_buffer
  fi
  zvm_bindkey vicmd  'K' zvm_vi_man
  zvm_bindkey visual 'K' zvm_vi_man
  [[ -n $ZVM_VI_INSERT_MAN_BINDKEY ]] &&
    zvm_bindkey viins "$ZVM_VI_INSERT_MAN_BINDKEY" zvm_vi_man
  [[ -n $ZVM_EMACS_MAN_BINDKEY ]] &&
    bindkey -M emacs "$ZVM_EMACS_MAN_BINDKEY" zvm_vi_man
  zvm_bindkey vicmd  'G' zvm_vi_goto_last_line
  zvm_bindkey vicmd  '_' zvm_vi_first_non_blank_line
  zvm_bindkey vicmd  'X' zvm_vi_backward_delete_char
  zvm_bindkey vicmd  'D' zvm_vi_kill_eol
  zvm_bindkey vicmd  'Y' zvm_vi_yank_whole_line
  zvm_bindkey visual 'c' zvm_vi_change
  zvm_bindkey visual 'd' zvm_vi_delete
  zvm_bindkey visual 'x' zvm_vi_delete
  zvm_bindkey visual 'y' zvm_vi_yank
  zvm_bindkey vicmd  '"' zvm_vi_set_register
  zvm_bindkey visual '"' zvm_vi_set_register
  zvm_bindkey vicmd  'u' zvm_vi_undo
  zvm_bindkey vicmd  '^R' zvm_vi_redo
  zvm_bindkey vicmd  'p' zvm_vi_put_after
  zvm_bindkey vicmd  'P' zvm_vi_put_before
  zvm_bindkey visual 'p' zvm_vi_replace_selection
  zvm_bindkey visual 'P' zvm_vi_replace_selection
  zvm_bindkey visual 'U' zvm_vi_up_case
  zvm_bindkey visual 'u' zvm_vi_down_case
  zvm_bindkey visual '~' zvm_vi_opp_case
  zvm_bindkey visual 'v' zvm_vi_edit_command_line
  zvm_bindkey vicmd  '.' zvm_repeat_change
  zvm_bindkey viins  "$ZVM_REPLAY_INSERT_KEY" zvm_replay_insert
  zvm_bindkey vicmd  "$ZVM_REPLAY_INSERT_KEY" zvm_replay_insert
  zvm_bindkey viins  "$ZVM_REPLAY_EXIT_KEY" zvm_replay_exit
  zvm_bindkey viins  "$ZVM_INSERT_COPIES_KEY" zvm_insert_copies
  zvm_bindkey vicmd  "$ZVM_REPLAY_EXIT_KEY" zvm_replay_exit

  # Open URL under cursor
  zvm_bindkey vicmd 'gx' zvm_open_under_cursor

  # Clipboard support
  zvm_bindkey vicmd  'gp' zvm_paste_clipboard_after
  zvm_bindkey vicmd  'gP' zvm_paste_clipboard_before
  zvm_bindkey visual 'gp' zvm_visual_paste_clipboard
  zvm_bindkey visual 'gP' zvm_visual_paste_clipboard

  # Switch keyword
  zvm_bindkey vicmd '^A' zvm_switch_keyword
  zvm_bindkey vicmd '^X' zvm_switch_keyword

  # Keybindings for escape key and some specials
  local exit_oppend_mode_widget=
  local exit_insert_mode_widget=
  local exit_visual_mode_widget=
  local default_handler_widget=

  case $ZVM_READKEY_ENGINE in
    $ZVM_READKEY_ENGINE_NEX)
      exit_oppend_mode_widget=zvm_readkeys_handler
      exit_insert_mode_widget=zvm_readkeys_handler
      exit_visual_mode_widget=zvm_readkeys_handler
      # (the classic surround keys ys, ds and cs also send y, d and c to
      # the handler, but s-prefix's don't)
      default_handler_widget=zvm_readkeys_handler
      ;;
    $ZVM_READKEY_ENGINE_ZLE)
      exit_insert_mode_widget=zvm_exit_insert_mode
      exit_visual_mode_widget=zvm_exit_visual_mode
      default_handler_widget=zvm_default_handler
      # Key codes nothing is bound to (see zvm_key_code)
      local km
      for km in viins vicmd visual; do
        zvm_bindkey $km '^[[' zvm_key_code
        zvm_bindkey $km '^[O' zvm_key_code
      done
      ;;
  esac

  # Bind custom escape key. Not one of more keys in normal mode, where an
  # operator reads the key after it itself: there, as `jj` (from
  # ZVM_VI_ESCAPE_BINDKEY), it made j wait for another j and jj do
  # nothing instead of moving down twice (#240)
  # (several keys of a mode are separated by spaces, e.g. `jk kj`)
  zvm_escape_patterns
  local esc
  for esc in ${=ZVM_VI_OPPEND_ESCAPE_BINDKEY}; do
    zvm_key_bytes "$esc"
    (( $#REPLY == 1 )) && zvm_bindkey vicmd "$esc" $exit_oppend_mode_widget
  done
  for esc in ${=ZVM_VI_INSERT_ESCAPE_BINDKEY}; do
    zvm_bindkey viins "$esc" $exit_insert_mode_widget
  done
  for esc in ${=ZVM_VI_VISUAL_ESCAPE_BINDKEY}; do
    zvm_bindkey visual "$esc" $exit_visual_mode_widget
  done

  # Bind the default escape key if the escape keys don't have it
  [[ " $ZVM_VI_OPPEND_ESCAPE_BINDKEY " == *' '('^['|'\e')' '* ]] ||
    zvm_bindkey vicmd '^[' $exit_oppend_mode_widget
  [[ " $ZVM_VI_INSERT_ESCAPE_BINDKEY " == *' '('^['|'\e')' '* ]] ||
    zvm_bindkey viins '^[' $exit_insert_mode_widget
  [[ " $ZVM_VI_VISUAL_ESCAPE_BINDKEY " == *' '('^['|'\e')' '* ]] ||
    zvm_bindkey visual '^[' $exit_visual_mode_widget

  # Bind and overwrite original y/d/c of vicmd
  local c= s=
  for c in {y,d,c}; do
    zvm_bindkey vicmd "$c" $default_handler_widget
  done

  # Surround text objects (quotes, brackets and tags)
  local surrounds=()

  # Append brackets
  for s in ${(s..)^:-'()[]{}<>'}; do
    surrounds+=($s)
  done

  # Append quotes, Vim's b and B aliases and tags
  for s in {\',\",\`,\ ,'^[',b,B,t}; do
    surrounds+=($s)
  done

  # (c, d and y take them as other operators do, in zvm_range_handler)
  for s in $surrounds; do
    for c in {a,i}${s}; do
      zvm_bindkey visual "$c" zvm_select_surround
    done
  done

  # Surround key bindings, the surrounds are read by the widgets
  if [[ $ZVM_VI_SURROUND_BINDKEY == 's-prefix' ]]; then
    local sp=${ZVM_VI_SURROUND_PREFIX:-s}
    zvm_bindkey vicmd  "${sp}d" zvm_change_surround
    zvm_bindkey vicmd  "${sp}r" zvm_change_surround
    zvm_bindkey vicmd  "${sp}a" zvm_surround_operator
    zvm_bindkey visual "${sp}a" zvm_change_surround
  else
    zvm_bindkey vicmd  'ds' zvm_change_surround
    zvm_bindkey vicmd  'cs' zvm_change_surround
    zvm_bindkey vicmd  'ys' zvm_surround_operator
    zvm_bindkey visual 'S'  zvm_change_surround
  fi

  # Moving around surrounds
  zvm_bindkey vicmd '%' zvm_move_around_surround

  # Fix BACKSPACE was stuck in zsh
  # Since normally '^?' (backspace) is bound to vi-backward-delete-char
  zvm_bindkey viins '^?' backward-delete-char
  zvm_bindkey viins '^H' backward-delete-char

  # Bracketed paste waiting for the pasted text longer than KEYTIMEOUT
  # (NEX), where the start of a paste is bound to zle's own widget
  if [[ $ZVM_READKEY_ENGINE == $ZVM_READKEY_ENGINE_NEX ]]; then
    zvm_define_widget zvm_bracketed_paste
    local km= REPLY=
    for km in viins vicmd; do
      zvm_bindkey_output -M $km $'\e[200~'
      [[ $REPLY == *' bracketed-paste' ]] &&
        bindkey -M $km $'\e[200~' zvm_bracketed_paste
    done
  fi

  # Initialize ZVM_MODE value
  case ${ZVM_LINE_INIT_MODE:-$ZVM_MODE_INSERT} in
    $ZVM_MODE_INSERT) ZVM_MODE=$ZVM_MODE_INSERT;;
    *) ZVM_MODE=$ZVM_MODE_NORMAL;;
  esac
  ZVM_MODE_HOOKS_PENDING=true

  # Enable vi keymap
  bindkey -v

  # The hooks may bind keys themselves
  unset ZVM_OWN_HANDLER_KEYS

  # The operators defined before zsh-vi-mode started
  local op
  for op in ${(k)ZVM_OPERATOR_FUNCS}; do zvm_bind_operator "$op"; done

  # The extensions, over zvm's defaults (and under the user's bindings,
  # bound again next)
  zvm_source_extensions_dir
  zvm_source_packs
  zvm_load_extensions
  precmd_functions+=(zvm_load_later_extensions)

  # Bind again the other plugins' and the user's keys (see above; those
  # of vicmd join the lazy keybindings, after zvm's own)
  reply=("${saved_bindings[@]}")
  zvm_restore_user_bindings

  zvm_exec_commands 'after_init'

  [[ $ZVM_AUTO_COMPILE == true ]] && zvm_compile

  # zsh-autosuggestions wraps the widgets that exist when it starts, to
  # update the suggestion after each one. Loaded before us, it started
  # first (at this same prompt) and missed ours, so the suggestion stayed
  # after e.g. ctrl-u: until the next prompt, when it wraps them again, or
  # for good with ZSH_AUTOSUGGEST_MANUAL_REBIND (#258). Ask it to wrap
  # them now, as its README says to after defining widgets.
  if (( $+functions[_zsh_autosuggest_bind_widgets] )); then
    _zsh_autosuggest_bind_widgets
  fi
}

# Check if a command is existed
function zvm_exist_command() {
  command -v "$1" >/dev/null
}

# Check if a program is installed: a function or an alias of that name
# doesn't count (e.g. for the clipboard commands, which run through env)
function zvm_exist_program() {
  whence -p "$1" >/dev/null
}

# Execute commands
function zvm_exec_commands() {
  # Locals here are seen by the commands run (e.g. a plugin sourced
  # from zvm_after_init_commands), so keep their names unusual. Never
  # "commands": that would hide zsh's $commands table, and such a
  # plugin couldn't even load add-zle-hook-widget.
  local _zvm_name="zvm_${1}_commands"
  # (for zvm_record_definition: what a hook binds is the user's)
  local _zvm_hook=$1
  local -a _zvm_cmds=(${(P)_zvm_name})
  local _zvm_cmd

  # Execute the default command (a function: looking it up as a command
  # would search the whole $PATH when it isn't defined, which is slow on
  # some systems, e.g. WSL with the Windows directories in $PATH)
  if (( ${+functions[zvm_$1]} )); then
    eval "zvm_$1" ${@:2}
  fi

  # Execute extra commands
  for _zvm_cmd in $_zvm_cmds; do
    if zvm_exist_command ${_zvm_cmd}; then
      _zvm_cmd="$_zvm_cmd ${@:2}"
    fi
    eval $_zvm_cmd
  done
}

# Generate a system report for an issue: the general information and the
# configuration the issue template asks for, ready to paste
function zvm_system_report() {
  setopt localoptions extendedglob
  local REPLY= v= n=
  local -a items

  # (paths under the home directory written with ~)
  local home=${HOME%/}

  #################
  # Terminal
  #################
  local term=
  if [[ -n $TMUX ]]; then
    # The terminal tmux runs in, as tmux knows it (newer tmux asks the
    # terminal its name and version)
    local outer=$(tmux display-message -p '#{client_termtype}' 2>/dev/null)
    [[ -n $outer ]] ||
      outer=$(tmux display-message -p '#{client_termname}' 2>/dev/null)
    term="$(tmux -V 2>/dev/null) ($TERM), in ${outer:-an unknown terminal}"
  elif [[ -n $STY ]]; then
    term="GNU screen ($TERM)"
  else
    if [[ -n $TERM_PROGRAM ]]; then
      term="$TERM_PROGRAM${TERM_PROGRAM_VERSION:+ $TERM_PROGRAM_VERSION}"
    elif [[ -n $KITTY_WINDOW_ID || $TERM == xterm-kitty ]]; then
      term=kitty
    elif [[ -n $ALACRITTY_WINDOW_ID || -n $ALACRITTY_SOCKET ]]; then
      term=Alacritty
    elif [[ -n $WEZTERM_EXECUTABLE ]]; then
      term=WezTerm
    elif [[ -n $GHOSTTY_RESOURCES_DIR ]]; then
      term=Ghostty
    elif [[ -n $KONSOLE_VERSION ]]; then
      term="Konsole $KONSOLE_VERSION"
    elif [[ -n $WT_SESSION ]]; then
      term="Windows Terminal"
    elif [[ -n $LC_TERMINAL ]]; then
      term="$LC_TERMINAL${LC_TERMINAL_VERSION:+ $LC_TERMINAL_VERSION}"
    elif [[ -n $VTE_VERSION ]]; then
      term="a VTE terminal (VTE $VTE_VERSION, e.g. GNOME Terminal)"
    else
      term=unknown
    fi
    term+=" ($TERM)"
  fi
  [[ $ZVM_TERM != $TERM ]] && term+=", ZVM_TERM=$ZVM_TERM"
  [[ -n $SSH_CONNECTION || -n $SSH_TTY ]] && term+=", over SSH"

  #################
  # Operating system
  #################
  local os=
  case $OSTYPE in
    darwin*)
      os="$(sw_vers -productName 2>/dev/null) $(sw_vers -productVersion 2>/dev/null)"
      os+=" ($(sw_vers -buildVersion 2>/dev/null))"
      ;;
    linux*)
      local line
      if [[ -r /etc/os-release ]]; then
        for line in ${(f)"$(</etc/os-release)"}; do
          [[ $line == PRETTY_NAME=* ]] && os=${(Q)line#PRETTY_NAME=}
        done
      fi
      os="${os:-Linux}, kernel $(uname -r 2>/dev/null)"
      if [[ -n $WSL_DISTRO_NAME ]] ||
        [[ -r /proc/version && $(</proc/version) == *[Mm]icrosoft* ]]; then
        os+=", WSL"
      fi
      [[ $PREFIX == *com.termux* ]] && os+=", Termux"
      ;;
    *) os="$(uname -sr 2>/dev/null)";;
  esac
  os+=", $(uname -m 2>/dev/null)"

  #################
  # Frameworks and plugin managers, prompts
  #################
  items=()
  if (( $+functions[omz] )); then
    v=$(omz version 2>/dev/null)
    items+=("oh-my-zsh${v:+ $v}")
  fi
  (( $+functions[pmodload] )) && items+=(prezto)
  (( $+functions[zimfw] )) && items+=(zim)
  if (( $+functions[antidote] )); then
    v=$(antidote --version 2>/dev/null)
    items+=("${v:-antidote}")
  fi
  if (( $+functions[antigen] )); then
    v=${(f)"$(antigen version 2>/dev/null)"}
    items+=("${v[1]:-antigen}")
  fi
  (( $+functions[zplug] )) && items+=("zplug${ZPLUG_VERSION:+ $ZPLUG_VERSION}")
  if (( $+functions[zinit] )); then
    # (without its colours)
    v=${${(f)"$(zinit version 2>/dev/null)"}[1]}
    items+=("${${v//$'\e'\[[0-9;]#m/}:-zinit}")
  fi
  (( $+functions[zgenom] )) && items+=(zgenom)
  (( $+functions[zgen] && ! $+functions[zgenom] )) && items+=(zgen)
  local frameworks=${(j:, :)items}

  items=()
  # (functions and widgets these define: their exported variables also
  # reach shells that don't run them)
  if (( $+functions[starship_precmd] )); then
    v=${${(f)"$(starship --version 2>/dev/null)"}[1]}
    items+=("${v:-starship}")
  fi
  (( $+functions[p10k] )) && items+=(powerlevel10k)
  (( $+functions[prompt_pure_setup] )) && items+=(pure)
  [[ -n $SPACESHIP_VERSION ]] && items+=("spaceship $SPACESHIP_VERSION")
  local prompts=${(j:, :)items}

  #################
  # Zsh
  #################
  # The running zsh (not $SHELL, which may be another one or shell)
  local zsh_bin=
  if [[ -e /proc/$$/exe ]]; then
    zsh_bin=${${:-/proc/$$/exe}:A}
  else
    zsh_bin=$(ps -o comm= -p $$ 2>/dev/null)
    zsh_bin=${zsh_bin#-}
    [[ $zsh_bin == /* ]] || zsh_bin=${commands[${zsh_bin:-zsh}]:-$zsh_bin}
  fi
  local zsh_info="$ZSH_VERSION"
  [[ -n $zsh_bin ]] && zsh_info+=" (${zsh_bin/#$home/~})"
  [[ -n $SHELL && ${SHELL:A} != ${zsh_bin:A} ]] && zsh_info+=", SHELL=$SHELL"

  #################
  # zsh-vi-mode
  #################
  local zvm_info=${${(f)"$(zvm_version)"}[1]}
  local engine="$ZVM_READKEY_ENGINE (KEYTIMEOUT=$KEYTIMEOUT"
  engine+=", ZVM_KEYTIMEOUT=$ZVM_KEYTIMEOUT"
  [[ $ZVM_READKEY_ENGINE == $ZVM_READKEY_ENGINE_NEX ]] &&
    engine+=", ZVM_ESCAPE_KEYTIMEOUT=$ZVM_ESCAPE_KEYTIMEOUT"
  engine+=")"
  $ZVM_INIT_DONE || engine+=", not initialized yet"

  # Settings changed from their defaults: the options of this plugin (its
  # documented and defaulted ZVM_* parameters), against their values in a
  # new zsh that loads it without any configuration
  local -a names lines
  lines=(${(f)"$(<$ZVM_SOURCE_FILE)"})
  names=(${${(M)lines:#\# ZVM_[A-Z0-9_]##}#\# }
    ${${${(M)lines:#: \$\{ZVM_[A-Z0-9_]##:=*}#: \$\{}%%:=*})
  names=(${(u)names})
  local -A defaults
  local def
  for def in ${(f)"$(env -i HOME=$HOME PATH=$PATH TERM=$TERM \
    ${TMPDIR:+TMPDIR=$TMPDIR} ${EDITOR:+EDITOR=$EDITOR} \
    ${zsh_bin:-zsh} -f -c 'source $1; shift
      for n; do print -r -- "$n=${(P)n}"; done' zvm \
    $ZVM_SOURCE_FILE $names 2>/dev/null)"}; do
    defaults[${def%%=*}]=${def#*=}
  done
  items=()
  for n in $names; do
    (( $+parameters[$n] )) || continue
    [[ ${(P)n} == ${defaults[$n]-} ]] && continue
    items+=("$n=${(q-)${(P)n}}")
  done
  local settings=${(j:, :)items:-none}

  # Configuration functions and hooks
  items=()
  (( $+functions[$ZVM_CONFIG_FUNC] )) && items+=($ZVM_CONFIG_FUNC)
  for v in init select_vi_mode lazy_keybindings; do
    for n in zvm_{before,after}_${v}_commands; do
      (( ${#${(P)n}} )) && items+=("$n (${#${(P)n}})")
    done
  done
  local hooks=${(j:, :)items:-none}

  # Extensions: status, where from, and what they define and replaced
  local -a extensions
  local -A counted
  local rec
  for rec in ${(v)ZVM_DEFINED_BY}; do
    n=${rec%%$'\t'*}
    (( counted[$n]++ ))
  done
  for n in ${(ko)ZVM_EXTENSION_STATUS}; do
    v=${${(M)ZVM_EXTENSIONS:#$n *}[1]}
    v="$n ${${(z)v}[2]}: ${ZVM_EXTENSION_STATUS[$n]}"
    (( counted[$n] )) && v+=", ${counted[$n]} definitions"
    [[ -n ${ZVM_EXTENSION_TIMES[$n]} ]] && v+=", ${ZVM_EXTENSION_TIMES[$n]}ms"
    [[ -n ${ZVM_EXTENSION_SOURCES[$n]} ]] &&
      v+=" (${ZVM_EXTENSION_SOURCES[$n]/#$home/~})"
    extensions+=("  - $v")
  done
  (( counted[user] )) && extensions+=("  - user: ${counted[user]} definitions")
  (( $#ZVM_CONFLICTS )) &&
    extensions+=("  - conflicts: ${(j:; :)ZVM_CONFLICTS}")
  (( $#ZVM_DISABLED_EXTENSIONS )) &&
    extensions+=("  - disabled: ${(j:, :)ZVM_DISABLED_EXTENSIONS}")
  [[ -n $ZVM_EXTENSIONS_DIR && -d $ZVM_EXTENSIONS_DIR ]] &&
    extensions+=("  - directory: ${ZVM_EXTENSIONS_DIR/#$home/~}")

  # The keymap zle starts with (viins unless something rebound it)
  zvm_bindkey_output -lL main
  local keymap=${${(z)REPLY}[3]:-unknown}

  # Other plugins changing keys, highlighting or the line
  items=()
  (( $+functions[_zsh_autosuggest_start] )) && items+=(zsh-autosuggestions)
  if [[ -n $ZSH_HIGHLIGHT_VERSION ]]; then
    items+=("zsh-syntax-highlighting $ZSH_HIGHLIGHT_VERSION")
  elif (( $+FAST_HIGHLIGHT )); then
    items+=(fast-syntax-highlighting)
  fi
  (( $+widgets[history-substring-search-up] )) &&
    items+=(zsh-history-substring-search)
  (( ${#${(k)widgets[(I).autocomplete*]}} )) && items+=(zsh-autocomplete)
  if (( $+widgets[fzf-history-widget] || $+widgets[fzf-file-widget] )); then
    v=${${(z)"$(fzf --version 2>/dev/null)"}[1]}
    items+=("fzf${v:+ $v}")
  fi
  (( $+widgets[atuin-search] )) && items+=(atuin)
  (( $+functions[abbr] )) && items+=(zsh-abbr)
  local plugins=${(j:, :)items:-none detected}

  # The clipboard used (when on)
  local clipboard=off
  if $ZVM_SYSTEM_CLIPBOARD_ENABLED; then
    if $ZVM_CLIPBOARD_USE_OSC52; then
      clipboard="on, OSC 52"
    else
      zvm_clipboard_detect
      clipboard="on, copy: ${ZVM_CLIPBOARD_COPY_CMD:-none}"
      clipboard+=", paste: ${ZVM_CLIPBOARD_PASTE_CMD:-none}"
    fi
  fi

  local locale=
  for n in LANG LC_ALL LC_CTYPE; do
    [[ -n ${(P)n} ]] && locale+="${locale:+, }$n=${(P)n}"
  done

  #################
  # System Report
  #################
  print -r - "- Terminal program: $term"
  print -r - "- Operating system: $os"
  print -r - "- ZSH framework: ${frameworks:-none detected}"
  print -r - "- ZSH version: $zsh_info"
  print -r - "- ZVM version: $zvm_info"
  print -r - ""
  print -r - "- Readkey engine: $engine"
  print -r - "- Settings changed: $settings"
  print -r - "- Config and hooks: $hooks"
  print -r - "- Prompt: ${prompts:-default}"
  print -r - "- Other plugins: $plugins"
  print -r - "- Main keymap: $keymap"
  print -r - "- System clipboard: $clipboard"
  print -r - "- Locale: ${locale:-not set}"
  if (( $#extensions )); then
    print -r - "- Extensions:"
    print -rl - $extensions
  else
    print -r - "- Extensions: none"
  fi
  print -r - "- Loaded from: ${ZVM_SOURCE_FILE/#$home/~}"
}

# Every function is defined: expand aliases again (see the top)
if [[ -n $ZVM_RESTORE_ALIASES ]]; then
  setopt aliases
  unset ZVM_RESTORE_ALIASES
fi

# Load config by calling the config function (only looked up as a
# function, see zvm_exec_commands)
if (( ${+functions[$ZVM_CONFIG_FUNC]} )); then
  $ZVM_CONFIG_FUNC
fi

# The escape key of each mode, by default the one set for all of them,
# which the config function may have set (#214)
: ${ZVM_VI_INSERT_ESCAPE_BINDKEY:=$ZVM_VI_ESCAPE_BINDKEY}
: ${ZVM_VI_VISUAL_ESCAPE_BINDKEY:=$ZVM_VI_ESCAPE_BINDKEY}
: ${ZVM_VI_OPPEND_ESCAPE_BINDKEY:=$ZVM_VI_ESCAPE_BINDKEY}

# The emacs keymap now, before the rest of the .zshrc: what is bound
# there after this, until zvm starts, is the user's (or another plugin's)
# and is kept for insert mode, a zle builtin too (#202)
# (a copy of it: listing it takes a while)
typeset -g ZVM_EMACS_KEYMAP_AT_LOAD=
if [[ $ZVM_INIT_MODE != sourcing ]] &&
  bindkey -N zvm-emacs-at-load emacs 2>/dev/null; then
  ZVM_EMACS_KEYMAP_AT_LOAD=zvm-emacs-at-load
fi

# Initialize this plugin according to the mode
case $ZVM_INIT_MODE in
  sourcing) zvm_init;;
  *) precmd_functions+=(zvm_init);;
esac

