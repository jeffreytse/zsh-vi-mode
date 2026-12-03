# Startup cost: sourcing the plugin, zvm_init, and the delay it adds
# before the first prompt. Each sample is a fresh zsh; times are taken
# inside it, so zsh's own start-up isn't counted.

source $ZT_ROOT/tests/lib/perf.zsh
source $ZT_ROOT/tests/lib/session.zsh

# Print the time code takes, in ms
zt_time_code() {
  print -r -- "t=\$EPOCHREALTIME; $1; printf '%.3f' \$(( (EPOCHREALTIME - t) * 1000 ))"
}

test_source_lazy() {
  # The default: zvm_init waits for the first prompt
  zt_perf_median 7 zt_perf_zsh "$(zt_time_code 'source $plugin')"
  zt_perf_check "source (lazy init)" $REPLY 40
}

test_source_with_init() {
  zt_perf_median 7 zt_perf_zsh "ZVM_INIT_MODE=sourcing; $(zt_time_code 'source $plugin')"
  zt_perf_check "source (ZVM_INIT_MODE=sourcing)" $REPLY 500
}

test_zvm_init() {
  zt_perf_median 7 zt_perf_zsh "source \$plugin; $(zt_time_code zvm_init)"
  zt_perf_check "zvm_init" $REPLY 450
}

test_first_prompt() {
  # In a real terminal: from sourcing the plugin until zvm_init is done
  # at the first prompt (what a user waits for when opening a shell)
  local -a samples=()
  local i
  for i in {1..5}; do
    zs_start 'zmodload zsh/datetime; zt_t0=$EPOCHREALTIME' \
      'zvm_after_init_commands+=("printf %.3f \$(( (EPOCHREALTIME - zt_t0) * 1000 )) > \$ZT_DIR/first-prompt")' || return
    samples+=($(<$ZS_DIR/first-prompt))
    zs_stop
  done
  samples=(${(on)samples})
  zt_perf_check "first prompt" ${samples[3]} 500
}

test_first_escape() {
  # The first time a line enters normal mode, zvm binds the normal mode
  # keys it put off (ZVM_LAZY_KEYBINDINGS), so that first Esc is slower
  local -a samples=()
  local i
  for i in {1..5}; do
    zs_start 'zmodload zsh/datetime' \
      'zvm_before_lazy_keybindings_commands+=("zt_t0=\$EPOCHREALTIME")' \
      'zvm_after_lazy_keybindings_commands+=("printf %.3f \$(( (EPOCHREALTIME - zt_t0) * 1000 )) > \$ZT_DIR/first-escape")' || return
    zs_send $'\e'
    zs_dump
    [[ -f $ZS_DIR/first-escape ]] || { zt_fail "the lazy keybindings did not run on the first Esc"; return }
    samples+=($(<$ZS_DIR/first-escape))
    zs_stop
  done
  samples=(${(on)samples})
  zt_perf_check "first Esc (lazy keybindings)" ${samples[3]} 750
}
