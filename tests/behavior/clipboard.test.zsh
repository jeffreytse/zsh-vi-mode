# System clipboard: yanks and deletes are copied, gp/gP paste from it,
# and the "+ and "* registers are the clipboard.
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

test_black_hole_delete_copies_nothing() {
  zs_reset 'foo bar' 0 n
  zs_keys '"_dw'
  assert_eq "$zs_buffer" 'bar'
  assert_false test -e $ZS_DIR/clip
}

test_named_register_yank_is_copied() {
  zs_reset 'foo bar' 0 n
  zs_keys '"ayiw'
  clip
  assert_eq "$REPLY" 'foo'
}

test_plus_and_star_registers_put_the_clipboard() {
  local reg
  for reg in + '*'; do
    zs_reset 'ac' 0 n
    set_clip 'XY'
    zs_keys "\"${reg}p"
    assert_eq "$zs_buffer" 'aXYc' "\"${reg}p"
    zs_keys "\"${reg}P"
    assert_eq "$zs_buffer" 'aXXYYc' "\"${reg}P"
  done
}

test_registers_command_shows_the_star_register() {
  set_clip 'XY'
  zs_reset '' 0 n
  zs_mark
  zs_keys ':reg *<CR>'
  assert_contains "$ZS_OUT" '"*   XY'
}

test_plus_register_put_of_lines() {
  zs_reset $'a\nb' 0 n
  set_clip $'XY\n'
  zs_keys '"+p'
  assert_eq "$zs_buffer" $'a\nXY\nb'
}

test_plus_register_keeps_the_unnamed_register() {
  zs_reset 'foo bar' 0 n
  zs_keys 'yiw'
  set_clip 'XY'
  zs_keys '$"+pp'
  assert_eq "$zs_buffer" 'foo barXYfoo'
}

test_plus_and_star_registers_copy_when_the_clipboard_is_off() {
  zs_stop
  zs_start 'ZVM_CLIPBOARD_COPY_CMD="cat > \$ZT_DIR/clip"' \
    'ZVM_CLIPBOARD_PASTE_CMD="cat \$ZT_DIR/clip"' || return
  local reg
  for reg in + '*'; do
    command rm -f $ZS_DIR/clip
    zs_reset 'foo bar' 0 n
    zs_keys "\"${reg}yiw"
    clip
    assert_eq "$REPLY" 'foo' "\"${reg}yiw"
    zs_keys 'wyiw'
    clip
    assert_eq "$REPLY" 'foo' "a plain yank after it isn't copied"
  done
  zs_stop
  setup_file
}

# The README's recipe: keys of your own for the clipboard, with the
# clipboard integration off, the registers kept apart from it
test_clipboard_keys_of_your_own() {
  zs_stop
  zs_start 'ZVM_CLIPBOARD_COPY_CMD="cat > \$ZT_DIR/clip"' \
    'ZVM_CLIPBOARD_PASTE_CMD="cat \$ZT_DIR/clip"' \
    "function my_clipboard_yank() { zle -U -- '\"+y' }" \
    "function my_clipboard_put_after() { zle -U -- '\"+p' }" \
    "function my_clipboard_put_before() { zle -U -- '\"+P' }" \
    'function zvm_after_lazy_keybindings() {' \
    '  zvm_define_widget my_clipboard_yank' \
    '  zvm_define_widget my_clipboard_put_after' \
    '  zvm_define_widget my_clipboard_put_before' \
    "  zvm_bindkey vicmd ' y' my_clipboard_yank" \
    "  zvm_bindkey visual ' y' my_clipboard_yank" \
    "  zvm_bindkey vicmd ' p' my_clipboard_put_after" \
    "  zvm_bindkey vicmd ' P' my_clipboard_put_before" \
    '}' || return
  zs_reset 'alpha beta' 0 n
  zs_keys 'yiw'
  assert_false test -e $ZS_DIR/clip "a plain yank isn't copied"
  zs_keys '<Space>yiw'
  clip
  assert_eq "$REPLY" 'alpha' '<Space>yiw'
  zs_keys '<Space>yy'
  clip
  assert_eq "$REPLY" $'alpha beta\n' '<Space>yy'
  zs_keys 'wve<Space>y'
  clip
  assert_eq "$REPLY" 'beta' '<Space>y in visual mode'
  assert_eq "$zs_mode" n
  zs_reset 'ac' 0 n
  set_clip 'XY'
  zs_keys '<Space>p'
  assert_eq "$zs_buffer" 'aXYc' '<Space>p'
  zs_keys '<Space>P'
  assert_eq "$zs_buffer" 'aXXYYc' '<Space>P'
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

# A real tmux server's paste buffer, detected inside tmux when no other
# tool is found (e.g. no X or Wayland): yanks go to it and gp pastes it,
# also when the system clipboard can't be fetched (no client attached)
test_tmux_buffer_is_the_clipboard() {
  (( ${+commands[tmux]} )) || { skip "tmux is not installed"; return }
  local sock pid
  local -a tm=(tmux -L zvm-clip-$$ -f /dev/null)
  $tm new-session -d -s t || { skip "cannot start tmux"; return }
  sock=$($tm display -p '#{socket_path}') pid=$($tm display -p '#{pid}')
  zs_stop
  ZS_ENV=(TMUX=$sock,$pid,0)
  # (only tmux to find: no pbcopy, xclip...; made once the session's
  # directory exists, before the first yank detects the commands)
  zs_start 'ZVM_SYSTEM_CLIPBOARD_ENABLED=true' 'PATH=$ZT_DIR/only-tmux:/bin' || {
    ZS_ENV=(); $tm kill-server; command rm -f -- $sock; return
  }
  mkdir -p $ZS_DIR/only-tmux && ln -s ${commands[tmux]} $ZS_DIR/only-tmux/tmux
  zs_reset 'echo from-zvm' 0 n
  zs_keys 'yiw'
  assert_eq "$($tm save-buffer -)" 'echo' 'yiw goes to the buffer'
  $tm set-buffer 'from-tmux'
  zs_reset 'x ' 1 n
  zs_keys 'gp'
  assert_eq "$zs_buffer" 'x from-tmux' 'gp pastes the buffer'
  zs_stop
  ZS_ENV=()
  $tm kill-server
  command rm -f -- $sock
  setup_file
}
