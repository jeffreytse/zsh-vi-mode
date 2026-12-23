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
  assert_eq "$zvm_switch_keyword_handlers" 'zvm_switch_number zvm_switch_date zvm_switch_version zvm_switch_groups'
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

# expect_at <handler> <line with | at the cursor> <increase> <expected>
# (the word starting where the cursor is, as ZVM_SWITCH_START)
expect_at() {
  local BUFFER=${2/|/} ZVM_SWITCH_START
  local -i CURSOR=${#2%%\|*}
  ZVM_SWITCH_START=$CURSOR
  assert_eq "$($1 x $3)" "$4" "$1 '$2' $3"
}

test_dates() {
  expect_at zvm_switch_date '--since 2026-12-3|1' true '2027-01-01 -9 1 9'
  expect_at zvm_switch_date '2026-1|2-31' true '2027-01-31 -6 4 6'
  expect_at zvm_switch_date '202|6-12-31' true '2027-12-31 -3 7 3'
  expect_at zvm_switch_date '2027-0|1-31' true '2027-02-28 -6 4 6' "a month on: the last day"
  expect_at zvm_switch_date '2024-0|1-31' true '2024-02-29 -6 4 6' "a leap year"
  expect_at zvm_switch_date '2027-03-0|1' false '2027-02-28 -9 1 9' "back: the last of the month before"
  expect_at zvm_switch_date '2027-01-0|1' false '2026-12-31 -9 1 9'
  expect_at zvm_switch_date '2027-0|1-15' false '2026-12-15 -6 4 6'
  expect_at zvm_switch_date '2027-13-0|1' true '' "no date: left to the number"
  expect_at zvm_switch_date '12027-01-0|1' true '' "in a longer number"
  expect_at zvm_switch_date 'x |2027-01-01' true '2028-01-01 0 10 0'
  expect_at zvm_switch_date 'x| 2027-01-01' true '' "not on it"
}

test_versions() {
  expect_at zvm_switch_version 'image:v1.|2.3' true '1.3.0 -2 3 2'
  expect_at zvm_switch_version '|1.2.3' true '2.0.0 0 5 0'
  expect_at zvm_switch_version '1.2.|9' true '1.2.10 -4 1 5'
  expect_at zvm_switch_version '1.|9.9' true '1.10.0 -2 3 3' "the cursor on that part's last digit"
  expect_at zvm_switch_version '1|.9.9' true '1.10.0 -1 4 3' "on a dot: the part after it"
  expect_at zvm_switch_version '1.|2.3' false '1.1.3 -2 3 2' "down: only that part"
  expect_at zvm_switch_version '1.|0.3' false '1.0.3 -2 3 2' "not below 0"
  expect_at zvm_switch_version 'v2.0.0-rc|.1' true '' "-pre: not on the version"
  expect_at zvm_switch_version 'v2.0.|0-rc.1' true '2.0.1 -4 1 4'
  expect_at zvm_switch_version 'ping 10.0.|0.1' true '' "four parts: no version"
  expect_at zvm_switch_version 'x 1.|2' true '' "two parts: no version"
}
