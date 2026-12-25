// node --test scripts/islamic_centers/tests/
const test = require("node:test");
const assert = require("node:assert");
const { mergeDirectory } = require("../upload.js");

const c = (id, extra = {}) => ({ id, name: id, calendar: "", ...extra });
const ids = (list) => list.map((x) => x.id).sort();

test("a first upload adds everything", () => {
  const r = mergeDirectory([c("a"), c("b")], [], []);
  assert.deepEqual(ids(r.centers), ["a", "b"]);
  assert.deepEqual(ids(r.added), ["a", "b"]);
});

test("what an admin added, edited or deleted stands", () => {
  const last = [c("a"), c("b"), c("gone")];
  const live = [c("a", { calendar: "x@y.z" }), c("b"), c("mine")];
  const built = [c("a"), c("b", { city: "Houston" }), c("gone")];
  const r = mergeDirectory(built, live, last);
  assert.deepEqual(ids(r.centers), ["a", "b", "mine"]);
  assert.equal(r.centers.find((x) => x.id === "a").calendar, "x@y.z");
  assert.equal(r.centers.find((x) => x.id === "b").city, "Houston");
  assert.deepEqual(ids(r.skipped), ["gone"]);
});

test("a center no longer built goes, unless it was edited", () => {
  const r = mergeDirectory([], [c("a"), c("b", { city: "X" })], [c("a"), c("b")]);
  assert.deepEqual(ids(r.centers), ["b"]);
  assert.deepEqual(ids(r.removed), ["a"]);
});

test("the script's copy of a hand-added center is skipped", () => {
  const mine = c("mine", { website: "https://iec.org/", lat: 29.7, lng: -95.5 });
  const near = c("iec", { website: "http://www.iec.org", lat: 29.701, lng: -95.5 });
  const far = c("iec-2", { website: "http://www.iec.org", lat: 40, lng: -74 });
  const r = mergeDirectory([near, far], [mine], []);
  assert.deepEqual(ids(r.centers), ["iec-2", "mine"]);
});
