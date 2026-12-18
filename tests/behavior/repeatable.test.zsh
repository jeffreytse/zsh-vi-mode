# Widgets of your own that . repeats (zvm_repeatable)

source $ZT_ROOT/tests/lib/session.zsh

WIDGETS='# gA: uppercase the character(s) under the cursor and move on
function up_char() {
  zvm_repeatable
  local -i n=${NUMERIC:-1}
  BUFFER=${BUFFER:0:$CURSOR}${(U)BUFFER:$CURSOR:$n}${BUFFER:$CURSOR+$n}
  (( CURSOR += n ))
}
# gS<char>: put <char> around the character under the cursor
function wrap_char() {
  local c; read -k 1 c
  zvm_repeatable "gS$c"
  BUFFER=${BUFFER:0:$CURSOR}$c${BUFFER:$CURSOR:1}$c${BUFFER:$CURSOR+1}
  (( CURSOR += 3 ))
}
# gX in visual mode: put the selection in brackets
function bracket_sel() {
  zvm_repeatable
  local -i a=$MARK b=$CURSOR; (( a > b )) && a=$CURSOR b=$MARK
  BUFFER=${BUFFER:0:$a}[${BUFFER:$a:$((b-a+1))}]${BUFFER:$b+1}
  zvm_exit_visual_mode false
  CURSOR=$a
}
# gP: as gA, without zvm_repeatable
function plain() {
  BUFFER=${BUFFER:0:$CURSOR}${(U)BUFFER:$CURSOR:1}${BUFFER:$CURSOR+1}
  (( CURSOR++ ))
}
function zvm_after_lazy_keybindings() {
  zvm_define_widget up_char; zvm_bindkey vicmd gA up_char
  zvm_define_widget wrap_char; zvm_bindkey vicmd gS wrap_char
  zvm_define_widget bracket_sel; zvm_bindkey visual gX bracket_sel
  zvm_define_widget plain; zvm_bindkey vicmd gP plain
}'

setup_file() { zs_start "$WIDGETS"; }
teardown_file() { zs_stop; }

test_dot_repeats_the_widget() {
  zs_reset 'abcdef' 0 n
  zs_keys 'gA.'
  assert_eq "$zs_buffer:$zs_cursor" 'ABcdef:2'
  zs_keys 'u'
  assert_eq "$zs_buffer" 'Abcdef' "u undoes the repeat alone"
}

test_with_its_count() {
  zs_reset 'abcdefgh' 0 n
  zs_keys '2gA.'
  assert_eq "$zs_buffer" 'ABCDefgh' "the count again"
  zs_reset 'abcdefgh' 0 n
  zs_keys '2gA3.'
  assert_eq "$zs_buffer" 'ABCDEfgh' "or the count given to ."
}

test_with_the_keys_it_read() {
  zs_reset 'abcdef' 0 n
  zs_keys 'gS*.'
  assert_eq "$zs_buffer" '*a**b*cdef'
}

test_in_visual_mode_with_the_selection() {
  zs_reset 'ab cd ef' 0 n
  zs_keys 'vlgX'
  assert_eq "$zs_buffer:$zs_mode" '[ab] cd ef:n'
  zs_keys '5l.'
  assert_eq "$zs_buffer" '[ab] [cd] ef' "as wide as the selection"
}

test_a_widget_without_it_leaves_the_last_change() {
  zs_reset 'abcdef' 0 n
  zs_keys 'xgP.'
  assert_eq "$zs_buffer" 'Bdef' ". repeats x"
}

test_not_in_insert_mode() {
  zs_reset 'abc' 3 i
  zs_eval 'BUFFER=$(zvm_repeatable gA; print $?)'
  assert_eq "$zs_buffer" 1 "it records nothing there"
}
