# Extensions: the ZVM_EXTENSIONS lifecycle (setup, failures contained,
# disabling, minimum version), who defined what (zvm_whence, :verbose),
# conflict warnings, and the report.

source $ZT_ROOT/tests/lib/session.zsh

typeset -g EXT_DIR=

setup() {
  EXT_DIR=$(mktemp -d "${TMPDIR:-/tmp}/zvm-ext.XXXXXX")
  # An extension binding gA in normal mode and adding :Shout
  cat > $EXT_DIR/upper.zsh <<'X'
upper_line() { BUFFER=${(U)BUFFER} }
shout_cmd() { BUFFER="$BUFFER!" }
upper_setup() {
  zvm_define_widget upper_line
  zvm_bindkey vicmd gA upper_line
  zvm_define_command Shout shout_cmd
}
ZVM_EXTENSIONS+=('upper 1.0.0 upper_setup')
X
  # One failing in its setup, with an error
  cat > $EXT_DIR/broken.zsh <<'X'
broken_setup() { local x=${no_such_var:?broken on purpose} }
ZVM_EXTENSIONS+=('broken 0.1.0 broken_setup')
X
  # One taking w in normal mode, and gA from upper
  cat > $EXT_DIR/greedy.zsh <<'X'
greedy_w() { BUFFER=greedy }
greedy_setup() {
  zvm_define_widget greedy_w
  zvm_bindkey vicmd w greedy_w
  zvm_bindkey vicmd gA greedy_w
}
ZVM_EXTENSIONS+=('greedy 2.0.0 greedy_setup')
X
  # One needing a later zsh-vi-mode
  cat > $EXT_DIR/future.zsh <<'X'
future_setup() { BUFFER=future }
ZVM_EXTENSIONS+=('future 1.0.0 future_setup 99.0.0')
X
}

teardown() {
  ZS_DUMP_VARS=()
  zs_stop
  command rm -rf $EXT_DIR
}

load() {
  local f
  for f; do print -r -- "source ${(q)EXT_DIR}/$f.zsh"; done
}

test_extension_sets_up_at_init() {
  ZS_DUMP_VARS=(st)
  zs_start "$(load upper)" || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gA'
  assert_eq "$zs_buffer" 'ABC' "its key"
  zs_keys ':Shout<CR>'
  assert_eq "$zs_buffer" 'ABC!' "its command"
  zs_eval 'st=${ZVM_EXTENSION_STATUS[upper]}'
  assert_eq "${zs_v[st]}" ok
}

test_extension_loaded_before_zvm() {
  # (ZVM_EXTENSIONS set before the plugin is sourced: kept)
  zs_start "$(load upper)" || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gA'
  assert_eq "$zs_buffer" 'ABC'
}

test_extension_loaded_after_zvm_in_sourcing_mode() {
  ZS_POST_SETUP=("$(load upper)")
  zs_start 'ZVM_INIT_MODE=sourcing' || return
  ZS_POST_SETUP=()
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gA'
  assert_eq "$zs_buffer" 'ABC' "set up at the next prompt"
}

test_failing_extension_is_contained() {
  ZS_DUMP_VARS=(st)
  zs_start "$(load broken upper)" || return
  assert_contains "$ZS_OUT" "extension 'broken' failed to set up (status 1)"
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gA'
  assert_eq "$zs_buffer" 'ABC' "the next extension still loads"
  zs_eval 'st=${ZVM_EXTENSION_STATUS[broken]}'
  assert_eq "${zs_v[st]}" 'failed (status 1)'
  zs_keys '0dw'
  assert_eq "$zs_buffer" '' "and zsh-vi-mode works"
}

test_extension_needing_a_later_version() {
  ZS_DUMP_VARS=(st)
  zs_start "$(load future)" || return
  assert_contains "$ZS_OUT" "extension 'future' needs zsh-vi-mode >= 99.0.0"
  zs_eval 'st=${ZVM_EXTENSION_STATUS[future]}'
  assert_eq "${zs_v[st]}" 'needs zsh-vi-mode >= 99.0.0'
}

test_disabled_extensions() {
  ZS_DUMP_VARS=(st)
  zs_start "$(load upper broken)" 'ZVM_DISABLED_EXTENSIONS=(broken)' || return
  assert_not_contains "$ZS_OUT" "failed to set up"
  zs_eval 'st="${ZVM_EXTENSION_STATUS[broken]} ${ZVM_EXTENSION_STATUS[upper]}"'
  assert_eq "${zs_v[st]}" 'disabled ok'
  zs_start "$(load upper broken)" 'ZVM_DISABLED_EXTENSIONS=(all)' || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gA'
  assert_eq "$zs_buffer" 'abc' "(all): none of them"
}

test_whence_names_the_extension_and_what_it_replaced() {
  ZS_DUMP_VARS=(out)
  zs_start "$(load greedy)" || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>'
  zs_eval 'out=$(zvm_whence vicmd w)'
  assert_contains "${zs_v[out]}" "vicmd 'w' runs the widget greedy_w"
  # (zsh >= 5.4 knows where functions come from)
  if (( ${+functions_source} )); then
    assert_contains "${zs_v[out]}" "function greedy_w, from ${EXT_DIR:A}/greedy.zsh"
  fi
  assert_contains "${zs_v[out]}" "defined by greedy, at ${EXT_DIR:A}/greedy.zsh:4"
  assert_contains "${zs_v[out]}" "replaced vi-forward-word (zsh-vi-mode)"
}

test_whence_for_keys_zvm_defined() {
  ZS_DUMP_VARS=(out)
  zs_start || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>'
  zs_eval 'out=$(zvm_whence vicmd gx)'
  assert_contains "${zs_v[out]}" "runs the widget zvm_open_under_cursor"
  assert_contains "${zs_v[out]}" "no record"
}

test_whence_for_the_user_and_commands() {
  ZS_DUMP_VARS=(out)
  zs_start "$(load upper)" 'my_w() { BUFFER=mine }' \
    'zvm_after_init() { zvm_define_widget my_w; zvm_bindkey viins "^Xm" my_w; }' \
    'zvm_after_init_commands+=("zvm_bindkey viins ^Xn my_w")' || return
  zs_eval 'out=$(zvm_whence viins "^Xm")'
  # (the session's HOME is its directory: maybe written ~/rc.zsh)
  assert_match "${zs_v[out]}" "*defined by user, at *rc.zsh:<->*" \
    "a hook function: where its call is"
  zs_eval 'out=$(zvm_whence viins "^Xn")'
  assert_contains "${zs_v[out]}" "defined by user, at zvm_after_init_commands" \
    "a hook's command line: the hook"
  zs_eval 'out=$(zvm_whence :Shout)'
  assert_contains "${zs_v[out]}" ":Shout runs the function shout_cmd"
  assert_contains "${zs_v[out]}" "defined by upper, at ${EXT_DIR:A}/upper.zsh:6"
}

test_verbose_command() {
  zs_start "$(load upper)" || return
  zs_reset 'abc' 0 n
  zs_mark
  zs_keys ':verbose gA<CR>'
  assert_contains "$ZS_OUT" "vicmd 'gA' runs the widget upper_line"
  zs_mark
  zs_keys ':verbose :Shout<CR>'
  assert_contains "$ZS_OUT" ":Shout runs the function shout_cmd"
  assert_eq "$zs_buffer" 'abc' "nothing changed"
}

test_conflict_between_extensions_warns() {
  ZS_DUMP_VARS=(out)
  zs_start "$(load upper greedy)" || return
  assert_contains "$ZS_OUT" "'greedy' replaces vicmd key 'gA' of 'upper'"
  zs_eval 'out=$(zvm_whence vicmd gA)'
  assert_contains "${zs_v[out]}" "replaced upper_line (upper)"
  zs_start "$(load upper greedy)" 'ZVM_QUIET_CONFLICTS=true' || return
  assert_not_contains "$ZS_OUT" "replaces vicmd key"
}

test_user_overriding_an_extension_is_quiet() {
  zs_start "$(load upper)" 'other() { BUFFER=other }' \
    'zvm_after_init() { zvm_define_widget other; zvm_bindkey vicmd gA other; }' || return
  assert_not_contains "$ZS_OUT" "replaces"
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gA'
  assert_eq "$zs_buffer" other "the user's binding wins"
}

test_report_lists_extensions() {
  zs_start "$(load upper broken)" || return
  zs_run 'zvm_system_report'
  assert_contains "$ZS_OUT" "- Extensions:"
  assert_contains "$ZS_OUT" "  - broken 0.1.0: failed (status 1)"
  assert_contains "$ZS_OUT" "  - upper 1.0.0: ok, 2 definitions"
}
