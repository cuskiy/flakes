# flakes

Cuskiy's multi-host NixOS configuration. Hosts: `mac` (local machine) and `nca` (Netcup ARM64 server).

Each host has an entry point in `nixos/<host>/default.nix` and is listed in
`flake.nix` under `nixosConfigurations`. Each host keeps its configuration local: no cross-host imports or nixpkgs profile paths.
`modules/` is reserved for future shared modules and is not imported.

`mac` and apple-silicon-support use `nixpkgs-mac`; the tools, `nca` and `image-minimal` use
`nixpkgs-unstable`. Both track `nixos-unstable` with independent lock entries.
Run `nix flake update nixpkgs-unstable` to update the server and tools without updating `nixpkgs-mac`.

With Nix flakes enabled, enter the development environment with `nix develop`.
Run `just build` to build mac without activating it, or `just build <host>`
to build another registered host. For `nca`, add the deployment **public** key to
`users.users.root.openssh.authorizedKeys.keys` in `nixos/nca/services/openssh.nix` before installing. `just switch` still activates mac locally.

### Paste and read-only Git on `nca`

- `pb.ity.moe/web` accepts text or one attachment (50 MB per upload); POST a file to `/` for a shareable link. The [rktpb package](pkgs/rktpb/) includes local run and Rust test commands. The host clears all published IDs at 00:00 UTC. Uploads live on a separate ext4 filesystem backed by a 10,000,000,000-byte image under `/persist/var/lib/rktpb-disk`; filesystem metadata counts toward that ceiling.
- `git.ity.moe` serves only generated HTML and assets. A timer fetches the public GitHub `cuskiy/flakes` main branch after boot and every 15 minutes after the previous run finishes. The private bare clone and last published site persist under `/var/lib/stagit`; a failed update leaves the published site in place.

Local ARM64 checks (no activation): `nix build .#rktpb .#checks.aarch64-linux.paste-storage .#checks.aarch64-linux.stagit-publish .#nixosConfigurations.nca.config.system.build.toplevel --no-link`. The storage test fills a reduced-size ext4 image inside a disposable VM; the Git test uses a temporary repository.

### Automatic `nca` deployment

The GitHub workflow **Update server nixpkgs** runs daily at 04:23 UTC or manually
on the default branch. If `nixpkgs-unstable` changes, it pushes the lock update,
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
