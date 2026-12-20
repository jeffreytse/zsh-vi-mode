# The switch pack's handler for Ctrl-A / Ctrl-X, zvm_switch_groups, with its
# groups (ZVM_SWITCH_GROUPS): booleans, operators, weekdays, months and words
# of commands. It prints "<replacement> <begin> <end>" for the word, or
# nothing if it doesn't apply.

source $ZT_PLUGIN
source $ZT_ROOT/packs/switch/switch.plugin.zsh

# expect_switch <handler> <word> <increase:true|false> <expected-output>
expect_switch() {
  assert_eq "$($1 "$2" $3)" "$4" "$1 '$2' $3"
}

test_boolean_pairs() {
  local pair
  for pair in true:false yes:no on:off y:n t:f; do
    expect_switch zvm_switch_groups ${pair%:*} true "${pair#*:} 0 ${#${pair%:*}}"
    expect_switch zvm_switch_groups ${pair#*:} true "${pair%:*} 0 ${#${pair#*:}}"
  done
}

test_boolean_keeps_case() {
  expect_switch zvm_switch_groups False true 'True 0 5'
  expect_switch zvm_switch_groups YES true 'NO 0 3'
  expect_switch zvm_switch_groups N true 'Y 0 1'
}

test_boolean_skips_option_dashes() {
  expect_switch zvm_switch_groups --no true 'yes 2 4'
}

test_boolean_ignores_other_words() {
  expect_switch zvm_switch_groups maybe true ''
}

test_weekdays_cycle() {
  expect_switch zvm_switch_groups sunday true 'monday 0 6'
  expect_switch zvm_switch_groups sunday false 'saturday 0 6'
  expect_switch zvm_switch_groups saturday true 'sunday 0 8'
  expect_switch zvm_switch_groups Monday true 'Tuesday 0 6'
  expect_switch zvm_switch_groups fri false 'thu 0 3'
  expect_switch zvm_switch_groups SAT true 'SUN 0 3'
  expect_switch zvm_switch_groups xyz true ''
}

test_months_cycle() {
  expect_switch zvm_switch_groups january true 'february 0 7'
  expect_switch zvm_switch_groups january false 'december 0 7'
  expect_switch zvm_switch_groups DEC true 'JAN 0 3'
  expect_switch zvm_switch_groups Feb false 'Jan 0 3'
}

test_operators() {
  expect_switch zvm_switch_groups '&&' true '|| 0 2'
  expect_switch zvm_switch_groups '||' true '&& 0 2'
  expect_switch zvm_switch_groups '++' true '-- 0 2'
  expect_switch zvm_switch_groups '==' true '!= 0 2'
  expect_switch zvm_switch_groups '===' true '!== 0 3'
  expect_switch zvm_switch_groups and true 'or 0 3'
  expect_switch zvm_switch_groups OR true 'AND 0 2'
}

test_arithmetic_operators_cycle() {
  expect_switch zvm_switch_groups '+' true '- 0 1'
  expect_switch zvm_switch_groups '-' true '* 0 1'
  expect_switch zvm_switch_groups '*' true '/ 0 1'
  expect_switch zvm_switch_groups '/' true '+ 0 1'
}

test_groups() {
  expect_switch zvm_switch_groups GET true 'POST 0 3'
  expect_switch zvm_switch_groups DELETE true 'GET 0 6'
  expect_switch zvm_switch_groups dev false 'prod 0 3'
  expect_switch zvm_switch_groups Push true 'Pull 0 4'
  expect_switch zvm_switch_groups nothing true ''
}

test_setup_adds_the_handler_once() {
  local -a zvm_switch_keyword_handlers=(zvm_switch_number)
  zvm_switch_setup
  zvm_switch_setup
  assert_eq "$zvm_switch_keyword_handlers" 'zvm_switch_number zvm_switch_groups'
}

test_abbreviations_and_may() {
  # (full names and three letters; May is in both: the three letters
  # come first)
  expect_switch zvm_switch_groups wed true 'thu 0 3'
  expect_switch zvm_switch_groups apr true 'may 0 3'
  expect_switch zvm_switch_groups April true 'May 0 5'
  expect_switch zvm_switch_groups May true 'Jun 0 3'
  expect_switch zvm_switch_groups june false 'may 0 4'
  expect_switch zvm_switch_groups tues true ''
}

test_option_dashes_and_operators() {
  expect_switch zvm_switch_groups -on true 'off 1 3'
  expect_switch zvm_switch_groups --- true ''
  expect_switch zvm_switch_groups -- true '++ 0 2'
  expect_switch zvm_switch_groups - false '+ 0 1'
}

test_groups_added_before_loading_come_first() {
  local out
  out=$(
    ZVM_SWITCH_GROUPS=('yes no maybe')
    source $ZT_ROOT/packs/switch/switch.plugin.zsh
    print -r -- "${ZVM_SWITCH_GROUPS[1]}|${ZVM_SWITCH_GROUPS[(Ie)true false]}|$#ZVM_SWITCH_GROUPS"
    zvm_switch_groups no true
  )
  assert_eq "${out%%$'\n'*}" "yes no maybe|2|$(( $#ZVM_SWITCH_GROUPS + 1 ))" \
    "yours first, then its own"
  assert_eq "${out#*$'\n'}" 'maybe 0 2' "the first group with the word"
}

test_all_with_no_case_match() {
  # A user's no_case_match (making =~ ignore case) mustn't change the
  # switches, e.g. true to FALSE (#345): every test above, with it
  setopt localoptions no_case_match
  local t
  for t in ${(ok)functions[(I)test_*]}; do
    [[ $t == $0 ]] || $t
  done
}
