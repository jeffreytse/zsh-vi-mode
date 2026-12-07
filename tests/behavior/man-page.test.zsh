# K: the man page of the command under the cursor, at its option. man,
# nvim and vim are stubs here: man -w knows a few pages, man with
# MANPAGER=cat prints a page's text, and every other call is written to
# a log (with MANPAGER and MANWIDTH), read by the tests.

source $ZT_ROOT/tests/lib/session.zsh

STUBS='
zt_man_log() { print -r -- "$*" >> $ZT_DIR/man.log }
man() {
  if [[ $1 == -w ]]; then
    [[ ${@[-1]} == (ls|git|git-commit|grep|find|test|printf) ]]
    return
  fi
  if [[ $MANPAGER == cat ]]; then
    print -r -- "NAME"
    print -r -- "     -a, --all"
    print -r -- "     -l      long listing"
    print -r -- "     --color[=WHEN]"
    print -r -- "     --amend"
    print -r -- "     -name pattern"
    print -r -- "     -e file"
    return
  fi
  zt_man_log "man [$MANPAGER] $*"
}
nvim() { zt_man_log "nvim [$MANWIDTH] ${(j:|:)@}" }
vim() { zt_man_log "vim [$MANWIDTH] ${(j:|:)@}" }
my_pager() { zt_man_log "my_pager ${(j:|:)@}" }
'

setup_file() {
  zs_start "$STUBS" 'ZVM_VI_MAN_PAGER=less'
}

teardown() {
  command rm -f $ZS_DIR/man.log
}

# lookup <buffer> <cursor> <keys>  -- the log of the calls, in REPLY
lookup() {
  command rm -f $ZS_DIR/man.log
  zs_reset "$1" $2 n
  zs_keys "$3"
  REPLY=
  [[ -f $ZS_DIR/man.log ]] && REPLY=$(<$ZS_DIR/man.log)
}

# ere <option>  -- the pattern finding the option, in REPLY
ere() {
  REPLY="^[[:space:]]*(-[^[:space:],/]*[[:space:]]*[,/][[:space:]]*)*$1([[:space:],/=:]|\\[|\$)"
}
ere -a; ERE_A=$REPLY
# less <option>  -- man's pager for less at the option, in REPLY
less_at() {
  ere $1
  REPLY="less -+i -+I -p '$REPLY'"
}

test_command() {
  lookup 'ls -la' 0 K
  assert_eq "$REPLY" "man [less] ls"
  assert_eq "$zs_buffer:$zs_mode" 'ls -la:n' "the line is kept"
}

test_option() {
  lookup 'ls -a' 4 K
  assert_eq "$REPLY" "man [less -+i -+I -p '$ERE_A'] ls"
  # the letter under the cursor in combined options
  lookup 'ls -la' 5 K
  assert_eq "$REPLY" "man [less -+i -+I -p '$ERE_A'] ls"
  lookup 'ls -la' 4 K
  local log=$REPLY; less_at -l
  assert_eq "$log" "man [$REPLY] ls"
  # a whole word first (find -name), a value cut off
  lookup 'find . -name x' 9 K
  local log=$REPLY; less_at -name
  assert_eq "$log" "man [$REPLY] find"
  lookup 'grep --color=always x' 8 K
  local log=$REPLY; less_at --color
  assert_eq "$log" "man [$REPLY] grep"
  # not in the page: at the top
  lookup 'ls -Z' 4 K
  assert_eq "$REPLY" "man [less] ls"
}

test_subcommand() {
  lookup 'git commit --amend' 14 K
  local log=$REPLY; less_at --amend
  assert_eq "$log" "man [$REPLY] git-commit"
  lookup 'git commit --amend' 0 K
  assert_eq "$REPLY" "man [less] git" "on the command itself"
  lookup 'git nosuch' 5 K
  assert_eq "$REPLY" "man [less] git" "no page for the subcommand"
}

test_command_in_context() {
  lookup 'cat f | grep -l x' 14 K
  local log=$REPLY; less_at -l
  assert_eq "$log" "man [$REPLY] grep"
  lookup 'echo $(ls -a)' 10 K
  assert_eq "$REPLY" "man [less -+i -+I -p '$ERE_A'] ls"
  lookup 'if [ -e f ]; then' 6 K
  local log=$REPLY; less_at -e
  assert_eq "$log" "man [$REPLY] test"
}

test_count_is_the_section() {
  lookup 'printf x' 0 3K
  assert_eq "$REPLY" "man [less] 3 printf"
}

test_visual_mode() {
  lookup 'see printf here' 4 veK
  assert_eq "$REPLY" "man [less] printf"
  assert_eq "$zs_mode" n
}

test_no_command_or_page() {
  lookup '' 0 K
  assert_eq "$REPLY" '' "nothing opened"
  lookup 'nosuchcmd -x' 0 K
  assert_eq "$REPLY" '' "nothing opened"
  assert_eq "$zs_buffer:$zs_mode" 'nosuchcmd -x:n'
}

test_typed_text_reaches_no_shell() {
  zs_reset '' 0 n
  lookup "ls --a'\$(touch $ZS_DIR/pwned)'" 5 K
  assert_eq "$REPLY" "man [less] ls" "no search"
  assert_false test -e $ZS_DIR/pwned
}

test_pagers() {
  zs_stop
  local p
  for p in nvim vim; do
    zs_start "$STUBS" "ZVM_VI_MAN_PAGER=$p" || return
    lookup 'ls -a' 4 K
    local pre=
    [[ $p == vim ]] && pre='+runtime ftplugin/man.vim|'
    assert_eq "$REPLY" "$p [999] ${pre}+Man ls|+only|+/\\v${ERE_A//\//\\/}" "$p"
    lookup 'printf x' 0 3K
    assert_eq "$REPLY" "$p [999] ${pre}+Man 3 printf|+only" "$p, a section"
    zs_stop
  done
  # another command: as man's pager
  zs_start "$STUBS" "ZVM_VI_MAN_PAGER='most -s'" || return
  lookup 'ls -a' 4 K
  assert_eq "$REPLY" "man [most -s] ls"
  zs_stop
  # a function: does it all
  zs_start "$STUBS" 'ZVM_VI_MAN_PAGER=my_pager' || return
  lookup 'ls -a' 4 K
  assert_eq "$REPLY" "my_pager ls||$ERE_A|\\v${ERE_A//\//\\/}"
  lookup 'printf x' 0 3K
  assert_eq "$REPLY" "my_pager printf|3||"
  zs_stop
  # unset: from $MANPAGER
  zs_start "$STUBS" 'MANPAGER="nvim +Man!"' || return
  lookup 'ls' 0 K
  assert_eq "$REPLY" "nvim [999] +Man ls|+only"
  zs_stop
  setup_file
}

test_insert_and_emacs_keys() {
  # none in insert mode by default: ctrl-k still kills to the end
  zs_reset 'ls -a' 2 i
  zs_keys '<C-k>'
  assert_eq "$zs_buffer" 'ls'
  zs_stop
  zs_start "$STUBS" 'ZVM_VI_MAN_PAGER=less' "ZVM_VI_INSERT_MAN_BINDKEY='^K'" || return
  command rm -f $ZS_DIR/man.log
  zs_reset 'ls -a' 4 i
  zs_keys '<C-k>'
  assert_eq "$(<$ZS_DIR/man.log)" "man [less -+i -+I -p '$ERE_A'] ls" "insert mode key"
  assert_eq "$zs_buffer:$zs_mode" 'ls -a:i'
  # ctrl-x k in the emacs keymap
  command rm -f $ZS_DIR/man.log
  zs_reset 'ls' 0 i
  zs_eval 'bindkey -M emacs | grep -c zvm_vi_man > $ZT_DIR/man.log'
  assert_eq "$(<$ZS_DIR/man.log)" 1 "bound in the emacs keymap"
  zs_eval 'print -r -- ${$(bindkey -M emacs "^Xk")#* } > $ZT_DIR/man.log'
  assert_eq "$(<$ZS_DIR/man.log)" '"^Xk" zvm_vi_man'
  zs_stop
  setup_file
}
