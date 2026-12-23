# FastQC Results: Original Reads

This folder contains FastQC output for the original, untrimmed RNA-seq reads. It includes one HTML report and one ZIP data archive for each run accession from `ERR4553381` to `ERR4553400`.

Open an `*_fastqc.html` file in a web browser to review the per-sample QC modules. The matching ZIP archive contains the underlying FastQC data and summary. Compare these reports with `fastqc_trimmed_results/` to inspect read quality after adapter trimming.

FastQC 0.11.5 was used in the RNA-seq workflow; see `scripts/RNA_analysis/README.md` for the script and execution details.
