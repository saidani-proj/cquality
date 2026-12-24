# Tests — qstatus source tooling (`qstatus/src`)

These tests cover the files around the Java app — `src/install.sh`,
`src/uninstall.sh`, `src/build.sh`, `src/qstatus.sh` and the `dist/`
packaging. The Java code in `app/` keeps its own JUnit suite in
`app/src/test`.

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

- `bash`, `coreutils` (`timeout`, `mktemp`, `realpath`, `stat`), `tar`, `curl`
  (only for the piped-installer test; skipped if absent)
- `python3` with the `yaml` module (PyYAML): `pip install pyyaml`
- `gzip` (used by `tar -czf`) and `base64` (used by `dist/build.sh`)
- **No Maven or Java toolchain is required**: `java` is replaced by a mock in
  `PATH`, and the staged `app/mvnw` is a mock Maven Wrapper script. The wrapper
  mock produces the expected jar, and the Java mock only checks that the
  launcher resolves it.

All tests run against a staged copy of `src/`, `dist/` and the Maven POM, with
a temporary `HOME` and a fake jar, so the repository is never modified.

## Linting

The shell scripts are checked with ShellCheck and `shfmt`:

```sh
shellcheck -x -S warning src/*.sh dist/build.sh
shfmt -d -i 4 -ci src dist/build.sh tests
```

From the repository root, `make lint` runs the same checks. The
`qstatus-build+test.yml` workflow runs the lint, the Maven suite and these shell
tests on every push and pull request.
