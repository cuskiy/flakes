{ pkgs, registry }:
let
  json = pkgs.formats.json { };
  bash = "${pkgs.bashInteractive}/bin/bash";
in
# Keys are paths relative to HOME, used to assemble pi-config.
{
  ".pi/agent/settings.json" = json.generate "settings.json" (
    registry
    // {
      "$schema" = "https://pi.dev/schemas/settings.schema.json";
      defaultProvider = "deepseek";
      defaultModel = "deepseek-flash";
      defaultThinkingLevel = "high";
      defaultProjectTrust = "ask";
      defaultTools = [
        "+grep"
        "+find"
      ];
      tuiMode = "regular";
      shellPath = bash;
      enableInstallTelemetry = false;
      enableAnalytics = false;
      lastChangelogVersion = pkgs.pi-coding-agent.version;
    }
  );
  ".pi/agent/AGENTS.md" = pkgs.writeText "AGENTS.md" (import ./instructions.nix);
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
  ".pi/agent/extensions/pi-context-view.json" = json.generate "pi-context-view.json" {
    autoProbing = false;
  };
  ".pi/lsp-client.json" = json.generate "lsp-client.json" {
    lsp.nil = {
      command = [ (pkgs.lib.getExe pkgs.nil) ];
      extensions = [ ".nix" ];
    };
  };
}
