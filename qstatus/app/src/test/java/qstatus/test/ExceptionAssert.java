/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.test;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertTrue;

public final class ExceptionAssert {
  private ExceptionAssert() {
  }

  public static void checkType(Class<?> type, Throwable exception) {
    assertNotNull(exception);

    if (exception != null) {
      assertTrue(exception.getClass().isAssignableFrom(type));
    }
  }

  public static void checkMessage(String message, Throwable exception) {
    assertNotNull(exception);

    if (exception != null) {
      assertEquals(message, exception.getMessage());
    }
  }
}
