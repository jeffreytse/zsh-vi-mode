# The jump pack: Ctrl-O and Ctrl-I through the directories of the shell,
# gf on a directory or a file, :cd with keywords and its pick lists (:cd,
# :cd -, :cd ..), the directories it keeps, and its shell command

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  ZS_DUMP_VARS=(out)
  zs_start "ZVM_PACKS=(jump) ZVM_JUMP_FILE=\$ZT_DIR/jumpdb ZVM_JUMP_COMMAND=z
ed_fake() { print -r -- \"\$2\" > \$ZT_DIR/edited }"
}
teardown_file() { zs_stop; }

# The kept directories: rank, then path (all just now)
keep() {
  local now=$(date +%s) line
  : >| $ZS_DIR/jumpdb
  while (( $# )); do
    print -r -- "$1|$now|$D/$2" >> $ZS_DIR/jumpdb
    shift 2
  done
}

ex() { zs_mark; zs_keys ":$1<CR>"; }
here() { zs_eval 'out=$PWD'; REPLY=${zs_v[out]}; }

setup() {
  # (PWD has no // as ZS_DIR may, from TMPDIR)
  D=${ZS_DIR//\/\//\/}
  mkdir -p $D/work/project/api $D/work/proj2/api $D/code/Api $D/a $D/b
  print -r -- "x" > $D/a/file.txt
  zs_eval "builtin cd $D; ZVM_JUMP_FILTER=; ZVM_JUMP_LIST=(\$PWD); ZVM_JUMP_INDEX=1"
  keep 3 work/project/api 1 work/proj2/api 1 code/Api
}

test_it_loads() {
  zs_eval 'out=${ZVM_EXTENSION_STATUS[jump]}'
  assert_eq "${zs_v[out]}" ok
}

test_cd_keywords_go_to_the_best() {
  zs_reset 'echo hi' 2 n
  ex 'cd proj api'
  here; assert_eq "$REPLY" "$D/work/project/api" "the most used"
  assert_eq "$zs_buffer" 'echo hi' "the line kept"
  ex 'cd 2 api'
  here; assert_eq "$REPLY" "$D/work/proj2/api" "keywords in order"
  ex 'cd Api'
  here; assert_eq "$REPLY" "$D/code/Api" "a capital: the case counts"
  ex 'cd work'
  assert_contains "$ZS_OUT" 'jump: no directory for: work' "the last keyword in the name"
  ex 'cd project/api'
  here; assert_eq "$REPLY" "$D/work/project/api" "a / in the last one: its last parts"
}

test_cd_keyword_with_a_bracket() {
  mkdir -p "$D/x/c[1]"
  keep 2 'x/c[1]'
  zs_reset '' 0 n
  ex 'cd c[1]'
  here; assert_eq "$REPLY" "$D/x/c[1]" 'the keyword taken as it is'
}

test_cd_a_directory_as_it_is() {
  zs_reset '' 0 n
  ex 'cd a'
  here; assert_eq "$REPLY" "$D/a"
  ex 'cd ~/b'
  here; assert_eq "$REPLY" "$D/b" "~ expanded"
  ex 'cd $HOME/code/Api'
  here; assert_eq "$REPLY" "$D/code/Api" "parameters expanded"
}

# A picked directory is gone to as it is: its name never runs
test_a_picked_name_is_not_expanded() {
  mkdir -p "$D/\$(touch picked-ran)"
  zs_eval "ZVM_JUMP_FILTER='grep -F touch'"
  keep 1 '$(touch picked-ran)'
  zs_reset '' 0 n
  ex 'cd'
  here; assert_eq "$REPLY" "$D/\$(touch picked-ran)"
  assert_false test -e $D/picked-ran
  assert_false test -e "$D/\$(touch picked-ran)/picked-ran"
}

test_the_directories_gone_to_are_kept() {
  : >| $ZS_DIR/jumpdb
  zs_reset '' 0 n
  ex 'cd b'
  zs_run 'builtin cd ../a'
  assert_contains "$(<$ZS_DIR/jumpdb)" "|$D/b"
  assert_contains "$(<$ZS_DIR/jumpdb)" "|$D/a"
  assert_not_contains "$(<$ZS_DIR/jumpdb)" "|$D"$'\n' "not HOME"
}

test_ctrl_o_and_ctrl_i() {
  zs_reset 'echo hi' 0 n
  ex 'cd a'
  ex 'cd ../b'
  ex 'cd ../code/Api'
  zs_keys '<C-o>'
  here; assert_eq "$REPLY" "$D/b" "back"
  assert_eq "$zs_buffer" 'echo hi' "the line kept"
  zs_keys '2<C-o>'
  here; assert_eq "$REPLY" "$D" "a count goes further"
  zs_mark; zs_keys '<C-o>'
  assert_contains "$ZS_OUT" 'at the oldest' "none older"
  zs_keys '<C-i>'
  here; assert_eq "$REPLY" "$D/a" "forward"
  ex 'cd ../work/proj2/api'
  zs_mark; zs_keys '<C-i>'
  assert_contains "$ZS_OUT" 'at the newest' "a new one drops what was after"
  zs_keys '<C-o>'
  here; assert_eq "$REPLY" "$D/a"
}

test_gf() {
  zs_reset "ls $D/b x" 5 n
  zs_keys 'gf'
  here; assert_eq "$REPLY" "$D/b" "a directory"
  zs_eval 'EDITOR=ed_fake'
  zs_reset 'cat ../a/file.txt' 6 n
  zs_keys 'gf'
  assert_eq "$(<$ZS_DIR/edited)" '../a/file.txt' "a file: edited"
  here; assert_eq "$REPLY" "$D/b" "the directory stays"
  zs_mark
  zs_reset 'cat nothing' 6 n
  zs_keys 'gf'
  assert_contains "$ZS_OUT" "E447: Can't find file"
}

test_the_pick_lists_by_a_filter() {
  zs_reset '' 0 n
  zs_eval "ZVM_JUMP_FILTER='sed -n 2p'"
  ex 'cd'
  here; assert_eq "$REPLY" "$D/work/project/api" ":cd: HOME, then the best"
  zs_eval "ZVM_JUMP_FILTER='sed -n 1p'"
  ex 'cd ..'
  here; assert_eq "$REPLY" "$D/work/project" ":cd ..: the parents, nearest first"
  zs_eval "ZVM_JUMP_FILTER='sed -n 1p'"
  ex 'cd -'
  here; assert_eq "$REPLY" "$D/work/project/api" ":cd -: the latest first"
  zs_eval "ZVM_JUMP_FILTER='true'"
  ex 'cd'
  here; assert_eq "$REPLY" "$D/work/project/api" "none picked: where it was"
}

test_the_pick_list_without_a_filter() {
  zs_eval 'jump_path=$PATH; PATH=/usr/bin:/bin'
  zs_reset '' 0 n
  zs_mark
  zs_keys ':cd<CR>3'
  assert_contains "$ZS_OUT" '1 ~' "numbered, HOME first"
  assert_contains "$ZS_OUT" "/work/project/api"$'\r\n'"3 " "the best next"
  here; assert_eq "$REPLY" "$D/work/proj2/api" "its key goes there"
  zs_keys ':cd<CR><Esc>'
  here; assert_eq "$REPLY" "$D/work/proj2/api" "another key: none"
  zs_eval 'PATH=$jump_path'
}

test_the_shell_command() {
  zs_run 'z proj api'
  here; assert_eq "$REPLY" "$D/work/project/api" "keywords"
  zs_run 'z nothing-here'
  assert_contains "$ZS_OUT" 'jump: no directory for: nothing-here'
  zs_run 'z ..'
  here; assert_eq "$REPLY" "$D/work/project" "as cd: .."
  zs_run 'z -'
  here; assert_eq "$REPLY" "$D/work/project/api" "as cd: -"
  zs_run 'z'
  here; assert_eq "$REPLY" "$D" "as cd: home"
  zs_run 'z a'
  here; assert_eq "$REPLY" "$D/a" "as cd: a directory"
}

test_the_shell_pick_command() {
  zs_eval "ZVM_JUMP_FILTER='sed -n 2p'"
  zs_run 'zi api'
  here; assert_eq "$REPLY" "$D/work/proj2/api" "the keywords' ones"
  zs_eval "ZVM_JUMP_FILTER=true"
  zs_run 'zi'
  here; assert_eq "$REPLY" "$D/work/proj2/api" "none picked: where it was"
  zs_eval 'jump_path=$PATH; PATH=/usr/bin:/bin; ZVM_JUMP_FILTER='
  zs_reset 'zi api' 6 i
  zs_mark
  zs_keys '<CR>1'
  assert_contains "$ZS_OUT" '1 ' "numbered"
  here; assert_eq "$REPLY" "$D/work/project/api" "its key goes there"
  zs_eval 'PATH=$jump_path'
}
