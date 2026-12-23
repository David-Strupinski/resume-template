# Guide

## Requirements

- A TeX distribution with `latexmk` and the `lato` and `fontawesome5` packages:
  MacTeX on macOS, or on Debian/Ubuntu
  `apt-get install latexmk texlive-latex-extra texlive-fonts-extra ghostscript`.
- Ghostscript (`gs`) for the PNG previews. MacTeX includes it.
- Python 3 for the job classifier (standard library only).

## Layout

| Path | Owner | What it is |
| --- | --- | --- |
| `src/sections.tex` | you | Which sections appear, in order |
| `src/*.tex` | you | Your heading, education, experience, projects, skills |
| `toggles.tex` | you | One `\newtoggle` per variant |
| `variants/<name>.tex` | you | Turns on a variant's toggles; header names it and lists classifier keywords |
| `README.md` | you | Your landing page; `make` rewrites the gallery between the markers |
| `output/` | built | `resume.pdf/.png` and `<variant>.pdf/.png`, committed by the hook |
| `notes/` | you, private | Gitignored facts, preferences and per-job notes |
| `resume.tex`, `custom-commands.tex` | template | Page layout and macros |
| `Makefile`, `scripts/`, `.githooks/` | template | Build, gallery, classifier, hook |
| `notes.example/`, `docs/`, `AGENTS.md` | template | Starter notes and instructions |

## Commands

```
make                          build the resume, every variant, and the README gallery
make <variant>                build one variant
make setup                    once per clone: pre-commit hook, merge rules, notes/
make new-variant NAME=x LABEL='X'   start a variant
make classify JOB=posting.txt rank the variants for a posting
pbpaste | make classify       same, from the clipboard (macOS)
scripts/classify.py --save acme-backend posting.txt   also file it in notes/jobs/
make watch                    rebuild the default PDF on every save
make clean                    remove build/
```

Every build fails unless its PDF is exactly one page.

## Variants

A variant is the same resume with some bullets, sections or skills swapped.
Nothing is duplicated: `src/*.tex` holds the default text and each variant's
alternates side by side.

```latex
\iftoggle{backend}{%
  \resumeItem{Backend-flavoured bullet}
}{%
  \resumeItem{Default bullet}
}
```

Several variants: nest them (`\iftoggle{a}{..}{\iftoggle{b}{..}{default}}`), or
share text with `\ifboolexpr{togl {a} or togl {b}}{..}{..}`. Hide a section
in `src/sections.tex` with `\iftoggle{frontend}{}{\input{src/projects}}`.

Each variant file starts with a header:

```latex
% Variant: Backend
% Use for: Backend and API roles
% Keywords: go, golang, api, postgresql, distributed systems, kafka
\toggletrue{backend}
```

`Variant` and `Use for` label the README gallery. `Keywords` feed the
classifier. A variant can turn on more than one toggle.

## Job classifier

`scripts/classify.py` scores each variant by how often its keywords appear in
a posting (whole words, case ignored, at most 3 hits per keyword), then names
the best fit, or says it's a close call, or falls back to the default resume.
Weight a keyword with `keyword*N`. Tune the keywords when it picks wrong:
that's the whole model.

With `--save <slug>` it also writes `notes/jobs/<slug>/posting.md` and starts
`notes/jobs/<slug>/notes.md` from `notes.example/jobs/_example/notes.md`.

With an AI coding agent, just paste the posting: `AGENTS.md` tells it to run the
classifier, read the posting, pick a variant, list gaps, and save notes.

Claude Code (2.1.277 and later), Codex and other agents read `AGENTS.md`
on their own. Claude Code skips it when a `CLAUDE.md` or `CLAUDE.local.md`
exists in the repo or a parent folder; if you keep one of those, add the line
`@AGENTS.md` to it so both load.

## Private notes

`notes/` is gitignored, and the pre-commit hook refuses to commit it even if
forced. It holds `facts.md` (what you've confirmed is true), `preferences.md`
(your rules), and `jobs/<slug>/` for each application. New variants and
tweaks come from these: when several jobs' notes ask for the same change,
make it a variant.

## The pre-commit hook

After `make setup`, every commit that touches `.tex` files, the Makefile or
`scripts/` rebuilds the resume and all variants, regenerates the README
gallery, removes outputs of deleted variants, and adds it all to the commit.
It refuses to commit if the working tree has unstaged source changes, if a
variant file is untracked, or if any build fails or runs past one page.

## Getting template updates into your fork

Your content lives in files the template only ships as examples, and
`.gitattributes` marks them `merge=ours`. After `make setup`:

```
git remote add template https://github.com/<owner>/resume-template.git
git fetch template
git merge template/main
```

Where both you and the template changed one of your files, your version is
kept. Template-owned files (Makefile, scripts, hook, layout, docs) update.
If a template update needs a change in your content (a new macro, say), its
commit message says so.

### Moving an existing LaTeX resume onto the template

Add the remote as above, then `git merge template/main --allow-unrelated-histories`.
Move your section `\input` lines from your old `resume.tex` into
`src/sections.tex`, keep your `src/`, `variants/` and `toggles.tex`, take the
template's versions of everything else, and run `make`.
