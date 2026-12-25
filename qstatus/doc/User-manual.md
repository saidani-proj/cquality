# qstatus user manual

`qstatus` is the quality gate for a *SonarQube* instance. It waits for the
analysis queue to finish, counts the unresolved issues at or above the
configured severity, and returns an exit code that a CI pipeline can use
directly. With `--report`, it also writes a standalone HTML report with source
code previews.

The tool needs a running *SonarQube* instance (for example the local `cquality`
container) and Java 21 or later. The distributed jar targets Java 21 bytecode;
the build and test suite were verified with Temurin OpenJDK 21.0.13.1. By
default `qstatus` connects to `http://localhost:9000`, which matches the default
`cquality` container; use `--url` for any other instance.

## Quick start

Run the check without arguments:

```bash
qstatus
```

`qstatus` first waits until the *SonarQube* analysis queue is idle, then asks
*SonarQube* how many unresolved issues match the severity threshold:

![Run without arguments](user-manual/run-without-args.png)

Every line beginning with `[INFO]` goes to standard output; errors go to
standard error. The result is reported through the exit code:

- `0` — no issue at or above the threshold (the gate passes);
- `1` — at least one issue at or above the threshold (the gate fails);
- `2` — the check could not complete (configuration, network or *SonarQube*
  error).

Add `-r` to generate an HTML report when issues are found:

```bash
qstatus -r
```

## Exit codes

The exit code is the contract between `qstatus` and a CI pipeline:

| Code | Meaning |
| ---- | ------- |
| `0` | No unresolved issue at or above the `--fail-on` threshold. Also returned by `--help` and `--version`. |
| `1` | At least one unresolved issue at or above the `--fail-on` threshold. |
| `2` | The check could not complete: invalid option or configuration, unreachable *SonarQube*, HTTP error or report error. |

Only code `1` means that *SonarQube* reported issues. Code `2` means the check
itself failed, so a pipeline can distinguish a real quality gate failure from
an infrastructure or configuration problem.

## What `qstatus` checks

Before checking issues, `qstatus` waits for the *SonarQube* compute engine to
be idle. It exits `2` if the queue does not become idle within the configured
number of attempts, or if *SonarQube* reports failed background activities.

The issue query only counts **unresolved** issues. Severity filtering is
cumulative, controlled by `--fail-on`:

| `--fail-on` value | Issues that fail the check |
| ----------------- | -------------------------- |
| `blocker` | `BLOCKER` |
| `critical` | `BLOCKER`, `CRITICAL` |
| `major` | `BLOCKER`, `CRITICAL`, `MAJOR` |
| `minor` | `BLOCKER`, `CRITICAL`, `MAJOR`, `MINOR` |
| `info` (default) | all severities, including `INFO` |

The value is case-insensitive. With the default `info`, any unresolved issue
fails the check. To ignore lower-severity findings, raise the threshold:

```bash
# Fail only on blocker and critical issues
qstatus --fail-on critical

# Fail on major issues and above
qstatus --fail-on major
```

## Command-line options

```text
qstatus [OPTIONS]
```

| Option | Description |
| ------ | ----------- |
| `--help`, `-h` | Print the built-in help and exit `0`. |
| `--version`, `-v` | Print the version and exit `0`. |
| `--url URL` | *SonarQube* base URL (default: `http://localhost:9000`). |
| `--token TOKEN` | *SonarQube* token (default: `SONAR_USER_TOKEN`, see [Authentication](#authentication)). |
| `--config FILE` | Read defaults from a properties file (see [Configuration file](#configuration-file)). |
| `--check`, `-c` | Wait until *SonarQube* is ready, without checking issues. |
| `--count N` | Maximum number of attempts before failure (default: `20`). |
| `--sleep MS` | Delay between two attempts in milliseconds (default: `5000`). |
| `--fail-on SEVERITY` | Lowest severity that fails the check: `blocker`, `critical`, `major`, `minor` or `info` (default: `info`). |
| `--report`, `-r` | Generate an HTML report when issues are found; delete any previous report otherwise. |
| `--path PATH` | HTML report file path (default: `sonarqube-issues.html`). |
| `--project:KEY SRC_DIR` | Project key and source root used for previews; repeat for each project. |
| `--encoding`, `-e` | Charset used to read source files for previews (default: `UTF-8`). |

## Waiting for *SonarQube*

Starting *SonarQube* can take some time, and an analysis can still be running
when the CI job reaches the check step. `qstatus` handles both by retrying
requests and waiting for the compute engine to become idle.

Use `--count` and `--sleep` to control how patient the tool is:

```bash
# Wait up to 30 attempts, 10 seconds apart
qstatus -c --sleep 10000 --count 30
```

With `--check` (or `-c`), `qstatus` only performs this readiness check. It
exits `0` once the analysis queue is idle, and `2` if *SonarQube* cannot be
reached or the queue does not settle in time. No issue count is performed in
this mode.

## Authentication

Use an administrator **User Token** with `--token` to authenticate every
request:

```bash
qstatus --token squ_0123456789 --fail-on major
```

For CI jobs, avoid placing secrets directly in command lines. Set
`SONAR_USER_TOKEN` in the environment or store the token in a configuration file.
The resolution order is:

1. `--token` on the command line;
2. `token` in the `--config` file, if present;
3. the `SONAR_USER_TOKEN` environment variable.

The token is sent as HTTP Basic credentials, using the token as the username
and an empty password. If no token is available, administrator requests fall
back to the default `admin:admin` credentials. That fallback is convenient for
a local `cquality` container, but a shared or production *SonarQube* instance
should require a token.

The readiness check calls `/api/ce/activity_status`, which requires the
*Administer System* permission. Use a **User Token** generated from an
administrator account (My Account → Security → Generate Tokens → token type
*User*). A *Global Analysis Token* or *Project Analysis Token* can scan
projects but receives `403 Insufficient privileges` on this endpoint, so
`qstatus` cannot wait for the analysis queue with it. Missing or invalid
credentials return `401 Unauthorized`; both `401` and `403` stop the check
immediately instead of consuming the retry budget.

## HTML report and source previews

When `--report` (or `-r`) is set and the check finds issues, `qstatus` writes a
self-contained HTML report. The report is not created when the check passes;
instead, `--report` deletes any previous report at the `--path` location, so a
stale report from an earlier run is never left behind. It is written in UTF-8,
with its CSS embedded, so it can be opened directly in a browser or uploaded as
a CI artifact.

The output file defaults to `sonarqube-issues.html`; choose another path with
`--path`:

```bash
qstatus -r --path build/sonarqube-issues.html
```

The parent directory must already exist; create it before invoking `qstatus`
(for example with `mkdir -p build`). If writing the report fails, the tool exits
`2`.

To show source previews around each issue, map the *SonarQube* project key to
the corresponding local source root with `--project:KEY`:

```bash
qstatus -r --project:my-project ./src
```

`--project:KEY SRC_DIR` can be repeated for a multi-project repository. The key
is the project key shown by *SonarQube*. To find it:

1. Browse your *SonarQube* instance.
2. Click on your project.

   ![Project root access](user-manual/project-root.png)

3. Open **Project information**.

   ![Project information](user-manual/about-project.png)

4. The project key is displayed in the **Project Key** field; use the copy
   button to copy it.

   ![Project key](user-manual/project-key.png)

An example report:

![Report example](user-manual/report-example.png)

Provide a `--project:KEY` entry for every project referenced by issues that
have a source location; otherwise `qstatus` cannot resolve the preview path and
the report step exits `2`. Files are read from `SRC_DIR` using `--encoding` /
`-e` (default `UTF-8`). This option affects the source files read for previews;
the generated HTML file itself is always UTF-8.

## Configuration file

`--config FILE` reads defaults from a Java properties file. This is useful when
several commands share the same connection settings, threshold or project
mappings. Command-line options override the values loaded from the file:

```properties
url=https://sonarqube.example.com
token=squ_0123456789
fail-on=major
count=30
sleep=10000
report=true
path=build/sonarqube-issues.html
encoding=UTF-8
project.my-project=./src
```

```bash
qstatus --config sonar.properties
```

Supported keys:

| Key | Equivalent option |
| --- | ----------------- |
| `url` | `--url` |
| `token` | `--token` |
| `count` | `--count` |
| `sleep` | `--sleep` |
| `fail-on` | `--fail-on` |
| `report` | `--report` (`true` / `false`) |
| `path` | `--path` |
| `encoding` | `--encoding` |
| `check` | `--check` (`true` / `false`) |
| `project.KEY` | `--project:KEY` |

Each `project.KEY=SRC_DIR` entry adds one project mapping. Relative paths in
the configuration and project roots are resolved against the current working
directory when `qstatus` runs. An unreadable file, an unknown severity, a
non-numeric value for `count` or `sleep`, or an unsupported `encoding` makes the
tool exit `2`.

## Using `qstatus` in a CI pipeline

A typical pipeline performs these steps:

1. Start a configured *SonarQube* instance with `cquality`.
2. Wait for *SonarQube* to be ready.
3. Run the project's analysis.
4. Gate the build on the issue check and keep the HTML report as an artifact.

For example:

```bash
# 1. Start SonarQube with a custom configuration
cquality new ./configs my-config

# 2. Wait until SonarQube is ready
qstatus --check --count 60

# 3. Run the analysis (Maven example)
mvn verify sonar:sonar -Dsonar.host.url=http://localhost:9000

# 4. Gate the result and generate the report directory in advance
mkdir -p build
qstatus --fail-on major --report --path build/sonarqube-issues.html --project:my-project ./src
```

The Sonar Maven plugin is declared in `qstatus/app/pom.xml` (version
`5.9.0.7382`), so the short `sonar:sonar` goal works without spelling out the
full group and artifact coordinates. The plugin defaults to SonarQube Cloud,
so `-Dsonar.host.url=http://localhost:9000` is required to target a local
SonarQube instance; use the same URL as `qstatus --url`. The workflow uses the
same plugin through the Maven Wrapper (`./mvnw`).

If step 4 exits `1`, the job fails because issues were found and
`build/sonarqube-issues.html` can be uploaded as an artifact. If it exits `2`,
the job should be marked as an infrastructure or configuration failure rather
than a code quality failure. If it exits `0`, no issue at or above `major` was
found.

The current repository demonstrates this setup. It is hosted on
[GitHub](https://github.com), and its [GitHub Actions workflows](../../.github/workflows)
contain two workflows: **QStatus Build & Test** and **QStatus Code Quality**.
See [Code quality](Code-Quality.md) for details, including the workflow steps
and screenshots of the downloaded artifact.

## Common issues

- **Exit code `2` while waiting for *SonarQube*:** the instance may still be
  starting, the URL or port may be wrong, or the analysis queue may contain
  failed activities. Check `qstatus --check --url URL` and the *SonarQube* logs.
- **No report file after using `-r`:** the report is only written when issues
  are found. When the check passes, `qstatus` deletes the report at `--path`
  instead of leaving an outdated one. Check the exit code; `0` means there was
  nothing to report.
- **Report creation fails:** make sure the directory given to `--path` exists
  and is writable.
- **Source preview is missing:** add or correct the matching
  `--project:KEY` entry; for reports, this must cover every project with located
  issues.
- **The check fails on a low-severity issue:** the default threshold is `info`.
  Use `--fail-on major` (or another severity) to focus on more severe findings.
- **`qstatus` fails waiting with `Access denied by SonarQube (HTTP 403)` or
  `Waiting analysis failed: access denied (HTTP 403)`:** the token lacks the
  *Administer System* permission required by `/api/ce/activity_status`. The
  check stops immediately without retrying. Use a User Token from an
  administrator account, as described in [Authentication](#authentication).
- **`qstatus` fails waiting with `Authentication required by SonarQube (HTTP
  401)` or `Waiting analysis failed: authentication required (HTTP 401)`:** no
  valid token was provided (for example `SONAR_USER_TOKEN` is unset and the default
  `admin:admin` credentials are rejected). The check stops immediately without
  retrying. Pass `--token squ_...` or export `SONAR_USER_TOKEN`, as described in
  [Authentication](#authentication).
- **Maven reports `No plugin found for prefix 'sonar'`:** run the command from
  `qstatus/app`, where `sonar-maven-plugin` is declared in `pom.xml`.
- **The Maven analysis fails with `Java 17 is not supported`:** recent
  SonarQube scanners require Java 21 for the analysis itself. Use a JDK 21
  runtime for Maven; `qstatus` also requires Java 21 or later.

## See also

- [README](../README.md): installation, options summary and examples.
- [Architecture](Architecture.md): internal design, request flow and packaging.
- [Code quality](Code-Quality.md): CI workflow using `qstatus` and *cquality*.
