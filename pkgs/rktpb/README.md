# Rocket Powered Pastebin

Maintained for `pb.ity.moe`, based on Sergio Benitez's [rktpb](https://github.com/SergioBenitez/rktpb/tree/c8cec63d1145542b510d83ae5d337d7bf768738c). The upstream [AGPL-3.0-only license](LICENSE) is unchanged. This version updates the Rust code and UI, publishes completed writes without overwriting existing IDs, and leaves retention to the host timer.

From the flake root, run `nix develop .#rktpb`; then:

```sh
cd pkgs/rktpb
cargo build --locked
cargo test --locked
cargo clippy --locked --all-targets -- -D warnings
mkdir -p /tmp/rktpb-example
PASTE_UPLOAD_DIR=/tmp/rktpb-example cargo run --locked
```

Open `http://127.0.0.1:8000/web`, or POST a file with `curl --data-binary @file.txt http://127.0.0.1:8000/`. Anyone with the returned link can read or DELETE it. `Paste.toml.template` lists the settings; `paste_limit` defaults to 384 KiB; nca sets it to 50 MB via systemd. On `/web`, select one file instead of entering text. Its link previews common images and media; unrecognized types and active documents such as HTML and SVG download instead.

Rust edition 2024 is stable. Direct dependencies were checked against crates.io `max_stable_version`: Rocket 0.5.4, rocket_dyn_templates 0.3.0, rand 0.10.4, syntect 5.3.0, comrak 1.3.0, yansi 1.0.1, tempfile 3.27.0. No older direct version was required. Syntect uses its Rust regex backend; Comrak uses the same highlighter. The systemd cleanup replaces the old age reaper and its futures/humantime dependencies.
