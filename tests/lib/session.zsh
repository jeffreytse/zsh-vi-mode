# Drive a real interactive zsh with zsh-vi-mode loaded, through a
# pseudo-terminal (zsh/zpty), and read back the line editor's state.
#
#   zs_start [setup-line...]   start a session; setup lines run before the
#                              plugin is sourced (put config there), the
#                              lines in ZS_POST_SETUP right after it
#   zs_reset <buffer> [cursor] [mode]
#                              begin a fresh line with this buffer, cursor
#                              and mode (n/i, default n)
#   zs_keys <keys>             type keys in Vim notation, then read state
#   zs_eval <code>             run code inside a ZLE widget, then read state
#   zs_send <bytes>            write raw bytes (no state read)
#   zs_type <keys>             type keys without reading state
#   zs_run <command>           run a command line, output in ZS_OUT
#   zs_wait_output <text>      wait until the terminal output contains text
#   zs_dump                    read state now
#   zs_mark                    clear the captured terminal output
#   zs_stop                    end the session
#
# After a state read these are set:
#   zs_buffer zs_cursor zs_mode zs_mark zs_region_active zs_cutbuffer
#   zs_keymap zs_last_widget zs_redraw_hook
#   zs_region_highlight (array) zs_v (assoc, see ZS_DUMP_VARS)
# (zs_region_highlight with zvm's entries of one character each joined
# into ranges again, see zs_join_highlight; zs_region_highlight_raw as
# they are)
# and ZS_OUT holds the raw terminal output since the last zs_mark.

zmodload zsh/zpty zsh/datetime zsh/zselect 2>/dev/null
source ${${(%):-%x}:A:h}/keys.zsh

typeset -g ZS_DIR= ZS_OUT= ZS_LAST_OUT= ZS_FD=
typeset -gF ZS_OUT_TIME=0 ZS_KEY_TIME=0
typeset -gi ZS_SEQ=0
# How many times the last zs_reset sent ^C again, and the last zs_dump ^T
# again (shown when a test fails, see zt_fail_context)
typeset -gi ZS_RESET_RESENT=0 ZS_DUMP_RESENT=0
typeset -ga ZS_DUMP_VARS=() ZS_ENV=() ZS_POST_SETUP=()
typeset -gA zs_v
typeset -ga zs_region_highlight zs_region_highlight_raw
typeset -g ZS_TERM=${ZS_TERM:-xterm-256color}
# zvm tags its region_highlight entries with memo=zsh-vi-mode, which
# zsh supports from 5.9 on; before that its entries carry no tag
autoload -Uz is-at-least
typeset -g ZS_MEMO=
is-at-least 5.9 && ZS_MEMO=' memo=zsh-vi-mode'

# After keys are sent, wait until zsh has handled them: until its output
# has been quiet for ZS_SETTLE, which is longer than ZVM_KEYTIMEOUT below,
# so an ambiguous key prefix has resolved before the state is read. When
# no output comes at all, wait ZS_SETTLE_MAX from the last key instead.
typeset -g ZS_SETTLE=${ZS_SETTLE:-0.2}
typeset -g ZS_SETTLE_MAX=${ZS_SETTLE_MAX:-0.45}
# The same after a lone Esc, so the next key isn't read with it as an
# Alt-key chord: longer than ZVM_ESCAPE_KEYTIMEOUT (0.03).
typeset -g ZS_ESC_PAUSE=${ZS_ESC_PAUSE:-0.06}
typeset -g ZS_ESC_PAUSE_MAX=${ZS_ESC_PAUSE_MAX:-0.12}

# Read whatever output is available without blocking.
zs_drain() {
  local chunk
  while zpty -rt ZT chunk 2>/dev/null; do
    ZS_OUT+=$chunk
    ZS_LAST_OUT+=$chunk
    ZS_OUT_TIME=$EPOCHREALTIME
  done
  (( ${#ZS_LAST_OUT} > 4000 )) && ZS_LAST_OUT=${ZS_LAST_OUT: -4000}
  return 0
}

# zs_quiet <quiet> <max>  -- wait until zsh's output has been quiet for
# <quiet> seconds since it answered the last keys sent, or for <max>
# seconds since they were sent when it hasn't answered them at all (at
# most 3s in all). A busy machine can still be handling the keys a while
# after they were sent, and a state read sent then would be pending input
# to them: zsh-syntax-highlighting and zsh-autosuggestions skip their
# work while there is any.
zs_quiet() {
  local until=$(( EPOCHREALTIME + 3 )) left
  zs_drain
  while (( EPOCHREALTIME < until )); do
    if (( ZS_OUT_TIME >= ZS_KEY_TIME )); then
      left=$(( $1 - (EPOCHREALTIME - ZS_OUT_TIME) ))
    else
      left=$(( $2 - (EPOCHREALTIME - ZS_KEY_TIME) ))
    fi
    (( left <= 0 )) && break
    zs_wait $left
    zs_drain
  done
}

# zs_settle  -- wait until the keys sent have been handled
zs_settle() {
  zs_quiet $ZS_SETTLE $ZS_SETTLE_MAX
}

# zs_write_keys <keys>  -- send keys (Vim notation) in chunks, pausing
# after each lone Esc
zs_write_keys() {
  local chunk
  zt_keys_to_chunks "$1"
  for chunk in $reply; do
    zs_send "$chunk"
    [[ $chunk == *$'\e' ]] && zs_quiet $ZS_ESC_PAUSE $ZS_ESC_PAUSE_MAX
  done
}

# zs_wait <seconds>  -- wait that long, or until zsh writes something
zs_wait() {
  local -i t=$(( $1 * 100 + 0.999 ))
  (( t < 1 )) && t=1
  if [[ -n $ZS_FD ]]; then
    zselect -t $t -r $ZS_FD 2>/dev/null
  else
    zselect -t $t 2>/dev/null
  fi
}

# zs_sleep <seconds>  -- wait while draining output
zs_sleep() {
  local until=$(( EPOCHREALTIME + $1 ))
  while (( EPOCHREALTIME < until )); do
    zs_wait $(( until - EPOCHREALTIME ))
    zs_drain
  done
}

zs_start() {
  zs_stop 2>/dev/null
  ZS_DIR=$(mktemp -d "${TMPDIR:-/tmp}/zvm-test.XXXXXX") || return 1
  ZS_SEQ=0 ZS_OUT= ZS_LAST_OUT=
  local setup=${(F)@}
  local dump_vars=${(j: :)ZS_DUMP_VARS}
  local post_setup=${(F)ZS_POST_SETUP}
  cat > $ZS_DIR/rc.zsh <<EOF
stty cols 200 rows 50 2>/dev/null
print -r -- \$\$ > \$ZT_DIR/pid
PS1='\$ '; RPS1=; PS2='> '
unsetopt beep
HISTFILE=; SAVEHIST=0
ZVM_LINE_INIT_MODE=i
ZVM_KEYTIMEOUT=0.15
# Never open a real editor (vv) in a test session
ZVM_VI_EDITOR=true
EDITOR=true VISUAL=true
ZVM_READKEY_ENGINE=${ZVM_TEST_ENGINE:-nex}
# Never write a compiled plugin next to it (but in its own test)
ZVM_AUTO_COMPILE=false
$setup
source ${(q)ZT_PLUGIN}
$post_setup
_zt_seq=0
# For a failure's context: how many times zvm's redraw hook has run
_zt_redraws=0
if (( \${+functions[zvm_zle-line-pre-redraw]} )); then
  functions[_zt_zvm_pre_redraw]=\$functions[zvm_zle-line-pre-redraw]
  zvm_zle-line-pre-redraw() { (( _zt_redraws++ )); _zt_zvm_pre_redraw "\$@" }
fi
# Count prompts, so zs_reset knows when ^C has started a new line
_zt_lines=0
_zt_count_line() { (( _zt_lines++ )); print -r -- \$_zt_lines > \$ZT_DIR/lines }
precmd_functions+=(_zt_count_line)
_zt_dump_vars=($dump_vars)
_zt_dump() {
  if [[ -f \$ZT_DIR/cmd ]]; then
    source \$ZT_DIR/cmd
    command rm -f \$ZT_DIR/cmd
  fi
  (( _zt_seq++ ))
  local _zt_last=\$LASTWIDGET
  # Run the redraw hooks as the next redraw would: when this ^T was
  # already queued as the last key's redraw ran, a hook that skips its
  # work while input is pending (zsh-syntax-highlighting's) skipped it,
  # and nothing is queued behind this ^T now. (Each hook widget is run
  # itself: run as a widget, add-zle-hook-widget's dispatcher doesn't
  # get to them. A hook bound as the widget itself, as zvm's is, is run
  # too: zvm draws its highlight there, which a ^T queued behind the
  # last keys would otherwise read stale.)
  # (for a failure's context: the state as the last redraw left it)
  local _zt_hl_before=\${(j:|:)region_highlight} _zt_runs=\$_zt_redraws
  local -i _zt_hook_status=-1
  local -a _zt_hooks; local _zt_hook
  zstyle -a zle-line-pre-redraw widgets _zt_hooks
  for _zt_hook in \${(@on)_zt_hooks}; do zle \${_zt_hook#*:}; done
  if [[ \${widgets[zle-line-pre-redraw]} == user:* &&
    \${widgets[zle-line-pre-redraw]} != user:azhw:* ]]; then
    zle zle-line-pre-redraw
    _zt_hook_status=\$?
  fi
  local v
  {
    print -r -- "zs_buffer=\${(qq)BUFFER}"
    print -r -- "zs_cursor=\$CURSOR"
    print -r -- "zs_mode=\${(qq)ZVM_MODE}"
    print -r -- "zs_mark=\$MARK"
    print -r -- "zs_region_active=\$REGION_ACTIVE"
    print -r -- "zs_cutbuffer=\${(qq)CUTBUFFER}"
    print -r -- "zs_keymap=\${(qq)KEYMAP}"
    print -r -- "zs_last_widget=\${(qq)_zt_last}"
    print -r -- "zs_redraw_hook=\${(qq)widgets[zle-line-pre-redraw]}"
    print -r -- "zs_region_highlight=(\${(@qq)region_highlight})"
    print -r -- "zs_diag=\${(qq)\$(_zt_diag)}"
    print -r -- "zs_v=()"
    for v in \$_zt_dump_vars; do
      print -r -- "zs_v[\$v]=\${(qq)\${(j: :)\${(P)v}}}"
    done
    print -r -- "zs_seq=\$_zt_seq"
  } > \$ZT_DIR/state.tmp && command mv -f \$ZT_DIR/state.tmp \$ZT_DIR/state
}
# For a failure's context: what zvm's redraw hook had and computes
_zt_diag() {
  local -a reply
  print -rn -- "redraw hook runs \$_zt_runs (now \$_zt_redraws, status \$_zt_hook_status);"
  print -rn -- " before it: \$_zt_hl_before; zvm's: \${(j:|:)ZVM_REGION_HIGHLIGHT};"
  print -rn -- " reset-prompt postponed \$ZVM_POSTPONE_RESET_PROMPT"
  if [[ \$ZVM_MODE == \$ZVM_MODE_VISUAL_BLOCK ]]; then
    zvm_visual_block_region
    print -rn -- "; block now: \$reply"
  fi
}
zle -N _zt_dump
_zt_after_init() {
  bindkey -M viins "^T" _zt_dump
  bindkey -M vicmd "^T" _zt_dump
  bindkey -M visual "^T" _zt_dump
  print ready > \$ZT_DIR/ready
}
# With ZVM_INIT_MODE=sourcing zvm_init has already run
if \$ZVM_INIT_DONE; then _zt_after_init; else zvm_after_init_commands+=(_zt_after_init); fi
EOF
  zpty ZT "env -i HOME=${(q)ZS_DIR} PATH=${(q)PATH} TERM=${(q)ZS_TERM} LANG=${(q)${LANG:-en_US.UTF-8}} ZT_DIR=${(q)ZS_DIR} ${(j: :)${(@q)ZS_ENV}} zsh -f -i" || return 1
  # (zpty leaves the pty's file descriptor in REPLY)
  ZS_FD=
  [[ $REPLY == <-> ]] && ZS_FD=$REPLY
  zs_sleep 0.2
  zpty -w ZT "source ${(q)ZS_DIR}/rc.zsh"
  local until=$(( EPOCHREALTIME + 10 ))
  while [[ ! -f $ZS_DIR/ready ]]; do
    (( EPOCHREALTIME > until )) && { zt_fail "session did not start: $(zt_show "${ZS_LAST_OUT: -300}")"; return 1 }
    zs_sleep 0.02
  done
  zs_sleep 0.1
  zs_dump
}

zs_stop() {
  # The session may ignore SIGHUP (e.g. when started from a background
  # job), so kill it explicitly before releasing the pty.
  if [[ -n $ZS_DIR && -f $ZS_DIR/pid ]]; then
    kill -KILL $(<$ZS_DIR/pid) 2>/dev/null
  fi
  zpty -d ZT 2>/dev/null
  ZS_FD=
  [[ -n $ZS_DIR && -d $ZS_DIR ]] && command rm -rf -- $ZS_DIR
  ZS_DIR=
  return 0
}

zs_send() {
  zs_drain
  zpty -wn ZT "$1"
  ZS_KEY_TIME=$EPOCHREALTIME
}

# Ask the session to write its state, then load it.
zs_dump() {
  local want=$(( ZS_SEQ + 1 ))
  zpty -wn ZT $'\x14'   # ^T
  local until=$(( EPOCHREALTIME + 5 )) resend=$(( EPOCHREALTIME + 1 ))
  local -i extra=0
  while :; do
    zs_drain
    # A key sent while zsh was between lines can be dropped; ask again
    if (( EPOCHREALTIME > resend )); then
      zpty -wn ZT $'\x14'
      resend=$(( EPOCHREALTIME + 1 ))
      (( extra++ ))
    fi
    if [[ -f $ZS_DIR/state ]]; then
      source $ZS_DIR/state
      (( zs_seq >= want )) && break
    fi
    if (( EPOCHREALTIME > until )); then
      zt_fail "no state from session (stuck?); last output: $(zt_show "${ZS_LAST_OUT: -300}")"
      return 1
    fi
    zs_wait 0.01
  done
  ZS_DUMP_RESENT=$extra
  zs_join_highlight
  # On a busy machine the first ^T was only slow, not dropped, so the
  # extra ones are still queued. Wait for them to be answered: left in
  # the queue, they would sit ahead of the next keys the test sends and
  # answer the next state read before those keys have run.
  if (( extra )); then
    until=$(( EPOCHREALTIME + 3 ))
    while (( zs_seq < want + extra )) && (( EPOCHREALTIME < until )); do
      zs_wait 0.01
      zs_drain
      [[ -f $ZS_DIR/state ]] && source $ZS_DIR/state
    done
  fi
  ZS_SEQ=$zs_seq
}

# zvm highlights a selection with an entry for each character (see
# zvm_highlight): join entries next to each other in the same style back
# into one, for the tests to compare ranges
zs_join_highlight() {
  zs_region_highlight_raw=("${zs_region_highlight[@]}")
  local -a joined=() f=() g=()
  local h=
  for h in "${zs_region_highlight[@]}"; do
    f=(${=h})
    if (( $#joined )); then
      g=(${=joined[-1]})
      if [[ ${g[1]} == <-> && ${f[1]} == ${g[2]} &&
        ${${joined[-1]#* }#* } == ${${h#* }#* } ]]; then
        joined[-1]="${g[1]} ${f[2]} ${${h#* }#* }"
        continue
      fi
    fi
    joined+=("$h")
  done
  zs_region_highlight=("${joined[@]}")
}

# zs_eval <code>  -- run code inside a widget, then read state
zs_eval() {
  print -r -- "$1" > $ZS_DIR/cmd
  zs_dump
}

# zs_reset <buffer> [cursor] [mode]
zs_reset() {
  local buf=$1 cur=${2:-0} mode=${3:-n}
  local sel
  case $mode in
    n) sel='zvm_select_vi_mode $ZVM_MODE_NORMAL';;
    i) sel='zvm_select_vi_mode $ZVM_MODE_INSERT';;
    *) sel=":";;
  esac
  # ^C: abandon the line, fresh undo history. zsh discards typeahead on
  # ^C, so wait for the new line before sending anything else. Watch the
  # prompt counter, not the output: "$ " also shows up when zle redraws
  # the old line, and on a busy machine that redraw can come before the
  # ^C has been handled.
  local lines=0
  [[ -f $ZS_DIR/lines ]] && lines=$(<$ZS_DIR/lines)
  zs_mark
  ZS_RESET_RESENT=0
  zpty -wn ZT $'\x03'
  # (generous: a busy CI machine can take a while to redraw)
  local until=$(( EPOCHREALTIME + 3 )) resend=$(( EPOCHREALTIME + 1 ))
  local now=$lines
  while (( now <= lines )) && (( EPOCHREALTIME < until )); do
    zs_wait 0.01
    zs_drain
    [[ -f $ZS_DIR/lines ]] && now=$(<$ZS_DIR/lines)
    # zle can miss a ^C that comes just before it waits for input (more
    # likely while it also watches a zle -F file descriptor), until the
    # next key; send it again. (An extra one only abandons the new,
    # still empty line.)
    if (( now <= lines && EPOCHREALTIME > resend )); then
      zpty -wn ZT $'\x03'
      resend=$(( EPOCHREALTIME + 1 ))
      (( ZS_RESET_RESENT++ ))
    fi
  done
  # HISTNO=$HISTCMD: start from the newest history line, even if the
  # line before was a recalled history entry
  print -r -- "CUTBUFFER=; killring=(); ZVM_CHANGE_KEYS=; ZVM_REGISTERS=(); ZVM_REGISTER=
HISTNO=\$HISTCMD; BUFFER=${(q)buf}; $sel; CURSOR=$cur; REGION_ACTIVE=0
zle split-undo; UNDO_LIMIT_NO=\$UNDO_CHANGE_NO" > $ZS_DIR/cmd
  zs_dump
  ZS_OUT=
}

# zs_keys <keys>  -- type keys (Vim notation), wait, read state
zs_keys() {
  zs_write_keys "$1"
  zs_settle
  zs_dump
}

zs_mark() {
  zs_drain
  ZS_OUT=
}

# zs_type <keys>  -- type keys (Vim notation) without reading state, e.g.
# to look at the terminal output while zvm waits for more keys
zs_type() {
  zs_write_keys "$1"
  zs_settle
}

# zs_run <command>  -- accept a command line and wait until it has run;
# the command's output is in ZS_OUT
zs_run() {
  zs_reset "$1" ${#1} i
  zs_mark
  zpty -wn ZT $'\r'
  zs_sleep 0.3
  zs_dump
}

# zs_wait_output <text> [timeout=2]  -- wait until ZS_OUT contains text;
# fails the test if it doesn't show up. Prefer this over fixed sleeps.
zs_wait_output() {
  local until=$(( EPOCHREALTIME + ${2:-2} ))
  while [[ $ZS_OUT != *"$1"* ]]; do
    if (( EPOCHREALTIME > until )); then
      zt_fail "terminal output never contained: $(zt_show "$1")"$'\n'"      output: $(zt_show "${ZS_OUT: -300}")"
      return 1
    fi
    zs_wait 0.01
    zs_drain
  done
}

# For zt_fail: the state last read from the session, in REPLY
zt_fail_context() {
  [[ -n $ZS_DIR ]] || return 1
  local lines=?
  [[ -f $ZS_DIR/lines ]] && lines=$(<$ZS_DIR/lines)
  REPLY="session: buffer=${(q+)zs_buffer} cursor=$zs_cursor mode=$zs_mode"
  REPLY+=" keymap=$zs_keymap region_highlight=${#zs_region_highlight}"
  REPLY+=" mark=$zs_mark region_active=$zs_region_active"
  REPLY+=" last widget=$zs_last_widget redraw hook=${zs_redraw_hook:-none}"
  REPLY+=" | state #$zs_seq, prompt lines $lines,"
  REPLY+=" ^C resent $ZS_RESET_RESENT, ^T resent $ZS_DUMP_RESENT"
  [[ -n $zs_diag ]] && REPLY+=$'\n'"      $zs_diag"
}
