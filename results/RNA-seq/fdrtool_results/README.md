# fdrtool Results

This folder contains the six DESeq2 result tables with fdrtool false-discovery-rate estimates added.

## Tables

The filenames match the comparisons in `deseq2_results/`: three chassis-versus-WT comparisons and three evolved-versus-parental comparisons.

## Added fields

Each table retains the DESeq2 columns and adds:

- `fdrtool_FDR` — the fdrtool estimate for the false discovery rate.
- `significant_FDR_lt_0.1` — a logical flag indicating whether the estimate is below 0.1.

These files are used by downstream enrichment and TF-network scripts where the DEG query sets are selected with `fdrtool_FDR < 0.1`. The workflow used fdrtool 1.2.15 in the RNA-analysis environment with R 3.6.1.
