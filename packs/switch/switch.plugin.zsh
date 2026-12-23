# switch: Ctrl-A and Ctrl-X switch words as well as numbers. A zsh-vi-mode
# pack, which also shows how to write an extension with handlers for the
# keyword switches.
#
#   Ctrl-A   the next word (in normal mode)
#   Ctrl-X   the previous one
#
#   if true && [[ $day == Monday ]]   Ctrl-A  ->  false, ||, Tuesday
#   curl -X GET                               ->  curl -X POST
#   deploy --env dev                          ->  deploy --env staging
#
# The words are in groups, ZVM_SWITCH_GROUPS, each a list of words separated
# by spaces that Ctrl-A goes through in order and round: booleans
# (true/false, yes/no, on/off, y/n, t/f), operators (&&/||, ++/--, ==/!=,
# ===/!==, and/or, + - * /), weekdays and months (in full or in three
# letters), and words often switched in commands. Without this pack,
# Ctrl-A and Ctrl-X change only numbers, as in Vim and Neovim.
#
# Dates and versions too, the part under the cursor:
#
#   --since 2026-12-31   Ctrl-A on 31  ->  2027-01-01 (and on 12: 2027-01-31)
#   image:v1.2.3         Ctrl-A on 2   ->  v1.3.0 (the parts after it: 0)
#
# A date (YYYY-MM-DD) goes by the calendar: a day after the last of a
# month is the first of the next, and a month on keeps the day if it can
# (2027-01-31 -> 2027-02-28). A version (major.minor.patch, with a v,
# -pre or +build or not) goes up as a release does: the parts after the
# one going up start again at 0; going down changes only that one.
#
# The case of the word is kept (get -> post, Get -> Post), and so are
# the dashes of an option (--no -> --yes). A count switches several times
# (3 Ctrl-A), and . repeats it.
#
# Add groups of your own in your .zshrc. They come before its own, and
# the first group with the word is the one it switches in, so one of
# yours can also change one of its own:
#
#   ZVM_SWITCH_GROUPS+=('red green blue' 'dev test staging prod')
#
# Its own are added when it is loaded, as zsh-vi-mode starts; to take
# some out (here y/n and t/f), do it then:
#
#   zvm_after_init_commands+=('ZVM_SWITCH_GROUPS=(${ZVM_SWITCH_GROUPS:#(y n|t f)})')
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(switch)

typeset -ga ZVM_SWITCH_GROUPS
() {
  local group
  for group in \
    'true false' 'yes no' 'on off' 'y n' 't f' \
    '&& ||' '++ --' '== !=' '=== !==' 'and or' '+ - * /' \
    'sun mon tue wed thu fri sat' \
    'sunday monday tuesday wednesday thursday friday saturday' \
    'jan feb mar apr may jun jul aug sep oct nov dec' \
    'january february march april may june july august september october november december' \
    'dev staging prod' \
    'GET POST PUT PATCH DELETE' \
    'http https' \
    'debug info warn error' \
    'start stop restart' \
    'enable disable' \
    'push pull' \
    'up down' \
    'major minor patch' \
    'min max' \
    'public private'
  do
    (( ${ZVM_SWITCH_GROUPS[(Ie)$group]} )) || ZVM_SWITCH_GROUPS+=("$group")
  done
}

# The handler: it gets the word under the cursor and "true" (Ctrl-A) or
# "false" (Ctrl-X), and prints the new word, then where the part replaced
# starts and ends in the word. It prints nothing for a word of no group,
# so the next handler gets it.
function zvm_switch_groups() {
  setopt localoptions extendedglob
  local word=$1 increase=$2 group part
  local -a words
  local -i i n
  # (the whole word, else without the dashes of an option: --no)
  local -i bpos
  local -a starts=(0)
  (( ${#${(M)word##[+-]##}} )) && starts+=(${#${(M)word##[+-]##}})
  for bpos in $starts; do
    part=${word:$bpos}
    [[ -n $part ]] || continue
    for group in $ZVM_SWITCH_GROUPS; do
      words=(${=group})
      # (the word in any case: GET, get or Get)
      i=${${(L)words}[(Ie)${(L)part}]}
      (( i )) || continue
      n=$#words
      if $increase; then
        (( i = i % n + 1 ))
      else
        (( i = (i + n - 2) % n + 1 ))
      fi
      local new=${(L)words[i]}
      # (the case of the word: all capitals, a capital first, or none)
      if [[ $part == [[:upper:]]## && $#part -gt 1 ]]; then
        new=${(U)new}
      elif [[ $part == [[:upper:]]* ]]; then
        new=${(U)new[1]}${new[2,-1]}
      fi
      print -r -- $new $bpos $#word
      return
    done
  done
}

# The days of a month of a year, in REPLY
function zvm_switch_days() {
  local -i y=$1 m=$2
  case $m in
    2) REPLY=$(( (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 ? 29 : 28 ));;
    4|6|9|11) REPLY=30;;
    *) REPLY=31;;
  esac
}

# The handlers of dates and versions: the one under the cursor (they
# look around the word, from ZVM_SWITCH_START), printed as the switch
# handlers do, with where the cursor goes in it (the same part, for the
# next of a count)
function zvm_switch_date() {
  local increase=$2 MATCH REPLY
  local -a match mbegin mend
  local -i MBEGIN MEND off=0 b e p y m d days delta
  $increase && delta=1 || delta=-1
  while [[ ${BUFFER:$off} =~ '([0-9]{4})-([0-9]{2})-([0-9]{2})' ]]; do
    (( b = off + MBEGIN - 1, e = off + MEND, off = e ))
    (( CURSOR >= e )) && continue
    (( CURSOR < b )) && return
    # (not in a longer number)
    (( b > 0 )) && [[ ${BUFFER[b]} == [0-9] ]] && return
    [[ ${BUFFER[e+1]} == [0-9] ]] && return
    (( y = 10#$match[1], m = 10#$match[2], d = 10#$match[3] ))
    zvm_switch_days $y $m; days=$REPLY
    (( m >= 1 && m <= 12 && d >= 1 && d <= days )) || return
    (( p = CURSOR - b ))
    if (( p < 4 )); then
      (( y += delta ))
    elif (( p < 7 )); then
      (( m += delta ))
      (( m > 12 )) && (( m = 1, y++ ))
      (( m < 1 )) && (( m = 12, y-- ))
    else
      (( d += delta ))
      if (( d > days )); then
        (( d = 1, m++ ))
        (( m > 12 )) && (( m = 1, y++ ))
      elif (( d < 1 )); then
        (( m-- ))
        (( m < 1 )) && (( m = 12, y-- ))
        zvm_switch_days $y $m; d=$REPLY
      fi
    fi
    (( y >= 0 && y <= 9999 )) || return
    zvm_switch_days $y $m
    (( d > REPLY )) && d=$REPLY
    print -r -- ${(l:4::0:)y}-${(l:2::0:)m}-${(l:2::0:)d} \
      $(( b - ZVM_SWITCH_START )) $(( e - ZVM_SWITCH_START )) $p
    return
  done
}

function zvm_switch_version() {
  local increase=$2 MATCH
  local -a match mbegin mend parts
  local -i MBEGIN MEND off=0 b e p i n at
  while [[ ${BUFFER:$off} =~ '[0-9]+\.[0-9]+\.[0-9]+' ]]; do
    (( b = off + MBEGIN - 1, e = off + MEND, off = e ))
    (( CURSOR >= e )) && continue
    (( CURSOR < b )) && return
    # (three parts, not more: 1.2.3.4 is no version, nor 10.0.0.1)
    (( b > 0 )) && [[ ${BUFFER[b]} == [0-9.] ]] && return
    [[ ${BUFFER[e+1]} == [0-9] || ${BUFFER:$e:2} == .[0-9] ]] && return
    parts=(${(s:.:)MATCH})
    # (the part under the cursor; on a dot, the one after it)
    (( p = CURSOR - b, at = 0 ))
    for (( i = 1; i <= 3; i++ )); do
      (( at += $#parts[i] + 1 ))
      (( p < at - 1 )) && break
    done
    (( i > 3 )) && i=3
    if $increase; then
      (( parts[i] = 10#$parts[i] + 1 ))
      for (( n = i + 1; n <= 3; n++ )); do parts[n]=0; done
    else
      (( parts[i] = 10#$parts[i] > 0 ? 10#$parts[i] - 1 : 0 ))
    fi
    # (the cursor on the last digit of that part)
    (( p = 0 ))
    for (( n = 1; n <= i; n++ )); do (( p += $#parts[n] + 1 )); done
    print -r -- ${(j:.:)parts} $(( b - ZVM_SWITCH_START )) \
      $(( e - ZVM_SWITCH_START )) $(( p - 2 ))
    return
  done
}

function zvm_switch_setup() {
  if (( ! ${+zvm_switch_keyword_handlers} )); then
    print -u2 "switch: needs a zsh-vi-mode with zvm_switch_keyword_handlers"
    return 1
  fi
  local handler
  for handler in zvm_switch_date zvm_switch_version zvm_switch_groups; do
    (( ${zvm_switch_keyword_handlers[(Ie)$handler]} )) ||
      zvm_switch_keyword_handlers+=($handler)
  done
}

ZVM_EXTENSIONS+=('switch 1.0.0 zvm_switch_setup')
