# danger: warn about risky commands as you type them. An example
# zsh-vi-mode extension using a line hook and highlights.
#
# As you type, the risky part of the line is highlighted, with a warning
# under it, before you press Enter:
#
#   rm -rf ~/old             deletes everything under it, without asking
#   git push --force         rewrites the history of the remote
#   git reset --hard         throws away your changes
#   chmod -R 777 /srv        lets everyone change these files
#   dd if=x.iso of=/dev/sdb  overwrites the whole device
#
# Add your own rules to DANGER_RULES (a zsh pattern, then its warning),
# and change the highlight with DANGER_STYLE.
#
# The highlight is updated by a line_change hook, which zsh-vi-mode runs
# whenever the text of the line has changed, before it is drawn.
#
# Install: copy this directory into ~/.config/zsh-vi-mode/extensions, or
# source this file in your .zshrc.

typeset -g DANGER_STYLE=${DANGER_STYLE:-fg=red,bold,underline}
(( ${+DANGER_RULES} )) || typeset -ga DANGER_RULES=(
  'rm[[:blank:]]##-[[:alpha:]]#([rR][[:alpha:]]#f|f[[:alpha:]]#[rR])[[:alpha:]]#'
    'rm -rf deletes everything under it, without asking'
  'git[[:blank:]]##push[[:blank:]]##(*[[:blank:]]|)(-f|--force)'
    'a force push rewrites the history of the remote'
  'git[[:blank:]]##reset[[:blank:]]##(*[[:blank:]]|)--hard'
    'git reset --hard throws away your changes'
  'git[[:blank:]]##clean[[:blank:]]##-[[:alpha:]]#f'
    'git clean -f deletes the files git does not track'
  'chmod[[:blank:]]##(*[[:blank:]]|)777'
    'chmod 777 lets everyone change these files'
  'dd[[:blank:]]##(*[[:blank:]]|)of=/dev/'
    'dd onto a device overwrites the whole device'
  'mkfs(.[[:alnum:]]##|)[[:blank:]]'
    'mkfs erases the whole filesystem'
)
# The warning shown now
typeset -g DANGER_SHOWN=

function danger_check() {
  setopt localoptions extendedglob
  local -a match mbegin mend
  region_highlight=("${(@)region_highlight:#<-> <-> ${(b)DANGER_STYLE}}")
  local -i i
  for (( i = 1; i < $#DANGER_RULES; i += 2 )); do
    # (the part of the line matching the rule: highlighted)
    if [[ $BUFFER == (#b)(*)(${~DANGER_RULES[i]})* ]]; then
      region_highlight+=("$#match[1] $(( $#match[1] + $#match[2] )) $DANGER_STYLE")
      if [[ $DANGER_SHOWN != ${DANGER_RULES[i+1]} ]]; then
        DANGER_SHOWN=${DANGER_RULES[i+1]}
        zle -M "⚠ $DANGER_SHOWN"
      fi
      return 0
    fi
  done
  if [[ -n $DANGER_SHOWN ]]; then
    DANGER_SHOWN=
    zle -M ""
  fi
  return 0
}

function danger_setup() {
  zvm_line_change_commands+=(danger_check)
  zvm_line_init_commands+=('DANGER_SHOWN=')
}

ZVM_EXTENSIONS+=('danger 1.0.0 danger_setup')
