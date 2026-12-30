# Changelog

Versions of the template follow [semantic versioning](https://semver.org/):

- **Major** (v2.0.0): your fork needs a change to keep building, such as a
  renamed macro or a new required file. The entry says what to change.
- **Minor** (v1.1.0): new features that need nothing from you.
- **Patch** (v1.0.1): fixes.

Each version is a git tag and a GitHub release. To update your fork to one,
see "Getting template updates into your fork" in [docs/GUIDE.md](docs/GUIDE.md).

## v1.1.0 (2026-12-30)

- Story interview: ask your AI agent to "interview me for my resume" and it
  collects your stories job by job, grills you for the details, saves the facts
  you confirm, and drafts bullets only from those. See "Story interview" in
  [docs/GUIDE.md](docs/GUIDE.md).
- The interview needs Matt Pocock's `grilling` skill:
  `npx skills@latest add mattpocock/skills --skill grilling -g`.
  Nothing else in the template depends on it.
- New private `notes/stories.md`. If you already have a `notes/` folder, the
  agent creates the file on the first interview, or copy it from
  `notes.example/`.

## v1.0.0 (2026-12-23)

First release.

- One-page LaTeX resume with job-tailored variants (`toggles.tex`,
  `variants/<name>.tex`). `make` builds every variant to PDF and PNG and fails
  past one page.
- README variant gallery generated from variant headers.
- Pre-commit hook that rebuilds outputs and stages them with the gallery.
- GitHub Actions build for editing without a local LaTeX install.
- Job posting classifier (`make classify`) driven by `% Keywords:` headers,
  with a sample posting in `docs/`.
- `make new-variant` and `make remove-variant`.
- Private, gitignored `notes/` for facts, preferences and per-job notes.
- `AGENTS.md` instructions for AI coding agents.
- `.gitattributes` merge rules that keep your content when you merge
  template updates.
