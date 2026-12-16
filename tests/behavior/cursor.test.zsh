# Cursor shape sequences written to the terminal as the mode changes.

source $ZT_ROOT/tests/lib/session.zsh

BLOCK=$'\e[2 q' UNDERLINE=$'\e[4 q' BEAM=$'\e[6 q' DEFAULT=$'\e[0 q'

setup_file() {
  ZS_TERM=xterm-256color
  zs_start
}

test_normal_mode_gets_block() {
  zs_reset 'abc' 0 i
  zs_mark
  zs_keys '<Esc>'
  assert_contains "$ZS_OUT" "$BLOCK"
}

test_insert_mode_gets_beam() {
  zs_reset 'abc' 0 n
  zs_mark
  zs_keys 'i'
  assert_contains "$ZS_OUT" "$BEAM"
}

test_visual_mode_gets_block() {
  zs_reset 'abc' 0 n
  zs_mark
  zs_keys 'v'
  assert_contains "$ZS_OUT" "$BLOCK"
}

test_operator_pending_gets_underline() {
  zs_reset 'abc def' 0 n
  zs_mark
  zs_type 'd'
  zs_wait_output "$UNDERLINE"
  zs_mark
  zs_keys 'w'
  assert_eq "$zs_buffer" 'def'
  assert_contains "$ZS_OUT" "$BLOCK" "back to block after the motion"
}

test_cursor_reset_before_running_a_command() {
  # Programs started from the prompt must not inherit the vi cursor
  zs_run 'true'
  assert_contains "$ZS_OUT" "$DEFAULT"
}

test_custom_mode_cursors() {
  zs_stop
  # Configured in zvm_config, as the README shows (the constants exist then)
  zs_start 'zvm_config() {' \
    '  ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BLINKING_UNDERLINE' \
    '  ZVM_NORMAL_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BLOCK' \
    '}' || return
  zs_reset 'abc' 0 i
  zs_mark
  zs_keys '<Esc>'
  assert_contains "$ZS_OUT" $'\e[1 q' "custom normal cursor"
  zs_mark
  zs_keys 'i'
  assert_contains "$ZS_OUT" $'\e[3 q' "custom insert cursor"
  zs_stop
  setup_file
}

check_custom_cursor_colour() {
  zs_stop
  # Shape sequence plus an OSC 12 cursor colour, with one ESC before the
  # OSC: kitty drops it after two (#248)
  zs_start 'zvm_config() {' \
    '  local icur=$(zvm_cursor_style $ZVM_CURSOR_BEAM)' \
    "  ZVM_INSERT_MODE_CURSOR=\$icur'$1]12;red\\a'" \
    '}' || return
  zs_reset 'abc' 0 n
  zs_mark
  zs_keys 'i'
  assert_contains "$ZS_OUT" $'\e[6 q\e]12;red\a' "shape and colour"
  assert_not_contains "$ZS_OUT" $'\e\e]' "one ESC before the OSC"
  zs_run 'true'
  assert_contains "$ZS_OUT" $'\e[0 q\e]112\a' "colour reset before running a command"
  zs_stop
  setup_file
}

test_custom_cursor_colour() {
  # The README recipe
  check_custom_cursor_colour '\e'
}

test_custom_cursor_colour_with_the_old_doubled_esc() {
  # As the README recipe had it until #248
  check_custom_cursor_colour '\e\e'
}

test_disabled() {
  zs_stop
  zs_start 'ZVM_CURSOR_STYLE_ENABLED=false' || return
  zs_reset 'abc' 0 i
  zs_mark
  zs_keys '<Esc>ivl<Esc>'
  assert_not_contains "$ZS_OUT" ' q' "no cursor shape sequences"
  zs_stop
  setup_file
}

test_unknown_terminal_only_resets() {
  zs_stop
  ZS_TERM=dumb-terminal
  zs_start || return
  zs_reset 'abc' 0 i
  zs_mark
  zs_keys '<Esc>i'
  assert_not_contains "$ZS_OUT" "$BLOCK"
  assert_not_contains "$ZS_OUT" "$BEAM"
  zs_stop
  setup_file
}

test_gnu_screen_uses_dcs_passthrough() {
  zs_stop
  ZS_TERM=screen-256color
  ZS_ENV=(STY=1234.pts-0.host)
  zs_start || return
  ZS_ENV=()
  zs_reset 'abc' 0 i
  zs_mark
  zs_keys '<Esc>'
  assert_contains "$ZS_OUT" $'\eP\e[2 q\e\\'
  zs_stop
  setup_file
}

test_cursor_sequence_not_written_by_another_echo() {
  # An echo of the user's or another plugin's (a function, or the echo
  # command): -ne and the escapes came out as text, "-ne \e[6 q" (#297)
  zs_stop
  ZS_TERM=xterm-256color
  zs_start 'echo() { command echo "$@"; }' || return
  zs_reset 'abc' 0 n
  zs_mark
  zs_keys 'i'
  assert_contains "$ZS_OUT" "$BEAM"
  assert_not_contains "$ZS_OUT" '-ne'
  zs_stop
  setup_file
}

# Vim's :terminal exports VIM_TERMINAL (its version, 901 for 9.1) and VIM.
# Before 9.0 it may show the sequence as text ("6 q", #41): skip it there
check_vim_terminal() {
  local expect=$1; shift
  zs_stop
  ZS_TERM=xterm-256color
  ZS_ENV=("$@")
  zs_start || return
  ZS_ENV=()
  zs_reset 'abc' 0 i
  zs_mark
  zs_keys '<Esc>'
  if [[ $expect == sent ]]; then
    assert_contains "$ZS_OUT" "$BLOCK" "cursor shape sent with $*"
  else
    assert_not_contains "$ZS_OUT" "$BLOCK" "no cursor shape with $*"
  fi
  zs_stop
  setup_file
}

test_vim_9_terminal_gets_cursor_shapes() {
  check_vim_terminal sent VIM=/usr/share/vim VIM_TERMINAL=901
}

test_old_vim_terminal_gets_no_cursor_shapes() {
  check_vim_terminal skipped VIM=/usr/share/vim VIM_TERMINAL=802
}

test_shell_started_from_vim_gets_cursor_shapes() {
  # :sh or :! runs the shell in Vim's own terminal: VIM set, no VIM_TERMINAL
  check_vim_terminal sent VIM=/usr/share/vim
}
