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

  pi.on("before_agent_start", ({ systemPromptOptions }) => {
    const { toolGuidelines, toolSnippets } = systemPromptOptions;
    const rules = toolGuidelines?.ask_user;
    if (!rules || !toolSnippets) return;

    // Keep pi-ask's question format, not its requirement to ask about every alternative.
    if (off) {
      toolSnippets.ask_user = "Disabled for this session";
      toolGuidelines.ask_user = [
        "Do not call ask_user or ask in chat. Finish independent work and report blockers.",
      ];
      return;
    }

    toolSnippets.ask_user = "Ask about a material decision only the user can make";
    toolGuidelines.ask_user = [
      "Reserve ask_user for decisions where the user's answer changes what you do next — not for choices with a conventional default or facts you can verify in the codebase yourself.",
      ...rules.filter((rule: string) =>
        !rule.startsWith("Use `ask_user` before") && !rule.startsWith("When multiple valid directions exist"),
      ),
    ];
  });

  // Enforce the switch even if the model ignores the prompt.
  pi.on("tool_call", (event) => {
    if (!off || event.toolName !== "ask_user") return;
    return {
      block: true,
      reason: "Questions are off. Do not retry or ask in chat. Continue all independent work within the agreed scope. Leave blocked items open and report them at the end for discussion when the user returns.",
    };
  });
}
