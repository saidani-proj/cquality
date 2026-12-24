/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.app;

public class AppException extends RuntimeException {
  public AppException(String message, Throwable cause) {
    super(message, cause);
  }
}
