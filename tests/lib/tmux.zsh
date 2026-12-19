# Drive zsh with zsh-vi-mode inside a real tmux, on a private tmux server,
# and look at what is on screen.
#
#   tm_start [setup-line...]   start zsh in a detached tmux pane; setup
#                              lines run before the plugin is sourced
#   tm_keys <key...>           tmux send-keys (key names: Escape, Enter, ...)
#   tm_text <text>             type text literally
#   tm_screen                  pane text -> REPLY  (tm_screen -e: with colours)
#   tm_cursor                  -> tm_x tm_y tm_shape
#   tm_wait <text> [timeout]   wait until the pane shows text
#   tm_wait_shape <shape>      wait until the cursor has this shape
#   tm_stop                    kill the tmux server
#
# To run zsh inside another program's terminal (Neovim's or Vim's), set
# before tm_start:
#   TM_WRAP=<command>   the program to start in the pane, with %s where
#                       the zsh command goes (e.g. "nvim -c 'terminal %s'")
#   TM_SHAPE_FILE=<f>   read the cursor shape from this file (Vim's
#                       term_getcursor() shape: 1 block, 2 underline,
#                       3 bar) instead of from tmux

zmodload zsh/datetime zsh/zselect 2>/dev/null

typeset -g TM_SOCK= TM_DIR= TM_WRAP= TM_SHAPE_FILE=
typeset -g tm_x= tm_y= tm_shape=

tm() { command tmux -L $TM_SOCK "$@" }

tm_start() {
  require_cmd tmux || return 1
  tm_stop
  TM_DIR=$(mktemp -d "${TMPDIR:-/tmp}/zvm-tmux.XXXXXX") || return 1
  TM_SOCK=zvm-test-$$-$RANDOM
  cat > $TM_DIR/.zshrc <<RC
PS1='\$ '; RPS1=
unsetopt beep
HISTFILE=; SAVEHIST=0
ZVM_LINE_INIT_MODE=i
ZVM_VI_EDITOR=true
ZVM_READKEY_ENGINE=${ZVM_TEST_ENGINE:-nex}
${(F)@}
source ${(q)ZT_PLUGIN}
zvm_after_init_commands+=('print ready > ${TM_DIR}/ready')
RC
  local cmd=${TM_WRAP:-%s}
  cmd=${cmd//\%s/zsh -d -i}
  tm -f /dev/null new-session -d -x 100 -y 30 \
    "env -i HOME=${(q)TM_DIR} ZDOTDIR=${(q)TM_DIR} ZVM_AUTO_COMPILE=false PATH=${(q)PATH} TERM=tmux-256color LANG=${(q)${LANG:-en_US.UTF-8}} $cmd" \
    || { zt_fail "could not start tmux"; return 1 }
  local until=$(( EPOCHREALTIME + 10 ))
  while [[ ! -f $TM_DIR/ready ]]; do
    if (( EPOCHREALTIME > until )); then
      tm_screen
      zt_fail "zsh did not start in tmux; screen:"$'\n'"$REPLY"
      return 1
    fi
    zselect -t 5
  done
  zselect -t 20
  return 0
}

tm_stop() {
  [[ -n $TM_SOCK ]] && tm kill-server 2>/dev/null
  [[ -n $TM_DIR && -d $TM_DIR ]] && command rm -rf -- $TM_DIR
  TM_SOCK= TM_DIR=
  return 0
}

# zselect -t returns 1 when it times out, so end on a true status
tm_pause() { zselect -t ${1:-20}; return 0 }
tm_keys() { tm send-keys "$@"; tm_pause }
tm_text() { tm send-keys -l -- "$1"; tm_pause }

tm_screen() {
  REPLY=$(tm capture-pane -p "$@")
}

tm_cursor() {
  local -a r
  r=(${(s: :)$(tm display -p '#{cursor_x} #{cursor_y} #{cursor_shape}')})
  tm_x=$r[1] tm_y=$r[2] tm_shape=$r[3]
  if [[ -n $TM_SHAPE_FILE ]]; then
    local n=
    [[ -r $TM_SHAPE_FILE ]] && n=$(<$TM_SHAPE_FILE)
    case $n in
      1) tm_shape=block;;
      2) tm_shape=underline;;
      3) tm_shape=bar;;
      *) tm_shape=unknown;;
    esac
  fi
}

tm_wait() {
  local until=$(( EPOCHREALTIME + ${2:-3} ))
  while :; do
    tm_screen
    [[ $REPLY == *"$1"* ]] && return 0
    if (( EPOCHREALTIME > until )); then
      zt_fail "screen never showed: $1"$'\n'"$REPLY"
      return 1
    fi
    zselect -t 5
  done
}

tm_wait_shape() {
  local until=$(( EPOCHREALTIME + ${2:-3} ))
  while :; do
    tm_cursor
    [[ -z $tm_shape || $tm_shape == '#{cursor_shape}' ]] && { skip "this tmux does not report cursor_shape"; return 1 }
    [[ $tm_shape == $1 ]] && return 0
    if (( EPOCHREALTIME > until )); then
      zt_fail "cursor shape is '$tm_shape', expected '$1'"
      return 1
    fi
    zselect -t 5
  done
}
