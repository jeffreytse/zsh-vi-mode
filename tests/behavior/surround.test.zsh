# Surround with ZVM_VI_SURROUND_BINDKEY=s-prefix (sa, sd, sr), which has
# no Vim counterpart, so the expectations are written here. The classic
# keys (ys, cs, ds, S) are checked against vim-surround in
# tests/vim/surround.cases.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  zs_start 'ZVM_VI_SURROUND_BINDKEY=s-prefix'
}

test_sa_with_motion() {
  zs_reset 'foo bar' 4 n
  zs_keys 'saiw)'
  assert_eq "$zs_buffer" 'foo (bar)'
  assert_eq "$zs_cursor" 4
  assert_eq "$zs_mode" n
}

test_sa_in_visual_mode() {
  zs_reset 'foo bar' 0 n
  zs_keys 'viwsa"'
  assert_eq "$zs_buffer" '"foo" bar'
  assert_eq "$zs_mode" n
}

test_sd() {
  zs_reset 'x "foo" y' 4 n
  zs_keys 'sd"'
  assert_eq "$zs_buffer" 'x foo y'
  assert_eq "$zs_cursor" 2
}

test_sr() {
  zs_reset 'f(a b)' 3 n
  zs_keys 'sr(]'
  assert_eq "$zs_buffer" 'f[a b]'
}

test_s_alone_still_substitutes() {
  zs_reset 'abc' 1 n
  zs_keys 'sX<Esc>'
  assert_eq "$zs_buffer" 'aXc'
}

test_escape_cancels() {
  zs_reset 'x "foo" y' 4 n
  zs_keys 'sr"<Esc>'
  assert_eq "$zs_buffer" 'x "foo" y'
  assert_eq "$zs_mode" n
  zs_keys 'sa<Esc>'
  assert_eq "$zs_buffer" 'x "foo" y'
}

test_tag_name_shown_while_typing() {
  zs_reset 'foo' 0 n
  zs_mark
  zs_type 'saiwtem'
  zs_wait_output '<em' 2
  zs_type '<CR>'
  zs_dump
  assert_eq "$zs_buffer" '<em>foo</em>'
}
