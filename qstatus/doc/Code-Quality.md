# Code Quality workflow

The workflow runs 11 steps in
[`.github/workflows/qstatus-code-quality.yml`](../../.github/workflows/qstatus-code-quality.yml):

1. **Checkout** — check out the repository.
2. **Set up JDK 21** — provision Temurin JDK 21 with Maven caching.
3. **Install cquality** — install the `cquality` release with `--system`.
4. **Build qstatus** — build the runnable jar with `./qstatus/src/build.sh`.
5. **Install qstatus** — install the built tool with `--system`.
6. **Prepare SonarQube host** — raise `vm.max_map_count`.
7. **Start SonarQube** — start *SonarQube* with `cquality new`.
8. **Wait for SonarQube** — wait for `/api/system/status` to report `UP`, then
   wait for the analysis queue with `qstatus --check --count 60 --sleep 10000`.
9. **Build, Test & Analyze** — run
   `./mvnw -B jacoco:prepare-agent test sonar:sonar -Dsonar.host.url="$SONAR_URL"`
   in `qstatus/app` (the workflow sets `SONAR_URL` to `http://localhost:9000`).
10. **Check issues** — run `qstatus -r --path ./sonarqube-issues.html` with
    the project source mapping.
11. **Upload report** — upload `sonarqube-issues.html` as the `sonarqube-issues`
    artifact when the job fails.

The workflow runs on [Ubuntu Linux](https://ubuntu.com). Many tools and software packages are
installed by default, and it is easy to set up another platform such as
[Java](https://openjdk.java.net). To use *qstatus*, we install *cquality* and
*qstatus*. After these two installations, we can launch *SonarQube* and wait for it to be
ready. Once it is ready, we run the [Maven](https://maven.apache.org/) commands for testing and
analysis. When this step is completed, we run our tool (*qstatus*) to detect any issue. If
there are issues at or above the configured `--fail-on` severity, the tool exits `1`, the
workflow job fails and the HTML report (generated with `-r`) is attached as an artifact. If the
check cannot complete, the tool exits `2` and the job fails as an infrastructure error:

![Artifact](code-quality/artifact.png)

This artifact can be downloaded (for later analysis):

![Download artifact](code-quality/download-artifact.png)
