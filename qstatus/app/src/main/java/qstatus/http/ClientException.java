/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.http;

public class ClientException extends RuntimeException {
  private final int responseCode;

  public ClientException(String message) {
    this(message, -1, null);
  }

  public ClientException(String message, Throwable cause) {
    this(message, -1, cause);
  }

  public ClientException(String message, int responseCode) {
    this(message, responseCode, null);
  }

  public ClientException(String message, int responseCode, Throwable cause) {
    super(message, cause);
    this.responseCode = responseCode;
  }

  public int getResponseCode() {
    return responseCode;
  }
}
