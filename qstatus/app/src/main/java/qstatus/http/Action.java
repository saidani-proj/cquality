/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.http;

import java.io.InputStream;

@FunctionalInterface
public interface Action {
  void run(InputStream stream) throws ActionException;
}
