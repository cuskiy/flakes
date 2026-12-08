import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

const readOnlyTools = new Set(["read", "grep", "find", "ls", "ask_user"]);
const entryType = "tablet-discussion";

export default function discussion(pi: ExtensionAPI) {
  let slow = false;
  let ask = true;

  function show(ctx: ExtensionContext) {
    if (!ctx.hasUI) return;
    ctx.ui.setStatus("tablet-slow", slow ? "slow-mode" : undefined);
    ctx.ui.setStatus("tablet-ask", ask ? undefined : "ask off");
  }

  function restore(ctx: ExtensionContext) {
    slow = false;
    ask = true;
    for (const entry of ctx.sessionManager.getBranch()) {
      if (entry.type !== "custom" || entry.customType !== entryType) continue;
      const data = entry.data as { slow: boolean; ask: boolean };
      slow = data.slow;
      ask = data.ask;
    }
    show(ctx);
  }

  pi.on("session_start", (_, ctx) => restore(ctx));
  pi.on("session_tree", (_, ctx) => restore(ctx));
  for (const [name, description] of [
    ["slow-mode", "Toggle read-only discussion mode"],
    ["ask", "Toggle structured questions for this session"],
  ]) {
    pi.registerCommand(name, { description, handler: async (_, ctx) => {
      if (name === "ask") ask = !ask;
      else slow = !slow;
      pi.appendEntry(entryType, { slow, ask });
      show(ctx);
    } });
  }

  pi.on("before_agent_start", (event) => {
    const instructions = [];
    if (slow) instructions.push("Slow-mode is on. Discuss the task with the user; do not implement, execute commands, or delegate. Only read, grep, find, ls and questions are permitted. Wait for the user to leave slow-mode before taking action.");
    if (!ask) instructions.push("Structured questions are off. Do not call ask_user; ask in plain text instead.");
    if (instructions.length) return { systemPrompt: [event.systemPrompt, ...instructions].join("\n\n") };
  });
  pi.on("tool_call", (event) => {
    if (!ask && event.toolName === "ask_user") return { block: true, reason: "ask off: ask the user in plain text." };
    if (slow && !readOnlyTools.has(event.toolName)) return { block: true, reason: "Slow-mode: discuss with the user instead of taking action." };
  });
}
