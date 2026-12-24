/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.report;

import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.nio.charset.Charset;

class FilePreviewGetPreviewDependency {
  BufferedReader bufferedReader(String filePath, Charset encoding) throws IOException {
    return new BufferedReader(new FileReader(filePath, encoding));
  }
}
