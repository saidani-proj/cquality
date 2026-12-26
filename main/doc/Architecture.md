# Architecture

## Overview

`cquality` is a Bash CLI that runs a SonarQube container with a reproducible
configuration. There is no compiler and no runtime framework: the program is a
set of shell scripts, and Docker is the only service it depends on.

A configuration is a directory containing three archives:

```
ROOT_CONFIG/CONFIG_NAME/
├── conf.tar.gz
├── extensions.tar.gz
└── data.tar.gz
```

`config save` exports them from a container, and `config load` (or `new`)
copies them back into a container. The separate `run.tar.gz` archive contains
the restore script executed inside the container.

## Request flow

```
cquality COMMAND [OPTIONS]
        │
        ▼
src/bin/cquality.sh          dispatcher: VERSION, --verbose, --id, command lookup
        │ exec
        ▼
src/commands/<command>.sh      argument parsing and orchestration
        │ source
        ▼
src/bin/common.sh              logging, Docker checks, validation, confirmation
src/bin/config.sh              configuration save/load/list/remove logic
        │ docker / tar / gzip
        ▼
Docker container  +  ROOT_CONFIG/CONFIG_NAME/*.tar.gz
```

The dispatcher extracts global options (`--verbose` and `--id`) before
dispatching. The container name defaults to `cquality`; with `--id ID` (or
`CQUALITY_ID=ID`), it becomes `cquality-ID`. It is honored by
every command (`new`, `factory`, `config`, `start`, `stop`, `restart`, `status`
and `logs`, as well as `cquality-uninstall`, which removes the container by
default unless `--keep-data` is passed).

## Repository layout

| Path | Role |
| ---- | ---- |
| `VERSION` (repository root) | Single source of truth for the cquality version, read by the dispatcher, build scripts, installer and release workflow. |
| `src/bin/` | Dispatcher (`cquality.sh`), uninstaller payload, and shared libraries (`common.sh`, `config.sh`). |
| `src/commands/` | One script per public command, plus internal helpers: `copy-from-container.sh`, `archive-config.sh`, `copy-to-container.sh`. |
| `src/docker/` | `run.sh` executed inside the container, `archive-run.sh` build helper, and the generated `run.tar.gz`. |
| `src/` | `build.sh`, `install.sh`, `uninstall.sh`. |
| `dist/` | Release builder, installer template, generated archive, versioned installer and versionless `cquality-install.sh` symlink. |
| `tests/` | `CASES.yaml`, test generator, harness, mock Docker and generated cases. |
| `doc/` | [User manual](User-manual.md) and this architecture document. |
| `.github/workflows/cquality-build+test.yml` (repository root) | Lint, build and test pipeline. |
| `Makefile` | `build`, `dist`, `test` and `lint` shortcuts. |

The runtime payload layout (`bin/`, `commands/` and `docker/` are siblings) is
shared by the source tree's `src/` directory, the release archive and the
installed tree. The source tree keeps `VERSION` at the repository root, while
release staging and installation place a copy next to the payload.

## Installed layout

```
~/.local/lib/cquality/
├── VERSION
├── bin/            cquality.sh, cquality-uninstall.sh, common.sh, config.sh
├── commands/       public commands and internal helpers
└── docker/         run.tar.gz

~/.local/bin/cquality          -> ~/.local/lib/cquality/bin/cquality.sh
~/.local/bin/cquality-uninstall -> ~/.local/lib/cquality/bin/cquality-uninstall.sh
```

With `--system`, the same tree is installed under `/usr/local/lib/cquality`
with symlinks in `/usr/local/bin`.

## Command behavior

### `new ROOT_CONFIG [CONFIG_NAME]`

1. Parse options and validate the port, `CONFIG_NAME`, container name and Docker.
2. Unless `--no-verify`, check that the three `ROOT_CONFIG/CONFIG_NAME`
   archives exist.
3. Ask before replacing an existing container; non-interactive callers must
   use `--force`.
4. Stop and remove the old container, then create the new one with
   `--entrypoint bash IMAGE -c 'cd /opt/sonarqube && script=$(tar -xOf run.tar.gz run.sh) && eval "$script"'`
   and the `PORT:9000` mapping. The script is streamed out of the archive
   instead of extracted into `/opt/sonarqube`, which recent official images
   expose read-only to the container user.
5. Copy the configuration archives and `run.tar.gz` into the container.
6. Start the container (`-ai` in debug mode). An `ERR` trap removes a
   partially created container if any step fails.

### `factory`

Starts the official SonarQube image with its default configuration through
`docker run`, without copying custom archives.

### `config save ROOT_CONFIG [CONFIG_NAME]`

Creates `ROOT_CONFIG` if it does not exist, streams `conf`, `extensions` and
`data` from the container with `docker cp ... - | tar`, normalizes host
permissions, then creates `ROOT_CONFIG/CONFIG_NAME/*.tar.gz`. The regenerable
SonarQube runtime directories `data/web` (deployed plugins and web assets) and
`data/es9` (Elasticsearch indices) are excluded from the saved archive; they
are recreated from the image and the database at the next startup. The
temporary directory is removed by a trap, including on failure.

### `config load ROOT_CONFIG [CONFIG_NAME]`

Validates the configuration archives (unless `--no-verify`), then copies them
and the installed `run.tar.gz` into the container.

### `config list` / `config remove`

`config list` prints directories of `ROOT_CONFIG` that contain all three archives.
`config remove` validates the name and asks for confirmation, or accepts
`--force`/`--yes`.

### Lifecycle

`start`, `stop`, `restart`, `status` and `logs` are thin wrappers around the
matching Docker commands. `status` exits 1 when the container does not exist.

### `list`

Lists the existing cquality containers (`cquality` and `cquality-*`) using
`docker ps -a`, including stopped containers.

## Runtime restore

`src/docker/run.sh` runs inside the container before SonarQube starts:

1. It validates all three archives before touching any existing directory.
2. It grants owner write access to `SONARQUBE_HOME` and the configuration
   directories when the image ships them read-only (mode 550).
3. It extracts each archive into a temporary directory, stages the payload,
   clears the target directory contents (without removing volume mount points
   such as `data` and `extensions`), and copies the staged payload into place.
4. It delegates to the image's `./bin/run.sh` when present, otherwise to
   `/opt/sonarqube/docker/entrypoint.sh` used by current official images.

This staging is the key safety property: an invalid or truncated archive cannot
leave the container with a half-replaced configuration.

## Uninstall

`cquality-uninstall` removes the installed command and program files. It also
removes the container (default `cquality`, or `cquality-ID` with `--id`) by
default; pass `--keep-data` to leave the container in place. Docker images are
never removed. `--dry-run` previews the removal, and `--force`/`--yes` skips
confirmation.

## Safety and error handling

- Every script under `src/` uses `set -euo pipefail`.
- `die` writes to stderr and exits 1; `warn` reports non-fatal problems;
  `verbose` is enabled by `--verbose` or `CQUALITY_VERBOSE=1`.
- Ports must be in 1-65535. `CONFIG_NAME` rejects empty values, `.`, `..`,
  slashes and characters outside `A-Z a-z 0-9 . _ -`.
- Container names must start with a letter or digit and use only letters,
  digits, `.`, `_` and `-`; the default is `cquality`, and `--id ID`
  produces `cquality-ID`.
- Replacement and removal ask for confirmation on a TTY. Non-interactive
  callers must pass `--force`/`--yes`.
- Temporary directories use `XDG_RUNTIME_DIR` when available and are always
  cleaned up by traps.
- `--no-verify` is an explicit opt-out from archive/container validation, for
  advanced recovery scenarios.

## Versioning and release

`VERSION` at the repository root is the single source of truth. The
dispatcher, build scripts, installer and release workflow all read it, and the
release archive stages a copy at its root.

- `src/build.sh` checks the repository-root `VERSION`, runs `bash -n` on every
  script, runs ShellCheck and `shfmt -d -i 4 -ci` when available, then rebuilds
  `docker/run.tar.gz`.
- `dist/build.sh` reads the repository-root `VERSION` and stages `bin/`,
  `commands/`, `docker/`, `VERSION`, `install.sh` and `uninstall.sh`, then
  creates the release archive with stable tar metadata and `gzip -9n` so builds
  are reproducible. It also creates the self-contained versioned installer and
  a versionless `cquality-install.sh` symlink to it, published for the stable
  `releases/latest/download/cquality-install.sh` link.
- The installer decodes the archive embedded in its here-document, both when
  run from disk and when piped through `curl` to bash.

## Tests and CI

- `tests/CASES.yaml` describes the cases as a tree. `generate.py` creates one
  script per leaf and removes stale scripts.
- `tests/lib.sh` stages the runtime layout and puts a mock Docker in `PATH`;
  `docker_mock.sh` records calls, tracks container state and simulates
  `docker cp`. Docker is not required to run the suite.
- Install/uninstall and distribution tests exercise the real scripts,
  including the `curl | bash` path against a `file://` release URL.
- `make lint`, `make dist` and `make test` are the local entry points. CI runs
  the same three steps on every push and pull request.

## Conventions

- Public commands live in `src/commands/`; shared logic lives in `src/bin/`.
- `config save/load/list/remove` is the single public configuration API.
- `--image` selects the SonarQube image; `--id` selects the container id
  (the container is named `cquality-ID`), defaulting to the `cquality`
  container.
- User-facing messages go to stdout; errors and verbose traces go to stderr.
- Archives are validated before destructive operations, and replacements are
  staged before old data is removed.
