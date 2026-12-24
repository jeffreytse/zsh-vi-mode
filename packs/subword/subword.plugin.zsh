# subword: motions and text objects for the parts of a name: myApiKey,
# user_id, --dry-run, HTTPServer, v2. A zsh-vi-mode pack, which also shows
# how to write an extension with motions.
#
#   \w  \b  \e   (<Leader>w...) to the start of the next part, the start of this or the
#                previous one, the end of this or the next one (w, b and e
#                for the parts of a word); with a count, and after an
#                operator: d\w, c\e
#   i\w          a part: ci\w on Api of myApiKey changes it
#   a\w          a part and the _ or - after it (or before it, for the
#                last one): da\w on id of user_id gives user
#
# A part is a run of lowercase letters (after a capital: Api), of capitals
# (HTTP of HTTPServer) or of digits. The keys start with the leader key,
# \ by default (Vim's, which Vim leaves free): with ZVM_LEADER=' ' (set
# in zvm_config) they are Space w, Space b, Space e.
#
# A motion is a widget that moves the cursor, bound in normal mode, in
# visual mode and in operator pending mode (viopp), where the text up to
# the cursor is used, without the character it lands on, as in Vim. \e is
# inclusive there, as e is: its widget sets the region instead (MARK).
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(subword)

# The parts of BUFFER: their starts and ends (after the last character)
# in reply, in order
function zvm_subword_parts() {
  local c class prev=O next
  local -i i n=$#BUFFER start=-1
  reply=()
  for (( i = 1; i <= n; i++ )); do
    c=${BUFFER[i]}
    case $c in
      [[:upper:]]) class=U;;
      [[:lower:]]) class=L;;
      [[:digit:]]) class=D;;
      *) class=O;;
    esac
    if [[ $class == O ]]; then
      (( start >= 0 )) && reply+=($start $(( i - 1 ))) start=-1
    elif [[ $prev == O ]] || [[ $prev != $class && "$prev$class" != UL ]]; then
      (( start >= 0 )) && reply+=($start $(( i - 1 )))
      start=$(( i - 1 ))
    elif [[ $prev$class == UU && ${BUFFER[i+1]} == [[:lower:]] ]]; then
      # (HTTPServer: S starts Server)
      reply+=($start $(( i - 1 )))
      start=$(( i - 1 ))
    fi
    prev=$class
  done
  (( start >= 0 )) && reply+=($start $n)
}

# The motions: to the start of the next part (w), the start of this or the
# previous one (b), the end of this or the next one (e), count times
function zvm_subword_move() {
  local -a reply
  local -i count=${NUMERIC:-1} i k pos=$CURSOR
  zvm_subword_parts
  for (( i = 0; i < count; i++ )); do
    case $1 in
      w)
        for (( k = 1; k < $#reply; k += 2 )); do
          (( reply[k] > pos )) && { pos=${reply[k]}; continue 2; }
        done
        pos=$#BUFFER
        ;;
      b)
        for (( k = $#reply - 1; k >= 1; k -= 2 )); do
          (( reply[k] < pos )) && { pos=${reply[k]}; continue 2; }
        done
        pos=0
        ;;
      e)
        for (( k = 2; k <= $#reply; k += 2 )); do
          (( reply[k] - 1 > pos )) && { pos=$(( reply[k] - 1 )); continue 2; }
        done
        ;;
    esac
  done
  CURSOR=$pos
}

function zvm_subword_forward() { zvm_subword_move w }
function zvm_subword_backward() { zvm_subword_move b }
function zvm_subword_end() { zvm_subword_move e }

# \e after an operator: inclusive, as e is (the region from the cursor)
function zvm_subword_end_inclusive() {
  local -i from=$CURSOR
  zvm_subword_move e
  MARK=$from
}

# The part at the cursor (or after it): its start and end in reply
function zvm_subword_find() {
  local -a parts
  local -i k
  zvm_subword_parts
  parts=($reply)
  for (( k = 1; k < $#parts; k += 2 )); do
    if (( CURSOR < parts[k+1] )); then
      reply=(${parts[k]} ${parts[k+1]})
      return 0
    fi
  done
  return 1
}

function zvm_subword_inner() {
  local -a reply
  zvm_subword_find || return 1
  MARK=${reply[1]}
  CURSOR=$(( reply[2] - 1 ))
}

function zvm_subword_around() {
  setopt localoptions extendedglob
  local -a reply
  zvm_subword_find || return 1
  local -i start=${reply[1]} end=${reply[2]}
  # (the _ or - after it, when a part follows them; else the ones before)
  local after=${(M)${BUFFER:$end}##[-_]##}
  if (( $#after )) && [[ ${BUFFER[end+$#after+1]} == [[:alnum:]] ]]; then
    (( end += $#after ))
  else
    local before=${(M)${BUFFER:0:$start}%%[-_]##}
    (( $#before )) && [[ ${BUFFER[start-$#before]} == [[:alnum:]] ]] &&
      (( start -= $#before ))
  fi
  MARK=$start
  CURSOR=$(( end - 1 ))
}

function zvm_subword_setup() {
  local widget keymap key='<Leader>'
  if (( ! ${+ZVM_LEADER} )); then
    print -u2 "subword: needs a zsh-vi-mode with ZVM_LEADER"
    return 1
  fi
  for widget in zvm_subword_{forward,backward,end,end_inclusive,inner,around}; do
    zvm_define_widget $widget
  done
  for keymap in vicmd visual viopp; do
    zvm_bindkey $keymap "${key}w" zvm_subword_forward
    zvm_bindkey $keymap "${key}b" zvm_subword_backward
  done
  zvm_bindkey vicmd "${key}e" zvm_subword_end
  zvm_bindkey visual "${key}e" zvm_subword_end
  zvm_bindkey viopp "${key}e" zvm_subword_end_inclusive
  for keymap in viopp visual; do
    zvm_bindkey $keymap "i${key}w" zvm_subword_inner
    zvm_bindkey $keymap "a${key}w" zvm_subword_around
  done
}

ZVM_EXTENSIONS+=('subword 1.0.0 zvm_subword_setup')
