# skills

One folder per skill, named after the skill:

```
skills/
  my-skill/
    SKILL.md      # required: starts with --- name: / description: ---
    LICENSE       # required if the skill came from someone else
    ...           # any scripts or reference files the skill uses
```

`scripts/install.ps1` links each folder into `~/.claude/skills/`, so Claude Code loads it in every project.
