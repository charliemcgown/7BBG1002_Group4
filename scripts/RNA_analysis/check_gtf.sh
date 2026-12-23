#!/bin/bash
set -euo pipefail

gtf63="Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.63.gtf"
gtf49="ensembl_release49/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.49.gtf"
gtf50="ensembl_release50/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.50.gtf"

records_hash() {
    grep -v '^#' "$1" | LC_ALL=C sort | sha256sum | cut -d ' ' -f1
}

compare() {
    if [ "$(records_hash "$1")" = "$(records_hash "$2")" ]; then
        echo "$3: same annotation records"
    else
        echo "$3: different annotation records"
    fi
}

compare "$gtf63" "$gtf49" "Release 63 vs 49"
compare "$gtf63" "$gtf50" "Release 63 vs 50"
compare "$gtf49" "$gtf50" "Release 49 vs 50"
