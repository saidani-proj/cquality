/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.app;

import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;

import qstatus.config.Project;
import qstatus.config.Reader;
import qstatus.http.Client;
import qstatus.http.ClientException;
import qstatus.issues.ComponentsCollection;
import qstatus.issues.Finder;
import qstatus.issues.IssuesCollection;
import qstatus.log.SystemLogger;
import qstatus.report.Html;

class AppExecuteDependency {
  Reader reader(String[] args) {
    return new Reader(args);
  }

  SystemLogger systemLogger() {
    return new SystemLogger();
  }

  Client client(int attemptsCount, int attemptSleepMilliseconds, SystemLogger logger) throws ClientException {
    return new Client(attemptsCount, attemptSleepMilliseconds, logger);
  }

  Finder finder(Client client, SystemLogger systemLogger) {
    return new Finder(client, systemLogger);
  }

  BufferedWriter bufferedWriter(String reportPath) throws IOException {
    return new BufferedWriter(new FileWriter(reportPath, StandardCharsets.UTF_8));
  }

  void deleteReport(String reportPath, SystemLogger logger) throws IOException {
    if (Files.deleteIfExists(Paths.get(reportPath))) {
      logger.info("Removed previous report '" + reportPath + "' (no issues found)");
    } else {
      logger.info("No issues found, no previous report to remove");
    }
  }

  Html html(IssuesCollection issuesCollection, ComponentsCollection componentsCollection, Iterable<Project> projects,
      Charset encoding, BufferedWriter bufferedWriter, SystemLogger logger) {
    return new Html(issuesCollection, componentsCollection, projects, encoding, bufferedWriter, logger);
  }
}
