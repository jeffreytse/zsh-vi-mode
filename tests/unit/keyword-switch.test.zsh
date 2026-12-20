# Ctrl-A / Ctrl-X keyword switchers. Each handler prints
# "<replacement> <begin> <end>" for the word, or nothing if it doesn't apply.
# (The handlers for words are the switch pack's: tests/unit/switch.test.zsh)

source $ZT_PLUGIN

# expect_switch <handler> <word> <increase:true|false> <expected-output>
expect_switch() {
  assert_eq "$($1 "$2" $3)" "$4" "$1 '$2' $3"
}

test_number_decimal() {
  expect_switch zvm_switch_number 12 true '13 0 2'
  expect_switch zvm_switch_number 12 false '11 0 2'
  expect_switch zvm_switch_number 9 true '10 0 1'
  expect_switch zvm_switch_number 0 false '-1 0 1'
  expect_switch zvm_switch_number -1 true '0 0 2'
  expect_switch zvm_switch_number -1 false '-2 0 2'
}

test_number_hex_keeps_prefix_case_and_width() {
  expect_switch zvm_switch_number 0x0f true '0x10 0 4'
  expect_switch zvm_switch_number 0x10 false '0x0f 0 4'
  expect_switch zvm_switch_number 0xff true '0x100 0 4'
  expect_switch zvm_switch_number 0XFF true '0X100 0 4'
  expect_switch zvm_switch_number 0XFF false '0XFE 0 4'
}

test_number_binary_keeps_width() {
  expect_switch zvm_switch_number 0b101 true '0b110 0 5'
  expect_switch zvm_switch_number 0b100 false '0b011 0 5'
}

test_number_ignores_non_numbers() {
  expect_switch zvm_switch_number abc true ''
}

test_only_numbers_by_default() {
  # As Vim and Neovim: words are the switch pack's
  assert_eq "$zvm_switch_keyword_handlers" zvm_switch_number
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
