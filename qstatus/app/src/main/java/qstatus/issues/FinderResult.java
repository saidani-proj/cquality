/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.issues;

public class FinderResult {
  private final IssuesCollection issuesCollection;
  private final ComponentsCollection componentsCollection;

  FinderResult(IssuesCollection issuesCollection, ComponentsCollection componentsCollection) {
    this.issuesCollection = issuesCollection;
    this.componentsCollection = componentsCollection;
  }

  public IssuesCollection getIssuesCollection() {
    return issuesCollection;
  }

  public ComponentsCollection getComponentsCollection() {
    return componentsCollection;
  }
}
