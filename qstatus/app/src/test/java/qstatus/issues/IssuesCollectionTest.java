/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.issues;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;

import org.json.JSONObject;
import org.junit.Test;

public class IssuesCollectionTest {
  @Test
  public void testTotal() {
    final var TOTAL = 258;

    assertEquals(TOTAL, new IssuesCollection(TOTAL).total());
  }

  @Test
  public void testAddIssue() {
    var issues = new IssuesCollection(0);

    issues.addIssue(null);

    var jsonObject = new JSONObject();

    issues.addIssue(jsonObject);
    var i = 0;

    for (JSONObject item : issues) {
      if (i == 0) {
        assertNull(item);
      } else {
        assertEquals(jsonObject, item);
      }
      i++;
    }
  }

  @Test
  public void testCount0() {
    assertEquals(0, new IssuesCollection(0).count());
  }

  @Test
  public void testCount() {
    var issues = new IssuesCollection(0);

    issues.addIssue(null);
    issues.addIssue(null);

    final var ISSUES_COUNT = 2;
    assertEquals(ISSUES_COUNT, issues.count());
  }

  @Test
  public void testIterator0() {
    var issues = new IssuesCollection(0);
    var count = 0;

    for (JSONObject item : issues) {
      if (item == null) {
        count++;
      }
    }

    assertEquals(0, count);
  }

  @Test
  public void testIterator1() {
    var issues = new IssuesCollection(0);

    issues.addIssue(null);

    var count = 0;

    for (JSONObject item : issues) {
      if (item == null) {
        count++;
      }
    }

    assertEquals(1, count);
  }

  @Test
  public void testIterator() {
    var issues = new IssuesCollection(0);

    issues.addIssue(null);
    issues.addIssue(null);

    var count = 0;

    for (JSONObject item : issues) {
      if (item == null) {
        count++;
      }
    }

    final var ISSUES_COUNT = 2;
    assertEquals(ISSUES_COUNT, count);
  }
}
