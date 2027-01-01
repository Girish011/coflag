# Contributing to Coflag

Ideas, issues and pull requests are welcome, especially on whether the five levels fit your kind of work.

- Run `bash tests/run.sh` before opening a pull request.
- Regenerate icons with `python3 tools/build.py` (needs `cairosvg` and `pillow`) rather than editing SVGs by hand.
- This project uses its own mark: add a `Coflag:` line to your commits (see below).

## Saying how much AI helped

If you used an AI tool on a contribution, say how much, so reviewers know what to look at.
Add one line at the end of each commit message:

    Coflag: LEVEL; model=MODEL-NAME

| LEVEL | Use it when |
|-------|-------------|
| `none`  | No AI, beyond spell-check level tools |
| `idea`  | AI helped with ideas, research or an outline; you wrote the change |
| `edit`  | You wrote it; AI reviewed, edited or polished it |
| `draft` | AI wrote the first draft; you reworked and checked it |
| `gen`   | AI produced it; you prompted, read and tested it |

Pick the highest level that fits the main part of the change. The model is optional;
use its public name and version. You stay responsible for everything you submit,
whatever the level. This line goes alongside any other trailer this project asks for.

In the pull request description you can write the same thing as `⚑ AI:LEVEL` or `[AI:LEVEL]`.
To add the line automatically: `git coflag install` then `git coflag set edit "model-name"`.

