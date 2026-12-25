/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.test;

import java.io.ByteArrayOutputStream;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.regex.Pattern;

import org.junit.After;
import org.junit.Before;
import org.junit.Rule;
import org.junit.rules.ExpectedException;

import qstatus.log.SystemLogger;

public class StandardTest {
  private static final PrintStream ORIGINAL_OUT = new SystemLogger().outStream();
  private static final PrintStream ORIGINAL_ERR = new SystemLogger().errStream();
  private static final Pattern MOCKITO_WARNING = Pattern.compile(
      "^(?:Mockito is currently self-attaching.*|WARNING: A Java agent has been loaded dynamically.*|"
          + "WARNING: If a serviceability tool is in use.*|WARNING: If a serviceability tool is not in use.*|"
          + "WARNING: Dynamic loading of agents will be disallowed.*)\\R?",
      Pattern.MULTILINE);
  public static final String INFO_WAITING_CORRECT_RESPONSE_FROM = "[INFO] : Waiting correct response from '";
  public static final String INFO_SUCCEEDED_AFTER_1_ATTEMPT_S = "[INFO] : Succeeded after 1 attempt(s)";
  public static final String INFO_ATTEMPT_1_1 = "[INFO] : Attempt 1/1";
  public static final String INFO = "[INFO] : -----------------------------------------";
  private final ByteArrayOutputStream outContent = new ByteArrayOutputStream();
  private final ByteArrayOutputStream errContent = new ByteArrayOutputStream();

  @Rule
  public final ExpectedException expectedExceptionRule = ExpectedException.none();

  public ByteArrayOutputStream getOutContent() {
    return outContent;
  }

  public ByteArrayOutputStream getErrContent() {
    var filtered = new ByteArrayOutputStream();
    var content = MOCKITO_WARNING.matcher(errContent.toString(StandardCharsets.UTF_8)).replaceAll("");
    filtered.writeBytes(content.getBytes(StandardCharsets.UTF_8));
    return filtered;
  }

  @Before
  public void before() {
    System.setOut(new PrintStream(outContent, false, StandardCharsets.UTF_8));
    System.setErr(new PrintStream(errContent, false, StandardCharsets.UTF_8));
  }

  @After
  public void after() {
    System.setOut(ORIGINAL_OUT);
    System.setErr(ORIGINAL_ERR);
  }
}
