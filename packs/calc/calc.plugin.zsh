# calc: replace arithmetic with its value. A zsh-vi-mode pack, which also
# shows how to write an extension with an operator that changes text.
#
#   g={motion}   work out the arithmetic of a motion or text object (g=iW)
#   g==          the arithmetic of the line (3g==: 3 lines)
#   g=           the arithmetic of the selection, in visual mode
#
#   dd bs=1024*64 count=2   g=iW on 1024*64  ->  dd bs=65536 count=2
#   sleep $((60*15))        g=i(              ->  sleep $((900))
#   scale 1920/2            g=iW              ->  scale 960
#
# Each expression of the text is replaced: numbers and + - * / % ** ( ),
# without spaces. With a . or a /, it is worked out with decimals
# (7/2 -> 3.5). Nothing else is evaluated, so no command can run. . repeats
# it. A date such as 2024-12-20 is arithmetic too: give a motion that
# covers only the expression.
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(calc)

# The value of one expression in REPLY, or return 1 when it isn't one
function zvm_calc_value() {
  setopt localoptions extendedglob
  local expr=$1
  # (only numbers and operators, with an operator between two numbers)
  [[ $expr == [0-9.+*/%\(\)-]## && $expr == *[0-9.\)][-+*/%]##[0-9.\(]* ]] ||
    return 1
  if [[ $expr == *[./]* ]]; then
    # (with decimals: each whole number gets a . after it, 7/2 -> 7./2.)
    expr=${expr//(#m)[0-9.]##/$MATCH${${MATCH:#*.*}:+.}}
    # (in a subshell: a wrong expression, e.g. 1/0, only fails there)
    REPLY=$( { printf '%.15g' $(( $expr )) } 2>/dev/null ) || return 1
  else
    REPLY=$( { print -r -- $(( $expr )) } 2>/dev/null ) || return 1
  fi
  # (a number, not inf or nan)
  [[ $REPLY == [-0-9.e+]## ]]
}

# The operator (g=): its text runs from ZVM_OP_START to ZVM_OP_END
function zvm_calc_operator() {
  setopt localoptions extendedglob
  if [[ $ZVM_OP_TYPE == block ]]; then
    zle -M "calc: not for a block"
    return 1
  fi
  local text=${BUFFER:$ZVM_OP_START:$((ZVM_OP_END - ZVM_OP_START))}
  local out= rest=$text REPLY
  local -i n=0
  # (each run of number and operator characters, the rest kept as it is)
  while [[ $rest == (#b)([^0-9.+*/%\(\)-]#)([0-9.+*/%\(\)-]##)(*) ]]; do
    out+=$match[1]
    rest=$match[3]
    local run=$match[2]
    # (parentheses around it stay, as in $((60*15)) -> $((900)), unless
    # the expression needs them, as in (1+2)*3 -> 9)
    local open=${(M)run##\(#} close=${(M)run%%\)#}
    local core=${${run#$open}%$close}
    if [[ -n $core ]] && zvm_calc_value $core; then
      out+=$open$REPLY$close
      (( n++ ))
    elif zvm_calc_value $run; then
      out+=$REPLY
      (( n++ ))
    else
      out+=$run
    fi
  done
  out+=$rest
  if (( ! n )); then
    zle -M "calc: no arithmetic here"
    return 1
  fi
  BUFFER=${BUFFER:0:$ZVM_OP_START}$out${BUFFER:$ZVM_OP_END}
  CURSOR=$ZVM_OP_START
}

function zvm_calc_setup() {
  if (( ! ${+functions[zvm_define_operator]} )); then
    print -u2 "calc: needs a zsh-vi-mode with zvm_define_operator"
    return 1
  fi
  zvm_define_operator g= zvm_calc_operator
}

ZVM_EXTENSIONS+=('calc 1.0.0 zvm_calc_setup')
