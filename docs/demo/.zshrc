# Shell config for recording the demo (see demo.tape). Neutral prompt, no
# history, and a mode badge on the right so viewers can follow the modes.

HISTFILE=/dev/null
setopt interactive_comments prompt_subst transient_rprompt

PS1='%F{blue}~/project%f %F{green}❯%f '
RPROMPT='$DEMO_MODE_BADGE'

function zvm_after_select_vi_mode() {
  case $ZVM_MODE in
    $ZVM_MODE_NORMAL) DEMO_MODE_BADGE='%K{red}%F{black}%B NORMAL %b%f%k' ;;
    $ZVM_MODE_INSERT) DEMO_MODE_BADGE='%K{green}%F{black}%B INSERT %b%f%k' ;;
    $ZVM_MODE_VISUAL|$ZVM_MODE_VISUAL_LINE|$ZVM_MODE_VISUAL_BLOCK)
      DEMO_MODE_BADGE='%K{magenta}%F{black}%B VISUAL %b%f%k' ;;
    $ZVM_MODE_REPLACE) DEMO_MODE_BADGE='%K{yellow}%F{black}%B REPLACE %b%f%k' ;;
  esac
}

ZVM_INIT_MODE=sourcing
function zvm_config() {
  # Start every line in insert mode, so each scene starts the same way.
  ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT
}
source "${${(%):-%x}:A:h:h:h}/zsh-vi-mode.plugin.zsh"
