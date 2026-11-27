#!/usr/bin/env bun
// Bumps local packages in pkgs/ to their latest upstream release.
//
//   bun run update:pkgs            # every package
//   bun run update:pkgs muse       # just the named ones
//
// Each pkgs/<name>/update.js returns { version, systems: { <system>: { url, hash } } },
// which is written to pkgs/<name>/sources.json. Commit the result and switch.

import { readdirSync, existsSync } from "fs";
import { join, dirname } from "path";

const PKGS = join(dirname(import.meta.dir), "pkgs");

const helpers = {
  async fetchJSON(url) {
    const res = await fetch(url, { headers: { Accept: "application/json" }, signal: AbortSignal.timeout(60_000) });
    if (!res.ok) throw new Error(`GET ${url}: ${res.status}`);
    return res.json();
  },
  // Hex digest from a vendor manifest -> Nix SRI hash.
  sri(algo, hex) {
    if (!["sha256", "sha512"].includes(algo)) throw new Error(`unsupported hash ${algo}`);
    return `${algo}-${Buffer.from(hex, "hex").toString("base64")}`;
  },
};

const all = readdirSync(PKGS).filter((n) => existsSync(join(PKGS, n, "update.js")));
const wanted = process.argv.slice(2);
const unknown = wanted.filter((n) => !all.includes(n));
if (unknown.length) {
  console.error(`unknown package(s): ${unknown.join(", ")} (have: ${all.join(", ")})`);
  process.exit(1);
}

let failed = false;
for (const name of wanted.length ? wanted : all) {
  const file = join(PKGS, name, "sources.json");
  try {
    const { default: update } = await import(join(PKGS, name, "update.js"));
    const next = await update(helpers);
    const prev = existsSync(file) ? await Bun.file(file).json() : {};
    await Bun.write(file, JSON.stringify(next, null, 2) + "\n");
    console.log(prev.version === next.version ? `${name}: ${next.version} (up to date)` : `${name}: ${prev.version ?? "new"} -> ${next.version}`);
  } catch (err) {
    failed = true;
    console.error(`${name}: ${err.message}`);
  }
}
process.exit(failed ? 1 : 0);
