# Guide

## Your first 15 minutes

1. `make setup` (or `make notes` if you'll let GitHub build instead of
   installing LaTeX). Run `make` once to check that the build works.
2. `src/heading.tex`: your name and links. `src/education.tex`: your school.
3. `src/experience.tex`: replace Acme Corp and its bullets. Start with only
   the default text, the last branch of each `\iftoggle` block. The comment at
   the top of the file shows the pattern.
4. Remove the example variants you won't use (`make remove-variant NAME=data`),
   then delete their branches in `src/` and run it again.
5. `src/projects.tex` and `src/skills.tex`, then `make`. Open
   `output/resume.pdf` and fix anything that runs past one page.
6. Put the facts behind your bullets in `notes/facts.md`, and commit.

With an AI coding agent, you can skip writing bullets from scratch: do steps
1, 2 and 4, then ask it to interview you. See [Story interview](#story-interview).

Add variants later, once you know which kinds of roles you apply for:
`make new-variant NAME=backend LABEL='Backend'`.

## Requirements

- A TeX distribution with `latexmk` and the packages listed below.
- Ghostscript (`gs`) for the PNG previews.
- Python 3 for the job classifier (standard library only).
- For the [story interview](#story-interview) only: an AI coding agent, and
  Node.js to install the `grilling` skill.

Or install nothing and let GitHub build it: see
[Building without LaTeX](#building-without-latex).

**macOS, small install (BasicTeX, about a 100 MB download):** install
[BasicTeX](https://www.tug.org/mactex/morepackages.html) and Ghostscript
(`brew install --cask basictex && brew install ghostscript`), open a new
terminal, then add the packages this template uses:

```
sudo tlmgr update --self
sudo tlmgr install latexmk lato fontaxes fontawesome5 titlesec enumitem \
  marvosym fancyhdr etoolbox preprint xkeyval babel-english
```

If a build stops with `File 'something.sty' not found`, run
`sudo tlmgr install something` and build again.

**macOS, everything (MacTeX, about a 5 GB download):** install [MacTeX](https://www.tug.org/mactex/),
which includes all of the above and Ghostscript.

**Debian or Ubuntu:**
`sudo apt-get install latexmk texlive-latex-extra texlive-fonts-extra ghostscript`.

## Building without LaTeX

`.github/workflows/build.yml` builds the resume and every variant on GitHub.

- On a pull request it builds everything, fails if any variant runs past one
  page, and attaches the PDFs to the run as an artifact.
- On a push to `main` it does the same, then commits fresh PDFs, PNGs and the
  README gallery back to `main` when the commit changed the sources without
  them (for example, an edit made on github.com, or a commit from a machine
  without the hook). Commits that the pre-commit hook already built are left
  alone.

To work this way, run `make notes` instead of `make setup` (which turns on the
hook, and the hook needs LaTeX), or edit files on github.com directly. Merge
rules for template updates still need `git config merge.ours.driver true` once
per clone.

## Layout

| Path | Owner | What it is |
| --- | --- | --- |
| `src/sections.tex` | you | Which sections appear, in order |
| `src/*.tex` | you | Your heading, education, experience, projects, skills |
| `toggles.tex` | you | One `\newtoggle` per variant |
| `variants/<name>.tex` | you | Turns on a variant's toggles; header names it and lists classifier keywords |
| `README.md` | you | Your landing page; `make` rewrites the gallery between the markers |
| `output/` | built | `resume.pdf/.png` and `<variant>.pdf/.png`, committed by the hook |
| `notes/` | you, private | Gitignored stories, facts, preferences and per-job notes |
| `resume.tex`, `custom-commands.tex` | template | Page layout and macros |
| `Makefile`, `scripts/`, `.githooks/` | template | Build, gallery, classifier, hook |
| `notes.example/`, `docs/`, `AGENTS.md`, `CHANGELOG.md` | template | Starter notes and instructions |

## Commands

```
make                          build the resume, every variant, and the README gallery
make <variant>                build one variant
make setup                    once per clone: pre-commit hook, merge rules, notes/
make new-variant NAME=x LABEL='X'   start a variant
make remove-variant NAME=x    delete a variant (and its toggle once unused)
make classify JOB=posting.txt rank the variants for a posting
pbpaste | make classify       same, from the clipboard (macOS)
scripts/classify.py --save acme-backend posting.txt   also file it in notes/jobs/
make watch [VARIANT=x]        rebuild build/resume.pdf (or build/x.pdf) on every save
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

Start one with `make new-variant NAME=x LABEL='X'`. Delete one with
`make remove-variant NAME=x`: it removes the variant file and outputs, lists
any `src/` files that still use its toggle, and drops the toggle from
`toggles.tex` once nothing uses it (run it again after you delete those
branches, keeping the default text).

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

Pick keywords that only show up in postings for that kind of role. Short
everyday words ("go", "rest", "data", "ui", "api") match almost every posting,
so use phrases instead: "golang", "rest api", "data engineering", "user
interface". A space and a hyphen match each other ("front end" finds
"front-end"), and a trailing "s" is allowed ("rest api" finds "REST APIs").

Each line shows the score and its share of the top score. The default resume
is the pick only when nothing matches, unless you give `src/sections.tex` its
own `% Keywords:` line; then it competes like a variant.

Try it on the made-up posting that ships with the template:
`make classify JOB=docs/sample-posting.txt`.

With `--save <slug>` it also writes `notes/jobs/<slug>/posting.md` and starts
`notes/jobs/<slug>/notes.md` from `notes.example/jobs/_example/notes.md`.

With an AI coding agent, just paste the posting: `AGENTS.md` tells it to run the
classifier, read the posting, pick a variant, list gaps, and save notes.

Claude Code (2.1.277 and later), Codex and other agents read `AGENTS.md`
on their own. Claude Code skips it when a `CLAUDE.md` or `CLAUDE.local.md`
exists in the repo or a parent folder; if you keep one of those, add the line
`@AGENTS.md` to it so both load.

## Story interview

If you don't know what to put on your resume, have an AI coding agent draw it
out of you. It needs Matt Pocock's
[`grilling` skill](https://github.com/mattpocock/skills) (MIT licensed), so
install that once:

```
npx skills@latest add mattpocock/skills --skill grilling -g
```

`-g` installs it for your user account, which keeps it out of your resume
repo. If you already have the `mattpocock-skills` plugin, skip this. Restart
your agent, open it in this repo, and say "interview me for my resume".

1. **Stories.** It goes job by job, asking what you built, what broke and what
   you're proud of, and saves your answers in `notes/stories.md`.
2. **Grilling.** It presses each story for your own role versus the team's,
   scale, before and after numbers, where each number comes from, tools, and
   what you can't claim. It won't suggest numbers for you to agree to, and
   "I don't know" is a fine answer.
3. **Bullets.** Facts you confirm go in `notes/facts.md`. It drafts bullets
   only from those and shows you each one before editing `src/`.

You can stop and pick it up later. It helps to have old reviews, pull requests
or dashboards at hand. `notes/stories.md` stays private, and it doubles as prep
for behavioral interviews.

## Private notes

`notes/` is gitignored, and the pre-commit hook refuses to commit it even if
forced. It holds `stories.md` (your work in your own words), `facts.md` (what
you've confirmed is true), `preferences.md` (your rules), and `jobs/<slug>/`
for each application. New variants and tweaks come from these: when several
jobs' notes ask for the same change, make it a variant.

## The pre-commit hook

After `make setup`, every commit that touches `.tex` files, the Makefile or
`scripts/` rebuilds the resume and all variants, regenerates the README
gallery, removes outputs of deleted variants, and adds it all to the commit.
Only the gallery part of `README.md` is staged, so README edits you haven't
staged stay out of the commit. It refuses to commit if `.tex` files, the
Makefile or `scripts/` have unstaged changes, if a variant file is untracked,
or if any build fails or runs past one page.

## Getting template updates into your fork

Your content lives in files the template only ships as examples, and
`.gitattributes` marks them `merge=ours`. After `make setup`:

```
git remote add template https://github.com/<owner>/resume-template.git
git fetch template --tags
git merge v1.0.0        # or a later version; template/main for the newest
```

Each release is a tag (`v1.0.0`, `v1.1.0`, ...). [CHANGELOG.md](../CHANGELOG.md)
says what each one changed, and a major version (v2.0.0) lists anything you
have to change in your own files. Merging a tag is safer than merging `main`,
which can hold changes that aren't released yet. To see which version your
fork is on: `git describe --tags --abbrev=0`.

Where both you and the template changed one of your files, your version is
kept. Template-owned files (Makefile, scripts, hook, layout, docs) update.
If a template update needs a change in your content (a new macro, say), its
commit message says so.

If you deleted an example variant and a template update changes that file,
git stops with `CONFLICT (modify/delete)`. Keep it deleted and finish the
merge:

```
git rm variants/<name>.tex
git commit --no-edit
```

The same applies to any example file you deleted from `src/`.

**Template maintainers:** after the first release, don't add or change
example files in `src/` or `variants/`, or `toggles.tex`. Forks have already
replaced them, so a change there can only cause conflicts, and a new example
variant would appear in every fork's build. Put new examples in `docs/`.

To release a version: add its entry to `CHANGELOG.md`, merge to `main`, tag
that commit (`git tag -a v1.1.0 -m v1.1.0 && git push origin v1.1.0`), and
publish a GitHub release from the tag with the changelog entry as its notes.

### Moving an existing LaTeX resume onto the template

Add the remote as above, then `git merge template/main --allow-unrelated-histories`.
Move your section `\input` lines from your old `resume.tex` into
`src/sections.tex`, keep your `src/`, `variants/` and `toggles.tex`, take the
template's versions of everything else, and run `make`.
