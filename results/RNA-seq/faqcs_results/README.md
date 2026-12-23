# FaQCs Results

This folder contains quality-control reports and statistics for the 20 RNA-seq runs, with one subfolder per run accession (`ERR4553381`–`ERR4553400`).

## Files

Each run folder contains a `_qc_report.pdf` and a `.stats.txt` file. The PDF provides a readable report; the text file provides the corresponding summary statistics. `download_faqcs_reports.sh` is the script used to download the reports.

FaQCs was run on trimmed reads in the RNA-seq workflow. It writes the filtered `ERR*.unpaired.trimmed.fastq` files on the HPC under `/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/faqcs_results/ERR*/`. This local results copy contains the reports and statistics listed above, not those filtered read files.
