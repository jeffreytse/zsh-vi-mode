# argument: text objects for the arguments of a command line, as the shell
# splits them (quotes and all). A zsh-vi-mode pack, which also shows how
# to write an extension with text objects.
#
#   ia   an argument: cia changes it, yia yanks it, via selects it
#   aa   an argument and the space after it (or before it, for the last
#        one): daa deletes it
#
# In echo "hello world" 'a b', the arguments are echo, "hello world" and
# 'a b': no more picking quotes and spaces by hand. On a space, it is the
# next argument.
#
# A text object is a widget that selects text: it sets MARK and CURSOR (the
# first and the last character), bound in operator pending mode (viopp),
# for the operators, and in visual mode.
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(argument)

# The argument at the cursor (or after it): its start and end (after its
# last character) in reply
function zvm_argument_find() {
  local -a words=("${(@Z+n+)BUFFER}")
  local w rest prefix
  local -i pos=0 start end
  for w in "${words[@]}"; do
    rest=${BUFFER:$pos}
    # ("$w": as it is, a \ or ~ in it too)
    prefix=${rest%%"$w"*}
    start=$(( pos + $#prefix )) end=$(( start + $#w )) pos=end
    if (( CURSOR < end )); then
      reply=($start $end)
      return 0
    fi
  done
  return 1
}

function zvm_argument_inner() {
  local -a reply
  zvm_argument_find || return 1
  MARK=${reply[1]}
  CURSOR=$(( reply[2] - 1 ))
}

function zvm_argument_around() {
  setopt localoptions extendedglob
  local -a reply
  zvm_argument_find || return 1
  local -i start=${reply[1]} end=${reply[2]}
  local after=${(M)${BUFFER:$end}##[[:blank:]]#}
  if (( $#after )); then
    (( end += $#after ))
  else
    # (the last one: with the space before it)
    local before=${(M)${BUFFER:0:$start}%%[[:blank:]]#}
    (( start -= $#before ))
  fi
  MARK=$start
  CURSOR=$(( end - 1 ))
}

function zvm_argument_setup() {
  zvm_define_widget zvm_argument_inner
  zvm_define_widget zvm_argument_around
  local keymap
  for keymap in viopp visual; do
    zvm_bindkey $keymap ia zvm_argument_inner
    zvm_bindkey $keymap aa zvm_argument_around
  done
}

ZVM_EXTENSIONS+=('argument 1.0.0 zvm_argument_setup')
