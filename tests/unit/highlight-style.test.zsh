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

test_true_color_detected_from_zsh_version() {
  autoload -Uz is-at-least
  if is-at-least 5.7; then
    assert_eq "$ZVM_HIGHLIGHT_TRUE_COLOR" true
  else
    assert_eq "$ZVM_HIGHLIGHT_TRUE_COLOR" false
  fi
}
