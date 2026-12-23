# RNA-seq Job Files

This folder contains the shell scripts submitted for the RNA-seq processing steps and their scheduler output and error logs.

## Scripts

| Script | Purpose |
| --- | --- |
| `fastqc.sh` | Runs FastQC on the original reads. |
| `cutadapt.sh` | Trims adapter sequences from the reads. |
| `fastqc_trimmed.sh` | Runs FastQC on the trimmed reads. |
| `faqcs.sh` | Filters the trimmed reads with FaQCs. |
| `star_index.sh` | Builds the STAR genome index. |
| `star_align.sh` | Aligns the reads with STAR. |
| `htseq.sh` | Counts reads by gene with HTSeq. |
| `samtools.sh` | Sorts and indexes STAR BAM files. |

The `.out` and `.err` files record standard output and errors from submitted scheduler jobs. The standalone `Log.out` is a STAR-generated run log; it records the STAR version and parameters, and is distinct from the scheduler logs. Its filename does not identify a sample.

## Run order

The analysis workflow is FastQC on raw reads, Cutadapt, FastQC on trimmed reads, FaQCs filtering, STAR index/alignment, HTSeq counting, DESeq2, and then fdrtool. The samtools sorting and indexing step was performed after the existing HTSeq counts had been checked; HTSeq was not rerun on the sorted BAM files.

Tool versions and command details are documented in `scripts/RNA_analysis/README.md`.
