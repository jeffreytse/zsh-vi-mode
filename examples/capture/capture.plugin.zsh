# capture: run the command line and keep what it prints in a register,
# to put it in the next command. An example zsh-vi-mode extension: a :
# command, a named background job and writing a register.
#
#   :Capture      run the line, its output in the unnamed register (p)
#   :Capture a    in register a ("ap); A appends to it, + is the clipboard
#
#   git rev-parse --short HEAD   :Capture   ->  "capture: 1 line"
#   git show <p>                            ->  git show 9d01797
#
# The line stays as it is, and the command runs in the background, so a
# slow one doesn't block typing; pressing Enter or Ctrl-C cancels it. Its
# output (without its errors) is kept as text when it is one line, else as
# whole lines (p puts them below).
#
# Install: copy this directory into ~/.config/zsh-vi-mode/extensions, or
# source this file in your .zshrc.

# The register the running job's output goes into
typeset -g CAPTURE_REGISTER=

# The :Capture command
function capture_command() {
  local reg=${1:-'"'}
  if [[ $reg != [a-zA-Z0-9+*\"] ]]; then
    zle -M "capture: not a register: $reg"
    return 1
  fi
  if [[ -z ${BUFFER//[[:space:]]/} ]]; then
    zle -M "capture: nothing to run"
    return 1
  fi
  CAPTURE_REGISTER=$reg
  # (a job of its own name: one :Capture at a time, and it doesn't cancel
  # other extensions' jobs, nor theirs it)
  zvm_async -n capture capture_done capture_run "$BUFFER"
  zle -M "capture: running..."
}

# The job: the command line, run in a subshell
function capture_run() {
  eval "$1"
}

# Back from the job, with its output in REPLY and its status as $1
function capture_done() {
  local out=$REPLY
  if [[ -z $out ]]; then
    zle -M "capture: no output (status $1)"
    return
  fi
  local -a all=("${(@f)out}")
  local -i lines=$#all
  if (( lines > 1 )); then
    zvm_register_set $CAPTURE_REGISTER $out line
  else
    zvm_register_set $CAPTURE_REGISTER $out
  fi
  local msg="capture: $lines line"
  (( lines > 1 )) && msg+=s
  [[ $CAPTURE_REGISTER != '"' ]] && msg+=" in register $CAPTURE_REGISTER"
  (( $1 )) && msg+=" (status $1)"
  zle -M $msg
}

function capture_setup() {
  if (( ! ${+functions[zvm_register_set]} )); then
    print -u2 "capture: needs a zsh-vi-mode with zvm_register_set"
    return 1
  fi
  zvm_define_command Capture capture_command
}

ZVM_EXTENSIONS+=('capture 1.0.0 capture_setup')
