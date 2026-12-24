# Tests — cquality (`main`)

The test cases are described in [`CASES.yaml`](CASES.yaml) (tree of
`name` / `command` / `context` / `expect` / `children`).

## Running the tests

```sh
cd tests
python3 generate.py   # regenerates cases/*.sh from CASES.yaml
./run_all.sh
```

`generate.py` writes one script per leaf case and removes stale scripts whose
case no longer exists in `CASES.yaml`.

## Dependencies

- `bash`, `coreutils` (`timeout`, `mktemp`, `realpath`, `stat`), `tar`
- `python3` with the `yaml` module (PyYAML): `pip install pyyaml`
- **Docker is NOT required**: `docker` is simulated by `docker_mock.sh`
  (call log, container state and container filesystem), injected into `PATH`
  by `lib.sh`.

Functional command tests run against a staged copy of the layout shared by the
source tree and the installed release (`bin/`, `commands/`, `docker/` side by
side). Install/uninstall and distribution tests exercise the real scripts,
including running the installer piped to `bash` (the `curl | bash` path,
which uses the archive embedded in the installer).

From the repository root, `make test` regenerates and runs the suite, while
`make lint` runs ShellCheck and shfmt.
