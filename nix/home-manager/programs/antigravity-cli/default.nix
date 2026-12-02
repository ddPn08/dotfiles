{
  programs.antigravity-cli = {
    enable = true;
    mutableSettings = true;
    settings.notifications = true;
    context.AGENTS = ../pi-coding-agent/AGENTS.md;
    skills = {
      self-review = ./skills/self-review/SKILL.md;
      split-plan = ./skills/split-plan/SKILL.md;
    };
  };
}
