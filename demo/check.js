const { prepare } = require("./accounts");
const assert = require("node:assert/strict");
async function post(url, body, token) {
  const headers = { "Content-Type": "application/json" };
  if (token) headers.Authorization = "Bearer " + token;
  const response = await fetch(url, {
    method: "POST",
    headers,
    body: JSON.stringify(body),
  });
  return response.json();
}
async function run() {
  const password = await prepare();
  const signin = async (role) => {
    const response = await post(
      "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo",
      { email: role + "@example.com", password, returnSecureToken: true },
    );
    assert.ok(response.idToken, "Emulator login failed");
    return response.idToken;
  };
  const teacher = await signin("teacher"),
    student = await signin("student");
  const api = (token, op, args = {}) =>
    post(
      "http://127.0.0.1:5001/demo-ump/us-central1/attendanceApi",
      { data: { op, ...args } },
      token,
    );
  const start = {
    id: "MobileDevelopment001",
    lat: 34,
    lng: -1,
    radius: 100,
    minutes: 5,
  };
  assert.equal(
    (await api(null, "start", start)).error.status,
    "UNAUTHENTICATED",
  );
  assert.equal(
    (await api(student, "start", start)).error.status,
    "PERMISSION_DENIED",
  );
  const created = await api(teacher, "start", start);
  assert.ok(created.result?.id, JSON.stringify(created.error));
  const { id } = created.result;
  const qr = async () => (await api(teacher, "qr", { id })).result.qr;
  const old = await qr();
  const scan = (code, lat = 34) =>
    api(student, "scan", { id, lat, lng: -1, value: code.split(":")[1] });
  assert.match((await scan(old, 35)).error.message, /far/);
  await new Promise((resolve) => setTimeout(resolve, 15100));
  assert.match((await scan(old)).error.message, /expired/);
  const fresh = await qr();
  assert.notEqual(old, fresh);
  assert.ok((await scan(fresh)).result);
  assert.equal((await scan(fresh)).error.status, "ALREADY_EXISTS");
  assert.ok((await api(teacher, "stop", { id })).result);
  assert.match((await scan(fresh)).error.message, /closed/);
  console.log(
    "PASS: Auth sign-in, role checks, distance, 15s expiry, renewal, attendance, duplicate, stop",
  );
}
run()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e.message);
    process.exit(1);
  });
