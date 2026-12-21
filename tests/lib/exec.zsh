# Run one test file and print results in the runner's line protocol:
#   ok <name> | not ok <name> (+ indented details) | skip <name> # reason
#
# usage: zsh -f tests/lib/exec.zsh <file> [engine] [name-pattern] [part]
#
# part I/N runs only the I-th of N runs of consecutive tests (or cases)
# in the file, so that the runner can spread a long file over jobs.

emulate -L zsh
setopt extendedglob

local file=${1:A} engine=${2:-nex} pattern=${3:-} part=${4:-1/1}
local lib=${${(%):-%x}:A:h}
export ZVM_TEST_ENGINE=$engine
source $lib/harness.zsh
cd $ZT_ROOT

zt_matches() {
  [[ -z $pattern || $1 == *${~pattern}* ]]
}

# zt_part <array-name>  -- keep only this part's run of the array
zt_part() {
  local -i pi=${part%/*} pn=${part#*/}
  local -i n=${#${(P)1}}
  local -i from=$(( (pi - 1) * n / pn + 1 )) to=$(( pi * n / pn ))
  set -A $1 "${(@P)1[from,to]}"
}

zt_reset_result() {
  ZT_FAILED=0 ZT_DIAG=() ZT_SKIP_REASON= ZT_KNOWN_BUG= ZT_CONTEXT_SHOWN=
}

zt_finish() {
  local name=$1
  if [[ -n $ZT_SKIP_REASON ]]; then zt_report "$name" skip "$ZT_SKIP_REASON"
  elif [[ -n $ZT_KNOWN_BUG ]]; then
    if (( ZT_FAILED )); then zt_report "$name" xfail "$ZT_KNOWN_BUG"
    else zt_report "$name" xpass "$ZT_KNOWN_BUG"
    fi
  elif (( ZT_FAILED )); then zt_report "$name" fail
  else zt_report "$name" ok
  fi
}

# --- Vim case files -------------------------------------------------------
zt_run_cases() {
  source $lib/cases.zsh
  source $lib/session.zsh
  zt_parse_cases $file
  zt_load_expected ${file:r}.expected

  local -a selected=()
  local i
  for (( i = 1; i <= $#ZC_KEYS; i++ )); do
    zt_matches "${ZC_KEYS[i]} ${ZC_RAW[i]}" && selected+=($i)
  done
  zt_part selected
  (( $#selected )) || return 0

  # No fixture file at all (e.g. a new case file): skip, don't fail
  local has_fixtures=false
  [[ -f ${file:r}.expected ]] && has_fixtures=true

  zt_reset_result
  if ! zs_start "${ZC_SETUP[@]}"; then
    for i in $selected; do
      ZT_FAILED=1
      zt_finish "${ZC_KEYS[i]} @${ZC_CUR[i]} ${ZC_RAW[i]}"
    done
    return
  fi

  local name exp ec em eb buf
  for i in $selected; do
    zt_reset_result
    ZT_KNOWN_BUG=${ZC_BUG[i]}
    name="${ZC_KEYS[i]} @${ZC_CUR[i]} ${ZC_RAW[i]}"
    if [[ -n ${ZC_EXPECT[i]} ]]; then
      exp=${ZC_EXPECT[i]}
    else
      zt_case_key "${ZC_KEYS[i]}" "${ZC_CUR[i]}" "${ZC_RAW[i]}"
      exp=${ZC_EXPECTED[$REPLY]}
    fi
    if [[ -z $exp ]] && ! $has_fixtures; then
      skip "no ${${file:r}:t}.expected yet; run 'make fixtures'"
      zt_finish "$name"
      continue
    elif [[ -z $exp ]]; then
      zt_fail "no expectation for this case (${file:t}:${ZC_LNO[i]}); run 'make fixtures'"
      zt_finish "$name"
      continue
    fi
    ec=${exp%% *}; exp=${exp#* }
    em=${exp%% *}; eb=${exp#* }
    [[ $em == $eb ]] && eb=   # empty expected buffer
    zt_decode "$eb"; eb=$REPLY
    zt_decode "${ZC_RAW[i]}"; buf=$REPLY

    zs_reset "$buf" ${ZC_CUR[i]} n && zs_keys "${ZC_KEYS[i]}"
    if (( ! ZT_FAILED )); then
      assert_eq "$zs_buffer" "$eb" "buffer (${file:t}:${ZC_LNO[i]})"
      assert_eq "$zs_cursor" "$ec" "cursor"
      assert_eq "$zs_mode" "$em" "mode"
      [[ -n ${ZC_NOTE[i]} ]] && (( ZT_FAILED )) && ZT_DIAG+=("note: ${ZC_NOTE[i]}")
    fi
    zt_finish "$name"
  done
  zs_stop
}

# --- Function test files --------------------------------------------------
zt_run_functions() {
  # (a syntax error would stop the file there, its tests after it unseen)
  local err
  if ! err=$(zsh -n $file 2>&1); then
    ZT_DIAG=("syntax error: ${err:-?}")
    zt_report syntax fail
    return 0
  fi
  source $file
  # Discover tests in definition order
  local -a tests
  tests=(${(f)"$(grep -oE '^(function[[:space:]]+)?test_[A-Za-z0-9_]+' $file | sed -E 's/^function[[:space:]]+//')"})
  tests=(${(u)tests})
  local -a run=()
  local t
  for t in $tests; do
    (( ${+functions[$t]} )) && zt_matches "${t#test_}" && run+=($t)
  done
  tests=($run)
  zt_part tests
  (( $#tests )) || return 0

  local isolate=true
  [[ $file == */unit/* ]] || isolate=false

  zt_reset_result
  local setup_failed=false
  if (( ${+functions[setup_file]} )); then
    setup_file || setup_failed=true
    (( ZT_FAILED )) && setup_failed=true
    # Never let a failed setup_file report its tests as passing
    if $setup_failed && [[ -z $ZT_SKIP_REASON ]] && (( ! ZT_FAILED )); then
      zt_fail "setup_file failed"
    fi
  fi

  for t in $tests; do
    if $setup_failed; then
      zt_finish "${t#test_}"
      continue
    fi
    if $isolate; then
      (
        zt_reset_result
        (( ${+functions[setup]} )) && setup
        $t
        (( ${+functions[teardown]} )) && teardown
        zt_finish "${t#test_}"
      )
    else
      zt_reset_result
      (( ${+functions[setup]} )) && setup
      $t
      (( ${+functions[teardown]} )) && teardown
      zt_finish "${t#test_}"
    fi
  done

  (( ${+functions[teardown_file]} )) && teardown_file
  (( ${+functions[zs_stop]} )) && zs_stop
  return 0
}

case $file in
  *.cases) zt_run_cases;;
  *)       zt_run_functions;;
esac
# The runner treats a file without this line as aborted
print -r -- "end-of-file"
