# Smoke test inside GNU screen: editing works and nothing garbles the
# screen (zvm wraps cursor sequences in DCS passthrough under screen).

zmodload zsh/datetime zsh/zselect

setup_file() {
  require_cmd screen || return
  SC_DIR=$(mktemp -d "${TMPDIR:-/tmp}/zvm-screen.XXXXXX")
  SC_NAME=zvm-test-$$-$RANDOM
  # Errors go to a file (zle draws on the terminal itself), so that a
  # failure can show them and the test can check there are none
  cat > $SC_DIR/.zshrc <<RC
exec 2>>$SC_DIR/stderr
PS1='\$ '
HISTFILE=; SAVEHIST=0
ZVM_LINE_INIT_MODE=i
ZVM_READKEY_ENGINE=nex
source ${(q)ZT_PLUGIN}
zvm_after_init_commands+=('print ready > $SC_DIR/ready')
RC
  print -r -- "startup_message off" > $SC_DIR/screenrc
  # The zsh on PATH, as an absolute path (${commands[zsh]} can be empty
  # on older zsh, and screen would then start /bin/sh)
  local zsh_bin=$(whence -p zsh)
  zsh_bin=${zsh_bin:A}
  env -i HOME=$SC_DIR ZDOTDIR=$SC_DIR ZVM_AUTO_COMPILE=false \
    PATH=$PATH TERM=xterm-256color \
    LANG=${LANG:-en_US.UTF-8} SHELL=$zsh_bin \
    screen -c $SC_DIR/screenrc -D -m -S $SC_NAME $zsh_bin -d -i &!
  local until=$(( EPOCHREALTIME + 10 ))
  while [[ ! -f $SC_DIR/ready ]]; do
    if (( EPOCHREALTIME > until )); then
      screen -S $SC_NAME -p 0 -X hardcopy $SC_DIR/hardcopy 2>/dev/null
      # Ask the shell what it got to
      screen -S $SC_NAME -p 0 -X stuff 'print -r -- "init=$ZVM_INIT_DONE zsh=$ZSH_VERSION after=${(j:,:)zvm_after_init_commands}" > '$SC_DIR/diag$'\r'
      zselect -t 100
      zt_fail "shell state: $(<$SC_DIR/diag 2>/dev/null)"$'\n'"      stderr: $(zt_show "$(<$SC_DIR/stderr 2>/dev/null)")"
      zt_fail "zsh did not start in screen; screen -ls: $(screen -ls 2>&1 | tr '\n' ' ')"$'\n'"      screen: $(zt_show "$(<$SC_DIR/hardcopy 2>/dev/null)")"
      return 1
    fi
    zselect -t 5
  done
  zselect -t 30
  return 0
}

teardown_file() {
  [[ -n $SC_NAME ]] && screen -S $SC_NAME -X quit >/dev/null 2>&1
  [[ -n $SC_DIR ]] && command rm -rf -- $SC_DIR
}

sc_stuff() { screen -S $SC_NAME -p 0 -X stuff "$1"; zselect -t 30; return 0 }

sc_screen() {
  command rm -f $SC_DIR/hardcopy
  screen -S $SC_NAME -p 0 -X hardcopy $SC_DIR/hardcopy
  local until=$(( EPOCHREALTIME + 2 ))
  while [[ ! -s $SC_DIR/hardcopy ]] && (( EPOCHREALTIME < until )); do zselect -t 5; done
  REPLY=$(<$SC_DIR/hardcopy)
}

test_edit_and_run_in_screen() {
  sc_stuff 'echo helo'
  sc_stuff $'\e'
  sc_stuff 'bcwhello'
  sc_stuff $'\e'
  sc_stuff $'\r'
  zselect -t 30
  sc_screen
  local lines=(${(f)REPLY})
  assert_contains "${(F)lines}" $'$ echo hello\nhello'
  # The DCS-wrapped cursor sequences must not show up as text
  assert_not_contains "$REPLY" '[2 q'
  assert_not_contains "$REPLY" '[6 q'
  assert_eq "$(<$SC_DIR/stderr)" '' "no errors from the shell"
}
