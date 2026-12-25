# The label pack: \s and two characters jump to a place with them, through
# a label when there are several.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() { zs_start 'ZVM_PACKS=(label)'; }
teardown_file() { zs_stop; }

test_one_place() {
  zs_reset 'git push origin main' 0 n
  zs_keys '<bslash>sma'
  assert_eq "$zs_cursor" 16 'at once, with one place only'
  zs_keys '<bslash>spu'
  assert_eq "$zs_cursor" 4 'backward too'
}

test_labels_nearest_first() {
  zs_reset 'ab ab ab ab ab' 6 n
  zs_keys '<bslash>saba'
  assert_eq "$zs_cursor" 3 'a: the nearest, before on a tie'
  zs_reset 'ab ab ab ab ab' 6 n
  zs_keys '<bslash>sabs'
  assert_eq "$zs_cursor" 9 's: the nearest after'
  zs_reset 'ab ab ab ab ab' 6 n
  zs_keys '<bslash>sabf'
  assert_eq "$zs_cursor" 12 'f: the fourth nearest'
  assert_eq "$zs_buffer" 'ab ab ab ab ab' 'the line put back'
}

test_nowhere() {
  zs_reset 'ab ab ab' 0 n
  zs_keys '<bslash>sab<Esc>'
  assert_eq "$zs_cursor" 0 'Esc on the labels'
  assert_eq "$zs_buffer" 'ab ab ab'
  zs_keys '<bslash>sabz'
  assert_eq "$zs_cursor" 0 'not a label'
  zs_keys '<bslash>s<Esc>'
  assert_eq "$zs_cursor" 0 'Esc on the characters'
  zs_keys '<bslash>sxy'
  assert_eq "$zs_cursor" 0 'no place'
  assert_eq "$zs_buffer" 'ab ab ab'
}

test_operators_and_visual() {
  zs_reset 'echo one two three' 0 n
  zs_keys 'd<bslash>sth'
  assert_eq "$zs_buffer" 'three' 'd\s: up to it, without it'
  zs_reset 'echo one two three' 5 n
  zs_keys 'v<bslash>stwd'
  assert_eq "$zs_buffer" 'echo wo three' 'v\s: the selection to it'
}

test_undo_keeps_to_the_edits() {
  zs_reset 'ab ab ab' 0 n
  zs_keys 'x<bslash>sabs'
  assert_eq "$zs_buffer" 'b ab ab' 'x, then a jump through a label'
  zs_keys 'u'
  assert_eq "$zs_buffer" 'ab ab ab' 'u undoes the x, not the labels'
}

test_another_leader_and_labels() {
  zs_start 'ZVM_LEADER=,' 'ZVM_LABEL_KEYS=jk' 'ZVM_PACKS=(label)' || return
  zs_reset 'ab ab ab' 0 n
  zs_keys ',sabk'
  assert_eq "$zs_cursor" 6 ',s and the second label, k'
}

test_labels_shown_over_the_places() {
  zs_reset 'xb ab ab' 0 n
  zs_keys '<bslash>sab'
  assert_contains "$ZS_OUT" 'label: a' 'the characters typed'
  assert_contains "$ZS_OUT" $'xb \e[1m\e[30m\e[43ma' 'a over the nearest'
  assert_contains "$ZS_OUT" $'b \e[1m\e[30m\e[43ms' 's over the next'
  zs_keys '<Esc>'
  assert_eq "$zs_buffer" 'xb ab ab' 'then the line put back'
}
