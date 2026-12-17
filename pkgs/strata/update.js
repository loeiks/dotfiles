// Fetches the latest Strata terminal ("Control") archives from GitHub releases.
const PLATFORMS = {
  "x86_64-linux": "linux-x86_64",
  "aarch64-linux": "linux-aarch64",
  "aarch64-darwin": "macos-arm64",
};

// Control has its own version number in the file name, separate from the release's.
export default ({ githubRelease }) =>
  githubRelease(
    "Niko1221/Strata",
    PLATFORMS,
    (file, platform) => file.startsWith("strata-control-") && file.endsWith(`-${platform}.tar.gz`),
  );
