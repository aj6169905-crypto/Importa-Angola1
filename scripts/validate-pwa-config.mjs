import fs from "node:fs";
import vm from "node:vm";

const failures = [];
const pass = (message) => console.log("PASS", message);
const fail = (message) => failures.push(message);
const read = (path) => fs.readFileSync(path, "utf8");

function checkJavaScript(source, filename) {
  try {
    new vm.Script(source, { filename });
    pass("JavaScript syntax: " + filename);
  } catch (error) {
    fail("JavaScript syntax: " + filename + " — " + error.message);
  }
}

const config = read("public/app-config.js");
checkJavaScript(config, "public/app-config.js");
checkJavaScript(read("public/sw.js"), "public/sw.js");

for (const file of ["public/index.html", "public/admin.html"]) {
  const html = read(file);
  const scripts = [...html.matchAll(/<script\b(?![^>]*\bsrc\s*=)[^>]*>([\s\S]*?)<\/script>/gi)];
  if (!scripts.length) {
    fail("Inline JavaScript exists: " + file);
    continue;
  }
  scripts.forEach((match, index) => checkJavaScript(match[1], file + "#inline-" + (index + 1)));

  const configPosition = html.indexOf('src="./app-config.js"');
  const sdkPosition = html.indexOf("cdn.jsdelivr.net/npm/@supabase/supabase-js");
  if (configPosition < 0 || sdkPosition < 0 || configPosition > sdkPosition) {
    fail("app-config.js loads before Supabase SDK: " + file);
  } else {
    pass("app-config.js loads before Supabase SDK: " + file);
  }
}

let manifest;
try {
  manifest = JSON.parse(read("public/manifest.webmanifest"));
  if (manifest.name !== "IMPORTA ANGOLA" || manifest.short_name !== "Importa Angola") {
    fail("PWA manifest keeps the approved current brand");
  } else {
    pass("PWA manifest keeps the approved current brand");
  }
} catch (error) {
  fail("PWA manifest is valid JSON — " + error.message);
}

for (const required of [
  'name: "IMPORTA ANGOLA"',
  'currentProductionOrigin: "https://importa-angola1.aj6169905.workers.dev"',
  'preferredFutureOrigin: "https://importaangola.com"',
  'applicationId: "ao.importaangola.app"',
  'publishableKey: "sb_publishable_'
]) {
  if (!config.includes(required)) fail("Public config includes " + required);
  else pass("Public config includes " + required);
}

for (const forbidden of ["service_role", "SUPABASE_SERVICE_ROLE_KEY", "GEMINI_API_KEY", "ANDROID_KEYSTORE_PASSWORD"]) {
  if (config.toLowerCase().includes(forbidden.toLowerCase())) fail("No private secret in public config: " + forbidden);
  else pass("No private secret in public config: " + forbidden);
}

const sw = read("public/sw.js");
if (sw.includes("'./app-config.js'") && /shell-v6/.test(sw)) {
  pass("Service worker caches app-config.js and uses the new cache version");
} else {
  fail("Service worker caches app-config.js and uses the new cache version");
}

if (failures.length) {
  console.error("\nFAILED CHECKS:");
  failures.forEach((message) => console.error("-", message));
  process.exit(1);
}
console.log("\nAll Importa Angola configuration checks passed.");
