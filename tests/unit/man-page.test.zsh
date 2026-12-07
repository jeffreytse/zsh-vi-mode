# The command K looks up (zvm_man_page_command) and the patterns finding
# an option in a man page (zvm_man_page_patterns).

source $ZT_PLUGIN

# expect_command <buffer> <cursor> <command|subcommand|option|offset or none>
expect_command() {
  local BUFFER=$1
  local -a reply
  local got=none
  zvm_man_page_command $2 && got=${(j:|:)reply}
  assert_eq "$got" "$3" "${(qqqq)1} at $2"
}

test_simple_command() {
  expect_command 'ls -la' 0 'ls|||0'
  expect_command 'ls -la' 4 'ls||-la|1'
  expect_command 'ls -la' 5 'ls||-la|2'
  expect_command '/bin/ls -a' 8 'ls||-a|0'
  expect_command 'ls ' 3 'ls|||0'
  expect_command '' 0 none
}

test_subcommand() {
  expect_command 'git commit --amend' 0 'git|||0'
  expect_command 'git commit --amend' 5 'git|commit||0'
  expect_command 'git commit --amend' 13 'git|commit|--amend|2'
  # only a plain word
  expect_command 'ls >out -l' 9 'ls||-l|1'
  expect_command 'echo "a|b" -n' 13 'echo||-n|2'
}

test_separators() {
  expect_command 'cat f | grep -i x' 15 'grep||-i|2'
  expect_command 'cat f | grep -i x' 2 'cat|||0'
  expect_command 'a && b -c' 7 'b||-c|0'
  expect_command 'x; y -z' 6 'y||-z|1'
  expect_command $'ls\ngrep -r' 9 'grep||-r|1'
  expect_command 'ls;' 2 'ls|||0'
  expect_command '(cd x; make -k)' 13 'make||-k|1'
  expect_command '{ ls -a }' 6 'ls||-a|1'
}

test_substitutions() {
  expect_command 'echo $(ls -l)' 10 'ls||-l|0'
  expect_command 'echo $(ls -l) more' 16 'echo|||0'
  expect_command 'echo `ls -l`' 9 'ls||-l|0'
  expect_command 'diff <(sort -u a) b' 12 'sort||-u|0'
  expect_command 'echo "$(git log --oneline)"' 17 'git|log|--oneline|1'
  # not finished yet
  expect_command 'echo $(ls -a' 11 'ls||-a|1'
  # in single quotes: no substitution
  expect_command "echo '\$(ls -a)'" 10 'echo|||0'
}

test_reserved_words_and_modifiers() {
  expect_command 'if grep -q x; then' 8 'grep||-q|0'
  expect_command '! test -e f' 8 'test||-e|1'
  expect_command 'time ls -a' 8 'ls||-a|0'
  expect_command 'FOO=1 make -j4' 12 'make||-j4|1'
  expect_command 'noglob find . -name x' 15 'find||-name|1'
  expect_command 'sudo ls -l' 8 'ls||-l|0'
  expect_command 'sudo ls -l' 1 'sudo|||0'
  expect_command 'sudo -u root ls' 10 'sudo|||0'
  expect_command '[ -e x ]' 2 'test||-e|0'
}

PAGE='NAME
     ls - list directory contents

     -a, --all
             do not ignore entries starting with .
     -l      use a long listing format
     --color[=WHEN]
             color the output
     --slurp / -s:
             read all inputs
     --slurpfile name file:
             read a file
     -name pattern
             base of the file name'

# expect_found <option> <offset> <line found or none>
expect_found() {
  local -a reply
  local got=none line
  if zvm_man_page_patterns $1 $2 "$PAGE"; then
    for line in "${(@f)PAGE}"; do
      [[ $line =~ ${reply[1]} ]] && { got=${line##[[:space:]]#}; break }
    done
  fi
  assert_eq "$got" "$3" "$1 at $2"
}

test_option_forms() {
  setopt localoptions extendedglob
  expect_found -a 1 '-a, --all'
  expect_found --all 2 '-a, --all'
  expect_found -l 1 '-l      use a long listing format'
  expect_found --color=always 3 '--color[=WHEN]'
  expect_found -s 1 '--slurp / -s:'
  expect_found --slurp 2 '--slurp / -s:'
  expect_found --slurpfile 2 '--slurpfile name file:'
  expect_found -name 2 '-name pattern'
  expect_found -x 1 none
}

test_combined_short_options() {
  setopt localoptions extendedglob
  expect_found -la 1 '-l      use a long listing format'
  expect_found -la 2 '-a, --all'
  expect_found -la 0 '-l      use a long listing format'
}

test_only_option_characters() {
  local -a reply
  assert_false zvm_man_page_patterns "--a'\$(touch x)'" 2 "$PAGE"
  assert_false zvm_man_page_patterns '--a;b' 2 "$PAGE"
  assert_false zvm_man_page_patterns 'all' 0 "$PAGE"
}

test_vim_pattern() {
  local -a reply
  zvm_man_page_patterns -a 1 "$PAGE"
  # very magic, with the slashes of the search escaped
  assert_eq "${reply[2]}" "\\v${reply[1]//\//\\/}"
}
