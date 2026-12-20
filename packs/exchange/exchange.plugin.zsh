# exchange: swap two pieces of text, as vim-exchange does. A zsh-vi-mode
# pack, which also shows how to write an extension with an operator
# keeping state between two uses, with a highlight, and line hooks.
#
#   cx{motion}   the first time, mark the text (highlighted); the second
#                time, swap it with the text marked: cxiw on foo, then
#                cxiw on bar turns "cp foo bar" into "cp bar foo"
#   cxx          the same, on the line
#   cxc          forget the text marked
#
# The text marked is forgotten when the line changes otherwise (the
# line_change hook) or a new line starts (line_init).
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(exchange)

typeset -g EXCHANGE_STYLE=${EXCHANGE_STYLE:-bg=blue}
# The text marked first: its start and end
typeset -g EXCHANGE_MARKED=

function exchange_clear() {
  setopt localoptions extendedglob
  EXCHANGE_MARKED=
  # (zle moves highlights as the text changes: they are found by style)
  region_highlight=("${(@)region_highlight:#<-> <-> ${(b)EXCHANGE_STYLE}}")
  return 0
}

# The operator (cx): its text runs from ZVM_OP_START to ZVM_OP_END
function exchange_operator() {
  if [[ $ZVM_OP_TYPE == block ]]; then
    zle -M "exchange: not for a block"
    return 1
  fi
  local -i start=$ZVM_OP_START end=$ZVM_OP_END
  if [[ -z $EXCHANGE_MARKED ]]; then
    EXCHANGE_MARKED="$start $end"
    region_highlight+=("$start $end $EXCHANGE_STYLE")
    return
  fi
  local -i start1=${EXCHANGE_MARKED% *} end1=${EXCHANGE_MARKED#* }
  exchange_clear
  if (( start < end1 && start1 < end )); then
    zle -M "exchange: the texts overlap"
    return 1
  fi
  # (the first one in the line, then the second one)
  local -i s1=$start1 e1=$end1 s2=$start e2=$end
  (( start < start1 )) && s1=$start e1=$end s2=$start1 e2=$end1
  local text1=${BUFFER:$s1:$(( e1 - s1 ))} text2=${BUFFER:$s2:$(( e2 - s2 ))}
  BUFFER=${BUFFER:0:$s1}$text2${BUFFER:$e1:$(( s2 - e1 ))}$text1${BUFFER:$e2}
  # The cursor at the start of the text swapped last, where it is now
  if (( start < start1 )); then
    CURSOR=$start
  else
    CURSOR=$(( s2 + $#text2 - $#text1 ))
  fi
}

# The line changed otherwise: the text marked isn't there any more
function exchange_line_change() {
  [[ -n $EXCHANGE_MARKED ]] && exchange_clear
  return 0
}

function exchange_setup() {
  if (( ! ${+functions[zvm_define_operator]} )); then
    print -u2 "exchange: needs a zsh-vi-mode with zvm_define_operator"
    return 1
  fi
  zvm_define_operator cx exchange_operator
  zvm_define_widget exchange_clear
  zvm_bindkey vicmd cxc exchange_clear
  zvm_line_change_commands+=(exchange_line_change)
  zvm_line_init_commands+=(exchange_clear)
}

ZVM_EXTENSIONS+=('exchange 1.0.0 exchange_setup')
