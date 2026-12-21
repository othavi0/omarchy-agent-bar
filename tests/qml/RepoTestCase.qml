import QtQuick
import QtTest

// TestCase that can read repository files.
TestCase {
  readonly property string repoRoot: String(Qt.resolvedUrl("../..")).replace("file://", "").replace(/\/$/, "")

  function read(rel) {
    var xhr = new XMLHttpRequest()
    xhr.open("GET", "file://" + repoRoot + "/" + rel, false)
    xhr.send()
    return String(xhr.responseText || "")
  }

  // Index of the brace that closes the first block opened at or after start.
  function blockEnd(src, start) {
    var open = src.indexOf("{", start)
    var depth = 0
    for (var i = open; i < src.length; i++) {
      if (src[i] === "{")
        depth++
      else if (src[i] === "}" && --depth === 0)
        return i
    }
    return -1
  }
}
