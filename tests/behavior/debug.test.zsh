# ZVM_DEBUG: the key trace (keys, widget, owner, mode, time), the
# extensions set up, zvm_debug_log for extensions, and nothing when off.

source $ZT_ROOT/tests/lib/session.zsh

teardown() {
  zs_stop
}

# The debug log of the session
log() {
  REPLY=
  [[ -f $ZS_DIR/debug.log ]] && REPLY=$(<$ZS_DIR/debug.log)
}

test_debug_logs_keys_and_widgets() {
  zs_start 'ZVM_DEBUG=true' 'ZVM_DEBUG_FILE=$ZT_DIR/debug.log' || return
  zs_reset 'abc def' 0 i
  zs_keys '<Esc>0w'
  log
  assert_contains "$REPLY" " [n] vicmd 'w' -> zvm_vi_forward_word (zvm)" "a key of normal mode"
  assert_match "$REPLY" "*<->:<->:<->.<-> <-> ?n? vicmd 'w'*" "with the time and PID"
  if [[ $ZVM_TEST_ENGINE != zle ]]; then
    assert_match "$REPLY" "*viins '^?' -> zvm_default_handler (zvm) <->.<->ms*" \
      "the handler's keys, with the time they took"
  fi
  assert_eq "$zs_cursor" 4 "and it ran"
}

test_debug_names_the_owner() {
  zs_start 'ZVM_DEBUG=true' 'ZVM_DEBUG_FILE=$ZT_DIR/debug.log' \
    'my_w() { BUFFER=mine; zvm_debug_log "my_w ran" }' \
    'my_setup() { zvm_define_widget my_w; zvm_bindkey vicmd gM my_w; }' \
    'ZVM_EXTENSIONS+=("mine 1.0.0 my_setup")' || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gM'
  assert_eq "$zs_buffer" mine
  log
  assert_contains "$REPLY" "extension mine: ok, set up in" "the setup"
  assert_contains "$REPLY" "vicmd 'gM' -> my_w (mine)" "the owner"
  assert_contains "$REPLY" "[n] my_w ran" "zvm_debug_log"
}

test_no_log_without_debug() {
  zs_start 'ZVM_DEBUG_FILE=$ZT_DIR/debug.log' \
    'my_w() { zvm_debug_log "my_w ran" }; zle -N my_w' || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>0w'
  zs_eval 'my_w'
  assert_false test -e $ZS_DIR/debug.log
}
