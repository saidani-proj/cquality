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

public class ComponentsCollectionTest {
  @Test
  public void testAddComponent() {
    var components = new ComponentsCollection();

    components.addComponent(null);

    var jsonObject = new JSONObject();

    components.addComponent(jsonObject);
    var i = 0;

    for (JSONObject item : components) {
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
    assertEquals(0, new ComponentsCollection().count());
  }

  @Test
  public void testCount() {
    var components = new ComponentsCollection();

    components.addComponent(null);
    components.addComponent(null);

    final var COMPONENTS_COUNT = 2;
    assertEquals(COMPONENTS_COUNT, components.count());
  }

  @Test
  public void testIterator0() {
    var components = new ComponentsCollection();
    var count = 0;

    for (JSONObject item : components) {
      if (item == null) {
        count++;
      }
    }

    assertEquals(0, count);
  }

  @Test
  public void testIterator1() {
    var components = new ComponentsCollection();

    components.addComponent(null);

    var count = 0;

    for (JSONObject item : components) {
      if (item == null) {
        count++;
      }
    }

    assertEquals(1, count);
  }

  @Test
  public void testIterator() {
    var components = new ComponentsCollection();

    components.addComponent(null);
    components.addComponent(null);

    var count = 0;

    for (JSONObject item : components) {
      if (item == null) {
        count++;
      }
    }

    final var COMPONENTS_COUNT = 2;
    assertEquals(COMPONENTS_COUNT, count);
  }
}
