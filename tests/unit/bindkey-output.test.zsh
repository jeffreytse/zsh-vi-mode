# zvm_bindkey_output: bindkey's output without a subshell, through a
# file of the shell's own made with zsh/system, else mktemp, else none.
# Each test runs in a new zsh, as the file is made once a shell.

setup() {
  TMP=$(mktemp -d "${TMPDIR:-/tmp}/zvm-bindkey-test.XXXXXX")
}

teardown() {
  command rm -rf -- $TMP
}

# in_zsh <code before> -- runs zvm_bindkey_output on a binding in a new
# zsh, REPLY = "<output>|<file made>|<fd>|<file mode>". The code runs
# before zvm is sourced, which already reads bindkey's output (the emacs
# keymap at load)
in_zsh() {
  REPLY=$(zsh -f -c "
    ZVM_INIT_MODE= ZVM_TMPDIR=$TMP
    $1
    source ${(q)ZT_PLUGIN}
    bindkey -v; zle -N zvm_t true; bindkey -M vicmd 'Q' zvm_t
    zvm_bindkey_output -M vicmd Q
    out=\$REPLY
    zvm_bindkey_output -M vicmd -p Q
    out+=\":\$REPLY\"
    mode=
    [[ -f \$ZVM_BINDKEY_FILE ]] && mode=\$(command ls -l \$ZVM_BINDKEY_FILE | cut -c1-10)
    print -r -- \"\$out|\${ZVM_BINDKEY_FILE:t:r}|\$(( ZVM_BINDKEY_FD > 0 ))|\$mode\"
  " 2>&1)
}

test_file_made_with_zsh_system() {
  in_zsh
  # (the name without its random part)
  assert_match "$REPLY" '"Q" zvm_t:\|zvm-bindkey.<->\|1\|-rw-------'
  assert_eq "$(command ls $TMP)" '' "removed when the shell exits"
}

test_mktemp_when_zsh_system_cannot() {
  in_zsh 'sysopen() { return 1 }'
  assert_eq "$REPLY" '"Q" zvm_t:|zvm-bindkey|0|-rw-------'
  assert_eq "$(command ls $TMP)" '' "removed when the shell exits"
}

test_subshell_without_a_file() {
  in_zsh "sysopen() { return 1 }; ZVM_TMPDIR=$TMP/none"
  # (- for none)
  assert_eq "$REPLY" '"Q" zvm_t:|-|0|'
}

test_errors_hidden() {
  # (through /dev/null kept open, which commands don't get)
  local out=$(zsh -f -c "
    ZVM_INIT_MODE= ZVM_TMPDIR=$TMP
    source ${(q)ZT_PLUGIN}
    zvm_bindkey_output -M nosuchmap x
    print -r -- \"[\$REPLY]\"
    (( ZVM_NULL_FD )) && command sh -c \": >&\$ZVM_NULL_FD\" 2>/dev/null &&
      print open in a command
  " 2>&1)
  assert_eq "$out" '[]'
}
