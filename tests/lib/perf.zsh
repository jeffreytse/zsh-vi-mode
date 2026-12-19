# Timing helpers for tests/perf.
#
#   zt_perf_median <n> <cmd...>        run cmd n times; each run prints
#                                      one time in ms; REPLY = the median
#   zt_perf_check <name> <ms> <budget> report the time, fail if it is over
#                                      budget * ZT_PERF_FACTOR
#
# Budgets are a few times what a laptop measures, so a test fails on a
# real slowdown (e.g. a new subshell in a loop), not on a noisy run. A
# slower machine can scale every budget with ZT_PERF_FACTOR (default 1).

zmodload zsh/datetime

typeset -g ZT_PERF_FACTOR=${ZT_PERF_FACTOR:-1}

zt_perf_median() {
  local -i n=$1 i
  shift
  local -a samples=()
  local t
  for (( i = 0; i < n; i++ )); do
    t=$("$@")
    [[ $t == <->(.<->|) ]] || { zt_fail "no timing from: $*"$'\n'"      output: $(zt_show "$t")"; REPLY=; return 1 }
    samples+=($t)
  done
  samples=(${(on)samples})
  REPLY=${samples[$(( (n + 1) / 2 ))]}
}

zt_perf_check() {
  local name=$1 ms=$2 budget=$3
  [[ -n $ms ]] || return 1
  local limit=$(( budget * ZT_PERF_FACTOR ))
  printf '%s: %.1f ms (budget %.0f ms)\n' "$name" $ms $limit >&2
  (( ms <= limit )) || zt_fail "$name took $(printf %.1f $ms) ms, over the budget of $(printf %.0f $limit) ms"
}

# zt_perf_zsh <code>  -- run code in a fresh interactive zsh (no rc files)
# with the plugin's path in $plugin and the engine set, and print what it
# prints (a time in ms)
zt_perf_zsh() {
  env -i HOME=${TMPDIR:-/tmp} PATH=$PATH TERM=xterm-256color \
    ZVM_AUTO_COMPILE=false \
    ZVM_READKEY_ENGINE=${ZVM_TEST_ENGINE:-nex} plugin=$ZT_PLUGIN \
    zsh -f -i -c "zmodload zsh/datetime; $1" </dev/null 2>/dev/null
}
