# notes/

Your private working memory for this resume. `make setup` copies this folder
to `notes/`, which is gitignored: nothing in it is ever committed or pushed.
Back it up somewhere private (a synced folder, a private gist) if you want it
on more than one machine.

| File | What goes in it |
| --- | --- |
| `stories.md` | What you did at each job, in your own words. The story interview fills it in; facts and bullets come from it, and it's handy before interviews. |
| `facts.md` | Things you've confirmed are true about your work: numbers, scope, tools, who did what. Every resume claim should trace back to a line here. |
| `preferences.md` | Your standing rules: tone, what to never claim, formatting choices, how you want application answers written. |
| `jobs/<slug>/posting.md` | A job posting you're applying to, saved by `make classify` / `scripts/classify.py --save <slug>`. |
| `jobs/<slug>/notes.md` | Which variant you sent, what you tailored, gaps, application answers, status. |

When you (or Claude) tailor a variant for a job, record why in that job's
`notes.md`. When the same tweak keeps coming up across jobs, that's a sign it
should become its own variant (`make new-variant NAME=...`).
