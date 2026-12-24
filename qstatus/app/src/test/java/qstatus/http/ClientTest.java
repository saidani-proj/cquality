/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.http;

import static org.junit.Assert.assertEquals;

import java.io.IOException;
import java.io.InputStream;
import java.net.MalformedURLException;
import java.net.UnknownHostException;
import java.nio.charset.StandardCharsets;

import org.hamcrest.core.IsInstanceOf;
import org.junit.Test;
import org.mockito.Mockito;

import qstatus.log.SystemLogger;
import qstatus.test.ExceptionAssert;
import qstatus.test.StandardTest;
import qstatus.test.TestException;
import qstatus.util.ExceptionUtil;

public class ClientTest extends StandardTest {
  private static final String URL = "http://localhost:9580";

  @Test
  public void testConstructorIncorrectCount() throws ClientException {
    expectedExceptionRule.expect(ClientException.class);
    expectedExceptionRule.expectMessage("'attemptsCount' argument cannot be zero nor negative (-2)");

    final int ATTEMPTS_COUNT = -2;
    new Client(ATTEMPTS_COUNT, 0, null);
  }

  @Test
  public void testConstructorIncorrectSleep() throws ClientException {
    expectedExceptionRule.expect(ClientException.class);
    expectedExceptionRule.expectMessage("'attemptSleepMilliSeconds' argument cannot be negative (-500)");

    final int ATTEMPT_SLEEP_MILLISECONDS = -500;
    new Client(1, ATTEMPT_SLEEP_MILLISECONDS, null);
  }

  @Test
  public void testOnUrlIncorrect() throws ClientException {
    expectedExceptionRule.expect(ClientException.class);
    expectedExceptionRule.expectMessage("Exception in class qstatus.http.Client");
    expectedExceptionRule.expectCause(IsInstanceOf.instanceOf(MalformedURLException.class));

    final var ATTEMPT_SLEEP_MILLISECONDS = 1000;
    new Client(1, ATTEMPT_SLEEP_MILLISECONDS, new SystemLogger()).on("Incorrect url", null);
  }

  @Test
  public void testOnUrlCorrectNotResponding() throws ClientException {
    expectedExceptionRule.expect(ClientException.class);
    expectedExceptionRule.expectMessage("Enable to get correct response after 1 attempt(s)");
    expectedExceptionRule.expectCause(IsInstanceOf.instanceOf(UnknownHostException.class));

    final var ATTEMPT_SLEEP_MILLISECONDS = 1000;
    new Client(1, ATTEMPT_SLEEP_MILLISECONDS, new SystemLogger()).on("http://unfound_url", null);
  }

  @Test
  public void testOnUrlCorrectRespondingIncorrectCode() throws TestException {
    expectedExceptionRule.expect(TestException.class);
    expectedExceptionRule.expectCause(IsInstanceOf.instanceOf(ClientException.class));

    try {
      final var ATTEMPTS_COUNT = 2;
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE + 1, new Client(ATTEMPTS_COUNT, 0, new SystemLogger()))
          .on(URL, null);
    } catch (IOException | ClientException exception) {
      ExceptionAssert.checkMessage(
          "Enable to get correct response after 2 attempt(s) (Last response code was 201)", exception);
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnHttp403StopsImmediately() throws TestException {
    expectedExceptionRule.expect(TestException.class);
    expectedExceptionRule.expectCause(IsInstanceOf.instanceOf(ClientException.class));

    try {
      final var ATTEMPTS_COUNT = 3;
      mockClient(Client.HTTP_FORBIDDEN,
          new Client(ATTEMPTS_COUNT, 0, new SystemLogger())).on(URL, null);
    } catch (IOException | ClientException exception) {
      ExceptionAssert.checkType(ClientException.class, exception);
      ExceptionAssert.checkMessage("Access denied by SonarQube (HTTP 403)", exception);
      assertEquals(Client.HTTP_FORBIDDEN, ((ClientException) exception).getResponseCode());
      assertEquals(INFO_WAITING_CORRECT_RESPONSE_FROM + URL + "'" + System.lineSeparator() + "[INFO] : Attempt 1/3"
          + System.lineSeparator(), getOutContent().toString(StandardCharsets.UTF_8));
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnHttp401StopsImmediately() throws TestException {
    expectedExceptionRule.expect(TestException.class);
    expectedExceptionRule.expectCause(IsInstanceOf.instanceOf(ClientException.class));

    try {
      final var ATTEMPTS_COUNT = 3;
      mockClient(Client.HTTP_UNAUTHORIZED,
          new Client(ATTEMPTS_COUNT, 0, new SystemLogger())).on(URL, null);
    } catch (IOException | ClientException exception) {
      ExceptionAssert.checkType(ClientException.class, exception);
      ExceptionAssert.checkMessage("Authentication required by SonarQube (HTTP 401)", exception);
      assertEquals(Client.HTTP_UNAUTHORIZED, ((ClientException) exception).getResponseCode());
      assertEquals(INFO_WAITING_CORRECT_RESPONSE_FROM + URL + "'" + System.lineSeparator() + "[INFO] : Attempt 1/3"
          + System.lineSeparator(), getOutContent().toString(StandardCharsets.UTF_8));
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnUrlCorrectRespondingCorrectCodeDefaultWithoutCallback() throws TestException {
    try {
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE, new Client(1, 0, new SystemLogger())).on(URL, null);
      assertEquals(INFO_WAITING_CORRECT_RESPONSE_FROM + URL + "'" + System.lineSeparator() + INFO_ATTEMPT_1_1
          + System.lineSeparator() + INFO_SUCCEEDED_AFTER_1_ATTEMPT_S + System.lineSeparator() + INFO
          + System.lineSeparator(), getOutContent().toString(StandardCharsets.UTF_8));
    } catch (IOException | ClientException exception) {
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnUrlCorrectRespondingCorrectCodeDefaultWithCallbackExceptionInnerException()
      throws TestException {
    expectedExceptionRule.expect(TestException.class);
    expectedExceptionRule.expectCause(IsInstanceOf.instanceOf(ClientException.class));

    try {
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE, new Client(1, 0, new SystemLogger())).on(URL,
          new Action() {
        @Override
        public void run(InputStream stream) throws ActionException {
          throw new ActionException("Run with exception", new Exception("Action inner exception"));
        }
      });
    } catch (IOException | ClientException exception) {
      ExceptionAssert.checkMessage(
          "Enable to get correct response after 1 attempt(s) (Last response code was 200)", exception);
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnUrlCorrectRespondingCorrectCodeDefaultWithCallbackException() throws TestException {
    expectedExceptionRule.expect(TestException.class);
    expectedExceptionRule.expectCause(IsInstanceOf.instanceOf(ClientException.class));

    try {
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE, new Client(1, 0, new SystemLogger())).on(URL,
          new Action() {
        @Override
        public void run(InputStream stream) throws ActionException {
          throw new ActionException("Run with exception");
        }
      });
    } catch (IOException | ClientException exception) {
      ExceptionAssert.checkType(ClientException.class, exception);
      ExceptionAssert.checkMessage(
          "Enable to get correct response after 1 attempt(s) (Last response code was 200)", exception);
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnUrlCorrectRespondingCorrectCodeDefaultWithCallback() throws TestException {
    try {
      final var RUN_EXECUTED_MESSAGE = "Run executed";

      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE, new Client(1, 0, new SystemLogger())).on(URL,
          new Action() {
        @Override
        public void run(InputStream stream) throws ActionException {
          new SystemLogger().outStream().println(RUN_EXECUTED_MESSAGE);
        }
      });

      assertEquals(
          INFO_WAITING_CORRECT_RESPONSE_FROM + URL + "'" + System.lineSeparator() + INFO_ATTEMPT_1_1
              + System.lineSeparator() + RUN_EXECUTED_MESSAGE + System.lineSeparator()
              + INFO_SUCCEEDED_AFTER_1_ATTEMPT_S + System.lineSeparator() + INFO + System.lineSeparator(),
          getOutContent().toString(StandardCharsets.UTF_8));
    } catch (IOException | ClientException exception) {
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnUrlCorrectRespondingCorrectCode() throws TestException {
    try {
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE + 1, new Client(1, 0, new SystemLogger())).on(URL,
          Client.DEFAULT_CORRECT_RESPONSE_CODE + 1, false, null);
      assertEquals(INFO_WAITING_CORRECT_RESPONSE_FROM + URL + "'" + System.lineSeparator() + INFO_ATTEMPT_1_1
          + System.lineSeparator() + INFO_SUCCEEDED_AFTER_1_ATTEMPT_S + System.lineSeparator() + INFO
          + System.lineSeparator(), getOutContent().toString(StandardCharsets.UTF_8));
    } catch (IOException | ClientException exception) {
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnCountGreaterThan1() throws TestException {
    expectedExceptionRule.expect(TestException.class);
    expectedExceptionRule.expectCause(IsInstanceOf.instanceOf(ClientException.class));

    try {
      final var ATTEMPTS_COUNT = 3;
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE + 1, new Client(ATTEMPTS_COUNT, 0, new SystemLogger()))
          .on(URL, null);
    } catch (IOException | ClientException exception) {
      ExceptionAssert.checkMessage(
          "Enable to get correct response after 3 attempt(s) (Last response code was 201)", exception);
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnAdminAuthorization() throws TestException {
    try {
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE, new Client(1, 0, new SystemLogger())).on(URL, true, null);
      assertEquals(INFO_WAITING_CORRECT_RESPONSE_FROM + URL + "'" + System.lineSeparator() + INFO_ATTEMPT_1_1
          + System.lineSeparator() + INFO_SUCCEEDED_AFTER_1_ATTEMPT_S + System.lineSeparator() + INFO
          + System.lineSeparator(), getOutContent().toString(StandardCharsets.UTF_8));
    } catch (IOException | ClientException exception) {
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnLogError() throws TestException {
    expectedExceptionRule.expect(TestException.class);

    try {
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE + 1, new Client(1, 0, new SystemLogger())).on(URL, null);
    } catch (IOException | ClientException exception) {
      assertEquals(
          "[ERR ] : Failed after 1 attempt(s)" + System.lineSeparator()
              + "[ERR ] : -----------------------------------------" + System.lineSeparator(),
          getErrContent().toString(StandardCharsets.UTF_8));
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  @Test
  public void testOnLogInfo() throws TestException {
    try {
      mockClient(Client.DEFAULT_CORRECT_RESPONSE_CODE, new Client(1, 0, new SystemLogger())).on(URL, null);

      assertEquals(INFO_WAITING_CORRECT_RESPONSE_FROM + URL + "'" + System.lineSeparator() + INFO_ATTEMPT_1_1
          + System.lineSeparator() + INFO_SUCCEEDED_AFTER_1_ATTEMPT_S + System.lineSeparator() + INFO
          + System.lineSeparator(), getOutContent().toString(StandardCharsets.UTF_8));
    } catch (IOException | ClientException exception) {
      throw new TestException(ExceptionUtil.getDefaultMessage(ClientTest.class), exception);
    }
  }

  private static Client mockClient(int responseCode, Client client) throws IOException {
    var mockedClientOnDependency = Mockito.mock(ClientOnDependency.class);

    Mockito.doNothing().when(mockedClientOnDependency).connection(Mockito.anyString(), Mockito.anyBoolean());
    Mockito.doReturn(responseCode).when(mockedClientOnDependency).connectionResponseCode();

    var mockedClient = Mockito.spy(client);

    Mockito.doReturn(mockedClientOnDependency).when(mockedClient).getClientOnDependency();
    return mockedClient;
  }
}
