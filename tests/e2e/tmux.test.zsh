# End to end in a real terminal (tmux): what the user actually sees.

source $ZT_ROOT/tests/lib/tmux.zsh

setup_file() {
  tm_start 'ZVM_VI_HIGHLIGHT_BACKGROUND=red'
}

teardown_file() {
  tm_stop
}

# Start each test on an empty insert-mode line
setup() {
  [[ -n $TM_SOCK ]] || return
  tm_keys C-c
  tm_keys C-l
  tm_pause 20
}

test_cursor_shape_follows_mode() {
  tm_wait_shape bar || return
  tm_keys Escape
  tm_wait_shape block || return
  tm_text 'i'
  tm_wait_shape bar
}

test_operator_pending_cursor() {
  tm_text 'abc def'
  tm_keys Escape
  tm_text '0d'
  tm_wait_shape underline || return
  tm_text 'w'
  tm_wait_shape block || return
  tm_wait '$ def'
}

test_edit_and_run_a_command() {
  tm_text 'echo helo wrld'
  tm_keys Escape
  tm_text 'bbcwhello'
  tm_keys Escape
  tm_text 'wcwworld'
  tm_keys Enter
  tm_wait $'\nhello world'
}

test_visual_selection_is_coloured() {
  tm_text 'abcdef'
  tm_keys Escape
  tm_text '0vll'
  tm_pause 30
  tm_screen -e
  # red background (41) on "abc", then back to normal before "def"
  assert_match "$REPLY" $'*\e\\[*41m*abc\e\\[*def*' "abc highlighted"
  tm_keys Escape
}

test_prompt_survives_mode_switches() {
  # A two-line prompt must not be eaten or duplicated by reset-prompt
  tm_text "PS1=\$'top-line\\n\$ '"
  tm_keys Enter
  tm_keys C-l
  tm_pause 30
  local i
  for i in 1 2 3; do
    tm_keys Escape
    tm_text 'i'
  done
  tm_text 'echo done'
  tm_keys Escape
  tm_pause 30
  tm_screen
  local lines=(${(f)REPLY})
  assert_eq "${lines[1]}" 'top-line' "first prompt line kept"
  assert_eq "${lines[2]}" '$ echo done' "second prompt line with the buffer"
  local -a tops=(${(M)lines:#top-line})
  assert_eq $#tops 1 "prompt drawn once"
  tm_keys Enter
  tm_text "PS1='\$ '"
  tm_keys Enter
}

test_command_output_after_normal_mode_enter() {
  tm_text 'print -r -- one'
  tm_keys Escape
  tm_keys Enter
  tm_wait $'\none' || return
  # the new line starts in insert mode
  tm_wait_shape bar
}
