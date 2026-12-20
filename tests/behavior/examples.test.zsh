# The example extensions (examples/): ai (gA and :Ai, with a fake AI),
# capture (:Capture keeps the output of the line in a register), danger
# (risky commands highlighted as you type) and sudo (gS)

source $ZT_ROOT/tests/lib/session.zsh

EXAMPLES=(ai capture danger sudo)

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

# --- sudo ----------------------------------------------------------------

test_sudo_toggles() {
  zs_reset 'apt update' 4 n
  zs_keys 'gS'
  assert_eq "$zs_buffer" 'sudo apt update'
  assert_eq "$zs_cursor" 9 "the cursor stays on its character"
  zs_keys '.'
  assert_eq "$zs_buffer" 'apt update' ". takes it away again"
}
