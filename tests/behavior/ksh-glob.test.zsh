# With ksh_glob set (as a user's config may have it), *( starts ksh's
# "zero or more": zvm's patterns must not end up as one (#578)

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  zs_start 'setopt ksh_glob' 'ZVM_PACKS=(split)'
}

test_operators_take_their_motion() {
  zs_reset 'echo foo bar' 0 n
  zs_keys 'cc'
  assert_eq "$zs_buffer" '' 'cc'
  assert_eq "$zs_mode" i 'cc enters insert mode'
  zs_reset 'echo foo bar' 0 n
  zs_keys 'dw'
  assert_eq "$zs_buffer" 'foo bar' 'dw'
  zs_reset 'echo foo bar' 0 n
  zs_keys 'ceX<Esc>'
  assert_eq "$zs_buffer" 'X foo bar' 'ce'
  zs_reset 'echo foo bar' 0 n
  zs_keys 'd<Esc>'
  assert_eq "$zs_buffer" 'echo foo bar' 'Esc still cancels an operator'
}

test_split_joins_lines_ending_in_an_operator() {
  zs_reset 'a | b && c' 0 n
  zs_keys 'gS'
  assert_eq "$zs_buffer" $'a |\n  b &&\n  c' 'split'
  zs_keys 'gS'
  assert_eq "$zs_buffer" 'a | b && c' 'joined back'
}
