/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.config;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.Arrays;
import java.util.List;

import org.junit.Rule;
import org.junit.Test;
import org.junit.rules.ExpectedException;

public class ReaderTest {
  private static final String PROJECT_ARGUMENT = "--project:";

  @Rule
  public final ExpectedException expectedExceptionRule = ExpectedException.none();

  @Test
  public void testReadCorrectArgsWhiteSpaces() throws ReaderException {
    assertTrue(new Reader(new String[] { "-r", "" }).read().writeReport());
  }

  @Test
  public void testReadCorrectArgsHelpLong() throws ReaderException {
    assertTrue(new Reader(new String[] { "--help" }).read().showHelp());
  }

  @Test
  public void testReadCorrectArgsHelpShort() throws ReaderException {
    assertTrue(new Reader(new String[] { "-h" }).read().showHelp());
  }

  @Test
  public void testReadCorrectArgsVersionLong() throws ReaderException {
    assertTrue(new Reader(new String[] { "--version" }).read().showVersion());
  }

  @Test
  public void testReadCorrectArgsVersionShort() throws ReaderException {
    assertTrue(new Reader(new String[] { "-v" }).read().showVersion());
  }

  @Test
  public void testReadCorrectArgsUrl() throws ReaderException {
    final var URL = "https://sonarcloud.io:9000";

    assertEquals(URL, new Reader(new String[] { "--url", URL }).read().getSonarUrl());
  }

  @Test
  public void testReadCorrectArgsCount() throws ReaderException {
    final var COUNT = 15;

    assertEquals(COUNT,
        new Reader(new String[] { "--count", Integer.toString(COUNT) }).read().getSonarAttemptsCount());
  }

  @Test
  public void testReadCorrectArgsSleep() throws ReaderException {
    final var SLEEP = 500;

    assertEquals(SLEEP, new Reader(new String[] { "--sleep", Integer.toString(SLEEP) }).read()
        .getSonarAttemptSleepMilliseconds());
  }

  @Test
  public void testReadCorrectArgsReportLong() throws ReaderException {
    assertTrue(new Reader(new String[] { "--report" }).read().writeReport());
  }

  @Test
  public void testReadCorrectArgsReportShort() throws ReaderException {
    assertTrue(new Reader(new String[] { "-r" }).read().writeReport());
  }

  @Test
  public void testReadCorrectArgsPath() throws ReaderException {
    final var PATH = "output-test.html";

    assertEquals(PATH, new Reader(new String[] { "--path", PATH }).read().getReportPath());
  }

  private static <T> int getIterableCount(Iterable<T> iterable) {
    var iterator = iterable.iterator();
    var count = 0;

    while (iterator.hasNext()) {
      count++;
      iterator.next();
    }

    return count;
  }

  @Test
  public void testReadCorrectArgsProject0() throws ReaderException {
    assertEquals(0, getIterableCount(new Reader(new String[0]).read().getProjects()));
  }

  @Test
  public void testReadCorrectArgsProject1() throws ReaderException {
    final var PROJECT_NAME = "src:key";
    final var PROJECT_ROOT_PATH = "src/value";

    var projects = new Reader(new String[] { PROJECT_ARGUMENT + PROJECT_NAME, PROJECT_ROOT_PATH }).read()
        .getProjects();

    assertEquals(1, getIterableCount(projects));

    for (Project project : projects) {
      assertEquals(PROJECT_NAME, project.getName());
      assertEquals(PROJECT_ROOT_PATH, project.getRootPath());
    }
  }

  @Test
  public void testReadCorrectArgsProject2() throws ReaderException {
    final var PROJECT1_NAME = "src:key1";
    final var PROJECT1_ROOT_PATH = "src/value1";
    final var PROJECT2_NAME = "src:key2";
    final var PROJECT2_ROOT_PATH = "src/value2";

    var projects = new Reader(new String[] { PROJECT_ARGUMENT + PROJECT1_NAME, PROJECT1_ROOT_PATH,
        PROJECT_ARGUMENT + PROJECT2_NAME, PROJECT2_ROOT_PATH }).read().getProjects();

    final var PROJECTS_COUNT = 2;
    assertEquals(PROJECTS_COUNT, getIterableCount(projects));

    var projectNames = List.of(PROJECT1_NAME, PROJECT2_NAME);
    var projectRootPaths = List.of(PROJECT1_ROOT_PATH, PROJECT2_ROOT_PATH);
    var i = 0;

    for (Project project : projects) {
      assertEquals(projectNames.get(i), project.getName());
      assertEquals(projectRootPaths.get(i), project.getRootPath());

      i++;
    }
  }

  @Test
  public void testReadIncorrectArgsIncoherent() throws ReaderException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Out of arguments");

    new Reader(new String[] { "--path" }).read().getReportPath();
  }

  @Test
  public void testReadIncorrectArgsUnknown() throws ReaderException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Unknown argument '--unknown'");

    new Reader(new String[] { "--unknown" }).read().getReportPath();
  }

  @Test
  public void testOnUrlIncorrect() throws ReaderException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Unknown argument '--unknown'");

    new Reader(new String[] { "--unknown" }).read().getReportPath();
  }

  @Test
  public void testReadCorrectArgsEncodingLong() throws ReaderException {
    final var ENCODING = "windows-1252";

    assertEquals(ENCODING, new Reader(new String[] { "--encoding", ENCODING }).read().getEncoding());
  }

  @Test
  public void testReadCorrectArgsEncodingShort() throws ReaderException {
    final var ENCODING = "windows-1252";

    assertEquals(ENCODING, new Reader(new String[] { "-e", ENCODING }).read().getEncoding());
  }

  @Test
  public void testReadCorrectArgsCheckLong() throws ReaderException {
    assertTrue(new Reader(new String[] { "--check" }).read().check());
  }

  @Test
  public void testReadCorrectArgsCheckShort() throws ReaderException {
    assertTrue(new Reader(new String[] { "-c" }).read().check());
  }

  @Test
  public void testReadCorrectArgsToken() throws ReaderException {
    final var TOKEN = "squ_0123456789";

    assertEquals(TOKEN, new Reader(new String[] { "--token", TOKEN }).read().getToken());
  }

  @Test
  public void testReadCorrectArgsFailOn() throws ReaderException {
    assertEquals("critical", new Reader(new String[] { "--fail-on", "CRITICAL" }).read().getFailOn());
  }

  @Test
  public void testReadIncorrectArgsFailOn() throws ReaderException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Invalid --fail-on value 'fatal'");

    new Reader(new String[] { "--fail-on", "fatal" }).read();
  }

  @Test
  public void testReadIncorrectArgsCount() throws ReaderException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Invalid integer value for '--count': 'abc'");

    new Reader(new String[] { "--count", "abc" }).read();
  }

  @Test
  public void testReadIncorrectArgsSleep() throws ReaderException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Invalid integer value for '--sleep': 'abc'");

    new Reader(new String[] { "--sleep", "abc" }).read();
  }

  @Test
  public void testReadIncorrectArgsEncoding() throws ReaderException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Invalid encoding 'BOGUS'");

    new Reader(new String[] { "--encoding", "BOGUS" }).read();
  }

  @Test
  public void testReadIncorrectConfigCount() throws ReaderException, IOException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Invalid integer value for 'count': 'abc'");

    var file = Files.createTempFile(Paths.get("target"), "qstatus", ".properties");

    try {
      Files.write(file, Arrays.asList("count=abc"));
      new Reader(new String[] { "--config", file.toString() }).read();
    } finally {
      Files.deleteIfExists(file);
    }
  }

  @Test
  public void testReadIncorrectConfigEncoding() throws ReaderException, IOException {
    expectedExceptionRule.expect(ReaderException.class);
    expectedExceptionRule.expectMessage("Invalid encoding 'BOGUS'");

    var file = Files.createTempFile(Paths.get("target"), "qstatus", ".properties");

    try {
      Files.write(file, Arrays.asList("encoding=BOGUS"));
      new Reader(new String[] { "--config", file.toString() }).read();
    } finally {
      Files.deleteIfExists(file);
    }
  }

  @Test
  public void testReadConfigFile() throws ReaderException, IOException {
    var file = Files.createTempFile(Paths.get("target"), "qstatus", ".properties");

    try {
      Files.write(file, Arrays.asList(
          "url=https://sonar.example.com",
          "fail-on=critical",
          "count=3",
          "report=true",
          "project.my-key=/tmp/src"));

      final var EXPECTED_COUNT = 7;
      var config = new Reader(new String[] { "--config", file.toString(), "--count",
          Integer.toString(EXPECTED_COUNT) }).read();

      assertEquals("https://sonar.example.com", config.getSonarUrl());
      assertEquals("critical", config.getFailOn());
      assertEquals(EXPECTED_COUNT, config.getSonarAttemptsCount());
      assertTrue(config.writeReport());
      assertEquals(1, getIterableCount(config.getProjects()));
    } finally {
      Files.deleteIfExists(file);
    }
  }
}
