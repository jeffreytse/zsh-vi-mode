# Minimal test harness for zsh-vi-mode.
#
# A test file defines functions named `test_*`. Each one is a test case,
# run in definition order. Optional hooks: `setup_file`/`teardown_file`
# (once per file) and `setup`/`teardown` (around each test).
#
# Assertions record a failure and keep going, so one test can report
# several problems. Call `skip "reason"` to skip the current test.

typeset -g ZT_ROOT=${ZT_ROOT:-${${(%):-%x}:A:h:h:h}}
typeset -g ZT_PLUGIN=${ZT_PLUGIN:-$ZT_ROOT/zsh-vi-mode.zsh}
typeset -gi ZT_FAILED=0
typeset -g ZT_SKIP_REASON=
typeset -g ZT_KNOWN_BUG=
typeset -ga ZT_DIAG=()
typeset -g ZT_CONTEXT_SHOWN=

# Escape non-printable characters so failures are readable.
zt_show() {
  local s=$1
  s=${s//\\/\\\\}
  s=${s//$'\e'/\\e}
  s=${s//$'\n'/\\n}
  s=${s//$'\r'/\\r}
  s=${s//$'\t'/\\t}
  s=${s//$'\a'/\\a}
  print -rn -- "$s"
}

zt_fail() {
  ZT_FAILED=1
  ZT_DIAG+=("$*")
  # What a library knows about the test's state (e.g. lib/session.zsh:
  # the last state read from the session), to explain a failure that
  # doesn't happen again (once per test)
  if (( ${+functions[zt_fail_context]} )) && [[ -z $ZT_CONTEXT_SHOWN ]]; then
    local REPLY=
    zt_fail_context && [[ -n $REPLY ]] && ZT_DIAG+=("  $REPLY")
    ZT_CONTEXT_SHOWN=1
  fi
  return 1
}

# assert_eq <actual> <expected> [message]
assert_eq() {
  [[ "$1" == "$2" ]] && return 0
  zt_fail "${3:-values differ}"$'\n'"      expected: $(zt_show "$2")"$'\n'"      actual:   $(zt_show "$1")"
}

# assert_ne <actual> <unexpected> [message]
assert_ne() {
  [[ "$1" != "$2" ]] && return 0
  zt_fail "${3:-value should differ}: $(zt_show "$1")"
}

# assert_contains <haystack> <needle> [message]
assert_contains() {
  [[ "$1" == *"$2"* ]] && return 0
  zt_fail "${3:-missing substring}"$'\n'"      expected to contain: $(zt_show "$2")"$'\n'"      actual: $(zt_show "$1")"
}

# assert_not_contains <haystack> <needle> [message]
assert_not_contains() {
  [[ "$1" != *"$2"* ]] && return 0
  zt_fail "${3:-unexpected substring}"$'\n'"      should not contain: $(zt_show "$2")"$'\n'"      actual: $(zt_show "$1")"
}

# assert_match <value> <zsh-pattern> [message]
assert_match() {
  [[ "$1" == ${~2} ]] && return 0
  zt_fail "${3:-pattern mismatch}"$'\n'"      pattern: $2"$'\n'"      actual:  $(zt_show "$1")"
}

# assert_true <command...>  (passes if the command succeeds)
assert_true() {
  "$@" && return 0
  zt_fail "command failed: $*"
}

# assert_false <command...>  (passes if the command fails)
assert_false() {
  "$@" || return 0
  zt_fail "command should have failed: $*"
}

skip() {
  ZT_SKIP_REASON=${1:-skipped}
  return 1
}

# known_bug "<description>"  -- mark the current test as an expected
# failure (a known, unfixed bug). It is reported as xfail; if it starts
# passing, the run fails so the marker gets removed.
known_bug() {
  ZT_KNOWN_BUG=${1:-known bug}
}

# require_cmd <cmd...>  -- skip the current test unless the commands exist
require_cmd() {
  local c
  for c; do
    (( ${+commands[$c]} )) || { skip "$c not installed"; return 1 }
  done
}

# Report one test result in the runner's line protocol.
zt_report() {
  local name=$1 result=$2 reason=$3
  case $result in
    ok)   print -r -- "ok $name";;
    skip) print -r -- "skip $name # $reason";;
    xfail) print -r -- "xfail $name # $reason";;
    xpass)
      print -r -- "not ok $name"
      print -r -- "    passes now, but is marked as a known bug ($reason): remove the marker"
      ;;
    *)
      print -r -- "not ok $name"
      local d
      for d in $ZT_DIAG; do print -r -- "    $d"; done
      ;;
  esac
}
