# Third-party code used by the tests (Vim plugins for the Neovim oracle,
# zsh plugins for the interop tests), cloned once into tests/.deps at a
# pinned commit.
#
#   zt_dep <kind> <owner/repo>@<commit>
#       clone github.com/<owner/repo> into tests/.deps/<kind>/<repo>, check
#       out <commit>, and set REPLY to its path. Fails when offline.

typeset -g ZT_DEPS=${ZT_DEPS:-${${(%):-%x}:A:h:h}/.deps}

zt_dep() {
  local kind=$1 repo=${2%%@*} rev=${2#*@}
  local dir=$ZT_DEPS/$kind/${repo:t}
  REPLY=
  (( ${+commands[git]} )) || return 1
  mkdir -p ${dir:h}
  # Test files run in parallel and may want the same repository: take a
  # lock (mkdir is atomic) while cloning or checking out
  local lock=$dir.lock i
  for (( i = 0; i < 600; i++ )); do
    mkdir $lock 2>/dev/null && break
    sleep 0.1
  done
  (( i < 600 )) || return 1
  {
    if [[ ! -d $dir/.git ]]; then
      command rm -rf -- $dir
      GIT_TERMINAL_PROMPT=0 git clone -q "https://github.com/$repo" $dir 2>/dev/null ||
        { command rm -rf -- $dir; return 1 }
    fi
    if [[ $(git -C $dir rev-parse HEAD 2>/dev/null) != $rev* ]]; then
      git -C $dir fetch -q origin 2>/dev/null
      git -C $dir checkout -q $rev 2>/dev/null || return 1
    fi
  } always {
    rmdir $lock 2>/dev/null
  }
  REPLY=${dir:A}
}

#   zt_nvim
#       set REPLY to the Neovim the Vim behaviour fixtures are generated
#       with: $ZT_NVIM if set, else the release pinned in
#       tests/vim/nvim.lock, downloaded once into tests/.deps/nvim/<version>
#       and checked against its SHA-256 sum. Fails when offline or on a
#       platform the lock has no build for.
zt_nvim() {
  setopt localoptions extendedglob
  REPLY=
  if [[ -n $ZT_NVIM ]]; then
    REPLY=$ZT_NVIM
    return 0
  fi
  local lock_file=${${(%):-%x}:A:h:h}/vim/nvim.lock
  local -a lines=(${(f)"$(<$lock_file)"})
  local version=${${(M)lines:#version *}#version }
  local os arch
  case $OSTYPE in
    darwin*) os=macos;;
    linux*)  os=linux;;
    *) print -u2 "zt_nvim: no pinned Neovim for $OSTYPE; set ZT_NVIM"; return 1;;
  esac
  case $(uname -m) in
    arm64|aarch64) arch=arm64;;
    x86_64|amd64)  arch=x86_64;;
    *) print -u2 "zt_nvim: no pinned Neovim for $(uname -m); set ZT_NVIM"; return 1;;
  esac
  local asset=nvim-$os-$arch.tar.gz
  local sum=${${(M)lines:#[0-9a-f]## ##$asset}%% *}
  [[ -n $version && -n $sum ]] || { print -u2 "zt_nvim: $asset not in ${lock_file:t}"; return 1 }
  local dir=$ZT_DEPS/nvim/$version
  local bin=$dir/nvim-$os-$arch/bin/nvim
  if [[ ! -x $bin ]]; then
    mkdir -p $dir
    local lock=$dir.lock i
    for (( i = 0; i < 600; i++ )); do
      mkdir $lock 2>/dev/null && break
      sleep 0.1
    done
    (( i < 600 )) || return 1
    {
      if [[ ! -x $bin ]]; then
        local tgz=$dir/$asset
        curl -fsSL -o $tgz \
          "https://github.com/neovim/neovim/releases/download/$version/$asset" ||
          { print -u2 "zt_nvim: cannot download $asset"; command rm -f $tgz; return 1 }
        local got
        if (( ${+commands[sha256sum]} )); then
          got=${$(sha256sum $tgz)[1]}
        else
          got=${$(shasum -a 256 $tgz)[1]}
        fi
        if [[ $got != $sum ]]; then
          print -u2 "zt_nvim: SHA-256 mismatch for $asset"
          command rm -f $tgz
          return 1
        fi
        tar -xzf $tgz -C $dir && command rm -f $tgz || return 1
      fi
    } always {
      rmdir $lock 2>/dev/null
    }
  fi
  [[ -x $bin ]] && REPLY=$bin
}
