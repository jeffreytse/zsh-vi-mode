# The jump pack's directories: how they are kept (zvm_jump_add), matched
# and ranked (zvm_jump_query), forgotten, and imported from another tool
# (zvm_jump_import); and that no directory's name ever runs.

source $ZT_PLUGIN
source $ZT_ROOT/packs/jump/jump.plugin.zsh

setup() {
  T=$(mktemp -d)
  T=${T:A}
  HOME=$T/home
  ZVM_JUMP_FILE=$T/db ZVM_JUMP_IGNORE=()
  mkdir -p $HOME/work/project/api $HOME/work/proj2/api $HOME/code/Api \
    "$HOME/a|b" "$HOME/\$(touch ran)"
  cd $T
}

# keep <rank> <age in seconds> <path under HOME> ...
keep() {
  local now=$EPOCHSECONDS
  : >| $ZVM_JUMP_FILE
  while (( $# )); do
    print -r -- "$1|$(( now - $2 ))|$HOME/$3" >> $ZVM_JUMP_FILE
    shift 3
  done
}

# query <keywords...>: the matches, under HOME, in one line
query() {
  local -a reply
  zvm_jump_query "$@"
  REPLY=${(j: :)${reply#$HOME/}}
}

test_keywords() {
  keep 3 0 work/project/api 1 0 work/proj2/api 1 0 code/Api
  query proj api;     assert_eq "$REPLY" 'work/project/api work/proj2/api' "in order, best first"
  query proj2 api;    assert_eq "$REPLY" 'work/proj2/api'
  query api;          assert_eq "$REPLY" 'work/project/api work/proj2/api code/Api' "any case"
  query Api;          assert_eq "$REPLY" 'code/Api' "a capital: the case counts"
  query work;         assert_eq "$REPLY" '' "the last one in the name"
  query project/api;  assert_eq "$REPLY" 'work/project/api' "a /: the last parts"
  query 'a*';         assert_eq "$REPLY" '' "a keyword is no pattern"
}

test_ranked_by_how_often_and_how_lately() {
  # (4 three days ago, 1 just now: 4/2 < 1*4; 20 a month ago: 20/4 > 4)
  keep 4 $(( 3 * 86400 )) work/project/api 1 0 work/proj2/api
  query api; assert_eq "$REPLY" 'work/proj2/api work/project/api'
  keep 20 $(( 30 * 86400 )) work/project/api 1 0 work/proj2/api
  query api; assert_eq "$REPLY" 'work/project/api work/proj2/api'
}

test_this_directory_and_the_gone_ones_left_out() {
  keep 1 0 work/project/api 1 0 gone/api
  cd $HOME/work/project/api
  query api; assert_eq "$REPLY" '' "not this one"
  assert_not_contains "$(<$ZVM_JUMP_FILE)" "$HOME/gone/api" "the gone one forgotten"
  assert_contains "$(<$ZVM_JUMP_FILE)" "$HOME/work/project/api"
}

test_add() {
  : >| $ZVM_JUMP_FILE
  zvm_jump_add $HOME/code/Api
  zvm_jump_add $HOME/code/Api
  zvm_jump_add $HOME
  zvm_jump_add /
  ZVM_JUMP_IGNORE=("$HOME/work/*")
  zvm_jump_add $HOME/work/project/api
  assert_eq "$(<$ZVM_JUMP_FILE)" "2.00|$EPOCHSECONDS|$HOME/code/Api" \
    "counted; not HOME, / or one ignored"
}

test_the_ranks_shrink_and_the_least_go() {
  keep 9000 0 work/project/api 1 0 code/Api
  zvm_jump_add $HOME/work/project/api
  # (9001 and 1: scaled to add up to 8000, and the 1 goes)
  assert_eq "$(<$ZVM_JUMP_FILE)" "7999.11|$EPOCHSECONDS|$HOME/work/project/api"
}

test_a_name_never_runs() {
  : >| $ZVM_JUMP_FILE
  local dir="$HOME/\$(touch ran)"
  zvm_jump_add $dir
  zvm_jump_add $dir
  keep 1 0 "\$(touch ran)" 1 0 gone/x
  query touch
  zvm_jump_add $HOME/code/Api
  print -r -- "$dir|1|1" | zvm_jump_import - >/dev/null
  assert_false test -e $T/ran
  assert_false test -e $HOME/ran
  assert_eq "$REPLY" "\$(touch ran)" "found"
}

# assert_kept_now <kept> <rank> <path> <since>  -- the line of <path>, with
# a time from <since> to now (a second may pass while it is written)
assert_kept_now() {
  local -i t
  for (( t = $4; t <= EPOCHSECONDS; t++ )); do
    [[ $1 == *"$2|$t|$3"* ]] && return 0
  done
  zt_fail "${5:-not kept now}"$'\n'"      expected: $2|$4..$EPOCHSECONDS|$3"$'\n'"      actual:  $1"
}

test_import() {
  : >| $ZVM_JUMP_FILE
  local -i since=$EPOCHSECONDS
  zvm_jump_add $HOME/code/Api
  print -r -- "$HOME/work/project/api|10|1700000000
$HOME/a|b|2|1700000001
$HOME/gone|5|1700000000
$HOME|5|1700000000
garbage" > $T/old
  assert_eq "$(zvm_jump_import $T/old)" 'jump: 2 directories imported' "path|rank|time"
  print -r -- "  3.5 $HOME/work/proj2/api
 1 $HOME/code/Api" | zvm_jump_import - >/dev/null
  local db=$(sort -t'|' -k3 $ZVM_JUMP_FILE)
  assert_contains "$db" "10.00|1700000000|$HOME/work/project/api"
  assert_contains "$db" "2.00|1700000001|$HOME/a|b" "a | in the name"
  assert_kept_now "$db" 3.50 $HOME/work/proj2/api $since "score path"
  assert_kept_now "$db" 2.00 $HOME/code/Api $since "added to one kept"
  assert_not_contains "$db" "gone" "not one gone"
  assert_false zvm_jump_import $T/nothing
}

# An empty file, and all of them forgotten (zsh before 5.4 zipped two
# empty arrays into one empty word, which no associative array takes)
test_none_kept() {
  : >| $ZVM_JUMP_FILE
  assert_eq "$(zvm_jump_load 2>&1; print ${#ZVM_JUMP_DIRS})" 0 "an empty file"
  local -i since=$EPOCHSECONDS
  zvm_jump_add $HOME/code/Api
  assert_kept_now "$(<$ZVM_JUMP_FILE)" 1.00 $HOME/code/Api $since "then one added"
  keep 1 0 gone/x 1 0 gone/y
  local out=$(query x 2>&1; zvm_jump_query 2>&1; print "n=${#ZVM_JUMP_DIRS}")
  assert_eq "$out" 'n=0' "all gone: forgotten, quietly"
  assert_eq "$(<$ZVM_JUMP_FILE)" '' "and the file emptied"
}
