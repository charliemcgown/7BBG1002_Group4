# RNA-seq Results

This README describes the contents of `7BBG1002_Group4/results/RNA-seq`. The folder stores sample metadata, quality-control reports, alignment/count outputs, and the differential-expression tables used by downstream figures and enrichment analyses.

## Main files

| File | Contents |
| --- | --- |
| `E-MTAB-9499.idf.txt` | MAGE-TAB investigation description file for the RNA-seq study, including the investigation title, experimental design and factors. |
| `E-MTAB-9499.sdrf.txt` | MAGE-TAB sample and data relationship file. It records sample characteristics, replicate information, assay/run accessions, and FASTQ locations. |
| `sample_sheet.csv` | Sample metadata for 20 RNA-seq samples, including run accession, sample name, strain, and replicate. `PCA.Rmd` reads this file. |
| `overrepresented_sequences.csv` | Overrepresented sequence records collected from the read quality-control results, including sequence, count/fraction, and the reported match. |

## Result folders

| Folder | Contents and role |
| --- | --- |
| `faqcs_results/` | FAQCS quality-control reports and statistics for the sequencing runs, plus the report-download script. |
| `fastqc_results/` | FastQC HTML reports and ZIP data for the original reads. |
| `fastqc_trimmed_results/` | FastQC reports for reads after trimming. Compare these with `fastqc_results/` to inspect the effect of trimming. |
| `star_index/` | STAR reference-genome index files used for read alignment. |
| `star_results/` | Per-run STAR logs and splice-junction tables. `Log.final.out` contains the main alignment summary for each run. |
| `htseq_results/` | Per-run `counts.txt` gene-count files generated after alignment. These are the count inputs for the DESeq2 analysis. |
| `deseq2_results/` | Six DESeq2 result tables: three chassis-versus-WT comparisons and three evolved-versus-parental comparisons. Columns include `log2FoldChange`, `pvalue`, and adjusted `padj`. |
| `fdrtool_results/` | Matching result tables with the additional `fdrtool_FDR` and `significant_FDR_lt_0.1` fields used by downstream enrichment/network workflows. |
| `job_files/` | Shell scripts and scheduler `.out`/`.err` logs for FastQC, trimming, FAQCS, STAR indexing/alignment, samtools, and HTSeq steps. These help track how the computational outputs were produced. |

## Differential-expression comparisons

The result tables cover these six comparisons:

- `Chassis_F_vs_WT`, `Chassis_Mz_vs_WT`, and `Chassis_Sz_vs_WT`
- `E_Chassis_F_vs_parent`, `E_Chassis_Mz_vs_parent`, and `E_Chassis_Sz_vs_parent`

The DESeq2 tables contain the standard test results and Benjamini–Hochberg adjusted p-values. The corresponding `fdrtool_results` tables retain those columns and add the `fdrtool` FDR estimate and a Boolean flag for `FDR < 0.1`.

## Typical analysis flow

1. The E-MTAB-9499 IDF/SDRF files are retained as study metadata references; no current project script reads them directly. `PCA.Rmd` reads `sample_sheet.csv`, while `DESeq2_script.R` defines sample accessions and groups in the script.
2. Review the QC outputs stored in `fastqc_results/`, `fastqc_trimmed_results/`, and `faqcs_results/`.
3. Align reads using the STAR reference in `star_index/`; inspect per-run alignment summaries in `star_results/`.
4. Use the alignments to produce gene counts in `htseq_results/`.
5. Run DESeq2 to create the six comparison tables in `deseq2_results/`, then calculate `fdrtool` FDR values for the corresponding tables in `fdrtool_results/`.

The generated figure scripts read these result tables for RNA-seq PCA, differential-expression summaries, pathway/GO analyses, and TF-network workflows. The detailed figure-generation notes are in `scripts/scripts_to_create_figures/README.md`.
