# Changelog

## [0.14.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.13.0...v0.14.0) (2026-12-12)


### ✨ Features

* let users define their own : commands ([#462](https://github.com/jeffreytse/zsh-vi-mode/issues/462)) ([1158444](https://github.com/jeffreytse/zsh-vi-mode/commit/1158444e2fddc1d09d09b446b1df6b1a6128c585))
* load extensions with a lifecycle, and show who defined what ([#464](https://github.com/jeffreytse/zsh-vi-mode/issues/464)) ([43c2615](https://github.com/jeffreytse/zsh-vi-mode/commit/43c26158478439352b2a78defe0a738a80f1da44))

## [0.13.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.12.0...v0.13.0) (2026-12-11)


### Features

* add a command line on : (:w, :r, :s, ranges), as Vim's Ex commands ([#449](https://github.com/jeffreytse/zsh-vi-mode/issues/449)) ([eb9f4bf](https://github.com/jeffreytse/zsh-vi-mode/commit/eb9f4bf2b9c83d8f8dc51989cf2c207a44cb82b7))
* add gj and gk to move by screen rows ([#431](https://github.com/jeffreytse/zsh-vi-mode/issues/431)) ([ee0d0ba](https://github.com/jeffreytse/zsh-vi-mode/commit/ee0d0ba149655080e326421aa009fbba1c5f08c8))
* add OSC 52 clipboard copy support ([#349](https://github.com/jeffreytse/zsh-vi-mode/issues/349)) ([ffe2f90](https://github.com/jeffreytse/zsh-vi-mode/commit/ffe2f90af691bf3b516fafc22c1e3d8e1454f449))
* add registers ([#421](https://github.com/jeffreytse/zsh-vi-mode/issues/421)) ([3f81c99](https://github.com/jeffreytse/zsh-vi-mode/commit/3f81c993a7b3d44aa289205f65fe040ccbec0812))
* add support for wayclip ([#339](https://github.com/jeffreytse/zsh-vi-mode/issues/339)) ([839361d](https://github.com/jeffreytse/zsh-vi-mode/commit/839361daeaa86fe42e7788bf3cab967345ef9ca6))
* add the numbered registers and the small delete register ([#425](https://github.com/jeffreytse/zsh-vi-mode/issues/425)) ([3bfe154](https://github.com/jeffreytse/zsh-vi-mode/commit/3bfe1549629040686fcb577e6844b7cfefa973ef))
* add visual block mode (ctrl-v) with multi-line insert ([#443](https://github.com/jeffreytse/zsh-vi-mode/issues/443)) ([27f9ef7](https://github.com/jeffreytse/zsh-vi-mode/commit/27f9ef78126f4ea5076e069bca62995b7c192bcb))
* bind ctrl-x . to insert-last-word in viins mode ([#361](https://github.com/jeffreytse/zsh-vi-mode/issues/361)) ([c779397](https://github.com/jeffreytse/zsh-vi-mode/commit/c779397b615d84c6344bac833f37d71c4b5e4160))
* detect clipboard backends in the same order as Neovim ([#373](https://github.com/jeffreytse/zsh-vi-mode/issues/373)) ([aa98da6](https://github.com/jeffreytse/zsh-vi-mode/commit/aa98da6dcc3c57f03fb04e7905927a55ebd1ead0))
* give c, d and y every motion, with Vim's range rules ([#412](https://github.com/jeffreytse/zsh-vi-mode/issues/412)) ([56415b2](https://github.com/jeffreytse/zsh-vi-mode/commit/56415b226da40450dad0c7fe71c1a6648c806f24))
* give g~, gu and gU every motion and text object ([#413](https://github.com/jeffreytse/zsh-vi-mode/issues/413)) ([4558891](https://github.com/jeffreytse/zsh-vi-mode/commit/4558891be2e7c24542348e79ec844b7a05446b9c))
* give the vv temporary file a .zsh suffix ([#376](https://github.com/jeffreytse/zsh-vi-mode/issues/376)) ([fdf5aed](https://github.com/jeffreytse/zsh-vi-mode/commit/fdf5aed7b7773e23aa89952fbc97cc56791583f2))
* highlight put text until the next change, like native vi ([#372](https://github.com/jeffreytse/zsh-vi-mode/issues/372)) ([481c707](https://github.com/jeffreytse/zsh-vi-mode/commit/481c7072ba155d4f930b6bf32a62c887c3924de7))
* open the man page of the command under the cursor with K ([#432](https://github.com/jeffreytse/zsh-vi-mode/issues/432)) ([ad4517f](https://github.com/jeffreytse/zsh-vi-mode/commit/ad4517f11735c3a5aa9beab4131d97a5b7b2eb1b))
* repeat changes by typing their keys again ([#416](https://github.com/jeffreytse/zsh-vi-mode/issues/416)) ([3289bab](https://github.com/jeffreytse/zsh-vi-mode/commit/3289babd2310b4fee265d7cb49cf13245ca7c5f4))
* report the configuration too in zvm_system_report ([#441](https://github.com/jeffreytse/zsh-vi-mode/issues/441)) ([9fc5b42](https://github.com/jeffreytse/zsh-vi-mode/commit/9fc5b42b19e62eccfd340b39c2c3d8f0b7fbb6f0))
* search as a motion, paragraph objects and counted words for operators ([#415](https://github.com/jeffreytse/zsh-vi-mode/issues/415)) ([6f24bc0](https://github.com/jeffreytse/zsh-vi-mode/commit/6f24bc0db840a790b9a0ca68fc091c7f50c35538))
* shift lines with &gt; and &lt; the way Vim does ([#414](https://github.com/jeffreytse/zsh-vi-mode/issues/414)) ([fe5759d](https://github.com/jeffreytse/zsh-vi-mode/commit/fe5759de790901f6b27815f6ede172d8072e7b26))
* turn highlighting off with ZVM_VI_HIGHLIGHT_ENABLED ([#437](https://github.com/jeffreytse/zsh-vi-mode/issues/437)) ([e8c3831](https://github.com/jeffreytse/zsh-vi-mode/commit/e8c3831e7d2cc180216c04bef26e1275de9329a5))
* update README.md ([91cafe4](https://github.com/jeffreytse/zsh-vi-mode/commit/91cafe4a09b6670cb8e761aa413e5f7b9e00816f))


### Bug Fixes

* `A` doesn't work as expected in multiline text ([#324](https://github.com/jeffreytse/zsh-vi-mode/issues/324)) ([73dc70e](https://github.com/jeffreytse/zsh-vi-mode/commit/73dc70e1e35347adaa4dde65a548eee9d7bf48d7))
* `ZVM_VI_INSERT_MODE_LEGACY_UNDO` doesn't work as expected ([c3ea272](https://github.com/jeffreytse/zsh-vi-mode/commit/c3ea2722d3b99b20d4d0383b7922f384489b7c8d))
* always return 0 from zle hook functions ([#365](https://github.com/jeffreytse/zsh-vi-mode/issues/365)) ([ef8aacd](https://github.com/jeffreytse/zsh-vi-mode/commit/ef8aacd6ba246e3201ea4feaf55f5aee2ddb1547))
* append at the end of the line with a count on A ([#429](https://github.com/jeffreytse/zsh-vi-mode/issues/429)) ([d428396](https://github.com/jeffreytse/zsh-vi-mode/commit/d428396b5670b3c2ad6036907c1e32a64558b41f))
* bind Home/End for more terminals ([#378](https://github.com/jeffreytse/zsh-vi-mode/issues/378)) ([10abd38](https://github.com/jeffreytse/zsh-vi-mode/commit/10abd387407f721067b7f6cfb0f67cf0c5855b32))
* correct counts for `l` motion and repeat ([#366](https://github.com/jeffreytse/zsh-vi-mode/issues/366)) ([76b06b5](https://github.com/jeffreytse/zsh-vi-mode/commit/76b06b5fa5098e0efa075c87f2ef57da41ba52e9))
* counted text objects and explicit leading counts in operators ([#360](https://github.com/jeffreytse/zsh-vi-mode/issues/360)) ([37a6b25](https://github.com/jeffreytse/zsh-vi-mode/commit/37a6b252e58f6faa3c55458793e3984b4817ba0e))
* detect only installed programs as clipboard tools ([#427](https://github.com/jeffreytse/zsh-vi-mode/issues/427)) ([67a4317](https://github.com/jeffreytse/zsh-vi-mode/commit/67a4317909c6fa0443b7f5c70e0d72c84b39709f))
* don't search $PATH for the config function and hooks at startup ([#451](https://github.com/jeffreytse/zsh-vi-mode/issues/451)) ([4759796](https://github.com/jeffreytse/zsh-vi-mode/commit/47597967043a0fa61c25b7544e1e0060e63122d7))
* find multi-key bindings when EXTENDED_GLOB is set ([#428](https://github.com/jeffreytse/zsh-vi-mode/issues/428)) ([cd71f6c](https://github.com/jeffreytse/zsh-vi-mode/commit/cd71f6c61f38347874b886f5dea57acfc2e80934))
* ignore user aliases and functions when reloading vv buffer ([#374](https://github.com/jeffreytse/zsh-vi-mode/issues/374)) ([8388e24](https://github.com/jeffreytse/zsh-vi-mode/commit/8388e247b14af45f77d476d50025913a83fe50df))
* join add-zle-hook-widget instead of wrapping ([#364](https://github.com/jeffreytse/zsh-vi-mode/issues/364)) ([47625bf](https://github.com/jeffreytse/zsh-vi-mode/commit/47625bf838080420fb0ae2797faea8659622875f))
* keep a clipboard command set alone, and send OSC 52 on one line ([#436](https://github.com/jeffreytse/zsh-vi-mode/issues/436)) ([3a00ee7](https://github.com/jeffreytse/zsh-vi-mode/commit/3a00ee71890c7c3f6a3069b9ffbb1b9ff1a81436))
* keep a multi-line prompt in place when changing a surround (cs) ([#450](https://github.com/jeffreytse/zsh-vi-mode/issues/450)) ([7c206c0](https://github.com/jeffreytse/zsh-vi-mode/commit/7c206c03923cbc3615c03dd7071afaf04fd5a34e))
* keep keys working with a user's no_case_match ([#442](https://github.com/jeffreytse/zsh-vi-mode/issues/442)) ([b228e95](https://github.com/jeffreytse/zsh-vi-mode/commit/b228e9566eaae3767519b014d85cba8afbd4b411))
* keep the cursor at the end of the typed text on A with an autosuggestion ([#434](https://github.com/jeffreytse/zsh-vi-mode/issues/434)) ([63d7137](https://github.com/jeffreytse/zsh-vi-mode/commit/63d71379291bc884d29cffff39a9d320f232d82b))
* keep the key bindings of other plugins and the .zshrc ([#453](https://github.com/jeffreytse/zsh-vi-mode/issues/453)) ([3eef8da](https://github.com/jeffreytse/zsh-vi-mode/commit/3eef8da6f302e611c0b1dccee4c043a6448ea765))
* keep visual selection highlight with highlighting plugins ([#369](https://github.com/jeffreytse/zsh-vi-mode/issues/369)) ([6909598](https://github.com/jeffreytse/zsh-vi-mode/commit/6909598765aaeda1972708a01d305c7fc5bcb69a))
* make the cursor color regex portable ([#375](https://github.com/jeffreytse/zsh-vi-mode/issues/375)) ([d1d04c9](https://github.com/jeffreytse/zsh-vi-mode/commit/d1d04c9c3a5997ce3a47e79813ef966d52de6abe))
* open line below from first column ([#355](https://github.com/jeffreytse/zsh-vi-mode/issues/355)) ([d297a6d](https://github.com/jeffreytse/zsh-vi-mode/commit/d297a6d8a1737085be7e901ab4c3cb705d79cca4)), closes [#354](https://github.com/jeffreytse/zsh-vi-mode/issues/354)
* parse the plugin with alias expansion off ([#430](https://github.com/jeffreytse/zsh-vi-mode/issues/430)) ([244b184](https://github.com/jeffreytse/zsh-vi-mode/commit/244b18496105835e32374c7125b8b9c4d0a58b1f))
* pass cursor style through GNU screen ([#377](https://github.com/jeffreytse/zsh-vi-mode/issues/377)) ([deea061](https://github.com/jeffreytse/zsh-vi-mode/commit/deea061246c8198cded254c36349f6886a426e30))
* paste the whole text with bracketed paste on NEX when it arrives slowly ([#435](https://github.com/jeffreytse/zsh-vi-mode/issues/435)) ([951dc59](https://github.com/jeffreytse/zsh-vi-mode/commit/951dc593ad81d2ebce81b8652d3470f75e98566b))
* paste through a bracketed-paste that calls .$WIDGET on NEX ([#448](https://github.com/jeffreytse/zsh-vi-mode/issues/448)) ([6262fc7](https://github.com/jeffreytse/zsh-vi-mode/commit/6262fc7da7b8c4c268a9455221172acb7f95b267))
* put the cursor at the start of the change on undo and redo ([#423](https://github.com/jeffreytse/zsh-vi-mode/issues/423)) ([fc0419f](https://github.com/jeffreytse/zsh-vi-mode/commit/fc0419f8dc20b4e722cc7fa8cf4405ec5b12543d))
* redraw the prompt on every way into insert and normal mode ([#393](https://github.com/jeffreytse/zsh-vi-mode/issues/393)) ([c611768](https://github.com/jeffreytse/zsh-vi-mode/commit/c61176854fe12853a18ee0a60e22a3933312ed4a))
* remove visual ys surround binding that delays y ([#342](https://github.com/jeffreytse/zsh-vi-mode/issues/342)) ([f09ba6c](https://github.com/jeffreytse/zsh-vi-mode/commit/f09ba6c096d71a27ef4b8001cd73ed6cc157426b))
* resolve caret-notation prefixes and never delay a lone ESC ([#368](https://github.com/jeffreytse/zsh-vi-mode/issues/368)) ([304afc1](https://github.com/jeffreytse/zsh-vi-mode/commit/304afc182d275e4af7e52d401e11c98fd49c0699)), closes [#367](https://github.com/jeffreytse/zsh-vi-mode/issues/367)
* run a key's own binding when it also starts a longer one on NEX ([#400](https://github.com/jeffreytse/zsh-vi-mode/issues/400)) ([8935c9e](https://github.com/jeffreytse/zsh-vi-mode/commit/8935c9e069e8b3a00a9cee0f8c3b374ca47c5c0d)), closes [#261](https://github.com/jeffreytse/zsh-vi-mode/issues/261)
* run a longer binding on NEX only once all its keys are typed ([#407](https://github.com/jeffreytse/zsh-vi-mode/issues/407)) ([ff84073](https://github.com/jeffreytse/zsh-vi-mode/commit/ff8407310ed0ad9f31c13cbabf26aeeb11063ac1))
* run a non-ASCII key's own binding when it starts a longer one on NEX ([#403](https://github.com/jeffreytse/zsh-vi-mode/issues/403)) ([ac1a472](https://github.com/jeffreytse/zsh-vi-mode/commit/ac1a4724d6abef68de784d0bcee16b2fa9afdc71))
* run a space or backslash binding that starts a longer one on NEX ([#401](https://github.com/jeffreytse/zsh-vi-mode/issues/401)) ([7a9670a](https://github.com/jeffreytse/zsh-vi-mode/commit/7a9670a121e29fd7253fa36f3c5fbd26a635e9a4))
* run Esc Esc bindings (e.g. the sudo plugin) with the NEX engine ([#446](https://github.com/jeffreytse/zsh-vi-mode/issues/446)) ([580cfcc](https://github.com/jeffreytse/zsh-vi-mode/commit/580cfcc9e4269c31e3c65bede032c87c405eeb65))
* show the right mode in a custom vi mode indicator on each new line ([#394](https://github.com/jeffreytse/zsh-vi-mode/issues/394)) ([5664516](https://github.com/jeffreytse/zsh-vi-mode/commit/5664516650d903ee4fde0a54d4c5e09c76a3a9e1))
* stop leaking global parameters from zvm_init and newer helpers ([#405](https://github.com/jeffreytse/zsh-vi-mode/issues/405)) ([c7c33aa](https://github.com/jeffreytse/zsh-vi-mode/commit/c7c33aaf4414daedb9abd6761817e60c1df1f408))
* stop leaking implicit global parameters ([#379](https://github.com/jeffreytse/zsh-vi-mode/issues/379)) ([1b52d5e](https://github.com/jeffreytse/zsh-vi-mode/commit/1b52d5ee1043d2cbb924d6a4411c15a012ce9eb8))
* stop mode switches eating lines and swallowing reset-prompt ([#371](https://github.com/jeffreytse/zsh-vi-mode/issues/371)) ([f93d294](https://github.com/jeffreytse/zsh-vi-mode/commit/f93d294fbdacb62356a5d7444dad4901509ad31a))
* stop the NEX engine dropping keys that start an unfinished binding ([#396](https://github.com/jeffreytse/zsh-vi-mode/issues/396)) ([a08cae0](https://github.com/jeffreytse/zsh-vi-mode/commit/a08cae059e5420e8698de52beec65740ddceaa84)), closes [#260](https://github.com/jeffreytse/zsh-vi-mode/issues/260) [#262](https://github.com/jeffreytse/zsh-vi-mode/issues/262)
* stop visual selection flicker with highlighting plugins ([#370](https://github.com/jeffreytse/zsh-vi-mode/issues/370)) ([8195b53](https://github.com/jeffreytse/zsh-vi-mode/commit/8195b536d9279b980c21e10160e8c25cb268951a))
* sync system clipboard for surround text objects ([#363](https://github.com/jeffreytse/zsh-vi-mode/issues/363)) ([4a145e2](https://github.com/jeffreytse/zsh-vi-mode/commit/4a145e259f29d0f62690f48a3621e738653c49b6))
* take back the vi keymap and zle hooks when the .zshrc is sourced again ([#452](https://github.com/jeffreytse/zsh-vi-mode/issues/452)) ([1550e05](https://github.com/jeffreytse/zsh-vi-mode/commit/1550e05e833e5fdfb616eb61d42faf050946fb4a))
* undo the copies of a counted insert with the insert ([#424](https://github.com/jeffreytse/zsh-vi-mode/issues/424)) ([3cc76f8](https://github.com/jeffreytse/zsh-vi-mode/commit/3cc76f8ef54fe8fee4418c182efd25f58f9a14fe))
* use operator pending mode bindings with the c, d and y operators ([#398](https://github.com/jeffreytse/zsh-vi-mode/issues/398)) ([95dbf4b](https://github.com/jeffreytse/zsh-vi-mode/commit/95dbf4b90f0af8933c210267db1bea348b54cfc3))
* use the keymap and state of zsh's replace mode in replace mode ([#433](https://github.com/jeffreytse/zsh-vi-mode/issues/433)) ([e355cb9](https://github.com/jeffreytse/zsh-vi-mode/commit/e355cb9e5f099ce1df06877decf33a70b6673d2b))
* visual mode highlight lingers after leaving visual mode ([#329](https://github.com/jeffreytse/zsh-vi-mode/issues/329)) ([c6bd7b7](https://github.com/jeffreytse/zsh-vi-mode/commit/c6bd7b7dfbd567015eb5eba364d4340dd98dd21c))
* visual mode highlight lingers after put ([#341](https://github.com/jeffreytse/zsh-vi-mode/issues/341)) ([758aab5](https://github.com/jeffreytse/zsh-vi-mode/commit/758aab51a4b618d8f8b7e81a03ef3ea57d737737))


### Performance

* ask bindkey without a subshell when binding keys on NEX ([#439](https://github.com/jeffreytse/zsh-vi-mode/issues/439)) ([4fed0e0](https://github.com/jeffreytse/zsh-vi-mode/commit/4fed0e07f95b76914d93e37934ff5278eeb2719b))
* get selections, text objects and cursor styles without a subshell ([#440](https://github.com/jeffreytse/zsh-vi-mode/issues/440)) ([0d3fddd](https://github.com/jeffreytse/zsh-vi-mode/commit/0d3fddd3fb1ef957c391f733d88ebf916c332c6a))
* handle keys that start a longer binding faster on the NEX engine ([#399](https://github.com/jeffreytse/zsh-vi-mode/issues/399)) ([33eda0f](https://github.com/jeffreytse/zsh-vi-mode/commit/33eda0f26b287a7636a48ae9be570069499c6a8e))
* look up keys that start a longer binding in a tenth of the time on NEX ([#406](https://github.com/jeffreytse/zsh-vi-mode/issues/406)) ([b1255cb](https://github.com/jeffreytse/zsh-vi-mode/commit/b1255cbf08ce3a71b664b5ba0d7ca567dc31487c)), closes [#294](https://github.com/jeffreytse/zsh-vi-mode/issues/294)
* start up and leave insert mode the first time without subshells ([#391](https://github.com/jeffreytse/zsh-vi-mode/issues/391)) ([66c0624](https://github.com/jeffreytse/zsh-vi-mode/commit/66c0624538c4649a5884d69688cede35b92448c5))
