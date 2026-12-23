# Build the resume into output/resume.pdf and output/resume.png, and each
# job-tailored variant in variants/<name>.tex into output/<name>.pdf and .png.
#   make           build the default resume and every variant
#   make resume    build only the default resume (PDF and PNG)
#   make variants  build only the variants
#   make <name>    build one variant, e.g. make platform
#   make readme    regenerate the variant gallery in README.md
#   make pdf       build only the default PDF
#   make png       build the default PNG (rebuilds the PDF if needed)
#   make watch     rebuild the default PDF on every save (build/resume.pdf);
#                  make watch VARIANT=<name> watches one variant instead
#   make clean     remove intermediate build files
#   make setup     enable the pre-commit hook and merge rules, and create notes/
#                  (once per clone)
#   make new-variant NAME=<name>   start a new variant (toggle plus variant file)
#   make remove-variant NAME=<name>  delete a variant (and its toggle once unused)
#   make classify JOB=<file>       rank the variants for a job posting
#                                  (or pipe the posting in: make classify < post.txt)
# Every build fails unless its PDF is exactly one page.

BUILD    := build
DPI      := 200
OUT      := output
SRC      := resume.tex custom-commands.tex toggles.tex $(wildcard src/*.tex)
VARIANTS := $(basename $(notdir $(wildcard variants/*.tex)))
JOBS     := resume $(VARIANTS)

# A variant can't share a name with a make target: `make <name>` would be ambiguous.
RESERVED := resume all variants readme pdf png watch clean hooks notes setup \
            new-variant remove-variant classify
CLASH    := $(filter $(RESERVED),$(VARIANTS))
ifneq ($(CLASH),)
$(error variants/$(firstword $(CLASH)).tex is named after a make target; rename it)
endif

.PHONY: all resume variants $(VARIANTS) readme pdf png watch clean hooks notes setup \
        new-variant remove-variant classify

all: resume variants readme

resume: $(OUT)/resume.pdf $(OUT)/resume.png
variants: $(VARIANTS)
$(VARIANTS): %: $(OUT)/%.pdf $(OUT)/%.png

pdf: $(OUT)/resume.pdf
png: $(OUT)/resume.png

# Build one job: $(1) is the job name, $(2) the TeX to run before resume.tex.
# latexmk writes "Output written on build/<job>.pdf (N pages, ...)" to the log.
define build_pdf
	latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir=$(BUILD) \
	   -jobname=$(1) $(if $(2),-usepretex='$(2)') resume.tex
	@grep -q 'Output written on $(BUILD)/$(1).pdf (1 page,' $(BUILD)/$(1).log || \
	   { echo "error: $(1).pdf is not exactly one page" >&2; exit 1; }
	mkdir -p $(OUT)
	cp $(BUILD)/$(1).pdf $(OUT)/$(1).pdf
endef

$(OUT)/resume.pdf: $(SRC)
	$(call build_pdf,resume,)

$(OUT)/%.pdf: variants/%.tex $(SRC)
	$(call build_pdf,$*,\def\variant{$*})

# First page only, rendered with Ghostscript (bundled with MacTeX/TeX Live).
$(OUT)/%.png: $(OUT)/%.pdf
	gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=png16m -r$(DPI) \
	   -dTextAlphaBits=4 -dGraphicsAlphaBits=4 \
	   -dFirstPage=1 -dLastPage=1 -sOutputFile=$@ $<

# Rewrites README.md only when the gallery changes.
readme:
	scripts/readme-variants.sh README.md

watch:
	latexmk -pdf -pvc -interaction=nonstopmode -outdir=$(BUILD) \
	   $(if $(VARIANT),-jobname=$(VARIANT) -usepretex='\def\variant{$(VARIANT)}') resume.tex

clean:
	rm -rf $(BUILD)

setup: hooks notes

# The pre-commit hook, plus the "ours" merge driver that .gitattributes uses so
# template updates never overwrite your content files.
hooks:
	git config core.hooksPath .githooks
	git config merge.ours.driver true

# Your private, gitignored notes: facts, preferences and per-job notes.
notes:
	@if [ -d notes ]; then echo "notes/ already exists; leaving it alone."; \
	 else cp -R notes.example notes && rm -rf notes/jobs/_example && \
	      echo "Created notes/ from notes.example/."; fi

new-variant:
	@test -n "$(NAME)" || { echo "usage: make new-variant NAME=<name> [LABEL='Label']" >&2; exit 1; }
	scripts/new-variant.sh "$(NAME)" "$(LABEL)"

remove-variant:
	@test -n "$(NAME)" || { echo "usage: make remove-variant NAME=<name>" >&2; exit 1; }
	@scripts/remove-variant.sh "$(NAME)"

classify:
	@scripts/classify.py $(JOB)
