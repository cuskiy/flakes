{
  pkgs,
  registry,
  piPackage,
  packages,
}:
let
  json = pkgs.formats.json { };
  bash = "${pkgs.bashInteractive}/bin/bash";
  provider = "deepseek";
  model = "deepseek-flash";

  # Builtin children inherit only the global instructions: no ambient extensions.
  specialist = {
    advertise = true;
    inheritGlobalContext = true;
    extensions = [ ];
  };
  researcher = specialist // {
    extensions = [ "${packages.pi-web-access}/lib/node_modules/pi-web-access/dist/index.js" ];
  };
in
# Keys are paths relative to HOME, used to assemble pi-config.
{
  ".pi/agent/settings.json" = json.generate "settings.json" (
    registry
    // {
      "$schema" = "https://pi.dev/schemas/settings.schema.json";
      defaultProvider = provider;
      defaultModel = model;
      defaultThinkingLevel = "high";
      subagents = {
        defaultModel = "${provider}/${model}";
        # Keep role-defined thinking levels and tool allowlists where available.
        agentOverrides = {
          delegate = specialist // { thinking = "low"; };
          worker = specialist // { defaultReads = false; };
          scout = specialist;
          reviewer = specialist;
          oracle = specialist;
          inherit researcher;
          evidence-auditor = researcher;
        };
      };
      retry.maxRetries = 10000;
      defaultProjectTrust = "ask";
      defaultTools = [
        "+grep"
        "+find"
      ];
      tuiMode = "regular";
      shellPath = bash;
      enableAnalytics = false;
      lastChangelogVersion = piPackage.version;
    }
  );
  ".pi/agent/extensions/subagent/config.json" = json.generate "subagent-config.json" {
    toolActivation = "eager";
    activeRunsPrompt = true;
  };
  ".pi/agent/pi-goal-x-settings.json" = json.generate "pi-goal-x-settings.json" {
    disableTasks = true;
    disabled = true; # Disable the completion auditor, not goal execution.
    disableContracts = true;
  };
  ".mwgrc" = json.generate "mwgrc.json" {
    telemetry = false;
  };
  ".config/cortexkit/magic-context.jsonc" = json.generate "magic-context.json" {
    historian.pi = {
      model = "deepseek/deepseek-flash";
      thinking_level = "low";
    };
    prompt_surface.default = "light";
    commit_cluster_trigger.enabled = false;

    # Keep project knowledge in the repository, not in a second memory system.
    memory = {
      enabled = false;
      auto_search.enabled = false;
    };
    embedding.provider = "off";
    dreamer = {
      disable = true;
      inject_docs = false;
    };
  };
  ".pi/agent/AGENTS.md" = ./AGENTS.md;
  ".pi/agent/models.json" = ./models.json;
  ".pi/agent/keybindings.json" = ./keybindings.json;
  ".pi/agent/mcp.json" = json.generate "mcp.json" (
    let
      config = builtins.fromJSON (builtins.readFile ./mcp.json);
    in
    config
    // {
      mcpServers = config.mcpServers // {
        nixos.command = pkgs.lib.getExe pkgs.mcp-nixos;
      };
    }
  );
  ".pi/agent/web-search.json" = ./web-search.json;
  ".pi/agent/extensions/eko24ive-pi-ask.json" = json.generate "pi-ask.json" {
    schemaVersion = 5;
    answer.extractionModels = [
      {
        provider = "deepseek";
        id = "deepseek-flash";
      }
    ];
  };
  ".pi/agent/extensions/processes.json" = json.generate "processes.json" {
    version = "0.10.6";
    execution.shellPath = bash;
  };
  ".pi/lsp-client.json" = json.generate "lsp-client.json" {
    lsp.typescript = {
      command = [
        "${pkgs.typescript-language-server}/bin/typescript-language-server"
        "--stdio"
      ];
      extensions = [
        ".ts"
        ".tsx"
        ".js"
        ".jsx"
        ".mjs"
        ".cjs"
        ".mts"
        ".cts"
      ];
    };
    lsp.nil = {
      command = [ (pkgs.lib.getExe pkgs.nil) ];
      extensions = [ ".nix" ];
    };
  };
}
