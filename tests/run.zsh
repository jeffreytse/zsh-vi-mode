#!/usr/bin/env zsh
# Test runner for zsh-vi-mode.
#
# usage: zsh tests/run.zsh [options] [path...]
#
#   path         test files or directories (default: unit behavior vim e2e)
#   -j N         parallel jobs (default: 3 per CPU: the session tests
#                mostly wait for the shell under test, not use a CPU).
#                Long files are spread over several jobs, each running a
#                part of their tests.
#   -s I/N       run only shard I of N (e.g. 2/3) of the jobs, to split a
#                run across machines
#   -e ENGINE    readkey engine for session tests: nex, zle or all (default all)
#   -k PATTERN   only run tests whose name contains PATTERN (zsh glob)
#   -v           also list passing tests
#   -h           show this help
#
# Layers:
#   tests/unit      plain function tests, no terminal (run once)
#   tests/behavior  real zsh sessions through a pseudo-terminal (per engine)
#   tests/vim       Vim behaviour cases checked against Neovim (per engine)
#   tests/e2e       real terminal (tmux / GNU screen) checks (run once)

emulate -L zsh
setopt extendedglob nullglob
zmodload zsh/datetime zsh/zselect

local root=${0:A:h:h}
# (no compiled plugin written next to it: see tests/behavior/compile.test.zsh)
export ZVM_AUTO_COMPILE=false
local exec=$root/tests/lib/exec.zsh
local jobs_max= engine_opt=all pattern= verbose=false shard=

local -A opts
while getopts 'j:s:e:k:vh' opt; do
  case $opt in
    j) jobs_max=$OPTARG;;
    s) shard=$OPTARG;;
    e) engine_opt=$OPTARG;;
    k) pattern=$OPTARG;;
    v) verbose=true;;
    h) sed -n '2,/^$/p' $0 | sed 's/^# \{0,1\}//'; return 0;;
    *) return 2;;
  esac
done
shift $(( OPTIND - 1 ))

if [[ -z $jobs_max ]]; then
  jobs_max=$( (getconf _NPROCESSORS_ONLN || sysctl -n hw.ncpu || nproc) 2>/dev/null | head -1)
  [[ $jobs_max == <-> ]] || jobs_max=4
  (( jobs_max *= 3 ))
fi
if [[ -n $shard ]] && { [[ $shard != <1->/<1-> ]] || (( ${shard%/*} > ${shard#*/} )) }; then
  print -u2 "bad shard (I/N, 1 <= I <= N): $shard"; return 2
fi

local -a engines
case $engine_opt in
  all) engines=(nex zle);;
  nex|zle) engines=($engine_opt);;
  *) print -u2 "unknown engine: $engine_opt"; return 2;;
esac

# Collect test files
local -a targets files
if (( $# )); then
  targets=("$@")
else
  # (the slower files first, so that none is left running alone at the end)
  targets=($root/tests/e2e $root/tests/behavior $root/tests/unit $root/tests/vim)
fi
local t
for t in $targets; do
  t=${t:A}
  if [[ -d $t ]]; then
    files+=($t/**/*.test.zsh(N) $t/**/*.cases(N))
  elif [[ -f $t ]]; then
    files+=($t)
  else
    print -u2 "no such test path: $t"; return 2
  fi
done
files=(${(u)files})
(( $#files )) || { print -u2 "no test files found"; return 2 }

# parts_of <file>  -- REPLY: how many jobs to spread the file over, so
# that none takes much longer than the others (the slowest one sets how
# long the whole run takes). A Vim case takes about 0.3s: aim for 4s a
# job. A behavior test takes seconds, some much longer: one job each.
parts_of() {
  local -i n
  case $1 in
    *.cases)
      n=$(grep -cvE '^[[:space:]]*(#|@|$)' $1)
      REPLY=$(( (n * 3 + 39) / 40 ));;
    */tests/behavior/*)
      n=$(grep -cE '^(function[[:space:]]+)?test_' $1)
      REPLY=$n;;
    *) REPLY=1;;
  esac
  (( REPLY >= 1 )) || REPLY=1
}

# Build the job list: "file engine part"
local -a job_file job_engine job_part
local f e
local -i p
for f in $files; do
  parts_of $f
  for (( p = 1; p <= REPLY; p++ )); do
    case $f in
      */tests/unit/*|*/tests/e2e/*)
        job_file+=($f); job_engine+=(nex); job_part+=($p/$REPLY);;
      *)
        for e in $engines; do
          job_file+=($f); job_engine+=($e); job_part+=($p/$REPLY)
        done;;
    esac
  done
done

# One shard of the jobs: every N-th one, from the I-th, so that each shard
# gets a mix of long and short files
if [[ -n $shard ]]; then
  local -i si=${shard%/*} sn=${shard#*/} j
  local -a sf se sp
  for (( j = si; j <= $#job_file; j += sn )); do
    sf+=(${job_file[j]}) se+=(${job_engine[j]}) sp+=(${job_part[j]})
  done
  job_file=($sf) job_engine=($se) job_part=($sp)
  (( $#job_file )) || { print -u2 "shard $shard has no tests"; return 0 }
fi

local out=$(mktemp -d "${TMPDIR:-/tmp}/zvm-run.XXXXXX")
trap "command rm -rf -- ${(q)out}" EXIT INT TERM

local red= green= yellow= dim= reset=
if [[ -t 1 ]]; then
  red=$'\e[31m' green=$'\e[32m' yellow=$'\e[33m' dim=$'\e[2m' reset=$'\e[0m'
fi

local start=$EPOCHREALTIME
local -a pids
local -i i next=1 printed=1 total=$#job_file
local -i n_ok=0 n_fail=0 n_skip=0 n_xfail=0
local -a xfails
local -a failures

# Print finished jobs, in order
flush() {
  local line rel label
  while (( printed <= total )) && [[ -f $out/$printed.done ]]; do
    rel=${job_file[printed]#$root/}
    label=$rel
    [[ $rel == tests/(behavior|vim|perf)/* ]] && label+=" [${job_engine[printed]}]"
    [[ ${job_part[printed]} != 1/1 ]] && label+=" (part ${job_part[printed]})"
    local -i f_ok=0 f_fail=0 f_skip=0 f_xfail=0
    local body= finished=false
    while IFS= read -r line; do
      case $line in
        end-of-file) finished=true;;
        'ok '*)     (( f_ok++ )); $verbose && body+="  ${green}ok${reset} ${line#ok }"$'\n';;
        'not ok '*) (( f_fail++ )); body+="  ${red}FAIL${reset} ${line#not ok }"$'\n'
                    failures+=("$label: ${line#not ok }");;
        'skip '*)   (( f_skip++ )); $verbose && body+="  ${yellow}skip${reset} ${line#skip }"$'\n';;
        'xfail '*)  (( f_xfail++ )); xfails+=("$label: ${line#xfail }")
                    $verbose && body+="  ${yellow}xfail${reset} ${line#xfail }"$'\n';;
        '    '*)    body+="  $line"$'\n';;
        *)          [[ -n $line ]] && body+="  ${dim}| $line${reset}"$'\n';;
      esac
    done < $out/$printed.log
    if ! $finished; then
      (( f_fail++ ))
      body+="  ${red}FAIL${reset} test file aborted before finishing (see output above)"$'\n'
      failures+=("$label: aborted")
    fi
    (( n_ok += f_ok, n_fail += f_fail, n_skip += f_skip, n_xfail += f_xfail ))
    local mark="${green}✓${reset}"
    (( f_fail )) && mark="${red}✗${reset}"
    (( f_ok + f_fail == 0 && f_skip )) && mark="${yellow}-${reset}"
    local secs=$(<$out/$printed.done)
    local counts="$f_ok passed"
    (( f_fail )) && counts+=", $f_fail failed"
    (( f_skip )) && counts+=", $f_skip skipped"
    (( f_xfail )) && counts+=", $f_xfail known bug${${f_xfail:#1}:+s}"
    print -r -- "$mark $label ${dim}($counts, ${$(( secs ))%.*}s)${reset}"
    [[ -n $body ]] && print -rn -- "$body"
    (( printed++ ))
  done
}

while (( printed <= total )); do
  # Reap finished jobs
  local -a alive=()
  for i in $pids; do
    if kill -0 $i 2>/dev/null; then alive+=($i); fi
  done
  pids=($alive)
  # Start new jobs
  while (( next <= total && $#pids < jobs_max )); do
    (
      local -F t0=$EPOCHREALTIME
      zsh -f $exec ${job_file[next]} ${job_engine[next]} "$pattern" ${job_part[next]} > $out/$next.log 2>&1
      print -r -- $(( EPOCHREALTIME - t0 )) > $out/$next.done
    ) &
    pids+=($!)
    (( next++ ))
  done
  flush
  (( printed <= total )) && zselect -t 5
done

local fl
local elapsed=$(( EPOCHREALTIME - start ))
print
if (( n_fail )); then
  print -r -- "${red}Failures:${reset}"
  for fl in $failures; do print -r -- "  $fl"; done
  print
fi
local fcol=
(( n_fail )) && fcol=$red
if (( n_xfail )) && $verbose; then
  print -r -- "${yellow}Known bugs (expected failures):${reset}"
  for fl in $xfails; do print -r -- "  $fl"; done
  print
fi
printf '%s%d passed%s, %s%d failed%s, %d skipped, %d known bug%s in %.1fs\n' \
  "$green" $n_ok "$reset" "$fcol" $n_fail "$reset" $n_skip $n_xfail "${${n_xfail:#1}:+s}" $elapsed
(( n_fail == 0 ))
