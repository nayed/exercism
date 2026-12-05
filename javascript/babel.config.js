// Babel settings for every JavaScript exercise. They live in this project-wide file,
// not in package.json: each exercise downloaded from Exercism comes with its own
// package.json, which would hide a "babel" key in this folder's package.json.
module.exports = {
  presets: [["@babel/preset-env", { targets: { node: "current" } }]],
  // run_tests.rb sets EXERCISM_RUN_SKIPPED so the tests Exercism marks as skipped run too.
  plugins: process.env.EXERCISM_RUN_SKIPPED ? ["./run-skipped-tests.babel.js"] : [],
};
