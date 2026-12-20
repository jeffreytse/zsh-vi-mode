# replace: replace text with a register, as ReplaceWithRegister does. A
# zsh-vi-mode pack, which also shows how to write an extension with the
# registers in an operator.
#
#   gr{motion}   replace the text of a motion or text object (griw)
#   grr          replace the line (3grr: 3 lines)
#   gr           replace the selection, in visual mode
#
# The register is the unnamed one, or the one named before ("agriw). The
# register is kept (the text replaced doesn't go into it), so the same text
# can replace something else next, and . repeats it with the same register.
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(replace)

# The operator (gr): its text runs from ZVM_OP_START to ZVM_OP_END
function zvm_replace_operator() {
  if [[ $ZVM_OP_TYPE == block ]]; then
    zle -M "replace: not for a block"
    return 1
  fi
  local REPLY
  local -a reply
  zvm_register_name
  zvm_register_get $REPLY
  local text=$REPLY
  if [[ $ZVM_OP_TYPE == line ]]; then
    # (whole lines: without their last newline, which stays)
    local -i end=$ZVM_OP_END
    [[ ${BUFFER[end]} == $'\n' ]] && (( end-- ))
    BUFFER=${BUFFER:0:$ZVM_OP_START}$text${BUFFER:$end}
  else
    BUFFER=${BUFFER:0:$ZVM_OP_START}$text${BUFFER:$ZVM_OP_END}
  fi
  CURSOR=$ZVM_OP_START
}

function zvm_replace_setup() {
  if (( ! ${+functions[zvm_register_get]} )); then
    print -u2 "replace: needs a zsh-vi-mode with zvm_register_get"
    return 1
  fi
  zvm_define_operator gr zvm_replace_operator
}

ZVM_EXTENSIONS+=('replace 1.0.0 zvm_replace_setup')
