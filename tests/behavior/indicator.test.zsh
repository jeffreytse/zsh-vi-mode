# A custom vi mode indicator, as the README shows it: a mode hook sets
# a variable that the prompt (left and right) shows. The prompt must show
# the current mode from the first line on, after every mode switch, and
# on each new line.

source $ZT_ROOT/tests/lib/session.zsh

INDICATOR_CASE='case $ZVM_MODE in
    $ZVM_MODE_NORMAL) IND=NORMAL;;
    $ZVM_MODE_INSERT) IND=INSERT;;
    $ZVM_MODE_VISUAL) IND=VISUAL;;
    $ZVM_MODE_VISUAL_LINE) IND=V-LINE;;
    $ZVM_MODE_REPLACE) IND=REPLACE;;
  esac'
INDICATOR_PROMPT='setopt prompt_subst
PS1='\''<${IND:-none}> '\''
RPS1='\''[${IND:-none}]'\'

# The README's way: the plugin runs a zvm_after_select_vi_mode function
INDICATOR_FUNCTION="$INDICATOR_PROMPT
function zvm_after_select_vi_mode() {
  $INDICATOR_CASE
}"

# The same with the hook list
INDICATOR_HOOK="$INDICATOR_PROMPT
function my_indicator() {
  $INDICATOR_CASE
}
zvm_after_select_vi_mode_commands+=(my_indicator)"

teardown() { zs_stop }

# assert_shown <mode> <what>  -- the last prompt drawn in ZS_OUT shows
# the mode, on the left and on the right
assert_shown() {
  local -a left=(${(M)${(s:<:)ZS_OUT}:#[A-Z-]##\> *})
  local -a right=(${(M)${(s:[:)ZS_OUT}:#[A-Z-]##\]*})
  local shown="${${left[-1]%%>*}:-nothing} / ${${right[-1]%%\]*}:-nothing}"
  assert_eq "$shown" "$1 / $1" "$2"
}

# switch_to <keys> <mode>  -- the prompt shows the mode after the keys
switch_to() {
  zs_mark
  zs_send $1
  zs_wait_output "[$2]" || return
  # Let any later redraw arrive (no state read: replace mode would
  # take its key as text)
  zs_settle
  assert_shown $2 "after $(zt_show "$1")"
}

# new_line_from <mode>  -- accept a line from the mode (i/n), then read
# the new line's prompt
new_line_from() {
  zs_reset 'true' 4 $1
  zs_mark
  zs_send $'\r'
  zs_sleep 0.3
  zs_dump
}

test_first_prompt_shows_insert_mode() {
  zs_start "$INDICATOR_FUNCTION" || return
  assert_shown INSERT "the first prompt"
}

test_first_prompt_shows_normal_mode() {
  zs_start "$INDICATOR_FUNCTION" 'ZVM_LINE_INIT_MODE=n' || return
  assert_shown NORMAL "the first prompt"
}

test_follows_every_mode() {
  zs_start "$INDICATOR_FUNCTION" || return
  zs_reset 'echo hello world' 4 i
  switch_to $'\e' NORMAL
  switch_to v VISUAL
  switch_to $'\e' NORMAL
  switch_to V V-LINE
  switch_to $'\e' NORMAL
  switch_to R REPLACE
  switch_to $'\e' NORMAL
  switch_to cw INSERT
  switch_to $'\e' NORMAL
  switch_to a INSERT
}

test_new_line_starts_in_insert_mode() {
  zs_start "$INDICATOR_FUNCTION" || return
  new_line_from n
  assert_eq "$zs_mode" i
  assert_shown INSERT "a new line after one left in normal mode"
}

test_new_line_starts_in_normal_mode() {
  zs_start "$INDICATOR_FUNCTION" 'ZVM_LINE_INIT_MODE=n' || return
  new_line_from i
  assert_eq "$zs_mode" n
  assert_shown NORMAL "a new line after one left in insert mode"
}

test_new_line_keeps_last_mode() {
  zs_start "$INDICATOR_FUNCTION" 'ZVM_LINE_INIT_MODE=' || return
  new_line_from n
  assert_shown NORMAL "a new line after one left in normal mode"
  new_line_from i
  assert_shown INSERT "a new line after one left in insert mode"
}

test_hook_list_indicator() {
  zs_start "$INDICATOR_HOOK" || return
  assert_shown INSERT "the first prompt"
  zs_reset 'echo hi' 7 i
  switch_to $'\e' NORMAL
  switch_to v VISUAL
  new_line_from n
  assert_shown INSERT "a new line after one left in normal mode"
}

# A prompt drawn from $KEYMAP and $ZLE_STATE, as Powerlevel10k's is (#357):
# replace mode shows as in zsh's own R (an insert keymap, overwriting),
# and normal mode again after it
KEYMAP_PROMPT='setopt prompt_subst
PS1='\''<${KEYMAP:-none}${${(M)ZLE_STATE:#*overwrite*}:+/OWR}> '\''
RPS1='

test_replace_mode_in_a_prompt_from_the_keymap() {
  zs_start "$KEYMAP_PROMPT" || return
  zs_reset 'abcd' 0 n
  zs_mark
  zs_send R
  zs_wait_output '<viins/OWR>' || return
  zs_send XY
  zs_mark
  zs_send $'\e'
  zs_wait_output '<vicmd>' || return
  zs_settle
  zs_dump
  assert_eq "$zs_buffer:$zs_cursor:$zs_mode" 'XYcd:1:n' "the text and cursor after R"
  assert_eq "${${ZS_OUT##*<}%%>*}" vicmd "the last prompt drawn"
  # . repeats it
  zs_keys 'l.'
  assert_eq "$zs_buffer:$zs_cursor" 'XYXY:3'
}
