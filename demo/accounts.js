// Deliberately isolated from live Firebase. Only loopback endpoints are used.
const { createRequire } = require("node:module");
const local = createRequire(require.resolve("../functions/package.json"));
const { randomBytes } = require("node:crypto");
const { initializeApp } = local("firebase-admin/app");
const { getAuth } = local("firebase-admin/auth");
const { getFirestore, FieldValue } = local("firebase-admin/firestore");
process.env.FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080";
process.env.FIREBASE_AUTH_EMULATOR_HOST = "127.0.0.1:9099";
initializeApp({ projectId: "demo-ump" });
const db = getFirestore();
async function prepare() {
  const password = randomBytes(9).toString("hex");
  for (const role of ["teacher", "student"]) {
    const email = role + "@example.com";
    const uid = "local-" + role;
    try {
      await getAuth().createUser({ uid, email, password });
    } catch (e) {
      if (
        e.code !== "auth/uid-already-exists" &&
        e.code !== "auth/email-already-exists"
      )
        throw e;
      await getAuth().updateUser(uid, { password });
    }
    const fields = role === "teacher" ? { groups: ["G1"] } : { group: "G1" };
    await db
      .doc("users/" + uid)
      .set({
        role,
        ...fields,
        name: "Demo " + role,
        created: FieldValue.serverTimestamp(),
      });
  }
  await db.doc("courses/MobileDevelopment001").set({
    module: "Developpement mobile",
    group: "G1",
    teacher: "local-teacher",
    created: FieldValue.serverTimestamp(),
    archived: false,
  });
  return password;
}
module.exports = { prepare };
if (require.main === module)
  prepare()
    .then((password) => {
      console.log("Local only: teacher@example.com and student@example.com");
      console.log("Temporary demo password for both: " + password);
    })
    .catch((e) => {
      console.error(e.message);
      process.exitCode = 1;
    })
    .finally(() => db.terminate());
