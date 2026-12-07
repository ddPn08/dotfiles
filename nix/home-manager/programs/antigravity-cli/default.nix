{
  programs.antigravity-cli = {
    enable = true;
    mutableSettings = true;
    settings = {
      altScreenMode = "always";
      notifications = true;
    };
    context.AGENTS = ../pi-coding-agent/AGENTS.md;
  };
}
