# claude-skills

My [Claude Code](https://claude.com/claude-code) setup: every skill and plugin I add to Claude, in one place. Clone it on a new computer, run one script, and Claude has everything again.

## What's in here

### Plugins

Installed from a plugin marketplace. The code stays in its own repo; [`plugins.json`](plugins.json) records which ones I use.

| Plugin | What it does | License | Version |
|---|---|---|---|
| [understand-anything](https://github.com/Egonex-AI/Understand-Anything) | Turns any codebase into an interactive knowledge graph, guided tour and dashboard. Commands: `/understand`, `/understand-dashboard`, `/understand-chat`, `/understand-explain`, `/understand-diff`, `/understand-onboard`. Needs Node.js 22+ and pnpm 10+. | MIT | 2.10.8 |
| [vercel](https://github.com/vercel/vercel-plugin) | Vercel deployments, build status, logs, domains and env vars from Claude Code. | Apache-2.0 | 0.56.0 |
| [hallmark](https://github.com/Nutlope/hallmark) | Anti-AI-slop design skill: builds and redesigns pages with real themes and layouts, and lints them for generic AI-looking tells. Command: `/hallmark:hallmark`. Optional: `puppeteer-core` + Chrome for render checks, `TOGETHER_API_KEY` for image generation. | MIT | 2.0.0 |
| [ponytail](https://github.com/DietrichGebert/ponytail) | Lazy senior dev mode: the smallest change that fully solves the task, plus code reviews and audits. Commands: `/ponytail`, `/ponytail-review`, `/ponytail-audit`. | MIT | 5.4.0 |
| [ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) | Local FFmpeg video and audio editing: cut, captions, reframe, loudness, platform exports. Needs FFmpeg 6.1+ and Python 3.10+. | MIT | 4.40.44 |
| [hyperframes](https://github.com/heygen-com/hyperframes) | Write HTML, render video: animations, captions, overlays. Its tools send anonymous usage stats unless `HYPERFRAMES_NO_TELEMETRY=1` is set. Needs Node.js 22+ and FFmpeg. | Apache-2.0 | 0.10.70 |
| [motion-skills](https://github.com/iart-ai/motion-skills) | Motion graphics: explainers, animated charts, b-roll, lower thirds, Remotion video. Needs Node.js. | MIT | 2.0.0 |

### Skills

Skills by other people are kept as git submodules in [`vendor/`](vendor/) and listed in [`skills.json`](skills.json). My own skills go in [`skills/`](skills/), one folder each with a `SKILL.md` (none yet).

| Skill | What it does | Source | License |
|---|---|---|---|
| `video-use` | Edit videos by conversation: transcribe, cut, colour grade, overlays, burned-in subtitles. Needs `ffmpeg`, Python with `requests librosa matplotlib pillow numpy`, and an `ELEVENLABS_API_KEY` in `vendor/video-use/.env` (git-ignored). | [browser-use/video-use](https://github.com/browser-use/video-use) | MIT |
| `video-lens` | Paste a YouTube link, get a summary, key points and timestamped topics as an HTML report. Installs its Python packages into its own venv on first use, after asking. | [kar2phi/video-lens](https://github.com/kar2phi/video-lens) | MIT |
| `video-lens-gallery` | Browse all saved video-lens reports. | [kar2phi/video-lens](https://github.com/kar2phi/video-lens) | MIT |
| `video-lens-recs` | YouTube recommendations from your channels and watch history. | [kar2phi/video-lens](https://github.com/kar2phi/video-lens) | MIT |

### Synced from claude.ai

These come with my claude.ai account and sync to Claude Code by themselves, so the scripts don't touch them: agentic-sdlc, aip, backend-design, data, engineering, frontend-design, graphify, humanize-writing, humanizer, obsidian-notes, obsidian-sync, omniout, runpod, skill-creator, slack, small-business, superpowers, token-saver, unity, vercel.

## Install on a new computer

Needs [Claude Code](https://claude.com/claude-code) and Git.

```powershell
git clone --recurse-submodules https://github.com/Fckmads07/claude-skills.git "$HOME\Documents\claude-skills"
```

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\Documents\claude-skills\scripts\install.ps1"
```

The script adds the marketplaces, installs the plugins, and links each skill folder into `~/.claude/skills/`. The link is a directory junction, so editing a skill here changes it in Claude right away. Start a new Claude Code session afterwards.

## Keep it up to date

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\Documents\claude-skills\scripts\update.ps1"
```

This pulls the repo, moves every skill in `vendor/` to its latest commit, updates every marketplace and plugin, writes the new versions into `plugins.json`, adds any plugin I installed without recording it, and re-links the skills. Then review `git diff`, update this README and [`CHANGELOG.md`](CHANGELOG.md), and commit.

Use `-NoUpdate` to only record what's installed, without updating anything.

## Add something new

- **A plugin:** `claude plugin marketplace add <owner/repo>`, then `claude plugin install <plugin>@<marketplace>`. Run `update.ps1 -NoUpdate` to record it, then fill in its row above.
- **Someone else's skill:** `git submodule add <repo-url> vendor/<name>`, add an entry to `skills.json` whose `path` points at the folder holding its `SKILL.md`, run `install.ps1` to link it, add a row above, and credit it in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
- **My own skill:** put it in `skills/<name>/SKILL.md` and run `install.ps1` to link it.

Or just ask Claude to install it. It adds it here and does all of the above.

## License

My own files are under the [MIT License](LICENSE). Plugins and skills by other people keep their own licenses. See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
