const { HttpsError } = require("firebase-functions/v2/https");

function check(ok, message, code = "failed-precondition") {
  if (!ok) throw new HttpsError(code, message);
}
function authorize(profile, role) {
  check(profile?.role === role, "Account not authorized.", "permission-denied");
}
function coordinates({ lat, lng, accuracy }) {
  check(Number.isFinite(accuracy) && accuracy > 0 && accuracy <= 50, "GPS accuracy insufficient.");
  check(
    Number.isFinite(lat) &&
      Math.abs(lat) <= 90 &&
      Number.isFinite(lng) &&
      Math.abs(lng) <= 180,
    "Invalid GPS coordinates.",
  );
}
function active(session, now) {
  check(
    session?.active && session.end.toMillis() > now,
    "Session closed or expired.",
  );
}
function validate(profile, session, token, data, duplicate, now) {
  authorize(profile, "student");
  active(session, now);
  check(
    profile.group && profile.group === session.group,
    "You are not in this group.",
  );
  check(
    token && token.value === data.value && token.until > now,
    "Invalid or expired QR. Scan again.",
  );
  check(!duplicate, "Attendance already recorded.", "already-exists");
  coordinates(data);
  const rad = Math.PI / 180;
  const half = (degrees) => Math.sin((degrees * rad) / 2) ** 2;
  const a =
    half(data.lat - session.lat) +
    Math.cos(data.lat * rad) *
      Math.cos(session.lat * rad) *
      half(data.lng - session.lng);
  const meters = 12742000 * Math.asin(Math.sqrt(Math.min(1, a)));
  check(meters <= session.radius, "Too far from the classroom.");
}
module.exports = { check, authorize, coordinates, active, validate };
