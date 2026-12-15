# Cursor shape escape sequences produced by zvm_cursor_style.

source $ZT_PLUGIN

# expect_style <style> <term> <expected-bytes> [extra-env...]
expect_style() {
  local style=$1 term=$2 want=$3
  assert_eq "$(zvm_cursor_style $style $term)" "$want" "zvm_cursor_style $style $term"
}

test_shapes_on_xterm() {
  expect_style $ZVM_CURSOR_BLOCK xterm-256color $'\e[2 q'
  expect_style $ZVM_CURSOR_UNDERLINE xterm-256color $'\e[4 q'
  expect_style $ZVM_CURSOR_BEAM xterm-256color $'\e[6 q'
  expect_style $ZVM_CURSOR_BLINKING_BLOCK xterm-256color $'\e[1 q'
  expect_style $ZVM_CURSOR_BLINKING_UNDERLINE xterm-256color $'\e[3 q'
  expect_style $ZVM_CURSOR_BLINKING_BEAM xterm-256color $'\e[5 q'
  expect_style $ZVM_CURSOR_USER_DEFAULT xterm-256color $'\e[0 q'
}

test_style_names_are_case_insensitive() {
  expect_style BL xterm $'\e[2 q'
  expect_style Be xterm $'\e[6 q'
}

test_supported_terminal_families() {
  local term
  for term in xterm xterm-kitty rxvt-unicode-256color screen-256color \
      tmux-256color konsole alacritty st-256color foot wezterm; do
    expect_style $ZVM_CURSOR_BEAM $term $'\e[6 q'
  done
}

test_unknown_terminal_resets_to_default() {
  expect_style $ZVM_CURSOR_BEAM linux $'\e[0 q'
  expect_style $ZVM_CURSOR_BLOCK dumb $'\e[0 q'
}

test_uses_ZVM_TERM_by_default() {
  ZVM_TERM=linux
  assert_eq "$(zvm_cursor_style $ZVM_CURSOR_BEAM)" $'\e[0 q'
  ZVM_TERM=xterm-256color
  assert_eq "$(zvm_cursor_style $ZVM_CURSOR_BEAM)" $'\e[6 q'
}

test_custom_sequence_passes_through() {
  # A user-built sequence (e.g. shape + cursor colour) is emitted as is
  local custom='\e[6 q\e]12;red\a'
  assert_eq "$(zvm_cursor_style $custom xterm)" $'\e[6 q\e]12;red\a'
}

test_doubled_esc_before_an_osc_is_sent_once() {
  # The README recipe used to double the ESC (\e\e]12;...), which kitty
  # drops as an unknown escape (#248)
  assert_eq "$(zvm_cursor_style '\e[6 q\e\e]12;red\a' xterm)" $'\e[6 q\e]12;red\a' \
    "written as \\e"
  assert_eq "$(zvm_cursor_style $'\e[6 q\e\e]12;red\a' xterm)" $'\e[6 q\e]12;red\a' \
    "as ESC characters"
}

test_default_shape_resets_cursor_colour_when_mode_sets_one() {
  ZVM_MODE=$ZVM_MODE_INSERT
  ZVM_INSERT_MODE_CURSOR='\e[6 q\e]12;red\a'
  assert_eq "$(zvm_cursor_style $ZVM_CURSOR_USER_DEFAULT xterm)" $'\e[0 q\e]112\a' \
    "user-default shape also resets the colour (OSC 112)"
}

test_default_shape_keeps_colour_alone_without_custom_colour() {
  ZVM_MODE=$ZVM_MODE_INSERT
  ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BEAM
  assert_eq "$(zvm_cursor_style $ZVM_CURSOR_USER_DEFAULT xterm)" $'\e[0 q'
}

test_gnu_screen_wraps_in_dcs_passthrough() {
  STY=1234.pts-0.host
  assert_eq "$(zvm_cursor_style $ZVM_CURSOR_BEAM screen-256color)" $'\eP\e[6 q\e\\'
  assert_eq "$(zvm_cursor_style $ZVM_CURSOR_BLOCK screen.xterm-256color)" $'\eP\e[2 q\e\\'
}

test_tmux_reporting_screen_term_is_not_wrapped() {
  unset STY
  assert_eq "$(zvm_cursor_style $ZVM_CURSOR_BEAM screen-256color)" $'\e[6 q'
}

test_non_screen_term_is_not_wrapped_even_with_STY() {
  STY=1234.pts-0.host
  assert_eq "$(zvm_cursor_style $ZVM_CURSOR_BEAM xterm-256color)" $'\e[6 q'
}

test_update_cursor_per_mode() {
  ZVM_TERM=xterm-256color
  ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BEAM
  ZVM_NORMAL_MODE_CURSOR=$ZVM_CURSOR_BLOCK
  ZVM_VISUAL_MODE_CURSOR=$ZVM_CURSOR_UNDERLINE
  ZVM_VISUAL_LINE_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BLOCK
  ZVM_OPPEND_MODE=false
  assert_eq "$(zvm_update_cursor $ZVM_MODE_INSERT)" $'\e[6 q' insert
  assert_eq "$(zvm_update_cursor $ZVM_MODE_NORMAL)" $'\e[2 q' normal
  assert_eq "$(zvm_update_cursor $ZVM_MODE_VISUAL)" $'\e[4 q' visual
  assert_eq "$(zvm_update_cursor $ZVM_MODE_VISUAL_LINE)" $'\e[1 q' visual-line
}

test_update_cursor_operator_pending() {
  ZVM_TERM=xterm-256color
  ZVM_OPPEND_MODE_CURSOR=$ZVM_CURSOR_UNDERLINE
  ZVM_OPPEND_MODE=true
  assert_eq "$(zvm_update_cursor $ZVM_MODE_NORMAL)" $'\e[4 q'
}

test_update_cursor_disabled() {
  ZVM_TERM=xterm-256color
  ZVM_CURSOR_STYLE_ENABLED=false
  assert_eq "$(zvm_update_cursor $ZVM_MODE_INSERT)" ''
}
