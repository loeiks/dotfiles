// Fetches the latest Muse release from Meta's public stable channel.
const CHANNEL = "https://api.meta.ai/muse-code/channels/muse-stable";
const PLATFORMS = {
  "x86_64-linux": "x86_linux",
  "aarch64-linux": "aarch64_linux",
  "x86_64-darwin": "x86_macos",
  "aarch64-darwin": "aarch64_macos",
};

export default async function ({ fetchJSON, mapSystems }) {
  const channel = await fetchJSON(CHANNEL);
  if (channel.state && channel.state !== "public") throw new Error(`channel is ${channel.state}`);

  const release = await fetchJSON(channel.manifest_url);
  if (release.version !== channel.version) throw new Error("channel and release disagree on version");

  const systems = await mapSystems(PLATFORMS, (platform) => {
    const artifact = release.artifacts[platform];
    return { url: artifact?.url, algo: release.checksum_algorithm, hex: artifact?.checksum };
  });
  return { version: release.version, systems };
}
