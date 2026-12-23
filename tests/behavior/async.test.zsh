# zvm_async: a command run in the background, its callback run as a widget
# with the output and status; typing goes on meanwhile; cancelling (by
# another job, zvm_async_cancel or the line ending) kills it.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  ZS_DUMP_VARS=(got pid pid2)
  zs_start 'got=; pid=; pid2=' \
    'add_cb() { got+="[$1:$REPLY]" }' \
    'put_cb() { got="$1:$REPLY"; BUFFER=$REPLY; CURSOR=$#BUFFER }' \
    'msg_cb() { got="$1:$REPLY" }' \
    'slow_fn() { sleep ${1:-0.3}; print -r -- "slow $1" }'
}

teardown_file() {
  ZS_DUMP_VARS=()
  zs_stop
}

# Whether a process runs: killed but not reaped yet (a zombie) it doesn't,
# nor once ps no longer finds it (reaped as it looked)
running() {
  kill -0 $1 2>/dev/null || return 1
  local stat=$(ps -o stat= -p $1 2>/dev/null)
  [[ -n $stat && $stat != Z* ]]
}

# Wait up to 10 seconds (a slow, busy machine) for a process to end; show
# it if it doesn't, to see why. Ended once seen ended: a second look could
# catch it being reaped
ends() {
  local -F until=$(( EPOCHREALTIME + 10 ))
  while (( EPOCHREALTIME < until )); do
    running $1 || return 0
    zs_sleep 0.05
  done
  print -r -- "$(ps -o pid,ppid,pgid,stat,command -A | awk -v p=$1 '$1 == p || $2 == p')"
  return 1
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

test_a_cancel_does_not_wait() {
  # (a slow pgrep, as macOS's is: the shell must not wait for it, the
  # job's subshell finds its processes itself; before zsh 5.7 the shell
  # does, its trap waiting for the command)
  autoload -Uz is-at-least
  is-at-least 5.7 || { skip "zsh before 5.7 finds the job's processes itself"; return; }
  mkdir -p $ZS_DIR/slowbin
  print -r -- "#!/bin/sh
sleep 0.5; exec $commands[pgrep] \"\$@\"" > $ZS_DIR/slowbin/pgrep
  chmod +x $ZS_DIR/slowbin/pgrep
  zs_reset 'abc' 3 i
  zs_eval "path=($ZS_DIR/slowbin \$path); hash -r; got=
zvm_async msg_cb slow_fn 30; pid=\$ZVM_ASYNC_PID
zmodload zsh/datetime; local -F t=\$EPOCHREALTIME
zvm_async msg_cb print second
pid2=\$(( (EPOCHREALTIME - t) * 1000 ))
path=(\${path:#$ZS_DIR/slowbin}); hash -r"
  assert_true test "${zs_v[pid2]%.*}" -lt 300
  assert_true ends ${zs_v[pid]}
  wait_got
  assert_eq "${zs_v[got]}" '0:second'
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

# Read the state until got has every one of the arguments, at most 5 seconds
wait_all() {
  local -F until=$(( EPOCHREALTIME + 5 ))
  local s
  while (( EPOCHREALTIME < until )); do
    zs_eval ':'
    for s; do [[ ${zs_v[got]} == *"$s"* ]] || continue 2; done
    return 0
  done
  return 1
}

test_named_jobs_run_side_by_side() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async -n a add_cb slow_fn 0.3
    zvm_async -n b add_cb print fast; zvm_async add_cb print plain'
  wait_all '[0:slow 0.3]' '[0:fast]' '[0:plain]'
  assert_contains "${zs_v[got]}" '[0:slow 0.3]' "a"
  assert_contains "${zs_v[got]}" '[0:fast]' "b"
  assert_contains "${zs_v[got]}" '[0:plain]' "the one without a name"
}

test_a_name_replaces_only_its_own_job() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async -n a add_cb slow_fn 0.4
    zvm_async -n b add_cb slow_fn 0.2; zvm_async -n a add_cb print second'
  wait_all '[0:second]' '[0:slow 0.2]'
  zs_sleep 0.6
  zs_eval ':'
  assert_contains "${zs_v[got]}" '[0:slow 0.2]' "b goes on"
  local got=${zs_v[got]}
  assert_eq "${got/slow 0.4/X}" "$got" "the first a never calls back"
}

test_cancel_by_name() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async -n a add_cb slow_fn 30; pid=$ZVM_ASYNC_PID
    zvm_async add_cb slow_fn 0.3; pid2=$ZVM_ASYNC_PID'
  local pid=${zs_v[pid]}
  zs_eval 'zvm_async_cancel'
  assert_true ends ${zs_v[pid2]} "zvm_async_cancel: the job without a name"
  assert_true running $pid "not a"
  zs_eval 'zvm_async_cancel a'
  assert_true ends $pid "zvm_async_cancel a"
  zs_sleep 0.5
  zs_eval ':'
  assert_eq "${zs_v[got]}" '' "no callback"
}

test_the_line_ending_cancels_every_job() {
  zs_reset 'abc' 3 i
  zs_eval 'got=; zvm_async -n a msg_cb slow_fn 30; pid=$ZVM_ASYNC_PID
    zvm_async msg_cb slow_fn 30; pid2=$ZVM_ASYNC_PID'
  local pid=${zs_v[pid]} pid2=${zs_v[pid2]}
  zs_reset 'next line' 9 i
  assert_true ends $pid "a"
  assert_true ends $pid2 "the one without a name"
}

test_usage() {
  zs_eval 'got=$(zvm_async put_cb 2>&1); got+=" $?"'
  assert_eq "${zs_v[got]}" 'usage: zvm_async [-n <name>] <callback> <command> [args...] 2'
  zs_eval 'got=$(zvm_async -n x put_cb 2>&1); got+=" $?"'
  assert_eq "${zs_v[got]}" 'usage: zvm_async [-n <name>] <callback> <command> [args...] 2' \
    "a name, but no command"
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
