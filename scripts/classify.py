#!/usr/bin/env python3
"""Rank the resume variants for a job posting.

Each variant lists the words that suggest it in its header:

    % Variant: Backend
    % Keywords: golang, rest api, postgresql, distributed systems

A variant scores one point for each time a keyword appears in the posting,
counting at most 3 per keyword so one repeated word can't win on its own.
Keywords match whole words, case ignored; multi-word keywords match as phrases,
with a space or a hyphen between the words. Avoid short words that are common
in plain English ("go", "rest", "data", "ui"): they match nearly every posting.
Prefer phrases ("golang", "rest api", "data engineering", "user interface").
Add a weight with "keyword*N", e.g. "golang*3".

Usage:
    scripts/classify.py posting.txt
    pbpaste | scripts/classify.py
    scripts/classify.py --save acme-backend posting.txt   # also file it in notes/jobs/

The default resume (output/resume.pdf) competes too when src/sections.tex has
its own "% Keywords:" line; otherwise it's the pick only when nothing matches.
Each result shows its score and its share of the top score.

Only the Python standard library is used.
"""

import argparse
import datetime
import glob
import os
import re
import sys

MAX_HITS = 3
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def header_fields(path, key):
    """All values of "% key: value" lines in a variant file's header."""
    pattern = re.compile(r"^%\s*" + re.escape(key) + r":\s*(.*)$")
    values = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            m = pattern.match(line.strip())
            if m:
                values.append(m.group(1).strip())
    return values


def parse_keywords(path):
    keywords = []
    for line in header_fields(path, "Keywords"):
        for kw in line.split(","):
            kw = kw.strip().lower()
            if not kw:
                continue
            weight = 1
            if "*" in kw:
                kw, _, w = kw.rpartition("*")
                weight = int(w)
            keywords.append((kw.strip(), weight))
    return keywords


def load_variants():
    variants = []
    # The default resume competes too when src/sections.tex lists keywords.
    sections = os.path.join(ROOT, "src", "sections.tex")
    if os.path.exists(sections) and header_fields(sections, "Keywords"):
        label = (header_fields(sections, "Variant") or ["Default resume"])[0]
        variants.append({"name": "resume", "label": label,
                         "keywords": parse_keywords(sections)})
    for path in sorted(glob.glob(os.path.join(ROOT, "variants", "*.tex"))):
        name = os.path.splitext(os.path.basename(path))[0]
        label = (header_fields(path, "Variant") or [name])[0]
        variants.append({"name": name, "label": label, "keywords": parse_keywords(path)})
    return variants


def count(keyword, text):
    # Whole-word match that also works for keywords like "c++" or "next.js".
    # Spaces and hyphens are interchangeable ("front end" matches "front-end"),
    # and a trailing "s" is allowed ("rest api" matches "REST APIs").
    words = re.split(r"[\s-]+", keyword)
    pattern = r"(?<![\w+#.])" + r"[\s-]+".join(map(re.escape, words)) + r"s?(?![\w+#])"
    return len(re.findall(pattern, text))


def score(variant, text):
    total, hits = 0, []
    for kw, weight in variant["keywords"]:
        n = min(count(kw, text), MAX_HITS)
        if n:
            total += n * weight
            hits.append(f"{kw} x{n}" if n > 1 else kw)
    return total, hits


def slug_dir(slug):
    if not re.fullmatch(r"[a-z0-9][a-z0-9._-]*", slug):
        sys.exit("classify: --save takes a lowercase name like acme-backend")
    return os.path.join(ROOT, "notes", "jobs", slug)


def main():
    parser = argparse.ArgumentParser(description="Rank resume variants for a job posting.")
    parser.add_argument("posting", nargs="?", help="file with the posting (default: stdin)")
    parser.add_argument("--save", metavar="SLUG",
                        help="also save the posting and ranking to notes/jobs/SLUG/")
    args = parser.parse_args()

    if args.posting:
        with open(args.posting, encoding="utf-8") as f:
            posting = f.read()
    else:
        if sys.stdin.isatty():
            print("Paste the job posting, then press Ctrl-D:", file=sys.stderr)
        posting = sys.stdin.read()
    if not posting.strip():
        sys.exit("classify: the posting is empty")

    text = posting.lower()
    variants = load_variants()
    if not variants:
        sys.exit("classify: no variants in variants/")
    ranked = sorted(((*score(v, text), v) for v in variants),
                    key=lambda r: (-r[0], r[2]["name"]))

    top = ranked[0][0]
    lines = [f"{'score':>5} {'share':>5}  variant"]
    for total, hits, v in ranked:
        share = round(100 * total / top) if top else 0
        lines.append(f"{total:5d} {share:4d}%  {v['name']:<14} {v['label']}")
        if hits:
            lines.append(f"{'':13}matched: {', '.join(hits)}")
    best_total, _, best = ranked[0]
    if best_total == 0:
        verdict = "No variant matched; use the default resume (output/resume.pdf)."
    elif len(ranked) > 1 and ranked[1][0] >= best_total * 0.8:
        verdict = (f"Close call between {best['name']} and {ranked[1][2]['name']}; "
                   "read the posting's must-haves to pick.")
    else:
        verdict = f"Best fit: {best['name']} (output/{best['name']}.pdf)"
    lines += ["", verdict]
    report = "\n".join(lines)
    print(report)

    if args.save:
        folder = slug_dir(args.save)
        os.makedirs(folder, exist_ok=True)
        with open(os.path.join(folder, "posting.md"), "w", encoding="utf-8") as f:
            f.write(posting.rstrip() + "\n")
        notes = os.path.join(folder, "notes.md")
        if not os.path.exists(notes):
            template = os.path.join(ROOT, "notes.example", "jobs", "_example", "notes.md")
            with open(template, encoding="utf-8") as f:
                body = f.read()
            body = body.replace("<slug>", args.save)
            body = body.replace("<date>", datetime.date.today().isoformat())
            body = body.replace("<variant>", best["name"] if best_total else "default")
            with open(notes, "w", encoding="utf-8") as f:
                f.write(body)
        with open(notes, "a", encoding="utf-8") as f:
            f.write(f"\n### Classifier run, {datetime.date.today().isoformat()}\n\n```\n{report}\n```\n")
        print(f"\nSaved to {os.path.relpath(folder, os.getcwd())}/", file=sys.stderr)


if __name__ == "__main__":
    main()
