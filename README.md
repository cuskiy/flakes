# flakes

Cuskiy's multi-host NixOS configuration. Hosts: `mac` (local machine) and `nca` (Netcup ARM64 server).

Each host has an entry point in `nixos/<host>/default.nix` and is listed in
`flake.nix` under `nixosConfigurations`. Each host keeps its configuration local: no cross-host imports or nixpkgs profile paths.
`modules/` is reserved for future shared modules and is not imported.

`mac` (including its kernel) uses `nixpkgs-mac`. The standalone Asahi kernel cache uses
`nixpkgs-unstable` with a separately locked `apple-silicon-support-kernel` overlay. `nca`, `image-minimal`, and the project
tools use `nixpkgs-small` (the `nixos-unstable-small` channel).

With Nix flakes enabled, enter the development environment with `nix develop`.
Run `just build` to build mac without activating it, or `just build <host>`
to build another registered host. For `nca`, add the deployment **public** key to
`users.users.root.openssh.authorizedKeys.keys` in `nixos/nca/services/openssh.nix` before installing. `just switch` still activates mac locally.

Mac applications request generic families: Google Sans Flex for sans-serif, Source Serif 4 for serif, JetBrains Mono for monospace, and Twitter Color Emoji for emoji. `defaultFonts` lists Latin, Simplified Chinese, then Traditional Chinese for each text family. Sans and serif continue with Japanese, Korean, Arabic, Thai, and Burmese fonts, with Unifont as the last fallback. For generic font requests tagged as Traditional Chinese, Japanese, or Korean, `localConf` gives the corresponding regional face priority after the Latin face. The Japanese and Korean rules apply only to sans and serif.

### Paste on `nca`

- `pb.ity.moe/web` accepts text or one attachment (50 MB per upload); POST a file to `/` for a shareable link. The [rktpb package](fn/rktpb/) includes local run and Rust test commands. The host clears all published IDs at 00:00 UTC. Uploads live on a separate ext4 filesystem backed by a 10,000,000,000-byte image under `/persist/var/lib/rktpb-disk`; filesystem metadata counts toward that ceiling.

Local ARM64 checks (no activation): `nix build .#rktpb .#checks.aarch64-linux.paste-storage .#nixosConfigurations.nca.config.system.build.toplevel --no-link`. The storage test fills a reduced-size ext4 image inside a disposable VM.

### Asahi kernel cache

**Update Asahi kernel cache** updates `nixpkgs-unstable` and `apple-silicon-support-kernel`
daily at 08:00 UTC, or manually. It leaves `nixpkgs-mac` and `apple-silicon-support` untouched.
When the lock changes, the workflow pushes it to `main` first, then builds `.#linux-asahi` on an
ARM runner and uploads its closure to `cuskiy.cachix.org`. Set the GitHub Actions secret
`CACHIX_AUTH_TOKEN` to a write token for that cache. A manual run also fills the cache when the
lock is unchanged. This does not update `mac` or require it to use the cached kernel.

### Automatic `nca` deployment

The GitHub workflow **Update server nixpkgs** runs daily at 00:00 UTC or manually
on the default branch. If `nixpkgs-small` changes, it pushes the lock update,
then uses deploy-rs to build and activate that exact commit on `nca`. If the lock
is unchanged, a manual run still deploys the checked-out default-branch commit;
only scheduled runs skip deployment. If deployment fails after the push, fix the cause and use
**Re-run failed jobs** on that run rather than starting another update.

One-time setup:

1. On `mac`, generate a dedicated SSH key (use a new filename):
   `ssh-keygen -t mldsa44-ed25519 -N '' -f ~/.ssh/nca-github-deploy`.
   Add the single line from its `.pub` file alongside the existing root public
   key in `nixos/nca/services/openssh.nix`. Set up a local SSH alias `nca` for
   the server and bootstrap it with `nh os switch .#nca --target-host root@nca --ask`.
2. In GitHub Settings → Environments, create `production`, restrict deployment
   to the default branch, and leave required reviewers off. Add the private key
   as the environment secret `NCA_DEPLOY_SSH_KEY` and the server IP as `NCA_DEPLOY_IP`.
3. From a trusted session on `nca`, obtain the public host-key entry:
   `awk '{print "nca", $1, $2}' /persist/etc/ssh/ssh_host_mldsa44_ed25519_key.pub`.
   Store this line as the environment **variable** `NCA_SSH_KNOWN_HOSTS`.
4. Push the workflow and flake changes to GitHub's default branch. That branch
   must allow the update job to push. Use Actions → Update server nixpkgs →
   Run workflow to trigger it. Treat write access to the deployment branch as
   root access to `nca`.

Build the minimal Netcup disk image (its own static network, disk layout and SSH public key are in `nixos/image-minimal/`):

```sh
nix build .#nixosConfigurations.image-minimal.config.system.build.diskoImages --out-link result-image-minimal
```

The raw disk image is `result-image-minimal/system.raw`.
