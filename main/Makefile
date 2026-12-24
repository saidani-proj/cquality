PYTHON ?= python3
SHELLCHECK ?= shellcheck
SHFMT ?= shfmt
SHFMT_FLAGS ?= -i 4 -ci

.PHONY: build dist test lint

build:
	./src/build.sh

dist:
	./dist/build.sh

test:
	cd tests && $(PYTHON) generate.py && ./run_all.sh

lint:
	$(SHELLCHECK) -x $$(find src -name '*.sh' -type f | sort)
	$(SHFMT) -d $(SHFMT_FLAGS) $$(find src -name '*.sh' -type f | sort)
