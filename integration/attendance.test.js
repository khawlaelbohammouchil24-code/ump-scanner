const test = require("node:test");
const assert = require("node:assert/strict");
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require("@firebase/rules-unit-testing");
const {
  doc,
  setDoc,
  getDoc,
  collection,
  getDocs,
  query,
  where,
} = require("firebase/firestore");
const fs = require("node:fs");
const projectId = "demo-ump";
const address = process.env.FIRESTORE_EMULATOR_HOST;
if (!/^127\.0\.0\.1:\d+$/.test(address || ""))
  throw Error("Start local Firestore emulator first");
process.env.GCLOUD_PROJECT = projectId;
const { attendanceApi } = require("../functions");
const call = (uid, op, args = {}) =>
  attendanceApi.run({ auth: uid ? { uid } : null, data: { op, ...args } });
test("cross-device workflow, concurrent scans and Firestore permissions", async (t) => {
  const env = await initializeTestEnvironment({
    projectId,
    firestore: {
      host: "127.0.0.1",
      port: Number(address.split(":")[1]),
      rules: fs.readFileSync("../firestore.rules", "utf8"),
    },
  });
  t.after(async () => env.cleanup());
  await env.clearFirestore();
  await assert.rejects(call(null, "register"), { code: "unauthenticated" });
  await call("s", "register", { role: "teacher" });
  await assert.rejects(call("s", "course"), { code: "permission-denied" });
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, "users/t"), { role: "teacher", groups: ["A"] });
    await setDoc(doc(db, "users/other"), { role: "teacher", groups: ["B"] });
    await setDoc(doc(db, "users/s"), { role: "student", group: "A" });
  });
  const teacher = env.authenticatedContext("t").firestore();
  const other = env.authenticatedContext("other").firestore();
  const student = env.authenticatedContext("s").firestore();
  await call("s", "profile", { name: "Camille", role: "teacher", group: "B" });
  const updated = (await getDoc(doc(student, "users/s"))).data();
  assert.deepEqual(updated, { role: "student", group: "A", name: "Camille" });
  await assert.rejects(call("s", "profile", { name: " " }));
  await assertFails(setDoc(doc(student, "users/s"), { role: "teacher" }));
  await assertFails(setDoc(doc(student, "sessions/x"), { active: true }));
  await assertFails(
    getDoc(doc(env.unauthenticatedContext().firestore(), "users/s")),
  );
  await call("t", "course", { module: "Mobile", group: "A" });
  const courses = await getDocs(
    query(collection(student, "courses"), where("group", "==", "A")),
  );
  const pos = { accuracy: 5, lat: 34, lng: -1 };
  const { id } = await call("t", "start", {
    id: courses.docs[0].id,
    ...pos,
    minutes: 5,
    radius: 50,
  });
  await assertFails(getDoc(doc(other, "sessions/" + id)));
  await assert.rejects(call("other", "stop", { id }), {
    code: "permission-denied",
  });
  const { qr } = await call("t", "qr", { id });
  await assertFails(getDoc(doc(student, "tokens/" + id)));
  const scan = () => call("s", "scan", { id, ...pos, value: qr.split(":")[1] });
  const results = await Promise.allSettled([scan(), scan()]);
  assert.equal(
    results.filter((r) => r.status === "fulfilled").length,
    1,
    JSON.stringify(results),
  );
  assert.equal(results.find((r) => r.reason).reason.code, "already-exists");
  const path = "attendance/" + id + "_s";
  await assertFails(setDoc(doc(student, path), { student: "s" }));
  await assertFails(setDoc(doc(teacher, path), { student: "s" }));
  await assertFails(getDoc(doc(other, path)));
  await assertSucceeds(getDoc(doc(student, path)));
  const list = await getDocs(
    query(
      collection(teacher, "attendance"),
      where("teacher", "==", "t"),
      where("session", "==", id),
    ),
  );
  assert.equal(list.size, 1);
  const history = await getDocs(
    query(collection(student, "attendance"), where("student", "==", "s")),
  );
  assert.equal(history.size, 1);
  assert.equal(history.docs[0].data().session, id);
  await assertFails(getDocs(collection(student, "attendance")));
  await assertFails(getDoc(doc(student, "users/t")));
  await assertFails(getDoc(doc(teacher, "tokens/" + id)));
  await assertFails(getDoc(doc(student, "sessions/" + id)));
  const courseId = courses.docs[0].id;
  await assert.rejects(call("other", "archive", { id: courseId }));
  await call("t", "archive", { id: courseId });
  await assert.rejects(
    call("t", "start", { id: courseId, ...pos, minutes: 5, radius: 50 }),
    /unavailable/,
  );
  await call("t", "stop", { id });
  await assert.rejects(scan(), /closed/);
});
