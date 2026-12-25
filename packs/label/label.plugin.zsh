# label: jump to any place on the line with two characters and a label.
# A zsh-vi-mode pack, which also shows how to write a motion that reads
# keys and shows labels over the text.
#
#   <Leader>s{char}{char}   (\s by default) every place where the two
#                           characters are gets a label (a letter, shown
#                           over its first character); type it to jump
#                           there. With one place only, it jumps at once.
#                           Esc or another key: nowhere.
#
# It works after an operator (d\sxy deletes up to there, without it, as
# Vim's / does) and in visual mode. The places nearest the cursor, on
# both sides, get the first labels.
#
# Options (set before or after the pack is loaded):
#
#   ZVM_LABEL_KEYS    the labels, in order (default: the home row first,
#                     asdfghjklqwertyuiopzxcvbnm)
#   ZVM_LABEL_STYLE   how the labels are highlighted (default:
#                     fg=black,bg=yellow,bold)
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(label)

: ${ZVM_LABEL_KEYS=asdfghjklqwertyuiopzxcvbnm}
: ${ZVM_LABEL_STYLE=fg=black,bg=yellow,bold}

# The places (from 0) where <chars> is in BUFFER, but the cursor's, the
# nearest first (before, on a tie), in reply
#   zvm_label_places <chars>
function zvm_label_places() {
  local chars=$1
  local -a found
  local -i i d
  reply=()
  for (( i = 0; i + $#chars <= $#BUFFER; i++ )); do
    (( i == CURSOR )) && continue
    [[ ${BUFFER:$i:$#chars} == "$chars" ]] || continue
    (( d = i < CURSOR ? 2 * (CURSOR - i) : 2 * (i - CURSOR) + 1 ))
    found+=("${(l:10::0:)d} $i")
  done
  for i in ${${(on)found}#* }; do
    reply+=($i)
  done
}

# Show the labels over their places, read one, put the line back; the
# place (in REPLY) of the label typed, or return 1
#   zvm_label_pick <places...>
function zvm_label_pick() {
  local buffer=$BUFFER key
  local -a highlight=("${region_highlight[@]}")
  local -i i n=$(( $# < $#ZVM_LABEL_KEYS ? $# : $#ZVM_LABEL_KEYS )) p
  for (( i = 1; i <= n; i++ )); do
    p=${@[i]}
    BUFFER[p+1]=${ZVM_LABEL_KEYS[i]}
    region_highlight+=("$p $((p + 1)) $ZVM_LABEL_STYLE")
  done
  zle -R
  read -k 1 key
  BUFFER=$buffer
  region_highlight=("${highlight[@]}")
  zle -R
  i=${ZVM_LABEL_KEYS[(i)${(b)key}]}
  (( i <= n )) || return 1
  REPLY=${@[i]}
}

# The motion: two characters, then a label
function zvm_label_jump() {
  local c1 c2 REPLY
  local -a reply
  zle -M 'label: '
  zle -R
  read -k 1 c1 || return 1
  [[ $c1 == $'\e' ]] && { zle -M ''; return 1 }
  zle -M "label: $c1"
  zle -R
  read -k 1 c2 || return 1
  zle -M ''
  [[ $c2 == $'\e' ]] && return 1
  zvm_label_places "$c1$c2"
  case $#reply in
    0) zle -M "label: $c1$c2 is nowhere else"; return 1;;
    1) CURSOR=$reply[1];;
    *) zvm_label_pick "${reply[@]}" || return 1
       CURSOR=$REPLY;;
  esac
}

function zvm_label_setup() {
  if (( ! ${+ZVM_LEADER} )); then
    print -u2 "label: needs a zsh-vi-mode with ZVM_LEADER"
    return 1
  fi
  zvm_define_widget zvm_label_jump
  local keymap
  for keymap in vicmd visual viopp; do
    zvm_bindkey $keymap '<Leader>s' zvm_label_jump
  done
}

ZVM_EXTENSIONS+=('label 1.0.0 zvm_label_setup')
