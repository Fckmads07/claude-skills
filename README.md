# claude-skills

My [Claude Code](https://claude.com/claude-code) setup: every skill and plugin I add to Claude, in one place. Clone it on a new computer, run one script, and Claude has everything again.

## What's in here

### Plugins

Installed from a plugin marketplace. The code stays in its own repo; [`plugins.json`](plugins.json) records which ones I use.

| Plugin | What it does | License | Version |
|---|---|---|---|
| [understand-anything](https://github.com/Egonex-AI/Understand-Anything) | Turns any codebase into an interactive knowledge graph, guided tour and dashboard. Commands: `/understand`, `/understand-dashboard`, `/understand-chat`, `/understand-explain`, `/understand-diff`, `/understand-onboard`. Needs Node.js 22+ and pnpm 10+. | MIT | 2.9.8 |
| [vercel](https://github.com/vercel/vercel-plugin) | Vercel deployments, build status, logs, domains and env vars from Claude Code. | Apache-2.0 | 0.56.0 |

### Skills

My own skills, and skills I copied in, live in [`skills/`](skills/), one folder each with a `SKILL.md`. None yet.

| Skill | What it does | Source | License |
|---|---|---|---|
| — | | | |

### Synced from claude.ai

These come with my claude.ai account and sync to Claude Code by themselves, so the scripts don't touch them: aip, backend-design, data, engineering, frontend-design, humanize-writing, humanizer, obsidian-notes, obsidian-sync, omniout, runpod, skill-creator, slack, small-business, superpowers, token-saver, unity, vercel.

## Install on a new computer

Needs [Claude Code](https://claude.com/claude-code) and Git.

```powershell
git clone https://github.com/Fckmads07/claude-skills.git "$HOME\Documents\claude-skills"
```

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\Documents\claude-skills\scripts\install.ps1"
```

The script adds the marketplaces, installs the plugins, and links each skill folder into `~/.claude/skills/`. The link is a directory junction, so editing a skill here changes it in Claude right away. Start a new Claude Code session afterwards.

## Keep it up to date

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\Documents\claude-skills\scripts\update.ps1"
```

This pulls the repo, updates every marketplace and plugin, writes the new versions into `plugins.json`, adds any plugin I installed without recording it, and re-links the skills. Then review `git diff`, update this README and [`CHANGELOG.md`](CHANGELOG.md), and commit.

Use `-NoUpdate` to only record what's installed, without updating anything.

## Add something new

- **A plugin:** `claude plugin marketplace add <owner/repo>`, then `claude plugin install <plugin>@<marketplace>`. Run `update.ps1 -NoUpdate` to record it, then fill in its row above.
- **A skill:** put it in `skills/<name>/SKILL.md`, along with its `LICENSE` if it came from someone else. Run `install.ps1` to link it, and add a row above. Credit it in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) if it isn't mine.

Or just ask Claude to install it. It adds it here and does all of the above.

## License

My own files are under the [MIT License](LICENSE). Plugins and skills by other people keep their own licenses. See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
