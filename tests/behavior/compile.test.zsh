# ZVM_AUTO_COMPILE: zsh-vi-mode compiles itself into zsh-vi-mode.zsh.zwc
# next to it, in the background, when it has started. Each test works on
# a copy of the plugin in a directory of its own.

source $ZT_ROOT/tests/lib/session.zsh

typeset -g PLUGIN_COPY= PLUGIN_DIR=

setup() {
  PLUGIN_DIR=$(mktemp -d "${TMPDIR:-/tmp}/zvm-compile.XXXXXX")
  PLUGIN_COPY=$PLUGIN_DIR/zsh-vi-mode.zsh
  cp $ZT_PLUGIN $PLUGIN_COPY
}

teardown() {
  zs_stop
  chmod u+w $PLUGIN_DIR 2>/dev/null
  command rm -rf $PLUGIN_DIR
}

# start [setup line...]  -- a session with the copy of the plugin
start() {
  ZT_PLUGIN=$PLUGIN_COPY zs_start "$@"
}

# wait_for <file>  -- until it exists (the compiling is in the background)
wait_for() {
  local -F until=$(( EPOCHREALTIME + 5 ))
  while [[ ! -f $1 ]] && (( EPOCHREALTIME < until )); do
    zs_sleep 0.05
  done
  [[ -f $1 ]]
}

test_compiles_itself_once_started() {
  start 'ZVM_AUTO_COMPILE=true' || return
  assert_true wait_for $PLUGIN_COPY.zwc "compiled"
  # (the compiling is over: no temporary file left)
  zs_sleep 0.2
  assert_eq "${(j: :)${(@f)$(cd $PLUGIN_DIR && print -l *)}}" \
    'zsh-vi-mode.zsh zsh-vi-mode.zsh.zwc'
  # The next shell loads it, and works
  zs_stop
  local before=$(zstat +mtime $PLUGIN_COPY.zwc 2>/dev/null || stat -c %Y $PLUGIN_COPY.zwc 2>/dev/null || stat -f %m $PLUGIN_COPY.zwc)
  start 'ZVM_AUTO_COMPILE=true' || return
  zs_reset 'foo bar' 0 n
  zs_keys 'dw'
  assert_eq "$zs_buffer" 'bar' "the plugin works"
  zs_sleep 0.3
  local after=$(zstat +mtime $PLUGIN_COPY.zwc 2>/dev/null || stat -c %Y $PLUGIN_COPY.zwc 2>/dev/null || stat -f %m $PLUGIN_COPY.zwc)
  assert_eq "$after" "$before" "not compiled again while up to date"
}

test_compiles_again_after_an_update() {
  start 'ZVM_AUTO_COMPILE=true' || return
  assert_true wait_for $PLUGIN_COPY.zwc
  zs_stop
  # An update: the file newer than its .zwc
  command rm -f $PLUGIN_COPY.zwc.old
  mv $PLUGIN_COPY.zwc $PLUGIN_COPY.zwc.old
  touch -t 200001010000 $PLUGIN_COPY.zwc.old
  mv $PLUGIN_COPY.zwc.old $PLUGIN_COPY.zwc
  start 'ZVM_AUTO_COMPILE=true' || return
  local -F until=$(( EPOCHREALTIME + 5 ))
  while [[ ! $PLUGIN_COPY.zwc -nt $PLUGIN_COPY ]] && (( EPOCHREALTIME < until )); do
    zs_sleep 0.05
  done
  assert_true test $PLUGIN_COPY.zwc -nt $PLUGIN_COPY
}

test_not_when_turned_off() {
  start 'ZVM_AUTO_COMPILE=false' || return
  zs_reset 'abc' 0 n
  zs_sleep 0.5
  assert_false test -e $PLUGIN_COPY.zwc
}

test_not_where_it_cannot_write() {
  chmod a-w $PLUGIN_DIR
  zs_mark
  start 'ZVM_AUTO_COMPILE=true' || return
  zs_reset 'foo bar' 0 n
  zs_keys 'dw'
  zs_sleep 0.5
  assert_eq "$zs_buffer" 'bar' "the plugin works"
  assert_false test -e $PLUGIN_COPY.zwc
  assert_not_contains "$ZS_OUT" 'ermission' "no error"
}
