# / ? n N in normal mode: the history by default (zsh's vi mode), the
# buffer (all its lines) with ZVM_VI_SEARCH_IN_BUFFER (#141; the moves
# themselves are checked against Neovim in
# tests/vim/search-in-buffer.cases).

source $ZT_ROOT/tests/lib/session.zsh

teardown_file() {
  zs_stop
}

test_slash_searches_the_history_by_default() {
  zs_start || return
  zs_eval 'print -s "echo from history"'
  zs_reset '' 0 n
  zs_keys '/from<CR>'
  assert_eq "$zs_buffer" 'echo from history' "/ found the history line"
}

test_slash_searches_the_buffer_with_the_option() {
  zs_start 'ZVM_VI_SEARCH_IN_BUFFER=true' || return
  zs_eval 'print -s "echo from history"'
  zs_reset 'echo foo from bar' 0 n
  zs_keys '/from<CR>'
  assert_eq "$zs_buffer" 'echo foo from bar' "the line is kept"
  assert_eq "$zs_cursor" 9 "on the match"
  assert_eq "$zs_mode" n
}

test_the_pattern_shows_while_typed() {
  zs_start 'ZVM_VI_SEARCH_IN_BUFFER=true' || return
  zs_reset 'echo foo bar' 0 n
  zs_mark
  zs_type '/ba'
  zs_wait_output '/ba' || return
  zs_keys '<CR>'
  assert_eq "$zs_cursor" 9
}

test_the_pattern_of_an_operator_shows_while_typed() {
  zs_start || return
  zs_reset 'echo foo bar' 0 n
  zs_mark
  zs_type 'd/ba'
  zs_wait_output '/ba' || return
  zs_keys '<CR>'
  assert_eq "$zs_buffer" 'bar'
}
