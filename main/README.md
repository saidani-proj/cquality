# cquality

## About this project

**cquality** is a script helper that runs a [SonarQube](https://www.sonarqube.org) container
with a custom configuration, based on the official
[SonarQube Docker image](https://hub.docker.com/_/sonarqube).

It makes code-quality configurations reproducible: export the configuration of a SonarQube
instance (quality profiles, extensions, data) and replay the exact same state on any machine,
at any time.

## Requirements

- [Docker](https://docs.docker.com/engine/install/), required to run SonarQube
  containers. Configure Docker so it can be used by a non-root user by following
  the
  [Manage Docker as a non-root user](https://docs.docker.com/engine/install/linux-postinstall/#manage-docker-as-a-non-root-user)
  guide; otherwise run `cquality` commands with `sudo`.
- `bash`, standard coreutils (`mktemp`, `realpath`, `stat`, ...), `tar`, `gzip`
  and `base64`. The installer explicitly checks for `tar`, `gzip` and `base64`.
- `curl` or `wget` when fetching the release installer to pipe it to bash
  (`curl | bash`); the installer itself embeds the archive and downloads
  nothing.

## Installation

### From the GitHub release (recommended)

Download and run the installer from the release with a single command:

```bash
curl -fsSL https://github.com/saidani-proj/cquality/releases/latest/download/cquality-install.sh | bash
```

The installer is self-contained: the release archive is embedded in it, so it
installs without downloading anything else. Pass `--system` to install for
every user on the machine:

```bash
curl -fsSL https://github.com/saidani-proj/cquality/releases/latest/download/cquality-install.sh | sudo bash -s -- --system
```

Check the installation:

```bash
cquality --version
```

### Uninstall

Remove the installed command with `cquality-uninstall`, or
`sudo cquality-uninstall --system` for a system-wide installation. Use
`--dry-run` to preview the removal. Interactive runs ask for confirmation;
non-interactive callers must pass `--force`/`--yes`. By default the uninstaller
removes the installed files and the `cquality` container (Docker images are
kept); add `--keep-data` to keep the container, or `--id ID` to target the
`cquality-ID` container.

## Usage

```bash
cquality COMMAND [OPTIONS]
```

### Commands

| Command | Description |
| ------- | ----------- |
| `new ROOT_CONFIG [CONFIG_NAME]` | Start a new container using a custom configuration |
| `factory [OPTIONS]` | Start a new container using the factory configuration |
| `config save ROOT_CONFIG [CONFIG_NAME]` | Save the current container configuration to `ROOT_CONFIG/CONFIG_NAME` |
| `config load ROOT_CONFIG [CONFIG_NAME]` | Load `ROOT_CONFIG/CONFIG_NAME` into the container |
| `config list ROOT_CONFIG` | List the configurations available in `ROOT_CONFIG` |
| `config remove ROOT_CONFIG CONFIG_NAME` | Remove `ROOT_CONFIG/CONFIG_NAME` |
| `start [--debug]`       | Start a stopped container                                            |
| `stop`                  | Stop the running container                                           |
| `restart`               | Restart the container                                                |
| `status`                | Show the container status                                            |
| `logs [-f]`             | Show SonarQube logs (`-f` to follow)                                 |
| `list`                  | List available cquality containers                                   |

### Options

| Option         | Description                                              |
| -------------- | -------------------------------------------------------- |
| `--id [ID]` | Container id; the container is named `cquality-ID` (default: `cquality`) |
| `--image [N]`  | SonarQube image name (default: `sonarqube`)              |
| `--port [P]`   | Exposed port (default: `9000`)                           |
| `--limit [L]`  | Memory limit, for example `800m` (default: no limit)     |
| `--debug`      | Run in debug mode (default: no debug)                    |
| `--force`, `--yes` | Replace or remove without confirmation               |
| `--no-verify`  | Skip configuration and container validation              |
| `--verbose`    | Print detailed steps                                     |
| `--help`, `-h` | Print this help and quit                                 |
| `--version`, `-v` | Print the current version and quit                    |

`--id` can be placed before or after the command. The same id can be passed to
`new`, `factory`, `config`, `start`, `stop`, `restart`, `status` and `logs`; the
container is then named `cquality-ID`. Set `CQUALITY_ID=ID` to use
a container id by default in the current shell.

### Examples

```bash
# Start SonarQube with the factory configuration
cquality factory

# Give the container an id and use it with later commands
cquality new ROOT_CONFIG --id my-project
cquality --id my-project status

# Use a container id by default
export CQUALITY_ID=my-project
cquality logs -f

# Once the configuration is ready, save it to ROOT_CONFIG/default
cquality stop
cquality config save ROOT_CONFIG

# Replay the same configuration later
cquality new ROOT_CONFIG

# List available configurations
cquality config list ROOT_CONFIG

# Start with a named configuration and a memory limit
cquality new ROOT_CONFIG hotspot --limit 850m

# Start in debug mode
cquality new ROOT_CONFIG --debug

# Show status, logs and available containers
cquality status
cquality logs -f
cquality list

# Replace an existing container without confirmation
cquality new ROOT_CONFIG --force
```

A complete walkthrough (first run, quality profiles, configuration naming, hotspots,
memory limits, custom SonarQube versions) is available in
[User manual](doc/User-manual.md).

## Documentation

- [User manual](doc/User-manual.md): full scenario from a first SonarQube run to
  reusable, named configurations.
- [Architecture](doc/Architecture.md): repository layout, installed layout, command
  flows, runtime restore and build/release pipeline.

## Development

The runtime payload layout (`bin/`, `commands/` and `docker/` side by side) is
shared by the source tree and the installed release. The cquality version lives
in the repository-root `VERSION` file.

- `src/bin/`: dispatcher, uninstaller payload and shared helpers.
- `src/commands/`: command implementations (`new`, `factory`, `config`,
  `start`, `stop`, `restart`, `status`, `logs`, `list`).
- `src/docker/`: runtime payload (`run.sh`) and its reproducible archive.
- `src/install.sh`, `src/uninstall.sh`: install and uninstall entry points.
- `tests/`: functional test suite driven by `tests/CASES.yaml`.
- `dist/build.sh`: release archive and self-contained installer.

Build, lint and test from the `main/` directory:

```bash
make build   # refresh the runtime archive
make lint    # ShellCheck and shfmt
make test    # regenerate and run the test suite
make dist    # build dist/cquality-<version>.tar.gz and the installer
```

From the repository root, `make test`, `make lint` and `make dist` run the same
steps for both `main/` and `qstatus/`.

## Contributing

See the [CONTRIBUTING.md](../CONTRIBUTING.md) file for more details.

## License

This project is under the **MIT License**.
