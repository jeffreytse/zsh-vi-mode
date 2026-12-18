# The line hooks for extensions: line_init (a new line), line_change (its
# text changed) and line_finish (it was accepted)

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  ZS_DUMP_VARS=(ev_log)
  zs_start 'ev_log=()' \
    'zvm_line_init_commands+=('"'"'ev_log+=("init:$BUFFER")'"'"')' \
    'zvm_line_change_commands+=('"'"'ev_log+=("change:$BUFFER")'"'"')' \
    'function zvm_line_finish() { ev_log+=("finish:$BUFFER"); }'
}
teardown_file() { zs_stop; }

clear_log() { zs_eval 'ev_log=()'; }

test_change_runs_for_each_change_of_the_text() {
  zs_reset '' 0 i
  clear_log
  zs_keys 'ab'
  assert_eq "${zs_v[ev_log]}" 'change:a change:ab'
  clear_log
  zs_keys '<Esc>hl0'
  assert_eq "${zs_v[ev_log]}" '' "not for the cursor moving, or the mode"
  zs_keys 'x'
  assert_eq "${zs_v[ev_log]}" 'change:b'
}

test_change_not_again_for_what_a_hook_changes() {
  zs_reset '' 0 i
  zs_eval 'zvm_line_change_commands+=('"'"'[[ $BUFFER == *! ]] || BUFFER+=!'"'"')'
  clear_log
  zs_keys 'a'
  zs_eval 'zvm_line_change_commands[-1]=()'
  assert_eq "$zs_buffer" 'a!'
  assert_eq "${zs_v[ev_log]}" 'change:a' "the hook ran once"
}

test_finish_then_init_when_accepted() {
  zs_reset 'echo hi' 7 i
  clear_log
  zs_send $'\r'
  zs_sleep 0.3
  zs_dump
  assert_eq "${zs_v[ev_log]}" 'finish:echo hi init:'
}

test_init_but_no_finish_on_ctrl_c() {
  zs_reset 'echo hi' 7 i
  clear_log
  zs_send $'\x03'
  zs_sleep 0.3
  zs_dump
  assert_eq "${zs_v[ev_log]}" 'init:'
}
