/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.http;

import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;

class ClientOnDependency {
  private HttpURLConnection connection;
  private final String token;

  ClientOnDependency() {
    this(null);
  }

  ClientOnDependency(String token) {
    this.token = token;
    connection = null;
  }

  void connection(String url, boolean asAdmin) throws IOException {
    connection = Client.createConnection(url, asAdmin, token);
  }

  int connectionResponseCode() throws IOException {
    return connection.getResponseCode();
  }

  void connectionDisconnect() {
    connection.disconnect();
  }

  InputStream connectionInputStream() throws IOException {
    return connection.getInputStream();
  }
}
