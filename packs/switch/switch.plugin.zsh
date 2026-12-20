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

function zvm_switch_setup() {
  if (( ! ${+zvm_switch_keyword_handlers} )); then
    print -u2 "switch: needs a zsh-vi-mode with zvm_switch_keyword_handlers"
    return 1
  fi
  (( ${zvm_switch_keyword_handlers[(Ie)zvm_switch_groups]} )) ||
    zvm_switch_keyword_handlers+=(zvm_switch_groups)
}

ZVM_EXTENSIONS+=('switch 1.0.0 zvm_switch_setup')
