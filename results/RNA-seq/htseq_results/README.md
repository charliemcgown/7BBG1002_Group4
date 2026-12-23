# HTSeq Gene Counts

This folder contains one `counts.txt` file for each of the 20 RNA-seq run accessions (`ERR4553381`–`ERR4553400`). Each file contains per-gene read counts from the corresponding aligned sample and is an input to the DESeq2 analysis.

HTSeq 0.9.1 was run with the matching Ensembl release 49 GTF, counting reverse-stranded reads over exon features using the `gene_id` attribute, union mode, and minimum alignment quality 10. The `__no_feature` and other HTSeq summary rows are bookkeeping totals rather than genes; the DESeq2 script removes those summary rows before analysis.

See `scripts/RNA_analysis/README.md` for the command script and the full workflow context.
