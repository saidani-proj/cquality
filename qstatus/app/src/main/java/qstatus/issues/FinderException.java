/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.issues;

public class FinderException extends RuntimeException {
  public FinderException(String message) {
    super(message);
  }

  public FinderException(String message, Throwable cause) {
    super(message, cause);
  }
}
