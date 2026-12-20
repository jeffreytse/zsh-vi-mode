# toggle: Ctrl-A and Ctrl-X cycle through words often switched in
# commands. A zsh-vi-mode pack, which also shows how to write an extension
# with a handler for the keyword switches.
#
#   Ctrl-A   the next word of its group (in normal mode)
#   Ctrl-X   the previous one
#
#   curl -X GET     Ctrl-A  ->  curl -X POST
#   deploy --env dev        ->  deploy --env staging
#   --log-level debug       ->  --log-level info
#
# The case of the word is kept (get -> post, Get -> Post). A count
# switches several times (3 Ctrl-A), and . repeats it. Set your own groups
# in TOGGLE_GROUPS, each a list of words separated by spaces, before or
# after this extension is loaded:
#
#   TOGGLE_GROUPS+=('red green blue')
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(toggle)

typeset -ga TOGGLE_GROUPS
(( $#TOGGLE_GROUPS )) || TOGGLE_GROUPS=(
  'dev staging prod'
  'GET POST PUT PATCH DELETE'
  'http https'
  'debug info warn error'
  'start stop restart'
  'enable disable'
  'push pull'
  'up down'
  'major minor patch'
  'min max'
  'public private'
)

# The handler: it gets the word under the cursor and "true" (Ctrl-A) or
# "false" (Ctrl-X), and prints the new word, then where the part replaced
# starts and ends in the word (here all of it). It prints nothing for a
# word of no group, so the next handler gets it.
function toggle_switch() {
  setopt localoptions extendedglob
  local word=$1 increase=$2 group
  local -a words
  local -i i n
  for group in $TOGGLE_GROUPS; do
    words=(${=group})
    # (the word in any case: GET, get or Get)
    i=${${(L)words}[(Ie)${(L)word}]}
    (( i )) || continue
    n=$#words
    if $increase; then
      (( i = i % n + 1 ))
    else
      (( i = (i + n - 2) % n + 1 ))
    fi
    local new=${(L)words[i]}
    # (the case of the word: all capitals, a capital first, or none)
    if [[ $word == [[:upper:]]## && $#word -gt 1 ]]; then
      new=${(U)new}
    elif [[ $word == [[:upper:]]* ]]; then
      new=${(U)new[1]}${new[2,-1]}
    fi
    print -r -- $new 0 $#word
    return
  done
}

function toggle_setup() {
  if (( ! ${+zvm_switch_keyword_handlers} )); then
    print -u2 "toggle: needs a zsh-vi-mode with zvm_switch_keyword_handlers"
    return 1
  fi
  (( ${zvm_switch_keyword_handlers[(Ie)toggle_switch]} )) ||
    zvm_switch_keyword_handlers+=(toggle_switch)
}

ZVM_EXTENSIONS+=('toggle 1.0.0 toggle_setup')
