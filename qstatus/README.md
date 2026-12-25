# qstatus

## About this project

**qstatus** is a command-line checker for [SonarQube](https://www.sonarqube.org)
issues. It queries a running SonarQube instance and exits with code `1` when
the project has issues at or above the configured severity, so it can gate a
continuous integration pipeline. Configuration or network failures exit `2`.

With `--report` it also generates an **HTML** report when issues are found,
using the analyzed source files to show a preview of each issue. When the check
passes, `--report` removes any previous report at the `--path` location so a
stale report is never left behind. It works side by side with the `cquality`
container from this repository (or any SonarQube instance) and must be run while
SonarQube is up.

The installed command is `qstatus`.

## Requirements

- **Java** 21 or later. The runnable jar is compiled with `--release 21`; build and
  tests were verified with Temurin OpenJDK 21.0.13.1, and the GitHub Actions
  workflows provision Temurin JDK 21.
- A running SonarQube instance (for example the `cquality` container).
- Standard Unix tools for installation and packaging: `bash`, coreutils
  (`mktemp`, `install`, `realpath`, `stat`), `tar`, `gzip` and `base64`.
  `curl` or `wget` is only needed to fetch the installer when it is piped from
  a URL; the archive is embedded in the installer.

## Installation

### From the GitHub release (recommended)

Download and run the installer from the release with a single command:

```bash
curl -fsSL https://github.com/saidani-proj/cquality/releases/latest/download/qstatus-install.sh | bash
```

The installer is self-contained: it installs the archive embedded in the file
both when run from disk and when piped through `curl`. Pass `--system` to
install for every user on the machine:

```bash
curl -fsSL https://github.com/saidani-proj/cquality/releases/latest/download/qstatus-install.sh | sudo bash -s -- --system
```

### Uninstall

Remove the installed commands with `qstatus-uninstall`, or
`sudo qstatus-uninstall --system` for a system-wide installation.

## Usage

```bash
qstatus [OPTIONS]
```

### Options

| Option                | Description                                                              |
| --------------------- | ------------------------------------------------------------------------ |
| `--help`, `-h`        | Print this help and quit                                                 |
| `--version`, `-v`     | Print the current version and quit                                       |
| `--url URL`           | SonarQube URL (default: `http://localhost:9000`)                         |
| `--token TOKEN`       | SonarQube administrator User Token (default: `$SONAR_USER_TOKEN`)              |
| `--config FILE`       | Read defaults from a properties file (see below)                         |
| `--check`, `-c`       | Wait for the SonarQube analysis queue to be idle (readiness check)       |
| `--count N`           | Number of attempts before failure (default: `20`)                        |
| `--sleep MS`          | Time in milliseconds between two attempts (default: `5000`)              |
| `--fail-on SEVERITY`  | Lowest severity that fails the check: `blocker`, `critical`, `major`, `minor` or `info` (default: `info`) |
| `--report`, `-r`      | Generate an HTML report; remove any previous report when no issue is found |
| `--path PATH`         | HTML report path and name (default: `sonarqube-issues.html`)             |
| `--project:KEY SRC_DIR`  | Project key and source root used in code previews; can be repeated       |
| `--encoding`, `-e`    | Encoding of the report previews (default: `UTF-8`)                       |

### Examples

```bash
# Check the current SonarQube activity
qstatus

# Wait for SonarQube to be ready
qstatus -c --sleep 10000

# Generate a report with source previews
qstatus -r --path ./sonarqube-issues.html --project:my-project ./src

# Only fail on blocker and critical issues
qstatus --fail-on critical

# Authenticate with an administrator User Token
SONAR_USER_TOKEN=squ_0123456789 qstatus --fail-on major
```

### Configuration file

`--config FILE` reads defaults from a Java properties file. Command-line
options override the file. The supported keys are `url`, `token`, `count`,
`sleep`, `fail-on`, `report`, `path`, `encoding`, `check` and one
`project.KEY=SRC_DIR` entry per project:

```properties
url=https://sonarqube.example.com
token=squ_0123456789
fail-on=major
report=true
path=build/sonarqube-issues.html
project.my-project=./src
```

### Exit codes

| Code | Meaning |
| ---- | ------- |
| `0` | No issue at or above the `--fail-on` threshold. |
| `1` | At least one issue at or above the threshold. |
| `2` | The check could not complete (configuration, network or SonarQube error). |

A complete walkthrough is available in the [User manual](doc/User-manual.md).

## SonarQube tokens

SonarQube distinguishes two kinds of token, and a full local workflow uses
both:

| Token | Prefix | Used by | Purpose |
| ----- | ------ | ------- | ------- |
| **User token** | `squ_` | `qstatus --token` (or `$SONAR_USER_TOKEN`) | Authenticates the issue-search API calls. It inherits the permissions of the user who created it, so the account must be allowed to browse the analyzed project. |
| **Analysis token** | `sqa_` (global) or `sqp_` (project) | `./mvnw sonar:sonar -Dsonar.host.url=http://localhost:9000 -Dsonar.token=...` | Authorizes the scanner to publish analysis results. A global analysis token works for every project; a project analysis token is restricted to a single project key. |

The user token is only needed to **read** issues, while the analysis token is
only needed to **publish** an analysis. Keep them out of the repository: pass
the user token on the command line or through `SONAR_USER_TOKEN`, and store the
analysis token in the CI secret store.

## Tests

- **Java application** (`app/`): `cd app && ./mvnw verify`. The build enforces
  a minimum of 85% line and 80% branch coverage.
- **Source tooling** (`src/`, `dist/`): install, uninstall, build and packaging
  tests are in [`tests/`](tests/README.md):

  ```bash
  cd tests
  python3 generate.py
  ./run_all.sh
  ```

  The cases are described in [`tests/CASES.yaml`](tests/CASES.yaml); no Java or
  Maven toolchain is needed to run them.

## Development

The Java application and distribution build use the Maven Wrapper in `app/`,
so Maven does not need to be installed:

```bash
cd app
./mvnw verify        # compile, test and check coverage
```

The POM declares `sonar-maven-plugin` `5.9.0.7382`, so once a SonarQube
instance is running the analysis can be started with:

```bash
cd app
./mvnw -B jacoco:prepare-agent test sonar:sonar -Dsonar.host.url=http://localhost:9000
```

The plugin defaults to SonarQube Cloud, so `-Dsonar.host.url` is required to
target a local SonarQube instance. Use the same URL as `qstatus --url`.

### Quality profile rules

The `cquality way` profile enables two pairs of mutually exclusive formatting
rules:

- `java:S1105` (opening brace at the end of a line) and `java:S1106` (opening
  brace at the beginning of a line);
- `java:S1107` (`else`/`catch`/`finally` on the same line as the closing brace)
  and `java:S1108` (`else`/`catch`/`finally` on a dedicated line).

A file can satisfy only one rule of each pair, so leaving all four enabled
always reports one of them. The sources use the K&R style (opening brace at the
end of the line and `} else {`), which satisfies `java:S1105` and `java:S1107`.
The contradictory rules **`java:S1106`** and **`java:S1108`** are therefore
disabled in the profile so that the quality gate only reports real defects.

From the repository root, the `Makefile` wraps the full workflow:

```bash
make test            # main and qstatus test suites
make lint            # ShellCheck and shfmt
make dist            # release archive and installer
make clean           # remove generated build output
```

## Documentation

- [User manual](doc/User-manual.md): options, exit codes and report generation.
- [Architecture](doc/Architecture.md): repository layout, installed layout, request flow and design.
- [Code quality](doc/Code-Quality.md): continuous integration setup.

## Contributing

See the [CONTRIBUTING.md](../CONTRIBUTING.md) file for more details.

## License

This project is under the [**MIT License**](../LICENSE).
