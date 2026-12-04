# The public API people put in their zshrc: zvm_define_widget, zvm_bindkey,
# ZVM_LAZY_KEYBINDINGS, the gx open commands, and history keys. Changing
# any of these breaks user configs.

source $ZT_ROOT/tests/lib/session.zsh

teardown() {
  ZS_DUMP_VARS=()
  zs_stop
}

# The widget a key runs in a keymap
binding() {
  zs_eval "bound=\${\${(z)\$(bindkey -M $1 ${(q)2})}[-1]}"
}

test_lazy_keybindings_wait_for_normal_mode() {
  ZS_DUMP_VARS=(bound)
  zs_start || return
  zs_reset 'abc' 0 i
  binding vicmd gx
  assert_ne "${zs_v[bound]}" zvm_open_under_cursor "vicmd not bound before normal mode"
  zs_keys '<Esc>'
  binding vicmd gx
  assert_eq "${zs_v[bound]}" zvm_open_under_cursor "bound on entering normal mode"
}

test_lazy_keybindings_disabled_binds_at_init() {
  ZS_DUMP_VARS=(bound)
  zs_start 'ZVM_LAZY_KEYBINDINGS=false' || return
  zs_reset 'abc' 0 i
  binding vicmd gx
  assert_eq "${zs_v[bound]}" zvm_open_under_cursor
  zs_keys '<Esc>0dw'
  assert_eq "$zs_buffer" '' "normal mode still works"
}

test_bindkey_in_after_init_with_lazy_keybindings_disabled() {
  zs_start 'ZVM_LAZY_KEYBINDINGS=false' \
    'my_widget() { BUFFER=custom }; zle -N my_widget' \
    'zvm_after_init_commands+=("zvm_bindkey vicmd gz my_widget")' || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gz'
  assert_eq "$zs_buffer" custom
}

test_bindkey_passes_params() {
  zs_start 'my_fn() { BUFFER="got:$*" }' \
    'zvm_after_lazy_keybindings_commands+=("zvm_define_widget my_fn; zvm_bindkey vicmd gz my_fn \"one two\"")' || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gz'
  assert_eq "$zs_buffer" 'got:one two'
}

test_bindkey_insert_mode_multi_key() {
  zs_start 'my_widget() { BUFFER=custom }' \
    'zvm_after_init_commands+=("zvm_define_widget my_widget; zvm_bindkey viins \"^Xz\" my_widget")' || return
  zs_reset 'abc' 3 i
  zs_keys '<C-x>z'
  assert_eq "$zs_buffer" custom
}

# Alt chords bound in each notation bindkey takes; the first key is Esc
# then, so backslash and other keys keep typing themselves (#260)
check_alt_binding() {
  ZS_DUMP_VARS=(hit)
  zs_start 'hit=; my_widget() { hit=yes }' \
    "zvm_after_init_commands+=('zvm_define_widget my_widget; zvm_bindkey viins $1 my_widget')" || return
  zs_reset '' 0 i
  zs_keys 'a\b'
  assert_eq "$zs_buffer" 'a\b' "$1 bound: backslash is still typed"
  zs_keys '<A-f>'
  assert_eq "${zs_v[hit]}" yes "$1 bound: Alt-f runs the widget"
}

test_bindkey_alt_chord_in_backslash_notation() {
  check_alt_binding '"\\ef"'
}

test_bindkey_alt_chord_in_caret_notation() {
  check_alt_binding '"^[f"'
}

test_bindkey_alt_chord_with_escape_character() {
  # (the rc file gets a real Esc character)
  check_alt_binding $'"\ef"'
}

test_define_widget_wraps_existing_widget() {
  # Redefining a widget keeps the old one: it runs first, then the new
  zs_start 'old_fn() { BUFFER+=old }; zle -N my_widget old_fn' \
    'new_fn() { BUFFER+=new }' \
    'zvm_after_init_commands+=("zvm_define_widget my_widget new_fn; bindkey -M viins \"^G\" my_widget")' || return
  zs_reset '' 0 i
  zs_keys '<C-g>'
  assert_eq "$zs_buffer" oldnew
}

test_define_widget_does_not_call_twice() {
  # A function that calls the old widget itself ($rawfunc) isn't wrapped
  zs_start 'old_fn() { BUFFER+=old }; zle -N my_widget old_fn' \
    'new_fn() { local rawfunc=old_fn; $rawfunc; BUFFER+=new }' \
    'zvm_after_init_commands+=("zvm_define_widget my_widget new_fn; bindkey -M viins \"^G\" my_widget")' || return
  zs_reset '' 0 i
  zs_keys '<C-g>'
  assert_eq "$zs_buffer" oldnew
}

# gx with fake open commands that record what they were given
OPENER='fake_open() { print -r -- "$*" > $ZT_DIR/opened }'

test_gx_opens_url() {
  zs_start "$OPENER" 'ZVM_OPEN_URL_CMD=fake_open' || return
  zs_reset 'curl https://example.com/a?b=1 -o x' 8 n
  zs_keys 'gx'
  assert_eq "$(<$ZS_DIR/opened)" 'https://example.com/a?b=1'
}

test_gx_opens_existing_path() {
  zs_start "$OPENER" 'ZVM_OPEN_FILE_CMD="fake_open --flag"' || return
  mkdir -p $ZS_DIR/some/dir
  zs_reset "ls $ZS_DIR/some/dir" 5 n
  zs_keys 'gx'
  assert_eq "$(<$ZS_DIR/opened 2>/dev/null)" "--flag $ZS_DIR/some/dir"
}

test_gx_ignores_plain_words() {
  zs_start "$OPENER" 'ZVM_OPEN_CMD=fake_open' || return
  zs_reset 'echo nothing-here' 6 n
  zs_keys 'gx'
  assert_false test -e $ZS_DIR/opened
  assert_eq "$zs_buffer" 'echo nothing-here'
}

HISTORY='print -s "echo one"; print -s "echo two"'

test_normal_mode_k_and_j_walk_history() {
  zs_start "$HISTORY" || return
  zs_reset '' 0 n
  zs_keys 'k'
  assert_eq "$zs_buffer" 'echo two'
  zs_keys 'k'
  assert_eq "$zs_buffer" 'echo one'
  zs_keys 'j'
  assert_eq "$zs_buffer" 'echo two'
}

test_ctrl_p_and_ctrl_n_in_insert_mode() {
  zs_start "$HISTORY" || return
  zs_reset '' 0 i
  zs_keys '<C-p><C-p>'
  assert_eq "$zs_buffer" 'echo one'
  zs_keys '<C-n>'
  assert_eq "$zs_buffer" 'echo two'
}

test_ctrl_r_searches_history() {
  zs_start "$HISTORY" || return
  zs_reset '' 0 i
  zs_keys '<C-r>one'
  zs_keys '<C-e>'
  assert_eq "$zs_buffer" 'echo one'
  assert_eq "$zs_mode" i
}

test_slash_searches_history_in_normal_mode() {
  zs_start "$HISTORY" || return
  zs_reset '' 0 n
  zs_keys '/one<CR>'
  assert_eq "$zs_buffer" 'echo one'
  zs_keys '/echo<CR>n'
  assert_eq "$zs_buffer" 'echo one' "n repeats the search (no older match)"
}
