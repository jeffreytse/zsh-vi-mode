# The files of the plugin are sourced, never run: none of the .zsh files
# kept in git is executable (a plugin manager's chmod +x on a checkout
# must not get into a commit)

test_no_zsh_file_is_executable() {
  (( ${+commands[git]} )) && [[ -d $ZT_ROOT/.git ]] || { skip "not a git checkout"; return; }
  local -a executable=(${${(M)${(f)"$(git -C $ZT_ROOT ls-files -s -- '*.zsh')"}:#100755 *}##*$'\t'})
  assert_eq "${(j: :)executable}" '' "executable in git"
}
