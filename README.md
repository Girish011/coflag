# Coflag — say how much AI helped

Coflag is a small flag that fills up with the share of AI in a piece of work.
It works as an emoji-size icon, a badge, and plain text you can type anywhere.

![Coflag: say how much AI helped](png/flag/coflag-banner.png)

[![Coflag: AI drafted](https://girish011.github.io/coflag/badge/coflag-draft.svg)](https://girish011.github.io/coflag/)
[![test](https://github.com/Girish011/coflag/actions/workflows/test.yml/badge.svg)](https://github.com/Girish011/coflag/actions/workflows/test.yml)

Draft spec v0.1. Try the badge builder and copy-paste snippets at **https://girish011.github.io/coflag/**.
Feedback on the levels is welcome in the issues.

## The five levels

| Level | Text form     | Flag fill | Meaning |
|-------|---------------|-----------|---------|
| 0     | `⚑ AI:none`   | empty     | Made by people; no AI beyond spell-check level tools |
| 1     | `⚑ AI:idea`   | 1/4       | AI helped with ideas, research or outline; a person wrote it |
| 2     | `⚑ AI:edit`   | 1/2       | A person wrote it; AI reviewed, edited or polished it |
| 3     | `⚑ AI:draft`  | 3/4       | AI wrote the first draft; a person reworked and checked it |
| 4     | `⚑ AI:gen`    | full      | AI produced it; a person prompted and checked it |

Pick the highest level that applies to the main part of the work.
`⚑` is U+2691 (BLACK FLAG), already in every font. Where you can't type it, use `[AI:draft]`.

## Saying which model

Coflag never uses a company's logo, colour or wordmark. The model goes in a plain-text slot:

- Text: `⚑ AI:draft (model-name)`  or  `[AI:draft model=model-name]`
- Commit trailer: `Coflag: draft; model=model-name`
- Badge: the grey right-hand slot (see `badge/*-model.svg`, edit the text)
- Blog/page: `<meta name="coflag" content="draft; model=model-name">`

Use the model's own public name and version. Several models: separate with commas.

## Where to put it

- **Commits**: add one trailer line, beside whatever your project already asks for
  (for example the Linux kernel's `Assisted-by:` or a `Co-authored-by:` line):
  `Coflag: edit; model=model-name`
- **PRs, issues, comments**: start or end with `⚑ AI:edit`, or paste the Markdown badge.
- **Blogs and docs**: the badge under the title, plus the meta tag in `<head>`.
- **READMEs**: a badge for the repo's overall AI use.
- **Chat apps**: upload `png/emoji/*-128.png` as custom emoji named `coflag-none` … `coflag-gen`.

## Tools

- **Commit hook and git command** (`bin/git-coflag`, `hooks/commit-msg`). Put `bin` on your PATH, then:
  - `git coflag install` adds the hook to the current repo
  - `git coflag set edit "model-name"` adds `Coflag: edit; model=model-name` to your next commits
  - `git coflag amend draft` adds or replaces the line on your last commit
  - `git coflag show` prints the level of the last commit; `git coflag clear` stops it
  - Maintainers can run `git config coflag.require true` so commits without a Coflag line are stopped with a hint
- **GitHub Action** (`action.yml`). Copy `examples/coflag-workflow.yml` to `.github/workflows/`. It reads
  the PR description and commit messages, labels the PR `coflag:LEVEL` with the highest level, writes a
  summary, and can fail PRs that have no mark (`require: "true"`). It never checks out PR code.
- **Contributing guide line** (`docs/contributing-snippet.md`) and a **PR template section** (`docs/pull_request_template.md`).
- **VS Code snippets** (`editors/vscode/coflag.code-snippets`): type `coflag`, `aiflag` or `coflagmeta`.
- **Scanner** (`scripts/coflag-scan.sh`): reads text on stdin and prints the highest level found.
- Tests: `bash tests/run.sh`.

## Status and licence

Draft v0.1 (January 2027). The levels and text forms may still change based on feedback.

- Icons, badges, artwork and this spec: CC0 1.0, no rights reserved (see `LICENSE-ASSETS`). Use them anywhere, no credit needed.
- Scripts, hook and Action: MIT (see `LICENSE`).
- Please don't recolour the mark to a company's brand colours or put logos inside it, so it stays neutral.

## Files

- `emoji/` 24×24 tile icons (teal tile, white flag) — work on light and dark backgrounds
- `emoji-mono/` single-colour icons using `currentColor`, for inline text and UI
- `badge/` shields-style badges, with and without the model slot
- `flag/` large banner artwork
- `png/` PNG exports: emoji at 16, 24, 32, 64, 128, 512 px; badges and banner at 2×
- `tools/build.py` regenerates everything (`pip install cairosvg pillow`)
- `index.html` the showcase page, served by GitHub Pages

## Design spec

- Tile colour `#0B6E66` (white on it: 6.1:1), badge level segment `#14857B`, model slot `#3B4048`.
- Glyph on a 24-unit grid: pole x=7, y 3.2–20.8, stroke 2. Flag cloth (8,4)→(19.5,5.5)→(19.5,11.5)→(8,13).
- Filled part solid; unfilled part at 35% opacity. Fill is by area: 0, 25, 50, 75, 100%.
- Never recolour to a company's brand colour or add logos inside the mark.

Coflag is a self-declaration. It is not proof, and it does not replace signed provenance
such as C2PA Content Credentials; it's the visible, human-readable layer.
