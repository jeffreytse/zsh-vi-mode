# The example extensions (examples/): ai (gA and :Ai, with a fake AI),
# argument (the ia and aa text objects), calc (g={motion} works out
# arithmetic), capture (:Capture keeps the output of the line in a
# register), case (crs, crc, crk, cru convert names), danger (risky
# commands highlighted as you type), exchange (cx{motion} swaps two
# texts), replace (gr{motion} replaces text with a register), sudo (gS)
# and toggle (Ctrl-A and Ctrl-X cycle words such as GET and POST)

source $ZT_ROOT/tests/lib/session.zsh

EXAMPLES=(ai argument calc capture case danger exchange replace sudo toggle)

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

# --- calc ----------------------------------------------------------------

test_calc_works_out_arithmetic() {
  zs_reset 'dd bs=1024*64 count=2' 6 n
  zs_keys 'g=iW'
  assert_eq "$zs_buffer" 'dd bs=65536 count=2' "only the expression"
  zs_reset 'sleep $((60*15)) && echo 7/2' 0 n
  zs_keys 'g=='
  assert_eq "$zs_buffer" 'sleep $((900)) && echo 3.5' "the line, with decimals"
  zs_reset 'a 1+1 b 2*3' 2 n
  zs_keys 'g=iWWW.'
  assert_eq "$zs_buffer" 'a 2 b 6' ". repeats it"
  zs_reset 'ls -la' 0 n
  zs_keys 'g=='
  assert_eq "$zs_buffer" 'ls -la' "nothing to work out"
}

# --- capture -------------------------------------------------------------

# Wait until a register has some text (the command runs in the background)
wait_register() {
  local -F until=$(( EPOCHREALTIME + 3 ))
  while (( EPOCHREALTIME < until )); do
    zs_eval "out=\${ZVM_REGISTERS[$1]}"
    [[ -n ${zs_v[out]} ]] && return 0
    zs_sleep 0.05
  done
  return 1
}

test_capture_keeps_the_output() {
  zs_reset 'print -r -- abc123' 0 n
  zs_keys ':Capture a<CR>'
  assert_true wait_register a
  assert_eq "${zs_v[out]}" 'abc123' "one line, as text"
  assert_eq "$zs_buffer" 'print -r -- abc123' "the line stays"
  zs_keys 'Sgit show <Esc>"ap'
  assert_eq "$zs_buffer" 'git show abc123' "put in the next command"
}

test_capture_lines() {
  zs_reset 'print -l one two' 0 n
  zs_keys ':Capture b<CR>'
  assert_true wait_register b
  assert_eq "${zs_v[out]}" $'one\ntwo\n' "whole lines"
}

# --- case ----------------------------------------------------------------

test_case_converts_names() {
  zs_reset 'export myApiKey=1' 8 n
  zs_keys 'cruiw'
  assert_eq "$zs_buffer" 'export MY_API_KEY=1' "cru"
  zs_keys 'crsiw'
  assert_eq "$zs_buffer" 'export my_api_key=1' "crs"
  zs_keys 'crciw'
  assert_eq "$zs_buffer" 'export myApiKey=1' "crc"
  zs_reset 'run --dry_run' 4 n
  zs_keys 'crkiW'
  assert_eq "$zs_buffer" 'run --dry-run' "crk keeps the dashes of an option"
  zs_reset 'a_b c_d' 0 n
  zs_keys 'crciww.'
  assert_eq "$zs_buffer" 'aB cD' ". repeats it"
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

# --- toggle --------------------------------------------------------------

test_toggle_cycles_words() {
  zs_reset 'curl -X GET api' 8 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'curl -X POST api' "Ctrl-A"
  zs_keys '<C-x><C-x>'
  assert_eq "$zs_buffer" 'curl -X DELETE api' "Ctrl-X goes round"
  zs_reset 'deploy --env dev' 13 n
  zs_keys '2<C-a>'
  assert_eq "$zs_buffer" 'deploy --env prod' "a count, in lowercase"
  zs_reset 'Debug' 0 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'Info' "a capital first is kept"
}

test_toggle_groups_of_your_own() {
  zs_eval 'TOGGLE_GROUPS+=("red green blue")'
  zs_reset 'color red' 6 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'color green'
  zs_reset 'echo true' 5 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'echo false' "the built-in switches still work"
}
