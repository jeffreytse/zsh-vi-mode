# Living with other plugins: add-zle-hook-widget users, user key bindings,
# zsh-syntax-highlighting, zsh-autosuggestions, zsh-autocomplete and
# fast-syntax-highlighting (pinned, cloned into
# tests/.deps on first use; skipped when offline).

source $ZT_ROOT/tests/lib/session.zsh
source $ZT_ROOT/tests/lib/deps.zsh

ZSH_SYNTAX_HIGHLIGHTING=zsh-users/zsh-syntax-highlighting@db085e4661f6aafd24e5acb5b2e17e4dd5dddf3e # 0.8.0
ZSH_AUTOSUGGESTIONS=zsh-users/zsh-autosuggestions@e52ee8ca55bcc56a17c828767a3f98f22a68d4eb # v0.7.1
ZSH_AUTOCOMPLETE=marlonrichert/zsh-autocomplete@52ce8176d280d58a4a2af6a829d2266fffae568c # 26.08.04
FAST_SYNTAX_HIGHLIGHTING=zdharma-continuum/fast-syntax-highlighting@5ecd353c81214f82bdeca5483fab6ccc5a2d5494 # v1.56

teardown() {
  ZS_POST_SETUP=() ZS_DUMP_VARS=()
  zs_stop
}

# zsh plugin <owner/repo>@<commit> -> REPLY=path, or skip the test
need_plugin() {
  zt_dep zsh $1 || { skip "cannot fetch ${1%%@*} (offline?)"; return 1 }
}

# Hooks counting their calls in n_<tag>_<hook>, registered with
# add-zle-hook-widget for zle-line-init, -pre-redraw and -finish
HOOKS='autoload -Uz add-zle-hook-widget
count_hooks() {
  local h
  for h in init pre_redraw finish; do
    typeset -gi n_$1_$h=0
    eval "_count_$1_$h() { (( ++n_$1_$h )) }"
    add-zle-hook-widget zle-line-${h/_/-} _count_$1_$h
  done
}'

test_hooks_added_before_and_after_zvm_all_run() {
  local h
  ZS_DUMP_VARS=()
  for h in init pre_redraw finish; do ZS_DUMP_VARS+=(n_early_$h n_late_$h); done
  zs_start "$HOOKS" 'count_hooks early' \
    'zvm_after_init_commands+=("count_hooks late")' || return
  # The late hooks only exist from the first prompt on: count from here
  zs_reset 'print AA BB' 0 i
  zs_eval 'for h in init pre_redraw finish; do typeset -gi n_early_$h=0 n_late_$h=0; done' 
  zs_keys '<Esc>0wdw'
  assert_eq "$zs_buffer" 'print BB' "zvm's own edit still works"
  # Accept a line without zs_run: the ^C it starts with could interrupt
  # a redraw still running, between one pre-redraw hook and the next
  zs_eval 'BUFFER=true; CURSOR=4'
  zs_send $'\r'
  zs_sleep 0.3
  zs_dump
  for h in init pre_redraw finish; do
    assert_ne "${zs_v[n_late_$h]}" 0 "$h hook added after zvm ran"
    assert_eq "${zs_v[n_late_$h]}" "${zs_v[n_early_$h]}" "$h hooks before and after zvm ran as often"
  done
}

test_zvm_hooks_succeed() {
  # add-zle-hook-widget's dispatcher stops at the first hook that fails
  zs_start || return
  zs_reset 'abc' 0 n
  ZS_DUMP_VARS=()
  zs_eval 'zvm_zle-line-pre-redraw; st1=$?; zvm_zle-line-init; st2=$?; zvm_zle-line-finish; st3=$?; BUFFER="$st1$st2$st3"'
  assert_eq "$zs_buffer" '000'
}

test_user_binding_after_init_is_kept() {
  # The README recipe for bindings zvm would otherwise override
  zs_start 'my_widget() { BUFFER=custom }; zle -N my_widget' \
    'zvm_after_init_commands+=("bindkey -M viins \"^R\" my_widget")' || return
  zs_reset 'abc' 3 i
  zs_keys '<C-r>'
  assert_eq "$zs_buffer" custom
}

# Bindings of other plugins and the .zshrc are kept over zvm's defaults
# (#127), without zvm_after_init or a load order to follow.
MY_WIDGET='my_widget() { BUFFER=custom }; zle -N my_widget'

test_plain_bindkey_before_zvm_is_kept() {
  # (fancy-ctrl-z, history-substring-search's README: a plain bindkey goes
  # to the main keymap, emacs until zvm starts)
  zs_start "$MY_WIDGET" "bindkey '^Z' my_widget" "bindkey -s '^O' 'xyz'" || return
  zs_reset 'abc' 3 i
  zs_keys '<C-z>'
  assert_eq "$zs_buffer" custom "a widget"
  zs_reset '' 0 i
  zs_keys '<C-o>'
  assert_eq "$zs_buffer" xyz "a string (bindkey -s)"
}

test_plain_bindkey_after_zvm_is_kept() {
  # (the default init mode starts zvm at the first prompt, after the whole
  # .zshrc)
  ZS_POST_SETUP=("$MY_WIDGET" "bindkey '^[[A' my_widget")
  zs_start || return
  ZS_POST_SETUP=()
  zs_reset 'abc' 3 i
  zs_keys '<Up>'
  assert_eq "$zs_buffer" custom
}

test_vi_bindings_of_a_plugin_override_zvm_defaults() {
  # (fzf binds ^R in viins and vicmd, where zvm has its own)
  zs_start "$MY_WIDGET" "bindkey -M viins '^R' my_widget" \
    "bindkey -M vicmd '^R' my_widget" || return
  zs_reset 'abc' 3 i
  zs_keys '<C-r>'
  assert_eq "$zs_buffer" custom "in insert mode"
  zs_reset 'abc' 0 n
  zs_keys '<C-r>'
  assert_eq "$zs_buffer" custom "in normal mode"
}

test_normal_mode_binding_after_zvm_survives_lazy_bindings() {
  # (loaded after zvm with ZVM_INIT_MODE=sourcing: zvm's normal mode
  # bindings, made on entering normal mode the first time, came later)
  ZS_POST_SETUP=("$MY_WIDGET" "bindkey -M vicmd '^R' my_widget")
  zs_start 'ZVM_INIT_MODE=sourcing' || return
  ZS_POST_SETUP=()
  zs_reset 'abc' 3 i
  zs_keys '<Esc><C-r>'
  assert_eq "$zs_buffer" custom
}

test_zvm_defaults_without_other_bindings() {
  zs_start || return
  zs_reset 'abc' 3 i
  zs_keys '<C-a>'
  assert_eq "$zs_cursor" 0 "^A: zvm's beginning-of-line"
  zs_reset 'abc' 0 n
  zs_keys 'xu<C-r>'
  assert_eq "$zs_buffer" 'bc' "^R: redo"
}

# A zle-line-init of another plugin that edits the whole line itself, as
# transient prompts do (oh-my-posh before 29.28.0): zvm's part of the hook
# runs first, so the line starts in the mode zvm says it's in (#309)
TRANSIENT_PROMPT='tp_line_init() {
  # (zvm resetting the prompt calls it with --)
  [[ $1 == -- ]] && (( ++tp_as_reset_prompt ))
  [[ $CONTEXT == start ]] || return 0
  zle .recursive-edit
  local -i ret=$?
  (( ret )) && { zle .send-break; return ret }
  zle .accept-line
}
zle -N zle-line-init tp_line_init'

test_line_init_of_a_transient_prompt() {
  ZS_DUMP_VARS=(tp_as_reset_prompt)
  zs_start 'ZVM_LINE_INIT_MODE=' 'typeset -gi tp_as_reset_prompt=0' "$TRANSIENT_PROMPT" || return
  zs_reset 'true' 4 i
  zs_keys '<Esc>'
  zs_send $'\r'
  zs_sleep 0.5
  zs_dump
  assert_eq "$zs_mode" n "the last mode"
  assert_eq "$zs_keymap" vicmd "the keymap of that mode"
  zs_keys 'ia'
  assert_eq "$zs_buffer" a
  assert_eq "$zs_mode" i
  zs_keys '<Esc>'
  assert_eq "$zs_mode" n "Esc still leaves insert mode"
  assert_eq "$zs_keymap" vicmd
  assert_eq "${zs_v[tp_as_reset_prompt]}" 0 "not run in place of reset-prompt"
}

# Line hooks whose function has the widget's own name, as Oh My Zsh's
# lib/key-bindings.zsh defines them: they put the terminal in keypad mode
# (smkx), which its arrow key bindings (terminfo's kcuu1, ESC O A) are
# for: without it the terminal sends ESC [ A for Up, and zsh's plain
# history runs instead of Oh My Zsh's prefix search. zvm wraps them
# rather than replace them (#266).
OMZ_KEYPAD='typeset -gi omz_smkx=0 omz_rmkx=0
function zle-line-init() { (( ++omz_smkx )) }
function zle-line-finish() { (( ++omz_rmkx )) }
zle -N zle-line-init; zle -N zle-line-finish
'

test_own_named_line_hooks_of_another_plugin_still_run() {
  ZS_DUMP_VARS=(omz_smkx omz_rmkx)
  zs_start "$OMZ_KEYPAD" || return
  zs_send $'true\r'
  zs_settle
  zs_dump
  (( ${zs_v[omz_smkx]} >= 2 ))
  assert_eq $? 0 "its zle-line-init runs at each line (${zs_v[omz_smkx]})"
  (( ${zs_v[omz_rmkx]} >= 1 ))
  assert_eq $? 0 "its zle-line-finish runs (${zs_v[omz_rmkx]})"
  zs_reset 'true' 4 i
  zs_keys '<Esc>'
  assert_eq "$zs_mode" n "zvm's own part runs too"
  zs_stop
}

# Keys bound in the .zshrc after zvm is sourced, before it starts at the
# first prompt: a plain `bindkey KEY widget` goes to the emacs keymap
# then, and is kept for insert mode, to zle's builtins too (#202)
test_builtin_widgets_bound_after_sourcing_apply_in_insert_mode() {
  ZS_POST_SETUP=("bindkey '^o' forward-char" "bindkey '^w' forward-word")
  zs_start || return
  zs_reset 'abc def' 0 i
  zs_keys '<C-o>X'
  assert_eq "$zs_buffer" 'aXbc def' "^o forward-char"
  zs_reset 'abc def' 0 i
  zs_keys '<C-w>X'
  assert_eq "$zs_buffer" 'abc Xdef' "^w forward-word, over zvm's own ^w"
  zs_reset '' 0 i
  zs_eval 'BUFFER=${$(bindkey -M viins "^T")#* }'
  [[ $zs_buffer != transpose-chars ]]
  assert_eq $? 0 "the emacs keymap's own bindings stay out ($zs_buffer)"
}

# A prompt theme loaded before zvm whose zle-line-init resets the prompt
# (subnixr/minimal, dracula): zvm's reset-prompt ran that zle-line-init
# again in place of zle's, until "maximum nested function level reached"
# (#162). It runs once a line.
THEME_LINE_INIT='th_line_init() {
  (( ++th_calls ))
  zle reset-prompt
}
zle -N zle-line-init th_line_init'

test_theme_line_init_resetting_the_prompt() {
  ZS_DUMP_VARS=(th_calls)
  zs_start 'typeset -gi th_calls=0' "$THEME_LINE_INIT" || return
  zs_reset '' 0 i
  local -i before=${zs_v[th_calls]}
  zs_keys 'true'
  zs_send $'\r'
  zs_sleep 0.5
  zs_dump
  assert_eq $(( ${zs_v[th_calls]} - before )) 1 "the theme's zle-line-init, once for the new line"
  assert_not_contains "$ZS_OUT" 'nested function level' 'no FUNCNEST error'
  # (the new line starts in insert mode)
  zs_keys 'a<Esc>'
  assert_eq "$zs_buffer" a
  assert_eq "$zs_mode" n "Esc leaves insert mode"
}

test_user_widget_in_normal_mode_after_lazy_bindings() {
  zs_start 'my_widget() { BUFFER=custom }; zle -N my_widget' \
    'zvm_after_lazy_keybindings_commands+=("bindkey -M vicmd \"gz\" my_widget")' || return
  zs_reset 'abc' 0 i
  zs_keys '<Esc>gz'
  assert_eq "$zs_buffer" custom
}

# zsh-syntax-highlighting's entries in region_highlight. Before zsh 5.9
# (no memo=), zvm's are told apart by its default colours (256 colours
# before zsh 5.7).
if [[ -n $ZS_MEMO ]]; then
  ZVM_ENTRY="*${(b)ZS_MEMO}"
elif is-at-least 5.7; then
  ZVM_ENTRY="*${(b):-bg=#4e4e4e}"
else
  ZVM_ENTRY='*bg=59'
fi
zsh_entries() {
  reply=(${zs_region_highlight:#$~ZVM_ENTRY})
}

# painted_entries  -- zsh_entries, once zsh-syntax-highlighting has
# painted the line. It removes its entries, then skips repainting while
# input is pending, so on a busy machine a state read that arrives while
# the keys are still being handled finds the line unpainted. zle repaints
# when it is idle again: read the state again until it has.
painted_entries() {
  local i
  for (( i = 0; i < 5; i++ )); do
    zsh_entries
    (( $#reply )) && return
    zs_dump
  done
  zsh_entries
}

# zvm's default selection colours (256 colours before zsh 5.7)
if is-at-least 5.7; then
  ZVM_COLOURS="bg=#4e4e4e"
else
  ZVM_COLOURS='bg=59'
fi

# assert_selection_on_top <start> <end>  -- the selection is drawn on top
# in zvm's colours. zvm sets zle_highlight's region style to the same
# colours, so that zsh-syntax-highlighting, which re-applies it, draws
# the selection the same whichever of the two runs last: the top entry
# may be either plugin's. zvm's own entry must be there too.
assert_selection_on_top() {
  local state="mode=$zs_mode cursor=$zs_cursor mark=$zs_mark"$'\n'"      region_highlight: $(zt_show "${(j: | :)zs_region_highlight}")"
  [[ ${zs_region_highlight[-1]} == "$1 $2 ${ZVM_COLOURS}"* ]] ||
    zt_fail "the selection isn't drawn on top in zvm's colours"$'\n'"      $state"
  (( ${zs_region_highlight[(I)$1 $2 $~ZVM_ENTRY]} )) ||
    zt_fail "zvm's selection entry is missing"$'\n'"      $state"
}

# oh-my-zsh's sudo plugin binds Esc Esc in every keymap (#46, #334): the
# same bindings, with a widget of the same kind
SUDO_PLUGIN=(
  'sudo-command-line() { [[ $BUFFER == sudo\ * ]] && BUFFER=${BUFFER#sudo } || BUFFER="sudo $BUFFER" }'
  'zle -N sudo-command-line'
  "bindkey -M emacs '\\e\\e' sudo-command-line"
  "bindkey -M vicmd '\\e\\e' sudo-command-line"
  "bindkey -M viins '\\e\\e' sudo-command-line"
)

# These sessions keep the default ZVM_KEYTIMEOUT (0.4), which a second
# Esc must come within, rather than the tests' short one: a busy machine
# can take longer than that to read it
ESC_TIMEOUT='ZVM_KEYTIMEOUT=0.4'

# Esc, then another one after <seconds> (as typed: NEX doesn't wait after
# a lone Esc, ZVM_ESCAPE_KEYTIMEOUT is 0.03), or none (no seconds), then
# the state once both engines have handled it (the zle engine waits
# KEYTIMEOUT after an Esc when Esc Esc is bound). With <text>, wait until
# the line shows it instead: on a busy machine the key that reads the state
# could otherwise be read together with the second Esc, as an Alt chord.
double_escape() {
  zs_mark
  zs_send $'\e'
  if [[ -n $1 ]]; then sleep $1; zs_send $'\e'; fi
  if [[ -n $2 ]]; then
    zs_wait_output "$2" 5 || return 1
  else
    sleep 0.8
  fi
  zs_dump
}

check_double_escape() {
  # (normal mode once first: the first Esc of a session also binds the
  # lazy keybindings, slow on a busy machine, where the keys after it
  # would arrive together)
  zs_reset 'ls' 2 n
  zs_reset 'ls' 2 i
  double_escape 0.05 sudo
  assert_eq "$zs_buffer" 'sudo ls' "Esc Esc in insert mode"
  assert_eq "$zs_mode" i "still in insert mode"
  assert_eq "$zs_cursor" 2 "the cursor where it was (the widget sets BUFFER)"
  zs_reset 'ls' 1 n
  double_escape 0.05 sudo
  assert_eq "$zs_buffer" 'sudo ls' "Esc Esc in normal mode"
  assert_eq "$zs_mode" n
  # (a single Esc still leaves insert mode)
  zs_reset 'ls' 2 i
  double_escape
  assert_eq "$zs_buffer" 'ls'
  assert_eq "$zs_mode" n
}

test_double_escape_binding_loaded_before() {
  zs_start $ESC_TIMEOUT "${SUDO_PLUGIN[@]}" || return
  check_double_escape
}

test_double_escape_binding_loaded_after() {
  ZS_POST_SETUP=("${SUDO_PLUGIN[@]}")
  zs_start $ESC_TIMEOUT || return
  check_double_escape
}

test_double_escape_binding_after_init() {
  zs_start $ESC_TIMEOUT 'zvm_after_init_commands+=(load_sudo)' \
    "load_sudo() { ${(j:; :)SUDO_PLUGIN} }" || return
  check_double_escape
}

test_double_escape_without_binding() {
  zs_start $ESC_TIMEOUT || return
  zs_reset 'ls' 2 n
  zs_reset 'ls' 2 i
  double_escape 0.05
  assert_eq "$zs_buffer" 'ls'
  assert_eq "$zs_mode" n "out of insert mode"
  assert_eq "$zs_cursor" 1
}

test_escapes_far_apart_are_two() {
  zs_start $ESC_TIMEOUT "${SUDO_PLUGIN[@]}" || return
  zs_reset 'ls' 2 n
  zs_reset 'ls' 2 i
  # (longer than ZVM_KEYTIMEOUT, and the KEYTIMEOUT of the zle engine)
  double_escape 0.7
  assert_eq "$zs_buffer" 'ls'
  assert_eq "$zs_mode" n
}

start_with_syntax_highlighting() {
  need_plugin $ZSH_SYNTAX_HIGHLIGHTING || return
  # Loaded after zvm's init, the way the README recommends
  zs_start "zvm_after_init_commands+=('source ${(q)REPLY}/zsh-syntax-highlighting.zsh')" || return
}

test_syntax_highlighting_follows_normal_mode_edits() {
  start_with_syntax_highlighting || return
  zs_reset 'echo hi' 0 i
  zs_keys 'x'
  painted_entries
  local before=${(j:|:)reply}
  assert_ne "$before" '' "zsh-syntax-highlighting highlights the line"
  zs_keys '<Esc>0cwnosuchcommand<Esc>'
  painted_entries
  assert_ne "${(j:|:)reply}" "$before" "highlight updated after a normal mode change"
}

test_visual_highlight_on_top_of_syntax_highlighting() {
  start_with_syntax_highlighting || return
  zs_reset 'echo hi' 0 n
  zs_keys 'vl'
  assert_selection_on_top 0 2
  painted_entries
  assert_ne "$#reply" 0 "zsh-syntax-highlighting entries kept"
  zs_keys '<Esc>'
  zsh_entries
  assert_eq "$#reply" "$#zs_region_highlight" "selection cleared"
}

test_syntax_highlighting_loaded_first() {
  need_plugin $ZSH_SYNTAX_HIGHLIGHTING || return
  zs_start "source ${(q)REPLY}/zsh-syntax-highlighting.zsh" || return
  zs_reset 'echo hi' 0 n
  zs_keys 'vl'
  assert_selection_on_top 0 2
  # Separate keys: highlighting every key is slow on a busy machine
  zs_keys '<Esc>'
  zs_keys '0dw'
  assert_eq "$zs_buffer" 'hi'
}

start_with_autosuggestions() {
  need_plugin $ZSH_AUTOSUGGESTIONS || return
  ZS_DUMP_VARS=(POSTDISPLAY)
  zs_start 'print -s "echo hello world"' \
    "zvm_after_init_commands+=('source ${(q)REPLY}/zsh-autosuggestions.zsh')" || return
}

# type_until_suggested <keys>  -- type keys, then wait until the
# suggestion is drawn before reading the state. zsh-autosuggestions skips
# fetching while more input is queued, and on a busy machine the key that
# reads the state could still be queued when the last typed key is handled;
# it also fetches in the background (its async mode), which can take
# longer than the output takes to go quiet.
type_until_suggested() {
  zs_mark
  zs_type "$1"
  zs_wait_output 'ello world' 5 || return 1
  zs_dump
}

test_autosuggestion_shown_in_insert_mode() {
  start_with_autosuggestions || return
  zs_reset '' 0 i
  type_until_suggested 'echo h' || return
  assert_eq "${zs_v[POSTDISPLAY]}" 'ello world'
}

test_autosuggestion_accepted_at_end_of_line() {
  start_with_autosuggestions || return
  zs_reset '' 0 i
  # Separate keys: zsh-autosuggestions doesn't fetch while keys are queued
  type_until_suggested 'echo h' || return
  zs_keys '<Right>'
  assert_eq "$zs_buffer" 'echo hello world' "<Right> accepts"
  zs_reset '' 0 i
  type_until_suggested 'echo h' || return
  zs_keys '<C-e>'
  assert_eq "$zs_buffer" 'echo hello world' "<C-e> accepts"
}

# An operator with f, t, F or T moves with zle's find widgets, which
# zsh-autosuggestions wraps: the wrapper looks the original widget up in
# $widgets, so zvm mustn't hide it behind a local of that name (#480)
test_operator_find_motions_with_autosuggestions() {
  start_with_autosuggestions || return
  zs_reset 'xecho foo bar' 0 n
  zs_keys 'df '
  assert_eq "$zs_buffer" 'foo bar' 'df<Space>'
  zs_reset 'xecho foo bar' 0 n
  zs_keys 'dt '
  assert_eq "$zs_buffer" ' foo bar' 'dt<Space>'
  zs_reset 'xecho foo bar' 0 n
  zs_keys 'cfoX<Esc>'
  assert_eq "$zs_buffer" 'X foo bar' 'cfo'
  zs_reset 'xecho foo bar' 12 n
  zs_keys 'dFo'
  assert_eq "$zs_buffer" 'xecho for' 'dFo'
  zs_reset 'xecho foo bar' 0 n
  zs_keys 'd2fo'
  assert_eq "$zs_buffer" 'o bar' 'd2fo'
}

# check_append_with_suggestion  -- A with a suggestion shown appends to
# what was typed: the suggestion stays, the cursor after the last
# character typed (#356)
check_append_with_suggestion() {
  zs_reset '' 0 i
  type_until_suggested 'echo h' || return
  # (Esc and A typed as people do: reading the state in between would
  # run a widget, which zsh-autosuggestions wraps)
  zs_send $'\e'
  zs_sleep 0.5
  zs_send A
  zs_sleep 0.5
  zs_dump
  assert_eq "$zs_buffer:$zs_cursor:$zs_mode" 'echo h:6:i' "A appends to what was typed"
  zs_keys 'X'
  assert_eq "$zs_buffer" 'echo hX'
}

test_append_at_end_of_line_with_autosuggestion() {
  start_with_autosuggestions || return
  check_append_with_suggestion
}

test_append_at_end_of_line_with_autosuggestion_loaded_first() {
  # zsh-autosuggestions loaded before zvm and not rebinding its widgets
  # by itself later: zvm has it wrap its own when it starts
  need_plugin $ZSH_AUTOSUGGESTIONS || return
  ZS_DUMP_VARS=(POSTDISPLAY)
  zs_start 'print -s "echo hello world"' 'ZSH_AUTOSUGGEST_MANUAL_REBIND=1' \
    "source ${(q)REPLY}/zsh-autosuggestions.zsh" || return
  check_append_with_suggestion
}

# zsh-autosuggestions loaded before zvm starts first and wraps the widgets
# there are then, missing zvm's: the suggestion stayed after ctrl-u (zvm's
# zvm_viins_undo) on the first line, or on every line when it doesn't
# rebind by itself (#258)
test_ctrl_u_clears_the_suggestion_with_autosuggestions_loaded_first() {
  need_plugin $ZSH_AUTOSUGGESTIONS || return
  ZS_DUMP_VARS=(POSTDISPLAY)
  zs_start 'print -s "echo hello world"' 'ZSH_AUTOSUGGEST_MANUAL_REBIND=1' \
    "source ${(q)REPLY}/zsh-autosuggestions.zsh" || return
  zs_reset '' 0 i
  type_until_suggested 'echo h' || return
  assert_eq "${zs_v[POSTDISPLAY]}" 'ello world' "suggested"
  zs_keys '<C-u>'
  assert_eq "$zs_buffer" '' "ctrl-u deletes the line"
  assert_eq "${zs_v[POSTDISPLAY]}" '' "and the suggestion"
  assert_eq "${(j:|:)zs_region_highlight}" '' "and its highlight"
}

test_normal_mode_edits_with_autosuggestions() {
  # zsh-autosuggestions wraps zle's builtin widgets; zvm must still treat
  # them as builtins (d, x... used to stop working on the NEX engine).
  # Whether the suggestion is cleared isn't checked: zsh-autosuggestions
  # keeps the old one while keys are queued, so that depends on timing.
  start_with_autosuggestions || return
  zs_reset '' 0 i
  zs_keys 'echo h'
  zs_keys '<Esc>dd'
  assert_eq "$zs_buffer" '' "dd deletes the line"
  zs_keys 'iecho h'
  zs_keys '<Esc>x'
  assert_eq "$zs_buffer" 'echo ' "x in normal mode"
}

# A prompt showing the mode, redrawn by zle-keymap-select the way
# starship and similar prompts do it
MODE_PROMPT='setopt prompt_subst
_zt_mode() { [[ $KEYMAP == vicmd ]] && print -rn -- NRM || print -rn -- INS }
PS1='\''$(_zt_mode)> '\''
zle-keymap-select() { zle reset-prompt }
zle -N zle-keymap-select'

# assert_prompt <keys> <mode>  -- send keys, then the prompt shows mode
assert_prompt() {
  zs_mark
  zs_send $1
  zs_wait_output "$2> " || zt_fail "the prompt did not show $2 after $(zt_show "$1") (mode $zs_mode)"
  zs_dump
}

check_mode_prompt() {
  zs_reset 'echo hi' 7 i
  assert_prompt $'\e' NRM
  assert_prompt i INS
  assert_prompt $'\e' NRM
  assert_prompt v NRM
  assert_prompt $'\e' NRM
  assert_prompt a INS
  # The change operator enters insert mode after its motion
  local keys
  for keys in cw cW ce cE ciw cc C 'c$' 'c^' vc; do
    assert_prompt $'\e' NRM
    assert_prompt $keys INS
  done
}

test_mode_prompt_hook_set_before_zvm() {
  zs_start "$MODE_PROMPT" || return
  check_mode_prompt
}

test_mode_prompt_hook_set_after_zvm() {
  # As starship does when its init runs after zvm's
  ZS_POST_SETUP=("$MODE_PROMPT")
  zs_start || return
  check_mode_prompt
}

test_no_global_parameters_created() {
  # zvm mustn't leave parameters behind in the user's shell (#173, #379):
  # WARN_CREATE_GLOBAL reports each one a function creates
  ZS_POST_SETUP=('exec 2>>$ZT_DIR/warnings')
  zs_start 'setopt warn_create_global' || return
  zs_reset 'echo "hi there" 12 true Monday' 0 i
  zs_keys '<Esc>0wcwfoo<Esc>vlyp0ds"ysiw)<C-a>u'
  zs_keys 'cs)]dawyiwviwUgg~~J.fht2;,<C-x>'
  zs_reset 'a b c' 0 i
  zs_keys '<Esc>rx2x$pRzz<Esc>Vdu'
  # (text objects, surrounds, %, line motions and visual-line commands)
  zs_reset $'f(a [b] "c" <i>d</i>)\nx  y' 4 n
  zs_keys '%%di[u2di(uva"yvitd<Esc>uviwS"uG_Vkyggd2ju'
  # (visual block mode)
  zs_reset $'abcd\nefgh\nijkl' 1 n
  zs_keys '<C-v>jlIX<Esc>u<C-v>2j$AY<Esc><C-v>jlyP<C-v>jlrZ<C-v>jd.'
  # (the command line of :)
  zs_reset 'a b' 0 n
  zs_keys ':s/a/c/g<CR>:%s/(b)/\1/<CR>:1<CR>vl:s/c/d/<CR>:r !echo x<CR>:<Up><CR>'
  zs_run 'true'
  local warnings=
  [[ -f $ZS_DIR/warnings ]] &&
    warnings=${(F)${(M)${(f)"$(<$ZS_DIR/warnings)"}:#*created globally*}}
  assert_eq "$warnings" '' "parameters created globally"
}

# The cursor shape follows the mode with zsh-autocomplete and
# zsh-autosuggestions loaded before zvm (#199: the cursors were lost in
# that order)
test_cursor_shapes_with_autocomplete_and_autosuggestions_loaded_first() {
  local complete suggest
  is-at-least 5.8 || { skip "zsh-autocomplete needs zsh 5.8"; return }
  need_plugin $ZSH_AUTOCOMPLETE || return; complete=$REPLY
  need_plugin $ZSH_AUTOSUGGESTIONS || return; suggest=$REPLY
  local ZS_TERM=xterm-256color
  ZS_DUMP_VARS=(loaded)
  # compinit -u: no question about group-writable directories (CI's)
  zs_start "zstyle ':autocomplete::compinit' arguments -u" \
    "source ${(q)complete}/zsh-autocomplete.plugin.zsh" \
    "source ${(q)suggest}/zsh-autosuggestions.zsh" || return
  zs_eval 'loaded=${+functions[_zsh_autosuggest_start]}${#${(Mk)functions:#.autocomplete:*}}'
  [[ ${zs_v[loaded]} == 1<1-> ]] ||
    zt_fail "both plugins should be loaded (loaded=${zs_v[loaded]})"
  zs_reset 'echo hi' 0 i
  zs_mark
  zs_keys '<Esc>'
  assert_eq "$zs_mode" n
  assert_contains "$ZS_OUT" $'\e[2 q' "block cursor in normal mode"
  zs_mark
  zs_keys 'i'
  assert_eq "$zs_mode" i
  assert_contains "$ZS_OUT" $'\e[6 q' "beam cursor in insert mode"
}

# fast-syntax-highlighting's bracket pair stays in region_highlight in
# normal mode: both the bracket under the cursor and its pair (#284; only
# the pair is seen because a block cursor covers the other)
test_fast_syntax_highlighting_keeps_both_brackets() {
  need_plugin $FAST_SYNTAX_HIGHLIGHTING || return
  zs_start "zvm_after_init_commands+=('source ${(q)REPLY}/fast-syntax-highlighting.plugin.zsh')" || return
  zs_reset '' 0 i
  zs_keys 'cat ({})'
  zs_keys '<Esc>'
  assert_eq "$zs_cursor" 7 "on the last )"
  local i
  for (( i = 0; i < 5; i++ )); do
    (( ${zs_region_highlight[(I)4 5 *]} && ${zs_region_highlight[(I)7 8 *]} )) && break
    zs_dump
  done
  (( ${zs_region_highlight[(I)4 5 *]} )) ||
    zt_fail "the ( paired with the cursor's ) isn't highlighted: $(zt_show "${(j: | :)zs_region_highlight}")"
  (( ${zs_region_highlight[(I)7 8 *]} )) ||
    zt_fail "the ) under the cursor isn't highlighted: $(zt_show "${(j: | :)zs_region_highlight}")"
}
