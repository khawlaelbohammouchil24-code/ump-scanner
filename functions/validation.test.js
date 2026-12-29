const test = require("node:test");
const assert = require("node:assert/strict");
const { authorize, validate } = require("./validation");
const student = { role: "student", group: "A" };
const session = {
  active: true,
  group: "A",
  lat: 0,
  lng: 0,
  radius: 100,
  end: { toMillis: () => 200 },
};
const scan = (data = {}, s = {}, p = {}, duplicate = false, now = 100) =>
  validate(
    { ...student, ...p },
    { ...session, ...s },
    { value: "qr", until: 150 },
    { value: "qr", lat: 0, lng: 0, accuracy: 5, ...data },
    duplicate,
    now,
  );
test("student cannot act as teacher", () =>
  assert.throws(() => authorize(student, "teacher")));
test("missing profile fails closed", () =>
  assert.throws(() => authorize(undefined, "student")));
test("inside 100 m", () => scan({ lat: 0.0008 }));
for (const [name, params] of Object.entries({
  inaccurate: [{ accuracy: 51 }],
  missingAccuracy: [{ accuracy: undefined }],
  zeroAccuracy: [{ accuracy: 0 }],
  outside: [{ lat: 0.001 }],
  malformed: [{ lat: NaN }],
  wrongToken: [{ value: "x" }],
  duplicate: [{}, {}, {}, true],
  stopped: [{}, { active: false }],
  wrongGroup: [{}, {}, { group: "B" }],
  teacher: [{}, {}, { role: "teacher" }],
  expiredQr: [{}, {}, {}, false, 150],
  expiredSession: [{}, { end: { toMillis: () => 100 } }],
}))
  test(name, () =>
    assert.throws(
      () => scan(...params),
      (e) =>
        e.code === "failed-precondition" ||
        e.code === "permission-denied" ||
        e.code === "already-exists",
    ),
  );
