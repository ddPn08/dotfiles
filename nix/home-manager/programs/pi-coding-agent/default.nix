{ pi }:
{ config, pkgs, ... }:
let
  configDir = config.programs.pi-coding-agent.configDir;
in
{
  home.sessionVariables = pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    # pi-notify runs detached, so address the tmux pane's tty instead of /dev/tty.
    PI_NOTIFY_SOUND_CMD = pkgs.writeShellScript "pi-notify-sound" ''
      if [ -n "$TMUX" ] && [ -n "$TMUX_PANE" ]; then
        tty=$(tmux display-message -p -t "$TMUX_PANE" '#{pane_tty}') || exit
        printf '\a' > "$tty"
      else
        exec /usr/bin/afplay /System/Library/Sounds/Tink.aiff
      fi
    '';
  };

  home.file = {
    "${configDir}/prompts/plan.md".source = ./prompts/plan.md;
    "${configDir}/prompts/review.md".source = ./prompts/review.md;
    "${configDir}/skills/agy-advisor/SKILL.md".source = ./skills/agy-advisor/SKILL.md;
    "${configDir}/skills/agy-advisor/assets/readonly-settings.json".source =
      ./skills/agy-advisor/assets/readonly-settings.json;
    "${configDir}/openai-codex-compat.json".source = ./openai-codex-compat.json;
  };

  programs.pi-coding-agent = {
    enable = true;
    package = pi.packages.${pkgs.stdenv.hostPlatform.system}.default;
    # Pi updates changelog markers and preferences in settings.json at runtime.
    mutableSettings = true;
    settings = {
      "$schema" = "https://pi.dev/schemas/settings.schema.json";
      theme = "light";
      defaultProvider = "openai-codex";
      defaultModel = "gpt-6.2-sol";
      defaultThinkingLevel = "medium";
      hideThinkingBlock = false;
      npmCommand = [ "pnpm" ];
      packages = [
        "npm:pi-input-history"
        "npm:pi-openai-codex-compat"
        "npm:pi-notify"
      ];
    };
    keybindings."app.model.cycleForward" = [ ];
    models.providers.openai-codex.modelOverrides."gpt-6.1-sol".contextWindow = 500000;
    context = ./AGENTS.md;
  };
}
