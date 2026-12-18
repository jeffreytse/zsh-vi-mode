# sudo: put sudo before the command line, or take it away. An example
# zsh-vi-mode extension: a widget, a key, and . to repeat it.
#
#   gS   toggle sudo before the line (in normal mode); on an empty line,
#        the last command with sudo, for when it said "Permission denied"
#
# Install: copy this directory into ~/.config/zsh-vi-mode/extensions, or
# source this file in your .zshrc.

function sudo_toggle() {
  # (. does it again)
  zvm_repeatable
  if [[ -z ${BUFFER//[[:space:]]/} ]]; then
    BUFFER=$(fc -ln -1 2>/dev/null)
    CURSOR=$#BUFFER
  fi
  if [[ $BUFFER == sudo\ * ]]; then
    BUFFER=${BUFFER#sudo }
    CURSOR=$(( CURSOR > 5 ? CURSOR - 5 : 0 ))
  else
    BUFFER="sudo $BUFFER"
    CURSOR+=5
  fi
}

function sudo_setup() {
  if (( ! ${+functions[zvm_repeatable]} )); then
    print -u2 "sudo: needs a zsh-vi-mode with zvm_repeatable"
    return 1
  fi
  zvm_define_widget sudo_toggle
  zvm_bindkey vicmd gS sudo_toggle
}

ZVM_EXTENSIONS+=('sudo 1.0.0 sudo_setup')
