/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.log;

import static org.junit.Assert.assertEquals;

import java.nio.charset.StandardCharsets;

import org.junit.Test;

import qstatus.test.StandardTest;

public class SystemLoggerTest extends StandardTest {
  @Test
  public void testInfo() {
    var logger = new SystemLogger();
    final var INFO = "This is an information message";

    logger.info(INFO);
    assertEquals("[INFO] : " + INFO + System.lineSeparator(), getOutContent().toString(StandardCharsets.UTF_8));
  }

  @Test
  public void testErr() {
    var logger = new SystemLogger();
    final var ERR = "This is an error message";

    logger.err(ERR);
    assertEquals("[ERR ] : " + ERR + System.lineSeparator(), getErrContent().toString(StandardCharsets.UTF_8));
  }
}
