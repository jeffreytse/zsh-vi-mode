# Changelog

## [0.15.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.14.0...v0.15.0) (2026-12-31)


### ⚠ BREAKING CHANGES

* the exchange pack's EXCHANGE_STYLE is now ZVM_EXCHANGE_STYLE, and the switch pack's SWITCH_GROUPS is now ZVM_SWITCH_GROUPS.
* Ctrl-A and Ctrl-X no longer switch true/false, &&/||, weekdays or months; add ZVM_PACKS+=(switch) for them. The handlers zvm_switch_boolean, zvm_switch_operator, zvm_switch_weekday and zvm_switch_month are gone.
* argument, exchange and replace moved from examples/ to packs/. Instead of sourcing examples/<name>/<name>.plugin.zsh, add the name to ZVM_PACKS.

### ✨ Features

* :cd and :pwd, and the jump pack: Ctrl-O/Ctrl-I, gf, :cd keywords, z and zi ([#556](https://github.com/jeffreytse/zsh-vi-mode/issues/556)) ([ffb1479](https://github.com/jeffreytse/zsh-vi-mode/commit/ffb14795090e70aa760cd896f88626a3eb8518cd))
* :registers and :display, as Vim's ([#559](https://github.com/jeffreytse/zsh-vi-mode/issues/559)) ([d9a9bfa](https://github.com/jeffreytse/zsh-vi-mode/commit/d9a9bfa248dbbfa559673652298fa3472760b473))
* &lt;Leader&gt; in the keys of zvm_bindkey, set by ZVM_LEADER ([#567](https://github.com/jeffreytse/zsh-vi-mode/issues/567)) ([1fe1b70](https://github.com/jeffreytse/zsh-vi-mode/commit/1fe1b705832c966d9a48227f9dd09bdfe5ff9ade))
* a calculator in the calc pack: = lines, Vim's expression register, units ([#555](https://github.com/jeffreytse/zsh-vi-mode/issues/555)) ([2f66793](https://github.com/jeffreytse/zsh-vi-mode/commit/2f667932e2dff410bd703d707dbcac9a2ebad33e))
* a label pack, jump with two characters and a label ([#570](https://github.com/jeffreytse/zsh-vi-mode/issues/570)) ([2c1de61](https://github.com/jeffreytse/zsh-vi-mode/commit/2c1de61aec492b35319cdac483507d9603838dd4))
* a sort pack, gs{motion} sorts words, list items or lines ([#566](https://github.com/jeffreytse/zsh-vi-mode/issues/566)) ([ae82b81](https://github.com/jeffreytse/zsh-vi-mode/commit/ae82b815984f31cf40ce3549fa80e49b3a6ba82f))
* a subword pack, motions and text objects for the parts of a name ([#568](https://github.com/jeffreytse/zsh-vi-mode/issues/568)) ([75d73b6](https://github.com/jeffreytse/zsh-vi-mode/commit/75d73b65b84c5e199fa8f5faecf1dec372510ed5))
* Ctrl-A and Ctrl-X as Vim's, with ZVM_NRFORMATS; words in the switch pack ([#551](https://github.com/jeffreytse/zsh-vi-mode/issues/551)) ([d9c376e](https://github.com/jeffreytse/zsh-vi-mode/commit/d9c376e97f0264ad8d9f358ca7479cb8041c0145))
* dates and versions with Ctrl-A in the switch pack ([#560](https://github.com/jeffreytse/zsh-vi-mode/issues/560)) ([f8ac821](https://github.com/jeffreytse/zsh-vi-mode/commit/f8ac82140372fda437956e450212b5b31c1f07e6))
* name the packs' functions and globals zvm_&lt;pack&gt;_ and ZVM_&lt;PACK&gt;_ ([#553](https://github.com/jeffreytse/zsh-vi-mode/issues/553)) ([f9809cb](https://github.com/jeffreytse/zsh-vi-mode/commit/f9809cbd4e27fbf8aa1d3066273ea8b7a4d79b8a))
* packs, extensions that come with zsh-vi-mode, turned on with ZVM_PACKS ([#550](https://github.com/jeffreytse/zsh-vi-mode/issues/550)) ([7061945](https://github.com/jeffreytse/zsh-vi-mode/commit/7061945c04e654b716841773b97998a5fe16dc4b))
* the split pack: gS splits a command into lines, and joins it back ([#561](https://github.com/jeffreytse/zsh-vi-mode/issues/561)) ([f092167](https://github.com/jeffreytse/zsh-vi-mode/commit/f092167133b06466287af9882f162acb0d8aa060))


### 🐛 Bug Fixes

* crs, crc, crk and cru convert the name under the cursor at once ([#562](https://github.com/jeffreytse/zsh-vi-mode/issues/562)) ([df903b9](https://github.com/jeffreytse/zsh-vi-mode/commit/df903b9b617722f7c315488fa6fcb142998615f4))
* guu and gUU in a terminal, and g, d, c, y waiting for their rest ([#563](https://github.com/jeffreytse/zsh-vi-mode/issues/563)) ([e5b7cb2](https://github.com/jeffreytse/zsh-vi-mode/commit/e5b7cb2ab666cb48011a24da4b544098d2f9a855))
* gx and gf read the path under the cursor as the shell does, at once ([#571](https://github.com/jeffreytse/zsh-vi-mode/issues/571)) ([e4016d7](https://github.com/jeffreytse/zsh-vi-mode/commit/e4016d7966fd0848d7c32e6dd89d1cdc704c532e))
* keep the selection's background over bold characters ([#554](https://github.com/jeffreytse/zsh-vi-mode/issues/554)) ([bdd2958](https://github.com/jeffreytse/zsh-vi-mode/commit/bdd2958495b7a8959dd04afc3567c8bdc79f42cb))
* keys with a \ or $ in them, bound before normal mode starts ([#565](https://github.com/jeffreytse/zsh-vi-mode/issues/565)) ([08b3ed7](https://github.com/jeffreytse/zsh-vi-mode/commit/08b3ed799ab31998510eeb444784aad071a45dc8))
* lazy key bindings with global aliases named as keys (P, G) ([#577](https://github.com/jeffreytse/zsh-vi-mode/issues/577)) ([46f4fcf](https://github.com/jeffreytse/zsh-vi-mode/commit/46f4fcfc3123df19cc7ff152056bbedbde749130))
* operators and the split pack's join with ksh_glob set ([#579](https://github.com/jeffreytse/zsh-vi-mode/issues/579)) ([78555ab](https://github.com/jeffreytse/zsh-vi-mode/commit/78555abe13d2338810e46eacc6386c97bee1cae7)), refs [#578](https://github.com/jeffreytse/zsh-vi-mode/issues/578)
* patterns with ${(b)...} where the text is already literal ([#575](https://github.com/jeffreytse/zsh-vi-mode/issues/575)) ([46a2fa6](https://github.com/jeffreytse/zsh-vi-mode/commit/46a2fa6e691028dabfebff43307b7c1d7d392f08))
* the docs site builds with Vite 6.4.6, clearing its security alerts ([#580](https://github.com/jeffreytse/zsh-vi-mode/issues/580)) ([e57cceb](https://github.com/jeffreytse/zsh-vi-mode/commit/e57cceb0afd851bae7a629c42e9850cd992ae602))
* the sort pack sorts by character codes, as its docs and Vim say ([#574](https://github.com/jeffreytse/zsh-vi-mode/issues/574)) ([ed58722](https://github.com/jeffreytse/zsh-vi-mode/commit/ed587224e2071972f7ba6b1367e883bd1410d132))
* two flaky tests, the async cancels and a visual block's highlight ([#564](https://github.com/jeffreytse/zsh-vi-mode/issues/564)) ([6c9ff53](https://github.com/jeffreytse/zsh-vi-mode/commit/6c9ff53d8211503f5a83e1833b67dd094812caf0))
* zsh-vi-mode.zsh back to mode 644, as the other sourced files ([#558](https://github.com/jeffreytse/zsh-vi-mode/issues/558)) ([6a9ca3f](https://github.com/jeffreytse/zsh-vi-mode/commit/6a9ca3f65d9678e6785c889f867b38f958665a11))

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

## [0.12.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.11.0...v0.12.0) (2025-09-16)


### ✨ Features

* add system clipboard support ([#19](https://github.com/jeffreytse/zsh-vi-mode/issues/19)) ([0da7e22](https://github.com/jeffreytse/zsh-vi-mode/commit/0da7e2252538119ef36f80899d8fbf4dac45146b))
* open under cursor URL or file path with `gx` ([557c34b](https://github.com/jeffreytse/zsh-vi-mode/commit/557c34b722a0f6ee60bae35b45f6cb34e5976af4))

### 🐛 Bug Fixes

* `[cdy]G` and `[cdy]gg` not work when editing a multi line command ([#106](https://github.com/jeffreytse/zsh-vi-mode/issues/106)) ([22a6773](https://github.com/jeffreytse/zsh-vi-mode/commit/22a677383aafef2ec482a64d40cc3d40032b849f))
* `case` branch syntax error with escape `\` ([#276](https://github.com/jeffreytse/zsh-vi-mode/issues/276)) ([d35c0b4](https://github.com/jeffreytse/zsh-vi-mode/commit/d35c0b487a42b4c607de2170bdda7e53aa2cb30b))
* cursor style compatibility with custom `VIMRUNTIME` variable ([#327](https://github.com/jeffreytse/zsh-vi-mode/issues/327)) ([808579b](https://github.com/jeffreytse/zsh-vi-mode/commit/808579b101943bc25860255334624dcb899fe3cd))
* handle cursor style in `zvm_cursor_style` ([18c6506](https://github.com/jeffreytse/zsh-vi-mode/commit/18c650635e9b8970bbb9c8d0df33252fdc234628))
* invalid github issue template ([f82c4c8](https://github.com/jeffreytse/zsh-vi-mode/commit/f82c4c8f4b2bdd9c914653d8f21fbb32e7f2ea6c))
* N-times of repeat paste doesn't work as expected ([eb83e95](https://github.com/jeffreytse/zsh-vi-mode/commit/eb83e95ae9ca41d3e47224190172a336c2a058c7))
* N-times of repeating last change made doesn't work ([fc4f202](https://github.com/jeffreytse/zsh-vi-mode/commit/fc4f2020792af96250c224e14229cde145c67910))
* never sets `prefix_keys` causing full keymap scans ([fa5e6fc](https://github.com/jeffreytse/zsh-vi-mode/commit/fa5e6fce382df0ee1106153f8186a930f529d5aa))
* potential local variable leakage ([a9377ba](https://github.com/jeffreytse/zsh-vi-mode/commit/a9377bab4bc079fc18dbdf513e7c0d064585fa2e))
* quote path with spaces in plugin source ([1a0d203](https://github.com/jeffreytse/zsh-vi-mode/commit/1a0d2034caa0c268f774459f5988d42c70cdf6c7))
* quote tmp file name to handle spaces in path ([b115c13](https://github.com/jeffreytse/zsh-vi-mode/commit/b115c13162bc7bcd7192dc3dea7c03ee7396b729))
* return code propagation issue ([35fc87b](https://github.com/jeffreytse/zsh-vi-mode/commit/35fc87bd14fec887a4bb61e12e0a95652ad8dd02))
* variable name `zsh_frameworks` typo in `zvm_system_report` ([3f639a5](https://github.com/jeffreytse/zsh-vi-mode/commit/3f639a555eda6c4dce7821fc6e87f3a3aac42f3e))
* weird behavior when hitting escape after hitting `[cdy]` ([#295](https://github.com/jeffreytse/zsh-vi-mode/issues/295)) ([757a2fe](https://github.com/jeffreytse/zsh-vi-mode/commit/757a2fe8c0a4339574c108b875b85bc615cbf96a))
* wezterm cursor compatibility ([#259](https://github.com/jeffreytse/zsh-vi-mode/issues/259)) ([cd730cd](https://github.com/jeffreytse/zsh-vi-mode/commit/cd730cd347dcc0d8ce1697f67714a90f07da26ed))
* wrong variable name in `zvm_viins_undo` function ([18ff536](https://github.com/jeffreytse/zsh-vi-mode/commit/18ff5369f9c646f3ad942e0ddbd1e606ca1b8a31))

### ⚡ Performance

* ensure the same behavior of repeating insertion ([a925a34](https://github.com/jeffreytse/zsh-vi-mode/commit/a925a345de9bb86cdcf143c3a2f7a64cf15f388a))

## [0.11.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.10.0...v0.11.0) (2023-11-06)


### ✨ Features

* add support for foot terminal ([#233](https://github.com/jeffreytse/zsh-vi-mode/issues/233)) ([b5c6ff9](https://github.com/jeffreytse/zsh-vi-mode/commit/b5c6ff9a2a362e8497124dada642173001d54ad4))

### 🐛 Bug Fixes

* above lines were eaten issue ([#234](https://github.com/jeffreytse/zsh-vi-mode/issues/234)) ([4d778df](https://github.com/jeffreytse/zsh-vi-mode/commit/4d778df1c13e523bb9f014636aa0209bbce12a26))
* changing modes don't trigger an auto prompt reset ([#243](https://github.com/jeffreytse/zsh-vi-mode/issues/243)) ([fb2f825](https://github.com/jeffreytse/zsh-vi-mode/commit/fb2f825bf01012786b9a327e5e3c2085d8d18ae5))
* custom escape keys breaks `CTRL-r` history search ([#145](https://github.com/jeffreytse/zsh-vi-mode/issues/145)) ([78b2d4f](https://github.com/jeffreytse/zsh-vi-mode/commit/78b2d4f0de683eb882281e0a208a67c092391b08))
* incorrect `ZVM_MODE` value after initialization ([c8ca1a1](https://github.com/jeffreytse/zsh-vi-mode/commit/c8ca1a1bb69e3a116c1c348d0693f849de5f645a))
* selecting a surrounded text object doesn't work ([#236](https://github.com/jeffreytse/zsh-vi-mode/issues/236)) ([11ab44d](https://github.com/jeffreytse/zsh-vi-mode/commit/11ab44dc207ec8ebdcddd5ab7d77001d83032b54))
* session starts in normal mode ([#245](https://github.com/jeffreytse/zsh-vi-mode/issues/245)) ([a3d7178](https://github.com/jeffreytse/zsh-vi-mode/commit/a3d717831c1864de8eabf20b946d66afc67e6695))

## [0.10.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.9.0...v0.10.0) (2023-07-17)


### ✨ Features

* better version information ([b56bf65](https://github.com/jeffreytse/zsh-vi-mode/commit/b56bf65bb359d0224eea4e69487f2092d4381593))
* system report support ([a6f0f50](https://github.com/jeffreytse/zsh-vi-mode/commit/a6f0f503d1c56cd7a1deadc47e96a4f0fb5bb1b0))

### 🐛 Bug Fixes

* `.` command doesn't work as expected behavior ([#226](https://github.com/jeffreytse/zsh-vi-mode/issues/226)) ([2ca0cf6](https://github.com/jeffreytse/zsh-vi-mode/commit/2ca0cf64b2f8f4004ab329bb2e3f87a7bfd21f02))
* `d^` deletes current character ([#211](https://github.com/jeffreytse/zsh-vi-mode/issues/211)) ([6647063](https://github.com/jeffreytse/zsh-vi-mode/commit/66470637f72194d99f482afbc2283e0d2d66d052))
* actions like `dt'` or `ct"` don't work ([#218](https://github.com/jeffreytse/zsh-vi-mode/issues/218)) ([c4fc3a6](https://github.com/jeffreytse/zsh-vi-mode/commit/c4fc3a60d0c8ca9f435dd0e28cdc6ec42c4b7ad8))
* commands not found in `zvm_config` ([#206](https://github.com/jeffreytse/zsh-vi-mode/issues/206)) ([2f68ea9](https://github.com/jeffreytse/zsh-vi-mode/commit/2f68ea900b73b9d8f76db70ee20ce65fd7678106))
* NEX read engine doesn't correctly handle `-` ([#220](https://github.com/jeffreytse/zsh-vi-mode/issues/220)) ([1bda231](https://github.com/jeffreytse/zsh-vi-mode/commit/1bda23100e8d140a19be0eed67395c64f6a6074c))
* prevent terminal from deleting previous line on ESC ([#180](https://github.com/jeffreytse/zsh-vi-mode/issues/180)) ([5979662](https://github.com/jeffreytse/zsh-vi-mode/commit/5979662a11e139a3a87872d1a5282c836e98e608))
* regression in prompt resetting ([#219](https://github.com/jeffreytse/zsh-vi-mode/issues/219)) ([def0f84](https://github.com/jeffreytse/zsh-vi-mode/commit/def0f842b27c0b51f2f059d976fa24f4856839f2))
* repeat action in normal mode chomps lines above ([#181](https://github.com/jeffreytse/zsh-vi-mode/issues/181)) ([6d7a673](https://github.com/jeffreytse/zsh-vi-mode/commit/6d7a673e8f9bbbb48d0e64554238f6729df14602))
* switching keywords on 3-letter month wrongly ([#227](https://github.com/jeffreytse/zsh-vi-mode/issues/227)) ([75e828c](https://github.com/jeffreytse/zsh-vi-mode/commit/75e828cbd86c2819969700aba9804eeb15cef7e5))
* switching modes doesn't change prompt indicator ([#230](https://github.com/jeffreytse/zsh-vi-mode/issues/230)) ([7ff3fd6](https://github.com/jeffreytse/zsh-vi-mode/commit/7ff3fd69a61510e52791a9a159ce76d052022296))
* switching modes make above line chomped ([#229](https://github.com/jeffreytse/zsh-vi-mode/issues/229)) ([6f14b2f](https://github.com/jeffreytse/zsh-vi-mode/commit/6f14b2f6a00e03004abe5fa5ca95c7f4d8875348))
* unexpected behavior of `[cdy]<esc>` ([#215](https://github.com/jeffreytse/zsh-vi-mode/issues/215)) ([8cb9a68](https://github.com/jeffreytse/zsh-vi-mode/commit/8cb9a68925f1ec575e5f2384ec631942b089d87c))
* unexpected behavior of `c[wWeE]` ([#161](https://github.com/jeffreytse/zsh-vi-mode/issues/161)) ([cef6cfd](https://github.com/jeffreytse/zsh-vi-mode/commit/cef6cfdada600db002e34c7328f1bac1eb964d43))
* vioppend mode does not exit correctly ([#208](https://github.com/jeffreytse/zsh-vi-mode/issues/208)) ([61b174d](https://github.com/jeffreytse/zsh-vi-mode/commit/61b174dca3de2ec36bb589fe83680ffcf529219b))
* visual mode stuck after typing `x` ([#207](https://github.com/jeffreytse/zsh-vi-mode/issues/207)) ([46a1985](https://github.com/jeffreytse/zsh-vi-mode/commit/46a1985baf4bb2f42086f158001b265f4dbffc6f))
* visual replacement doesn't work normally ([#212](https://github.com/jeffreytse/zsh-vi-mode/issues/212)) ([821b4e8](https://github.com/jeffreytse/zsh-vi-mode/commit/821b4e8e3c952aea4da19bc12e785ef14c95a960))
* zsh-syntax-highlighting was broken ([#228](https://github.com/jeffreytse/zsh-vi-mode/issues/228)) ([db7b7d4](https://github.com/jeffreytse/zsh-vi-mode/commit/db7b7d45e969cc1cee879e7c4ba8fb20aa539314))

## [0.9.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.8.5...v0.9.0) (2022-10-29)


### ✨ Features

* support home, end and delete keys ([#138](https://github.com/jeffreytse/zsh-vi-mode/issues/138)) ([0841424](https://github.com/jeffreytse/zsh-vi-mode/commit/0841424710e572686eb635bb7d180d237e55b8c5))

### 🐛 Bug Fixes

* completion display bug with tmux/IntelliJ ([#191](https://github.com/jeffreytse/zsh-vi-mode/issues/191)) ([0b1381b](https://github.com/jeffreytse/zsh-vi-mode/commit/0b1381bd2b23b966881e2bca426216a47f7f3403))
* escape cmd line flags of ZVM_VI_EDITOR ([#143](https://github.com/jeffreytse/zsh-vi-mode/issues/143)) ([95e791c](https://github.com/jeffreytse/zsh-vi-mode/commit/95e791cbbb66ccac86b2d3443d3ceea4b9a7e03b))
* no remember cursor style in tmux ([#163](https://github.com/jeffreytse/zsh-vi-mode/issues/163)) ([462c032](https://github.com/jeffreytse/zsh-vi-mode/commit/462c032389c30a1c53226890d83c7465af92b249))
* temp dir creation was corrupted ([#146](https://github.com/jeffreytse/zsh-vi-mode/issues/146)) ([007db23](https://github.com/jeffreytse/zsh-vi-mode/commit/007db23ea6674fbb1a0d5b537b3dfdce701f0c11))

### ⚡ Performance

* initialize commands arrays only if unset ([#172](https://github.com/jeffreytse/zsh-vi-mode/issues/172)) ([b0fd403](https://github.com/jeffreytse/zsh-vi-mode/commit/b0fd403a833f03a8e56dc9000feeddfe1bd67643))

## [0.8.5](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.8.4...v0.8.5) (2021-10-23)


### ✨ Features

* support configuring the initialization mode ([#113](https://github.com/jeffreytse/zsh-vi-mode/issues/113)) ([8da589d](https://github.com/jeffreytse/zsh-vi-mode/commit/8da589d490025bf9a5d37629770d38a1f75fae73))
* support to config by an unified function ([#115](https://github.com/jeffreytse/zsh-vi-mode/issues/115)) ([8419488](https://github.com/jeffreytse/zsh-vi-mode/commit/8419488112dc861594c0301dabeb05d2ce0e1be1))
* support to custom user default cursor ([#131](https://github.com/jeffreytse/zsh-vi-mode/issues/131)) ([0c6f34a](https://github.com/jeffreytse/zsh-vi-mode/commit/0c6f34a84fa4d5781c36135b3a7fddb426473c1b))

### 🐛 Bug Fixes

* characters are hidden InteliJ terminal with tmux ([82f00ea](https://github.com/jeffreytse/zsh-vi-mode/commit/82f00eaefc95165f4524e77312db0d216a64a7ad))
* characters are hidden weirdly in IntelliJ terminal ([#120](https://github.com/jeffreytse/zsh-vi-mode/issues/120)) ([9179b40](https://github.com/jeffreytse/zsh-vi-mode/commit/9179b4073a30a6035ee922f0144abca896eadb18))
* characters are hidden weirdly under replace mode ([c1480b4](https://github.com/jeffreytse/zsh-vi-mode/commit/c1480b4a96dfe9ff5ca28f482a7417db25bdd797))
* correct typos in issue template ([b612d16](https://github.com/jeffreytse/zsh-vi-mode/commit/b612d16b0873917a034076793914ade9b4ef3635))
* cursor color isn't restored correctly ([#121](https://github.com/jeffreytse/zsh-vi-mode/issues/121)) ([8b1cea7](https://github.com/jeffreytse/zsh-vi-mode/commit/8b1cea7410b2918434fe065a03cd4f3afff7f20a))
* editing command line by editor not working ([#129](https://github.com/jeffreytse/zsh-vi-mode/issues/129)) ([479edee](https://github.com/jeffreytse/zsh-vi-mode/commit/479edeeed3c877f43f85c2c68676e7c5605acdbe))
* prompt line got eaten on certain actions ([#124](https://github.com/jeffreytse/zsh-vi-mode/issues/124)) ([3eeca1b](https://github.com/jeffreytse/zsh-vi-mode/commit/3eeca1bc6db172edee5a2ca13d9ff588b305b455))
* stroking esc and other keys rapidly not working ([#111](https://github.com/jeffreytse/zsh-vi-mode/issues/111)) ([08fcc95](https://github.com/jeffreytse/zsh-vi-mode/commit/08fcc95d1cf67a559db466281f332640dc764b2c))
* zsh completion menu was corrupted ([#122](https://github.com/jeffreytse/zsh-vi-mode/issues/122)) ([63e5a52](https://github.com/jeffreytse/zsh-vi-mode/commit/63e5a5209b238771e528dd22d2ac1a317ace7319))

## [0.8.4](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.8.3...v0.8.4) (2021-06-08)


### ✨ Features

* support to custom highlight foreground ([#108](https://github.com/jeffreytse/zsh-vi-mode/issues/108)) ([ab3a382](https://github.com/jeffreytse/zsh-vi-mode/commit/ab3a382cce19b8efd0e9be3cfe440a4e1a76a6b5))
* syntax highlighting with external editor ([#109](https://github.com/jeffreytse/zsh-vi-mode/issues/109)) ([ef1fdbe](https://github.com/jeffreytse/zsh-vi-mode/commit/ef1fdbee77ecdf38e3205a435b714ee5f658edb2))

### 🐛 Bug Fixes

* `S` surround is not working ([#104](https://github.com/jeffreytse/zsh-vi-mode/issues/104)) ([3b3f5f9](https://github.com/jeffreytse/zsh-vi-mode/commit/3b3f5f902f8e60ace5ef1a1f089d9580549fc1de))
* bindkey to `^J` not working normally ([#93](https://github.com/jeffreytse/zsh-vi-mode/issues/93)) ([2f6864b](https://github.com/jeffreytse/zsh-vi-mode/commit/2f6864b14d882d379f8b3cb81e0e7ba06974b23e))
* enter insert mode was corrupted occasionally ([#94](https://github.com/jeffreytse/zsh-vi-mode/issues/94)) ([9e08f04](https://github.com/jeffreytse/zsh-vi-mode/commit/9e08f04ee95fdfecb89448edb718bfe8d0b6d01d))
* entering visual mode was currupted occasionally ([#103](https://github.com/jeffreytse/zsh-vi-mode/issues/103)) ([562f988](https://github.com/jeffreytse/zsh-vi-mode/commit/562f98842dfda7f93537020603200cc0899ae8bc))
* escape the special control character `^@` ([47bdd0b](https://github.com/jeffreytse/zsh-vi-mode/commit/47bdd0b16a611b9f1dbcd0fc46431f301741c8cf))
* exiting the replace mode does not work ([#100](https://github.com/jeffreytse/zsh-vi-mode/issues/100)) ([f7a1be7](https://github.com/jeffreytse/zsh-vi-mode/commit/f7a1be70e7cb8a0d17996fe4a347445a6116e520))
* self insert corrupts the auto suggestion ([#102](https://github.com/jeffreytse/zsh-vi-mode/issues/102)) ([8216e23](https://github.com/jeffreytse/zsh-vi-mode/commit/8216e23ce724dc138ad624b01fd98ec5b006c60f))

### ⚡ Performance

* standardized $0 handling ([#99](https://github.com/jeffreytse/zsh-vi-mode/issues/99)) ([8cd339b](https://github.com/jeffreytse/zsh-vi-mode/commit/8cd339b25bd714cc1258fd8791a6ce5e883fa4e6))

## [0.8.3](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.8.2...v0.8.3) (2021-04-25)


### ✨ Features

* add ISSUE_TEMPLATE.md file ([2cdeb68](https://github.com/jeffreytse/zsh-vi-mode/commit/2cdeb68d5eab63a8bd951aec52bb407b8445fb1a))
* support bindkey to a widget with parameters ([#89](https://github.com/jeffreytse/zsh-vi-mode/issues/89)) ([b09479f](https://github.com/jeffreytse/zsh-vi-mode/commit/b09479f43c4564fb997ca0d4716c6873a72021cd))

### 🐛 Bug Fixes

* default value of ZVM_TERM ([532253e](https://github.com/jeffreytse/zsh-vi-mode/commit/532253e46bc5401f548ac55e22eec062a1cc75dd))
* display doesn't be refreshed in replace mode ([#92](https://github.com/jeffreytse/zsh-vi-mode/issues/92)) ([c43c8e3](https://github.com/jeffreytse/zsh-vi-mode/commit/c43c8e3ade918d26945f5a3cac6554aa2ce0f9ff))
* lazy keybindings not working ([#91](https://github.com/jeffreytse/zsh-vi-mode/issues/91)) ([acd5684](https://github.com/jeffreytse/zsh-vi-mode/commit/acd5684f2778cce24c024cef126f9d921c1e974f))
* paste contains auto-suggestion suffix ([#86](https://github.com/jeffreytse/zsh-vi-mode/issues/86)) ([29bb188](https://github.com/jeffreytse/zsh-vi-mode/commit/29bb188dec3039920867272c849687bcf9a731bc))
* wrong cursor pos when entering insert mode with `A` ([#83](https://github.com/jeffreytse/zsh-vi-mode/issues/83)) ([cde3198](https://github.com/jeffreytse/zsh-vi-mode/commit/cde319877bc94b9718dcbbf1c270c90c682592eb))
* wrong widget name of keybindings ([17817c3](https://github.com/jeffreytse/zsh-vi-mode/commit/17817c3dceaa98a62cd13695e077e4a4deb919a8))

### ⚡ Performance

* better repeating `[cdy]<count>[ia][wW]` ([#88](https://github.com/jeffreytse/zsh-vi-mode/issues/88)) ([196bf1b](https://github.com/jeffreytse/zsh-vi-mode/commit/196bf1bc17c1b06d7ec0814b06067741512e6d0a))

## [0.8.2](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.8.1...v0.8.2) (2021-04-04)


### ✨ Features

* better dot command for repeating change ([#77](https://github.com/jeffreytse/zsh-vi-mode/issues/77)) ([c141874](https://github.com/jeffreytse/zsh-vi-mode/commit/c141874622f64865a5aca7452422f303b102af65))
* new option ZVM_TERM to set term type ([#85](https://github.com/jeffreytse/zsh-vi-mode/issues/85)) ([504a155](https://github.com/jeffreytse/zsh-vi-mode/commit/504a1553102aa1d21f482a7f308e02f2dc751cfa))
* support replacing mode ([6743ac6](https://github.com/jeffreytse/zsh-vi-mode/commit/6743ac6714a4e8eb88b09964b860fdc2456d1eaf))

### 🐛 Bug Fixes

* `[cdy][fFtT]<char>` commands aren't repeated ([#60](https://github.com/jeffreytse/zsh-vi-mode/issues/60)) ([4e4d248](https://github.com/jeffreytse/zsh-vi-mode/commit/4e4d248e5f333102c9030d7ae2a416705e8f7387))
* cursor style not changing in ST ([#84](https://github.com/jeffreytse/zsh-vi-mode/issues/84)) ([c41f687](https://github.com/jeffreytse/zsh-vi-mode/commit/c41f687e800350817ae2c7e0feedc000a91e1035))
* repeating navigation with count not working ([9062160](https://github.com/jeffreytse/zsh-vi-mode/commit/90621602dc8f88a7802680501240ad4b26f4f06d))
* unexpected behavior of `[cdy][hl]` ([#80](https://github.com/jeffreytse/zsh-vi-mode/issues/80)) ([1d8698c](https://github.com/jeffreytse/zsh-vi-mode/commit/1d8698c8c46b62a801d771ae495a6340d2794628))
* unexpected behavior of `[cdy]l` ([#82](https://github.com/jeffreytse/zsh-vi-mode/issues/82)) ([8f4f30e](https://github.com/jeffreytse/zsh-vi-mode/commit/8f4f30e53472eb1603290d43e7f2083abfd7fa81))
* weird behavior of dot command ([15f6a37](https://github.com/jeffreytse/zsh-vi-mode/commit/15f6a37b64d9676ce231aec76e80a14d9447e20c))
* wrong cursor position after exiting replace mode ([#78](https://github.com/jeffreytse/zsh-vi-mode/issues/78)) ([e4306e4](https://github.com/jeffreytse/zsh-vi-mode/commit/e4306e47c4392216b36a68fdc18c64075c14a2b9))

## [0.8.1](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.8.0...v0.8.1) (2021-03-30)


### 🐛 Bug Fixes

* `W/E/B` navigation and text object not working ([#58](https://github.com/jeffreytse/zsh-vi-mode/issues/58)) ([ba3493c](https://github.com/jeffreytse/zsh-vi-mode/commit/ba3493c21fb335a0c22a2ce41b926a99ee10f2eb))
* backward range operation isn't correct ([#61](https://github.com/jeffreytse/zsh-vi-mode/issues/61)) ([4696b90](https://github.com/jeffreytse/zsh-vi-mode/commit/4696b90c00594af70767fe292e2e47446c144408))
* cursor style not supported in alacritty ([#72](https://github.com/jeffreytse/zsh-vi-mode/issues/72)) ([2b6cf69](https://github.com/jeffreytse/zsh-vi-mode/commit/2b6cf69040f3995f90f6de2e06e885a8e01ae38a))
* escape sequences don't be treated correctly ([#59](https://github.com/jeffreytse/zsh-vi-mode/issues/59)) ([0f0e738](https://github.com/jeffreytse/zsh-vi-mode/commit/0f0e7387fe44a6731f4730dfaa0406775271afbc))
* exiting range operation will remove a letter ([#62](https://github.com/jeffreytse/zsh-vi-mode/issues/62)) ([2565851](https://github.com/jeffreytse/zsh-vi-mode/commit/2565851d094f177a9192a69631dcf29ec29d49b4))
* replacing characters causes some weird behaviors ([#65](https://github.com/jeffreytse/zsh-vi-mode/issues/65)) ([f04f40d](https://github.com/jeffreytse/zsh-vi-mode/commit/f04f40d7896c837cbb888f8d999b86315b545db1))
* unexpected behavior of `[cdy][ia][eE]` ([#70](https://github.com/jeffreytse/zsh-vi-mode/issues/70)) ([484ca98](https://github.com/jeffreytse/zsh-vi-mode/commit/484ca98305b9f9f6100127f5ee83a6083a932c6d))
* unexpected behavior of `[cdy][ia][wW]` ([#67](https://github.com/jeffreytse/zsh-vi-mode/issues/67)) ([a4d47fa](https://github.com/jeffreytse/zsh-vi-mode/commit/a4d47fafcf4db0d296b36ba21150d2d38906f637))
* unexpected behavior of `c[ia][eE]` ([#70](https://github.com/jeffreytse/zsh-vi-mode/issues/70)) ([28a6570](https://github.com/jeffreytse/zsh-vi-mode/commit/28a6570e3486fea60de801b584a6a255acc1f42e))
* unexpected behavior of `c[ia][wW]` ([#67](https://github.com/jeffreytse/zsh-vi-mode/issues/67)) ([770c7aa](https://github.com/jeffreytse/zsh-vi-mode/commit/770c7aadf162ca6338a095c33eeddd721fcbb9c8))
* unexpected behavior of backspace key in `R` mode ([#74](https://github.com/jeffreytse/zsh-vi-mode/issues/74)) ([bd32c19](https://github.com/jeffreytse/zsh-vi-mode/commit/bd32c198fe977c274b77dc5b62fb247ae3dbb1df))
* unexpected behavior of replacing by `R` ([#73](https://github.com/jeffreytse/zsh-vi-mode/issues/73)) ([107750e](https://github.com/jeffreytse/zsh-vi-mode/commit/107750e101ccd9f25dc6f11ea156dce7b1a88bf1))
* wrong selection region when changing between visual modes ([#66](https://github.com/jeffreytse/zsh-vi-mode/issues/66)) ([fded366](https://github.com/jeffreytse/zsh-vi-mode/commit/fded366105887e1461eb976e7e015c5baa8003c5))

### ⚡ Performance

* better aspect of `after_select_vi_mode` commands ([dbe2323](https://github.com/jeffreytse/zsh-vi-mode/commit/dbe23236747318eda29fa68b09a694f254767823))
* better oppend mode cursor in range operations ([baee8e7](https://github.com/jeffreytse/zsh-vi-mode/commit/baee8e73408e34843be31d563328252188dbfa2e))
* better readkey timeout initialization ([3215ecc](https://github.com/jeffreytse/zsh-vi-mode/commit/3215ecccf76b302656d09c81244364d4725d38d0))
* better repeating navigation ([#63](https://github.com/jeffreytse/zsh-vi-mode/issues/63)) ([5d279fc](https://github.com/jeffreytse/zsh-vi-mode/commit/5d279fcb3146194ecf87fa6725ba00431efbe224))

## [0.8.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.7.0...v0.8.0) (2021-03-16)


### ✨ Features

* auto correct unsupported readkey engine ([179dff3](https://github.com/jeffreytse/zsh-vi-mode/commit/179dff32f0548c407602592562b6794439bace05))
* change default key timeout to 0.4s ([eb46222](https://github.com/jeffreytse/zsh-vi-mode/commit/eb462223031134ade85008ac30931260479f342c))
* set the default readkey engine to NEX engine ([b773664](https://github.com/jeffreytse/zsh-vi-mode/commit/b773664f18a5221ccf437f0ab9a5516c810eb540))
* stroking `ctrl-v` again to exit visual mode ([#55](https://github.com/jeffreytse/zsh-vi-mode/issues/55)) ([f78e936](https://github.com/jeffreytse/zsh-vi-mode/commit/f78e9362cce7073c343c4b11512f65f4ae09dac5))
* support disabling the cursor style feature ([#21](https://github.com/jeffreytse/zsh-vi-mode/issues/21)) ([48c7d66](https://github.com/jeffreytse/zsh-vi-mode/commit/48c7d66f10c911e82a8e9c1a07a048c36ea313aa))
* support history beginning search ([dfa6f0b](https://github.com/jeffreytse/zsh-vi-mode/commit/dfa6f0b150c0e641b46917c66626bfdd37285b82))
* support line initial mode ([#22](https://github.com/jeffreytse/zsh-vi-mode/issues/22)) ([88db808](https://github.com/jeffreytse/zsh-vi-mode/commit/88db808d20b546fb067cedd3457fc6f666db79a4))
* support the new readkey engine NEX ([9250324](https://github.com/jeffreytse/zsh-vi-mode/commit/925032449229e50d6ce2ac157676f5626d9bfa36))

### 🐛 Bug Fixes

* `[cdy]<count>` does not work ([#32](https://github.com/jeffreytse/zsh-vi-mode/issues/32)) ([df675da](https://github.com/jeffreytse/zsh-vi-mode/commit/df675da7cac94f99e7e46f2a9789cdbcdbe8ed9a))
* `cw` get the unexpected behavior ([#48](https://github.com/jeffreytse/zsh-vi-mode/issues/48)) ([8b56c04](https://github.com/jeffreytse/zsh-vi-mode/commit/8b56c04837827098b112e6f3616432d758c1a8c6))
* `dw` or `yw` includes the newline character ([#53](https://github.com/jeffreytse/zsh-vi-mode/issues/53)) ([a5a5ac4](https://github.com/jeffreytse/zsh-vi-mode/commit/a5a5ac4a6094835c7ef4873e5de8a22e231ada70))
* binding ctrl-<space> does not work ([#57](https://github.com/jeffreytse/zsh-vi-mode/issues/57)) ([d354b6d](https://github.com/jeffreytse/zsh-vi-mode/commit/d354b6d85e1d82f5a9f5246ff99aa78b86fc5c22))
* binding escape key causes corruption ([#56](https://github.com/jeffreytse/zsh-vi-mode/issues/56)) ([4385929](https://github.com/jeffreytse/zsh-vi-mode/commit/4385929339e65d8610e80757522848813f5dee83))
* correct the ctrl-w behavior in insert mode ([#37](https://github.com/jeffreytse/zsh-vi-mode/issues/37)) ([2f62856](https://github.com/jeffreytse/zsh-vi-mode/commit/2f628563908538e27135bd3499a4b538e9d4c09f))
* cursor style compatibility in the term of vim ([#41](https://github.com/jeffreytse/zsh-vi-mode/issues/41)) ([4948c06](https://github.com/jeffreytse/zsh-vi-mode/commit/4948c06e562c75b6c73b0189424e3450299d5829))
* empty EDITOR causes editing line corruption ([45cbbe1](https://github.com/jeffreytse/zsh-vi-mode/commit/45cbbe1880cee2e46b5e4e200712c7cce9a80c93))
* entering insert mode triggers bell wrongly ([#31](https://github.com/jeffreytse/zsh-vi-mode/issues/31)) ([67ffa24](https://github.com/jeffreytse/zsh-vi-mode/commit/67ffa24cea91fb2c67e97b85976b0d4bdfe39550))
* increasing or decreasing an empty line causes an error ([#54](https://github.com/jeffreytse/zsh-vi-mode/issues/54)) ([d665295](https://github.com/jeffreytse/zsh-vi-mode/commit/d665295dceb86cfefd546e538e7c1bf53a4a8826))
* initial line mode causes the line to disappear ([#28](https://github.com/jeffreytse/zsh-vi-mode/issues/28)) ([9e9e351](https://github.com/jeffreytse/zsh-vi-mode/commit/9e9e351c9f01e2d3b2b39012f1a06ff743ebdc9b))
* key combo `<ESC><key>` in normal mode was stuck ([#39](https://github.com/jeffreytse/zsh-vi-mode/issues/39)) ([c8dbc69](https://github.com/jeffreytse/zsh-vi-mode/commit/c8dbc6910f0a51c76e0e750cc1187ce0c0b706e3))
* mktemp permission denied on MacOS ([#44](https://github.com/jeffreytse/zsh-vi-mode/issues/44)) ([b210f43](https://github.com/jeffreytse/zsh-vi-mode/commit/b210f436f1b9307d92135b9da8d42eb67234c052))
* nested calling zvm_readkeys ([#34](https://github.com/jeffreytse/zsh-vi-mode/issues/34)) ([8b16025](https://github.com/jeffreytse/zsh-vi-mode/commit/8b16025d893e6fafc71fbaf326af3de5b1601469))
* space key has not been escaped ([#43](https://github.com/jeffreytse/zsh-vi-mode/issues/43)) ([04e9b96](https://github.com/jeffreytse/zsh-vi-mode/commit/04e9b96e705f9142e35e0149a08a764f5a7f26c3))
* surround does not work ([#8](https://github.com/jeffreytse/zsh-vi-mode/issues/8)) ([9a2bc09](https://github.com/jeffreytse/zsh-vi-mode/commit/9a2bc0955c7fa61d276822666c493a122cc4b0bb))
* vi mode was stuck after stroking `c<key>` ([#40](https://github.com/jeffreytse/zsh-vi-mode/issues/40)) ([41bb661](https://github.com/jeffreytse/zsh-vi-mode/commit/41bb6618a8e928d7041a5b59fa339569c67c4d80))
* warning about input not from a terminal ([#45](https://github.com/jeffreytse/zsh-vi-mode/issues/45)) ([4acfefc](https://github.com/jeffreytse/zsh-vi-mode/commit/4acfefc1ced38b2187cecb5b34d568ea600458a4))
* weird behavior after substituting line ([#26](https://github.com/jeffreytse/zsh-vi-mode/issues/26)) ([bd5132a](https://github.com/jeffreytse/zsh-vi-mode/commit/bd5132a3f2906983584ff91e3b281e0b46f37b54))
* weird behavior after typing `C` from normal mode ([#27](https://github.com/jeffreytse/zsh-vi-mode/issues/27)) ([4e9e1aa](https://github.com/jeffreytse/zsh-vi-mode/commit/4e9e1aa8e508e6d895edac7eacdd8e4478907c3c))
* wrong paste when cursor is at an empty line ([#30](https://github.com/jeffreytse/zsh-vi-mode/issues/30)) ([adce295](https://github.com/jeffreytse/zsh-vi-mode/commit/adce2956a2b9f6f764dcdfae10edf658e789eab8))
* wrong variable name breaks the whole plugin ([#23](https://github.com/jeffreytse/zsh-vi-mode/issues/23)) ([b076839](https://github.com/jeffreytse/zsh-vi-mode/commit/b0768395b8d07eb17cbcb1c15f1b79ca49d3c9a1))

### ⚡ Performance

* auto restore cursor to user default ([#35](https://github.com/jeffreytse/zsh-vi-mode/issues/35)) ([2d15511](https://github.com/jeffreytse/zsh-vi-mode/commit/2d1551102a5d4d86f3e10c71d080b739e4e0948f))

## [0.7.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.6.0...v0.7.0) (2021-02-18)


### ✨ Features

* avoid sourcing plugin multiple times ([cd50109](https://github.com/jeffreytse/zsh-vi-mode/commit/cd50109429689f8a6fa52a070e0956bfba3b0b1a))
* support editing current command line in vim ([3c81aa5](https://github.com/jeffreytse/zsh-vi-mode/commit/3c81aa56ac3b9b65dde58e6997bbe6d29cd422f1))

### 🐛 Bug Fixes

* adding surrounds with space does not work ([41c83a4](https://github.com/jeffreytse/zsh-vi-mode/commit/41c83a488457830718778d695d1017289cde4816))
* clear highlight does not work correctly ([1bd7930](https://github.com/jeffreytse/zsh-vi-mode/commit/1bd7930ee89fc0626b94670ce247d2c66b8f3e88))
* correct cursor position on pasting before ([7d22e00](https://github.com/jeffreytse/zsh-vi-mode/commit/7d22e00668b22e153aaf22c8a72611373db458a8))
* correct the cursor position after yanking ([a4ab116](https://github.com/jeffreytse/zsh-vi-mode/commit/a4ab116ed6005e579b17f2d16b56b6712800b9f6))
* correct the hightlight of putting after ([914de5e](https://github.com/jeffreytse/zsh-vi-mode/commit/914de5e9050a8f18e2c56db90f5fe8de4b75bcf1))
* delete or change an inner word incorrectly ([#10](https://github.com/jeffreytse/zsh-vi-mode/issues/10)) ([20c7e76](https://github.com/jeffreytse/zsh-vi-mode/commit/20c7e767ef48faf770d561bb059b537283caf6ec))
* highlight was not cleared ([7b6a137](https://github.com/jeffreytse/zsh-vi-mode/commit/7b6a137d016cb148e2b69b5a7d4b9a60971664a7))
* no widgets for finding empty prefix keys ([6d10729](https://github.com/jeffreytse/zsh-vi-mode/commit/6d107295c4210c7a3b2fdb1976e0d4e52b16ecc5))
* some weird issue about reset prompt ([f8bd62c](https://github.com/jeffreytse/zsh-vi-mode/commit/f8bd62c58ffd1d9218b8a29d6c5d15998fca34b0))
* some wrong highlighting issues ([3355779](https://github.com/jeffreytse/zsh-vi-mode/commit/33557790e1474bcbec97a01e535277c5e5bd29c9))
* the reset prompt compatibility issue ([#7](https://github.com/jeffreytse/zsh-vi-mode/issues/7)) ([768255d](https://github.com/jeffreytse/zsh-vi-mode/commit/768255d6814e4916845aea05b03ef062d26e9be2))
* vi substitution causes wrong prompt reset ([7f0137a](https://github.com/jeffreytse/zsh-vi-mode/commit/7f0137ae9a3c57d9520a902410485f62dfd5a812))
* weird behavior in visual mode ([0242cb0](https://github.com/jeffreytse/zsh-vi-mode/commit/0242cb097470174470194752021225d1cbae7d44))
* weird performance issue on lazy keybindings ([c58117b](https://github.com/jeffreytse/zsh-vi-mode/commit/c58117b9099a0339602ec37d6c8878248ba8c119))
* wrong highlight for pasting line ([40303ff](https://github.com/jeffreytse/zsh-vi-mode/commit/40303ff567a65431909c9c9529f6d3fb31e7a433))
* wrong selection range ([cc91769](https://github.com/jeffreytse/zsh-vi-mode/commit/cc91769a63ae8c1f7b37582c41eacbb1af8b474e))

### ⚡ Performance

* better check if a command is existed ([5d55b2b](https://github.com/jeffreytse/zsh-vi-mode/commit/5d55b2be87d9c12239e7edc9bec1acdbd06bfaa8))
* better highlighting for visual mode ([a8b75c2](https://github.com/jeffreytse/zsh-vi-mode/commit/a8b75c206a10afade2af0d2eb060cc481a5dab43))
* better performance of binding key ([e82905a](https://github.com/jeffreytse/zsh-vi-mode/commit/e82905a2b544e6d33d3153ed457799bdef0d510b))
* optimize `zvm_update_highlight` function ([c1c4f6d](https://github.com/jeffreytse/zsh-vi-mode/commit/c1c4f6d3627927dbfa2da80d3856832efc4a5f18))

## [0.6.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.5.0...v0.6.0) (2021-01-25)


### ✨ Features

* provide a mechanism to execute extra commands ([d293a4e](https://github.com/jeffreytse/zsh-vi-mode/commit/d293a4ed838d0fc912e366f7b39d5329418f5444))
* support custom escape key ([9cfff9e](https://github.com/jeffreytse/zsh-vi-mode/commit/9cfff9eea4255dea77bee70ff43f1fd1a572230d))
* support increasement and decreasement ([316c97a](https://github.com/jeffreytse/zsh-vi-mode/commit/316c97aab154a878e71deed88c8261ad4df0e327))
* support lazy loading to improve startup speed ([aad07d8](https://github.com/jeffreytse/zsh-vi-mode/commit/aad07d8bc4197d6a1e4458fe29fb31cb451f7dad))
* support setting cursor style ([f9b508d](https://github.com/jeffreytse/zsh-vi-mode/commit/f9b508dc237df2179ef3ddba09e5b3091b031a95))
* support switching between `and` and `or` ([268245c](https://github.com/jeffreytse/zsh-vi-mode/commit/268245c1c5b880a594ec4ea1fdbe0afd49082608))
* support switching equal sign for conditions ([c4469b1](https://github.com/jeffreytse/zsh-vi-mode/commit/c4469b14f7377f86b8a1213f6249d594d52e8001))
* support switching month keyword ([dcc727a](https://github.com/jeffreytse/zsh-vi-mode/commit/dcc727aef36fae869d47350bc5745ed14bfab7d5))
* support switching the operator keyword ([53fa19e](https://github.com/jeffreytse/zsh-vi-mode/commit/53fa19e758af85b0f6367d29cc10efca62f1e672))
* support switching weekday keyword ([ae92109](https://github.com/jeffreytse/zsh-vi-mode/commit/ae9210915700fb550d0b69ecfd92769412a152f0))
* supprot switching T to F in boolean ([8e81cdc](https://github.com/jeffreytse/zsh-vi-mode/commit/8e81cdc3a5938e0b05f3750dd67af3d60605dd78))

### 🐛 Bug Fixes

* append surrounds not working in s-prefix mode ([51bb8b6](https://github.com/jeffreytse/zsh-vi-mode/commit/51bb8b6c11035e532a034e1daf0510d756aeae11))
* cursor style does not update ([3efb956](https://github.com/jeffreytse/zsh-vi-mode/commit/3efb9568ff95a5a9f63d7f0afbf95f23f46fcd5e))
* cursor style does not update in tmux over ssh ([63cd274](https://github.com/jeffreytse/zsh-vi-mode/commit/63cd27432540168b3a4faf7bc2d31ed2aff604c5))
* highlighting problem on changing surrounds ([4d879db](https://github.com/jeffreytse/zsh-vi-mode/commit/4d879db1282fdac27bb9c07e03b65733a9f9d174))
* hilighting of pasting line not disapearing ([8925a1b](https://github.com/jeffreytse/zsh-vi-mode/commit/8925a1b4414596b305d4e2d8a31b7dd44461d349))
* redraw highlight for vi paste not working ([1e345e5](https://github.com/jeffreytse/zsh-vi-mode/commit/1e345e54ca5c230384883990575886addc5cebb9))
* some weird behaviors in visual line mode ([0bcfe76](https://github.com/jeffreytse/zsh-vi-mode/commit/0bcfe7625fa97a27e853bff453551f8ea8b54d85))
* switching boolean keyword not working ([0133061](https://github.com/jeffreytse/zsh-vi-mode/commit/0133061935b0bd18f7e86df8fcb77ad1ffd1bb56))
* the boundary of select non-word ([d13bfee](https://github.com/jeffreytse/zsh-vi-mode/commit/d13bfeead7f06c43465c63979f25912ff1cb2aaa))
* up/down/opp case broke the visual mode ([073210b](https://github.com/jeffreytse/zsh-vi-mode/commit/073210b89238d33daba6a69918fd4df4298adfb8))

## [0.5.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.4.0...v0.5.0) (2021-01-08)


### ✨ Features

* better exchange point(cursor) and mark ([5eb9f1d](https://github.com/jeffreytse/zsh-vi-mode/commit/5eb9f1deb49499ee650a317ad2bd26f60b84647f))
* support put cutbuffer highlight ([257a486](https://github.com/jeffreytse/zsh-vi-mode/commit/257a48623b76de191abcee27993d298070e10b53))
* support substituting surround text object ([ea597a2](https://github.com/jeffreytse/zsh-vi-mode/commit/ea597a2ec6c18c2f8d834a4f986eb493f76f6c75))
* support visual-line highlighting ([f7a2a5e](https://github.com/jeffreytse/zsh-vi-mode/commit/f7a2a5e10a187512c48f15ccf592c03943551ec4))

### 🐛 Bug Fixes

* change surrounds not working ([6b5476f](https://github.com/jeffreytse/zsh-vi-mode/commit/6b5476fc7126db2094d8b0e4a89e0f83a46cf053))
* change whole line not working ([7c52e37](https://github.com/jeffreytse/zsh-vi-mode/commit/7c52e37acea440fc7466d495dfe7c9de6afe6798))
* highlight of visual line not disappearing ([b0ea270](https://github.com/jeffreytse/zsh-vi-mode/commit/b0ea2705535541842c6f0fefeed2b3006085ff50))
* input `^` under the insert mode was corrupted ([b3f4c83](https://github.com/jeffreytse/zsh-vi-mode/commit/b3f4c8377d15ee859b918cbb686615a6380c54d6))
* lack of one line deleted in visual line mode ([0b352f6](https://github.com/jeffreytse/zsh-vi-mode/commit/0b352f60ff4cc7ac549961ef3fc821d5df0f81c7))
* prompt not redraw when changing keymap ([#2](https://github.com/jeffreytse/zsh-vi-mode/issues/2)) ([27f86fb](https://github.com/jeffreytse/zsh-vi-mode/commit/27f86fb60d7dd6713b032189ba4d4eb1052a133e))
* region highlight could be wrongly removed ([8a134db](https://github.com/jeffreytse/zsh-vi-mode/commit/8a134db52ee16e138493a06dd38784a0d6cce27c))
* set ZVM_KEYTIMEOUT not working ([32b778b](https://github.com/jeffreytse/zsh-vi-mode/commit/32b778b51174d1b953bc7b2df6b061ca90f1b8ac))
* some situations that prompt wrongly or not redraw ([0b1a842](https://github.com/jeffreytse/zsh-vi-mode/commit/0b1a842e80e6c1f7d34f7202d8c8044b503b2020))
* the cursor position after exiting insert mode ([c1c51a8](https://github.com/jeffreytse/zsh-vi-mode/commit/c1c51a853d428bd5c46f2622a8b46c561367b612))
* the local `cat` command not working ([#3](https://github.com/jeffreytse/zsh-vi-mode/issues/3)) ([046de1c](https://github.com/jeffreytse/zsh-vi-mode/commit/046de1c47cf03d97ba4c8c58e91d7ae4b3c8933f))
* the weird confict with the `starship` plugin ([37b132d](https://github.com/jeffreytse/zsh-vi-mode/commit/37b132df7610a373d3f513f39713b6f73b6af04b))
* wrong `iw` and `aw` range in default handler ([9af0f39](https://github.com/jeffreytse/zsh-vi-mode/commit/9af0f3931e8d5c023b98d327b2713a04399bc07e))

### ⚡ Performance

* better yank/delete/change functionality ([12dee54](https://github.com/jeffreytse/zsh-vi-mode/commit/12dee544190d981409ee711825161748b20dfc20))
* better zvm_define_widget function performance ([0b1aec6](https://github.com/jeffreytse/zsh-vi-mode/commit/0b1aec6567770bcf78ca5584888a12b5cff293dc))
* optimize and improve the startup speed ([b74c0df](https://github.com/jeffreytse/zsh-vi-mode/commit/b74c0dfc712593b14c4dff6449e58623d7dc7b8f))
* optimize the zvm_find_bindkey_widget function ([e1155bf](https://github.com/jeffreytse/zsh-vi-mode/commit/e1155bf5ee44e6a0bf7e13707bda346536fd9899))

## [0.4.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.3.0...v0.4.0) (2020-12-31)


### ✨ Features

* better keybindings for key response speed ([ca7e3ee](https://github.com/jeffreytse/zsh-vi-mode/commit/ca7e3ee34b32c052332260a19207d921b792fd10))
* support `ys` keybinding for adding surrounds ([2f7bed0](https://github.com/jeffreytse/zsh-vi-mode/commit/2f7bed0a90dad867e2bee5afe2d7d709a23a3ccb))
* support deleting surround object ([f86d725](https://github.com/jeffreytse/zsh-vi-mode/commit/f86d72514acaedb3498039b1eaee3949fe6fa816))
* support switching surround bindkey mode ([2d9080c](https://github.com/jeffreytse/zsh-vi-mode/commit/2d9080cb9a7439cccfcc05e16c1f70f146069511))
* support yank/change surround text object ([53c75d8](https://github.com/jeffreytse/zsh-vi-mode/commit/53c75d89e437b6e7c9f58430e0806a551d9e1a0b))
* supports changing the case of surround text ([a73ec0b](https://github.com/jeffreytse/zsh-vi-mode/commit/a73ec0b7a0f22fe20d79c31c62965848b9d0374b))
* supports moving around the surrounds ([0f43027](https://github.com/jeffreytse/zsh-vi-mode/commit/0f430271e331e1c806ca1a4eb40b255b69cc8005))

### 🐛 Bug Fixes

* correct the function return value ([722b0a8](https://github.com/jeffreytse/zsh-vi-mode/commit/722b0a8007cc504c5e6eeeb0b9184fc09a95928e))
* read keys of surround quotes not working ([5118125](https://github.com/jeffreytse/zsh-vi-mode/commit/511812597105789e46376a80b3d99df1ca46d8d4))
* surround of double quotes not working ([15f60b1](https://github.com/jeffreytse/zsh-vi-mode/commit/15f60b1fff3d715c97f556de812705384cf05a8d))
* the grep compatibility issue on MacOS ([#1](https://github.com/jeffreytse/zsh-vi-mode/issues/1)) ([34c1a47](https://github.com/jeffreytse/zsh-vi-mode/commit/34c1a47f6535ecd7fdae04f6dec9827ecea6fbba))
* unexpected and weird readkeys behavior ([cde549d](https://github.com/jeffreytse/zsh-vi-mode/commit/cde549d8230a07116054e7e685e0ea607c842465))
* wrong cursor position after exiting insert mode ([e22f100](https://github.com/jeffreytse/zsh-vi-mode/commit/e22f100051909edfd69e77e7a4415a2917de5e08))
* wrong region highlight ([50c7490](https://github.com/jeffreytse/zsh-vi-mode/commit/50c74905ff48642de264f5e9c24dd399ac5f6d89))

### ⚡ Performance

* better handling for keybindings ([c0d1f66](https://github.com/jeffreytse/zsh-vi-mode/commit/c0d1f6633e663570a3f28233a4856faa15f84a99))

## [0.3.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.2.0...v0.3.0) (2020-12-15)


### ✨ Features

* supports whitespace surround ([7a0778e](https://github.com/jeffreytse/zsh-vi-mode/commit/7a0778e2e9d8bd198be46e32f89ed515efc68c5b))

### 🐛 Bug Fixes

* add surround for selection not working ([2b88b63](https://github.com/jeffreytse/zsh-vi-mode/commit/2b88b63a33bc56513eec4ed3dc0a43bd583e4b80))
* configure plugin not working ([2f6b6ce](https://github.com/jeffreytse/zsh-vi-mode/commit/2f6b6ce916e0615321775b896c8f297e349a71c3))
* highlights are not turned off properly ([5d244b7](https://github.com/jeffreytse/zsh-vi-mode/commit/5d244b768970f3b7966c56b325ad2ebfe2ddcece))
* use ESC to exit to change surround not working ([fd9d0c3](https://github.com/jeffreytse/zsh-vi-mode/commit/fd9d0c30459f5f1cf572df9577a5b5d7f7a5c4ba))

## [0.2.0](https://github.com/jeffreytse/zsh-vi-mode/compare/v0.1.0...v0.2.0) (2020-12-15)


### ✨ Features

* supports paste in visual surround mode ([7c7fcb5](https://github.com/jeffreytse/zsh-vi-mode/commit/7c7fcb5ef6cd56609087617edf561d5e9a8b7ad7))
* supports surround objects ([123939f](https://github.com/jeffreytse/zsh-vi-mode/commit/123939fd363c606c6b01b04ffb46d791fe43aaa8))

### 🐛 Bug Fixes

* cursor backward when exiting insert mode ([b995c34](https://github.com/jeffreytse/zsh-vi-mode/commit/b995c344f5a7fe000c8540ffc037d7323d44565b))

## 0.1.0 (2020-12-13)


### ✨ Features

* add FUNDING.yml file ([8a79c64](https://github.com/jeffreytse/zsh-vi-mode/commit/8a79c644a6c0525140ead7910c7f619c265f8626))
* add standard plugin entry file ([2958aa7](https://github.com/jeffreytse/zsh-vi-mode/commit/2958aa7c39f6831df3583719a52d36036e2d6b8e))
* add vi mode core file ([6824167](https://github.com/jeffreytse/zsh-vi-mode/commit/6824167cf718071b0b1e465c556e15ee0f48d022))
* supports display version information ([83de7c5](https://github.com/jeffreytse/zsh-vi-mode/commit/83de7c5bc84cd6d25fcf8122885dd59eb425266f))

### ⚡ Performance

* better compatibility with other plugins ([dcc6ab8](https://github.com/jeffreytse/zsh-vi-mode/commit/dcc6ab862403effe855a67f2ad1b8deb54026edc))
