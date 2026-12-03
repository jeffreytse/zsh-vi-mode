# System clipboard: yanks and deletes are copied, gp/gP paste from it.
#
# The clipboard is a file in the session directory, so the user's real
# clipboard is never touched.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  zs_start 'ZVM_SYSTEM_CLIPBOARD_ENABLED=true' \
    'ZVM_CLIPBOARD_COPY_CMD="cat > \$ZT_DIR/clip"' \
    'ZVM_CLIPBOARD_PASTE_CMD="cat \$ZT_DIR/clip"'
}

setup() {
  command rm -f $ZS_DIR/clip
}

clip() {
  REPLY=
  [[ -f $ZS_DIR/clip ]] && REPLY=$(<$ZS_DIR/clip; print -n x) && REPLY=${REPLY%x}
}

set_clip() {
  print -rn -- "$1" > $ZS_DIR/clip
}

test_yank_word_is_copied() {
  zs_reset 'foo bar' 0 n
  zs_keys 'yiw'
  clip
  assert_eq "$REPLY" 'foo'
}

test_delete_is_copied() {
  zs_reset 'foo bar' 0 n
  zs_keys 'dw'
  clip
  assert_eq "$REPLY" 'foo '
  assert_eq "$zs_buffer" 'bar'
}

test_yank_line_is_copied() {
  zs_reset 'foo bar' 2 n
  zs_keys 'yy'
  clip
  assert_eq "$REPLY" $'foo bar\n'
}

test_visual_yank_is_copied() {
  zs_reset 'foo bar' 4 n
  zs_keys 'vly'
  clip
  assert_eq "$REPLY" 'ba'
}

test_x_is_copied() {
  zs_reset 'abc' 1 n
  zs_keys 'x'
  clip
  assert_eq "$REPLY" 'b'
}

test_D_is_copied() {
  zs_reset 'foo bar' 4 n
  zs_keys 'D'
  clip
  assert_eq "$REPLY" 'bar'
}

test_x_with_count_is_copied() {
  zs_reset 'abcdef' 1 n
  zs_keys '3x'
  clip
  assert_eq "$REPLY" 'bcd'
  assert_eq "$zs_buffer" 'aef'
}

test_X_is_copied() {
  zs_reset 'abc' 2 n
  zs_keys 'X'
  clip
  assert_eq "$REPLY" 'b'
  assert_eq "$zs_buffer" 'ac'
}

test_Y_is_copied() {
  zs_reset 'foo bar' 2 n
  zs_keys 'Y'
  clip
  assert_eq "$REPLY" $'foo bar\n'
}

test_s_is_copied() {
  zs_reset 'abc' 1 n
  zs_keys 's'
  clip
  assert_eq "$REPLY" 'b'
  assert_eq "$zs_buffer" 'ac'
  assert_eq "$zs_mode" i
}

test_C_is_copied() {
  zs_reset 'foo bar' 4 n
  zs_keys 'C'
  clip
  assert_eq "$REPLY" 'bar'
}

test_gp_pastes_after_cursor() {
  zs_reset 'ac' 0 n
  set_clip 'XY'
  zs_keys 'gp'
  assert_eq "$zs_buffer" 'aXYc'
}

test_gP_pastes_before_cursor() {
  zs_reset 'ac' 1 n
  set_clip 'XY'
  zs_keys 'gP'
  assert_eq "$zs_buffer" 'aXYc'
}

test_gp_keeps_the_unnamed_register() {
  zs_reset 'foo bar' 0 n
  zs_keys 'yiw'
  set_clip 'XY'
  zs_keys 'wgp'
  assert_eq "$zs_buffer" 'foo bXYar'
  zs_keys 'P'
  assert_eq "$zs_buffer" 'foo bXfooYar' "p still puts the last yank"
}

test_visual_gp_replaces_selection() {
  zs_reset 'foo bar' 0 n
  set_clip 'XY'
  zs_keys 'viwgp'
  assert_eq "$zs_buffer" 'XY bar'
  assert_eq "$zs_mode" n
}

test_gp_with_empty_clipboard_does_nothing() {
  zs_reset 'abc' 1 n
  zs_keys 'gp'
  assert_eq "$zs_buffer" 'abc'
  assert_eq "$zs_cursor" 1
}

test_disabled_copies_nothing() {
  zs_stop
  zs_start 'ZVM_CLIPBOARD_COPY_CMD="cat > \$ZT_DIR/clip"' \
    'ZVM_CLIPBOARD_PASTE_CMD="cat \$ZT_DIR/clip"' || return
  zs_reset 'foo bar' 0 n
  zs_keys 'yiwdw'
  assert_false test -e $ZS_DIR/clip
  zs_stop
  setup_file
}

test_osc52_is_written_to_the_terminal() {
  zs_stop
  zs_start 'ZVM_SYSTEM_CLIPBOARD_ENABLED=true' 'ZVM_CLIPBOARD_USE_OSC52=true' || return
  zs_reset 'hello world' 0 n
  zs_mark
  zs_keys 'yiw'
  assert_contains "$ZS_OUT" $'\e]52;c;aGVsbG8=\a'
  zs_stop
  setup_file
}
