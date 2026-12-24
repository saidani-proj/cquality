SHELL := /usr/bin/env bash

.PHONY: help test lint dist clean

help:
	@echo "make test  - run the main and qstatus test suites"
	@echo "make lint  - lint the shell scripts"
	@echo "make dist  - build the release artifacts"
	@echo "make clean - remove generated build output"

test:
	$(MAKE) -C main test
	cd qstatus/app && ./mvnw -B verify
	cd qstatus/tests && python3 generate.py && ./run_all.sh

lint:
	$(MAKE) -C main lint
	shellcheck -x -S warning qstatus/src/*.sh qstatus/dist/build.sh
	shfmt -d -i 4 -ci qstatus/src qstatus/dist/build.sh qstatus/tests

dist:
	$(MAKE) -C main dist
	cd qstatus && ./dist/build.sh

clean:
	rm -rf qstatus/app/target
	rm -f qstatus/src/*.jar
	rm -f qstatus/dist/*.tar.gz qstatus/dist/*-install.sh
	rm -f main/dist/cquality-*.tar.gz main/dist/cquality-*-install.sh main/dist/cquality-install.sh
