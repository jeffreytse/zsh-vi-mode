# Contributing to zsh-vi-mode

Thanks for helping! Bug reports, fixes and features are all welcome. If
you're not sure about a change, [open an issue](https://github.com/jeffreytse/zsh-vi-mode/issues/new)
first and we'll work it out together.

Everyone taking part is expected to follow our
[Code of Conduct](CODE_OF_CONDUCT.md). Please report security problems
privately as described in the [Security Policy](SECURITY.md), not in a
public issue.

## Getting started

zsh-vi-mode is a single Zsh file, `zsh-vi-mode.zsh`; there's nothing to
build. To try a change, start a fresh shell with your copy loaded:

```sh
zsh -df              # a clean zsh without your zshrc
source ./zsh-vi-mode.plugin.zsh
```

## Tests

Every change needs `make test` to pass. It only needs Zsh and takes about a
minute:

```sh
make test                         # everything, both readkey engines
make test ARGS="-k surround -v"   # only tests with "surround" in their name
```

The suite checks Vim behaviour against real Neovim, drives real interactive
shells for keys, highlighting, the clipboard and cursor shapes, and loads
zsh-syntax-highlighting and zsh-autosuggestions to check zsh-vi-mode works
with them. CI runs it on Ubuntu and macOS (current Zsh) and on Zsh 5.3.1
(the oldest version supported), 5.5.1, 5.7.1 and 5.8.1.

**Add a test with your change.** For a bug, write the test first and watch
it fail. Then fix the bug and watch the test pass. Where it goes:

| Change | Test |
|--------|------|
| A Vim motion, operator, text object, visual mode, surround... | a line in `tests/vim/*.cases`, then `make fixtures` (needs Neovim) |
| Keys, modes, highlighting, clipboard, hooks, options | a `test_*` function in `tests/behavior/` |
| Working with another plugin | `tests/behavior/interop.test.zsh` |
| A function you can call on its own | `tests/unit/` |

[tests/README.md](tests/README.md) explains how to write each kind.

If your change touches start-up (`zvm_init`, `zvm_define_widget`,
`zvm_bindkey`) or code that runs on every key, also run `make perf`: it
checks loading and key handling stay within their timing budgets.

## Things to keep in mind

- **Zsh 5.3 compatibility.** Avoid syntax newer than Zsh 5.3. CI catches
  most of it.
- **The public API is what people's zshrc and extensions rely on.** It is
  listed in the README's "Public API" section (the functions, the
  variables, the hooks and the documented `ZVM_*` options), and
  `tests/behavior/public-api.test.zsh` checks each item (with
  `api.test.zsh` and `hooks.test.zsh`). A change that breaks one needs a
  `!` commit (`feat!: ...`), released in a major version; removing one is
  deprecated first, with a warning, for at least one minor release. Add
  what you make public to that list and to the test.
- **Both readkey engines.** Behaviour tests run on both NEX and ZLE. If a
  change only applies to one, say so in the test.
- **Other plugins.** The functions run from `zvm_*_commands` can see the
  locals of the function that runs them, and zle hooks must return 0 so the
  other hooks still run. `tests/behavior/interop.test.zsh` covers both.
- **Raw bytes.** `zsh-vi-mode.zsh` contains a few literal control
  characters. Use an editor that keeps them as they are.
- **Documentation.** Update `README.md` when you add or change an option or
  a key binding.

## Pull requests

- One topic per pull request, with a clear title in the
  [Conventional Commits](https://www.conventionalcommits.org/) style, e.g.
  `fix: keep the cursor column after dd` or `feat: add gI`.
- Say what changed and why. Link the issue it fixes.
- Make sure `make test` passes. CI will check it again.

The title matters: pull requests are squash-merged, so it becomes the
commit message, and releases are made from those messages. A check on
each pull request makes sure it follows the format. Pick the type by what
users of the plugin get:

| Type | Use for | Release |
| --- | --- | --- |
| `feat` | a new feature | next minor version |
| `fix` | a bug fix | next patch version |
| `perf` | a speed-up | next patch version |
| `feat!` / `fix!` | a change that breaks existing configs | next minor version while below 1.0 |
| `docs`, `docs(site)` | the README, the website | none |
| `test`, `ci`, `refactor`, `chore` | everything else | none |

## Releasing

Releases are made by [release-please](https://github.com/googleapis/release-please),
only when a maintainer decides to release: nothing opens a release pull
request on its own. To start a release, run the workflow by hand
(Actions → release-please → Run workflow, or
`gh workflow run release-please.yml`). It opens, or updates, a pull request
titled `chore(master): release X.Y.Z` with:

- the next version, worked out from the `feat` and `fix` commits since the
  last release, or the one given in the workflow's **version** field (for
  example `1.0.0`; `gh workflow run release-please.yml -f version=1.0.0`),
  which adds an empty `chore: release X.Y.Z` commit with a `Release-As`
  footer to `master`;
- the new section of `CHANGELOG.md`, listing those commits;
- the bump of `ZVM_VERSION` in `zsh-vi-mode.zsh` (the line marked
  `x-release-please-version`).

To release, merge that pull request: the `vX.Y.Z` tag and the GitHub
release, with the changelog as its notes, are created right after. Don't
edit `CHANGELOG.md` or `ZVM_VERSION` by hand: release-please would
overwrite it.

The release notes keep the style of the earlier releases (see v0.12.0 and
v0.13.0): a `# 🚀 Release vX.Y.Z` title and an introduction; the
`✨ Features`, `🐛 Bug Fixes` and `⚡ Performance` sections with
`(#PR) (sha)` references; then `### 🔑 Highlights`, a line recommending
the upgrade, and the **Full Changelog** link. The workflow writes them in
this style (`.github/scripts/release_notes.py`) right after the release is
created. Then edit the release to polish them: rewrite the introduction
and the highlights, start fixes with "Fixed …", and group many fixes by
area. Only the GitHub release is edited; `CHANGELOG.md` keeps the
generated text.

To change the changelog line of a merged pull request, add this to that
pull request's description; the release pull request picks it up when the
workflow is next run by hand:

```text
BEGIN_COMMIT_OVERRIDE
fix: the corrected message
END_COMMIT_OVERRIDE
```

The packages follow the release on their own:

- **AUR** (`zsh-vi-mode`): the same workflow updates the PKGBUILD, builds
  the package to check it, and pushes. It needs the `AUR_SSH_PRIVATE_KEY`
  secret, the private half of an SSH key added to an AUR maintainer's
  account. If that step fails, fix the cause and re-run the failed job of
  that workflow run (Re-run failed jobs).
- **Homebrew** and **nixpkgs**: their bots notice the new tag and open the
  update themselves, usually within a day or two.
- **Guix** has no bot: send an update patch to Guix if it falls behind.

Release tarballs leave out the website and the release tooling (see
`.gitattributes`).
