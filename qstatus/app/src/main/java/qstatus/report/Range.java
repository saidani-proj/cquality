/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.report;

class Range {
  private final int startLine;
  private final int endLine;
  private final int startOffset;
  private final int endOffset;

  Range(int startLine, int endLine, int startOffset, int endOffset) {
    this.startLine = startLine;
    this.endLine = endLine;
    this.startOffset = startOffset;
    this.endOffset = endOffset;
  }

  int getStartLine() {
    return startLine;
  }

  int getEndLine() {
    return endLine;
  }

  int getStartOffset() {
    return startOffset;
  }

  int getEndOffset() {
    return endOffset;
  }
}
