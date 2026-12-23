#!/bin/sh
# Remove a variant: delete variants/<name>.tex and its built outputs, and drop
# its \newtoggle line from toggles.tex once nothing in src/ uses it.
# Usage: scripts/remove-variant.sh <name>

set -e

name=$1
case $name in
    ''|*[!a-z]*)
        echo "usage: make remove-variant NAME=<name>" >&2
        exit 1 ;;
esac

removed=
if [ -e "variants/$name.tex" ]; then
    git rm -q "variants/$name.tex" 2>/dev/null || rm "variants/$name.tex"
    removed="variants/$name.tex"
fi
rm -f "output/$name.pdf" "output/$name.png"

# src/ still refers to the toggle: keep it declared so the build keeps working.
uses=$(grep -rln "togl *{$name}\|toggle{$name}" src/ 2>/dev/null || true)
if [ -n "$uses" ]; then
    echo "Removed ${removed:-nothing}. These files still use the $name toggle:"
    printf '  %s\n' $uses
    echo "Delete the $name branches there (keep the default text), then run this again"
    printf 'to drop \\newtoggle{%s} from toggles.tex.\n' "$name"
    exit 0
fi

if grep -q "\\\\newtoggle{$name}" toggles.tex; then
    sed "/\\\\newtoggle{$name}/d" toggles.tex > toggles.tex.new && mv toggles.tex.new toggles.tex
    printf 'Removed %s and \\newtoggle{%s} from toggles.tex.\n' "${removed:-the variant file (already gone)}" "$name"
else
    echo "Removed ${removed:-nothing}; toggles.tex had no $name toggle."
fi
