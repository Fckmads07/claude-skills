# Changelog

## 2026-12-24

- Added plugins **ffmpeg-skill** 4.40.44 (kajisho5/ffmpeg-skill, MIT), **hyperframes** 0.10.70 (heygen-com/hyperframes, Apache-2.0) and **motion-skills** 2.0.0 (iart-ai/motion-skills, MIT) for video editing.

## 2026-12-23

- Added plugin **ponytail** 5.4.0 (DietrichGebert/ponytail, MIT).
- Updated **understand-anything** 2.9.8 → 2.10.8 and the **video-lens** submodule.
- `update.ps1` no longer stops on the plugins built into Claude Code, which have no install date, and leaves them out of `plugins.json`.

## 2026-12-11

- `install.ps1` and `update.ps1` now report failed `git` and `claude` commands and exit with code 1 (PowerShell does not stop on them by itself); `update.ps1` stops if `git pull` fails.

## 2026-12-10 (later)

- Added plugin **hallmark** 2.0.0 (Nutlope/hallmark, MIT).
- Added skills **video-use** (browser-use/video-use, MIT) and **video-lens**, **video-lens-gallery**, **video-lens-recs** (kar2phi/video-lens, MIT) as git submodules in `vendor/`, listed in the new `skills.json`.
- `install.ps1` now initialises submodules and links every skill in `skills.json`; `update.ps1` moves each submodule to its latest commit.

## 2026-12-10

- Created the repo: README, MIT license, third-party notices, `plugins.json`, and the `install.ps1` / `update.ps1` scripts.
- Added plugin **understand-anything** 2.9.8 (Egonex-AI/Understand-Anything, MIT).
- Recorded plugin **vercel** 0.56.0 (claude-plugins-official, Apache-2.0), installed 2026-11-23.
