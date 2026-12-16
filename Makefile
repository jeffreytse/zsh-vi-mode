# Developer tasks for zsh-vi-mode. Run `make help` for the list.

ZSH ?= zsh
# Extra options for the test runner, e.g. make test ARGS="-e nex -v"
ARGS ?=

.PHONY: help test test-unit test-behavior test-vim test-e2e perf coverage lint fixtures fixtures-check clean

help:
	@echo "make test            run every test layer (both readkey engines)"
	@echo "make test-unit       plain function tests, no terminal"
	@echo "make test-behavior   real zsh sessions in a pseudo-terminal"
	@echo "make test-vim        Vim behaviour cases checked against Neovim fixtures"
	@echo "make test-e2e        real terminals (tmux, GNU screen), skipped if absent"
	@echo "make perf            timing budgets: startup and key handling (one at a time)"
	@echo "make coverage        run the tests and list the functions none of them calls"
	@echo "make lint            zsh syntax check of the plugin and tests"
	@echo "make fixtures        regenerate tests/vim/*.expected with Neovim"
	@echo "make fixtures-check  fail if the fixtures are out of date"
	@echo "Pass runner options with ARGS, e.g. make test ARGS=\"-e nex -k yank -v\""

test: lint
	@$(ZSH) tests/run.zsh $(ARGS)

test-unit:
	@$(ZSH) tests/run.zsh $(ARGS) tests/unit

test-behavior:
	@$(ZSH) tests/run.zsh $(ARGS) tests/behavior

test-vim:
	@$(ZSH) tests/run.zsh $(ARGS) tests/vim

test-e2e:
	@$(ZSH) tests/run.zsh $(ARGS) tests/e2e

# One test at a time and verbose, so the timings are quiet and printed
perf:
	@$(ZSH) tests/run.zsh -j 1 -v $(ARGS) tests/perf

coverage:
	@$(ZSH) tests/coverage.zsh $(ARGS)

lint:
	@for f in zsh-vi-mode.zsh zsh-vi-mode.plugin.zsh tests/run.zsh tests/coverage.zsh tests/lib/*.zsh tests/vim/generate.zsh tests/*/*.test.zsh; do \
	  $(ZSH) -n "$$f" || exit 1; \
	done; echo "syntax ok"

fixtures:
	@$(ZSH) tests/vim/generate.zsh

fixtures-check:
	@$(ZSH) tests/vim/generate.zsh --check

clean:
	rm -rf tests/.deps
