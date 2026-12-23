#!/bin/bash
set -euo pipefail

fasta="Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.dna.toplevel.fa"
old="$fasta"
r49="ensembl_release49/$fasta"
r50="ensembl_release50/$fasta"

for file in "$old" "$r49" "$r50"; do
    test -s "$file" || { echo "Missing or empty: $file" >&2; exit 1; }
done

by_name() {
    awk '
        /^>/ {
            if (name != "") print name "\t" seq
            name = $1
            seq = ""
            next
        }
        { seq = seq $0 }
        END { if (name != "") print name "\t" seq }
    ' "$1" | LC_ALL=C sort
}

if cmp -s <(by_name "$old") <(by_name "$r49"); then
    echo "Original and release 49: same named sequences"
else
    echo "Original and release 49: different sequences"
fi

if cmp -s <(by_name "$r49") <(by_name "$r50"); then
    echo "Release 49 and 50: same named sequences"
else
    echo "Release 49 and 50: different sequences"
fi
