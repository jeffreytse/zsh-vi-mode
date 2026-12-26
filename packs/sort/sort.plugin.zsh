# sort: an operator that sorts. A zsh-vi-mode pack, which also shows how
# to write an operator that works on lines and on a part of a line.
#
#   gs{motion}   sort: the words of a part of a line, the items of a
#                list (with a comma), or lines (gsip, gsj)
#   gss          the words of the line (of each line, for a count: 3gss
#                sorts lines)
#   gs           in visual mode, the selection
#
#   apt install zsh git curl     gs$ on zsh  ->  apt install curl git zsh
#   --only=web,db,api            gsiW        ->  --only=api,db,web
#   cmd z "y x" a                gs$ on z    ->  cmd "y x" a z
#
# Words are the shell's (a quoted one is one), and what is between them
# is kept: only their order changes. A list's items are split at its
# commas, after any name= before it (kept in front); an empty one stays
# where it is. Lines are sorted as Vim's :sort does.
#
# Options (set before or after the pack is loaded):
#
#   ZVM_SORT_FLAGS   how to sort (default: none, by character codes, as
#                    Vim's :sort): i to ignore case, n for the numbers in
#                    them (2 before 10), or both: ZVM_SORT_FLAGS=in
#
# Vim's own gs (sleep) is taken over, as other Vim sort operators do. With
# the surround keys on gs (ZVM_VI_SURROUND_PREFIX=gs), set ZVM_SORT_KEY
# for another key before the pack is loaded.
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(sort)

: ${ZVM_SORT_FLAGS=}
: ${ZVM_SORT_KEY=gs}

# The items sorted, in reply, by ZVM_SORT_FLAGS (i and n)
function zvm_sort_items() {
  # (by character codes, as Vim's :sort, not as the locale collates:
  # B _d a b, where en_US.UTF-8 gives _d a b B)
  local LC_ALL=C
  local flags=${ZVM_SORT_FLAGS//[^in]/}
  case $flags in
    *i*n*|*n*i*) reply=("${(@oin)@}");;
    *i*) reply=("${(@oi)@}");;
    *n*) reply=("${(@on)@}");;
    *) reply=("${(@o)@}");;
  esac
}

# The text with its items (in order in it) sorted, what is between them
# kept, in REPLY
#   zvm_sort_between <text> <items...>
function zvm_sort_between() {
  local rest=$1 item prefix
  local -a seps reply
  shift
  for item in "$@"; do
    # ("$item": as it is, a \ or ~ in it too)
    prefix=${rest%%"$item"*}
    seps+=("$prefix")
    rest=${rest:$(( $#prefix + $#item ))}
  done
  # (an empty item, as after a last comma, stays where it is)
  zvm_sort_items "${(@)@:#}"
  local -i i k=1
  REPLY=
  for (( i = 1; i <= $#; i++ )); do
    REPLY+=${seps[i]}
    [[ -n ${@[i]} ]] && REPLY+=${reply[k++]}
  done
  REPLY+=$rest
}

# Sort a text: lines when it has more than one, else the items of a list
# when it has a comma, else the shell's words; in REPLY
function zvm_sort_text() {
  setopt localoptions extendedglob
  local text=$1
  local -a items reply
  if [[ $text == *$'\n'* ]]; then
    zvm_sort_items "${(@f)text}"
    REPLY=${(pj:\n:)reply}
  elif [[ $text == *,* ]]; then
    # (a name and = before the list stay in front: --only=web,db,api)
    local head= item
    if [[ $text == (#b)([^,=]##=)(*,*) ]]; then
      head=$match[1] text=$match[2]
    fi
    # (each item without the blanks around it, kept where they are)
    for item in "${(@s:,:)text}"; do
      item=${${item##[[:blank:]]#}%%[[:blank:]]#}
      items+=("$item")
    done
    zvm_sort_between "$text" "${items[@]}"
    REPLY=$head$REPLY
  else
    items=("${(@Z+n+)text}")
    zvm_sort_between "$text" "${items[@]}"
  fi
}

# The operator: the text runs from ZVM_OP_START to ZVM_OP_END
function zvm_sort_operator() {
  if [[ $ZVM_OP_TYPE == block ]]; then
    zle -M "sort: not for a block"
    return 1
  fi
  local REPLY
  zvm_sort_text "${BUFFER:$ZVM_OP_START:$((ZVM_OP_END - ZVM_OP_START))}"
  BUFFER=${BUFFER:0:$ZVM_OP_START}$REPLY${BUFFER:$ZVM_OP_END}
  CURSOR=$ZVM_OP_START
}

function zvm_sort_setup() {
  if (( ! ${+functions[zvm_define_operator]} )); then
    print -u2 "sort: needs a zsh-vi-mode with zvm_define_operator"
    return 1
  fi
  if [[ $ZVM_VI_SURROUND_BINDKEY == s-prefix &&
    $ZVM_SORT_KEY == ${ZVM_VI_SURROUND_PREFIX:-s} ]]; then
    print -u2 "sort: $ZVM_SORT_KEY is the surround prefix; set ZVM_SORT_KEY for another key"
    return 1
  fi
  zvm_define_operator $ZVM_SORT_KEY zvm_sort_operator
}

ZVM_EXTENSIONS+=('sort 1.0.0 zvm_sort_setup')
