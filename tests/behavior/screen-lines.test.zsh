# gj and gk: rows on the screen, wrapped lines too. They depend on the
# terminal's width and the prompt, which the Neovim cases can't set up,
# so the expectations are written here (each checked in Neovim with a
# window as wide as the terminal less the prompt on the first row).
#
# The terminal is 20 columns wide and the prompt '$ ' 2, so a line of 40
# characters takes 3 rows: positions 0-17 (columns 2-19), 18-37 (0-19)
# and 38-39 (0-1).

source $ZT_ROOT/tests/lib/session.zsh

LINE=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa

setup_file() {
  zs_start 'stty cols 20'
}

# check <buffer> <cursor> <keys> <cursor after> [<buffer after>]
check() {
  zs_reset "$1" $2 n
  zs_keys "$3"
  local what="$3 from $2 in ${(qqqq)1}"
  assert_eq "$zs_cursor" $4 "$what: cursor"
  assert_eq "$zs_buffer" "${5-$1}" "$what: buffer"
  assert_eq "$zs_mode" n "$what: mode"
}

test_within_a_wrapped_line() {
  check $LINE 5 gj 25
  check $LINE 25 gk 5
  # the last row ends before the column: its last character
  check $LINE 25 gj 39
}

test_no_row_to_move_to() {
  check $LINE 5 gk 5
  check $LINE 17 gk 17
  check $LINE 39 gj 39
  check $'abc\ndef' 1 gk 1
}

test_across_lines() {
  # down from the last row of a line to the next one, to the same
  # screen column (or the end of a shorter line)
  check $LINE$'\nbbbb' 39 gj 42
  check $LINE$'\nbbbbbbbbbb' 30 2gj 50
  # up from the next line: the first line starts after the prompt
  check $'xx\n'$LINE 10 gk 1
  # an empty line
  check $LINE$'\n\nccc' 39 gj 41
  # lines that don't wrap: to the character drawn below (above), the
  # first line starting after the prompt
  check $'abc\ndefg\nhi' 2 gj 7
  check $'abc\ndefg\nhi' 6 gj 10
  check $'abc\ndefg\nhi' 7 gk 1
  # above the prompt: the row's first character
  check $'abc\ndefg\nhi' 4 gk 0
}

test_count() {
  check $LINE 5 2gj 39
  # as far as there are rows
  check $LINE 5 9gj 39
  check $LINE 39 9gk 0
}

test_keeps_the_column() {
  # through a shorter row and back
  # (in one go: reading the state in between is a command too)
  zs_reset $LINE$'\nb\n'$LINE 25 n
  zs_keys 'gjgj'
  assert_eq "$zs_cursor" 41 "on the shorter row"
  zs_reset $LINE$'\nb\n'$LINE 25 n
  zs_keys 'gjgjgj'
  assert_eq "$zs_cursor" 50 "the column it started from"
  # another command forgets it
  zs_reset $LINE 25 n
  zs_keys 'gjhlgk'
  assert_eq "$zs_cursor" 19
}

test_wide_characters() {
  # 日本語 is 2 columns a character: 9 fit on the first row (18 columns)
  check '日本語日本語日本語日本語' 2 gj 11
  check '日本語日本語日本語日本語' 11 gk 1
}

test_prompt_width_without_escapes() {
  # A coloured prompt of 2 columns, on a line of its own after another
  zs_stop
  zs_start 'stty cols 20' $'PS1=\'%F{red}top line%f\n%B>%b \'' || return
  check $LINE 5 gj 25
  check $LINE 25 gk 5
  # (where the rows break shows the prompt's width)
  check $LINE 17 gk 17
  check $LINE 18 gk 0
  check $LINE 17 gj 37
  zs_stop
  setup_file
}

test_with_an_operator() {
  # exclusive, characterwise
  check $LINE 5 dgj 5 aaaaaaaaaaaaaaaaaaaa
  check $LINE 25 dgk 5 aaaaaaaaaaaaaaaaaaaa
  check $LINE 5 ygjP 24 ${LINE}aaaaaaaaaaaaaaaaaaaa
  check $LINE 5 dgk 5
  zs_reset $LINE 5 n
  zs_keys 'cgjX<Esc>'
  assert_eq "$zs_buffer" aaaaaXaaaaaaaaaaaaaaa
}

test_in_visual_mode() {
  zs_reset $LINE 5 n
  zs_keys 'vgj'
  assert_eq "$zs_cursor:$zs_mode" 25:v
  zs_keys 'd'
  assert_eq "$zs_buffer" aaaaaaaaaaaaaaaaaaa
  zs_reset $LINE 25 n
  zs_keys 'vgk'
  assert_eq "$zs_cursor:$zs_mode" 5:v
}
