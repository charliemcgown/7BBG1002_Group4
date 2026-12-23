# STAR Genome Index

This folder contains the STAR reference-genome index used to align the RNA-seq reads. It is an index built from the reference genome, not a collection of sample reads or alignment results.

## Files

The index files include `Genome`, `SA`, `SAindex`, `chrLength.txt`, `chrName.txt`, `chrNameLength.txt`, `chrStart.txt`, and `genomeParameters.txt`. STAR reads these files during alignment.

The index was generated from the unmasked CEN.PK113-7D reference FASTA from Ensembl release 49. The matching release 49 GTF was used for HTSeq counting. The STAR version and index-generation script are listed in `scripts/RNA_analysis/README.md`.
