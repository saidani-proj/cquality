/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.app;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.Charset;
import java.util.Locale;
import java.util.Properties;

import qstatus.config.Config;
import qstatus.config.ReaderException;
import qstatus.http.ClientException;
import qstatus.issues.FinderException;
import qstatus.log.SystemLogger;
import qstatus.report.HtmlException;
import qstatus.util.ExceptionUtil;

public class App {
  public static final int EXIT_OK = 0;
  public static final int EXIT_ISSUES = 1;
  public static final int EXIT_ERROR = 2;

  private static final String VERSION_RESOURCE = "/qstatus/version.properties";
  private static final String UNKNOWN_VERSION = "dev";

  public static void main(String[] args) {
    var exitCode = new App().execute(args);
    if (exitCode != 0) {
      System.exit(exitCode);
    }
  }

  int execute(String[] args, AppExecuteDependency executeDependency, SystemLogger systemLogger) throws AppException {

    try {
      var config = executeDependency.reader(args).read();

      if (showHelpOrVersion(config)) {
        return 0;
      }

      return executeCore(executeDependency, config, systemLogger);
    } catch (FinderException | ClientException | IOException | HtmlException | ReaderException exception) {
      throw new AppException(ExceptionUtil.getDefaultMessage(App.class), exception);
    }
  }

  AppExecuteDependency getExecuteDependency() {
    return new AppExecuteDependency();
  }

  private static void showHelp() {
    showHelpSeparator();
    showHelpItem("Usage : qstatus [OPTIONS]");
    showHelpSeparator();
    showHelpItem("qstatus, check issues in your project");
    showHelpSeparator();
    showHelpItem("Options :");
    showHelpItem("   --help, -h            Print this help and quit");
    showHelpItem("   --version, -v         Print current version and quit");
    showHelpItem("   --url URL             SonarQube URL, default value : http://localhost:9000");
    showHelpItem("   --token TOKEN         SonarQube token, default value : $SONAR_USER_TOKEN");
    showHelpItem("   --config FILE         Read defaults from a properties file (url, token, count, sleep,");
    showHelpItem("                         fail-on, report, path, encoding, check, project.KEY=SRC_DIR)");
    showHelpItem("   --check, -c           Check if SonarQube instance responds");
    showHelpItem("   --count N             Attemps count before showing failure, default value : 20");
    showHelpItem("   --sleep MS            Time in milliseconds between two attemps, default value : 5000");
    showHelpItem("   --fail-on SEVERITY    Lowest severity that fails the check: blocker, critical, major, minor"
        + " or info");
    showHelpItem("                         default value : info (any issue fails)");
    showHelpItem("   --report, -r          Create HTML report, delete previous report if no issue");
    showHelpItem("   --path PATH           HTML report path and name, default value : sonarqube-issues.html");
    showHelpItem("   --project:KEY SRC_DIR Pair of key/value project, used in code preview."
        + " Can be specified multiple times");
    showHelpItem("   --encoding, -e        HTML report previews encoding, default value : UTF-8");
    showHelpSeparator();
    showHelpItem("Exit codes : 0 no issue, 1 issues found, 2 error");
  }

  private static void showHelpItem(String helpItem) {
    new SystemLogger().outStream().println(helpItem);
  }

  private static void showHelpSeparator() {
    new SystemLogger().outStream().println();
  }

  private static boolean showHelpOrVersion(Config config) {
    if (config.showHelp()) {
      showHelp();
      return true;
    }

    if (config.showVersion()) {
      new SystemLogger().outStream().println(getVersion());
      return true;
    }

    return false;
  }

  static String getVersion() {
    try (InputStream stream = App.class.getResourceAsStream(VERSION_RESOURCE)) {
      if (stream == null) {
        return UNKNOWN_VERSION;
      }

      var properties = new Properties();
      properties.load(stream);
      return properties.getProperty("version", UNKNOWN_VERSION).trim();
    } catch (IOException exception) {
      System.getLogger(App.class.getName()).log(System.Logger.Level.WARNING, "Unable to read version", exception);
      return UNKNOWN_VERSION;
    }
  }

  private static String getSeverities(String failOn) {
    return switch (failOn.toLowerCase(Locale.ROOT)) {
      case "blocker" -> "BLOCKER";
      case "critical" -> "BLOCKER,CRITICAL";
      case "major" -> "BLOCKER,CRITICAL,MAJOR";
      case "minor" -> "BLOCKER,CRITICAL,MAJOR,MINOR";
      default -> null;
    };
  }

  private static int executeCore(AppExecuteDependency executeDependency, Config config, SystemLogger systemLogger)
      throws ClientException, FinderException, IOException, HtmlException {
    var client = executeDependency.client(config.getSonarAttemptsCount(), config.getSonarAttemptSleepMilliseconds(),
        systemLogger);
    client.setToken(config.getToken());

    var finder = executeDependency.finder(client, systemLogger);

    if (config.check()) {
      finder.wait(config.getSonarUrl());
      return EXIT_OK;
    }

    finder.wait(config.getSonarUrl());
    boolean hasIssues = finder.count(config.getSonarUrl(), getSeverities(config.getFailOn())) > 0;

    if (config.writeReport()) {
      if (hasIssues) {
        var finderResult = finder.find(config.getSonarUrl());
        var bufferWriter = executeDependency.bufferedWriter(config.getReportPath());

        try {
          executeDependency
              .html(finderResult.getIssuesCollection(), finderResult.getComponentsCollection(),
                  config.getProjects(), Charset.forName(config.getEncoding()), bufferWriter, systemLogger)
              .write();
        } finally {
          bufferWriter.close();
        }
      } else {
        executeDependency.deleteReport(config.getReportPath(), systemLogger);
      }
    }

    if (hasIssues) {
      return EXIT_ISSUES;
    }

    return EXIT_OK;
  }

  int execute(String[] args) {
    SystemLogger systemLogger = null;

    try {
      var executeDependency = this.getExecuteDependency();
      systemLogger = executeDependency.systemLogger();
      var exitCode = this.execute(args, executeDependency, systemLogger);

      if (exitCode != 0) {
        systemLogger.err("Failed : exiting with code " + exitCode);
        return exitCode;
      }
    } catch (AppException exception) {
      systemLogger.err("Failed because exception : " + exception);
      exception.printStackTrace(systemLogger.errStream());
      systemLogger.err("Failed : exiting with code " + EXIT_ERROR);
      return EXIT_ERROR;
    }

    return EXIT_OK;
  }
}
