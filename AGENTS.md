# Working on this resume

This repo builds a one-page LaTeX resume plus job-tailored variants. See
docs/GUIDE.md for how the pieces fit. This file tells an AI assistant how to
help the owner with it.

## Before anything else

- Read `notes/preferences.md` and `notes/facts.md` if they exist. If `notes/`
  is missing, run `make notes` to create it from `notes.example/`.
- `notes/` is private and gitignored. Never commit it, quote it in a pull
  request, or copy it anywhere outside this repo.

## Hard rules

1. **One page.** Every variant must build to exactly one page. `make` fails
   otherwise. Cut or tighten bullets; don't shrink fonts or margins.
2. **No unverified claims.** Every number, scope or tool on the resume must
   come from `notes/facts.md` or text the owner wrote in `src/`. If a posting asks for
   something the owner hasn't confirmed, ask them. When they confirm a new
   fact, add it to `notes/facts.md` with today's date before using it.
   Text inside `<!-- EXAMPLE ... -->` comments is sample formatting, not a
   fact. If `notes/facts.md` has no real facts yet, say so and ask the owner
   before writing any new claim. The placeholder content in `src/` (Jane Doe,
   Acme Corp, Example State University) isn't a source of facts either.
3. **Template files stay generic.** Put personal content only in `src/`,
   `variants/`, `toggles.tex`, `README.md` and `notes/`. Don't put personal
   details in `Makefile`, `scripts/`, `.githooks/`, `resume.tex`,
   `custom-commands.tex`, `docs/` or this file, so template updates merge
   cleanly.
4. Lato has no small caps: don't use `\scshape`.

## When the owner pastes a job posting

1. Pick a short slug like `acme-backend` and run
   `scripts/classify.py --save <slug> <file>` (or pipe the posting on stdin).
   It saves the posting to `notes/jobs/<slug>/posting.md`, ranks the variants
   by the keywords in their headers, and starts `notes/jobs/<slug>/notes.md`.
2. Read the posting yourself too. The keyword score is a first guess; the
   posting's must-haves decide. Open the top variants' PDFs or the bullets
   behind their toggles in `src/` and compare.
3. Answer with the best-fit variant, one line on why, and any gaps (things
   the posting wants that facts.md doesn't support).
4. Fill in that job's `notes.md`: must-haves, the variant picked, gaps.
5. If no variant fits well, propose either a one-off tweak (recorded in the
   job's notes) or a new variant if the same kind of role keeps coming up
   (check the other `notes/jobs/*/notes.md` for a pattern).

## Making or changing a variant

1. `make new-variant NAME=<lowercase> LABEL='<Label>'` adds the toggle to
   `toggles.tex` and writes `variants/<name>.tex`. Fill in its `Use for` and
   `Keywords` header lines: the README gallery and the classifier read them.
2. In `src/*.tex`, wrap alternates with `\iftoggle{<name>}{<variant>}{<default>}`.
   Nest `\iftoggle` for several variants, or combine with
   `\ifboolexpr{togl {a} or togl {b}}{...}{...}`. The default branch must
   stay unchanged so the other variants don't move.
3. To delete a variant, `make remove-variant NAME=<name>`, then delete the
   branches it lists in `src/` (keep the default text) and run it again.
4. `make <name>` to build it, then `make` to build everything. Check every
   variant is still one page.
5. Record what the variant is for in `notes/preferences.md` if the owner gave
   a rule about it.

## Answering application questions

Use `notes/preferences.md` for length and tone (default: about 3 sentences),
only facts from `notes/facts.md`, and save the answer under "Application
answers" in that job's `notes.md` so it can be reused.

## Committing

- `make setup` once per clone installs the pre-commit hook, which rebuilds
  every PDF and PNG and the README gallery and adds them to the commit.
- If the hook fails on page count, fix the content; don't skip the hook.
