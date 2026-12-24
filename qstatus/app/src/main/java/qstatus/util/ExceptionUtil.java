/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.util;

public final class ExceptionUtil {
  private ExceptionUtil() {
  }

  public static String getDefaultMessage(Class<?> cls) {
    return "Exception in class " + cls.getName();
  }
}
