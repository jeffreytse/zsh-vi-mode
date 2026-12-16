#!/usr/bin/env zsh
# Function coverage: run the tests on a copy of the plugin that records
# the functions they call, and list the functions of zsh-vi-mode.zsh that
# no test called.
#
# usage: zsh tests/coverage.zsh [tests/run.zsh options and paths]
#        make coverage
#
# The copy (ZT_PLUGIN for the tests) starts each function with a call
# that writes its name to a file, once a process: any shell that sources
# it records, subshells and the terminals of tests/e2e included. Each
# call goes on the line of the function's "{", so the lines don't move,
# and the functions still come from the plugin under test, which zvm
# reports (zvm_debug, zvm_whence). Not a DEBUG trap: with one, zle's
# timed reads in a widget don't time out. Not zsh/zprof: it loses the
# calls made in subshells, where the unit tests make most of theirs.
#
# Set ZT_PLUGIN to measure another copy of the plugin.
#
# The report is for finding untested code: it doesn't fail on a number.
# It exits with the tests' status. With GITHUB_STEP_SUMMARY set (GitHub
# Actions), the report is added to the job summary too. With
# ZT_COVERAGE_BADGE set to a file, the number is written there for a
# shields.io endpoint badge (the README's, published by CI).

emulate -L zsh
setopt extendedglob

local root=${0:A:h:h}
local plugin=${ZT_PLUGIN:-$root/zsh-vi-mode.zsh}
plugin=${plugin:A}
local dir
dir=$(mktemp -d "${TMPDIR:-/tmp}/zvm-coverage.XXXXXX") || return 1
{
  local calls=$dir/calls copy=$dir/${plugin:t}
  # (exists: ">>" can't create it with NO_CLOBBER set)
  : > $calls
  local -a src=("${(@f)$(<$plugin)}")
  # The recorder, on the first line (a comment): keeps $?
  src[1]="typeset -gA ZT_COVER_SEEN; _zt_cover_hit() { local -i r=\$?; (( \${+ZT_COVER_SEEN[\$1]} )) || { ZT_COVER_SEEN[\$1]=1; print -r -- \$1 >> ${(q)calls}; }; return r; }; ${src[1]}"
  local -i i
  for (( i = 2; i <= $#src; i++ )); do
    if [[ ${src[i]} == (#b)(function[[:space:]]##(zvm_[A-Za-z0-9_-]##)('()')#[[:space:]]#'{')(*) ]]; then
      src[i]="${match[1]} _zt_cover_hit ${match[2]};${match[4]}"
    fi
  done
  print -rl -- "${src[@]}" > $copy

  print -r -- "Running the tests with function coverage..."
  ZT_PLUGIN=$copy zsh $root/tests/run.zsh "$@"
  local -i status_tests=$?

  # Functions called
  local -A called
  local line
  for line in ${(f)"$(<$calls)"}; do
    called[$line]=1
  done

  # Functions defined in the plugin, with their line
  local -a names lines
  local -i n=0
  local name
  for line in "${(@f)$(<$plugin)}"; do
    (( n++ ))
    if [[ $line == [[:space:]]#function[[:space:]]##(#b)([A-Za-z0-9_:.+-]##)* ]]; then
      name=${match[1]}
    elif [[ $line == (#b)([A-Za-z_][A-Za-z0-9_:.+-]#)'()'[[:space:]]#'{'* ]]; then
      name=${match[1]}
    else
      continue
    fi
    name=${name%%\(*}
    (( ${names[(Ie)$name]} )) && continue
    names+=($name) lines+=($n)
  done

  local -a missed
  local -i i
  for (( i = 1; i <= $#names; i++ )); do
    (( ${+called[${names[i]}]} )) || missed+=("zsh-vi-mode.zsh:${lines[i]} ${names[i]}")
  done
  local -i total=$#names hit=$(( $#names - $#missed ))
  local pct=$(( total ? 100.0 * hit / total : 0 ))
  local summary="Function coverage: $hit of $total functions called ($(printf %.1f $pct)%)"

  print -r -- ""
  print -r -- "$summary"
  if (( $#missed )); then
    print -r -- "Not called by any test:"
    print -rl -- "  "${^missed}
  fi

  if [[ -n $ZT_COVERAGE_BADGE ]]; then
    local color=red
    if (( pct >= 90 )); then color=brightgreen
    elif (( pct >= 75 )); then color=green
    elif (( pct >= 60 )); then color=yellow
    fi
    print -r -- "{\"schemaVersion\": 1, \"label\": \"function coverage\", \"message\": \"$(printf %.0f $pct)%\", \"color\": \"$color\"}" > $ZT_COVERAGE_BADGE
  fi

  if [[ -n $GITHUB_STEP_SUMMARY ]]; then
    {
      print -r -- "### $summary"
      if (( $#missed )); then
        print -r -- ""
        print -r -- "<details><summary>Not called by any test ($#missed)</summary>"
        print -r -- ""
        print -rl -- "- \`"${^missed}"\`"
        print -r -- ""
        print -r -- "</details>"
      fi
    } >> $GITHUB_STEP_SUMMARY
  fi
  return $status_tests
} always {
  command rm -rf -- $dir
}
