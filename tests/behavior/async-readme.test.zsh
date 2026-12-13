# The README's zvm_async example (an AI tool fixing the command line) runs
# as written, with a fake tool, and one u undoes its answer.

source $ZT_ROOT/tests/lib/session.zsh

teardown() {
  ZS_POST_SETUP=()
  zs_stop
}

test_readme_async_example() {
  local code=${${"$(<$ZT_ROOT/README.md)"#*"<!-- #region async -->"}%%"<!-- #endregion async -->"*}
  # (its second zsh block)
  code=${${code#*'```zsh'*'```zsh'}%%'```'*}
  ZS_POST_SETUP=("llm() { tr a-z A-Z }" "$code")
  zs_start || return
  zs_reset 'echo hi' 0 i
  zs_keys '<Esc>gA'
  local -F until=$(( EPOCHREALTIME + 5 ))
  while (( EPOCHREALTIME < until )) && [[ $zs_buffer != *FIX* ]]; do
    zs_sleep 0.05
    zs_eval ':'
  done
  assert_eq "$zs_buffer" 'FIX THIS ZSH COMMAND. ANSWER WITH THE COMMAND ONLY: ECHO HI'
  zs_keys 'u'
  assert_eq "$zs_buffer" 'echo hi' "one u undoes the answer"
}
