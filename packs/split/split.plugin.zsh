# split: split a long command into lines, and join it back. A zsh-vi-mode
# pack, which also shows how to change the line with the shell's own
# parser.
#
#   gS   on a line of one command: split it, then join it back
#
#   a | b && c; d              gS  ->  a |
#                                        b &&
#                                        c
#                                      d
#
#   docker run --rm -v a:/b img     gS  ->  docker run \
#                                             --rm \
#                                             -v a:/b img
#
# A line with |, |&, && or || at its top (not in ( ), { } or $( )) is
# split after each of them, where the shell goes on without a \; ; ends a
# line. A line of one command is split before each option, a \ ending the
# line before. gS on a line of a split command (one ending in \, | or &&,
# or following one) joins it back into one line. . repeats it.
#
# Options (set before or after the pack is loaded):
#
#   ZVM_SPLIT_INDENT   the spaces before a line going on (default: 2)
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(split)

: ${ZVM_SPLIT_INDENT=2}

# Whether a line goes on in the next one: ends in \ or an operator
function zvm_split_goes_on() {
  setopt localoptions extendedglob
  # ((*) and not *: with ksh_glob set, *( starts ksh's "zero or more")
  [[ $1 == (*[^\\]|)\\ || $1 == (*)(\||\|\&|\&\&|\|\|)[[:blank:]]# ]]
}

# The line split, in reply (one each), indented as line is. It is cut
# where the shell's own words (${(z)}) start and end, so the text in
# between is kept as it is
#   zvm_split_line <line>
function zvm_split_line() {
  setopt localoptions extendedglob
  local line=$1 indent=${(M)1##[[:blank:]]#} pad=${(l:$ZVM_SPLIT_INDENT:: :)}
  local -a words=(${(z)line}) starts ends out cuts
  local word
  local -i pos=0 depth=0 k at
  reply=()
  # (where each word is in the line)
  for word in $words; do
    while [[ ${line:$pos:1} == [[:blank:]] ]]; do (( pos++ )); done
    [[ ${line:$pos:$#word} == "$word" ]] || return 1
    starts+=($pos)
    (( pos += $#word ))
    ends+=($pos)
  done
  (( $#words )) || return 1
  # The operators at the top (not in ( ), { }, (( )) or [[ ]]): a line
  # ends after each one (; is left out)
  for (( k = 1; k <= $#words; k++ )); do
    case $words[k] in
      '('|'{'|'(('|'[[') (( depth++ ));;
      ')'|'}'|'))'|']]') (( depth-- ));;
      '|'|'|&'|'&&'|'||'|';') (( depth == 0 && k < $#words )) && cuts+=($k);;
    esac
  done
  at=$starts[1]
  if (( $#cuts )); then
    local lead=$indent
    for k in $cuts; do
      if [[ $words[k] == ';' ]]; then
        out+=("$lead${line:$at:$(( ends[k-1] - at ))}")
        lead=$indent
      else
        out+=("$lead${line:$at:$(( ends[k] - at ))}")
        lead=$indent$pad
      fi
      at=$starts[k+1]
    done
    out+=("$lead${line:$at}")
  else
    # (one command: a line from each option on, a \ ending the one before)
    local lead=$indent
    for (( k = 2; k <= $#words; k++ )); do
      [[ $words[k] == -?* ]] || continue
      out+=("$lead${line:$at:$(( ends[k-1] - at ))} \\")
      lead=$indent$pad at=$starts[k]
    done
    (( $#out )) && out+=("$lead${line:$at}")
  fi
  (( $#out > 1 )) || return 1
  # (no blanks ending a line)
  reply=("${(@)out%%[[:blank:]]#}")
}

# gS: split the line of the cursor, or join the command it is part of
function zvm_split_toggle() {
  setopt localoptions extendedglob
  local REPLY
  local -a lines=("${(@ps:\n:)BUFFER}") reply
  local -i n first last i
  zvm_ex_line_of $CURSOR; n=$REPLY
  first=n last=n
  while (( first > 1 )) && zvm_split_goes_on "$lines[first-1]"; do
    (( first-- ))
  done
  while (( last < $#lines )) && zvm_split_goes_on "$lines[last]"; do
    (( last++ ))
  done
  if (( first < last )); then
    # Join: \ and the new line go, an operator keeps one space after it
    local joined=$lines[first] next
    for (( i = first + 1; i <= last; i++ )); do
      next=${lines[i]##[[:blank:]]#}
      if [[ $joined == (*[^\\]|)\\ ]]; then
        joined=${${joined%\\}%%[[:blank:]]#}" $next"
      else
        joined=${joined%%[[:blank:]]#}" $next"
      fi
    done
    lines[first,last]=("$joined")
  else
    if ! zvm_split_line "$lines[n]"; then
      zle -M "split: nothing to split"
      return 1
    fi
    lines[n,n]=("${reply[@]}")
  fi
  BUFFER=${(pj:\n:)lines}
  # (the cursor on the first character of the command, not blank)
  local before=${(pj:\n:)lines[1,first-1]}
  CURSOR=$(( first > 1 ? $#before + 1 : 0 ))
  CURSOR+=${#${(M)lines[first]##[[:blank:]]#}}
  zvm_repeatable
}

function zvm_split_setup() {
  zvm_define_widget zvm_split_toggle
  zvm_bindkey vicmd gS zvm_split_toggle
}

ZVM_EXTENSIONS+=('split 1.0.0 zvm_split_setup')
