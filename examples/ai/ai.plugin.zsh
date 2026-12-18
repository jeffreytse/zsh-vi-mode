# ai: ask an AI to fix your command line, or to write one, without
# leaving it. An example zsh-vi-mode extension: a background job, a key
# and a : command.
#
#   gA            fix the command line (in normal mode): a typo, a wrong
#                 option, a missing quote
#   :Ai <what>    write a command doing it: :Ai find files over 1G here
#
# The answer replaces the line, for you to read: it is never run. u undoes
# it. The shell keeps working while the AI thinks (a background job).
#
# It works with any AI command line tool reading a prompt on its input:
# llm, claude -p, ollama run <model>... The first one found is used, or
# set AI_COMMAND, e.g. AI_COMMAND=(ollama run llama3.2).
#
# Install: copy this directory into ~/.config/zsh-vi-mode/extensions, or
# source this file in your .zshrc.

(( ${+AI_COMMAND} )) || typeset -ga AI_COMMAND=()

# The AI command to run, in reply
function ai_command() {
  reply=("${AI_COMMAND[@]}")
  (( $#reply )) && return 0
  if (( ${+commands[llm]} )); then
    reply=(llm)
  elif (( ${+commands[claude]} )); then
    reply=(claude -p)
  elif (( ${+commands[ollama]} )); then
    reply=(ollama run llama3.2)
  else
    return 1
  fi
}

# Ask the AI, in the background: ai_ask <prompt>
function ai_ask() {
  local -a reply
  if ! ai_command; then
    zle -M "ai: no AI tool found (llm, claude, ollama): set AI_COMMAND"
    return 1
  fi
  zle -M "ai: thinking..."
  # (a job named after the extension: asking again replaces it)
  zvm_async -n ai ai_answer ai_run "$1" "${reply[@]}"
}

# (in the background) ai_run <prompt> <command...>
function ai_run() {
  print -r -- "$1" | "${@:2}"
}

# The answer: the command, without Markdown fences around it
function ai_answer() {
  setopt localoptions extendedglob
  if (( $1 )) || [[ -z ${REPLY//[[:space:]]/} ]]; then
    zle -M "ai: no answer (status $1)"
    return
  fi
  local answer=${REPLY##[[:space:]]#}
  answer=${${answer#\`\`\`[[:alnum:]]#$'\n'}%%$'\n'#\`\`\`[[:space:]]#}
  BUFFER=${answer%%[[:space:]]#}
  CURSOR=$#BUFFER
  zle -M ""
}

# gA: fix the line
function ai_fix() {
  [[ -n ${BUFFER//[[:space:]]/} ]] || return 0
  ai_ask "Fix this zsh command line. Answer with the fixed command only, \
no explanation:"$'\n'"$BUFFER"
}

# :Ai <what to do>
function ai_write() {
  if [[ -z $ZVM_EX_ARGS ]]; then
    zle -M "usage: :Ai <what the command should do>"
    return 1
  fi
  ai_ask "Write a zsh command line doing this. Answer with the command \
only, no explanation:"$'\n'"$ZVM_EX_ARGS"
}

function ai_setup() {
  if (( ! ${+functions[zvm_async]} )); then
    print -u2 "ai: needs a zsh-vi-mode with zvm_async"
    return 1
  fi
  zvm_define_widget ai_fix
  zvm_bindkey vicmd gA ai_fix
  zvm_define_command Ai ai_write
}

ZVM_EXTENSIONS+=('ai 1.0.0 ai_setup')
