# Changelog

## [0.14.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.13.0...v0.14.0) (2026-12-20)


### ⚠ BREAKING CHANGES

* the default highlight changes from white on red to a gray background. To keep the old look, set ZVM_VI_HIGHLIGHT_FOREGROUND=#eeeeee and ZVM_VI_HIGHLIGHT_BACKGROUND=#cc0000.

### ✨ Features

* add blank lines above and below with [&lt;Space&gt; and ]&lt;Space&gt; ([#503](https://github.com/jeffreytse/zsh-vi-mode/issues/503)) ([62ea58b](https://github.com/jeffreytse/zsh-vi-mode/commit/62ea58bcc12fb34c25448739d6788e05a6922ef4))
* background jobs of their own for each name, with zvm_async -n ([#533](https://github.com/jeffreytse/zsh-vi-mode/issues/533)) ([a48e543](https://github.com/jeffreytse/zsh-vi-mode/commit/a48e543ba0f104b0b82d2c70c5bcd2dee8fbe461)), refs [#530](https://github.com/jeffreytse/zsh-vi-mode/issues/530)
* choose the characters of a word with ZVM_VI_WORD_CHARS ([#506](https://github.com/jeffreytse/zsh-vi-mode/issues/506)) ([2cdd562](https://github.com/jeffreytse/zsh-vi-mode/commit/2cdd562827f7cc5db8d807cbef00ffbf1a1fd355))
* choose the surround prefix with ZVM_VI_SURROUND_PREFIX ([#493](https://github.com/jeffreytse/zsh-vi-mode/issues/493)) ([dab1541](https://github.com/jeffreytse/zsh-vi-mode/commit/dab1541827a210645769896ff581f4cbede680a0))
* comment out lines with gc{motion} and gcc, as in Neovim ([#540](https://github.com/jeffreytse/zsh-vi-mode/issues/540)) ([5068280](https://github.com/jeffreytse/zsh-vi-mode/commit/5068280d0b6dbf2484fb165e39d1d410f39cecd3))
* compile the plugin itself, loading it about 7x faster ([#546](https://github.com/jeffreytse/zsh-vi-mode/issues/546)) ([c424a86](https://github.com/jeffreytse/zsh-vi-mode/commit/c424a86cd0c7bdf715a9843c842b33b681d35792))
* define operators of your own, as Vim's operatorfunc and g@ ([#531](https://github.com/jeffreytse/zsh-vi-mode/issues/531)) ([18392b6](https://github.com/jeffreytse/zsh-vi-mode/commit/18392b6a95cadce1e06db02d01fc4f3f0b55456a)), refs [#528](https://github.com/jeffreytse/zsh-vi-mode/issues/528)
* force an operator's motion with v, V or ctrl-v (o_v) ([#482](https://github.com/jeffreytse/zsh-vi-mode/issues/482)) ([07ee951](https://github.com/jeffreytse/zsh-vi-mode/commit/07ee951c67160dfaa6c76995aaa7f679faedbc6f)), refs [#293](https://github.com/jeffreytse/zsh-vi-mode/issues/293)
* highlight in a neutral gray by default, keeping the text's colors ([#489](https://github.com/jeffreytse/zsh-vi-mode/issues/489)) ([2451e1f](https://github.com/jeffreytse/zsh-vi-mode/commit/2451e1f151086b69dfcd69f62191e366679c105f))
* highlight the text just yanked (ZVM_VI_HIGHLIGHT_YANK_DURATION) ([#475](https://github.com/jeffreytse/zsh-vi-mode/issues/475)) ([ff2f41b](https://github.com/jeffreytse/zsh-vi-mode/commit/ff2f41b4c7bc6a654fb393be2d3456ee16f13261)), refs [#312](https://github.com/jeffreytse/zsh-vi-mode/issues/312)
* hooks for a line starting, changing and being accepted ([#537](https://github.com/jeffreytse/zsh-vi-mode/issues/537)) ([460ded6](https://github.com/jeffreytse/zsh-vi-mode/commit/460ded6efb67e874ef7c94d5a0b83cef3a4006dd))
* insert the word under the cursor or a register with Ctrl-R on : ([#497](https://github.com/jeffreytse/zsh-vi-mode/issues/497)) ([fd52060](https://github.com/jeffreytse/zsh-vi-mode/commit/fd52060649f8d10b6b792e1d997f1eb811995457))
* let . repeat a widget of your own with zvm_repeatable ([#532](https://github.com/jeffreytse/zsh-vi-mode/issues/532)) ([32c904f](https://github.com/jeffreytse/zsh-vi-mode/commit/32c904fecd56a3243c2ddb67a3449231dc7edd84)), refs [#529](https://github.com/jeffreytse/zsh-vi-mode/issues/529)
* let users define their own : commands ([#462](https://github.com/jeffreytse/zsh-vi-mode/issues/462)) ([1158444](https://github.com/jeffreytse/zsh-vi-mode/commit/1158444e2fddc1d09d09b446b1df6b1a6128c585))
* load extensions from an extensions directory ([#466](https://github.com/jeffreytse/zsh-vi-mode/issues/466)) ([71d892e](https://github.com/jeffreytse/zsh-vi-mode/commit/71d892ef3f4f4de7804b308e81c4c86bdd6850aa))
* load extensions with a lifecycle, and show who defined what ([#464](https://github.com/jeffreytse/zsh-vi-mode/issues/464)) ([43c2615](https://github.com/jeffreytse/zsh-vi-mode/commit/43c26158478439352b2a78defe0a738a80f1da44))
* open vim, neovim and emacs at the cursor in vv ([#518](https://github.com/jeffreytse/zsh-vi-mode/issues/518)) ([f97b4fc](https://github.com/jeffreytse/zsh-vi-mode/commit/f97b4fc0d19f22708201120ff86eed7ad54f5af7)), refs [#144](https://github.com/jeffreytse/zsh-vi-mode/issues/144)
* operators follow movement keys remapped in normal mode ([#523](https://github.com/jeffreytse/zsh-vi-mode/issues/523)) ([f38db6a](https://github.com/jeffreytse/zsh-vi-mode/commit/f38db6a4d47595888f5a3b7def14fd39e88f3d28)), refs [#95](https://github.com/jeffreytse/zsh-vi-mode/issues/95)
* read and write registers from widgets and operators ([#536](https://github.com/jeffreytse/zsh-vi-mode/issues/536)) ([63eac61](https://github.com/jeffreytse/zsh-vi-mode/commit/63eac612731c4785b8e4fb8b11ab46fefed11988)), refs [#534](https://github.com/jeffreytse/zsh-vi-mode/issues/534)
* run commands in the background for extensions ([#469](https://github.com/jeffreytse/zsh-vi-mode/issues/469)) ([bcfc5d4](https://github.com/jeffreytse/zsh-vi-mode/commit/bcfc5d4ff54a0b730bb18efe0a53682e05b7508a))
* search the buffer with / ? n N, with ZVM_VI_SEARCH_IN_BUFFER ([#519](https://github.com/jeffreytse/zsh-vi-mode/issues/519)) ([968f36f](https://github.com/jeffreytse/zsh-vi-mode/commit/968f36f8541611d34cf4cbda1f2037f36945e95d)), refs [#141](https://github.com/jeffreytse/zsh-vi-mode/issues/141)
* several escape keys of a mode, separated by spaces ([#524](https://github.com/jeffreytse/zsh-vi-mode/issues/524)) ([6338dab](https://github.com/jeffreytse/zsh-vi-mode/commit/6338dabe32183873e410db721d6619cea972a66c)), refs [#79](https://github.com/jeffreytse/zsh-vi-mode/issues/79)
* show how long each extension took to set up in the report ([#538](https://github.com/jeffreytse/zsh-vi-mode/issues/538)) ([b5b2532](https://github.com/jeffreytse/zsh-vi-mode/commit/b5b2532df7c7f21963a24b7c49de594497067dc0))
* trace keys with ZVM_DEBUG ([#468](https://github.com/jeffreytse/zsh-vi-mode/issues/468)) ([8aff77d](https://github.com/jeffreytse/zsh-vi-mode/commit/8aff77d9f756bd937b18bb4ebb59a2157a280096))
* use tmate's buffer as the clipboard, and tmux's on any version ([#487](https://github.com/jeffreytse/zsh-vi-mode/issues/487)) ([4fa6089](https://github.com/jeffreytse/zsh-vi-mode/commit/4fa6089439ffd920a6216b8ac182b14a2159eded))


### 🐛 Bug Fixes

* a key code that starts a longer binding waits for the rest ([#525](https://github.com/jeffreytse/zsh-vi-mode/issues/525)) ([e655805](https://github.com/jeffreytse/zsh-vi-mode/commit/e655805f99dd620db7324fd3a92774a1853c88f8)), refs [#18](https://github.com/jeffreytse/zsh-vi-mode/issues/18)
* a text object starting at the cursor cuts all of its text ([#542](https://github.com/jeffreytse/zsh-vi-mode/issues/542)) ([bda3006](https://github.com/jeffreytse/zsh-vi-mode/commit/bda300606485864b17d3e121e17ca2a7a1f12eff))
* delete words with ctrl-w in insert mode as Vim does ([#488](https://github.com/jeffreytse/zsh-vi-mode/issues/488)) ([96b3015](https://github.com/jeffreytse/zsh-vi-mode/commit/96b3015c75f5b618d06b37eb8d55d294e7ac0bca))
* don't hide zle's $widgets from the find motions of an operator ([#481](https://github.com/jeffreytse/zsh-vi-mode/issues/481)) ([8ec69de](https://github.com/jeffreytse/zsh-vi-mode/commit/8ec69deca50a2ad64c93d1af2815f7f4d919e01c)), refs [#480](https://github.com/jeffreytse/zsh-vi-mode/issues/480)
* don't run an unbound key code as Esc and normal mode commands ([#483](https://github.com/jeffreytse/zsh-vi-mode/issues/483)) ([c917871](https://github.com/jeffreytse/zsh-vi-mode/commit/c917871c15d64f8d8a0837306066c098761aecc5)), refs [#288](https://github.com/jeffreytse/zsh-vi-mode/issues/288)
* don't wait for more keys after Esc read with [ or O ([#485](https://github.com/jeffreytse/zsh-vi-mode/issues/485)) ([c4f52ac](https://github.com/jeffreytse/zsh-vi-mode/commit/c4f52ac56b850c9532c0707968e46f379481f000))
* have zsh-autosuggestions wrap zsh-vi-mode's widgets when it starts ([#492](https://github.com/jeffreytse/zsh-vi-mode/issues/492)) ([f04d7d7](https://github.com/jeffreytse/zsh-vi-mode/commit/f04d7d71681dbce08d86e697e500c1cd28f5c43c))
* keep j and jj in normal mode with ZVM_VI_ESCAPE_BINDKEY=jj ([#496](https://github.com/jeffreytse/zsh-vi-mode/issues/496)) ([7193dff](https://github.com/jeffreytse/zsh-vi-mode/commit/7193dff34ac65b526fe3a90b1a5546cc236fdab1))
* keep keys bound to zle's builtins after the plugin is sourced ([#500](https://github.com/jeffreytse/zsh-vi-mode/issues/500)) ([dbb626d](https://github.com/jeffreytse/zsh-vi-mode/commit/dbb626df90f54c3b45555801a629ed33b6ffcf87))
* keep keys read with Esc in visual mode, and make zvm_async cancels reliable ([#473](https://github.com/jeffreytse/zsh-vi-mode/issues/473)) ([7a51b5f](https://github.com/jeffreytse/zsh-vi-mode/commit/7a51b5f6fb9e5338d451ef5822ffe56f8e0e241e))
* keep other plugins' zle-line-init named after the widget ([#491](https://github.com/jeffreytse/zsh-vi-mode/issues/491)) ([1caf39f](https://github.com/jeffreytse/zsh-vi-mode/commit/1caf39f71925b4f39d8fe6f50e0a98cb1d166f71))
* put the text of ctrl-u and ctrl-k in insert mode in the kill ring, and list the insert mode keys ([#511](https://github.com/jeffreytse/zsh-vi-mode/issues/511)) ([84a6138](https://github.com/jeffreytse/zsh-vi-mode/commit/84a6138a798f4d21a9b4cb7439de4e9f2005866f)), refs [#189](https://github.com/jeffreytse/zsh-vi-mode/issues/189)
* send cursor shapes in Vim 9's terminal, and test Neovim's and Vim's ([#505](https://github.com/jeffreytse/zsh-vi-mode/issues/505)) ([59b941d](https://github.com/jeffreytse/zsh-vi-mode/commit/59b941d7771ac6af2e8f2b28e5571c80b94ffef8))
* send one ESC before a cursor colour, which kitty needs ([#495](https://github.com/jeffreytse/zsh-vi-mode/issues/495)) ([996c606](https://github.com/jeffreytse/zsh-vi-mode/commit/996c60693b54a69d0d4e379a1b290bf15fb79795))
* send y, d and c to the readkey handler with s-prefix surrounds ([#474](https://github.com/jeffreytse/zsh-vi-mode/issues/474)) ([fce574a](https://github.com/jeffreytse/zsh-vi-mode/commit/fce574abd5b11373dcf05eb3687c980c0d644917)), refs [#470](https://github.com/jeffreytse/zsh-vi-mode/issues/470)
* start each line in zvm's mode when another zle-line-init edits it ([#477](https://github.com/jeffreytse/zsh-vi-mode/issues/477)) ([dc3a0dd](https://github.com/jeffreytse/zsh-vi-mode/commit/dc3a0ddff48192322e52f554add340335979e55f)), refs [#309](https://github.com/jeffreytse/zsh-vi-mode/issues/309)
* take the escape key set in zvm_config for every mode ([#499](https://github.com/jeffreytse/zsh-vi-mode/issues/499)) ([c830163](https://github.com/jeffreytse/zsh-vi-mode/commit/c830163a3e3f0131167fde7115776a68b1d0c44c))
* text objects of an extension's own no longer break iw and the like ([#539](https://github.com/jeffreytse/zsh-vi-mode/issues/539)) ([41a3c33](https://github.com/jeffreytse/zsh-vi-mode/commit/41a3c3332d232c97a9e31c865876a546088803cc))
* write the cursor sequences with zsh's own print, not echo ([#479](https://github.com/jeffreytse/zsh-vi-mode/issues/479)) ([44e367f](https://github.com/jeffreytse/zsh-vi-mode/commit/44e367f1ec77c54cef79b56bf856cfa701aa4040)), refs [#297](https://github.com/jeffreytse/zsh-vi-mode/issues/297)


### ⚡ Performance

* K opens man pages about 4x faster, running man once ([#543](https://github.com/jeffreytse/zsh-vi-mode/issues/543)) ([9d01797](https://github.com/jeffreytse/zsh-vi-mode/commit/9d01797a2a610bb820c5dc4aabd96fad7e51203e))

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
