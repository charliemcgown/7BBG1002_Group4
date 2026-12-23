# Results

This folder contains the derived RNA-seq and WGS analysis results and the exported figures for the 7BBG1002 Group 4 coursework project.

## Subfolders

| Folder | Contents | Guide |
|---|---|---|
| `RNA-seq/` | E-MTAB-9499 metadata, read QC reports, STAR index and logs, HTSeq counts, and six DESeq2/fdrtool result tables. | [README](RNA-seq/README.md) |
| `WGS/` | WGS sample sheets, read QC, de novo variant results, VCF/GVCF, structural-variant outputs, gene-coverage checks, and annotated summaries. | See the [WGS workflow README](../scripts/WGS_analysis/README.md). |
| `figures/` | Eight exported PDF and PNG figures, including report-friendly and broader GO BP/network versions. | [README](figures/README.md) |

Large raw FASTQ and BAM files are not included in the repository. The repository stores the QC summaries, count tables, variant-related outputs, and figure exports used to document the analyses.
