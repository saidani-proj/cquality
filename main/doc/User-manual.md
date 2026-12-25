# User manual

This manual walks through a typical **cquality** workflow: configuring a
*SonarQube* server once, saving that configuration, and replaying the exact same
configuration whenever you need a reproducible analysis.

## Why use cquality?

You start a new project in **Java** and want to track its code quality with
*SonarQube*. Running a full *SonarQube* server requires a Java runtime and a
database. Instead of setting those up manually, you use the official
[Docker image](https://hub.docker.com/_/sonarqube), which provides a complete
*SonarQube* server ready to use. Install **Docker**, then pull the image:

```bash
docker pull sonarqube
```

Start a container and run your first analysis. Because you care about code
quality, you apply two rules:

1. Enable every available rule for **Java**.
2. Allow no rule violation (zero issues).

You run the analysis and fix all reported issues. Your code is clean, and you
share the project with another developer (for example, as an open-source
project). They add features, run their own analysis, fix the issues they find,
and send you their work. When you analyze it with *SonarQube*, however, you find
new issues. You ask them: "Are you analyzing the code with *SonarQube*?" They
answer: "Of course." So why do the results differ?

The answer is that your *SonarQube* configurations differ: you use all the
available rules, while your colleague uses the standard ones. **cquality**
solves this problem by making SonarQube configurations reproducible.

## Configure SonarQube

After installing *cquality*, create a default *SonarQube* configuration:

```bash
cquality factory
```

By default, cquality exposes SonarQube on port **9000**, so the web interface
is available at <http://localhost:9000>. Use the `--port` option with
`cquality factory` or `cquality new` to expose a different port.

If Docker requires **root** privileges, follow the steps in the
[Docker post-installation guide](https://docs.docker.com/install/linux/linux-postinstall)
(section **Manage Docker as a non-root user**). Otherwise, run the command with
`sudo`.

Once the application has started (this can take some time), log in as
administrator with the default username `admin` and password `admin`.

![Login](assets/login.png)

You can now define your custom rules in the **Quality Profiles** section.

![Quality profiles](assets/profiles.png)

When your configuration (rules, default profile, and so on) is ready and
tested, stop the running *SonarQube* container:

```bash
cquality stop
```

## Save the configuration

Choose the directory where your configurations will be stored, then save the
current container configuration into it:

```bash
cquality config save ROOT_CONFIG
```

Here, `ROOT_CONFIG` is the directory that stores your configurations. cquality
creates `ROOT_CONFIG` if it does not exist. When no `CONFIG_NAME` is given,
cquality uses `default`. If the command succeeds, the directory
`ROOT_CONFIG/default` contains three files:

![Configuration files](assets/configuration.png)

The saved `data.tar.gz` keeps the SonarQube database but excludes the
regenerable runtime directories `data/web` (deployed plugins and web assets)
and `data/es9` (search indices). SonarQube rebuilds them at the next startup,
so the archive stays small (a few tens of MB instead of several hundred).

## Reuse the configuration

You now have a configuration for your project. To replay it at any time, run:

```bash
cquality new ROOT_CONFIG
```

Every run of this command restores the same *SonarQube* state. As a result, if
you mark an issue as resolved, that change is lost on the next run. To reach
zero violations, either fix the issue in your code or remove the rule from your
configuration.

### Debug mode

If you need to inspect what happens while *SonarQube* starts, launch the same
configuration in **debug** mode:

```bash
cquality new ROOT_CONFIG --debug
```

You should see *SonarQube* logs similar to the following:

![SonarQube logs](assets/log.png)

You can stop the container at any time with `Ctrl` + `C`.

## Manage several configurations

While fixing issues, you may encounter **Security Hotspots**. These are not
defects to fix in the code; they flag code that deserves a security review. If
you mark a hotspot as resolved, it reappears the next time you run the
configuration. To keep hotspots separate, remove the hotspot rules from your
main configuration and create a dedicated configuration that contains only
those rules.

Use named configurations to keep both profiles side by side. Start from the
default or factory configuration, reset the rules, and add the hotspot rules:

![Hotspots rules](assets/hotspot-rules.png)

Stop the *SonarQube* container with `cquality stop`, then save the new
configuration under a name of your choice:

```bash
cquality config save ROOT_CONFIG CONFIG_NAME
```

Here, `CONFIG_NAME` identifies the configuration (for example, `hotspot`). The
configuration is stored in `ROOT_CONFIG/CONFIG_NAME`. To start *SonarQube* with
this configuration, run:

```bash
cquality new ROOT_CONFIG CONFIG_NAME
```

## Limit memory usage

On machines with limited memory (*RAM*), *SonarQube* may freeze. Use the
`--limit` option to set a memory limit, for example **850 MB**:

```bash
cquality new ROOT_CONFIG CONFIG_NAME --limit 850m
```

## Identify the container

By default cquality names the container `cquality`. Use `--id ID` to run
another container named `cquality-ID`, for example to run more than one
SonarQube container:

```bash
cquality new ROOT_CONFIG --id my-way
cquality --id my-way status
```

Pass the same id to every command (`new`, `factory`, `config`, `start`, `stop`,
`restart`, `status`, `logs`), or export `CQUALITY_ID=my-way` once in the current
shell:

```bash
export CQUALITY_ID=my-way
cquality logs -f
cquality stop
```

Use `cquality list` to list the available cquality containers.

## Choose the SonarQube version

**SonarSource** (the company behind *SonarQube*) regularly releases new
versions. To test a specific version, pass its image name with `--image`. If the
latest *SonarQube* image does not work with your configuration, fall back to the
latest working version, for example 7.9:

```bash
cquality new ROOT_CONFIG CONFIG_NAME --image sonarqube:7.9-community
```
