# case: convert names between snake_case, camelCase, kebab-case and
# UPPER_CASE. A zsh-vi-mode pack, which also shows how to write an
# extension with several operators sharing one function.
#
#   crs{motion}   to snake_case   (crsiw: the word)
#   crc{motion}   to camelCase
#   crk{motion}   to kebab-case
#   cru{motion}   to UPPER_CASE
#
#   export myApiKey=...   cruiw  ->  export MY_API_KEY=...
#   --dry_run             crkiW  ->  --dry-run
#
# Typed twice for the line (crss), or in visual mode on the selection.
# Each name in the text is converted; - before a name (an option's) is
# kept. . repeats it.
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(case)

# One name in REPLY, in the case of the operator's last key (s, c, k, u)
function zvm_case_convert() {
  setopt localoptions extendedglob
  local name=$1 to=$2
  # (the words: split at _ and -, and where a capital starts a word, as
  # in myApiKey and HTTPServer)
  name=${name//(#b)([[:lower:][:digit:]])([[:upper:]])/$match[1] $match[2]}
  name=${name//(#b)([[:upper:]])([[:upper:]][[:lower:]])/$match[1] $match[2]}
  local -a words=(${(L)${=name//[-_]/ }})
  case $to in
    s) REPLY=${(j:_:)words};;
    k) REPLY=${(j:-:)words};;
    u) REPLY=${(U)${(j:_:)words}};;
    c) REPLY=$words[1]${(j::)${(C)words[2,-1]}};;
  esac
}

# The operators (crs, crc, crk, cru): the text runs from ZVM_OP_START to
# ZVM_OP_END, and the last key of ZVM_OP_KEYS says which case
function zvm_case_operator() {
  setopt localoptions extendedglob
  if [[ $ZVM_OP_TYPE == block ]]; then
    zle -M "case: not for a block"
    return 1
  fi
  local to=${ZVM_OP_KEYS[-1]} REPLY
  local text=${BUFFER:$ZVM_OP_START:$((ZVM_OP_END - ZVM_OP_START))}
  local out= rest=$text
  # (each name: letters, digits, _ and -, after any - of an option)
  while [[ $rest == (#b)([^[:alnum:]_-]#)(-#)([[:alnum:]][[:alnum:]_-]#)(*) ]]; do
    out+=$match[1]$match[2]
    rest=$match[4]
    zvm_case_convert $match[3] $to
    out+=$REPLY
  done
  BUFFER=${BUFFER:0:$ZVM_OP_START}$out$rest${BUFFER:$ZVM_OP_END}
  CURSOR=$ZVM_OP_START
}

function zvm_case_setup() {
  if (( ! ${+functions[zvm_define_operator]} )); then
    print -u2 "case: needs a zsh-vi-mode with zvm_define_operator"
    return 1
  fi
  local key
  for key in s c k u; do
    zvm_define_operator cr$key zvm_case_operator
  done
}

ZVM_EXTENSIONS+=('case 1.0.0 zvm_case_setup')
