# calc: a calculator on the command line. A zsh-vi-mode pack, which also
# shows how to write an extension with line hooks, an operator and the
# expression register.
#
# A line starting with = and a space is worked out when you press Enter,
# instead of run, and its result is shown under it as you type:
#
#   = 2*(3+4)            14
#   = *2                 28     (an operator first: on from the last result)
#   = _ / 3              9.33333333333333   (_ or ans: the last result)
#   = sqrt(2)^10         32     (^ is a power; sqrt sin cos tan log log10
#                                exp floor ceil abs... and pi, e)
#   = 1_000_000 / 7      142857.142857143
#   = 200 + 10%          220    (15% of 80 -> 12, 80 - 25% -> 60, 7 % 2 -> 1)
#   = [#16] 255          16#FF  ([##16] -> FF, [#_] 1234567 -> 1_234_567)
#   = 0x1f + 0b11        34
#
# With a / , a decimal point or a function, it works with decimals (7/2 ->
# 3.5). Only numbers, operators and these functions are worked out, so no
# command can run. The line stays in the history as you typed it.
#
# It works out Vim's expression register too: in normal mode, "= reads an
# expression on the line below (as : does: Up and Down for the ones
# before, Esc cancels, Enter on nothing works out the last one again),
# and its value is the register for the next command: "=2*21<CR>p puts
# 42 (P, and in visual mode p, too). On the : line, <C-r>=2*21<CR> puts
# 42 in it.
#
# In normal mode, g={motion} replaces the arithmetic of a motion or text
# object with its value (g== the line, g= the selection in visual mode):
#
#   dd bs=1024*64 count=2   g=iW on 1024*64  ->  dd bs=65536 count=2
#   sleep $((60*15))        g=i(              ->  sleep $((900))
#
# With numbat or qalc installed, an expression zsh can't work out goes to
# it, for units, conversions and more (shown as you type too, from the
# background):
#
#   = 5 tons * 10m/s^2           5 tonne × 10 metre / second²
#                                  = 50 ton·m/s²    [Force]
#   = _ * 120ft -> kWh           ... = 0.508 kWh    [Energy or Torque]
#   = 7.25$ per hour * 40h/week to EUR/year       = 14136.3 €/yr
#
# (no quotes needed: the line never goes to the shell). ZVM_CALC_ENGINE
# chooses: auto (the default: zsh, then numbat, else qalc), zsh, numbat
# or qalc. Currencies make them fetch exchange rates. Set
# ZVM_CALC_REGISTER (e.g. +) to put each result of a = line in that
# register too. As you type, a calculator is asked once typing stops for
# ZVM_CALC_DELAY seconds (0.1; 0 asks at once, one at a time).
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(calc)

: ${ZVM_CALC_ENGINE:=auto}
typeset -g ZVM_CALC_REGISTER=${ZVM_CALC_REGISTER-}
: ${ZVM_CALC_DELAY=0.1}
# The last result (_), and why the last expression failed
typeset -g ZVM_CALC_LAST= ZVM_CALC_ERROR=
# Whether the expression prepared last works with decimals
typeset -g ZVM_CALC_FLOAT=false
# The = line accepted (as typed), its result or error, and whether it
# failed; the result shown under the line; PREDISPLAY before it
typeset -g ZVM_CALC_TYPED= ZVM_CALC_PENDING= ZVM_CALC_FAILED=
typeset -g ZVM_CALC_SHOWN= ZVM_CALC_PREDISPLAY=
# What a calculator printed for the last expression (pretty), the
# expression the preview asked one about, and whether it is still at it
typeset -g ZVM_CALC_DISPLAY= ZVM_CALC_ASKED= ZVM_CALC_ASKING=
# The expression the preview saw last, when it changed (EPOCHREALTIME),
# and whether the wait for typing to stop is on
typeset -g ZVM_CALC_SEEN= ZVM_CALC_CHANGED=0 ZVM_CALC_WAITING=

# sqrt, sin... (without it, they are unknown names)
zmodload zsh/mathfunc 2>/dev/null
zmodload zsh/datetime 2>/dev/null

# The math functions an expression can use
typeset -ga ZVM_CALC_FUNCTIONS=(
  abs acos acosh asin asinh atan atanh cbrt ceil cos cosh erf erfc exp
  expm1 fabs floor gamma hypot int lgamma log log10 log1p log2 rint sin
  sinh sqrt tan tanh
)

# The arithmetic of an expression for $(( )), in REPLY, with
# ZVM_CALC_FLOAT telling if it works with decimals; return 1 with the
# reason in ZVM_CALC_ERROR when it isn't only numbers, operators and the
# math functions (so that nothing else ever gets to $(( )))
function zvm_calc_prepare() {
  setopt localoptions extendedglob
  local MATCH MBEGIN MEND
  local -a match mbegin mend
  local expr=${${1##[[:space:]]#}%%[[:space:]]#} base= out= name=
  ZVM_CALC_FLOAT=false
  # (a base for the result first, as zsh's: [#16], [##2], [#_])
  if [[ $expr == (#b)(\[\#(\#|)[0-9]#(_[0-9]#|)\])[[:space:]]#(*) ]]; then
    base=$match[1]
    expr=$match[4]
  fi
  # (percentages: N% of X, X + N%, X - N%, N%; % before a number is the
  # remainder)
  expr=${expr//(#b)([0-9.]##)[[:space:]]#%[[:space:]]#of[[:space:]]##/(${match[1]}/100.)*}
  if [[ $expr == (#b)(*[^-+[:space:]])[[:space:]]#([-+])[[:space:]]#([0-9.]##)[[:space:]]#% ]]; then
    expr="(${match[1]})*(1${match[2]}${match[3]}/100.)"
  elif [[ $expr == (#b)([0-9.]##)[[:space:]]#% ]]; then
    expr="${match[1]}/100."
  fi
  if [[ -z $expr ]]; then
    ZVM_CALC_ERROR='nothing to work out'
    return 1
  fi
  # (each piece: a number, a name or an operator)
  while [[ -n $expr ]]; do
    if [[ $expr == (#b)(0[xX][0-9a-fA-F_]##|0[bB][01_]##)(*) ]]; then
      out+=$match[1]
    elif [[ $expr == (#b)(([0-9][0-9_]#(.[0-9_]#|)|.[0-9][0-9_]#)([eE][-+]#[0-9]##|))(*) ]]; then
      out+=$match[1]
      [[ $match[1] == *[.eE]* ]] && ZVM_CALC_FLOAT=true
      expr=$match[5]
      continue
    elif [[ $expr == (#b)([[:alpha:]_][[:alnum:]_]#)(*) ]]; then
      name=$match[1]
      case $name in
        _|ans)
          if [[ -z $ZVM_CALC_LAST ]]; then
            ZVM_CALC_ERROR='no last result yet'
            return 1
          fi
          if [[ $ZVM_CALC_LAST != (-|)([0-9][0-9.]#([eE][-+]#[0-9]##|)|[0-9]##\#[0-9a-zA-Z_]##) ]]; then
            ZVM_CALC_ERROR="the last result isn't a number: $ZVM_CALC_LAST"
            return 1
          fi
          out+="($ZVM_CALC_LAST)"
          [[ $ZVM_CALC_LAST == *[.eE]* ]] && ZVM_CALC_FLOAT=true
          ;;
        pi) out+=3.141592653589793 ZVM_CALC_FLOAT=true;;
        e) out+=2.718281828459045 ZVM_CALC_FLOAT=true;;
        *)
          if (( ! ${ZVM_CALC_FUNCTIONS[(Ie)$name]} )) ||
            [[ $match[2] != [[:space:]]#\(* ]]; then
            ZVM_CALC_ERROR="unknown name: $name"
            return 1
          fi
          out+=$name
          ZVM_CALC_FLOAT=true
          ;;
      esac
    elif [[ $expr == (#b)([[:space:]]##)(*) ]]; then
      out+=' '
    elif [[ $expr == (#b)(\^)(*) ]]; then
      # (^ is a power, as on a calculator)
      out+='**'
    elif [[ $expr == (#b)([-+*/%\(\)\&|~\<\>!=?:,])(*) ]]; then
      out+=$match[1]
      [[ $match[1] == / ]] && ZVM_CALC_FLOAT=true
    else
      ZVM_CALC_ERROR="not arithmetic: ${expr[1]}"
      return 1
    fi
    expr=$match[2]
  done
  # (a base for the result: whole numbers)
  [[ -n $base ]] && ZVM_CALC_FLOAT=false
  REPLY="$base $out"
}

# The value of an expression with zsh's arithmetic, in REPLY; return 1
# with the reason in ZVM_CALC_ERROR, or 2 when it isn't arithmetic (for
# a calculator then)
function zvm_calc_zsh() {
  zvm_calc_prepare "$1" || return 2
  local arith=$REPLY float=$ZVM_CALC_FLOAT out=
  # (in a subshell: a wrong expression, e.g. 1/0, only fails there)
  if ! out=$( { $float && setopt forcefloat; print -r -- $(( $arith )) } 2>&1 ); then
    ZVM_CALC_ERROR=${${out##*: }:-not arithmetic}
    return 1
  fi
  if $float; then
    printf -v out '%.15g' $out
  fi
  [[ $out == -0 ]] && out=0
  # (a number, not inf or nan; in a base, its digits: [##16] 255 -> FF)
  if [[ $arith != \[* && $out != (-|)[0-9]* ]]; then
    ZVM_CALC_ERROR="not a finite number: $out"
    return 1
  fi
  REPLY=$out
}

# The calculator for what zsh can't work out, in REPLY; return 1 with
# none. numbat first: it says when it doesn't know a name, where qalc
# guesses one (foo bar -> 1 femtobar·B²).
function zvm_calc_engine() {
  case $ZVM_CALC_ENGINE in
    auto)
      if (( ${+commands[numbat]} )); then
        REPLY=numbat
      elif (( ${+commands[qalc]} )); then
        REPLY=qalc
      else
        return 1
      fi
      ;;
    qalc|numbat)
      (( ${+commands[$ZVM_CALC_ENGINE]} )) || return 1
      REPLY=$ZVM_CALC_ENGINE
      ;;
    *) return 1;;
  esac
}

# The command working out an expression with a calculator, in reply: the
# expression is one argument, never given to the shell. With pretty,
# numbat shows it as it read it, and the dimension of its value.
#   zvm_calc_command <engine> <expression> [pretty]
function zvm_calc_command() {
  setopt localoptions extendedglob
  local MATCH MBEGIN MEND
  local -a match mbegin mend
  # (the last result for _ and ans, in parentheses; a space first: -3 is
  # no option)
  local expr=" $2 " out=
  while [[ $expr == (#b)(*[^[:alnum:]_])(_|ans)([^[:alnum:]_]*) ]]; do
    out="(${ZVM_CALC_LAST})${match[3]}$out"
    expr=$match[1]
  done
  expr=${${:-$expr$out}% }
  case $1 in
    qalc) reply=(qalc -t "$expr");;
    numbat)
      reply=(numbat)
      if [[ -n $3 ]]; then
        reply+=(--pretty-print=always)
        [[ -t 1 && -z $NO_COLOR ]] && reply+=(--color=always)
      fi
      reply+=(-e "$expr")
      ;;
  esac
}

# The value in the output of a calculator, in REPLY: its last line,
# without colors, numbat's "= " and [dimension], with - for qalc's −
function zvm_calc_output_value() {
  setopt localoptions extendedglob
  local out=${1//$'\e'\[[0-9;]#m/}
  out=${${out%%[[:space:]]#}##*$'\n'}
  out=${${out##[[:space:]]#}#= }
  out=${out%%[[:space:]](#c2,)\[*\]}
  REPLY=${out//−/-}
}

# The value of an expression with qalc or numbat, in REPLY; return 1 with
# the reason in ZVM_CALC_ERROR, or 2 without either of them. With
# pretty, what to print for it (or for its error) in ZVM_CALC_DISPLAY.
#   zvm_calc_external <expression> [pretty]
function zvm_calc_external() {
  setopt localoptions extendedglob
  local MATCH MBEGIN MEND
  local -a match mbegin mend reply
  local engine= out=
  ZVM_CALC_DISPLAY=
  zvm_calc_engine || return 2
  engine=$REPLY
  zvm_calc_command $engine "$1" $2
  out=$("${reply[@]}" </dev/null 2>&1)
  local -i ret=$?
  local plain=${out//$'\e'\[[0-9;]#m/}
  plain=${${plain##[[:space:]]#}%%[[:space:]]#}
  if (( ret )) || [[ -z $plain || $plain == (#i)error:* ]]; then
    # (one line: numbat's message under the ^^^, else the first line)
    if [[ $engine == numbat &&
      $plain == (#b)*$'\n'[^$'\n']#│[[:space:]]#\^##[[:space:]]##([^$'\n']##)* ]]; then
      ZVM_CALC_ERROR=$match[1]
    else
      ZVM_CALC_ERROR=${${${plain%%$'\n'*}#(#i)error:[[:space:]]#}:-$engine failed}
    fi
    [[ -n $2 ]] && ZVM_CALC_DISPLAY=${${out%%[[:space:]]#}%$'\n'Interpreter stopped}
    return 1
  fi
  [[ -n $2 && $engine == numbat ]] && ZVM_CALC_DISPLAY=${out%%[[:space:]]#}
  zvm_calc_output_value "$out"
}

# The value of an expression in REPLY, with zsh's arithmetic, else (on
# Enter) qalc or numbat as ZVM_CALC_ENGINE says; return 1 with the
# reason in ZVM_CALC_ERROR
#   zvm_calc_eval <expression> [zsh|pretty]
# (zsh: only zsh's arithmetic, returning 2 when it isn't arithmetic;
# pretty: what to print in ZVM_CALC_DISPLAY when a calculator works it
# out)
function zvm_calc_eval() {
  ZVM_CALC_DISPLAY=
  case $ZVM_CALC_ENGINE in
    qalc|numbat)
      if [[ $2 != zsh ]]; then
        zvm_calc_external "$1" $2
        case $? in
          0) return 0;;
          2) ZVM_CALC_ERROR="$ZVM_CALC_ENGINE isn't installed";;
        esac
        return 1
      fi
      ;;
  esac
  # (arithmetic zsh can't work out, e.g. 1/0, is no calculator's either)
  zvm_calc_zsh "$1"
  local -i ret=$?
  (( ret == 2 )) || return ret
  [[ $2 == zsh || $ZVM_CALC_ENGINE == zsh ]] && return ret
  local error=$ZVM_CALC_ERROR
  zvm_calc_external "$1" $2
  case $? in
    0) return 0;;
    # (no calculator: why zsh couldn't)
    2) ZVM_CALC_ERROR=$error;;
  esac
  return 1
}

# An expression typed on the = line or in the = register: one starting with
# an operator goes on from the last result (*2 -> _*2), in REPLY
function zvm_calc_continue() {
  setopt localoptions extendedglob
  REPLY=$1
  if [[ -n $ZVM_CALC_LAST && $1 == [[:space:]]#[+*/%^]* ]]; then
    REPLY="_ $1"
  fi
}

# The expression of a = line, in REPLY; return 1 for another line
function zvm_calc_line_expr() {
  setopt localoptions extendedglob
  local MATCH MBEGIN MEND
  local -a match mbegin mend
  [[ $1 == (#b)[[:space:]]#=[[:space:]]##(*[^[:space:]]*) ]] || return 1
  REPLY=$match[1]
}

# The result of a = line as it is typed, under it (line_change): from
# zsh's arithmetic, else (units...) from qalc or numbat in the background
function zvm_calc_preview() {
  setopt localoptions extendedglob
  local msg= REPLY= expr=
  local -a reply
  if zvm_calc_line_expr "$BUFFER"; then
    zvm_calc_continue "$REPLY"
    expr=$REPLY
    zvm_calc_eval "$expr" zsh
    local -i ret=$?
    if (( ret == 0 )); then
      msg="= $REPLY"
      # (a whole number: in hexadecimal and binary too)
      if [[ $REPLY == [0-9]## ]] && (( ${#REPLY} < 16 && REPLY > 9 )); then
        msg+="   0x${(L)$(( [##16] REPLY ))}  0b$(( [##2] REPLY ))"
      fi
    elif (( ret == 2 )) && [[ $ZVM_CALC_ENGINE != zsh ]] && zvm_calc_engine; then
      # (the answer before stays until this one's comes)
      msg=$ZVM_CALC_SHOWN
      [[ $expr == "$ZVM_CALC_SEEN" ]] || ZVM_CALC_CHANGED=$EPOCHREALTIME
      zvm_calc_ask $REPLY "$expr"
    fi
  fi
  ZVM_CALC_SEEN=$expr
  [[ -n $expr ]] || ZVM_CALC_ASKED=
  if [[ $msg != "$ZVM_CALC_SHOWN" ]]; then
    ZVM_CALC_SHOWN=$msg
    zle -M "$msg"
  fi
  return 0
}

# Ask a calculator about the line for the preview, once typing stops for
# ZVM_CALC_DELAY seconds, and one at a time: a key typed meanwhile starts
# nothing (a job a key, cancelled by the next, would hold up each key);
# the wait, or the answer, asks again when the line changed
#   zvm_calc_ask <engine> <expression>
function zvm_calc_ask() {
  setopt localoptions extendedglob
  [[ $2 == "$ZVM_CALC_ASKED" || -n $ZVM_CALC_ASKING ]] && return 0
  local -F delay=0 left=0
  [[ $ZVM_CALC_DELAY == ([0-9]##|[0-9]#.[0-9]##) ]] && delay=$ZVM_CALC_DELAY
  (( left = ZVM_CALC_CHANGED + delay - EPOCHREALTIME ))
  if (( left > 0.005 )); then
    [[ -n $ZVM_CALC_WAITING ]] && return 0
    ZVM_CALC_WAITING=1
    zvm_async -n calc-wait zvm_calc_waited zvm_calc_after $left true
    return 0
  fi
  local -a reply
  ZVM_CALC_ASKED=$2 ZVM_CALC_ASKING=1
  zvm_calc_command $1 "$2"
  zvm_async -n calc zvm_calc_preview_done "${reply[@]}"
}

# The wait for typing to stop is over (zvm_async): the line as it is now
function zvm_calc_waited() {
  ZVM_CALC_WAITING=
  zvm_calc_preview
}

# A command run after some seconds (the preview's delay, in its job)
#   zvm_calc_after <seconds> <command> [args...]
function zvm_calc_after() {
  # (zselect: no sleep process; it returns 1 when the time is up)
  if zmodload zsh/zselect 2>/dev/null; then
    local -i hundredths=$(( $1 * 100 + 1 ))
    zselect -t $hundredths
  else
    sleep $1
  fi
  shift
  "$@"
}

# The answer of qalc or numbat for the preview (zvm_async)
function zvm_calc_preview_done() {
  local out=$REPLY REPLY= msg=
  ZVM_CALC_ASKING=
  # (the line changed meanwhile: what it has now instead)
  if ! zvm_calc_line_expr "$BUFFER" ||
    { zvm_calc_continue "$REPLY"; [[ $REPLY != "$ZVM_CALC_ASKED" ]]; }; then
    zvm_calc_preview
    return
  fi
  REPLY=
  if (( $1 == 0 )) && [[ -n $out && $out != (#i)error:* ]]; then
    zvm_calc_output_value "$out"
    msg="= $REPLY"
  fi
  ZVM_CALC_SHOWN=$msg
  zle -M "$msg"
}

# A = line accepted: worked out instead of run (line_finish). Its text is
# shown as typed (PREDISPLAY), the line left empty so nothing runs, and
# the result printed before the next prompt (zvm_calc_precmd).
function zvm_calc_line_finish() {
  local REPLY=
  zvm_calc_line_expr "$BUFFER" || return 0
  ZVM_CALC_TYPED=$BUFFER
  zvm_calc_continue "$REPLY"
  if zvm_calc_eval "$REPLY" pretty; then
    ZVM_CALC_PENDING=$REPLY ZVM_CALC_FAILED=
    [[ -n $ZVM_CALC_REGISTER ]] &&
      zvm_register_set "$ZVM_CALC_REGISTER" "$REPLY" 2>/dev/null
  else
    ZVM_CALC_PENDING=$ZVM_CALC_ERROR ZVM_CALC_FAILED=1
  fi
  ZVM_CALC_SHOWN= ZVM_CALC_ASKED= ZVM_CALC_ASKING=
  ZVM_CALC_SEEN= ZVM_CALC_CHANGED=0 ZVM_CALC_WAITING=
  ZVM_CALC_PREDISPLAY=$PREDISPLAY
  PREDISPLAY+=$BUFFER
  BUFFER=
}

# The = line in the history as it was typed (zshaddhistory: the line
# itself is empty)
function zvm_calc_history() {
  [[ -n $ZVM_CALC_TYPED ]] || return 0
  if [[ ! -o hist_ignore_space || $ZVM_CALC_TYPED != [[:space:]]* ]]; then
    print -sr -- "$ZVM_CALC_TYPED"
    # (written now, as zsh does with these options)
    if [[ -o inc_append_history || -o share_history ||
      -o inc_append_history_time ]]; then
      fc -AI
    fi
  fi
  return 1
}

# The result of the = line, before the next prompt (precmd)
function zvm_calc_precmd() {
  [[ -n $ZVM_CALC_TYPED ]] || return 0
  if [[ -n $ZVM_CALC_FAILED ]]; then
    if [[ -n $ZVM_CALC_DISPLAY ]]; then
      print -ru2 -- "$ZVM_CALC_DISPLAY"
    else
      print -ru2 -- "calc: $ZVM_CALC_PENDING"
    fi
  else
    print -r -- "${ZVM_CALC_DISPLAY:-$ZVM_CALC_PENDING}"
    ZVM_CALC_LAST=$ZVM_CALC_PENDING
  fi
  ZVM_CALC_TYPED= ZVM_CALC_PENDING= ZVM_CALC_FAILED= ZVM_CALC_DISPLAY=
}

# A new line: what the last = line changed undone (line_init)
function zvm_calc_line_init() {
  ZVM_CALC_SHOWN= ZVM_CALC_ASKED= ZVM_CALC_ASKING=
  ZVM_CALC_SEEN= ZVM_CALC_CHANGED=0 ZVM_CALC_WAITING=
  if [[ -n $ZVM_CALC_PREDISPLAY || -n $PREDISPLAY ]]; then
    PREDISPLAY=$ZVM_CALC_PREDISPLAY
    ZVM_CALC_PREDISPLAY=
  fi
}

# The expression register: "=2*21<CR>p puts 42, <C-r>= on the : line
# inserts it (ZVM_EXPRESSION_FUNC): the value of an expression in REPLY,
# or why it failed (return 1)
function zvm_calc_expression() {
  zvm_calc_continue "$1"
  if ! zvm_calc_eval "$REPLY"; then
    REPLY="calc: $ZVM_CALC_ERROR"
    return 1
  fi
  ZVM_CALC_LAST=$REPLY
}

# The operator (g=): each piece of arithmetic in its text, from
# ZVM_OP_START to ZVM_OP_END, replaced with its value
function zvm_calc_operator() {
  setopt localoptions extendedglob
  local MATCH MBEGIN MEND
  local -a match mbegin mend
  if [[ $ZVM_OP_TYPE == block ]]; then
    zle -M "calc: not for a block"
    return 1
  fi
  local text=${BUFFER:$ZVM_OP_START:$((ZVM_OP_END - ZVM_OP_START))}
  local out= rest=$text REPLY= run= open= close= core=
  local -i n=0
  # (each run of number and operator characters, the rest kept as it is)
  while [[ $rest == (#b)([^0-9.+*/%\(\)-]#)([0-9.+*/%\(\)-]##)(*) ]]; do
    out+=$match[1]
    rest=$match[3]
    run=$match[2]
    # (parentheses around it stay, as in $((60*15)) -> $((900)), unless
    # the expression needs them, as in (1+2)*3 -> 9)
    open=${(M)run##\(#} close=${(M)run%%\)#}
    core=${${run#$open}%$close}
    if [[ -n $core ]] && zvm_calc_operand "$core"; then
      out+=$open$REPLY$close
      (( n++ ))
    elif zvm_calc_operand "$run"; then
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

# The value of a piece of arithmetic in the text of g=, in REPLY: with an
# operator between two numbers (so a number alone stays), zsh's only
function zvm_calc_operand() {
  setopt localoptions extendedglob
  [[ $1 == *[0-9.\)][-+*/%]##[0-9.\(]* ]] || return 1
  zvm_calc_eval "$1" zsh
}

function zvm_calc_setup() {
  if (( ! ${+functions[zvm_define_operator]} )); then
    print -u2 "calc: needs a zsh-vi-mode with zvm_define_operator"
    return 1
  fi
  zvm_define_operator g= zvm_calc_operator

  # (the = line)
  local hook
  for hook in line_change:zvm_calc_preview line_finish:zvm_calc_line_finish \
    line_init:zvm_calc_line_init; do
    local list=zvm_${hook%%:*}_commands
    (( ${${(P)list}[(Ie)${hook#*:}]} )) || set -A $list "${(@P)list}" ${hook#*:}
  done
  autoload -Uz add-zsh-hook
  add-zsh-hook zshaddhistory zvm_calc_history
  add-zsh-hook precmd zvm_calc_precmd

  # (the expression register: "= and <C-r>= on the : line)
  [[ -z $ZVM_EXPRESSION_FUNC ]] && ZVM_EXPRESSION_FUNC=zvm_calc_expression
}

ZVM_EXTENSIONS+=('calc 1.0.0 zvm_calc_setup')
