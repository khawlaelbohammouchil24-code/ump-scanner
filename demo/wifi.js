const net = require("node:net");
const os = require("node:os");
const { once } = require("node:events");

// Keep Firebase (including its administrative listeners) on loopback.
// Only these three TCP endpoints are relayed on the chosen adapter.
async function relay(host, selfOnly = false) {
  const adapter = Object.values(os.networkInterfaces()).flat()
    .find((nic) => nic.address === host && !nic.internal);
  if (!adapter || !net.isIPv4(host) || !/^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)/.test(host))
    throw Error("Select a private IPv4 address on this laptop.");
  const subnet = new net.BlockList();
  subnet.addSubnet(host, Number(adapter.cidr.split("/")[1]));
  for (const port of [9099, 8080, 5001]) {
    const server = net.createServer((phone) => {
      if (selfOnly ? phone.remoteAddress !== host : !subnet.check(phone.remoteAddress)) {
        phone.destroy();
        return;
      }
      const local = net.connect(port, "127.0.0.1");
      const close = () => { phone.destroy(); local.destroy(); };
      for (const socket of [local, phone]) {
        socket.on("error", close);
        socket.on("close", close);
      }
      phone.pipe(local).pipe(phone);
    });
    server.listen(port, host);
    await once(server, "listening");
  }
}
module.exports = { relay };
if (require.main === module) {
  (async () => {
    const host = process.env.UMP_EMULATOR_HOST;
    const password = await require("./accounts").prepare();
    await relay(host, process.argv.includes("--self-only"));
    console.log("Ready on " + host + " TCP 9099, 8080, 5001");
    console.log("In another terminal: BUILD_WIFI_APK.cmd " + host);
    console.log("Install the same APK on both phones. Use precise GPS.");
    console.log("teacher@example.com / student@example.com (G1)");
    console.log("Temporary password for both: " + password);
    const fs = require("node:fs");
    fs.mkdirSync(".firebase", {recursive:true});
    fs.writeFileSync(".firebase/ump-stop", "running");
    console.log("Run STOP_WIFI_DEMO.cmd to end this rehearsal.");
    setInterval(() => {
      if (fs.readFileSync(".firebase/ump-stop", "utf8").trim() === "stop")
        process.exit(0);
    }, 750);
  })().catch((error) => { console.error(error.message); process.exit(1); });
}
