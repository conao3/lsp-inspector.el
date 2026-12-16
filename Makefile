## Makefile

all:

REPO_USER    := conao3
PACKAGE_NAME := lsp-inspector
REPO_NAME    := lsp-inspector.el

EMACS        ?= emacs
ELS          := $(PACKAGE_NAME).el

GIT_HOOKS    := pre-commit

##################################################

.PHONY: all git-hook help build test clean

all: git-hook help

git-hook: $(GIT_HOOKS:%=.git/hooks/%)

.git/hooks/%: git-hooks/%
	cp -a $< $@

help:
	$(info )
	$(info Commands)
	$(info ========)
	$(info   - make          # Install git-hook to your local .git folder)
	$(info   - make build    # Compile Elisp files)
	$(info   - make test     # Compile Elisp files and test $(PACKAGE_NAME))
	$(info )
	$(info Cleaning)
	$(info ========)
	$(info   - make clean    # Clean compiled files)
	$(info )
	$(info Only GNU Make and Emacs are required for build and test)
	$(info See https://github.com/$(REPO_USER)/$(REPO_NAME)#contribution)
	$(info )

##############################

%.elc: %.el
	$(EMACS) -Q --batch --eval '(setq byte-compile-error-on-warn t)' -f batch-byte-compile $<

##############################

build: $(ELS:%.el=%.elc)

test: build
	$(EMACS) -Q --batch -L . -l $(PACKAGE_NAME)-tests.el -f ert-run-tests-batch-and-exit

clean:
	rm -f $(ELS:%.el=%.elc)
