/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.util;

import static org.junit.Assert.assertEquals;

import org.junit.Test;

public class ExceptionUtilTest {
  @Test
  public void testGetDefaultMessage() {
    assertEquals("Exception in class " + ExceptionUtil.class.getName(),
        ExceptionUtil.getDefaultMessage(ExceptionUtil.class));
  }
}
