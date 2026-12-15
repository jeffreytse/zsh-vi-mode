# Letters outside ASCII (æ ø å), typed and edited under a locale of their
# own, as a Norwegian or Swedish keyboard user has it: no error from a
# regular expression (#222), and the edits as in Vim

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  zs_start 'export LANG=en_US.UTF-8 LC_ALL=sv_SE.UTF-8' \
    'exec 2>>$ZT_DIR/stderr'
}

teardown_file() {
  zs_stop
}

test_typed_without_errors() {
  zs_reset '' 0 i
  zs_keys 'echo æøå ÆØÅ'
  assert_eq "$zs_buffer" 'echo æøå ÆØÅ'
  zs_keys '<Esc>bcwnei<Esc>.'
  assert_eq "$zs_buffer" 'echo æøå nenei' "cw, then . repeats it"
  zs_reset 'blåbær øl' 0 n
  zs_keys 'A ålesund<Esc>0.'
  assert_eq "$zs_buffer" 'blåbær øl ålesund ålesund' "A, then . repeats it"
  assert_eq "$(<$ZS_DIR/stderr)" '' "no errors"
}

test_edits() {
  zs_reset 'blåbær øl' 0 n
  zs_keys 'fæx~wrØ'
  assert_eq "$zs_buffer" 'blåbR Øl' "f, x, ~ and r"
  zs_reset 'blåbær øl' 0 n
  zs_keys 'ysiw"wdiw'
  assert_eq "$zs_buffer" '"" øl' "a word of these letters, for ys and diw"
  zs_reset 'blåbær øl' 0 n
  zs_keys 'veU'
  assert_eq "$zs_buffer" 'BLÅBÆR øl' "U in visual mode"
  zs_reset 'blåbær øl' 0 n
  zs_keys ':s/ø/o/g<CR>'
  assert_eq "$zs_buffer" 'blåbær ol' ":s"
  assert_eq "$(<$ZS_DIR/stderr)" '' "no errors"
}
