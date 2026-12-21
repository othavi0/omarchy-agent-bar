.pragma library

// Loads the unmodified view through the engine. Its qs.Commons and qs.Ui
// imports resolve to tests/qml/modules, so the runner needs
// `-import tests/qml/modules`.
function createReal(repoRoot, relPath, parent, testCase, props) {
  var component = Qt.createComponent("file://" + repoRoot + "/" + relPath)
  testCase.verify(component.status === 1 /* Component.Ready */,
                  relPath + " compiles against tests/qml/modules: " + component.errorString())
  var view = component.createObject(parent, props || {})
  testCase.verify(view !== null, relPath + " creates: " + component.errorString())
  return view
}

function findAll(item, predicate, out) {
  var found = out || []
  if (!item)
    return found
  if (predicate(item))
    found.push(item)
  var kids = item.children || []
  for (var i = 0; i < kids.length; i++)
    findAll(kids[i], predicate, found)
  return found
}

function buttonsWithText(root, texts) {
  return findAll(root, function (item) {
    return item.bordered !== undefined && texts.indexOf(String(item.text)) >= 0
  })
}

// The product never shows money (CLAUDE.md, Product boundaries).
function containsMoneyCopy(text) {
  return /(?:\bBRL\b|\$|USD|EUR|GBP|\bspend\b|\bbalance\b|\bcredits?\b|\bcost\b|\bprice\b|\bcurrency\b)/i.test(String(text || ""))
}
