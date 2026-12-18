# The public API (README "Public API"): each function, variable and hook
# listed there exists and works as documented. A failure here means a
# breaking change: see CONTRIBUTING.md.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  ZS_DUMP_VARS=(out)
  # (every hook function, recording that it ran)
  local h hooks=()
  for h in {before,after}_{init,lazy_keybindings,select_vi_mode}; do
    hooks+=("zvm_$h() { ran+=($h) }" "zvm_${h}_commands+=('ran+=(${h}_cmd)')")
  done
  zs_start 'typeset -ga ran' $hooks
}

teardown_file() {
  ZS_DUMP_VARS=()
  zs_stop
}

test_functions_exist() {
  local f
  for f in zvm_define_widget zvm_bindkey zvm_define_command zvm_define_operator \
    zvm_repeatable zvm_register_get zvm_register_set zvm_register_name \
    zvm_async zvm_async_cancel zvm_whence zvm_debug_log zvm_select_vi_mode \
    zvm_version zvm_system_report; do
    zs_eval "out=\${+functions[$f]}"
    assert_eq "${zs_v[out]}" 1 "$f"
  done
}

test_variables_and_mode_constants() {
  zs_eval 'out="$ZVM_MODE_NORMAL $ZVM_MODE_INSERT $ZVM_MODE_VISUAL $ZVM_MODE_VISUAL_LINE $ZVM_MODE_VISUAL_BLOCK $ZVM_MODE_REPLACE"'
  assert_eq "${zs_v[out]}" 'n i v vl vb r'
  zs_reset 'abc' 0 i
  zs_eval 'out=$ZVM_MODE'
  assert_eq "${zs_v[out]}" i "ZVM_MODE in insert mode"
  zs_keys '<Esc>'
  zs_eval 'out=$ZVM_MODE'
  assert_eq "${zs_v[out]}" n "and in normal mode"
  zs_eval 'out="${ZVM_VERSION} ${(t)ZVM_EXTENSIONS} ${(t)ZVM_EXTENSION_STATUS} ${(t)ZVM_DISABLED_EXTENSIONS} ${(t)zvm_switch_keyword_handlers} ${+ZVM_EXTENSIONS_DIR} ${+ZVM_QUIET_CONFLICTS} ${+ZVM_DEBUG} ${+ZVM_DEBUG_FILE}"'
  assert_match "${zs_v[out]}" "<->.<->.<-> array* association* array* array* 1 1 1 1"
}

test_hooks_run() {
  zs_reset 'abc' 0 i
  zs_keys '<Esc>'
  zs_eval 'out="${(j: :)ran}"'
  local h
  for h in {before,after}_{init,lazy_keybindings,select_vi_mode}; do
    assert_contains " ${zs_v[out]} " " $h " "zvm_$h"
    assert_contains " ${zs_v[out]} " " ${h}_cmd " "zvm_${h}_commands"
  done
}

test_select_vi_mode() {
  zs_reset 'abc' 0 i
  zs_eval 'zvm_select_vi_mode $ZVM_MODE_NORMAL; out=$ZVM_MODE'
  assert_eq "${zs_v[out]}" n
}

test_readme_keyword_switch_handler() {
  local code=${${"$(<$ZT_ROOT/README.md)"#*"<!-- #region keyword-switch-handlers -->"}%%"<!-- #endregion keyword-switch-handlers -->"*}
  code=${${code#*'```zsh'}%%'```'*}
  print -r -- "$code" > $ZS_DIR/handler.zsh
  zs_eval 'source $ZT_DIR/handler.zsh'
  zs_reset 'deploy --to dev' 13 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'deploy --to staging' "Ctrl-A"
  zs_keys '<C-x><C-x>'
  assert_eq "$zs_buffer" 'deploy --to prod' "Ctrl-X twice"
}

test_system_report_lists_extensions() {
  zs_run 'zvm_system_report'
  assert_contains "$ZS_OUT" "- ZVM version: zsh-vi-mode"
  assert_contains "$ZS_OUT" "- Extensions:"
}
