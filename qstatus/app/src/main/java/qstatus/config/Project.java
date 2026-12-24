/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.config;

public class Project {
  private final String name;
  private final String rootPath;

  public Project(String name, String rootPath) {
    this.name = name;
    this.rootPath = rootPath;
  }

  public String getName() {
    return name;
  }

  public String getRootPath() {
    return rootPath;
  }
}
