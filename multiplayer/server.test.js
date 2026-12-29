const test = require("node:test");
const assert = require("node:assert/strict");

test("server package declares a start command", () => {
  const pkg = require("./package.json");
  assert.equal(pkg.scripts.start, "node server.js");
  assert.ok(pkg.dependencies.ws);
});
