# Surround keys under another prefix than s, with ZVM_VI_SURROUND_PREFIX
# (#256): gsa, gsd and gsr, which leave s to substitute as in Vim

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  zs_start 'ZVM_VI_SURROUND_BINDKEY=s-prefix' 'ZVM_VI_SURROUND_PREFIX=gs'
}

test_gsa_with_motion() {
  zs_reset 'foo bar' 4 n
  zs_keys 'gsaiw)'
  assert_eq "$zs_buffer" 'foo (bar)'
  assert_eq "$zs_mode" n
}

test_gsa_in_visual_mode() {
  zs_reset 'foo bar' 0 n
  zs_keys 'viwgsa"'
  assert_eq "$zs_buffer" '"foo" bar'
  assert_eq "$zs_mode" n
}

test_gsd() {
  zs_reset 'x "foo" y' 4 n
  zs_keys 'gsd"'
  assert_eq "$zs_buffer" 'x foo y'
}

test_gsr() {
  zs_reset 'f(a b)' 3 n
  zs_keys 'gsr(]'
  assert_eq "$zs_buffer" 'f[a b]'
}

test_s_substitutes_and_sa_is_not_surround() {
  zs_reset 'abc' 1 n
  zs_keys 'sX<Esc>'
  assert_eq "$zs_buffer" 'aXc' "s substitutes"
  zs_reset 'abc' 0 n
  zs_keys 'sa<Esc>'
  assert_eq "$zs_buffer" 'abc' "sa substitutes a with a"
}
