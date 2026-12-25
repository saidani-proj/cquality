/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.config;

import java.io.FileInputStream;
import java.io.IOException;
import java.nio.charset.Charset;
import java.util.ArrayList;
import java.util.Locale;
import java.util.Properties;

public class Reader {
  private static final int EXTRA_STEP_ARGUMENTS_COUNT = 2;
  private static final String CONFIG_OPTION = "--config";
  private final String[] args;

  public Reader(String[] args) {
    this.args = args.clone();
  }

  private String getNextArgument(int i) throws ReaderException {
    if (i + 1 < args.length) {
      return args[i + 1];
    }

    throw new ReaderException("Out of arguments");
  }

  private static String validateFailOn(String value) throws ReaderException {
    var normalized = value.toLowerCase(Locale.ROOT);

    return switch (normalized) {
      case "blocker", "critical", "major", "minor", "info" -> normalized;
      default -> throw new ReaderException(
          "Invalid --fail-on value '" + value + "' (expected blocker, critical, major, minor or info)");
    };
  }

  public Config read() throws ReaderException {
    var config = new Config();
    var projects = new ArrayList<Project>();
    int stepCount;

    loadConfigFile(config, projects);

    for (var i = 0; i < args.length; i += stepCount) {
      var arg = args[i];

      stepCount = fetchSingleArgument(arg, config);

      if (stepCount == 0) {
        stepCount = fetchExtraArgument(i, config, projects);
      }

      if (stepCount == 0) {
        throw new ReaderException("Unknown argument '" + arg + "'");
      }
    }

    config.setProjects(projects);

    if (config.getToken() == null) {
      config.setToken(System.getenv("SONAR_USER_TOKEN"));
    }

    return config;
  }

  private void loadConfigFile(Config config, ArrayList<Project> projects) throws ReaderException {
    String path = null;

    for (var i = 0; i < args.length - 1; i++) {
      if (CONFIG_OPTION.equals(args[i])) {
        path = args[i + 1];
        break;
      }
    }

    if (path == null) {
      return;
    }

    var properties = new Properties();

    try (var input = new FileInputStream(path)) {
      properties.load(input);
    } catch (IOException exception) {
      throw new ReaderException("Cannot read config file '" + path + "'", exception);
    }

    config.setSonarUrl(properties.getProperty("url", config.getSonarUrl()));
    config.setToken(properties.getProperty("token", config.getToken()));
    config.setSonarAttemptsCount(
        parseInteger(properties, "count", config.getSonarAttemptsCount()));
    config.setSonarAttemptSleepMilliseconds(
        parseInteger(properties, "sleep", config.getSonarAttemptSleepMilliseconds()));
    config.setFailOn(validateFailOn(properties.getProperty("fail-on", config.getFailOn())));
    config.setWriteReport(
        Boolean.parseBoolean(properties.getProperty("report", Boolean.toString(config.writeReport()))));
    config.setCheck(Boolean.parseBoolean(properties.getProperty("check", Boolean.toString(config.check()))));
    config.setReportPath(properties.getProperty("path", config.getReportPath()));
    config.setEncoding(validateEncoding(properties.getProperty("encoding", config.getEncoding())));

    for (String name : properties.stringPropertyNames()) {
      if (name.startsWith("project.")) {
        projects.add(new Project(name.substring("project.".length()), properties.getProperty(name)));
      }
    }
  }

  private static int parseInteger(Properties properties, String key, int defaultValue) throws ReaderException {
    var value = properties.getProperty(key);

    if (value == null) {
      return defaultValue;
    }

    return parseInteger(key, value);
  }

  private static int parseInteger(String key, String value) throws ReaderException {
    try {
      return Integer.parseInt(value.trim());
    } catch (NumberFormatException exception) {
      throw new ReaderException("Invalid integer value for '" + key + "': '" + value + "'", exception);
    }
  }

  private static String validateEncoding(String value) throws ReaderException {
    try {
      Charset.forName(value);
      return value;
    } catch (IllegalArgumentException exception) {
      throw new ReaderException("Invalid encoding '" + value + "'", exception);
    }
  }

  private static int fetchSingleArgument(String arg, Config config) {
    var stepCount = 0;

    if (arg.isEmpty()) {
      stepCount = 1;
    }

    if ("--help".equals(arg) || "-h".equals(arg)) {
      config.setShowHelp(true);
      stepCount = 1;
    }

    if ("--version".equals(arg) || "-v".equals(arg)) {
      config.setShowVersion(true);
      stepCount = 1;
    }

    if ("--report".equals(arg) || "-r".equals(arg)) {
      config.setWriteReport(true);
      stepCount = 1;
    }

    if ("--check".equals(arg) || "-c".equals(arg)) {
      config.setCheck(true);
      stepCount = 1;
    }

    return stepCount;
  }

  private int fetchExtraArgument(int argIndex, Config config, ArrayList<Project> projects) throws ReaderException {
    var arg = args[argIndex];
    var stepCount = 0;

    if ("--url".equals(arg)) {
      config.setSonarUrl(getNextArgument(argIndex));
      stepCount = EXTRA_STEP_ARGUMENTS_COUNT;
    }

    if ("--count".equals(arg)) {
      config.setSonarAttemptsCount(parseInteger("--count", getNextArgument(argIndex)));
      stepCount = EXTRA_STEP_ARGUMENTS_COUNT;
    }

    if ("--sleep".equals(arg)) {
      config.setSonarAttemptSleepMilliseconds(parseInteger("--sleep", getNextArgument(argIndex)));
      stepCount = EXTRA_STEP_ARGUMENTS_COUNT;
    }

    if ("--token".equals(arg)) {
      config.setToken(getNextArgument(argIndex));
      stepCount = EXTRA_STEP_ARGUMENTS_COUNT;
    }

    if ("--fail-on".equals(arg)) {
      config.setFailOn(validateFailOn(getNextArgument(argIndex)));
      stepCount = EXTRA_STEP_ARGUMENTS_COUNT;
    }

    if ("--path".equals(arg)) {
      config.setReportPath(getNextArgument(argIndex));
      stepCount = EXTRA_STEP_ARGUMENTS_COUNT;
    }

    if (arg.startsWith("--project:")) {
      projects.add(new Project(arg.substring("--project:".length()), getNextArgument(argIndex)));
      stepCount = EXTRA_STEP_ARGUMENTS_COUNT;
    }

    if (CONFIG_OPTION.equals(arg)) {
      getNextArgument(argIndex);
      stepCount = EXTRA_STEP_ARGUMENTS_COUNT;
    }

    return fetchEncodingArgument(arg, argIndex, config, stepCount);
  }

  private int fetchEncodingArgument(String arg, int argIndex, Config config, int stepCount)
      throws ReaderException {
    if ("--encoding".equals(arg) || "-e".equals(arg)) {
      config.setEncoding(validateEncoding(getNextArgument(argIndex)));
      return EXTRA_STEP_ARGUMENTS_COUNT;
    }

    return stepCount;
  }
}
