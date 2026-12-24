# Key sequences: escape timing, terminal key codes, custom escape keys and
# user widgets bound to multi-key sequences.

source $ZT_ROOT/tests/lib/session.zsh

# Lazy bindings (run by eval later) with \ and $ in their keys: \\q is
# bindkey's notation for \q. And a text object with a \ in its keys, i\q,
# the whole line
LAZY_SPECIAL_KEYS=$(cat <<'EOF'
my_all() { MARK=0; CURSOR=$(( $#BUFFER - 1 )) }
zvm_after_init_commands+=(
  'zvm_bindkey vicmd "\\\\q" my_mark'
  'zvm_bindkey vicmd "\$q" my_mark'
  'zvm_define_widget my_all'
  'zvm_bindkey viopp "i\\\\q" my_all')
EOF
)

setup_file() {
  zs_start \
    'my_mark() { BUFFER+=" <mark>" }' \
    'my_lazy() { BUFFER+=" <lazy>" }' \
    'my_alt() { BUFFER+=" <alt>" }' \
    'zvm_after_init_commands+=(
       "zvm_define_widget my_mark"
       "zvm_bindkey viins \"^Xz\" my_mark"
       "zvm_bindkey vicmd \"gz\" my_mark"
       "zvm_define_widget my_alt"
       "zvm_bindkey viins \"^[m\" my_alt")' \
    "$LAZY_SPECIAL_KEYS" \
    'zvm_after_lazy_keybindings_commands+=(
       "zvm_define_widget my_lazy"
       "zvm_bindkey vicmd \"zq\" my_lazy")'
}

# raw <bytes>  -- send bytes exactly as a terminal would, then read state
raw() {
  zs_send "$1"
  zs_settle
  zs_dump
}

test_escape_leaves_insert_mode_on_time() {
  # A lone Esc must not wait for ZVM_KEYTIMEOUT to see whether more keys
  # follow. Use a long timeout so a slow machine can't blur the result.
  # The ZLE engine leaves this to zle, which must wait KEYTIMEOUT
  # (ZVM_KEYTIMEOUT) because zsh's viins also binds Esc-prefixed sequences
  # (arrow keys, bracketed paste): check that it does leave after that wait.
  zs_stop
  zs_start 'ZVM_KEYTIMEOUT=1' || return
  zs_reset 'abc' 3 i
  zs_mark
  local t0=$EPOCHREALTIME
  zs_send $'\e'
  if zs_wait_output $'\e[2 q' 4; then
    local dt=$(( EPOCHREALTIME - t0 ))
    if [[ $ZVM_TEST_ENGINE == zle ]]; then
      (( dt >= 0.8 )) || zt_fail "Esc left insert mode after ${dt}s, before KEYTIMEOUT (1s)"
      (( dt < 3 )) || zt_fail "Esc took ${dt}s to leave insert mode (KEYTIMEOUT is 1s)"
    else
      (( dt < 0.5 )) || zt_fail "Esc took ${dt}s to leave insert mode (ZVM_KEYTIMEOUT=1)"
    fi
    zs_dump
    assert_eq "$zs_mode" n
    assert_eq "$zs_cursor" 2 "cursor moves left onto the last character"
  fi
  zs_stop
  setup_file
}

test_alt_chord_is_not_two_keys() {
  # Esc+m arriving together is Alt-m, not "leave insert mode, then m"
  zs_reset 'abc' 3 i
  raw $'\em'
  assert_eq "$zs_buffer" 'abc <alt>'
  assert_eq "$zs_mode" i
}

test_escape_and_unbound_key_together() {
  # Esc+0 arriving together isn't bound to anything: leave insert mode,
  # then 0 moves to the start of the line
  zs_reset 'abc' 3 i
  raw $'\e0'
  assert_eq "$zs_mode" n
  assert_eq "$zs_cursor" 0
}

# A key code no binding takes (e.g. alt-left: Esc [ 1 ; 3 D) does
# nothing: it isn't Esc and then commands of normal mode (D would delete
# to the end of the line) (#288)
test_unbound_key_codes_do_nothing() {
  local seq mode
  for mode in i n; do
    for seq in $'\e[1;3D' $'\e[1;3C' $'\e[1;3B' $'\e[1;5D' $'\e[1;5C' \
      $'\e[3;5~' $'\e[15~' $'\eOP' $'\e[[A'; do
      zs_reset 'abc def' 4 $mode
      raw "$seq"
      assert_eq "$zs_buffer" 'abc def' "${(V)seq} in mode $mode"
      assert_eq "$zs_mode" $mode "${(V)seq} keeps mode $mode"
      assert_eq "$zs_cursor" 4 "${(V)seq} in mode $mode doesn't move"
    done
  done
}

test_bound_key_code_still_runs() {
  zs_reset 'abc def' 4 i
  zs_eval 'bindkey -M viins "^[[1;5D" my_mark'
  raw $'\e[1;5D'
  zs_eval 'bindkey -M viins -r "^[[1;5D"'
  assert_eq "$zs_buffer" 'abc def <mark>'
  assert_eq "$zs_mode" i
}

test_escape_then_o_or_bracket_typed_by_hand() {
  # Esc, then O a moment later, still opens a line above (with the ZLE
  # engine, Esc O starts every SS3 key code, which zvm reads)
  zs_reset 'abc' 3 i
  zs_send $'\e'
  zs_sleep 0.1
  zs_keys 'Ox'
  assert_eq "$zs_buffer" $'x\nabc'
  assert_eq "$zs_mode" i
  # Esc, then [ a moment later: leaves insert mode
  zs_reset 'abc' 3 i
  zs_send $'\e'
  zs_sleep 0.1
  raw '['
  assert_eq "$zs_buffer" 'abc'
  assert_eq "$zs_mode" n
}

test_escape_and_start_of_key_code_together() {
  # Esc+[ or Esc+O arriving together (alt-[, alt-O, or Esc and the next
  # key read together on a busy machine) only start key codes: leave
  # insert mode, then [ or O, rather than wait for more keys
  zs_reset 'abc' 3 i
  raw $'\e['
  assert_eq "$zs_mode" n
  zs_keys 'x'
  assert_eq "$zs_buffer" 'ab' "keys after it run in normal mode"
  zs_reset 'abc' 3 i
  raw $'\eO'
  assert_eq "$zs_buffer" $'\nabc' "O opens a line above"
  assert_eq "$zs_mode" i
}

test_count_insert_with_escape_and_key_together() {
  # The copies of 3aX are typed before the key that came with Esc
  zs_reset 'ab' 0 n
  zs_keys '3aX'
  raw $'\e0'
  assert_eq "$zs_buffer" 'aXXXb'
  assert_eq "$zs_mode" n
  assert_eq "$zs_cursor" 0 "0 ran in normal mode"
  zs_keys 'u'
  assert_eq "$zs_buffer" 'ab' "one u undoes the copies too"
}

test_escape_then_key_after_a_pause() {
  zs_reset 'abc' 3 i
  zs_keys '<Esc>x'
  assert_eq "$zs_buffer" 'ab'
  assert_eq "$zs_mode" n
}

test_home_end_sequences_in_insert_mode() {
  local seq
  for seq in $'\e[H' $'\eOH' $'\e[1~' $'\e[7~'; do
    zs_reset 'foo bar' 4 i
    raw "$seq"
    assert_eq "$zs_cursor" 0 "Home $(zt_show "$seq")"
  done
  for seq in $'\e[F' $'\eOF' $'\e[4~' $'\e[8~'; do
    zs_reset 'foo bar' 2 i
    raw "$seq"
    assert_eq "$zs_cursor" 7 "End $(zt_show "$seq")"
  done
}

test_home_end_sequences_in_normal_mode() {
  local seq
  for seq in $'\e[H' $'\eOH' $'\e[1~' $'\e[7~'; do
    zs_reset 'foo bar' 4 n
    raw "$seq"
    assert_eq "$zs_cursor" 0 "Home $(zt_show "$seq")"
    assert_eq "$zs_mode" n
  done
  for seq in $'\e[F' $'\eOF' $'\e[4~' $'\e[8~'; do
    zs_reset 'foo bar' 2 n
    raw "$seq"
    assert_eq "$zs_mode" n "End $(zt_show "$seq")"
    (( zs_cursor >= 6 )) || zt_fail "End $(zt_show "$seq") left the cursor at $zs_cursor"
  done
}

test_delete_key() {
  zs_reset 'abc' 1 i
  raw $'\e[3~'
  assert_eq "$zs_buffer" 'ac' "insert mode"
  assert_eq "$zs_mode" i
  zs_reset 'abc' 1 n
  raw $'\e[3~'
  assert_eq "$zs_buffer" 'ac' "normal mode"
  assert_eq "$zs_mode" n
}

# A bracketed paste: Esc [ 200 ~, the text, Esc [ 201 ~
PASTE=$'\e[200~j\e[201~'

test_bracketed_paste() {
  zs_reset 'ab' 2 i
  raw "$PASTE"
  assert_eq "$zs_buffer:$zs_mode" 'abj:i'
  # pastes one after another, as when the paste key is held (#353)
  zs_reset 'ab' 2 i
  raw "$PASTE$PASTE$PASTE"
  assert_eq "$zs_buffer:$zs_mode" 'abjjj:i' "pastes together"
}

# Timeouts far longer than the pauses of the tests below, which a slow
# machine may stretch (the ZLE engine's KEYTIMEOUT is ZVM_KEYTIMEOUT)
SLOW_TIMEOUTS=('ZVM_KEYTIMEOUT=2' 'ZVM_ESCAPE_KEYTIMEOUT=2')

test_bracketed_paste_arriving_slowly() {
  # The pasted text may come in parts (over ssh, or a long paste): it's
  # all text however long it takes, up to ZVM_KEYTIMEOUT a part (#353)
  zs_stop
  zs_start $SLOW_TIMEOUTS || return
  zs_reset 'ab' 2 i
  zs_send $'\e[200~jk'
  zs_sleep 0.1
  raw $'l\e[201~x'
  assert_eq "$zs_buffer:$zs_mode" 'abjklx:i' "a pause in the text"
  zs_reset 'ab' 2 i
  zs_send $'\e[200~j\e[2'
  zs_sleep 0.1
  raw $'01~x'
  assert_eq "$zs_buffer:$zs_mode" 'abjx:i' "a pause in its end"
  zs_reset 'ab' 2 i
  zs_send $'\e[20'
  zs_sleep 0.1
  raw $'0~j\e[201~'
  assert_eq "$zs_buffer:$zs_mode" 'abj:i' "a pause in its start"
  zs_stop
  setup_file
}

test_bracketed_paste_after_escape_read_alone() {
  # The start of a paste coming after its Esc (as a lone Esc would), the
  # rest and more pastes right after it: the escape sequence ends at the
  # start of the paste, the rest is pasted (#353)
  zs_stop
  zs_start $SLOW_TIMEOUTS || return
  zs_reset 'ab' 2 i
  zs_send $'\e'
  zs_sleep 0.1
  raw $'[200~j\e[201~'"$PASTE$PASTE"
  assert_eq "$zs_buffer:$zs_mode" 'abjjj:i'
  zs_stop
  setup_file
}

test_bracketed_paste_through_widget_calling_dot_widget() {
  # A bracketed-paste that pastes with `zle .$WIDGET`, as zsh's
  # bracketed-paste-url-magic does (set up by Zim and Prezto), must run as
  # bracketed-paste, not as the widget that called it
  zs_stop
  zs_start 'my_paste() { zle .$WIDGET -- "$@" && BUFFER+=" <pasted>" }' \
    'zle -N bracketed-paste my_paste' || return
  zs_reset 'ab' 2 i
  raw "$PASTE"
  assert_eq "$zs_buffer:$zs_mode" 'abj <pasted>:i'
  zs_stop
  setup_file
}

test_arrow_keys_move_in_insert_mode() {
  zs_reset 'abc' 1 i
  raw $'\e[C'
  assert_eq "$zs_cursor" 2 "Right (CSI)"
  raw $'\eOD'
  assert_eq "$zs_cursor" 1 "Left (SS3)"
  assert_eq "$zs_mode" i
}

test_arrow_up_recalls_history() {
  zs_run 'print first-entry'
  zs_reset '' 0 i
  raw $'\e[A'
  assert_eq "$zs_buffer" 'print first-entry' "Up (CSI)"
  assert_eq "$zs_mode" i
  zs_reset '' 0 i
  raw $'\eOA'
  assert_eq "$zs_buffer" 'print first-entry' "Up (SS3)"
  zs_reset '' 0 n
  zs_keys 'k'
  assert_eq "$zs_buffer" 'print first-entry' "k in normal mode"
}

test_backspace_and_ctrl_keys_in_insert_mode() {
  zs_reset 'foo bar' 7 i
  raw $'\x7f'
  assert_eq "$zs_buffer" 'foo ba' "Backspace"
  raw $'\x17'
  assert_eq "$zs_buffer" 'foo ' "Ctrl-W"
  raw $'\x01'
  assert_eq "$zs_cursor" 0 "Ctrl-A"
  raw $'\x05'
  assert_eq "$zs_cursor" 4 "Ctrl-E"
}

test_user_widget_on_multi_key_insert_binding() {
  zs_reset 'abc' 3 i
  zs_keys '<C-x>z'
  assert_eq "$zs_buffer" 'abc <mark>'
  assert_eq "$zs_mode" i
}

test_user_widget_on_multi_key_normal_binding() {
  zs_reset 'abc' 0 n
  zs_keys 'gz'
  assert_eq "$zs_buffer" 'abc <mark>'
}

test_user_widget_bound_lazily() {
  zs_reset 'abc' 0 n
  zs_keys 'zq'
  assert_eq "$zs_buffer" 'abc <lazy>'
}

test_lazy_bindings_keep_a_backslash_and_a_dollar() {
  # Bound before normal mode first starts (a lazy binding, which is run
  # by eval later): \\q (bindkey's notation for \q) and $q as given, not
  # q and the value of $q
  zs_reset 'abc' 0 n
  zs_keys '<bslash>q'
  assert_eq "$zs_buffer" 'abc <mark>' '\q'
  zs_reset 'abc' 0 n
  zs_keys '$q'
  assert_eq "$zs_buffer" 'abc <mark>' '$q'
  # (not q itself, which the \ was lost from)
  zs_run 'bindkey -M vicmd -- q'
  assert_contains "$ZS_OUT" '"q" undefined-key'
}

test_text_object_with_a_backslash_in_its_keys() {
  # i\q after an operator: looked up as typed (i, \ and q), not as
  # bindkey's notation (\q: q)
  zs_reset 'abc def' 2 n
  zs_keys 'di<bslash>q'
  assert_eq "$zs_buffer" '' 'di\q'
}

test_prefix_of_user_binding_still_works_alone() {
  # g is a prefix of gz; gg must still go to the first line
  zs_reset $'one\ntwo' 5 n
  zs_keys 'gg'
  assert_eq "$zs_cursor" 0
}

test_custom_insert_escape_key() {
  zs_stop
  zs_start 'ZVM_VI_INSERT_ESCAPE_BINDKEY=jk' || return
  zs_reset 'abc' 3 i
  zs_keys 'jk'
  assert_eq "$zs_buffer" 'abc' "jk is not inserted"
  assert_eq "$zs_mode" n
  zs_reset 'abc' 3 i
  zs_keys 'jx'
  assert_eq "$zs_buffer" 'abcjx' "j alone is still typed"
  assert_eq "$zs_mode" i
  zs_reset 'abc' 3 i
  zs_keys '<Esc>'
  assert_eq "$zs_mode" n "Esc still works"
  zs_stop
  setup_file
}

test_double_function_key_binding() {
  # <F2><F2> (Esc O Q twice) typed as two presses: on the NEX engine,
  # F2 alone, bound to nothing, didn't wait for the second one (#18).
  # (a longer timeout than the 0.1s between the keys, for slow machines)
  zs_stop
  zs_start 'ZVM_KEYTIMEOUT=1' 'function hit { BUFFER=HIT }; zle -N hit' \
    "bindkey -M viins '^[OQ^[OQ' hit" \
    "function zvm_after_lazy_keybindings { zvm_bindkey vicmd '^[OQ^[OQ' hit }" ||
    return
  zs_reset 'abc' 3 i
  zs_send $'\eOQ'; zs_sleep 0.1; zs_send $'\eOQ'
  zs_dump
  assert_eq "$zs_buffer:$zs_mode" HIT:i "<F2><F2> in insert mode"
  zs_reset 'abc' 0 n
  zs_send $'\eOQ'; zs_sleep 0.1; zs_send $'\eOQ'
  zs_dump
  assert_eq "$zs_buffer" HIT "<F2><F2> in normal mode"
  # F2 alone does nothing, then or with a key typed after it
  zs_reset 'abc' 3 i
  zs_send $'\eOQ'; zs_sleep 0.1; zs_send x
  zs_dump
  assert_eq "$zs_buffer:$zs_mode" abcx:i "F2 then x"
  zs_reset 'abc' 3 i
  zs_send $'\eOQ'; zs_sleep 1.5; zs_send x
  zs_dump
  assert_eq "$zs_buffer:$zs_mode" abcx:i "F2, a pause, then x"
  zs_stop
  setup_file
}

test_several_escape_keys() {
  # Several escape keys of a mode, separated by spaces (#79)
  zs_stop
  zs_start "ZVM_VI_INSERT_ESCAPE_BINDKEY='jk kj'" || return
  local k
  for k in jk kj '<Esc>'; do
    zs_reset 'abc' 3 i
    zs_keys "$k"
    assert_eq "$zs_buffer:$zs_mode" abc:n "$k leaves insert mode"
  done
  zs_reset 'abc' 3 i
  zs_keys 'jxkx'
  assert_eq "$zs_buffer:$zs_mode" abcjxkx:i "j and k alone are still typed"
  zs_reset 'ab' 0 n
  zs_keys '3aXkj'
  assert_eq "$zs_buffer:$zs_mode" aXXXb:n "a count insert left with kj"
  zs_stop
  # (for all modes)
  zs_start "ZVM_VI_ESCAPE_BINDKEY='jk kj'" || return
  for k in jk kj; do
    zs_reset 'abc' 3 i
    zs_keys "$k"
    assert_eq "$zs_buffer:$zs_mode" abc:n "$k leaves insert mode"
    zs_reset 'abc' 0 n
    zs_keys "vl$k"
    assert_eq "$zs_mode" n "$k leaves visual mode"
  done
  zs_reset $'a\nb\nc' 0 n
  zs_keys 'j'
  assert_eq "$zs_cursor:$zs_mode" 2:n "j still moves down in normal mode"
  zs_stop
  setup_file
}

test_escape_key_for_all_modes_leaves_normal_mode_keys_alone() {
  # ZVM_VI_ESCAPE_BINDKEY=jj sets the escape key of operator-pending mode
  # too, which was bound in normal mode: j waited for another j there,
  # and jj did nothing (#240)
  zs_stop
  zs_start 'ZVM_VI_ESCAPE_BINDKEY=jj' || return
  zs_reset $'a\nb\nc\nd' 0 n
  zs_keys 'jj'
  assert_eq "$zs_cursor:$zs_mode" 4:n "jj moves down twice"
  # (nothing longer than j is bound in normal mode, so j doesn't wait)
  zs_reset '' 0 i
  zs_eval 'BUFFER=${(M)${(f)"$(bindkey -M vicmd)"}:#"jj"*}'
  assert_eq "$zs_buffer" '' "jj isn't bound in normal mode"
  zs_reset $'a\nb\nc\nd' 0 n
  zs_keys 'dj'
  assert_eq "${zs_buffer//$'\n'/|}" 'c|d' "dj"
  zs_reset 'abc' 3 i
  zs_keys 'jj'
  assert_eq "$zs_buffer:$zs_mode" abc:n "jj still leaves insert mode"
  zs_reset 'abc' 0 n
  zs_keys 'vljj'
  assert_eq "$zs_mode" n "and visual mode"
  zs_stop
  setup_file
}

test_escape_key_for_all_modes_set_in_the_config_function() {
  # The escape key of each mode came from ZVM_VI_ESCAPE_BINDKEY before
  # zvm_config ran, so setting it there did nothing (#214)
  zs_stop
  zs_start 'function zvm_config { ZVM_VI_ESCAPE_BINDKEY=jk }' || return
  zs_reset 'abc' 3 i
  zs_keys 'jk'
  assert_eq "$zs_buffer:$zs_mode" abc:n "jk leaves insert mode"
  zs_reset 'abc' 0 n
  zs_keys 'vljk'
  assert_eq "$zs_mode" n "and visual mode"
  zs_reset 'abc' 3 i
  zs_keys '<Esc>'
  assert_eq "$zs_mode" n "Esc still works"
  zs_stop
  setup_file
}

test_count_insert_with_custom_escape_key() {
  zs_stop
  zs_start 'ZVM_VI_INSERT_ESCAPE_BINDKEY=jk' || return
  zs_reset 'ab' 0 n
  zs_keys '3aXjk'
  assert_eq "$zs_buffer" 'aXXXb'
  assert_eq "$zs_mode" n
  zs_keys 'u'
  assert_eq "$zs_buffer" 'ab' "one u undoes the copies too"
  zs_stop
  setup_file
}

test_custom_insert_escape_key_of_punctuation() {
  # A first key that isn't a letter or digit is typed too when no
  # second one follows in time (#262)
  zs_stop
  zs_start 'ZVM_VI_INSERT_ESCAPE_BINDKEY=,,' || return
  zs_reset 'abc' 3 i
  zs_keys ',,'
  assert_eq "$zs_buffer" 'abc' ",, is not inserted"
  assert_eq "$zs_mode" n
  zs_reset 'abc' 3 i
  zs_send ,
  zs_sleep 1
  zs_dump
  assert_eq "$zs_buffer" 'abc,' ", alone is typed after the timeout"
  assert_eq "$zs_mode" i
  zs_reset 'abc' 3 i
  zs_keys ',x'
  assert_eq "$zs_buffer" 'abc,x' ", then another key types both"
  zs_stop
  setup_file
}

test_esc_and_next_key_at_once_in_visual_mode() {
  # Esc read together with the next key (typed fast, a slow machine):
  # leave visual mode, then run that key in normal mode, as zle does
  zs_reset $'abcd\nef' 1 n
  zs_keys 'v'
  raw $'\ex'
  assert_eq "$zs_buffer:$zs_mode:$zs_cursor" $'acd\nef:n:1' "v, Esc x"
  zs_reset $'abcd\nef' 1 n
  zs_keys 'V'
  raw $'\ex'
  assert_eq "$zs_buffer:$zs_mode:$zs_cursor" $'acd\nef:n:1' "V, Esc x"
  zs_reset $'abcd\nef' 1 n
  zs_keys '<C-v>$'
  raw $'\ex'
  assert_eq "$zs_buffer:$zs_mode:$zs_cursor" $'abc\nef:n:2' "Ctrl-V, Esc x"
  zs_reset $'abcd\nef' 1 n
  zs_keys '<C-v>$'
  # (Esc and the state read)
  zs_send $'\e'; zs_dump
  assert_eq "$zs_mode" n "Ctrl-V, Esc"
}

# ctrl-w deletes words as Vim does (the cases in tests/vim/insert.cases),
# and still into the kill ring, as zle's own kills: ctrl-y puts back the
# text of consecutive ctrl-w together
test_ctrl_w_kills_for_ctrl_y() {
  zs_reset 'ls ~/ | grep' 12 i
  zs_keys '<C-w><C-w>'
  assert_eq "$zs_buffer" 'ls ~/ '
  zs_keys '<C-y>'
  assert_eq "$zs_buffer" 'ls ~/ | grep' 'ctrl-y'
  zs_reset '' 0 i
  zs_keys '<C-w>'
  assert_eq "$zs_buffer" '' 'nothing before the cursor'
}

# ctrl-u and ctrl-k in insert mode go to the kill ring too, as in zle's
# emacs mode and readline: ctrl-y puts the text back (#189)
test_ctrl_u_and_ctrl_k_kill_for_ctrl_y() {
  zs_reset 'echo foo bar' 9 i
  zs_keys '<C-u>'
  assert_eq "$zs_buffer" 'bar' 'ctrl-u'
  zs_keys '<C-e><C-y>'
  assert_eq "$zs_buffer" 'barecho foo ' 'ctrl-u, ctrl-y'
  zs_reset 'echo foo bar' 5 i
  zs_keys '<C-k>'
  assert_eq "$zs_buffer" 'echo ' 'ctrl-k'
  zs_keys '<C-a><C-y>'
  assert_eq "$zs_buffer" 'foo barecho ' 'ctrl-k, ctrl-y'
  # The kill before stays in the ring, for yank-pop
  zs_reset 'one two' 7 i
  zs_keys '<C-w><C-u><C-y>'
  assert_eq "$zs_buffer" 'one ' 'ctrl-w, ctrl-u, ctrl-y'
  zs_eval 'print -r -- "$killring[1]" > $ZT_DIR/killring'
  assert_eq "$(<$ZS_DIR/killring)" 'two' 'the ctrl-w kill, next in the ring'
  # Nothing to delete: the kill ring stays as it was
  zs_reset 'abc' 3 i
  zs_keys '<C-w><C-k><C-y>'
  assert_eq "$zs_buffer" 'abc' 'ctrl-k at the end of the line'
}

# leader <ZVM_LEADER> <keys>  -- a session binding <Leader>x (and
# <leader>y) to my_mark, then keys typed in normal mode
leader() {
  zs_start 'my_mark() { BUFFER+=" <mark>" }' \
    ${1:+"ZVM_LEADER=${(q)1}"} \
    'zvm_after_init_commands+=(
       "zvm_define_widget my_mark"
       "zvm_bindkey vicmd \"<Leader>x\" my_mark"
       "zvm_bindkey vicmd \"<leader>y\" my_mark")' || return
  zs_reset 'a' 0 n
  zs_keys "$2"
}

test_leader_is_a_backslash_by_default() {
  leader '' '<bslash>x'
  assert_eq "$zs_buffer" 'a <mark>' '\x'
  zs_reset 'a' 0 n
  zs_keys '<bslash>y'
  assert_eq "$zs_buffer" 'a <mark>' '<leader> in any case'
}

test_leader_from_zvm_leader() {
  leader ' ' ' x'
  assert_eq "$zs_buffer" 'a <mark>' 'Space x'
  leader ',' ',x'
  assert_eq "$zs_buffer" 'a <mark>' ',x'
  leader '^' '^x'
  assert_eq "$zs_buffer" 'a <mark>' '^ (special to bindkey) x'
}
