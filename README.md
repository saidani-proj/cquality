# cquality

Custom Quality For Continuous Integration.

This repository contains two complementary command-line tools built around
[SonarQube](https://www.sonarqube.org):

| Tool | Command | Purpose |
| ---- | ------- | ------- |
| [cquality](main/README.md) | `cquality` | Runs a SonarQube container with a custom, reproducible configuration. |
| [qstatus](qstatus/README.md) | `qstatus` | Checks SonarQube issues to gate a CI pipeline, with an optional HTML report. |

## Quick start

Install both tools directly from the GitHub release:

```bash
curl -fsSL https://github.com/saidani-proj/cquality/releases/download/v1.0.0/cquality-1.0.0-install.sh | bash
curl -fsSL https://github.com/saidani-proj/cquality/releases/download/v1.0.0/qstatus-1.0.0-install.sh | bash
```

The installer is self-contained: the release archive is embedded in it, so it
installs without downloading anything else. Pass `--system` to install for
every user on the machine:

```bash
curl -fsSL https://github.com/saidani-proj/cquality/releases/download/v1.0.0/cquality-1.0.0-install.sh | sudo bash -s -- --system
```

Then start SonarQube and check that it is ready:

```bash
cquality factory
qstatus --check
```

## Documentation

Each tool has its own README with requirements, installation details, the full
command and option reference, and examples:

- **cquality** — [main/README.md](main/README.md)
  - [User manual](main/doc/User-manual.md): full walkthrough from a first
    SonarQube run to reusable, named configurations.
  - [Architecture](main/doc/Architecture.md): repository layout, installed
    layout and command behavior.
- **qstatus** — [qstatus/README.md](qstatus/README.md)
  - [User manual](qstatus/doc/User-manual.md): options, exit codes and report generation.
  - [Architecture](qstatus/doc/Architecture.md): repository layout, installed
    layout and request flow.
  - [Code quality](qstatus/doc/Code-Quality.md): continuous integration setup.

## Development

From the repository root:

```bash
make test   # main and qstatus test suites
make lint   # ShellCheck and shfmt
make dist   # release artifacts
make clean  # remove generated build output
```

The qstatus Java application uses the Maven Wrapper in `qstatus/app`, so Maven
does not need to be installed for its build or tests. It requires Java 21 or
later; the jar is compiled for Java 21 and was verified locally with Temurin
OpenJDK 21.0.13.1. The shell suite needs `python3` with PyYAML; `make lint` needs
ShellCheck and `shfmt`. Releases are published by the workflow in
`.github/workflows/release.yml` when a `v*` tag is pushed.

## Contributing

See the [CONTRIBUTING.md](CONTRIBUTING.md) file for more details.

## License

This project is under the [**MIT License**](LICENSE).
