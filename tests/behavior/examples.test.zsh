# The example extensions (examples/): ai (gA and :Ai, with a fake AI),
# argument (the ia and aa text objects), danger (risky commands
# highlighted as you type), exchange (cx{motion} swaps two texts), replace
# (gr{motion} replaces text with a register) and sudo (gS)

source $ZT_ROOT/tests/lib/session.zsh

EXAMPLES=(ai argument danger exchange replace sudo)

setup_file() {
  ZS_DUMP_VARS=(out)
  local name
  # (a fake AI: it answers "fixed: " and the last line of the prompt, in a
  # Markdown block, as AI tools often do)
  local -a args=('function fake_ai() {
    local p=$(cat); print -r -- $'"'"'```zsh\nfixed: '"'"'"${p##*$'"'"'\n'"'"'}"$'"'"'\n```'"'"'; }
    AI_COMMAND=(fake_ai)')
  for name in $EXAMPLES; do
    args+=("source ${(q)ZT_ROOT}/examples/$name/$name.plugin.zsh")
  done
  zs_start "${args[@]}"
}
teardown_file() { zs_stop; }

test_they_load() {
  zs_run 'print -r -- "status=${(j:,:)${(@kv)ZVM_EXTENSION_STATUS}}"'
  local name
  for name in $EXAMPLES; do
    assert_match "$ZS_OUT" "*status=*$name,ok*" "$name loads"
  done
}

# Wait for the answer of the AI (a background job)
wait_buffer() {
  local -F until=$(( EPOCHREALTIME + 3 ))
  while (( EPOCHREALTIME < until )); do
    zs_eval ':'
    [[ $zs_buffer == $1 ]] && return 0
    zs_sleep 0.05
  done
  return 1
}

# --- ai ------------------------------------------------------------------

test_ai_fixes_the_line() {
  zs_reset 'gti status' 0 n
  zs_keys 'gA'
  assert_true wait_buffer 'fixed: gti status' "the answer, without the Markdown"
  zs_keys 'u'
  assert_eq "$zs_buffer" 'gti status' "u undoes it"
}

test_ai_writes_a_command() {
  zs_reset '' 0 n
  zs_keys ':Ai list big files<CR>'
  assert_true wait_buffer 'fixed: list big files'
}

# --- argument ------------------------------------------------------------

test_argument_text_objects() {
  zs_reset $'echo "hello world" \'a b\' end' 8 n
  zs_keys 'cia"x"<Esc>'
  assert_eq "$zs_buffer" $'echo "x" \'a b\' end' 'cia: the whole quoted argument'
  zs_keys 'Wdaa'
  assert_eq "$zs_buffer" 'echo "x" end' 'daa: with the space after it'
  zs_keys '$daa'
  assert_eq "$zs_buffer" 'echo "x"' 'daa on the last one: with the space before it'
  zs_reset 'ls   -la' 3 n
  zs_keys 'yia'
  zs_eval 'out=$CUTBUFFER'
  assert_eq "${zs_v[out]}" '-la' 'on a space: the next argument'
  zs_reset 'echo foo bar' 5 n
  zs_keys 'diw'
  assert_eq "$zs_buffer" 'echo  bar' "the built-in iw still works"
}

# --- danger --------------------------------------------------------------

danger_highlights() {
  zs_eval 'out=${(j:,:)${(M)region_highlight:#* fg=red,bold,underline}}'
  REPLY=${zs_v[out]}
}

test_danger_warns_as_you_type() {
  local REPLY
  zs_reset '' 0 i
  zs_mark
  zs_keys 'ls; rm -rf ~/old'
  danger_highlights
  assert_eq "$REPLY" '4 10 fg=red,bold,underline' "the risky part"
  assert_contains "$ZS_OUT" 'rm -rf deletes everything under it'
  zs_keys '<Esc>0wwwdw'
  danger_highlights
  assert_eq "$REPLY" '' "gone with it"
  zs_reset '' 0 i
  zs_keys 'git push origin main --force'
  danger_highlights
  assert_eq "$REPLY" '0 28 fg=red,bold,underline'
}

# --- exchange ------------------------------------------------------------

test_exchange_two_words() {
  zs_reset 'cp foo bar' 3 n
  zs_keys 'cxiw'
  assert_eq "$zs_buffer" 'cp foo bar' "marked only"
  zs_keys 'wcxiw'
  assert_eq "$zs_buffer" 'cp bar foo' "swapped"
  zs_reset 'cp foo bar' 7 n
  zs_keys 'cxiwbcxiw'
  assert_eq "$zs_buffer" 'cp bar foo' "the other way round"
}

test_exchange_lines_and_clear() {
  zs_reset $'one\ntwo' 0 n
  zs_keys 'cxxjcxx'
  assert_eq "$zs_buffer" $'two\none' "cxx"
  zs_reset 'a b c' 0 n
  zs_keys 'cxiwcxcwcxiw'
  assert_eq "$zs_buffer" 'a b c' "cxc forgets the first"
  zs_keys 'wcxiw'
  assert_eq "$zs_buffer" 'a c b'
}

# --- replace -------------------------------------------------------------

test_replace_a_word_with_a_register() {
  zs_reset 'echo foo bar' 5 n
  zs_eval 'zvm_register_set a "X"'
  zs_keys '"agriw'
  assert_eq "$zs_buffer" 'echo X bar'
  zs_keys 'w.'
  assert_eq "$zs_buffer" 'echo X X' ". with the same register"
}

test_replace_keeps_the_register() {
  zs_reset 'echo foo bar' 0 n
  zs_keys 'yiwwgriw'
  assert_eq "$zs_buffer" 'echo echo bar'
  zs_keys 'wgriw'
  assert_eq "$zs_buffer" 'echo echo echo' "the text replaced didn't go into it"
}

test_replace_lines_and_selection() {
  zs_reset $'a\nb\nc' 0 n
  zs_eval 'zvm_register_set \" "new" line'
  zs_keys 'jgrr'
  assert_eq "$zs_buffer" $'a\nnew\nc' "grr"
  zs_reset 'abcdef' 1 n
  zs_eval 'zvm_register_set \" "X"'
  zs_keys 'vlgr'
  assert_eq "$zs_buffer" 'aXdef' "in visual mode"
}

# --- sudo ----------------------------------------------------------------

test_sudo_toggles() {
  zs_reset 'apt update' 4 n
  zs_keys 'gS'
  assert_eq "$zs_buffer" 'sudo apt update'
  assert_eq "$zs_cursor" 9 "the cursor stays on its character"
  zs_keys '.'
  assert_eq "$zs_buffer" 'apt update' ". takes it away again"
}
