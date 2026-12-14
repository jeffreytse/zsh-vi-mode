# The README's alt-. example (insert the last word of history, #287)
# works as written, in insert and normal mode, and cycles back through
# earlier commands when pressed again.

source $ZT_ROOT/tests/lib/session.zsh

teardown() {
  zs_stop
}

raw() {
  zs_send "$1"
  zs_settle
  zs_dump
}

test_readme_alt_dot_example() {
  local code=${${"$(<$ZT_ROOT/README.md)"#*"<!-- #region history -->"}%%"<!-- #endregion history -->"*}
  code=${${code#*'```zsh'}%%'```'*}
  zs_start 'print -s echo a1' 'print -s echo b2' "$code" || return
  zs_reset 'ls ' 3 i
  raw $'\e.'
  assert_eq "$zs_buffer" 'ls b2'
  assert_eq "$zs_mode" i
  raw $'\e.'
  assert_eq "$zs_buffer" 'ls a1' "pressed again: an earlier command's"
  zs_reset 'ls x' 3 n
  raw $'\e.'
  assert_eq "$zs_buffer" 'ls xb2' "normal mode: after the cursor"
  assert_eq "$zs_mode" n
}
