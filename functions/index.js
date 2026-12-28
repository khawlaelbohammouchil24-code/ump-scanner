const { onCall } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const {
  getFirestore,
  Timestamp,
  FieldValue,
} = require("firebase-admin/firestore");
const { randomBytes } = require("node:crypto");
const {
  check,
  authorize,
  coordinates,
  active,
  validate,
} = require("./validation");
initializeApp();
const db = getFirestore();
const stamp = () => FieldValue.serverTimestamp();
function label(value) {
  check(
    typeof value === "string" && value.trim() && value.length <= 80,
    "Enter a module and group (1–80 characters).",
  );
  return value.trim();
}

exports.attendanceApi = onCall(async ({ auth, data }) => {
  check(auth, "Please sign in.", "unauthenticated");
  const uid = auth.uid;
  const user = db.collection("users").doc(uid);
  const op = data?.op;
  return db.runTransaction(async (tx) => {
    const profile = (await tx.get(user)).data();
    if (op === "register") {
      if (!profile)
        tx.create(user, { role: "student", group: "", created: stamp() });
      return {};
    }
    if (op === "profile") {
      check(["student", "teacher"].includes(profile?.role), "Account not authorized.", "permission-denied");
      check(typeof data.name === "string" && data.name.trim() && data.name.length <= 80 && !/[\x00-\x1f]/.test(data.name), "Invalid name.");
      tx.update(user, { name: data.name.trim() });
      return {};
    }
    authorize(profile, op === "scan" ? "student" : "teacher");
    if (op === "course") {
      const group = label(data.group);
      check(
        Array.isArray(profile.groups) && profile.groups.includes(group),
        "Group not assigned.",
      );
      tx.create(db.collection("courses").doc(), {
        teacher: uid,
        module: label(data.module),
        group,
        created: stamp(),
        archived: false,
      });
      return {};
    }
    check(
      typeof data.id === "string" && /^[A-Za-z0-9]{20}$/.test(data.id),
      "Invalid identifier.",
    );
    if (op === "start" || op === "archive") {
      const ref = db.collection("courses").doc(data.id);
      const course = (await tx.get(ref)).data();
      check(course?.teacher === uid && !course.archived, "Course unavailable.");
      if (op === "archive") {
        tx.update(ref, { archived: true });
        return {};
      }
      const { minutes, radius, lat, lng } = data;
      coordinates(data);
      check(
        Array.isArray(profile.groups) && profile.groups.includes(course.group),
        "Group no longer assigned.",
      );
      check(
        Number.isInteger(minutes) &&
          minutes >= 1 &&
          minutes <= 240 &&
          Number.isInteger(radius) &&
          radius >= 5 &&
          radius <= 500,
        "Use 1–240 minutes and 5–500 metres.",
      );
      const refSession = db.collection("sessions").doc();
      tx.create(refSession, {
        teacher: uid,
        course: data.id,
        module: course.module,
        group: course.group,
        lat,
        lng,
        radius,
        active: true,
        started: stamp(),
        end: Timestamp.fromMillis(Date.now() + minutes * 60000),
      });
      return { id: refSession.id };
    }
    const ref = db.collection("sessions").doc(data.id);
    const session = (await tx.get(ref)).data();
    const secret = db.collection("tokens").doc(data.id);
    if (op === "scan") {
      const record = db.collection("attendance").doc(data.id + "_" + uid);
      const [token, existing] = await tx.getAll(secret, record);
      validate(
        profile,
        session,
        token.data(),
        data,
        existing.exists,
        Date.now(),
      );
      tx.create(record, {
        session: data.id,
        student: uid,
        name: profile.name || uid,
        teacher: session.teacher,
        module: session.module,
        group: session.group,
        time: stamp(),
      });
      return {};
    }
    check(session?.teacher === uid, "Not your session.", "permission-denied");
    if (op === "stop") {
      tx.update(ref, { active: false, stopped: stamp() });
      tx.delete(secret);
      return {};
    }
    check(op === "qr", "Unknown operation.");
    let token = (await tx.get(secret)).data();
    const now = Date.now();
    active(session, now);
    if (!token || token.until <= now) {
      token = {
        value: randomBytes(24).toString("hex"),
        until: Math.min(now + 15000, session.end.toMillis()),
      };
      tx.set(secret, token);
    }
    return {
      qr: data.id + ":" + token.value,
      ttl: token.until - now,
      elapsed: now - session.started.toMillis(),
    };
  });
});
