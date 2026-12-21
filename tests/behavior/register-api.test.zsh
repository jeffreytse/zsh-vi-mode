# The register API for widgets and extensions: zvm_register_get,
# zvm_register_set and zvm_register_name

source $ZT_ROOT/tests/lib/session.zsh

WIDGETS='# gG: show the register named for it (or ") and its text and kind
function show_reg() {
  zvm_repeatable
  zvm_register_name
  local name=$REPLY
  zvm_register_get $name
  print -r -- "$name|$REPLY|${reply[1]}" > $ZT_DIR/reg
}
# gr{motion}: replace the text with the register named for it
function replace_op() {
  zvm_register_name
  zvm_register_get $REPLY
  BUFFER=${BUFFER:0:$ZVM_OP_START}$REPLY${BUFFER:$ZVM_OP_END}
}
function zvm_after_lazy_keybindings() {
  zvm_define_widget show_reg; zvm_bindkey vicmd gG show_reg
}'

setup_file() {
  ZS_POST_SETUP=('zvm_define_operator gr replace_op')
  zs_start "$WIDGETS"
  ZS_POST_SETUP=()
}
teardown_file() { zs_stop; }

get() {
  zs_eval "zvm_register_get ${(q)1}; print -r -- \"\$REPLY|\${reply[1]}\" > \$ZT_DIR/out"
  REPLY=$(<$ZS_DIR/out)
}

test_get_what_was_yanked() {
  zs_reset $'abc\ndef' 0 n
  zs_keys 'yy'
  get '"'
  assert_eq "$REPLY" 'abc|line' "the unnamed register: a line, without its newline"
  get 0
  assert_eq "$REPLY" 'abc|line' "register 0"
  zs_keys '"ayiw'
  get a
  assert_eq "$REPLY" 'abc|char' "a named register"
  get A
  assert_eq "$REPLY" 'abc|char' "A is a"
  get _
  assert_eq "$REPLY" '|char' "_ is always empty"
}

test_set_then_put() {
  zs_reset 'xy' 0 n
  zs_eval 'zvm_register_set a "Q"'
  zs_keys '"ap'
  assert_eq "$zs_buffer" 'xQy' "characters"
  zs_reset 'xy' 0 n
  zs_eval 'zvm_register_set b "one" line'
  zs_keys '"bp'
  assert_eq "$zs_buffer" $'xy\none' "a line, put below"
  zs_reset 'xy' 0 n
  zs_eval 'zvm_register_set \" "U"'
  zs_keys 'p'
  assert_eq "$zs_buffer" 'xUy' "the unnamed register"
}

test_set_appends_with_an_uppercase_name() {
  zs_eval 'zvm_register_set c "ab"; zvm_register_set C "cd"'
  get c
  assert_eq "$REPLY" 'abcd|char'
  zs_eval 'zvm_register_set C "ef" line'
  get c
  assert_eq "$REPLY" $'abcd\nef|line' "lines appended to characters give lines"
  zs_eval 'zvm_register_set _ "gone"'
  get '"'
  local r=$REPLY
  assert_eq "${r/gone/X}" "$r" "_ drops it"
}

test_usage_errors() {
  zs_eval '{ zvm_register_get; print $?; zvm_register_get "%"; print $?
    zvm_register_set a; print $?; zvm_register_set a x block; print $?
    zvm_register_set "%" x; print $? } > $ZT_DIR/out 2>/dev/null'
  assert_eq "$(<$ZS_DIR/out)" $'2\n2\n2\n2\n2'
}

test_the_register_named_for_a_widget() {
  zs_reset 'abc' 0 n
  zs_eval 'zvm_register_set d "dee"'
  zs_keys '"dgG'
  assert_eq "$(<$ZS_DIR/reg)" 'd|dee|char' '"d before it'
  zs_keys 'gG'
  assert_eq "${$(<$ZS_DIR/reg)%%|*}" '"' "none named: the unnamed one"
  zs_keys '"dgG'
  print -n > $ZS_DIR/reg
  zs_keys '.'
  assert_eq "$(<$ZS_DIR/reg)" 'd|dee|char' ". repeats it with the register"
}

test_the_register_named_for_an_operator() {
  zs_reset 'echo foo bar' 5 n
  zs_eval 'zvm_register_set e "XY"'
  zs_keys '"egriw'
  assert_eq "$zs_buffer" 'echo XY bar' "replace with register e"
  zs_keys 'w.'
  assert_eq "$zs_buffer" 'echo XY XY' ". with it too"
}

# --- the expression register (=), with ZVM_EXPRESSION_FUNC -------------

test_the_expression_register() {
  zs_reset 'echo ' 4 n
  zs_keys '"=x<CR>p'
  assert_eq "$zs_buffer" 'echo ' "no function: nothing (and Enter doesn't run the line)"
  zs_eval 'ZVM_EXPRESSION_FUNC=test_expr
test_expr() { [[ $1 == ok* ]] || { REPLY="bad: $1"; return 1; }; REPLY="<${1#ok}>"; }'
  zs_reset 'echo ' 4 n
  zs_mark
  zs_type '"=ok'
  assert_contains "$ZS_OUT" '=ok_' "read below the line, as : is"
  zs_keys '1<CR>p'
  assert_eq "$zs_buffer" 'echo <1>' "its value, for p"
  zs_keys '"=<CR>P'
  assert_eq "$zs_buffer" 'echo <1<1>>' "Enter on nothing: the last one again"
  zs_keys '"=no<CR>p'
  assert_eq "$zs_buffer" 'echo <1<1>>' "it failed: nothing"
  zs_keys '"=ok2<Esc>p'
  assert_eq "$zs_buffer" 'echo <1<1>>' "Esc cancels"
  zs_reset 'echo ' 4 n
  zs_keys '"=ok5<CR>2p.'
  assert_eq "$zs_buffer" 'echo <5><5><5><5>' ". works it out again, as Vim's"
  zs_reset 'a foo b' 2 n
  zs_keys 'viw"=ok3<CR>p'
  assert_eq "$zs_buffer" 'a <3> b' "in visual mode"
  zs_reset 'x' 0 n
  zs_keys ':s/x/<C-r>=ok4<CR>/<CR>'
  assert_eq "$zs_buffer" '<4>' "<C-r>= on the : line"
  zs_eval 'ZVM_EXPRESSION_FUNC='
}
