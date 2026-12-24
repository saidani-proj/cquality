/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.http;

import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.MalformedURLException;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.util.Base64;

import qstatus.log.SystemLogger;
import qstatus.util.ExceptionUtil;

public class Client {
  private static final String ATTEMPTS = "attempt(s)";
  public static final int DEFAULT_CORRECT_RESPONSE_CODE = 200;
  public static final int HTTP_UNAUTHORIZED = 401;
  public static final int HTTP_FORBIDDEN = 403;
  private static final int CONNECT_TIMEOUT_MILLISECONDS = 10_000;
  private static final int READ_TIMEOUT_MILLISECONDS = 30_000;
  private final int attemptsCount;
  private final int attemptSleepMilliseconds;
  private final SystemLogger logger;
  private String token;

  public Client(int attemptsCount, int attemptSleepMilliseconds, SystemLogger logger) {
    validate(attemptsCount, attemptSleepMilliseconds);
    this.attemptsCount = attemptsCount;
    this.attemptSleepMilliseconds = attemptSleepMilliseconds;
    this.logger = logger;
  }

  private static void validate(int attemptsCount, int attemptSleepMilliseconds) {
    if (attemptsCount <= 0) {
      throw new ClientException("'attemptsCount' argument cannot be zero nor negative (" + attemptsCount + ")");
    }

    if (attemptSleepMilliseconds < 0) {
      throw new ClientException(
          "'attemptSleepMilliSeconds' argument cannot be negative (" + attemptSleepMilliseconds + ")");
    }
  }

  public int getAttemptsCount() {
    return attemptsCount;
  }

  public int getAttemptSleepMilliseconds() {
    return attemptSleepMilliseconds;
  }

  public String getToken() {
    return token;
  }

  public void setToken(String token) {
    this.token = token;
  }

  public void on(String url, int correctResponseCode, boolean asAdmin, Action action) throws ClientException {
    var dependency = getClientOnDependency();

    logger.info("Waiting correct response from '" + url + "'");

    var hasCorrectResponse = false;
    Exception lastException = null;
    int responseCode = -1;

    for (var i = 0; i < attemptsCount && !hasCorrectResponse; i++) {
      logger.info("Attempt " + (i + 1) + "/" + attemptsCount);

      try {
        dependency.connection(url, asAdmin);
      } catch (IOException | IllegalArgumentException exception) {
        Throwable cause = exception;
        if (exception instanceof IllegalArgumentException) {
          var malformedUrlException = new MalformedURLException("Invalid URL: " + url);
          malformedUrlException.initCause(exception);
          cause = malformedUrlException;
        }
        throw new ClientException(ExceptionUtil.getDefaultMessage(ClientException.class), cause);
      }

      try {
        responseCode = dependency.connectionResponseCode();

        if (responseCode == HTTP_UNAUTHORIZED) {
          throw new ClientException("Authentication required by SonarQube (HTTP 401)", responseCode);
        }

        if (responseCode == HTTP_FORBIDDEN) {
          throw new ClientException("Access denied by SonarQube (HTTP 403)", responseCode);
        }

        if (responseCode == correctResponseCode) {
          runAction(action, dependency.connectionInputStream());
          hasCorrectResponse = true;
          logger.info("Succeeded after " + (i + 1) + " " + ATTEMPTS);
          logger.info(SystemLogger.BLOCK_END);
        }
      } catch (IOException | ActionException exception) {
        lastException = exception;
      } finally {
        dependency.connectionDisconnect();
      }

      retry(hasCorrectResponse);
    }

    checkFailure(hasCorrectResponse, responseCode, lastException);
  }

  private static void runAction(Action action, InputStream stream) throws ActionException {
    if (action != null) {
      action.run(stream);
    }
  }

  public void on(String url, boolean asAdmin, Action action) throws ClientException {
    on(url, DEFAULT_CORRECT_RESPONSE_CODE, asAdmin, action);
  }

  public void on(String url, Action action) throws ClientException {
    on(url, DEFAULT_CORRECT_RESPONSE_CODE, false, action);
  }

  ClientOnDependency getClientOnDependency() {
    return new ClientOnDependency(token);
  }

  static HttpURLConnection createConnection(String url, boolean asAdmin, String token) throws IOException {
    var connection = (HttpURLConnection) URI.create(url).toURL().openConnection();
    connection.setConnectTimeout(CONNECT_TIMEOUT_MILLISECONDS);
    connection.setReadTimeout(READ_TIMEOUT_MILLISECONDS);

    if (token != null && !token.isEmpty()) {
      connection.setRequestProperty("Authorization", basicAuthorization(token + ":"));
    }
    if ((token == null || token.isEmpty()) && asAdmin) {
      connection.setRequestProperty("Authorization", basicAuthorization("admin:admin"));
    }

    return connection;
  }

  private static String basicAuthorization(String credentials) {
    return "Basic " + Base64.getEncoder().encodeToString(credentials.getBytes(StandardCharsets.UTF_8));
  }

  private void retry(boolean hasCorrectResponse) {
    try {
      if (!hasCorrectResponse && attemptSleepMilliseconds > 0) {
        Thread.sleep(attemptSleepMilliseconds);
      }
    } catch (InterruptedException exception) {
      Thread.currentThread().interrupt();
    }
  }

  private void checkFailure(boolean hasCorrectResponse, int responseCode, Exception lastException)
      throws ClientException {
    if (!hasCorrectResponse) {
      logger.err("Failed after " + attemptsCount + " " + ATTEMPTS);
      logger.err(SystemLogger.BLOCK_END);
      var responseCodeMessage = "";
      if (responseCode != -1) {
        responseCodeMessage = " (Last response code was " + responseCode + ")";
      }
      throw new ClientException(
          "Enable to get correct response after " + attemptsCount + " " + ATTEMPTS + responseCodeMessage,
          lastException);
    }
  }
}
