# Working on this resume

This repo builds a one-page LaTeX resume plus job-tailored variants. See
docs/GUIDE.md for how the pieces fit. This file tells an AI assistant how to
help the owner with it.

## Before anything else

- Read `notes/preferences.md` and `notes/facts.md` if they exist. If `notes/`
  is missing, run `make notes` to create it from `notes.example/`.
- If `notes/facts.md` has no real facts yet, offer the
  [story interview](#interviewing-the-owner-for-stories) before anything else.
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

## Interviewing the owner for stories

Run this when the owner asks to be interviewed, wants help filling in their
resume, or adds a job or project. It turns what they remember into confirmed
facts, then bullets.

**Prerequisite:** the `grilling` skill from
[mattpocock/skills](https://github.com/mattpocock/skills). Check that it's
available before you start (a plugin install may list it as
`mattpocock-skills:grilling`). If it isn't, give the owner this command and
wait; don't improvise a replacement:

```
npx skills@latest add mattpocock/skills --skill grilling -g
```

They may need to restart you afterwards so the skill loads.

### 1. Collect the stories

1. Read `notes/stories.md`, `notes/facts.md` and `src/`. If `notes/stories.md`
   is missing, copy it from `notes.example/stories.md`. If it already has
   stories, resume from the first one that is `told` and not yet `grilled`.
2. List the owner's jobs and projects with dates, and confirm the list. Skip
   the placeholder ones. Start with the most recent.
3. For each, ask a few open questions at a time, and let them ramble:
   - What did you build or change, and who used it?
   - What broke, or was harder than it looked? What did you do about it?
   - What are you proudest of? What would a teammate say you did?
   - What was slow, manual or painful before you, and isn't now?
4. Save each story to `notes/stories.md` as `told`, in the owner's words, as
   soon as you hear it. Don't press for numbers yet; aim for two to four
   stories per job, then move on.

### 2. Grill each story

Ask which stories matter most for the roles they want, and start there. Load
the `grilling` skill and run it on one story at a time. The branches to settle:

- **Role:** what they did themselves, what the team did, who made the decisions.
- **Scale:** users, requests, data, services, people, time.
- **Before and after:** what changed, by how much, over what period.
- **Source:** where each number comes from (dashboard, pull request, review,
  memory), and whether it's exact or an estimate.
- **Tools:** what they used on this work, and how deeply.
- **Limits:** what they can't claim, and anything confidential.

Follow the skill's rounds, with these changes, because its recommended answers
suit decisions and these questions are about the past:

- **Never suggest an answer to a question of fact.** No guessed numbers, scope
  or tools, even as an example to say yes to. In place of the recommended
  answer, say where they could look it up. Do recommend answers to real
  choices, such as which story to lead with.
- "I don't know" is a complete answer. Put it under `Open` in the story and
  move on. Never fill the gap yourself.
- Look things up only in this repo and in sources the owner points you to.
- Challenge vague words ("helped", "significantly", "at scale") and numbers
  that don't add up.

When a story is settled, read back the facts you'd record. Once the owner
confirms them, add each to `notes/facts.md` with today's date and its source,
marking estimates as estimates. Put what they can't claim under "Things that
are NOT true". Then mark the story `grilled`, or `parked` if it isn't worth a
bullet.

### 3. Draft the bullets

1. Write bullets only from confirmed lines in `notes/facts.md`: what they did,
   how, and the result. A story with no number can still make a good bullet.
2. Show each bullet with the facts behind it, and get the owner's yes before
   you edit `src/`. Replace placeholder content first. Never publish
   anything they marked confidential.
3. Run `make`, and cut the weakest bullets until every variant is one page.
4. List what's still open, so they can look it up later.

The owner can stop at any point; the statuses in `notes/stories.md` say where
to pick up. The stories also work as interview prep.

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
