import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { watchFile, unwatchFile } from "node:fs";
import { join } from "node:path";
import { inflateSync } from "node:zlib";

export default function direnv(pi: ExtensionAPI) {
  let stop: (() => void) | undefined;
  pi.on("session_start", async (_, ctx) => {
    stop?.();
    const watched = new Set<string>();
    let active = true;
    let busy = false;
    let pending = false;
    const changed = () => { void reload(); };
    function observe(path: string) {
      if (watched.has(path)) return;
      watched.add(path);
      watchFile(path, { persistent: false, interval: 1000 }, changed);
    }
    async function reload() {
      pending = true;
      if (busy) return;
      busy = true;
      try {
        while (active && pending) {
          pending = false;
          const result = await pi.exec("direnv", ["export", "json"], { cwd: ctx.cwd, timeout: 60000 });
          if (!active) return;
          // Even a blocked export may contain the delta that unloads the previous environment.
          const delta = JSON.parse(result.stdout.trim() || "{}") as Record<string, string | null>;
          for (const [key, value] of Object.entries(delta)) {
            if (value === null) delete process.env[key];
            else process.env[key] = value;
          }
          process.env.PI_DIRENV_STATUS = result.code === 0 ? (process.env.DIRENV_FILE ? "on" : "off") : /blocked/i.test(result.stderr) ? "blocked" : "error";
          if (ctx.hasUI) ctx.ui.setStatus("direnv", result.code === 0 ? undefined : "direnv: check .envrc and host approval");
          if (process.env.DIRENV_WATCHES) {
            const data = inflateSync(Buffer.from(process.env.DIRENV_WATCHES, "base64url"));
            for (const entry of JSON.parse(data.toString())) if (entry.Path || entry.path) observe(entry.Path || entry.path);
          }
        }
      } catch {
        if (active) process.env.PI_DIRENV_STATUS = "error";
        if (active && ctx.hasUI) ctx.ui.setStatus("direnv", "direnv: reload failed");
      } finally {
        busy = false;
      }
    }
    stop = () => {
      active = false;
      for (const path of watched) unwatchFile(path, changed);
    };
    observe(join(ctx.cwd, ".envrc"));
    await reload();
  });
  pi.on("session_shutdown", () => stop?.());
}
