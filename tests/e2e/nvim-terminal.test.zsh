# End to end inside Neovim's :terminal, itself in tmux. Since Neovim 0.11
# the terminal uses the real cursor, so the cursor shape zsh-vi-mode sends
# reaches tmux (#198). Uses the pinned Neovim (tests/vim/nvim.lock).

source $ZT_ROOT/tests/lib/tmux.zsh
source $ZT_ROOT/tests/lib/deps.zsh

setup_file() {
  zt_nvim || { skip "Neovim not available (offline?)"; return 1 }
  TM_WRAP="${(q)REPLY} --clean -n -i NONE -c 'terminal %s' -c startinsert"
  tm_start
}

teardown_file() {
  tm_stop
  TM_WRAP=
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
