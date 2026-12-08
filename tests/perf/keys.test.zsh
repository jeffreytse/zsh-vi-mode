# Key handling cost: how long zvm takes per key in a real session,
# from sending the keys until the state read after them comes back.
# One empty state read is measured first and taken off.

source $ZT_ROOT/tests/lib/perf.zsh
source $ZT_ROOT/tests/lib/session.zsh

setup_file() { zs_start }
teardown_file() { zs_stop }

# zt_key_time <count> <keys>  -- REPLY = ms per key, median of 3 runs
zt_key_time() {
  local -i count=$1 i
  local keys=$2 t base
  local -a samples=()
  for i in 1 2 3; do
    zs_reset "$ZT_LINE" 0 $ZT_MODE
    t=$EPOCHREALTIME; zs_dump; base=$(( EPOCHREALTIME - t ))
    t=$EPOCHREALTIME
    zs_send "${(pl:$count::$keys:)}"
    zs_dump
    t=$(( (EPOCHREALTIME - t - base) * 1000 / count ))
    # (the empty state read can take longer than the one after the keys)
    samples+=($(( t > 0 ? t : 0 )))
  done
  samples=(${(on)samples})
  REPLY=${samples[2]}
}

test_normal_mode_motion() {
  # w over a long line: a key that starts no longer binding, so zvm
  # doesn't wait for more keys
  local ZT_LINE=${(l:900::ab :)} ZT_MODE=n
  zt_key_time 200 w
  zt_perf_check "w in normal mode, per key" $REPLY 2
  assert_eq "$zs_cursor" 600 "the cursor moved 200 words"
}

test_insert_mode_typing() {
  local ZT_LINE= ZT_MODE=i
  zt_key_time 200 x
  zt_perf_check "typing in insert mode, per key" $REPLY 2
  assert_eq "$zs_buffer" "${(l:200::x:)}" "all 200 characters typed"
}

test_insert_mode_typing_prefix_keys() {
  # With a two key escape (jj), each j starts a longer binding: zvm looks
  # at the next key before typing it (#294, slow pastes)
  zs_stop
  zs_start 'ZVM_VI_INSERT_ESCAPE_BINDKEY=jj' || return
  local ZT_LINE= ZT_MODE=i
  zt_key_time 200 jx
  zt_perf_check "typing j (the start of a jj escape) and x, per key" $REPLY 2
  assert_eq "$zs_buffer" "${(l:200::jx:)}" "all 200 characters typed"
  zs_stop
  setup_file
}

test_text_object() {
  # yi(: finding the pair and yanking it, without a subshell (each takes
  # about 1ms, and a text object took several, about 5ms a key)
  # (from the opening bracket, where zt_key_time puts the cursor)
  local ZT_LINE='(abc) y' ZT_MODE=n
  # (50 times: the count is of keys)
  zt_key_time 150 'yi('
  zt_perf_check "yi( (a text object), per key" $REPLY 4
  assert_eq "$zs_buffer" "$ZT_LINE" "the line is kept"
}
