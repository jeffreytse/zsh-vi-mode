# Highlight styles built from ZVM_VI_HIGHLIGHT_*, including the fallback
# to 256 colours for zsh < 5.7, which has no #rrggbb colours.

source $ZT_PLUGIN

test_style_from_options() {
  ZVM_HIGHLIGHT_TRUE_COLOR=true
  ZVM_VI_HIGHLIGHT_FOREGROUND=white ZVM_VI_HIGHLIGHT_BACKGROUND='#123456'
  ZVM_VI_HIGHLIGHT_EXTRASTYLE=bold
  zvm_highlight_style
  assert_eq "$REPLY" 'fg=white,bg=#123456,bold'
}

test_default_extra_style_is_left_out() {
  ZVM_HIGHLIGHT_TRUE_COLOR=true
  zvm_highlight_style red blue default
  assert_eq "$REPLY" 'fg=red,bg=blue'
}

test_256_color_fallback() {
  local c
  for c in '#eeeeee:231' '#cc0000:160' '#123456:23' '#000000:16' '#ffffff:231' \
    'red:red' '160:160' '#fff:#fff'; do
    zvm_256_color ${c%%:*}
    assert_eq "$REPLY" "${c#*:}" "nearest 256 colour of ${c%%:*}"
  done
}

test_old_zsh_gets_256_colors() {
  ZVM_HIGHLIGHT_TRUE_COLOR=false
  zvm_highlight_style '#eeeeee' '#cc0000' bold
  assert_eq "$REPLY" 'fg=231,bg=160,bold'
}

test_empty_colours_are_left_out() {
  ZVM_HIGHLIGHT_TRUE_COLOR=true
  ZVM_VI_HIGHLIGHT_FOREGROUND= ZVM_VI_HIGHLIGHT_BACKGROUND='#4e4e4e'
  ZVM_VI_HIGHLIGHT_EXTRASTYLE=default
  zvm_highlight_style
  assert_eq "$REPLY" 'bg=#4e4e4e' "no foreground: the text keeps its colour"
  ZVM_VI_HIGHLIGHT_EXTRASTYLE=bold
  zvm_highlight_style
  assert_eq "$REPLY" 'bg=#4e4e4e,bold' "with an extra style"
  ZVM_VI_HIGHLIGHT_FOREGROUND=white ZVM_VI_HIGHLIGHT_BACKGROUND=
  ZVM_VI_HIGHLIGHT_EXTRASTYLE=default
  zvm_highlight_style
  assert_eq "$REPLY" 'fg=white' "no background"
  ZVM_VI_HIGHLIGHT_FOREGROUND=
  zvm_highlight_style
  assert_eq "$REPLY" standout "nothing at all still shows the selection"
  ZVM_HIGHLIGHT_TRUE_COLOR=false ZVM_VI_HIGHLIGHT_BACKGROUND='#4e4e4e'
  zvm_highlight_style
  assert_eq "$REPLY" 'bg=59' "256 colours, the empty foreground left out"
}

test_default_colours() {
  local out=$(zsh -f -c 'source $1; print -r -- "[$ZVM_VI_HIGHLIGHT_FOREGROUND] [$ZVM_VI_HIGHLIGHT_BACKGROUND]"' _ $ZT_PLUGIN)
  assert_eq "$out" '[] [#4e4e4e]' "no foreground of its own, a neutral gray"
  out=$(ZVM_VI_HIGHLIGHT_FOREGROUND= zsh -f -c 'source $1; print -r -- "[$ZVM_VI_HIGHLIGHT_FOREGROUND]"' _ $ZT_PLUGIN)
  assert_eq "$out" '[]' "an empty foreground set before loading stays empty"
}

test_true_color_detected_from_zsh_version() {
  autoload -Uz is-at-least
  if is-at-least 5.7; then
    assert_eq "$ZVM_HIGHLIGHT_TRUE_COLOR" true
  else
    assert_eq "$ZVM_HIGHLIGHT_TRUE_COLOR" false
  fi
}
