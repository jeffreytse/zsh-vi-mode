# case: convert names between snake_case, camelCase, kebab-case and
# UPPER_CASE. A zsh-vi-mode pack, which also shows how to write an
# extension with several keys sharing one widget, repeated with .
#
#   crs   to snake_case
#   crc   to camelCase
#   crk   to kebab-case
#   cru   to UPPER_CASE
#
#   export myApiKey=...   cru  ->  export MY_API_KEY=...
#   --dry_run             crk  ->  --dry-run
#
# On the name under the cursor: letters, digits, _ and - (a - before it,
# an option's, is kept). . repeats it, so crs then w. converts the next.
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(case)

# One name in REPLY, in the case of a key: s, c, k or u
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

# crs, crc, crk, cru: the name under the cursor (letters, digits, _ and
# -, after any - of an option), in the case of the last key; on a blank,
# nothing
function zvm_case_name() {
  setopt localoptions extendedglob
  local keys=${ZVM_KEYS:-$KEYS} REPLY
  local -i start=$CURSOR end
  [[ ${BUFFER[CURSOR+1]} == [[:alnum:]_-] ]] || return 1
  while [[ ${BUFFER[start]} == [[:alnum:]_-] ]]; do (( start-- )); done
  while [[ ${BUFFER[start+1]} == - ]]; do (( start++ )); done
  (( end = start ))
  while [[ ${BUFFER[end+1]} == [[:alnum:]_-] ]]; do (( end++ )); done
  (( end > start )) || return 1
  zvm_case_convert ${BUFFER:$start:$((end - start))} ${keys[-1]}
  BUFFER=${BUFFER:0:$start}$REPLY${BUFFER:$end}
  CURSOR=$start
  zvm_repeatable cr${keys[-1]}
}

function zvm_case_setup() {
  if (( ! ${+functions[zvm_repeatable]} )); then
    print -u2 "case: needs a zsh-vi-mode with zvm_repeatable"
    return 1
  fi
  zvm_define_widget zvm_case_name
  # (not in visual mode, where c changes the selection at once)
  local key
  for key in s c k u; do
    zvm_bindkey vicmd cr$key zvm_case_name
  done
}

ZVM_EXTENSIONS+=('case 1.0.0 zvm_case_setup')
