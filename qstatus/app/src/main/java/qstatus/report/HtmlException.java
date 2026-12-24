/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.report;

public class HtmlException extends RuntimeException {
  public HtmlException(String message) {
    super(message);
  }

  public HtmlException(String message, Throwable cause) {
    super(message, cause);
  }
}
