# DESeq2 Results

This folder contains six differential-expression result tables generated from the HTSeq gene counts.

## Comparisons

- `Chassis_F_vs_WT.csv`, `Chassis_Mz_vs_WT.csv`, and `Chassis_Sz_vs_WT.csv` compare the three parental chassis strains with WT.
- `E_Chassis_F_vs_parent.csv`, `E_Chassis_Mz_vs_parent.csv`, and `E_Chassis_Sz_vs_parent.csv` compare each evolved strain with its corresponding parental strain.

## Columns and use

The tables include `gene_id`, `baseMean`, `log2FoldChange`, `lfcSE`, `stat`, `pvalue`, and `padj`. `padj` is the adjusted p-value used for significance filtering. The matching `fdrtool_results/` tables retain these columns and add `fdrtool_FDR` and `significant_FDR_lt_0.1` for downstream workflows.

The analysis used DESeq2 1.26.0 in the `rnaseq_analysis` environment with R 3.6.1. The scripts and comparison setup are described in `scripts/RNA_analysis/README.md`.
