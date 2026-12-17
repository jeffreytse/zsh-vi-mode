# zvm_async: a command run in the background, its callback run as a widget
# with the output and status; typing goes on meanwhile; cancelling (by
# another job, zvm_async_cancel or the line ending) kills it.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  ZS_DUMP_VARS=(got pid)
  zs_start 'got=; pid=' \
    'put_cb() { got="$1:$REPLY"; BUFFER=$REPLY; CURSOR=$#BUFFER }' \
    'msg_cb() { got="$1:$REPLY" }' \
    'slow_fn() { sleep ${1:-0.3}; print -r -- "slow $1" }'
}

teardown_file() {
  ZS_DUMP_VARS=()
  zs_stop
}

# Whether a process runs: killed but not reaped yet (a zombie) it doesn't
running() {
  kill -0 $1 2>/dev/null && [[ $(ps -o stat= -p $1 2>/dev/null) != Z* ]]
}

# Wait up to 3 seconds (a slow machine) for a process to end; show it if
# it doesn't, to see why
ends() {
  local -F until=$(( EPOCHREALTIME + 3 ))
  while running $1 && (( EPOCHREALTIME < until )); do
    zs_sleep 0.05
  done
  if running $1; then
    print -r -- "$(ps -o pid,ppid,pgid,stat,command -A | awk -v p=$1 '$1 == p || $2 == p')"
    return 1
  fi
}

# Read the state until the callback ran (got set), at most 5 seconds
wait_got() {
  local -F until=$(( EPOCHREALTIME + 5 ))
  while (( EPOCHREALTIME < until )); do
    zs_eval ':'
    [[ -n ${zs_v[got]} ]] && return 0
    zs_sleep 0.05
  done
  return 1
}

test_callback_gets_the_output() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async put_cb print -l one two ""'
  wait_got
  assert_eq "${zs_v[got]}" $'0:one\ntwo' "status and output, without trailing newlines"
  assert_eq "$zs_buffer" $'one\ntwo' "the callback changed the line"
}

test_status_and_functions() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async msg_cb zsh -c "print oops; exit 3"'
  wait_got
  assert_eq "${zs_v[got]}" '3:oops' "the exit status"
  zs_eval 'got=; zvm_async msg_cb slow_fn 0.1'
  wait_got
  assert_eq "${zs_v[got]}" '0:slow 0.1' "a function of the shell"
}

test_typing_goes_on_while_it_runs() {
  zs_reset '' 0 i
  # (long enough for typing on a busy machine)
  zs_eval 'got=; zvm_async msg_cb slow_fn 2'
  zs_keys 'echo hi'
  assert_eq "$zs_buffer" 'echo hi' "typed while the job runs"
  assert_eq "${zs_v[got]}" '' "not done yet"
  wait_got
  assert_eq "${zs_v[got]}" '0:slow 2'
  assert_eq "$zs_buffer" 'echo hi' "the line is kept"
}

test_one_undo_for_the_result() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async put_cb print new text'
  wait_got
  assert_eq "$zs_buffer" 'new text'
  zs_keys '<Esc>u'
  assert_eq "$zs_buffer" 'abc' "u undoes the result at once"
}

test_cancel_kills_the_job() {
  zs_reset 'abc' 3 i
  # (a sleep no other test runs)
  local secs=31.$(( RANDOM % 9000 + 1000 ))
  zs_eval "got=; zvm_async msg_cb sleep $secs; pid=\$ZVM_ASYNC_PID"
  local pid=${zs_v[pid]}
  assert_true test -n "$pid"
  assert_true kill -0 $pid
  zs_eval 'zvm_async_cancel 2>$ZT_DIR/cancel.err'
  assert_true ends $pid
  assert_eq "$(<$ZS_DIR/cancel.err)" '' "no error"
  # (nor the command it ran: it may take the TERM a moment later, on a
  # slow machine, as the job was only starting it)
  local -F until=$(( EPOCHREALTIME + 3 ))
  while pgrep -f "sleep $secs" >/dev/null && (( EPOCHREALTIME < until )); do
    zs_sleep 0.05
  done
  assert_false pgrep -f "sleep $secs"
  zs_eval ':'
  assert_eq "${zs_v[got]}" '' "no callback"
}

test_another_job_cancels_the_first() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async msg_cb slow_fn 0.4; zvm_async msg_cb print second'
  wait_got
  assert_eq "${zs_v[got]}" '0:second'
  zs_sleep 0.6
  zs_eval ':'
  assert_eq "${zs_v[got]}" '0:second' "the first one never calls back"
}

test_the_line_ending_cancels_it() {
  zs_reset 'abc' 3 i
  # (a job outliving any slow machine's new line)
  zs_eval 'got=; zvm_async msg_cb slow_fn 30; pid=$ZVM_ASYNC_PID'
  local pid=${zs_v[pid]}
  assert_true kill -0 $pid
  zs_reset 'next line' 9 i
  assert_true ends $pid
  zs_eval ':'
  assert_eq "${zs_v[got]}" '' "no callback on the new line"
}

test_usage() {
  zs_eval 'got=$(zvm_async put_cb 2>&1); got+=" $?"'
  assert_eq "${zs_v[got]}" 'usage: zvm_async <callback> <command> [args...] 2'
}

test_no_zombies_left() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async msg_cb print done'
  wait_got
  zs_eval 'got=; zvm_async msg_cb slow_fn 5; zvm_async_cancel'
  zs_sleep 0.3
  zs_eval ':'
  local shell=$(<$ZS_DIR/pid)
  local zombies=$(ps -A -o ppid=,stat= | awk -v p=$shell '$1 == p && $2 ~ /Z/')
  assert_eq "$zombies" '' "no zombie processes"
}
