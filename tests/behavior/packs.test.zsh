# The packs (packs/), turned on with ZVM_PACKS: argument (the ia and aa
# text objects), calc (g={motion} works out arithmetic), case (crs, crc,
# crk, cru convert names), exchange (cx{motion} swaps two texts), replace
# (gr{motion} replaces text with a register) and switch (Ctrl-A and
# Ctrl-X cycle words such as GET and POST); and how they are loaded

source $ZT_ROOT/tests/lib/session.zsh

PACKS=(argument calc case exchange replace switch)

setup_file() {
  ZS_DUMP_VARS=(out)
  zs_start "ZVM_PACKS=($PACKS)"
}
teardown_file() { zs_stop; }

test_they_load() {
  zs_run 'print -r -- "status=${(j:,:)${(@kv)ZVM_EXTENSION_STATUS}}"'
  local name
  for name in $PACKS; do
    assert_match "$ZS_OUT" "*status=*$name,ok*" "$name loads"
  done
}

# --- loading -------------------------------------------------------------

test_a_pack_added_later_loads_at_the_next_prompt() {
  ZS_DUMP_VARS=(out)
  zs_start || return
  zs_eval 'out=${+functions[zvm_calc_operator]}'
  assert_eq "${zs_v[out]}" 0 "no pack by default"
  zs_run 'ZVM_PACKS+=(calc)'
  zs_reset 'x 1+1' 2 n
  zs_keys 'g=iW'
  assert_eq "$zs_buffer" 'x 2' "loaded at the next prompt"
  zs_eval 'out=${ZVM_EXTENSION_SOURCES[calc]}'
  assert_eq "${zs_v[out]}" "${ZT_ROOT:A}/packs/calc/calc.plugin.zsh"
}

test_a_name_that_is_no_pack() {
  ZS_DUMP_VARS=(out)
  zs_start 'ZVM_PACKS=(nope calc)' || return
  assert_contains "$ZS_OUT" "no pack 'nope' (the packs are argument, calc," \
    "reported, with the packs there are"
  zs_eval 'out=${ZVM_EXTENSION_STATUS[nope]},${ZVM_EXTENSION_STATUS[calc]}'
  assert_eq "${zs_v[out]}" 'failed (no such pack),ok' "the others still load"
  zs_mark
  zs_run 'true'
  assert_not_contains "$ZS_OUT" "no pack" "reported once"
}

test_a_disabled_pack() {
  ZS_DUMP_VARS=(out)
  zs_start 'ZVM_PACKS=(calc)' 'ZVM_DISABLED_EXTENSIONS=(calc)' || return
  zs_eval 'out=${ZVM_EXTENSION_STATUS[calc]}'
  assert_eq "${zs_v[out]}" disabled
}

test_installed_without_its_packs() {
  local dir=$(mktemp -d "${TMPDIR:-/tmp}/zvm-packs.XXXXXX")
  cp $ZT_PLUGIN $dir/zsh-vi-mode.zsh
  ZT_PLUGIN=$dir/zsh-vi-mode.zsh zs_start 'ZVM_PACKS=(calc)'
  assert_contains "$ZS_OUT" \
    "no pack 'calc': this zsh-vi-mode was installed without its packs"
  zs_stop
  command rm -rf $dir
}

# --- argument ------------------------------------------------------------

test_argument_text_objects() {
  zs_reset $'echo "hello world" \'a b\' end' 8 n
  zs_keys 'cia"x"<Esc>'
  assert_eq "$zs_buffer" $'echo "x" \'a b\' end' 'cia: the whole quoted argument'
  zs_keys 'Wdaa'
  assert_eq "$zs_buffer" 'echo "x" end' 'daa: with the space after it'
  zs_keys '$daa'
  assert_eq "$zs_buffer" 'echo "x"' 'daa on the last one: with the space before it'
  zs_reset 'ls   -la' 3 n
  zs_keys 'yia'
  zs_eval 'out=$CUTBUFFER'
  assert_eq "${zs_v[out]}" '-la' 'on a space: the next argument'
  zs_reset 'echo foo bar' 5 n
  zs_keys 'diw'
  assert_eq "$zs_buffer" 'echo  bar' "the built-in iw still works"
}

# --- calc ----------------------------------------------------------------

test_calc_works_out_arithmetic() {
  zs_reset 'dd bs=1024*64 count=2' 6 n
  zs_keys 'g=iW'
  assert_eq "$zs_buffer" 'dd bs=65536 count=2' "only the expression"
  zs_reset 'sleep $((60*15)) && echo 7/2' 0 n
  zs_keys 'g=='
  assert_eq "$zs_buffer" 'sleep $((900)) && echo 3.5' "the line, with decimals"
  zs_reset 'a 1+1 b 2*3' 2 n
  zs_keys 'g=iWWW.'
  assert_eq "$zs_buffer" 'a 2 b 6' ". repeats it"
  zs_reset 'ls -la' 0 n
  zs_keys 'g=='
  assert_eq "$zs_buffer" 'ls -la' "nothing to work out"
}

# --- case ----------------------------------------------------------------

test_case_converts_names() {
  zs_reset 'export myApiKey=1' 8 n
  zs_keys 'cruiw'
  assert_eq "$zs_buffer" 'export MY_API_KEY=1' "cru"
  zs_keys 'crsiw'
  assert_eq "$zs_buffer" 'export my_api_key=1' "crs"
  zs_keys 'crciw'
  assert_eq "$zs_buffer" 'export myApiKey=1' "crc"
  zs_reset 'run --dry_run' 4 n
  zs_keys 'crkiW'
  assert_eq "$zs_buffer" 'run --dry-run' "crk keeps the dashes of an option"
  zs_reset 'a_b c_d' 0 n
  zs_keys 'crciww.'
  assert_eq "$zs_buffer" 'aB cD' ". repeats it"
}

# --- exchange ------------------------------------------------------------

test_exchange_two_words() {
  zs_reset 'cp foo bar' 3 n
  zs_keys 'cxiw'
  assert_eq "$zs_buffer" 'cp foo bar' "marked only"
  zs_keys 'wcxiw'
  assert_eq "$zs_buffer" 'cp bar foo' "swapped"
  zs_reset 'cp foo bar' 7 n
  zs_keys 'cxiwbcxiw'
  assert_eq "$zs_buffer" 'cp bar foo' "the other way round"
}

test_exchange_lines_and_clear() {
  zs_reset $'one\ntwo' 0 n
  zs_keys 'cxxjcxx'
  assert_eq "$zs_buffer" $'two\none' "cxx"
  zs_reset 'a b c' 0 n
  zs_keys 'cxiwcxcwcxiw'
  assert_eq "$zs_buffer" 'a b c' "cxc forgets the first"
  zs_keys 'wcxiw'
  assert_eq "$zs_buffer" 'a c b'
}

# --- replace -------------------------------------------------------------

test_replace_a_word_with_a_register() {
  zs_reset 'echo foo bar' 5 n
  zs_eval 'zvm_register_set a "X"'
  zs_keys '"agriw'
  assert_eq "$zs_buffer" 'echo X bar'
  zs_keys 'w.'
  assert_eq "$zs_buffer" 'echo X X' ". with the same register"
}

test_replace_keeps_the_register() {
  zs_reset 'echo foo bar' 0 n
  zs_keys 'yiwwgriw'
  assert_eq "$zs_buffer" 'echo echo bar'
  zs_keys 'wgriw'
  assert_eq "$zs_buffer" 'echo echo echo' "the text replaced didn't go into it"
}

test_replace_lines_and_selection() {
  zs_reset $'a\nb\nc' 0 n
  zs_eval 'zvm_register_set \" "new" line'
  zs_keys 'jgrr'
  assert_eq "$zs_buffer" $'a\nnew\nc' "grr"
  zs_reset 'abcdef' 1 n
  zs_eval 'zvm_register_set \" "X"'
  zs_keys 'vlgr'
  assert_eq "$zs_buffer" 'aXdef' "in visual mode"
}

# --- switch --------------------------------------------------------------

test_switch_cycles_words() {
  zs_reset 'curl -X GET api' 8 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'curl -X POST api' "Ctrl-A"
  zs_keys '<C-x><C-x>'
  assert_eq "$zs_buffer" 'curl -X DELETE api' "Ctrl-X goes round"
  zs_reset 'deploy --env dev' 13 n
  zs_keys '2<C-a>'
  assert_eq "$zs_buffer" 'deploy --env prod' "a count, in lowercase"
  zs_reset 'Debug' 0 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'Info' "a capital first is kept"
}

test_switch_switches_what_the_core_used_to() {
  zs_reset 'if true && x' 3 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'if false && x' "a boolean"
  zs_reset 'if true && x' 8 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'if true || x' "an operator"
  zs_reset 'Monday Jan' 0 n
  zs_keys '<C-a>w<C-x>'
  assert_eq "$zs_buffer" 'Tuesday Dec' "a weekday and a month"
  zs_reset 'true 5' 0 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'false 5' "the word before the number"
}

test_switch_groups_of_your_own() {
  zs_eval 'ZVM_SWITCH_GROUPS+=("red green blue")'
  zs_reset 'color red' 6 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'color green'
  zs_reset 'echo true' 5 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'echo false' "the built-in switches still work"
}

test_switch_groups_in_a_zshrc() {
  # (in .zshrc, before the pack is loaded: a group of yours, a longer one
  # of its own, and its y/n and t/f taken out once it is loaded)
  ZS_DUMP_VARS=(out)
  zs_start 'ZVM_PACKS=(switch)' \
    "ZVM_SWITCH_GROUPS+=('red green blue' 'dev test staging prod')" \
    "zvm_after_init_commands+=('ZVM_SWITCH_GROUPS=(\${ZVM_SWITCH_GROUPS:#(y n|t f)})')" ||
    return
  zs_reset 'color red' 6 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'color green' "a group of yours"
  zs_reset 'deploy dev' 7 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'deploy test' "yours comes first"
  zs_reset 'echo true y' 10 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'echo true y' "y/n taken out"
  zs_reset 'echo true y' 5 n
  zs_keys '<C-a>'
  assert_eq "$zs_buffer" 'echo false y' "the rest of its own"
}
