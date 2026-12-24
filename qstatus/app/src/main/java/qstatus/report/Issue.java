/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.report;

import org.json.JSONObject;

class Issue {
  private final String message;
  private final String type;
  private final String severity;
  private final IssueFile file;
  private final FilePreview filePreview;
  private final JSONObject infos;

  Issue(String message, String type, String severity, IssueFile file, FilePreview filePreview, JSONObject infos) {
    this.message = message;
    this.type = type;
    this.severity = severity;
    this.file = file;
    this.filePreview = filePreview;
    this.infos = infos;
  }

  String getMessage() {
    return message;
  }

  String getType() {
    return type;
  }

  String getSeverity() {
    return severity;
  }

  IssueFile getFile() {
    return file;
  }

  FilePreview getFilePreview() {
    return filePreview;
  }

  JSONObject getInfos() {
    return infos;
  }
}
