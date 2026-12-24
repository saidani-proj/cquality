/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.report;

import java.nio.charset.Charset;

class HtmlWriteDependency {
  FilePreview filePreview(String filePath, Charset encoding, Range range) {
    return new FilePreview(filePath, encoding, range);
  }
}
