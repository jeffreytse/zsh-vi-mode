# jump: go to the directories you use, from normal mode, :cd and the
# shell. A zsh-vi-mode pack.
#
#   Ctrl-O / Ctrl-I   back / forward through the directories of this shell
#                     (Vim's jump list; a count goes further), the line
#                     being typed kept
#   gf                go to the directory under the cursor (a file: open
#                     it with $EDITOR), as Vim's gf
#   :cd {keywords}    go to the best directory you have been to whose
#                     path has the keywords in order, the last one in its
#                     name (:cd proj api -> ~/work/project/api); a
#                     directory that exists is gone to as it is
#   :cd               pick one of the directories you have been to, most
#   :cd -             used first; the latest ones; the parents of this
#   :cd ..            one
#
# Directories are ranked by how often and how lately you went there. The
# keywords match whatever their case, unless one has a capital.
#
# Picking uses ZVM_JUMP_FILTER (a command reading the directories, one a
# line, and printing the one picked: fzf when it is installed), else a
# numbered list shown under the line (its key goes there).
#
# Options (set before or after the pack is loaded):
#
#   ZVM_JUMP_FILE      where the directories are kept
#                      (default: ~/.local/share/zsh-vi-mode/jump, under
#                      XDG_DATA_HOME when set)
#   ZVM_JUMP_FILTER    the command picking a directory (default: fzf's,
#                      when installed)
#   ZVM_JUMP_IGNORE    patterns of directories not kept (default: none;
#                      HOME and / are never kept)
#   ZVM_JUMP_COMMAND   shell commands to define, e.g. z (default: none):
#                      z {keywords} goes to the best directory, and works
#                      as cd otherwise (z alone, z dir, z .., z -); zi
#                      [keywords] picks one. Tab completes z's directories
#                      then the best ones for the word
#
# Your history from another tool, once: zvm_jump_import <file> reads its
# path|rank|time lines, or "score path" lines (- reads them from the
# input), adding to the directories kept.
#
# Turn it on in your .zshrc (before or after zsh-vi-mode is loaded):
#
#   ZVM_PACKS+=(jump)

: ${ZVM_JUMP_FILE=${XDG_DATA_HOME:-$HOME/.local/share}/zsh-vi-mode/jump}
(( ${+ZVM_JUMP_FILTER} )) || typeset -g ZVM_JUMP_FILTER=
(( ${+ZVM_JUMP_IGNORE} )) || typeset -ga ZVM_JUMP_IGNORE=()
: ${ZVM_JUMP_COMMAND=}

# The directories kept: path -> rank|time (the last one, in seconds)
typeset -gA ZVM_JUMP_DIRS
# The jump list of this shell, and where in it this directory is
typeset -ga ZVM_JUMP_LIST
typeset -gi ZVM_JUMP_INDEX
# (set while Ctrl-O/Ctrl-I change the directory: the list stays)
typeset -g ZVM_JUMP_MOVING=

zmodload zsh/datetime 2>/dev/null
zmodload -F zsh/files b:zf_mv 2>/dev/null
zmodload zsh/mapfile 2>/dev/null

# Read the directories kept: a line each, rank|time|path. (Each step
# takes all of them at once, as do those below: a loop over them would
# be slow with many)
function zvm_jump_load() {
  setopt localoptions extendedglob
  ZVM_JUMP_DIRS=()
  [[ -r $ZVM_JUMP_FILE ]] || return 0
  local -a lines
  if (( ${+modules[zsh/mapfile]} )); then
    lines=(${(f)mapfile[$ZVM_JUMP_FILE]})
  else
    lines=(${(f)"$(<$ZVM_JUMP_FILE)"})
  fi
  lines=(${(M)lines:#[0-9.]##\|[0-9]##\|/*})
  # (none: zsh before 5.4 zips two empty arrays into one empty word)
  (( $#lines )) || return 0
  local -a dirs=("${(@)lines#[^|]#\|[^|]#\|}")
  local -a values=("${(@M)lines##[^|]#\|[^|]#}")
  ZVM_JUMP_DIRS=("${(@)dirs:^values}")
}

# Forget directories. (A directory's name is never a subscript in
# arithmetic, nor given to unset: zsh would run a $(...) in it)
#   zvm_jump_forget <directories...>
function zvm_jump_forget() {
  setopt localoptions extendedglob
  local -a gone=("$@") dirs=("${(@k)ZVM_JUMP_DIRS}")
  dirs=("${(@)dirs:|gone}")
  if (( ! $#dirs )); then
    ZVM_JUMP_DIRS=()
    return
  fi
  local -a values=("${(@)dirs/(#m)*/${ZVM_JUMP_DIRS[$MATCH]}}")
  ZVM_JUMP_DIRS=("${(@)dirs:^values}")
}

# Write them (through another file, so that a shell reading it never
# finds half of it)
function zvm_jump_save() {
  local tmp=$ZVM_JUMP_FILE.$$
  local -a dirs=("${(@k)ZVM_JUMP_DIRS}") values=("${(@v)ZVM_JUMP_DIRS}")
  [[ -d ${ZVM_JUMP_FILE:h} ]] || mkdir -p -- ${ZVM_JUMP_FILE:h} 2>/dev/null
  if (( $#dirs )); then
    printf '%s|%s\n' "${(@)values:^dirs}"
  fi 2>/dev/null >| $tmp || return 1
  if (( ${+builtins[zf_mv]} )); then
    zf_mv -f -- $tmp $ZVM_JUMP_FILE 2>/dev/null
  else
    command mv -f -- $tmp $ZVM_JUMP_FILE 2>/dev/null
  fi || { command rm -f -- $tmp; return 1; }
}

# Count a visit to a directory. When the ranks add up to more than 9000,
# all of them shrink to add up to 8000 (once in many visits), and those
# below 1 go: directories not used any more are forgotten
function zvm_jump_add() {
  setopt localoptions extendedglob
  local dir=$1 pat
  [[ $dir == (${(b)HOME:a}|/) ]] && return
  for pat in $ZVM_JUMP_IGNORE; do
    [[ $dir == ${~pat} ]] && return
  done
  zvm_jump_load
  local value=${ZVM_JUMP_DIRS[$dir]:-0|0}
  local -F 2 sum=0 r=${value%%\|*}
  (( r += 1 ))
  ZVM_JUMP_DIRS[$dir]=$r\|${EPOCHSECONDS:-$(date +%s)}
  (( sum = ${(j:+:)${(@)${(@v)ZVM_JUMP_DIRS}%%\|*}} ))
  if (( sum > 9000 )); then
    local -a least
    local -F factor=$(( 8000.0 / sum ))
    for dir in ${(k)ZVM_JUMP_DIRS}; do
      value=$ZVM_JUMP_DIRS[$dir]
      r=${value%%\|*}
      (( r *= factor ))
      if (( r < 1 )); then
        least+=($dir)
      else
        ZVM_JUMP_DIRS[$dir]=$r\|${value#*\|}
      fi
    done
    (( $#least )) && zvm_jump_forget "${least[@]}"
  fi
  zvm_jump_save
}

# The directories kept that exist, best first, whose path has the
# keywords in order, the last one in the directory's name (or in its last
# parts, when it has a /), in reply. A keyword with a capital makes the
# case count
#   zvm_jump_query [keywords...]
function zvm_jump_query() {
  setopt localoptions extendedglob
  local -a words=("$@") list gone
  local dir pat= last= tail= ci='(#i)' value w
  local -i now=${EPOCHSECONDS:-$(date +%s)} parts age score
  [[ "$*" == *[[:upper:]]* ]] && ci=
  (( $#words )) && last=${words[-1]} parts=${#${last//[^\/]/}}
  for w in $words; do pat+="*${(b)w}"; done
  pat+='*'
  zvm_jump_load
  # (those matching, found at once; then each one checked)
  local -a dirs=("${(@k)ZVM_JUMP_DIRS}")
  dirs=("${(@)dirs:#${(b)PWD}}")
  [[ -n $last ]] && dirs=("${(@M)dirs:#${~ci}${~pat}}")
  for dir in $dirs; do
    if [[ -n $last ]]; then
      # (the last keyword in the name, or in as many last parts as it has)
      if (( parts )); then
        tail=${(j:/:)${(s:/:)dir}[-$(( parts + 1 )),-1]}
      else
        tail=${dir:t}
      fi
      [[ $tail == ${~ci}*${(b)last}* ]] || continue
    fi
    [[ -d $dir ]] || { gone+=($dir); continue; }
    # Often (the rank) and lately: within an hour counts four times,
    # a day twice, a week half, older a quarter
    value=$ZVM_JUMP_DIRS[$dir]
    # (in hundredths, whole: the sort takes no fractions)
    (( score = ${value%%\|*} * 100 * ((age = now - ${value#*\|}) < 3600 ? 4 :
      age < 86400 ? 2 : age < 604800 ? 0.5 : 0.25) ))
    list+=("$score|$dir")
  done
  # (those gone: forgotten)
  if (( $#gone )); then
    zvm_jump_forget "${gone[@]}"
    zvm_jump_save
  fi
  reply=("${(@)${(@On)list}#*\|}")
}

# Pick one of the directories: by ZVM_JUMP_FILTER (fzf's by default,
# when installed), else from a numbered list shown under the line. The
# directory in REPLY; return 1 when none is picked
#   zvm_jump_pick <directories...>
function zvm_jump_pick() {
  REPLY=
  (( $# )) || return 1
  local filter=$ZVM_JUMP_FILTER
  if [[ -z $filter ]] && (( ${+commands[fzf]} )); then
    filter="fzf --height=40% --reverse --no-sort --prompt='cd> '"
  fi
  local -a shown=("${(@D)@}")
  if [[ -n $filter ]]; then
    local pick
    pick=$(print -rl -- "${shown[@]}" | eval "$filter" 2>/dev/null)
    pick=${pick%%$'\n'*}
    [[ -n $WIDGET ]] && zle reset-prompt
    [[ -n $pick ]] || return 1
    REPLY=${pick/#\~/$HOME}
    # (not one of them, as typed: its own path)
    local i=${shown[(Ie)$pick]}
    (( i )) && REPLY=${@[i]}
    return 0
  fi
  # A key each: 1-9, then a-z
  local keys=123456789abcdefghijklmnopqrstuvwxyz key
  local -a lines
  local -i i n=$(( $# < $#keys ? $# : $#keys ))
  for (( i = 1; i <= n; i++ )); do
    lines+=("${keys[i]} ${shown[i]}")
  done
  if [[ -n $WIDGET ]]; then
    zle -M "${(pj:\n:)lines}"$'\n'"(a key, Esc: none)"
    zle -R
    read -k 1 key
    zle -M ''
  else
    print -rl -- "${lines[@]}" >&2
    read -k 1 "key?(a key, Esc: none) " </dev/tty
    print >&2
  fi
  i=${keys[(i)$key]}
  (( i <= n )) || return 1
  REPLY=${@[i]}
}

# ZVM_CD_FUNC of :cd: keywords, or the lists of :cd, :cd - and :cd ..;
# a directory as it is left to :cd
function zvm_jump_cd() {
  local -a reply
  # (expanded as :cd does)
  if (( $# == 1 )) && [[ $1 != (-|..) && -d ${~${(e)1}} ]] 2>/dev/null; then
    return 2
  fi
  case "$*" in
    '')
      zvm_jump_query
      zvm_jump_pick $HOME "${reply[@]}" || return 1
      ;;
    -)
      # (the latest first)
      zvm_jump_query
      local dir
      local -a list
      for dir in $reply; do list+=("${ZVM_JUMP_DIRS[$dir]#*\|}|$dir"); done
      zvm_jump_pick ${${(On)list}#*\|} || return 1
      ;;
    ..)
      local -a parents
      local dir=${PWD:h}
      while [[ $dir != / ]]; do parents+=($dir) dir=${dir:h}; done
      [[ $PWD != / ]] && parents+=(/)
      zvm_jump_pick "${parents[@]}" || return 1
      ;;
    *)
      zvm_jump_query "$@"
      if (( ! $#reply )); then
        REPLY="jump: no directory for: $*"
        return 1
      fi
      REPLY=$reply[1]
      ;;
  esac
  return 0
}

# Ctrl-O and Ctrl-I: back and forward through the jump list (a count goes
# further), the line kept
function zvm_jump_older() { zvm_jump_move -${NUMERIC:-1} }
function zvm_jump_newer() { zvm_jump_move ${NUMERIC:-1} }
function zvm_jump_move() {
  local -i to=$(( ZVM_JUMP_INDEX + $1 ))
  (( to < 1 )) && to=1
  (( to > $#ZVM_JUMP_LIST )) && to=$#ZVM_JUMP_LIST
  if (( to == ZVM_JUMP_INDEX )); then
    zle -M "jump: at the $( (( $1 < 0 )) && print oldest || print newest ) directory"
    return 1
  fi
  local ZVM_JUMP_MOVING=1
  zvm_cd "$ZVM_JUMP_LIST[to]" || return 1
  ZVM_JUMP_INDEX=$to
}

# gf: the directory under the cursor (as the shell reads the word there:
# quotes, ~ and $NAME, relative to this directory), else the file, opened
# with $EDITOR
function zvm_jump_goto_file() {
  local -a reply
  local REPLY
  if ! zvm_select_url_or_path $CURSOR $BUFFER; then
    if [[ -n $REPLY ]]; then
      zle -M "E447: Can't find file \"$REPLY\" in path"
    else
      zle -M "E446: No file name under cursor"
    fi
    return 1
  fi
  local file=$REPLY
  if [[ -d $file ]]; then
    zvm_cd "$file"
  elif [[ -f $file ]]; then
    zle -I
    ${(z)${EDITOR:-vi}} -- "$file" </dev/tty
    zle reset-prompt
  else
    zle -M "E447: Can't find file \"$file\" in path"
    return 1
  fi
}

# A directory changed: counted (in the background, so that a cd never
# waits on the file), and added to the jump list (unless the list moved
# there), dropping what was after where it was, as Vim does
function zvm_jump_chpwd() {
  zvm_jump_add $PWD &!
  [[ -n $ZVM_JUMP_MOVING ]] && return
  ZVM_JUMP_LIST=("${(@)ZVM_JUMP_LIST[1,ZVM_JUMP_INDEX]}")
  ZVM_JUMP_LIST=("${(@)ZVM_JUMP_LIST:#${(b)PWD}}" $PWD)
  ZVM_JUMP_INDEX=$#ZVM_JUMP_LIST
}

# The shell command (ZVM_JUMP_COMMAND): cd's (nothing, a directory, an
# option such as -, -P or +2), else keywords to the best directory
function zvm_jump_command() {
  local -a reply
  if (( ! $# )) || [[ $1 == [-+]* ]] || { (( $# == 1 )) && [[ -d $1 ]] }; then
    builtin cd "$@"
    return
  fi
  zvm_jump_query "$@"
  if (( ! $#reply )); then
    print -u2 -r -- "jump: no directory for: $*"
    return 1
  fi
  builtin cd -- "$reply[1]"
}

# Its i command (zi): pick one of the directories (with keywords: of
# those they match), best first
function zvm_jump_command_pick() {
  local -a reply
  local REPLY
  zvm_jump_query "$@"
  if (( ! $#reply )); then
    print -u2 -r -- "jump: no directory${*:+ for: $*}"
    return 1
  fi
  zvm_jump_pick "${reply[@]}" || return 1
  builtin cd -- "$REPLY"
}

# Its completion: the directories cd would complete, then the best ones
# for the word as a keyword (the first word only)
function _zvm_jump_complete() {
  local -a reply
  local ret=1
  _directories && ret=0
  (( CURRENT == 2 )) || return ret
  [[ -n $PREFIX$SUFFIX ]] || return ret
  zvm_jump_query "${(Q)PREFIX}${(Q)SUFFIX}"
  (( $#reply )) || return ret
  compadd -U -V jump -X 'best for the word' -Q -- "${(@q)reply}" && ret=0
  return ret
}

# Define the commands and their completion (when the completion system
# is there: else at the next prompts, until it is)
function zvm_jump_define_commands() {
  local name=$ZVM_JUMP_COMMAND
  functions[$name]='zvm_jump_command "$@"'
  functions[${name}i]='zvm_jump_command_pick "$@"'
  if (( ${+functions[compdef]} )); then
    compdef _zvm_jump_complete $name
    add-zsh-hook -d precmd zvm_jump_define_commands
  else
    add-zsh-hook precmd zvm_jump_define_commands
  fi
}

# Add the history of another tool, once: path|rank|time lines, or
# "score path" lines; - reads them from the input
#   zvm_jump_import <file|->
function zvm_jump_import() {
  setopt localoptions extendedglob
  if [[ -z $1 || ( $1 != - && ! -r $1 ) ]]; then
    print -u2 -r -- "usage: zvm_jump_import <file|-> (can't read: ${1:-nothing})"
    return 1
  fi
  local line dir rest value
  local -F 2 rank r
  local -i time t n=0 now=${EPOCHSECONDS:-$(date +%s)}
  local -a lines
  if [[ $1 == - ]]; then lines=("${(@f)$(cat)}"); else lines=("${(@f)$(<$1)}"); fi
  zvm_jump_load
  for line in $lines; do
    if [[ $line == /*\|[0-9.]##\|[0-9]## ]]; then
      time=${line##*\|} rest=${line%\|*}
      rank=${rest##*\|} dir=${rest%\|*}
    elif [[ $line == (#b)[[:space:]]#([0-9.]##)[[:space:]]##(/*) ]]; then
      rank=$match[1] dir=$match[2] time=now
    else
      continue
    fi
    [[ -d $dir && $dir != (${(b)HOME:a}|/) ]] || continue
    value=${ZVM_JUMP_DIRS[$dir]:-0|0}
    r=${value%%\|*} t=${value#*\|}
    (( r += rank, t = t > time ? t : time ))
    ZVM_JUMP_DIRS[$dir]=$r\|$t
    (( n++ ))
  done
  zvm_jump_save || { print -u2 -r -- "jump: can't write $ZVM_JUMP_FILE"; return 1; }
  print -r -- "jump: $n directories imported"
}

function zvm_jump_setup() {
  if (( ! ${+functions[zvm_cd]} )); then
    print -u2 "jump: needs a zsh-vi-mode with :cd (zvm_cd)"
    return 1
  fi
  ZVM_CD_FUNC=zvm_jump_cd
  zvm_define_widget zvm_jump_older
  zvm_define_widget zvm_jump_newer
  zvm_define_widget zvm_jump_goto_file
  zvm_bindkey vicmd '^O' zvm_jump_older
  zvm_bindkey vicmd '^I' zvm_jump_newer
  zvm_bindkey vicmd 'gf' zvm_jump_goto_file
  autoload -Uz add-zsh-hook
  add-zsh-hook chpwd zvm_jump_chpwd
  (( $#ZVM_JUMP_LIST )) || { ZVM_JUMP_LIST=($PWD); ZVM_JUMP_INDEX=1; }
  if [[ -n $ZVM_JUMP_COMMAND ]]; then
    zvm_jump_define_commands
  fi
}

ZVM_EXTENSIONS+=('jump 1.0.0 zvm_jump_setup')
