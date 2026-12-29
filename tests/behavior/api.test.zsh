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

test_lazy_keybindings_with_global_aliases() {
  # Global aliases named as keys zvm binds lazily (P and G, as Oh My
  # Zsh's common-aliases has them) are not expanded by the eval that
  # binds them on the first Esc
  ZS_DUMP_VARS=(bound)
  zs_start "alias -g P='| print -r -- P-alias-ran'" \
    "alias -g G='| print -r -- G-alias-ran'" || return
  zs_reset 'abc' 0 i
  zs_mark
  zs_keys '<Esc>'
  assert_not_contains "$ZS_OUT" 'alias-ran' 'no alias run on the first Esc'
  # (P quoted here too: the alias is there in the session)
  zs_eval "bound=\${\${(z)\$(bindkey -M vicmd 'P')}[-1]}"
  assert_eq "${zs_v[bound]}" zvm_vi_put_before 'P bound'
  zs_reset 'abc' 0 n
  zs_keys 'G'
  assert_eq "$zs_mode" n 'G still works'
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

# check_prefix_bindings <keymap> <mode> <short> <long> <bindings...>
# -- with keys bound alone (short) and as the start of a longer binding
# (long), both run their own widget: the short one once no further key
# comes within ZVM_KEYTIMEOUT (#261)
check_prefix_bindings() {
  local keymap=$1 mode=$2 short=$3 long=$4; shift 4
  zs_start 'w1() { BUFFER=one }; w2() { BUFFER=two }; zle -N w1; zle -N w2' \
    "zvm_after_lazy_keybindings_commands+=(${(q)${(j:; :)@}})" \
    "zvm_after_init_commands+=(${(q)${(j:; :)@}})" || return
  zs_reset 'abc' 0 n
  zs_reset 'abc' 0 $mode
  zs_send $short
  zs_settle
  zs_dump
  assert_eq "$zs_buffer" one "$(zt_show $short) alone ($keymap)"
  zs_reset 'abc' 0 $mode
  zs_keys "$long"
  assert_eq "$zs_buffer" two "$(zt_show $long) ($keymap)"
}

test_bindkey_control_key_in_lower_case() {
  check_prefix_bindings viins i $'\x18' '<C-x><C-x>' \
    'zvm_bindkey viins "^x" w1' 'zvm_bindkey viins "^x^x" w2'
}

test_bindkey_longer_binding_first() {
  check_prefix_bindings viins i $'\x18' '<C-x><C-x>' \
    'zvm_bindkey viins "^x^x" w2' 'zvm_bindkey viins "^x" w1'
}

# Each kind of key, bound alone and as the start of a longer binding:
#   <kind> <short binding> <long binding> <short typed> <long typed>
# (bindings in bindkey's notation; keys special in a zsh pattern or in
# bindkey's notation, a space, Esc chords, control keys, a non-ASCII
# character, and a longer binding of 3 keys whose first 2 aren't bound)
PREFIX_KEYS=(
  letter    q      qq        q        qq
  control   '^X'   '^X^X'    $'\x18'  $'\x18\x18'
  alt       '^[f'  '^[fg'    $'\ef'   $'\efg'
  comma     ,      ,,        ,        ,,
  star      '*'    '**'      '*'      '**'
  question  '?'    '??'      '?'      '??'
  bracket   '['    '[['      '['      '[['
  hash      '#'    '##'      '#'      '##'
  space     ' '    '  '      ' '      '  '
  backslash '\\'   '\\\\'    '\'      '\\'
  quote     '"'    '""'      '"'      '""'
  backtick  '`'    '``'      '`'      '``'
  accent    é      éé        é        éé
  gap       m      mno       m        mno
  caret     '\^'   '\^\^'    '^'      '^^'
  dollar    '$'    '$$'      '$'      '$$'
  delete    '^?'   '^?^?'    $'\x7f'  $'\x7f\x7f'
)

# Keys bound alone, as 2 keys and as 3 keys, each running its own widget:
#   <kind> <bindings of 1, 2 and 3 keys> <the same typed>
PREFIX_KEYS_3=(
  letter    z      zz        zzz       z        zz         zzz
  control   '^Y'   '^Y^Y'    '^Y^Y^Y'  $'\x19'  $'\x19\x19' $'\x19\x19\x19'
  mixed     '^X'   '^Xa'     '^Xa,'    $'\x18'  $'\x18a'   $'\x18a,'
  space     ' '    ' x'      ' x '     ' '      ' x'       ' x '
  accent    ő      őő        őőő       ő        őő         őőő
)

# check_prefix_keys <keymap> <mode: i, n or v> [<levels> <table>]  --
# every kind of key in the table (default: 2 levels, PREFIX_KEYS) runs
# its own widget at each level: the shorter ones once no further key
# comes within ZVM_KEYTIMEOUT
check_prefix_keys() {
  local keymap=$1 mode=$2 levels=${3:-2} table=${4:-PREFIX_KEYS}
  local -a rows=("${(@P)table}") binds=()
  local -i i n width=$(( 1 + 2 * levels ))
  local kind typed
  for ((i=1; i<=$#rows; i+=width)); do
    kind=${rows[i]}
    for ((n=1; n<=levels; n++)); do
      binds+=("k${n}_$kind() { BUFFER=k${n}_$kind }; zle -N k${n}_$kind"
        "zvm_bindkey $keymap ${(qq)rows[i+n]} k${n}_$kind")
    done
  done
  # (normal and visual mode keys are bound after the lazy keybindings)
  local hook=zvm_after_init_commands
  [[ $keymap != viins ]] && hook=zvm_after_lazy_keybindings_commands
  zs_start "$hook+=(${(q)${(j:; :)binds}})" || return
  zs_reset 'abc' 0 n
  zs_keys '<Esc>'
  for ((i=1; i<=$#rows; i+=width)); do
    kind=${rows[i]}
    for ((n=1; n<=levels; n++)); do
      typed=${rows[i+levels+n]}
      zs_reset 'abc' 0 ${mode/v/n}
      [[ $mode == v ]] && zs_keys v
      zs_send $typed
      # A shorter binding waits for ZVM_KEYTIMEOUT
      (( n < levels )) && zs_settle
      zs_dump
      assert_eq "$zs_buffer" k${n}_$kind "$kind: $(zt_show $typed) ($keymap)"
    done
  done
}

test_prefix_keys_in_insert_mode() {
  check_prefix_keys viins i
}

test_prefix_keys_in_normal_mode() {
  check_prefix_keys vicmd n
}

test_prefix_keys_in_visual_mode() {
  check_prefix_keys visual v
}

test_three_key_bindings_in_insert_mode() {
  check_prefix_keys viins i 3 PREFIX_KEYS_3
}

test_three_key_bindings_in_normal_mode() {
  check_prefix_keys vicmd n 3 PREFIX_KEYS_3
}

test_three_key_bindings_in_visual_mode() {
  check_prefix_keys visual v 3 PREFIX_KEYS_3
}

# type_apart <pause> <keys...>  -- send each key, the pause apart, then
# wait for longer than ZVM_KEYTIMEOUT and read the state
type_apart() {
  local pause=$1 key; shift
  for key; do
    zs_send $key
    zs_sleep $pause
  done
  zs_sleep 0.8
  zs_dump
}

test_slow_typing_of_a_longer_binding() {
  # Slow input (e.g. over ssh): the keys of a binding typed further apart
  # than ZVM_KEYTIMEOUT each run the shorter binding; closer together,
  # the longer one
  local binds='zvm_bindkey viins q w1; zvm_bindkey viins qq w2; zvm_bindkey vicmd q w1; zvm_bindkey vicmd qq w2'
  zs_start 'ZVM_KEYTIMEOUT=0.5' \
    'w1() { BUFFER+=1 }; w2() { BUFFER+=2 }; zle -N w1; zle -N w2' \
    "zvm_after_init_commands+=(${(q)binds})" \
    "zvm_after_lazy_keybindings_commands+=(${(q)binds})" || return
  zs_reset '' 0 n
  zs_keys '<Esc>'
  local mode
  for mode in i n; do
    zs_reset '' 0 $mode
    type_apart 1 q q
    assert_eq "$zs_buffer" 11 "q, a pause, q (mode $mode)"
    zs_reset '' 0 $mode
    type_apart 0.1 q q
    assert_eq "$zs_buffer" 2 "q q (mode $mode)"
  done
}

test_part_of_a_longer_binding() {
  # As in Vim (and the ZLE engine): a longer binding runs only once all its
  # keys are typed; when no further key comes within ZVM_KEYTIMEOUT, the
  # binding matched last runs and the keys after it are typed again
  local binds='zvm_bindkey viins m w1; zvm_bindkey viins mno w3'
  zs_start 'ZVM_KEYTIMEOUT=0.5' \
    'w1() { LBUFFER+=M }; w3() { LBUFFER+=X }; zle -N w1; zle -N w3' \
    "zvm_after_init_commands+=(${(q)binds})" || return
  zs_reset '' 0 i
  type_apart 0.1 m n
  assert_eq "$zs_buffer" Mn "m n, then a pause"
  zs_reset '' 0 i
  type_apart 0.1 m n z
  assert_eq "$zs_buffer" Mnz "m n z"
  zs_reset '' 0 i
  type_apart 0.1 m n o
  assert_eq "$zs_buffer" X "m n o"
}

test_operator_waits_for_its_object() {
  # The rest of an operator has no timeout (Vim's operator pending mode).
  # The ZLE engine can't do it: zle's KEYTIMEOUT applies to every binding.
  if [[ $ZVM_TEST_ENGINE == zle ]]; then
    skip "zle times out the rest of an operator"; return
  fi
  zs_start 'ZVM_KEYTIMEOUT=0.3' || return
  zs_reset 'a "bc" d' 4 n
  type_apart 1 c i '"'
  zs_keys 'X<Esc>'
  assert_eq "$zs_buffer" 'a "X" d' 'c i, a pause, "'
}

test_g_and_other_keys_wait_for_the_rest() {
  # g of gu, gU, g~ and gc, d of dw and i of a visual iw are no command
  # yet: no timeout for the next key, as in Vim (gu typed slowly was g
  # timed out, then u an undo)
  if [[ $ZVM_TEST_ENGINE == zle ]]; then
    skip "zle times out the rest of a key sequence"; return
  fi
  zs_start 'ZVM_KEYTIMEOUT=0.3' || return
  zs_reset 'AB CD' 0 n
  zs_mark
  type_apart 0.5 g u u
  assert_eq "$zs_buffer" 'ab cd' 'g, u, u with pauses'
  assert_not_contains "$ZS_OUT" 'No such widget'
  zs_reset 'ab cd' 0 n
  type_apart 0.5 g U U
  assert_eq "$zs_buffer" 'AB CD' 'g, U, U'
  zs_reset 'ab cd' 0 n
  type_apart 0.5 g '~' i w
  assert_eq "$zs_buffer" 'AB cd' 'g, ~, i, w'
  zs_reset 'ab' 0 n
  type_apart 0.5 g c c
  assert_eq "$zs_buffer" '# ab' 'g, c, c'
  zs_reset $'a\nb' 2 n
  type_apart 0.5 g g
  assert_eq "$zs_cursor" 0 'g, g'
  zs_reset 'ab cd' 0 n
  type_apart 0.5 d w
  assert_eq "$zs_buffer" 'cd' 'd, w'
  zs_reset 'ab cd' 0 n
  type_apart 0.5 v i w U
  assert_eq "$zs_buffer" 'AB cd' 'v, i, w, U'
}

test_macros_typed_as_in_a_terminal() {
  # zsh's own guu, gUU and g~~ are macros (bindkey -s: gugu...), as is a
  # user's: their keys are typed, not run as a widget named "gugu". Keys
  # a few ms apart, as from a terminal, reach zvm's reader one by one
  if [[ $ZVM_TEST_ENGINE == zle ]]; then
    skip "zle runs a macro itself"; return
  fi
  zs_start 'zvm_after_init_commands+=("bindkey -M vicmd -s zx \"A, two\"")' || return
  zs_reset 'AB CD' 0 n
  zs_mark
  type_apart 0.05 g u u
  assert_eq "$zs_buffer" 'ab cd' 'g u u, 50 ms apart'
  assert_not_contains "$ZS_OUT" 'No such widget'
  zs_reset 'ab cd' 0 n
  type_apart 0.05 g U U
  assert_eq "$zs_buffer" 'AB CD' 'g U U'
  zs_reset 'ab cd' 0 n
  type_apart 0.05 g '~' '~'
  assert_eq "$zs_buffer" 'AB CD' 'g ~ ~'
  zs_reset 'one' 0 n
  type_apart 0.05 z x
  assert_eq "$zs_buffer" 'one, two' 'a macro of the user, with a space'
}

test_slow_typing_of_a_two_key_escape() {
  # A pause longer than ZVM_KEYTIMEOUT between the keys of a jj escape
  # types them; without one, they leave insert mode
  zs_start 'ZVM_KEYTIMEOUT=0.5' 'ZVM_VI_INSERT_ESCAPE_BINDKEY=jj' || return
  zs_reset 'a' 1 i
  type_apart 1 j j
  assert_eq "$zs_buffer:$zs_mode" 'ajj:i' "j, a pause, j"
  zs_reset 'a' 1 i
  type_apart 0.1 j j
  assert_eq "$zs_buffer:$zs_mode" 'a:n' "j j"
}

test_two_key_bindings_with_extendedglob() {
  # A user's global EXTENDED_GLOB must not break the lookup of the keys
  # read so far (#422): gg and a jj escape, with a short pause between
  # the keys, as people type them
  zs_start 'setopt extendedglob' 'ZVM_KEYTIMEOUT=0.5' \
    'ZVM_VI_INSERT_ESCAPE_BINDKEY=jj' || return
  zs_reset $'one\ntwo\nthree' 10 n
  type_apart 0.1 g g
  assert_eq "$zs_cursor" 0 "g, a short pause, g"
  zs_reset 'a' 1 i
  type_apart 0.1 j j
  assert_eq "$zs_buffer:$zs_mode" 'a:n' "j, a short pause, j"
}

test_global_aliases_named_like_motions() {
  # Global aliases defined before the plugin is sourced, like oh-my-zsh's
  # common-aliases (G='| grep', T='| tail'), expand anywhere on a line and
  # must not break parsing the plugin: here every capital letter is one
  ZS_DUMP_VARS=(expanded)
  zs_start "for c in {A..Z}; do alias -g \$c='| cat'; done" || return
  zs_reset $'one\ntwo\nthree' 0 n
  zs_keys 'dG'
  assert_eq "$zs_buffer" '' "dG deletes to the last line"
  # and the user's aliases expand again once the plugin is loaded
  zs_eval 'eval "expanded() { echo G }"; expanded=${functions[expanded]}'
  assert_eq "${zs_v[expanded]//[[:space:]]/}" 'echo|cat' "aliases on again"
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
  zs_mark
  zs_keys 'gx'
  assert_false test -e $ZS_DIR/opened
  assert_eq "$zs_buffer" 'echo nothing-here'
  assert_contains "$ZS_OUT" "E447: Can't find file \"nothing-here\""
}

# gx <buffer> <cursor>  -- gx there, what was opened in REPLY
gx() {
  command rm -f $ZS_DIR/opened
  zs_reset "$1" $2 n
  zs_keys 'gx'
  REPLY=$(<$ZS_DIR/opened) 2>/dev/null
}

test_gx_reads_the_path_as_the_shell_does() {
  zs_start "$OPENER" 'ZVM_OPEN_CMD=fake_open' || return
  mkdir -p "$ZS_DIR/a dir"
  touch $ZS_DIR/main.c
  gx 'ls $ZT_DIR/a\ dir' 5
  assert_eq "$REPLY" "$ZS_DIR/a dir" 'a backslash before a space, $NAME'
  gx 'ls "${ZT_DIR}/a dir"' 5
  assert_eq "$REPLY" "$ZS_DIR/a dir" 'quotes, ${NAME}'
  gx 'cc --out=$ZT_DIR/main.c x' 12
  assert_eq "$REPLY" "$ZS_DIR/main.c" 'after the = of an option'
  gx 'vim $ZT_DIR/main.c:12:3' 6
  assert_eq "$REPLY" "$ZS_DIR/main.c" 'without the :line:column after it'
  gx 'ls ~/a\ dir' 4
  assert_eq "$REPLY" "$ZS_DIR/a dir" '~, the session HOME'
}

test_gx_open_command_with_quotes() {
  zs_start "$OPENER" 'ZVM_OPEN_FILE_CMD='"'"'fake_open -a "Visual Studio Code"'"'"'' || return
  touch $ZS_DIR/main.c
  gx 'vim $ZT_DIR/main.c' 5
  assert_eq "$REPLY" "-a Visual Studio Code $ZS_DIR/main.c" 'the quotes of the command taken off'
}

test_gx_open_command_is_a_function() {
  # (as the README shows: a function choosing how each path opens)
  zs_start 'my_open() { if [[ -d $1 ]]; then print -r -- "dir $1"; else print -r -- "file $1"; fi > $ZT_DIR/opened }' \
    'ZVM_OPEN_FILE_CMD=my_open' || return
  mkdir -p $ZS_DIR/sub
  touch $ZS_DIR/main.c
  gx 'cd $ZT_DIR/sub' 4
  assert_eq "$REPLY" "dir $ZS_DIR/sub"
  gx 'vim $ZT_DIR/main.c' 5
  assert_eq "$REPLY" "file $ZS_DIR/main.c"
}

test_gx_never_runs_the_line() {
  zs_start "$OPENER" 'ZVM_OPEN_CMD=fake_open' || return
  gx 'echo $(touch $ZT_DIR/ran)/x' 8
  assert_false test -e $ZS_DIR/ran
  assert_false test -e $ZS_DIR/opened
}

test_gx_on_a_long_line_is_quick() {
  # (it tried every part of the line around the cursor as a path: 20 s
  # for 400 characters)
  zs_start "$OPENER" 'ZVM_OPEN_CMD=fake_open' || return
  zmodload zsh/datetime
  local -F start=$EPOCHREALTIME
  gx "echo ${(l:2000::x:)}" 1000
  local -i took=$(( EPOCHREALTIME - start ))
  assert_true test $took -lt 3
  assert_false test -e $ZS_DIR/opened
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

# Operator pending mode (viopp) bindings of a user or a plugin (e.g.
# vi-motions), used by c, d and y (#209, #326): Q moves to the space
# after the word (a motion), B back to the space before it, a/ and i/
# select around and inside slashes (text objects)
VIOPP_WIDGETS='next_space() {
  local i=$CURSOR
  repeat ${NUMERIC:-1} { i=${BUFFER[(ib:i+2:) ]}; i=$((i-1)) }
  CURSOR=$i
}
prev_space() { local i=${${BUFFER[1,CURSOR-1]}[(I) ]}; CURSOR=$((i-1)) }
around_slash() {
  local l=${BUFFER[(Ib:CURSOR+1:)/]} r=${BUFFER[(ib:CURSOR+2:)/]}
  MARK=$((l-1)); CURSOR=$((r-1))
}
inside_slash() {
  local l=${BUFFER[(Ib:CURSOR+1:)/]} r=${BUFFER[(ib:CURSOR+2:)/]}
  MARK=$l; CURSOR=$((r-2))
}
zle -N next_space; zle -N prev_space; zle -N around_slash; zle -N inside_slash'
VIOPP_BINDINGS='zvm_after_init_commands+=("bindkey -M viopp Q next_space; bindkey -M viopp B prev_space; bindkey -M viopp a/ around_slash; bindkey -M viopp i/ inside_slash")'

# assert_op <buffer> <cursor> <keys> <buffer after> [cutbuffer after]
assert_op() {
  zs_reset "$1" $2 n
  zs_keys "$3"
  assert_eq "$zs_buffer" "$4" "$3 on $(zt_show "$1")"
  [[ -z $5 ]] || assert_eq "$zs_cutbuffer" "$5" "$3 cuts"
}

test_viopp_user_motion() {
  zs_start "$VIOPP_WIDGETS" "$VIOPP_BINDINGS" || return
  # exclusive, as in Vim: the character the motion lands on is kept
  assert_op 'one two three' 0 'dQ' ' two three' 'one'
  assert_op 'one two three' 0 'd2Q' ' three' 'one two'
  assert_op 'one two three' 8 'dB' 'onethree' ' two '
  assert_op 'one two three' 0 'cQX<Esc>' 'X two three'
  assert_op 'one two three' 0 'yQ' 'one two three' 'one'
  assert_op 'one two three four' 0 'dQ.' ' three four'
}

test_viopp_user_text_object() {
  zs_start "$VIOPP_WIDGETS" "$VIOPP_BINDINGS" || return
  assert_op 'cd /usr/local/bin' 6 'da/' 'cd local/bin' '/usr/'
  assert_op 'cd /usr/local/bin' 6 'ci/X<Esc>' 'cd /X/local/bin'
  # zsh's own text objects and motions starting with the same keys
  assert_op 'one two three' 4 'daw' 'one three'
  assert_op 'one two three' 4 'diw' 'one  three'
  assert_op 'one two three' 0 'd<Esc>' 'one two three'
}

test_viopp_text_object_starting_at_the_cursor() {
  # (the mark it sets is where the cursor was: still a text object, with
  # its last character)
  zs_start "$VIOPP_WIDGETS" "$VIOPP_BINDINGS" || return
  assert_op 'cd /usr/local/bin' 3 'da/' 'cd local/bin' '/usr/'
  assert_op 'cd /usr/local/bin' 3 'ya/' 'cd /usr/local/bin' '/usr/'
}

test_viopp_text_object_bound_with_zvm_bindkey() {
  # (as an extension binds it: with the NEX engine, i and a then must not
  # go to its readkey handler in viopp, which zvm reads itself)
  zs_start "$VIOPP_WIDGETS" 'zvm_after_init() {
    zvm_bindkey viopp a/ around_slash; zvm_bindkey viopp i/ inside_slash; }' || return
  assert_op 'cd /usr/local/bin' 6 'da/' 'cd local/bin' '/usr/'
  assert_op 'cd /usr/local/bin' 6 'ci/X<Esc>' 'cd /X/local/bin'
  assert_op 'one two three' 4 'daw' 'one three'
  assert_op 'one two three' 4 'diw' 'one  three'
  assert_op 'one (two) three' 6 'di(' 'one () three'
}

test_viopp_builtin_widget_remapped() {
  # e.g. moving with ijkl: j bound to vi-backward-char
  zs_start 'zvm_after_init_commands+=("bindkey -M viopp j vi-backward-char")' || return
  assert_op 'one two three' 6 'dj' 'one to three' 'w'
  assert_op 'one two three' 6 'd2j' 'one o three' 'tw'
}

test_viopp_bindings_without_lazy_keybindings() {
  zs_start 'ZVM_LAZY_KEYBINDINGS=false' "$VIOPP_WIDGETS" "$VIOPP_BINDINGS" || return
  assert_op 'cd /usr/local/bin' 6 'da/' 'cd local/bin'
}
