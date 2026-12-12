import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

const key = "tablet-ask-off";

export default function ask(pi: ExtensionAPI) {
  let off = false;

  function show(ctx: ExtensionContext) {
    if (ctx.hasUI) ctx.ui.setStatus(key, off ? "ask off" : undefined);
  }

  function restore(ctx: ExtensionContext) {
    const entry = ctx.sessionManager.getBranch().findLast(
      (item) => item.type === "custom" && item.customType === key,
    );
    off = entry?.type === "custom" && entry.data === true;
    show(ctx);
  }

  pi.on("session_start", (_, ctx) => restore(ctx));
  pi.on("session_tree", (_, ctx) => restore(ctx));

  pi.registerCommand("ask", {
    description: "Toggle interactive questions for this session: /ask [on|off]",
    handler: async (args, ctx) => {
      const value = args.trim();
      if (value && value !== "on" && value !== "off") {
        ctx.ui.notify("Usage: /ask [on|off]", "warning");
        return;
      }
      const next = value ? value === "off" : !off;
      if (next === off) return;
      pi.appendEntry(key, next);
      off = next;
      show(ctx);
    },
  });

  // Keep the tool declaration and prompt stable when the user toggles questions.
  pi.on("tool_call", (event) => {
    if (!off || event.toolName !== "ask_user") return;
    return {
      block: true,
      reason: "Questions are off. Do not retry or ask in chat. Continue all independent work within the agreed scope. Leave blocked items open and report them at the end for discussion when the user returns.",
    };
  });
}
