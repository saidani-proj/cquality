/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.report;

class IssueFile {
  private final String name;
  private final String path;

  IssueFile(String name, String path) {
    this.name = name;
    this.path = path;
  }

  String getName() {
    return name;
  }

  String getPath() {
    return path;
  }
}
