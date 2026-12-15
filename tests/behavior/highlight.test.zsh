# Visual selection and put highlighting (region_highlight).

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  zs_start 'ZVM_VI_HIGHLIGHT_BACKGROUND=red' 'ZVM_VI_HIGHLIGHT_FOREGROUND=white'
}

# zvm's entries in region_highlight: tagged with memo=zsh-vi-mode, or
# before zsh 5.9 every entry (nothing else highlights in these tests)
zvm_entries() {
  if [[ -n $ZS_MEMO ]]; then
    reply=(${(M)zs_region_highlight:#*$ZS_MEMO})
  else
    reply=($zs_region_highlight)
  fi
}

test_visual_selection_is_highlighted() {
  zs_reset 'abcdef' 0 n
  zs_keys 'vll'
  zvm_entries
  assert_eq "${(j:|:)reply}" '0 3 fg=white,bg=red'"$ZS_MEMO"
}

test_selection_grows_with_motion() {
  zs_reset 'foo bar baz' 0 n
  zs_keys 'vw'
  zvm_entries
  assert_eq "${(j:|:)reply}" '0 5 fg=white,bg=red'"$ZS_MEMO"
}

test_backward_selection() {
  zs_reset 'abcdef' 4 n
  zs_keys 'vhh'
  zvm_entries
  assert_eq "${(j:|:)reply}" '2 5 fg=white,bg=red'"$ZS_MEMO"
}

test_visual_line_highlights_whole_line() {
  zs_reset $'abc\ndef' 5 n
  zs_keys 'V'
  zvm_entries
  assert_eq "${(j:|:)reply}" '4 7 fg=white,bg=red'"$ZS_MEMO"
}

test_visual_line_over_lines() {
  zs_reset $'abc\ndef\nghi' 0 n
  zs_keys 'Vj'
  zvm_entries
  assert_eq "${(j:|:)reply}" '0 7 fg=white,bg=red'"$ZS_MEMO"
}

test_cleared_after_escape() {
  zs_reset 'abcdef' 0 n
  zs_keys 'vll<Esc>'
  zvm_entries
  assert_eq "$#reply" 0 "no zvm highlight left after Esc"
}

test_cleared_after_operator() {
  zs_reset 'abcdef' 0 n
  zs_keys 'vlld'
  zvm_entries
  assert_eq "$#reply" 0 "no zvm highlight left after d"
}

test_cleared_after_entering_insert() {
  zs_reset 'abcdef' 0 n
  zs_keys 'vllc'
  zvm_entries
  assert_eq "$#reply" 0 "no zvm highlight left after c"
}

test_put_is_highlighted_then_cleared() {
  zs_reset 'foo bar' 0 n
  zs_keys 'yiwP'
  zvm_entries
  assert_eq "${(j:|:)reply}" '0 3 fg=white,bg=red'"$ZS_MEMO" "pasted text highlighted"
  zs_keys 'l'
  zvm_entries
  assert_eq "$#reply" 0 "put highlight cleared by the next key"
}

test_other_plugins_entries_are_kept() {
  # A highlight set by someone else (e.g. a syntax highlighter) survives
  # entering and leaving visual mode
  zs_reset 'abcdef' 0 n
  # (another range than the selection's: before zsh 5.9 zvm has no memo
  # to tell its entries apart, so it matches them by range)
  zs_eval 'region_highlight+=("1 4 fg=blue")'
  zs_keys 'vl<Esc>'
  assert_contains "${(j:|:)zs_region_highlight}" '1 4 fg=blue'
}

test_custom_colours_and_style() {
  zs_stop
  zs_start 'ZVM_VI_HIGHLIGHT_BACKGROUND=#123456' 'ZVM_VI_HIGHLIGHT_FOREGROUND=yellow' \
    'ZVM_VI_HIGHLIGHT_EXTRASTYLE=bold,underline' || return
  zs_reset 'abc' 0 n
  zs_keys 'vl'
  zvm_entries
  # zsh < 5.7 has no #rrggbb colours: the nearest of 256 is used
  local bg='#123456'
  is-at-least 5.7 || bg=23
  assert_eq "${(j:|:)reply}" "0 2 fg=yellow,bg=$bg,bold,underline$ZS_MEMO"
  zs_stop
  setup_file
}

test_zle_region_style_follows_selection_colours() {
  # Plugins that re-apply zle_highlight (e.g. zsh-syntax-highlighting)
  # then draw the selection in zvm's colours too, whichever runs last
  zs_reset 'abc' 0 n
  zs_keys 'vl'
  zs_eval 'print -r -- ${zle_highlight[(r)region:*]} > $ZT_DIR/region'
  assert_eq "$(<$ZS_DIR/region)" 'region:fg=white,bg=red'
}

test_user_zle_region_style_is_kept() {
  zs_stop
  zs_start "zle_highlight=('region:bg=blue')" || return
  zs_reset 'abc' 0 n
  zs_keys 'vl'
  zs_eval 'print -r -- ${zle_highlight[(r)region:*]} > $ZT_DIR/region'
  assert_eq "$(<$ZS_DIR/region)" 'region:bg=blue'
  zs_stop
  setup_file
}

test_highlighting_off() {
  # zle and highlighting plugins draw the selection in their own style
  # (#348)
  zs_stop
  zs_start 'ZVM_VI_HIGHLIGHT_ENABLED=false' || return
  zs_reset 'abcdef' 0 n
  zs_eval 'region_highlight+=("1 4 fg=blue")'
  zs_keys 'vll'
  zvm_entries
  [[ -n $ZS_MEMO ]] || reply=(${reply:#1 4 fg=blue})
  assert_eq "$#reply" 0 "no selection highlight"
  assert_contains "${(j:|:)zs_region_highlight}" '1 4 fg=blue'
  assert_eq "$zs_mode" v
  zs_eval 'print -r -- "${zle_highlight[(r)region:*]}:$REGION_ACTIVE" > $ZT_DIR/region'
  assert_eq "$(<$ZS_DIR/region)" ':1' "zle's own region style"
  zs_keys 'd'
  assert_eq "$zs_buffer" 'def'
  zs_keys 'P'
  zvm_entries
  [[ -n $ZS_MEMO ]] || reply=(${reply:#1 4 fg=blue})
  assert_eq "$#reply" 0 "no put highlight"
  assert_eq "$zs_buffer" 'abcdef'
  zs_stop
  setup_file
}

test_highlighting_turned_off_later() {
  # zvm's region style set before is taken out
  zs_stop
  zs_start || return
  zs_reset 'abc' 0 n
  zs_keys 'vl<Esc>'
  zs_eval 'ZVM_VI_HIGHLIGHT_ENABLED=false'
  zs_reset 'abc' 0 n
  zs_keys 'vl'
  zs_eval 'print -r -- "${zle_highlight[(r)region:*]}" > $ZT_DIR/region'
  assert_eq "$(<$ZS_DIR/region)" ''
  zs_stop
  setup_file
}

test_yank_not_highlighted_by_default() {
  zs_reset 'foo bar' 0 n
  zs_keys 'yiw'
  zvm_entries
  assert_eq "$#reply" 0
}

# A session with ZVM_VI_HIGHLIGHT_YANK_DURATION (#312)
start_yank_highlight() {
  zs_stop
  zs_start 'ZVM_VI_HIGHLIGHT_BACKGROUND=red' 'ZVM_VI_HIGHLIGHT_FOREGROUND=white' \
    "ZVM_VI_HIGHLIGHT_YANK_DURATION=${1:-0.5}"
}

test_yank_highlight_goes_after_the_duration() {
  start_yank_highlight || return
  zs_reset 'foo bar baz' 5 n
  zs_keys 'yiw'
  zvm_entries
  assert_eq "${(j:|:)reply}" '4 7 fg=white,bg=red'"$ZS_MEMO" "the word yanked"
  assert_eq "$zs_cursor" 4
  assert_eq "$zs_cutbuffer" 'bar'
  # (no key typed: the timer clears it while zle waits)
  zs_sleep 0.8
  zs_dump
  zvm_entries
  assert_eq "$#reply" 0 "gone after the duration"
  zs_stop
  setup_file
}

test_yank_highlight_goes_at_the_next_change() {
  start_yank_highlight 5 || return
  zs_reset 'foo bar baz' 0 n
  zs_keys 'yw'
  zvm_entries
  assert_eq "${(j:|:)reply}" '0 4 fg=white,bg=red'"$ZS_MEMO"
  zs_keys 'l'
  zvm_entries
  assert_eq "$#reply" 0 "gone after a move"
  zs_stop
  setup_file
}

test_yank_highlight_of_lines_and_visual_modes() {
  start_yank_highlight 5 || return
  zs_reset $'one\ntwo\nthree' 5 n
  zs_keys 'yy'
  zvm_entries
  assert_eq "${(j:|:)reply}" '4 7 fg=white,bg=red'"$ZS_MEMO" "yy"
  assert_eq "$zs_cursor" 5 "yy keeps the cursor"
  zs_reset 'abcdef' 1 n
  zs_keys 'vlly'
  zvm_entries
  assert_eq "${(j:|:)reply}" '1 4 fg=white,bg=red'"$ZS_MEMO" "v y"
  zs_reset $'abcd\nefgh' 1 n
  zs_keys '<C-v>jly'
  zvm_entries
  assert_eq "${(j:|:)reply}" "1 3 fg=white,bg=red$ZS_MEMO|6 8 fg=white,bg=red$ZS_MEMO" "block y"
  zs_stop
  setup_file
}

test_put_after_yank_highlights_only_the_put() {
  start_yank_highlight 5 || return
  zs_reset 'foo bar' 0 n
  zs_keys 'yiwP'
  assert_eq "$zs_buffer" 'foofoo bar'
  zvm_entries
  assert_eq "${(j:|:)reply}" '0 3 fg=white,bg=red'"$ZS_MEMO"
  zs_stop
  setup_file
}

test_yank_highlight_follows_highlighting_off() {
  zs_stop
  zs_start 'ZVM_VI_HIGHLIGHT_ENABLED=false' 'ZVM_VI_HIGHLIGHT_YANK_DURATION=5' || return
  zs_reset 'foo bar' 0 n
  zs_keys 'yiw'
  zvm_entries
  [[ -n $ZS_MEMO ]] || reply=()
  assert_eq "$#reply" 0
  assert_eq "$zs_cutbuffer" 'foo'
  zs_stop
  setup_file
}

# The default highlight: a neutral gray, keeping the text's own colour
test_default_highlight_is_gray_without_a_foreground() {
  zs_stop
  zs_start || return
  zs_reset 'abc' 0 n
  zs_keys 'vl'
  zvm_entries
  local style='bg=#4e4e4e'
  is-at-least 5.7 || style='bg=59'
  assert_eq "${(j:|:)reply}" "0 2 $style$ZS_MEMO"
  zs_eval 'print -r -- ${zle_highlight[(r)region:*]} > $ZT_DIR/region'
  assert_eq "$(<$ZS_DIR/region)" "region:$style"
  zs_stop
  setup_file
}
