#!/usr/bin/env bun
// Bumps local packages in pkgs/ to their latest upstream release.
//
//   bun run update:pkgs            # every package
//   bun run update:pkgs muse       # just the named ones
//
// Each pkgs/<name>/update.js holds only what is specific to that vendor. It gets the
// helpers below and returns { version, systems: { <system>: { url, hash } } }, which
// is written to pkgs/<name>/sources.json. Commit the result and switch.

import { readdirSync, existsSync } from "fs";
import { join, dirname } from "path";

const PKGS = join(dirname(import.meta.dir), "pkgs");

async function fetchJSON(url) {
  const res = await fetch(url, { headers: { Accept: "application/json" }, signal: AbortSignal.timeout(60_000) });
  if (!res.ok) throw new Error(`GET ${url}: ${res.status}`);
  return res.json();
}

// Hex digest from a vendor manifest -> Nix SRI hash.
function sri(algo, hex) {
  const length = { sha256: 64, sha512: 128 }[algo];
  if (!length) throw new Error(`unsupported hash ${algo}`);
  if (!new RegExp(`^[0-9a-f]{${length}}$`, "i").test(hex ?? "")) throw new Error(`bad ${algo} checksum: ${hex}`);
  return `${algo}-${Buffer.from(hex, "hex").toString("base64")}`;
}

// Builds `systems` from { <nix system>: <vendor's platform name> }. `find` gets the
// vendor's name and returns that platform's { url, algo, hex }.
async function mapSystems(platforms, find) {
  const systems = {};
  for (const [system, platform] of Object.entries(platforms)) {
    const artifact = await find(platform);
    if (!artifact?.url) throw new Error(`no artifact for ${system} (${platform})`);
    systems[system] = { url: artifact.url, hash: sri(artifact.algo, artifact.hex) };
  }
  return systems;
}

// Whole updater for tools published as GitHub release assets. `matches` gets an
// asset's file name and the vendor's platform name.
async function githubRelease(repo, platforms, matches) {
  const release = await fetchJSON(`https://api.github.com/repos/${repo}/releases/latest`);
  const systems = await mapSystems(platforms, (platform) => {
    const asset = release.assets.find((a) => matches(a.name, platform));
    const [algo, hex] = (asset?.digest ?? "").split(":");
    return { url: asset?.browser_download_url, algo, hex };
  });
  return { version: release.tag_name.replace(/^v/, ""), systems };
}

const helpers = { fetchJSON, mapSystems, githubRelease };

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
