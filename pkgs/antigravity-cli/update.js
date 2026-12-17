// Fetches the latest Antigravity CLI release from Google's public manifests.
const BASE = "https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests";
const PLATFORMS = {
  "x86_64-linux": "linux_amd64",
  "aarch64-linux": "linux_arm64",
  "x86_64-darwin": "darwin_amd64",
  "aarch64-darwin": "darwin_arm64",
};

export default async function ({ fetchJSON, mapSystems }) {
  const versions = new Set();
  const systems = await mapSystems(PLATFORMS, async (platform) => {
    const m = await fetchJSON(`${BASE}/${platform}.json`);
    versions.add(m.version);
    return { url: m.url, algo: "sha512", hex: m.sha512 };
  });
  if (versions.size !== 1) throw new Error(`manifests disagree on version: ${[...versions]}`);
  return { version: [...versions][0], systems };
}
