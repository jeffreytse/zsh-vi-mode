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
