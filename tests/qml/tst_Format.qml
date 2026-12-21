import QtQuick
import QtTest
import "../../CoreView.js" as Core

RepoTestCase {
  name: "AgentBarFormat"

  readonly property double nowMs: Date.parse("2026-07-28T15:00:00Z")

  function test_reset_countdown_under_1h() {
    compare(Core.resetCountdownText("2026-07-28T15:37:00Z", nowMs), "37m")
  }

  function test_reset_countdown_under_24h_keeps_hours() {
    compare(Core.resetCountdownText("2026-07-28T17:30:00Z", nowMs), "2h 30m")
  }

  function test_reset_countdown_over_24h_uses_days() {
    compare(Core.resetCountdownText("2026-07-31T09:00:00Z", nowMs), "2d 18h")
  }

  function test_reset_countdown_past_is_now() {
    compare(Core.resetCountdownText("2026-07-28T14:00:00Z", nowMs), "now")
  }

  function test_reset_countdown_invalid_is_empty() {
    compare(Core.resetCountdownText("", nowMs), "")
    compare(Core.resetCountdownText("garbage", nowMs), "")
    compare(Core.resetCountdownText(null, nowMs), "")
  }

  function test_ago_variants() {
    compare(Core.formatAgoText("2026-07-28T14:59:30Z", nowMs), "just now")
    compare(Core.formatAgoText("2026-07-28T14:55:00Z", nowMs), "5m ago")
    compare(Core.formatAgoText("2026-07-28T12:00:00Z", nowMs), "3h ago")
    compare(Core.formatAgoText("2026-07-26T12:00:00Z", nowMs), "2d ago")
    compare(Core.formatAgoText("nope", nowMs), "")
  }

  function test_countdown_matches_the_shared_table() {
    var rows = JSON.parse(read("tests/fixtures/countdown-table.json"))
    verify(rows.length >= 12, "the shared table must not shrink")
    for (var i = 0; i < rows.length; i++) {
      compare(Core.countdownText(rows[i].minutes * 60000), rows[i].text,
              "minutes = " + rows[i].minutes)
    }
  }
}
