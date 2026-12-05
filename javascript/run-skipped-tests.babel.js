// Babel plugin used when run_tests.rb runs the tests: turns xtest, xit and xdescribe
// into test, it and describe, so the tests Exercism marks as skipped run too.
// Replacing the globals is not enough, because exercises import xtest from @jest/globals.
const RUN_INSTEAD = { xtest: "test", xit: "it", xdescribe: "describe" };

module.exports = ({ types: t }) => ({
  visitor: {
    // import { xtest } from "@jest/globals"  ->  import { test as xtest } from "@jest/globals"
    ImportSpecifier(path) {
      const { imported } = path.node;
      const name = t.isIdentifier(imported) ? imported.name : imported.value;
      if (path.parent.source.value === "@jest/globals" && RUN_INSTEAD[name]) {
        path.node.imported = t.identifier(RUN_INSTEAD[name]);
      }
    },
    // xtest(...) used as a global, with no import  ->  test(...)
    Identifier(path) {
      const replacement = RUN_INSTEAD[path.node.name];
      if (replacement && path.isReferencedIdentifier() && !path.scope.hasBinding(path.node.name)) {
        path.replaceWith(t.identifier(replacement));
      }
    },
  },
});
