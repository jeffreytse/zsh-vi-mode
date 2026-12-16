# End to end inside Vim's :terminal, itself in tmux. Vim keeps the cursor
# shape of its terminal to itself (only GUI Vim shows it), so a timer in
# Vim writes term_getcursor()'s shape to a file for the test to read.
# zsh-vi-mode sends cursor shapes in Vim 9.0 and later (VIM_TERMINAL).

source $ZT_ROOT/tests/lib/tmux.zsh

typeset -g VT_DIR=

setup_file() {
  require_cmd vim || return 1
  # "VIM - Vi IMproved 9.1 (...)"
  local v=${${(s: :)${${(f)"$(vim --version)"}[1]}}[5]}
  [[ $v == <->.<-> ]] && (( ${v%%.*} >= 9 )) ||
    { skip "needs Vim 9.0 or later (found ${v:-none})"; return 1 }
  VT_DIR=$(mktemp -d "${TMPDIR:-/tmp}/zvm-vim.XXXXXX") || return 1
  TM_SHAPE_FILE=$VT_DIR/shape
  local timer="call timer_start(20, {-> writefile([term_getcursor(bufnr('%'))[2].shape], '$TM_SHAPE_FILE')}, {'repeat': -1})"
  # (with -u NONE Vim holds Esc for 'timeoutlen', a second, before
  # passing it on: too close to the time a test waits on a busy machine)
  TM_WRAP="vim -Nu NONE -i NONE -c 'set ttimeout ttimeoutlen=10' -c 'terminal ++curwin %s' -c ${(q)timer}"
  tm_start
}

teardown_file() {
  tm_stop
  TM_WRAP= TM_SHAPE_FILE=
  [[ -n $VT_DIR ]] && command rm -rf -- $VT_DIR
}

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
  tm_wait $'\nhello world' || return
  tm_screen
  assert_not_contains "$REPLY" ' q' "no cursor sequence shown as text"
}
