# STAR Alignment Results

This folder stores per-run STAR alignment logs and splice-junction tables for the RNA-seq samples.

## Files in each run folder

- `Log.final.out` contains the final alignment summary, including read mapping statistics.
- `Log.out` and `Log.progress.out` record STAR's run and progress messages.
- `SJ.out.tab` contains splice-junction output from STAR.

The folders are named with the run accessions `ERR4553381`–`ERR4553400`. Use `Log.final.out` when checking alignment rates across samples. These logs are not gene-count tables; HTSeq count files are stored in `htseq_results/`.
