/**
 * qstatus project
 * Copyright (c) saidani-proj community. All rights reserved.
 * Licensed under the MIT License. See LICENSE in the project root for license information.
 */

package qstatus.report;

final class Css {
  public static final String QSTATUS = ".qstatus"
      + "{font-family: arial, helvetica, clean, sans-serif; font-size: 15px;}";
  public static final String QSTATUS_HEADER = ".qstatus-header"
      + "{background-color: #ECECEC; border: 1px solid #DDD; padding: 4px; margin-bottom: 20px;}";
  public static final String QSTATUS_HEADER_WARNING = ".qstatus-header-warning"
      + "{color: #E91313}";
  public static final String QSTATUS_HEADER_ISSUES = ".qstatus-header-issues" + "{}";
  public static final String QSTATUS_ISSUE = ".qstatus-issue"
      + "{border: 1px solid #DDD; margin-top: 10px;}";
  public static final String QSTATUS_ISSUE_SUMMARY = ".qstatus-issue-summary"
      + "{background-color: #E4ECF3; padding : 4px;}";
  public static final String QSTATUS_ISSUE_SUMMARY_SEP = ".qstatus-issue-summary-sep"
      + "{border-left: 2px solid #61c940; height: 13px;"
      + " display: inline-block; margin-left: 5px; margin-right: 5px;}";
  public static final String QSTATUS_ISSUE_SUMMARY_MESSAGE = "."
      + "qstatus-issue-summary-message" + "{}";
  private static final String EXTRA_INFOS_COLOR = "{color: #777;}";
  public static final String QSTATUS_ISSUE_SUMMARY_TYPE = ".qstatus-issue-summary-type"
      + EXTRA_INFOS_COLOR;
  public static final String QSTATUS_ISSUE_SUMMARY_SEVERITY = "."
      + "qstatus-issue-summary-severity" + EXTRA_INFOS_COLOR;
  public static final String QSTATUS_ISSUE_SUMMARY_FILE = ".qstatus-issue-summary-file"
      + EXTRA_INFOS_COLOR;
  public static final String QSTATUS_ISSUE_SUMMARY_MORE = ".qstatus-issue-summary-more"
      + "{cursor: pointer; font-size: 10px;}";
  public static final String QSTATUS_ISSUE_SUMMARY_LESS = ".qstatus-issue-summary-less"
      + "{cursor: pointer; font-size: 10px;}";
  public static final String QSTATUS_ISSUE_INFOS = "." + "qstatus-issue-infos"
      + "{padding: 4px; background-color: #F0E5E4;"
      + " font-family: sans-serif; font-size: 13px; border: 0px solid #DDD; border-top-width: 1px;}";
  public static final String QSTATUS_ISSUE_INFOS_CONTENT = "."
      + "qstatus-issue-infos-content" + "{}";
  public static final String QSTATUS_ISSUE_INFOS_CONTENT_KEY = "."
      + "qstatus-issue-infos-content-key" + "{font-weight: bold;}";
  public static final String QSTATUS_ISSUE_INFOS_CONTENT_VALUE = "."
      + "qstatus-issue-infos-content-value" + "{}";
  public static final String QSTATUS_ISSUE_PREVIEW = ".qstatus-issue-preview"
      + "{background-color: #F4F4F4; font-family: monospace;"
      + " border-collapse: collapse; border: 0px solid #DDD; border-top-width: 1px; width:100%;}";
  public static final String QSTATUS_ISSUE_LINE_PREVIEW = ".qstatus-issue-line-preview"
      + "{}";
  public static final String QSTATUS_ISSUE_LINE_PREVIEW_NUMBER = "."
      + "qstatus-issue-line-preview-number"
      + "{padding-left: 5px; padding-right: 5px; width:0px; font-weight: bold;}";
  public static final String QSTATUS_ISSUE_LINE_PREVIEW_CONTENT = "."
      + "qstatus-issue-line-preview-content" + "{padding: 2px;}";
  public static final String QSTATUS_ISSUE_LINE_PREVIEW_CONTENT_NONE = "."
      + "qstatus-issue-line-preview-content-none" + "{}";
  public static final String QSTATUS_ISSUE_LINE_PREVIEW_CONTENT_CODE = "."
      + "qstatus-issue-line-preview-content-code" + "{background-color: #F6AFAF;}";

  private Css() {
  }
}
