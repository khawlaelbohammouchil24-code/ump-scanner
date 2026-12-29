const { prepare } = require("./accounts");
const { spawnSync } = require("node:child_process");
prepare()
  .then((password) => {
    console.log("\nUMP Scanner / LOCAL only");
    console.log("Teacher: teacher@example.com   Student: student@example.com");
    console.log("Temporary password for both: " + password);
    console.log(
      "Keep this window open. Press q in the Flutter terminal to stop.",
    );
    const result = spawnSync(
      "flutter",
      ["run", "-d", "chrome", "--dart-define=UMP_DEMO=true"],
      { stdio: "inherit", shell: process.platform === "win32" },
    );
    if (result.error) throw result.error;
    process.exit(result.status ?? 1);
  })
  .catch((e) => {
    console.error(e.message);
    process.exit(1);
  });
