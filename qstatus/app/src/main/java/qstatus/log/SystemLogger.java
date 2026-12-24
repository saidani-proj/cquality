/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.log;

import java.io.PrintStream;

public class SystemLogger {
  public static final String BLOCK_END = "-----------------------------------------";
  private static final String LINE_SEPARATOR = System.lineSeparator();

  public PrintStream outStream() {
    return stream("out");
  }

  public PrintStream errStream() {
    return stream("err");
  }

  private static PrintStream stream(String fieldName) {
    try {
      var field = System.class.getField(fieldName);
      return (PrintStream) field.get(null);
    } catch (ReflectiveOperationException exception) {
      throw new IllegalStateException("Unable to access System." + fieldName, exception);
    }
  }

  public void info(String message) {
    outStream().print("[INFO] : " + message + LINE_SEPARATOR);
  }

  public void err(String message) {
    errStream().print("[ERR ] : " + message + LINE_SEPARATOR);
  }
}
