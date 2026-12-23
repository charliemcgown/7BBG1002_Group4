# STAR Genome Index

This folder contains the STAR reference-genome index used to align the RNA-seq reads. It is an index built from the reference genome, not a collection of sample reads or alignment results.

## Files

The index files include `Genome`, `SA`, `SAindex`, `chrLength.txt`, `chrName.txt`, `chrNameLength.txt`, `chrStart.txt`, and `genomeParameters.txt`. STAR reads these files during alignment.

The STAR index was originally generated from the unmasked CEN.PK113-7D FASTA from Ensembl release 63, before release 49 was identified. The release 63, 49 and 50 FASTA files were compared by named sequence and contain the same 70 sequences, so the existing index was retained and STAR was not rerun. The current `star_index.sh` points to the equivalent release 49 FASTA. HTSeq uses the release 49 GTF. See `scripts/RNA_analysis/README.md` for the workflow order and version-selection rationale.
