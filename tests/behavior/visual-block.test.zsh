# Visual block mode (Ctrl-V): what the Vim cases in
# tests/vim/visual-block.cases can't see, the highlighting of the block
# (zle draws no block: its region is hidden meanwhile), registers, Ctrl-V
# in insert mode and the cursor style.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  ZS_DUMP_VARS=(zle_highlight)
  zs_start 'ZVM_VI_HIGHLIGHT_BACKGROUND=red' 'ZVM_VI_HIGHLIGHT_FOREGROUND=white'
}

teardown_file() {
  ZS_DUMP_VARS=()
  zs_stop
}

# zvm's entries in region_highlight (see tests/behavior/highlight.test.zsh)
zvm_entries() {
  if [[ -n $ZS_MEMO ]]; then
    reply=(${(M)zs_region_highlight:#*$ZS_MEMO})
  else
    reply=($zs_region_highlight)
  fi
}

STYLE=fg=white,bg=red

test_block_is_highlighted_on_each_line() {
  zs_reset $'abcd\nefgh\nijkl' 1 n
  zs_keys '<C-v>jl'
  assert_eq "$zs_mode" vb
  zvm_entries
  assert_eq "${(j:|:)reply}" "1 3 $STYLE$ZS_MEMO|6 8 $STYLE$ZS_MEMO"
}

test_short_lines_are_not_highlighted() {
  zs_reset $'abcd\na\nijkl' 2 n
  zs_keys '<C-v>2jl'
  zvm_entries
  assert_eq "${(j:|:)reply}" "2 4 $STYLE$ZS_MEMO|9 11 $STYLE$ZS_MEMO"
}

test_dollar_highlights_to_the_end_of_every_line() {
  zs_reset $'abcd\nef\nijklmn' 1 n
  zs_keys '<C-v>$2j'
  zvm_entries
  assert_eq "${(j:|:)reply}" \
    "1 4 $STYLE$ZS_MEMO|6 7 $STYLE$ZS_MEMO|9 14 $STYLE$ZS_MEMO"
}

test_highlight_follows_the_block_shrinking() {
  zs_reset $'abcd\nefgh\nijkl' 1 n
  zs_keys '<C-v>2jk'
  zvm_entries
  assert_eq "${(j:|:)reply}" "1 2 $STYLE$ZS_MEMO|6 7 $STYLE$ZS_MEMO"
}

test_cleared_after_escape() {
  zs_reset $'abcd\nefgh' 0 n
  zs_keys '<C-v>jl<Esc>'
  zvm_entries
  assert_eq "$#reply" 0 "no zvm highlight left after Esc"
}

test_zle_region_is_hidden_then_restored() {
  zs_reset $'abcd\nefgh' 0 n
  zs_keys '<C-v>j'
  assert_contains "${zs_v[zle_highlight]}" 'region:none' "zle draws no region"
  zs_keys '<Esc>'
  assert_not_contains "${zs_v[zle_highlight]}" 'region:none' "zle's region back"
  zvm_entries
  assert_eq "$#reply" 0 "no block highlight left"
  zs_keys 'v'
  assert_eq "$zs_mode" v "visual mode still highlights"
  zvm_entries
  assert_eq "${(j:|:)reply}" "5 6 $STYLE$ZS_MEMO"
  zs_keys '<Esc>'
}

test_switching_between_visual_modes() {
  zs_reset $'abcd\nefgh' 1 n
  zs_keys '<C-v>jV'
  assert_eq "$zs_mode" vl
  assert_not_contains "${zs_v[zle_highlight]}" 'region:none'
  zs_keys '<C-v>'
  assert_eq "$zs_mode" vb
  assert_eq "$zs_cursor" 6 "the selection is kept"
  zs_keys '<C-v>'
  assert_eq "$zs_mode" n
}

test_users_region_style_is_kept() {
  zs_stop
  zs_start "zle_highlight=(region:fg=green isearch:underline)" || return
  zs_reset $'abcd\nefgh' 0 n
  zs_keys '<C-v>j'
  assert_contains "${zs_v[zle_highlight]}" 'isearch:underline'
  zs_keys '<Esc>'
  assert_contains "${zs_v[zle_highlight]}" 'region:fg=green'
  assert_contains "${zs_v[zle_highlight]}" 'isearch:underline'
  zs_stop
  setup_file
}

test_highlighting_off_draws_the_block_in_zle_region_style() {
  zs_stop
  zs_start 'ZVM_VI_HIGHLIGHT_ENABLED=false' 'zle_highlight=(region:fg=green)' ||
    return
  zs_reset $'abcd\nefgh' 1 n
  zs_keys '<C-v>j'
  assert_eq "${(j:|:)zs_region_highlight}" "1 2 fg=green$ZS_MEMO|6 7 fg=green$ZS_MEMO"
  zs_keys '<Esc>'
  zs_stop
  setup_file
}

test_named_register_keeps_the_block() {
  zs_reset $'abcd\nefgh\nijkl' 1 n
  zs_keys '<C-v>jl"ayyyG0"aP'
  assert_eq "$zs_buffer" $'abcd\nefgh\nbcijkl\nfg' \
    "the block is put from \"a (yy put a line in the unnamed register)"
}

test_text_yanked_again_is_no_block() {
  zs_reset $'ab\ncd\nxy' 0 n
  # (yanking the same text again as characters: put as characters)
  zs_keys '<C-v>jlyvjly'
  zs_keys 'Gp'
  assert_eq "$zs_buffer" $'ab\ncd\nxab\ncdy'
}

test_ctrl_v_in_insert_mode_still_quotes() {
  zs_reset 'ab' 1 i
  zs_keys '<C-v><C-a>'
  assert_eq "$zs_buffer" $'a\x01b'
  assert_eq "$zs_mode" i
}

test_block_insert_after_a_star() {
  # (the text before the block, a * in it, taken as it is)
  zs_reset $'a*bc\na*bc' 2 n
  zs_keys '<C-v>jIX<Esc>'
  assert_eq "$zs_buffer" $'a*Xbc\na*Xbc'
}

test_block_insert_is_undone_at_once() {
  zs_reset $'abcd\nefgh\nijkl' 0 n
  zs_keys '<C-v>2jIXY<Esc>'
  assert_eq "$zs_buffer" $'XYabcd\nXYefgh\nXYijkl'
  zs_keys 'u'
  assert_eq "$zs_buffer" $'abcd\nefgh\nijkl'
  zs_keys '<C-r>'
  assert_eq "$zs_buffer" $'XYabcd\nXYefgh\nXYijkl'
}

test_cursor_style() {
  zs_stop
  ZS_TERM=xterm-256color
  zs_start 'zvm_config() { ZVM_VISUAL_BLOCK_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BEAM }' ||
    return
  zs_reset $'abcd\nefgh' 0 n
  zs_mark
  zs_keys '<C-v>'
  assert_contains "$ZS_OUT" $'\e[5 q' "visual block cursor"
  zs_keys '<Esc>'
  zs_stop
  unset ZS_TERM
  setup_file
}
