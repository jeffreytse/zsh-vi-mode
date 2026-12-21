# The calc pack's expressions: zvm_calc_eval works out numbers, operators
# and math functions with zsh's arithmetic, and nothing else, and leaves
# the rest to qalc or numbat when they are installed.

source $ZT_PLUGIN
source $ZT_ROOT/packs/calc/calc.plugin.zsh

# expect_calc <expression> <value>   (value ERR: the reason it fails)
expect_calc() {
  local REPLY= got
  if zvm_calc_eval "$1"; then
    got=$REPLY
  else
    got="ERR: $ZVM_CALC_ERROR"
  fi
  assert_eq "$got" "$2" "= $1"
}

setup() {
  ZVM_CALC_ENGINE=zsh ZVM_CALC_LAST=
}

test_arithmetic() {
  expect_calc '2*(3+4)' 14
  expect_calc '1 - 2' -1
  expect_calc '-5 * 2' -10
  expect_calc '2^10' 1024
  expect_calc '7 % 2' 1
  expect_calc '1<<4' 16
}

test_decimals_with_a_division_a_point_or_a_function() {
  expect_calc '7/2' 3.5
  expect_calc '1_000_000 / 7' 142857.142857143
  expect_calc '0.1+0.2' 0.3
  expect_calc '1e3' 1000
  expect_calc 'sqrt(2)^10' 32
  expect_calc 'floor(7/2)' 3
  expect_calc 'pi*2' 6.28318530717959
  expect_calc '2 * e' 5.43656365691809
}

test_percentages() {
  expect_calc '200 + 10%' 220
  expect_calc '80 - 25%' 60
  expect_calc '15% of 80' 12
  expect_calc '50%' 0.5
}

test_bases() {
  expect_calc '0x1f + 0b11' 34
  expect_calc '[#16] 255' '16#FF'
  expect_calc '[##16] 255' FF
  expect_calc '[#_] 1234567' 1_234_567
}

test_the_last_result() {
  expect_calc '_' 'ERR: no last result yet'
  ZVM_CALC_LAST=14
  expect_calc '_ / 4' 3.5
  expect_calc 'ans*2' 28
  ZVM_CALC_LAST='16#FF'
  expect_calc '_+1' 256
  ZVM_CALC_LAST='3 mi'
  expect_calc '_+1' "ERR: the last result isn't a number: 3 mi"
}

test_going_on_from_the_last_result() {
  local REPLY
  zvm_calc_continue '*2'
  assert_eq "$REPLY" '*2' "no last result: as it is"
  ZVM_CALC_LAST=14
  zvm_calc_continue '*2'
  assert_eq "$REPLY" '_ *2' "an operator first"
  zvm_calc_continue '-2'
  assert_eq "$REPLY" '-2' "a minus is a negative number"
}

test_errors() {
  # (zsh's own error, or a result that isn't a number: by the zsh build)
  local REPLY= expr= msg=
  for expr msg in '1/0' '(not a finite number: inf|division by zero)' \
    'log(0)' '(not a finite number: -inf|argument to log out of range)'; do
    ZVM_CALC_ERROR=
    if zvm_calc_eval "$expr"; then
      assert_eq "$REPLY" 'an error' "= $expr"
    else
      assert_true eval "[[ \$ZVM_CALC_ERROR == $msg ]]"
    fi
  done
  expect_calc '2+' 'ERR: operand expected at end of string'
  expect_calc 'foo(2)' 'ERR: unknown name: foo'
  expect_calc 'sqrt' 'ERR: unknown name: sqrt'
  expect_calc '' 'ERR: nothing to work out'
}

test_nothing_else_runs() {
  local marker=$ZT_TMPDIR/calc-ran
  [[ -n $ZT_TMPDIR ]] || marker=${TMPDIR:-/tmp}/zvm-calc-ran-$$
  rm -f $marker
  local expr
  for expr in "\$(touch $marker)" "\`touch $marker\`" "a[\$(touch $marker)]" \
    "x" "PATH" "1;touch $marker" "HOME" "sqrt (x)" "1 && touch $marker"; do
    zvm_calc_eval "$expr" && print -r -- "worked out: $expr"
  done
  assert_false test -e $marker
}

# fake_engines <dir> <names...>  -- fake calculators, alone on PATH: each
# writes its arguments to <dir>/<name>.args and prints <dir>/<name>.out
fake_engines() {
  local dir=$1 name
  shift
  mkdir -p $dir
  for name; do
    print -r -- '#!/bin/sh
for a; do printf "[%s]" "$a"; done > "'$dir/$name'.args"
cat "'$dir/$name'.out"
exit $(cat "'$dir/$name'.ret" 2>/dev/null || echo 0)' > $dir/$name
    chmod +x $dir/$name
  done
  path=($dir /usr/bin /bin)
  rehash
}

test_a_calculator_for_the_rest() {
  local dir=${TMPDIR:-/tmp}/zvm-calc-bin-$$ REPLY
  local -a path_=($path)
  fake_engines $dir qalc
  print -r -- '3.10686 mi' > $dir/qalc.out
  ZVM_CALC_ENGINE=auto
  expect_calc '2+3' 5
  assert_false test -e $dir/qalc.args
  expect_calc '5 km to mi' '3.10686 mi'
  assert_eq "$(<$dir/qalc.args)" '[-t][ 5 km to mi]' "the expression in one argument"
  zvm_calc_eval '5 km to mi' zsh
  assert_eq "$ZVM_CALC_ERROR" 'unknown name: km' "zsh only: no program"
  ZVM_CALC_LAST='50 kN'
  print -r -- '0.508 kW·h' > $dir/qalc.out
  expect_calc '_ * 120ft to kWh' '0.508 kW·h'
  assert_eq "$(<$dir/qalc.args)" '[-t][ (50 kN) * 120ft to kWh]' "_ is the last result"
  print -r -- '−2' > $dir/qalc.out
  expect_calc 'x-3' -2
  ZVM_CALC_ENGINE=zsh
  expect_calc '5 km to mi' 'ERR: unknown name: km'
  ZVM_CALC_ENGINE=numbat
  expect_calc '5 km to mi' "ERR: numbat isn't installed"
  path=($path_)
  rm -rf $dir
}

test_numbat_first_and_its_pretty_output() {
  local dir=${TMPDIR:-/tmp}/zvm-calc-bin-$$ REPLY
  local -a path_=($path)
  fake_engines $dir qalc numbat
  print -r -- $'\n  5 tonne × 10 metre / second²\n\n    = 50 ton·m/s²    [Force]\n' > $dir/numbat.out
  ZVM_CALC_ENGINE=auto
  zvm_calc_eval '5 tons * 10m/s^2' pretty
  assert_eq "$REPLY" '50 ton·m/s²' "the value alone"
  assert_contains "$ZVM_CALC_DISPLAY" '5 tonne × 10 metre / second²' "as numbat read it"
  assert_contains "$ZVM_CALC_DISPLAY" '[Force]' "and its dimension"
  assert_eq "$(<$dir/numbat.args)" '[--pretty-print=always][-e][ 5 tons * 10m/s^2]'
  assert_false test -e $dir/qalc.args
  print -r -- '50 ton·m/s²' > $dir/numbat.out
  expect_calc '5 tons * 10m/s^2' '50 ton·m/s²'
  assert_eq "$(<$dir/numbat.args)" '[-e][ 5 tons * 10m/s^2]' "no pretty: the value"
  print -r -- $'error: while type checking\n  ┌─ <input:1>:1:2\n  │\n1 │  foo bar\n  │  ^^^ unknown identifier\n\nInterpreter stopped' > $dir/numbat.out
  print 1 > $dir/numbat.ret
  zvm_calc_eval 'foo bar' pretty
  assert_eq "$ZVM_CALC_ERROR" 'unknown identifier' "numbat's message, not zsh's"
  assert_contains "$ZVM_CALC_DISPLAY" '^^^ unknown identifier' "all of it on Enter"
  assert_not_contains "$ZVM_CALC_DISPLAY" 'Interpreter stopped'
  path=($path_)
  rm -rf $dir
}

test_with_numbat_installed() {
  (( ${+commands[numbat]} )) || { skip "numbat isn't installed"; return; }
  local REPLY
  ZVM_CALC_ENGINE=numbat
  expect_calc '5 tons * 10m/s^2' '50 ton·m/s²'
  ZVM_CALC_LAST='50 ton·m/s²'
  expect_calc '_ * 120ft -> kWh' '0.508 kWh'
  expect_calc '2 * (pi + 3^1.5)' 16.6755
  zvm_calc_eval '5 tons * 10m/s^2' pretty
  assert_contains "$ZVM_CALC_DISPLAY" '[Force]'
}
