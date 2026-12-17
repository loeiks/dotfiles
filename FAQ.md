# FAQ, QAs to Remember

Q: **How do we sync Claude Code and OpenCode settings such as MCPs, Plugins etc.?**
A: Both shares a json file but works differently, OpenCode directly works over a `opencode.jsonc` file and handles most of the things via this single file, for Claude its similar it has `settings.json` file at `~/.claude/settings.json` but doesn't work only via this file, its kind of a list for Claude to know and more details are stored in different folders for Claude which cannot be symlinked easily. Plugin and MCP installs for (globally, we don't care about project level stuff) OpenCode done by editing file, for Claude its via commands which updates its file.

> Written by: loeiks

---

## Vendor CLIs (Muse, Antigravity, ...)

Q: **How are `curl | sh`-installed CLIs like Muse and Antigravity managed, and how do I update them?**
A: Their installers aren't run. Each tool is a folder in `pkgs/<pname>/`: `default.nix` describes it with the shared `pkgs/mk-binary.nix` builder, `sources.json` pins the version plus a URL and hash for each platform, and `update.js` reads the vendor's release manifest. Every folder in `pkgs/` is installed through `home.packages` (skipped where the platform isn't supported) and allowed as unfree automatically. `bun run update` updates everything: the Bun globals from `scripts/bun-globals.txt`, then every pinned tool. To update only the pinned tools, run `bun run update:pkgs` (or `bun run update:pkgs muse` for one). Then commit the new `sources.json` files and switch. Simplest is `hmswitch` (or `bun run switch`): it switches, runs `bun run update`, and switches again if a pinned tool got a new version. To add a tool, copy an existing folder, change `default.nix` and `update.js`, and run `bun run update:pkgs <pname>` to generate `sources.json`. On Linux the binaries are patched to use Nix's glibc, so they also run on NixOS. Self-updaters are turned off where possible (e.g. `AGY_CLI_DISABLE_AUTO_UPDATE`), because the Nix store is read-only. Muse needs a one-time `muse login`.

Q: **How is Strata (local LLM engine) installed and updated?**
A: `pkgs/strata` pins its terminal app like the tools above, but with `tree = true`, because it ships its own Python and has to load the host's NVIDIA driver (so it won't run on NixOS). The GPU engine and the models are not in Nix: `strata launch` downloads the engine to `~/.local/share/strata` and models to the folder you choose. Update the terminal app with `bun run update:pkgs strata` and a switch, and the engine with `strata update --no-control`.

> Written by: AI

---

## Commit Signing

Q: **How does commit signing work here?**
A: Commits are signed with an SSH key whose private half never touches disk — it lives only in KeePassXC and is served through the SSH agent, from the same database on WSL (Windows OpenSSH agent → `wsl2-ssh-agent` bridge) and macOS (launchd `ssh-agent`). Nix wires it up: `modules/files.nix` symlinks `files/general/id_ed25519.pub` → `~/.ssh/id_ed25519.pub`, `modules/packages.nix` installs `wsl2-ssh-agent` + `socat` (Linux), `files/zsh/extra.zsh` runs `eval "$(wsl2-ssh-agent)"` on WSL, and `profiles/loeiks.nix` sets `gpg.format = ssh` + `commit.gpgSign`/`tag.gpgSign`/`user.signingKey`. One-time setup: KeePassXC SSH Agent integration (OpenSSH mode) with the private key attached to the entry and *Add key when DB unlocked / Remove when locked*; on WSL enable + start the Windows `ssh-agent` service; on GitHub add the public key as both an Authentication and a Signing key and enable Vigilant mode. Verify after unlocking the DB with `ssh-add -l`, `ssh -T git@github.com`, then a test commit and `git cat-file -p HEAD | grep SIGNATURE`. Gotchas: locking the DB drops the key so commits/pushes fail until unlock; `git log --show-signature` warns about `gpg.ssh.allowedSignersFile` locally (harmless); when rotating keys add the new key before removing the old and keep old keys in the signing slot.

> Written by: AI (summarized from `docs/Commit-Signing.md`, which was "AI Generated, I fixed")
