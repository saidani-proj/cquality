/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.issues;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;

import org.json.JSONException;
import org.json.JSONObject;

import qstatus.http.ActionException;
import qstatus.http.Client;
import qstatus.http.ClientException;
import qstatus.log.SystemLogger;
import qstatus.util.ExceptionUtil;

public class Finder {
  private static final String ATTEMPTS = "attempt(s)";
  public static final int ISSUES_MAX_LIMIT = 500;
  private final Client client;
  private final SystemLogger logger;

  public Finder(Client client, SystemLogger logger) {
    this.client = client;
    this.logger = logger;
  }

  public void wait(String baseUrl) throws FinderException {
    logger.info("Waiting analysis");
    var done = false;

    try {
      for (var i = 0; i < client.getAttemptsCount() && !done; i++) {
        logger.info("Waiting analysis : attempt " + (i + 1) + "/" + client.getAttemptsCount());

        final var activityJsonText = new StringBuilder();

        client.on(baseUrl + "/api/ce/activity_status", true, (InputStream stream) -> {
          try {
            fillTextResponse(activityJsonText, stream);
          } catch (IOException exception) {
            throw new ActionException("Waiting analysis failed", exception);
          }
        });

        var activityObject = new JSONObject(activityJsonText.toString());
        var failing = activityObject.getInt("failing");

        if (failing != 0) {
          throw new FinderException(
              "Finding " + failing + " failed activities, resolve failures and restart SonarQube");
        }

        var pending = activityObject.getInt("pending");
        var inProgress = activityObject.getInt("inProgress");

        if (pending + inProgress == 0) {
          logger.info("Waiting done after " + (i + 1) + " " + ATTEMPTS);
          done = true;
        } else {
          logger.info("Pending activities : " + pending + ", in progress activities : " + inProgress);
        }

        logger.info(SystemLogger.BLOCK_END);
        retry(done);
      }
    } catch (ClientException exception) {
      throw toFinderException(exception);
    } catch (JSONException exception) {
      throw new FinderException(ExceptionUtil.getDefaultMessage(Finder.class), exception);
    }

    if (!done) {
      logger.err("Waiting analysis : failed after " + client.getAttemptsCount() + " " + ATTEMPTS);
      logger.err(SystemLogger.BLOCK_END);
      throw new FinderException("Waiting analysis failed after " + client.getAttemptsCount() + " " + ATTEMPTS);
    }
  }

  private FinderException toFinderException(ClientException exception) {
    if (exception.getResponseCode() == Client.HTTP_UNAUTHORIZED) {
      logger.err("Authentication required (HTTP 401): provide a SonarQube User Token");
      logger.err("Use --token or set SONAR_USER_TOKEN with a User Token from an administrator account");
      logger.err(SystemLogger.BLOCK_END);
      return new FinderException(
          "Waiting analysis failed: authentication required (HTTP 401), use a User Token with "
              + "'Administer System' permission",
          exception);
    }

    if (exception.getResponseCode() == Client.HTTP_FORBIDDEN) {
      logger.err("Access denied (HTTP 403): the token lacks 'Administer System' permission");
      logger.err("Use a SonarQube User Token from an administrator account");
      logger.err(SystemLogger.BLOCK_END);
      return new FinderException(
          "Waiting analysis failed: access denied (HTTP 403), use a User Token with "
              + "'Administer System' permission",
          exception);
    }

    return new FinderException(ExceptionUtil.getDefaultMessage(Finder.class), exception);
  }

  public int count(String baseUrl) throws FinderException {
    return count(baseUrl, null);
  }

  public int count(String baseUrl, String severities) throws FinderException {
    try {
      logger.info("Finding issues count");
      final var issuesJsonText = new StringBuilder();
      var url = baseUrl + "/api/issues/search?pageSize=1&resolved=false";

      if (severities != null && !severities.isEmpty()) {
        url += "&severities=" + severities;
      }

      client.on(url, false, (InputStream stream) -> {
        try {
          fillTextResponse(issuesJsonText, stream);
        } catch (IOException exception) {
          throw new ActionException("Finding issues count failed", exception);
        }
      });

      var count = new JSONObject(issuesJsonText.toString()).getInt("total");
      logger.info("Issues count is " + count);
      logger.info(SystemLogger.BLOCK_END);

      return count;
    } catch (ClientException | JSONException exception) {
      throw new FinderException(ExceptionUtil.getDefaultMessage(Finder.class), exception);
    }
  }

  public FinderResult find(String baseUrl, int limit) throws FinderException {
    try {
      if (limit < 0) {
        limit = -1;
      }

      if (limit > ISSUES_MAX_LIMIT) {
        throw new FinderException("'limit' argument cannot be greater than " + ISSUES_MAX_LIMIT);
      }

      logger.info("Finding issues");
      final var issuesJsonText = new StringBuilder();

      client.on(baseUrl + "/api/issues/search?pageSize=" + limit + "&resolved=false", false,
          (InputStream stream) -> {
        try {
          fillTextResponse(issuesJsonText, stream);
        } catch (IOException exception) {
          throw new ActionException("Finding issues failed", exception);
        }
      });

      var jsonObject = new JSONObject(issuesJsonText.toString());
      var issuesCollection = getIssuesCollection(jsonObject);
      logger.info("Found " + issuesCollection.count() + " issues");
      logger.info(SystemLogger.BLOCK_END);

      return new FinderResult(issuesCollection, getComponentsCollection(jsonObject));
    } catch (ClientException | JSONException exception) {
      throw new FinderException(ExceptionUtil.getDefaultMessage(Finder.class), exception);
    }
  }

  public FinderResult find(String baseUrl) throws FinderException {
    return find(baseUrl, -1);
  }

  private static IssuesCollection getIssuesCollection(JSONObject jsonObject) throws JSONException {
    var issuesCollection = new IssuesCollection(jsonObject.getInt("total"));
    var jsonObjectIssues = jsonObject.getJSONArray("issues");
    var count = jsonObjectIssues.length();

    for (var i = 0; i < count; i++) {
      issuesCollection.addIssue(jsonObjectIssues.getJSONObject(i));
    }

    return issuesCollection;
  }

  private static ComponentsCollection getComponentsCollection(JSONObject jsonObject) throws JSONException {
    var componentsCollection = new ComponentsCollection();
    var jsonObjectComponents = jsonObject.getJSONArray("components");
    var count = jsonObjectComponents.length();

    for (var i = 0; i < count; i++) {
      componentsCollection.addComponent(jsonObjectComponents.getJSONObject(i));
    }

    return componentsCollection;
  }

  private static void fillTextResponse(StringBuilder stringBuilder, InputStream stream) throws IOException {
    try (var bufferedReader = new BufferedReader(new InputStreamReader(stream, StandardCharsets.UTF_8))) {
      int c;
      while ((c = bufferedReader.read()) != -1) {
        stringBuilder.append((char) c);
      }
    }
  }

  private void retry(boolean done) {
    try {
      if (!done && client.getAttemptSleepMilliseconds() > 0) {
        Thread.sleep(client.getAttemptSleepMilliseconds());
      }
    } catch (InterruptedException exception) {
      Thread.currentThread().interrupt();
    }
  }
}
