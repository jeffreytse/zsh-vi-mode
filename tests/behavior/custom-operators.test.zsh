# Operators defined with zvm_define_operator (the keys and ranges they
# take are checked against Vim's g@ in tests/vim/custom-operators.cases)

source $ZT_ROOT/tests/lib/session.zsh

# gr shows what its function gets; gR uppercases the text
OPS='op_show() {
  print -r -- "$ZVM_OP_KEYS $ZVM_OP_TYPE $ZVM_OP_START $ZVM_OP_END ${ZVM_OP_BLOCK[*]} $CURSOR" > $ZT_DIR/op
}
op_upper() {
  BUFFER=${BUFFER:0:$ZVM_OP_START}${(U)BUFFER:$ZVM_OP_START:$((ZVM_OP_END-ZVM_OP_START))}${BUFFER:$ZVM_OP_END}
}'

setup_file() {
  # (defined after zsh-vi-mode is sourced, before it starts)
  ZS_POST_SETUP=("$OPS" 'zvm_define_operator gr op_show' 'zvm_define_operator gR op_upper')
  zs_start
  ZS_POST_SETUP=()
}
teardown_file() { zs_stop; }

op() { REPLY=$(<$ZS_DIR/op); }

test_the_function_gets_the_range() {
  zs_reset 'echo foo bar' 5 n
  zs_keys 'grw'
  op
  assert_eq "$REPLY" 'gr char 5 9  5' "a motion: from the cursor, the end excluded"
  zs_reset 'echo foo bar' 6 n
  zs_keys 'griw'
  op
  assert_eq "$REPLY" 'gr char 5 8  5' "a text object"
  zs_reset $'ab\ncd\nef' 4 n
  zs_keys 'grk'
  op
  assert_eq "$REPLY" 'gr line 0 5  0' "lines, without the last newline"
  zs_reset $'abc\ndef\nghi' 1 n
  zs_keys '<C-v>jlgr'
  op
  assert_eq "$REPLY" 'gr block 1 7 1 3 5 7 1' "a block: its start and end on each line"
  assert_eq "$zs_mode" n "back in normal mode"
}

test_it_changes_the_buffer_and_undoes_in_one_step() {
  zs_reset 'echo foo bar' 0 n
  zs_keys 'gR$'
  assert_eq "$zs_buffer:$zs_cursor" 'ECHO FOO BAR:0'
  zs_keys 'u'
  assert_eq "$zs_buffer" 'echo foo bar' "one u"
  zs_keys 'gRRw.'
  assert_eq "$zs_buffer" 'ECHO FOO BAR' "gRR, then . on the next word"
}

test_esc_cancels_it() {
  zs_reset 'echo foo bar' 5 n
  zs_keys 'gR<Esc>x'
  assert_eq "$zs_buffer:$zs_mode" 'echo oo bar:n'
}

test_defined_once_zsh_vi_mode_has_started() {
  zs_eval 'op_lower() { BUFFER=${(L)BUFFER} }; zvm_define_operator gL op_lower'
  zs_reset 'ECHO FOO' 0 n
  zs_keys 'gLw'
  assert_eq "$zs_buffer" 'echo foo'
  zs_reset 'ECHO FOO' 0 n
  zs_keys 'vgL'
  assert_eq "$zs_buffer:$zs_mode" 'echo foo:n' "and in visual mode"
}

test_defined_by_an_extension() {
  zs_stop
  zs_start "$OPS" 'my_setup() { zvm_define_operator gR op_upper; }' \
    'ZVM_EXTENSIONS+=("mine 1.0.0 my_setup")' || return
  zs_reset 'echo foo' 0 n
  zs_keys 'gRw'
  assert_eq "$zs_buffer" 'ECHO foo'
  zs_eval 'BUFFER=$(zvm_whence vicmd gR)'
  assert_contains "$zs_buffer" 'mine' "zvm_whence names the extension"
  zs_stop
  setup_file
}

test_usage_errors() {
  zs_eval '{ zvm_define_operator; print $?; zvm_define_operator gx; print $?
    zvm_define_operator 2x op_upper; print $? } > $ZT_DIR/out 2>/dev/null'
  assert_eq "$(<$ZS_DIR/out)" $'2\n2\n2' "no keys or function, or keys starting with a count"
}

test_a_missing_function() {
  zs_eval 'zvm_define_operator gN no_such_function'
  zs_reset 'abc' 0 n
  zs_keys 'gNw'
  assert_eq "$zs_buffer:$zs_mode" 'abc:n'
  assert_contains "$ZS_OUT" 'no function no_such_function'
}
