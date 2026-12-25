# Architecture

## Overview

`qstatus` is a command-line checker for SonarQube issues. The application
itself is a Java 21-compatible program (compiled with `--release 21`) packaged
as a single runnable jar; a small Bash launcher, a Bash installer and a Bash
uninstaller wrap it. The build and tests are verified with Temurin OpenJDK
21.0.13.1, and the CI workflows provision Temurin JDK 21. The only service it
depends on is a running SonarQube instance.

The tool queries the SonarQube web API, reports the number of unresolved issues
at or above the `--fail-on` threshold and exits with code `1` when there is at
least one. This exit code is what makes it usable as a CI gate; code `2`
reports an error instead. With `--report`, it additionally writes a standalone
HTML report that previews the offending source lines.

## Project organization

The project is organized in five areas, each with a clear responsibility:

| Area | Contents | Responsibility |
| ---- | -------- | -------------- |
| Application | `app/` | Implements the checker: options, SonarQube queries and report. |
| Distribution | `src/`, `dist/` | Builds, installs, upgrades and removes the command. |
| Verification | `app/`, `tests/` | Proves that the application and the distribution behave as documented. |
| Local runtime | `cquality/`, `deps/` | Provides a ready-to-use SonarQube and the tool that provisions it, for local runs and CI. |
| Documentation and automation | `doc/`, `.github/`, `README.md`, root `Makefile` | Explains usage and architecture, and automates build, test and quality checks. |

The application and the distribution are deliberately independent: the Java
code knows nothing about installation, and the shell scripts know nothing about
SonarQube.

## Roles of the folders

| Folder | Role |
| ------ | ---- |
| `app/` | Java application: production code, tests and quality configuration. |
| `src/` | Command entry point and lifecycle: launcher, build, install, uninstall and staged jar. |
| `dist/` | Distribution: release builder, installer template, archive and self-contained installer. |
| `tests/` | Verification of the shell tooling: cases, generator, harness and mocks. |
| `cquality/` | Local SonarQube runtime: default configuration archives and helper scripts. |
| `deps/` | Third-party tools used locally or in CI, such as the `cquality` installer. |
| `doc/` | Documentation: [user manual](User-manual.md), this architecture document and [code quality](Code-Quality.md). |
| `.github/` (repository root) | Automation: build/test, code-quality and release pipelines, plus dependency updates. |

## Architecture principles

- **Single purpose.** The tool answers one question: does the project still
  have unresolved SonarQube issues?
- **Exit code as contract.** `0` means the gate passes, `1` means issues were
  found and `2` means the check could not complete. Output is for humans, the
  exit code is for machines.
- **Thin wrappers, small core.** Shell scripts handle installation and launch;
  all checking logic lives in one Java application.
- **Few dependencies.** Java 21 or later and a reachable SonarQube are enough.
  The application bundles its own JSON library and uses the JDK HTTP client.
- **Reproducible distribution.** A build produces exactly one jar, one archive
  and one installer per version, all derived from the same sources.
- **Testability without a toolchain.** The shell suite replaces Maven and Java
  with mocks, so packaging can be verified anywhere.
- **Documentation next to the code.** Usage, architecture and CI setup live in
  `doc/` and are updated with the code.

## Lifecycle

1. **Build** — the maintainer builds the jar, then the release archive and the
   installer.
2. **Install** — the user runs the installer, from disk or piped from the
   release; the command lands in `~/.local` or `/usr/local`.
3. **Run** — the developer or the CI pipeline runs `qstatus` against a
   SonarQube instance.
4. **Report** — when issues are found, the tool exits `1` and optionally writes
   the HTML report; when the check passes, `--report` deletes the previous
   report instead; a failure to complete the check exits `2`.
5. **Upgrade / remove** — re-running the installer replaces the previous
   version; the uninstaller removes it.

## Request flow

```
qstatus [OPTIONS]
        │
        ▼
src/qstatus.sh          launcher: pick the newest jar, exec java -jar
        │ exec
        ▼
App.main                       exit-code handling
        │
        ▼
config/Reader                  arguments + optional --config file → config/Config
        │
        ▼
http/Client                    HttpURLConnection, retries, Basic auth
        │
        ▼
issues/Finder                  /api/ce/activity_status, /api/issues/search
        │
        ├── count only ────────► exit 0 (ok), 1 (issues) or 2 (error)
        │
        └── --report ──────────► report/Html → HTML file
```

`App` first resolves the configuration, handles `--help` and `--version`, then
waits for SonarQube to finish its analysis. In `--check` mode it stops after the
wait; otherwise it counts unresolved issues and optionally builds the report.

## Installed layout

```
~/.local/lib/qstatus/
└── bin/
    ├── qstatus.sh
    └── qstatus-<version>-jar-with-dependencies.jar

~/.local/bin/qstatus             -> ~/.local/lib/qstatus/bin/qstatus.sh
~/.local/bin/qstatus-uninstall   copy of uninstall.sh
```

With `--system`, the same tree is installed under `/usr/local/lib/qstatus`
with commands in `/usr/local/bin`. The launcher resolves the jar relative to its
own real path, so symlinks are safe.

## Command behavior

### Options

`config/Reader` maps each option to `Config`:

| Option | Effect |
| ------ | ------ |
| `--help`, `-h` | Print usage and exit 0. |
| `--version`, `-v` | Print the version and exit 0. |
| `--url URL` | SonarQube base URL (default `http://localhost:9000`). |
| `--token TOKEN` | SonarQube token (default `$SONAR_USER_TOKEN`). |
| `--config FILE` | Read defaults from a properties file. |
| `--check`, `-c` | Only wait for SonarQube to be ready, then exit 0. |
| `--count N` | Maximum number of attempts (default 20). |
| `--sleep MS` | Delay between attempts in milliseconds (default 5000). |
| `--fail-on SEVERITY` | Lowest severity that fails: `blocker`, `critical`, `major`, `minor` or `info` (default `info`). |
| `--report`, `-r` | Generate the HTML report when issues are found, or delete the previous one when the check passes. |
| `--path PATH` | Report output path (default `sonarqube-issues.html`). |
| `--project:KEY SRC_DIR` | Project key and source root for previews; repeatable. |
| `--encoding`, `-e` | Encoding used to read source previews (default `UTF-8`). |

### Configuration file

`--config FILE` loads a Java properties file before the command-line arguments,
so explicit options still win. The reader accepts `url`, `token`, `count`,
`sleep`, `fail-on`, `report`, `path`, `encoding`, `check` and any number of
`project.KEY=SRC_DIR` entries. Invalid values, such as an unknown severity, a
non-numeric count or an unsupported encoding, raise `ReaderException` and the
process exits `2`.

### Default run

1. Wait until `/api/ce/activity_status` reports that analysis is finished.
2. Count unresolved issues with
   `/api/issues/search?pageSize=1&resolved=false&severities=...`, where the
   `severities` list is derived from `--fail-on`.
3. Exit `1` if the count is greater than zero, `0` otherwise. A request,
   parsing or configuration failure exits `2`.

### Report

When issues exist and `--report` is set, `Finder.find` also retrieves the issue
list and the related components. `report/Html` then:

1. Groups issues by file and reads the matching source under the root declared
   with `--project:KEY`.
2. Renders each issue with its message, type, severity and a code preview
   centred on the issue line range.
3. Writes a self-contained HTML file using the CSS embedded in `Css.java`.

If no `--project:KEY` matches an issue that has a source location, `Html`
raises `HtmlException` (`Unfound project '<key>'`) and the command exits `2`.
Issues without a `textRange` are shown without a source preview.

When `--report` is set and the check finds no issue, no report is written:
`AppExecuteDependency.deleteReport` removes any existing file at the `--path`
location (`Files.deleteIfExists`) and logs the outcome, so an outdated report
from a previous run cannot be mistaken for the current result.

## HTTP and SonarQube API

`http/Client` uses `HttpURLConnection` directly; there is no external HTTP
library. It uses a 10-second connect timeout and a 30-second read timeout,
retries a request up to the configured attempt count with the configured delay,
and logs each attempt.

- `/api/ce/activity_status` is queried as the SonarQube administrator to know
  whether the analysis queue is idle; this requires the *Administer System*
  permission, so a User Token of an administrator is needed (analysis tokens
  only have scan permissions and get `403`). `401` (missing or invalid
  credentials) and `403` stop the request immediately instead of retrying.
- `/api/issues/search` is queried with `resolved=false` and the `severities`
  filter derived from `--fail-on` to count issues.
- When `--token` or `SONAR_USER_TOKEN` is set, every request uses that token as
  Basic credentials; otherwise administrator requests fall back to
  `admin:admin`.
- JSON is parsed with `org.json`.

## Safety and error handling

- `App` wraps failures in `AppException`, logs them to stderr and exits `2`.
  Domain exceptions (`ReaderException`, `ClientException`, `FinderException`,
  `HtmlException`) identify the failing layer.
- The logger separates normal output (stdout) from errors and diagnostics
  (stderr), so the tool can be composed in scripts.
- `install.sh` checks that the target directories are writable, requires root
  for `--system`, replaces any previous installation, and warns when `java` is
  missing or the install directory is not on `PATH`.
- `uninstall.sh` is idempotent and also supports `--system`.
- `src/qstatus.sh` fails with a clear message when no jar is present and
  selects the highest version when several jars are staged.

## Versioning and release

The version lives in `app/pom.xml`; the application reads it from the filtered
`version.properties` resource, so the help/version output and the release stay
in sync. The POM declares `sonar-maven-plugin` 5.9.0.7382 so `sonar:sonar` resolves the
`sonar` prefix directly; the quality workflow invokes it through the Maven
Wrapper. The project compiles to Java 21 bytecode (`maven.compiler.release=21`);
local verification uses Temurin OpenJDK 21.0.13.1 with Maven Wrapper 3.3.4
(Maven 3.9.9), and the CI workflows install Temurin JDK 21. `src/build.sh` reads
the version, runs the Maven Wrapper with `./mvnw -B -DskipTests package`, removes
any previously staged jar and copies the new `-jar-with-dependencies.jar` into
`src/`. Development, packaging and CI use the Maven Wrapper in `app/`
(`./mvnw`), which pins the build tool.
The generated jar, archives and installers are ignored by Git and rebuilt on
demand.

`dist/build.sh` then:

1. Calls `src/build.sh` to produce the jar.
2. Stages `bin/qstatus.sh`, the jar, `install.sh` and `uninstall.sh`.
3. Creates `qstatus-<version>.tar.gz`.
4. Builds `qstatus-<version>-install.sh` from the template with the archive
   encoded in base64 inserted in the installer's here-document, and creates the
   versionless `qstatus-install.sh` symlink to it, published for the stable
   `releases/latest/download/qstatus-install.sh` link.

The installer decodes the embedded archive both when run from disk and when
piped through `curl` to bash, so no separate download is needed.

## Tests and CI

- The Java application keeps its JUnit suite in `app/src/test`, run with
  `cd app && ./mvnw verify`. JaCoCo produces the coverage data used by
  SonarQube and enforces a minimum of 85% line and 80% branch coverage.
- `tests/CASES.yaml` describes the cases for the launcher, installer,
  uninstaller, build and distribution as a tree. `generate.py` writes one
  script per leaf and removes stale scripts.
- `tests/lib.sh` replaces the staged `app/mvnw` with a mock Maven Wrapper and
  injects a mock `java` executable into `PATH`, so the shell suite needs no
  Java or Maven toolchain and never modifies the repository.
- `qstatus-build+test.yml` lints the shell scripts, runs `./mvnw verify` and
  then the shell suite on every push and pull request.
  `qstatus-code-quality.yml` starts SonarQube through `cquality`, runs the
  analysis and then gates on `qstatus`.
- `make test`, `make lint` and `make dist` at the repository root run the same
  steps locally. The release workflow publishes the archive and installer when
  a `v*` tag is pushed.

## Conventions

- Java 21 language level (`maven.compiler.release=21`), package
  `qstatus`; one responsibility per package
  (`app`, `config`, `http`, `issues`, `report`, `log`, `util`).
- Shell scripts use `set -euo pipefail` and quote every path.
- Public messages go to stdout; errors and diagnostics go to stderr.
- The process exit code is the contract: `0` means no issue at or above the
  threshold, `1` means issues found, `2` means the check could not complete.
