# User hooks (zvm_*_commands), ZVM_CONFIG_FUNC, ZVM_INIT_MODE and
# ZVM_LINE_INIT_MODE.

source $ZT_ROOT/tests/lib/session.zsh

setup_file() {
  ZS_DUMP_VARS=(hook_log)
  zs_start 'hook_log=()' \
    'zvm_before_init_commands+=("hook_log+=(before_init)")' \
    'zvm_after_init_commands+=("hook_log+=(after_init)")' \
    'zvm_before_select_vi_mode_commands+=('"'"'hook_log+=(before:$ZVM_MODE)'"'"')' \
    'zvm_after_select_vi_mode_commands+=('"'"'hook_log+=(after:$ZVM_MODE)'"'"')' \
    'zvm_before_lazy_keybindings_commands+=("hook_log+=(before_lazy)")' \
    'zvm_after_lazy_keybindings_commands+=("hook_log+=(after_lazy)")'
}

# Accept a command line from the given mode, then read the new line's state
accept_from() {
  zs_reset "$1" 0 $2
  zs_send $'\r'
  zs_sleep 0.3
  zs_dump
}

test_init_hooks_run_once_in_order() {
  # The session has not entered normal mode yet, so no lazy hooks either
  assert_eq "${zs_v[hook_log]%% before:*}" 'before_init after_init'
}

test_lazy_keybinding_hooks_run_on_first_normal_mode_only() {
  zs_reset 'abc' 0 i
  zs_keys '<Esc>i<Esc>'
  local -a words=(${=zs_v[hook_log]})
  assert_contains "${zs_v[hook_log]}" 'before_lazy after_lazy'
  assert_eq ${#${(M)words:#before_lazy}} 1 "before_lazy ran once"
  assert_eq ${#${(M)words:#after_lazy}} 1 "after_lazy ran once"
}

test_select_mode_hooks_see_old_then_new_mode() {
  # (enter normal mode once first, so the lazy keybinding hooks have run)
  zs_reset 'abc' 0 i
  zs_keys '<Esc>i'
  zs_eval 'hook_log=()'
  zs_keys '<Esc>'
  assert_eq "${zs_v[hook_log]}" 'before:i after:n'
  zs_eval 'hook_log=()'
  zs_keys 'v'
  assert_eq "${zs_v[hook_log]}" 'before:n after:v'
  zs_eval 'hook_log=()'
  zs_keys '<Esc>'
  assert_eq "${zs_v[hook_log]}" 'before:v after:n'
}

test_select_mode_hooks_not_run_for_same_mode() {
  zs_reset 'abc' 0 n
  zs_eval 'hook_log=()'
  zs_eval 'zvm_select_vi_mode $ZVM_MODE_NORMAL'
  assert_eq "${zs_v[hook_log]}" ''
}

test_line_init_mode_insert() {
  accept_from 'true' n
  assert_eq "$zs_mode" i
  assert_eq "$zs_keymap" main
}

test_line_init_mode_normal() {
  zs_stop
  zs_start 'ZVM_LINE_INIT_MODE=n' || return
  accept_from 'true' i
  assert_eq "$zs_mode" n
  assert_eq "$zs_keymap" vicmd
  zs_stop
  setup_file
}

test_line_init_mode_last() {
  zs_stop
  zs_start 'ZVM_LINE_INIT_MODE=' || return
  accept_from 'true' n
  assert_eq "$zs_mode" n "kept normal mode"
  accept_from 'true' i
  assert_eq "$zs_mode" i "kept insert mode"
  zs_stop
  setup_file
}

test_config_function() {
  zs_stop
  ZS_DUMP_VARS=(cfg_ran)
  zs_start 'ZVM_CONFIG_FUNC=my_zvm_config' \
    'my_zvm_config() { cfg_ran=yes; ZVM_VI_HIGHLIGHT_BACKGROUND=green }' || return
  assert_eq "${zs_v[cfg_ran]}" yes
  zs_reset 'abc' 0 n
  zs_keys 'v'
  assert_contains "${(j:|:)zs_region_highlight}" 'bg=green'
  zs_stop
  setup_file
}

# The config function and the default hooks (zvm_before_init, ...) are
# only looked up as functions: an undefined one never searches $PATH
# (slow on some systems), so a program of that name isn't run either.
test_config_function_is_not_looked_up_in_path() {
  zs_stop
  ZS_DUMP_VARS=(ran)
  zs_start 'mkdir -p $ZT_DIR/bin' \
    'for f in zvm_config zvm_before_init zvm_after_init; do
       print -r -- "#!/bin/sh
echo \$0 >> $ZT_DIR/ran" > $ZT_DIR/bin/$f; chmod +x $ZT_DIR/bin/$f
     done' \
    'path=($ZT_DIR/bin $path)' \
    'ZVM_INIT_MODE=sourcing' || return
  zs_eval 'ran=$(<$ZT_DIR/ran 2>/dev/null)'
  assert_eq "${zs_v[ran]}" '' "no program on \$PATH was run"
  zs_stop
  setup_file
}

# A precmd function added before the plugin runs before zvm's own, so at
# the first prompt it sees whether zvm_init has already run.
INIT_PROBE='precmd_functions+=(_zt_probe); _zt_probe() { : ${seen_init_done:=$ZVM_INIT_DONE} }'

test_init_mode_sourcing() {
  zs_stop
  ZS_DUMP_VARS=(seen_init_done)
  zs_start "$INIT_PROBE" 'ZVM_INIT_MODE=sourcing' || return
  assert_eq "${zs_v[seen_init_done]}" true "initialised while sourcing"
  zs_stop
  setup_file
}

test_init_mode_default_waits_for_first_prompt() {
  zs_stop
  ZS_DUMP_VARS=(seen_init_done)
  zs_start "$INIT_PROBE" || return
  assert_eq "${zs_v[seen_init_done]}" false "not initialised until the first prompt"
  zs_stop
  setup_file
}

# Sourcing the .zshrc again (#307): the plugin itself isn't loaded twice,
# but what comes before it in the .zshrc runs again, e.g. oh-my-zsh's
# key bindings, which switch to the emacs keymap and define their own
# zle-line-init. The plugin takes the vi keymap and its hooks back.
OMZ_LIKE='omz_line_init() { : }; zle -N zle-line-init omz_line_init
bindkey -e'
# (as oh-my-zsh: a function of the widget's own name)
OMZ_SAME_NAME='zle-line-init() { : }; zle -N zle-line-init
zle-line-finish() { : }; zle -N zle-line-finish
bindkey -e'

# resource_test <rc lines> [setup...]
resource_test() {
  local rc=$1; shift
  zs_stop
  print -r -- "$rc" > ${TMPDIR:-/tmp}/zvm-omz-like.$$
  zs_start "$@" "source ${TMPDIR:-/tmp}/zvm-omz-like.$$" || return
  zs_reset 'echo abc def' 0 n
  zs_keys 'dw'
  assert_eq "$zs_buffer" 'abc def' "vi mode before"
  zs_run "source ${TMPDIR:-/tmp}/zvm-omz-like.$$; source ${(q)ZT_PLUGIN}"
  zs_reset 'echo abc def' 0 n
  zs_keys 'dw'
  assert_eq "$zs_buffer" 'abc def' "still vi mode after sourcing again"
  zs_reset 'echo x' 6 i
  zs_keys '<Esc>'
  assert_eq "$zs_mode" n "Esc still goes to normal mode"
  command rm -f ${TMPDIR:-/tmp}/zvm-omz-like.$$
  zs_stop
  setup_file
}

test_sourced_again_after_emacs_keymap_and_hooks() {
  resource_test "$OMZ_LIKE"
}

test_sourced_again_in_sourcing_mode() {
  resource_test "$OMZ_LIKE" 'ZVM_INIT_MODE=sourcing'
}

test_sourced_again_after_hooks_of_their_own_name() {
  resource_test "$OMZ_SAME_NAME"
}
