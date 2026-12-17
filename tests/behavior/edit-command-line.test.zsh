# vv: edit the command line in ZVM_VI_EDITOR.
#
# The "editor" is a script that records the file it was given and appends
# " EDITED" to the text.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  zs_start \
    'mkdir -p $ZT_DIR/tmp' \
    'ZVM_TMPDIR=$ZT_DIR/tmp' \
    "cat > \$ZT_DIR/ed <<'ED'" \
    '#!/bin/sh' \
    'echo "$1" > "$ZT_DIR/edited"' \
    'content=$(cat "$1")' \
    'printf "%s EDITED\n" "$content" > "$1"' \
    'ED' \
    'chmod +x $ZT_DIR/ed' \
    'ZVM_VI_EDITOR=$ZT_DIR/ed'
}

setup() {
  command rm -f $ZS_DIR/edited
}

test_vv_replaces_buffer_with_edited_text() {
  zs_reset 'echo hi' 0 n
  zs_keys 'vv'
  assert_eq "$zs_buffer" 'echo hi EDITED'
  assert_eq "$zs_mode" n "back in normal mode"
}

test_multi_line_buffer() {
  zs_reset $'echo one\necho two' 0 n
  zs_keys 'vv'
  assert_eq "$zs_buffer" $'echo one\necho two EDITED'
}

test_temp_file_has_zsh_suffix_and_is_removed() {
  zs_reset 'echo hi' 0 n
  zs_keys 'vv'
  local f=$(<$ZS_DIR/edited)
  assert_match "$f" "$ZS_DIR/tmp/zsh*.zsh" "temp file in ZVM_TMPDIR with a .zsh suffix"
  # temp file removed afterwards
  assert_false test -e "$f"
}

test_user_aliases_and_functions_do_not_interfere() {
  zs_eval 'function cat { echo BROKEN }; alias cat=false'
  zs_reset 'echo hi' 0 n
  zs_keys 'vv'
  zs_eval 'unalias cat; unfunction cat'
  assert_eq "$zs_buffer" 'echo hi EDITED'
}

test_editor_with_arguments() {
  zs_stop
  zs_start 'ZVM_VI_EDITOR="sed -i.bak s/hi/bye/"' || return
  zs_reset 'echo hi' 0 n
  zs_keys 'vv'
  assert_eq "$zs_buffer" 'echo bye'
  zs_stop
  setup_file
}

# A fake editor named $1 that records its arguments, one a line
zt_args_editor() {
  zs_stop
  zs_start \
    'mkdir -p $ZT_DIR/bin $ZT_DIR/tmp' \
    'ZVM_TMPDIR=$ZT_DIR/tmp' \
    "cat > \$ZT_DIR/bin/$1 <<'ED'" \
    '#!/bin/sh' \
    'printf "%s\n" "$@" > "$ZT_DIR/args"' \
    'ED' \
    "chmod +x \$ZT_DIR/bin/$1" \
    "ZVM_VI_EDITOR=\$ZT_DIR/bin/$1"
}

# The editor's arguments before the file, joined with |
zt_editor_args() {
  local -a args=("${(@f)$(<$ZS_DIR/args)}")
  REPLY=${(j:|:)args[1,-2]}
}

test_vim_opens_at_the_cursor() {
  zt_args_editor nvim || return
  zs_reset 'echo hello' 5 n
  zs_keys 'vv'
  zt_editor_args
  assert_eq "$REPLY" '-c|normal! 6go|--' "the byte under the cursor"
  # é is two bytes, and vim's go counts bytes
  zs_reset 'echo é x' 7 n
  zs_keys 'vv'
  zt_editor_args
  assert_eq "$REPLY" '-c|normal! 9go|--' "bytes, not characters"
  zs_stop
  setup_file
}

test_emacs_opens_at_the_cursor() {
  zt_args_editor emacs || return
  zs_reset $'echo one\necho two' 14 n
  zs_keys 'vv'
  zt_editor_args
  assert_eq "$REPLY" '+2:6' "line 2, column 6"
  zs_reset 'echo hi' 0 n
  zs_keys 'vv'
  zt_editor_args
  assert_eq "$REPLY" '+1:1'
  zs_stop
  setup_file
}

test_other_editors_get_only_the_file() {
  zt_args_editor nano || return
  zs_reset 'echo hi' 3 n
  zs_keys 'vv'
  zt_editor_args
  assert_eq "$REPLY" ''
  zs_stop
  setup_file
}
