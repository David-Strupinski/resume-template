#!/bin/sh
# Start a new variant: declare its toggle in toggles.tex and write
# variants/<name>.tex with the header that the README gallery and the job
# classifier read. Then wrap alternate bullets in src/*.tex with
# \iftoggle{<name>}{...}{...} and run make.
# Usage: scripts/new-variant.sh <name> [label]

set -e

name=$1
label=${2:-$1}

case $name in
    ''|*[!a-z]*)
        echo "new-variant: the name must be lowercase letters only (LaTeX toggle names)" >&2
        exit 1 ;;
    resume|all|variants|readme|pdf|png|watch|clean|hooks|notes|setup|classify)
        echo "new-variant: '$name' is a make target; pick another name" >&2
        exit 1 ;;
esac

file=variants/$name.tex
[ ! -e "$file" ] || { echo "new-variant: $file already exists" >&2; exit 1; }

grep -q "\\\\newtoggle{$name}" toggles.tex ||
    printf '\\newtoggle{%s} %% %s\n' "$name" "$label" >> toggles.tex

cat > "$file" <<VARIANT
% Variant: $label
% Use for: $label roles
% Keywords: 
% Built to output/$name.pdf and output/$name.png by make.
\\toggletrue{$name}
VARIANT

printf 'Created %s and added \\newtoggle{%s} to toggles.tex.\n' "$file" "$name"
echo "Next: fill in the Use for and Keywords lines, wrap alternates in src/*.tex with"
printf '  \\iftoggle{%s}{<variant text>}{<default text>}\n' "$name"
echo "then run: make $name"
