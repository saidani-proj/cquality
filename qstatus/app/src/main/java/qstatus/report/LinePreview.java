/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.report;

class LinePreview {
  private final int number;
  private final String line;
  private boolean issueLine;
  private int start;
  private int end;

  LinePreview(int number, String line, int start, int end) {
    this.number = number;
    this.line = line;
    this.start = start;
    this.end = end;
    this.issueLine = true;
  }

  LinePreview(int number, String line) {
    this.number = number;
    this.line = line;
  }

  int getNumber() {
    return number;
  }

  String getLine() {
    return line;
  }

  boolean isIssueLine() {
    return issueLine;
  }

  int getStart() {
    return start;
  }

  int getEnd() {
    return end;
  }
}
