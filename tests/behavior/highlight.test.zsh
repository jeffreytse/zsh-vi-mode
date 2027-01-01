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

# A selection over a bold character of another plugin (a syntax
# highlighter's): zsh, redrawing the whole line, ends the bold with sgr0
# and doesn't send the background again; zvm has an entry for each
# character, so the background comes back after it
test_selection_over_another_plugins_bold() {
  zs_eval 'bold_first() { region_highlight=("${(@)region_highlight:#0 1 *bold}" "0 1 fg=blue,bold") }
autoload -Uz add-zle-hook-widget; add-zle-hook-widget line-pre-redraw bold_first'
  zs_reset 'xa bc de' 7 n
  zs_mark
  zs_keys 'V'
  local -a raw=(${zs_region_highlight_raw:#*fg=blue,bold})
  assert_eq "${(j:|:)raw[1,2]}" "0 1 fg=white,bg=red$ZS_MEMO|1 2 fg=white,bg=red$ZS_MEMO"
  assert_eq "$#raw" 8 "an entry for each character"
  zvm_entries
  reply=(${reply:#*fg=blue,bold})
  assert_eq "${(j:|:)reply}" "0 8 fg=white,bg=red$ZS_MEMO" "(joined by the tests)"
  # (V's redraw of the whole line, its prompt reset, then another one:
  # after x, the background again)
  local drawn=${ZS_OUT##*\$ }
  assert_contains "$drawn" 'x' "V redraws the line"
  assert_not_contains "$drawn" $'\e[0m\e[39ma' "V: a without the background"
  zs_mark
  zs_eval 'zle reset-prompt'
  zs_sleep 0.2
  drawn=${ZS_OUT##*\$ }
  assert_contains "$drawn" 'x' "reset-prompt redraws the line"
  assert_not_contains "$drawn" $'\e[0m\e[39ma' "reset-prompt: a without the background"
  zs_keys '<Esc>'
  zs_eval 'add-zle-hook-widget -d line-pre-redraw bold_first; region_highlight=()'
}

# The selection is highlighted before the mode switch's reset-prompt
# redraws the whole line (not after, by the redraw hook: zle's region
# alone is drawn then, which a bold character cuts short)
test_selection_highlighted_before_the_prompt_reset() {
  zs_eval 'reset_was=${widgets[reset-prompt]#user:}
record_reset() {
  print -r -- ${#${(M)region_highlight:#*bg=red*}} >> $ZT_DIR/at_reset
  zle .reset-prompt -- "$@"
}
zle -N reset-prompt record_reset'
  : > $ZS_DIR/at_reset
  zs_reset 'abc def' 0 n
  : > $ZS_DIR/at_reset
  zs_keys 'V'
  local -a at=(${(f)"$(<$ZS_DIR/at_reset)"})
  assert_ne "${at[1]:-none}" none "the prompt reset"
  assert_ne "${at[1]:-0}" 0 "highlighted when the prompt was reset"
  zs_keys '<Esc>'
  zs_eval 'zle -N reset-prompt $reset_was'
}

# Leaving visual mode with A or I clears the selection (#329)
test_selection_cleared_by_append_and_insert() {
  local k
  for k in A I; do
    zs_reset 'echo hello' 8 n
    zs_keys "vhh$k"
    assert_eq "$zs_mode" i "v...$k enters insert mode"
    zvm_entries
    assert_eq "${(j:|:)reply}" '' "no selection left after v...$k"
  done
}
