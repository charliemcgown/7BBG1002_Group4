# 7BBG1002_Group4

Applied Bioinformatics and Cloud Computing coursework. This repository contains an attempt to reproduce selected RNA-seq and whole-genome sequencing (WGS) analyses and figures from Pereira et al. (2021), [*Model-guided development of an evolutionarily stable yeast chassis*](https://doi.org/10.15252/msb.202110253), *Molecular Systems Biology* 17: e10253.

The RNA-seq and WGS processing workflows were run on the university HPC cluster with Slurm. The figure-generation scripts were run locally in R 4.6.1. The STRING network is also available as an interactive Shiny app.

## Project scope

The paper developed *Saccharomyces cerevisiae* CEN.PK113-7D chassis strains for dicarboxylic acid production, evolved them in the laboratory, and characterised the strains using genomics, transcriptomics, proteomics, and metabolomics. This coursework reproduces or approximates the RNA-seq and WGS parts:

- **RNA-seq:** quality control, read processing, alignment, gene counting, and differential expression across parental chassis and evolved-versus-parental comparisons.
- **WGS:** quality control, variant and structural-variant analysis, coding-variant annotation, lineage inference, and an EV4B-style mutation table.
- **Figures:** eight exported files based on the project results, including a TF–WGS network that connects RNA-seq and WGS results. The GO BP and network figures each have a compact report version and a broader version for appendix or interactive viewing.
- **Proteomics and metabolomics:** proteomics files were made available for download, but neither proteomics nor metabolomics were analysed in this project.

## Data

| Data | Source | Accession or range | Project use |
|---|---|---|---|
| RNA-seq | ArrayExpress | E-MTAB-9499; ERR4553381–ERR4553400 (20 single-end samples) | Gene counts and differential expression |
| WGS | ENA | PRJEB41109; 10 paired-end runs from ERR5533561 to ERR5533591 | SNV, indel, structural-variant, and coding-change analysis |
| Proteomics | PRIDE | PXD020611 | Not analysed |
| Extracellular metabolomics | MetaboLights | MTBLS2007 | Not analysed |
| Reference genome | Ensembl releases 49, 50 and 63 | *S. cerevisiae* CEN.PK113-7D, ASM26988v1 (GCA_000269885) | RNA-seq STAR initially used release 63 FASTA; HTSeq and WGS used release 49 annotations |

The paper cites the CEN.PK113-7D assembly described by Salazar et al. (2017), but does not name an Ensembl release. RNA-seq STAR indexing and alignment were first completed with the release 63 FASTA, downloaded from the Ensembl page that then presented the latest release. Release 49 was identified before HTSeq counting. The FASTA sequence comparison found release 63, 49 and 50 to contain the same 70 named sequences, so STAR was not rerun. The GTF comparison found release 63 differs from release 49, while release 49 and 50 have the same annotation records. HTSeq used the release 49 GTF; WGS used the release 49 FASTA, GTF and GFF3. Release 49 was selected for the later annotation steps because its December 2020 release date is close to the paper's July 2021 publication. The exact Ensembl release used by the paper's authors is not stated.

## Repository structure

```text
.
├── README.md
├── scripts/
│   ├── script_to_download_data/       # FASTQ and proteomics download scripts and URL lists
│   ├── RNA_analysis/                  # Slurm RNA-seq processing and DESeq2/fdrtool scripts
│   ├── WGS_analysis/                  # Slurm WGS processing and variant-analysis scripts
│   ├── scripts_to_create_figures/     # R/R Markdown figure scripts and the Shiny network app
│   └── environment_setup/             # Conda environment YAML and Linux explicit specifications
└── results/
    ├── RNA-seq/                       # Metadata, QC, alignment/count, and differential-expression results
    ├── WGS/                           # WGS QC, variant, annotation, and summary results
    └── figures/                       # Exported PDF and PNG figures
```

Large raw FASTQ and BAM files are not included in the repository. The download scripts save files to the directory from which their jobs are submitted. WGS analysis outputs and intermediate files are organised under `results/WGS/`.

## Workflows

Each analysis has its own README with the full steps, software versions, and settings:

| Workflow | Scripts | README |
|---|---|---|
| Data download | `scripts/script_to_download_data/` | [Data-download README](scripts/script_to_download_data/README.md) |
| Environment setup | `scripts/environment_setup/` | [Environment setup README](scripts/environment_setup/README.md) |
| RNA-seq | `scripts/RNA_analysis/` | [RNA-seq workflow README](scripts/RNA_analysis/README.md) |
| WGS | `scripts/WGS_analysis/` | [WGS workflow README](scripts/WGS_analysis/README.md) |
| Figure generation | `scripts/scripts_to_create_figures/` | [Figure-script README](scripts/scripts_to_create_figures/README.md) |
| Interactive network | `scripts/scripts_to_create_figures/network_Rshiny/` | [Shiny network README](scripts/scripts_to_create_figures/network_Rshiny/README.md) |

### RNA-seq

The workflow processes 20 samples. It runs FastQC on raw reads, trims adapters with Cutadapt, runs FastQC on trimmed reads, filters trimmed reads with FaQCs, aligns with STAR, counts reads with HTSeq, then performs DESeq2 differential-expression analysis and estimates FDR with `fdrtool`.

The six comparisons are Chassis_F, Chassis_Mz, and Chassis_Sz versus WT, and E_Chassis_F, E_Chassis_Mz, and E_Chassis_Sz versus their respective parents. `results/RNA-seq/` contains the input metadata, QC reports, STAR logs, HTSeq count files, and matching DESeq2 and fdrtool result tables. The FaQCs filtered FASTQ files were generated on the HPC; the local results copy contains FaQCs reports and statistics.

### WGS

The WGS workflow processes ten paired-end runs. It runs FastQC, Cutadapt, BWA-MEM, Picard, GATK4 HaplotypeCaller and joint genotyping, variant filtering, de novo comparison against ERR5533566, structural-variant analysis with Delly, and coding-variant annotation with `bcftools csq`. Additional steps use gene coverage and shared coding mutations to infer strain lineages and compare selected runs within lineages.

ENA provides generic sample names, so WGS run-to-strain assignments are inferred from engineered-gene coverage and mutations. These assignments have not been confirmed by the authors. The WGS README documents the run-level assignments and the full output directories.

## Figures

The figures are exported in `results/figures/`. The compact 13-TF network and 15-term GO BP plot are intended to be easier to read in the report. The full GO BP result is available for appendix viewing; the broader network is available for appendix viewing and through the interactive Shiny app.

| Figure file | Script | Purpose |
|---|---|---|
| `EV4B_recreated.png` | `WGS_recreate_EV4B.R` | EV4B-style table of coding mutations across five strains, including E_Chassis_z. |
| `Figure_EV4C_RNAseq_only.pdf` | `PCA.Rmd` | RNA-seq PCA. Axis percentages are calculated automatically from the variance explained by each principal component. |
| `Up_and_Downregulated_Genes_After_Evolution.pdf` | `Up and Downregulated Genes After Evolution.Rmd` | Up- and downregulated gene counts for the F, Mz, and Sz evolved-versus-parental comparisons. |
| `RNA-seq_only_pathway_plot.pdf` | `RNA_only_pathway.Rmd` | RNA-seq-only pathway view. |
| `FigureS4_RNA_only_GO_BP_15.pdf` | `RNA_only_GO_BP_15.Rmd` | Report-friendly GO BP view showing the 15 terms with the smallest minimum FDR across six query sets. |
| `FigureS4_RNA_only_GO_BP.pdf` | `RNA_only_GO_BP.Rmd` | GO BP view of the significant terms returned across the six RNA-seq query sets. |
| `Figure5_RNA_WGS_network_13.pdf` | `network_13.Rmd` | Report-friendly TF–WGS network approximation with up to 13 enriched TFs. |
| `Figure5_RNA_WGS_network_whole.pdf` | `network_whole_prepare Rshiny.Rmd` | Broader network using the eligible enriched TF set without a top-13 cap. |

All figures use project results. The protein layers of the paper's Fig. 3 and Appendix Fig. S4 are not reproduced because proteomics was not analysed.

## Figure methods and interpretation

- **PCA:** the script removes genes with zero counts in all samples, applies DESeq2 `vst` with `blind = TRUE`, and runs `prcomp()` on the transformed values. Axis percentages are calculated from the PCA eigenvalues; they are not manually selected.
- **Differential-expression summary and pathway plot:** the figure scripts use adjusted P < 0.05 and |log2 fold change| ≥ 1 for the relevant gene counts or significance marks.
- **GO BP:** g:Profiler is used because the paper's supplementary materials specify it for GO BP enrichment. The scripts make six up/downregulated query sets from evolved-versus-parental comparisons using `fdrtool_FDR < 0.1`, map CEN.PK IDs to SGD ORF IDs, and use a custom background of mapped genes with non-missing raw p-values. The plot uses `GeneRatio = intersection_size / term_size`.
- **TF enrichment:** the paper does not specify how its enriched TFs were identified. This project uses YEASTRACT direct TF–target associations and a hypergeometric test, with BH-adjusted FDR < 0.1 and positive overlap. Both network scripts use the YEASTRACT+ *S. cerevisiae* S288c regulation file dated 2026-10-28. Although a 2020 YEASTRACT+ update was published, no publicly downloadable 2020 or 2021 snapshot was located, so this is not a time-matched database snapshot of the 2021 paper. The top-13 script retains up to 13 unique TFs for a compact report figure; the whole-network script does not apply that cap.
- **STRING network:** the paper uses STRING to display known interaction evidence between enriched TFs and mutated genes in Fig. EV5. STRING is used here for network links and evidence channels, not for TF-binding-site enrichment. STRING GO and PPI enrichment address functional over-representation and interaction connectivity, respectively, rather than TF-target enrichment. The project queries yeast (taxon 4932) with a minimum score of 400, STRING's medium-confidence threshold.
- **Network software:** the paper does not specify the software used to draw the network. R was selected for the static network reconstruction and the interactive Shiny version.

The [interactive network](https://yanxinyang.shinyapps.io/network/) reads the broader network data prepared by `network_whole_prepare Rshiny.Rmd`. It supports filtering by strain, node type, STRING evidence, score range, and connection type, as well as gene search and node details.

## Reproducing the analysis

1. **Download the data** using the scripts in `scripts/script_to_download_data/`.
2. **RNA-seq:** submit the scripts in `scripts/RNA_analysis/` in the order listed in its README, then run `DESeq2_script.R` and `fdrtool_script.R`.
3. **WGS:** submit the scripts in `scripts/WGS_analysis/` in the order listed in its README.
4. **Figures:** knit or run the scripts in `scripts/scripts_to_create_figures/`. Check the input paths near the top of each script to confirm that they point to the expected files under `results/`.

Software is run from conda environments and Singularity containers, as listed in the RNA-seq and WGS workflow READMEs. Figure-generation scripts are run locally with R 4.6.1.

## Notes and limitations

- The RNA-seq differential-expression counts differ from those reported in the paper.
- The paper used DESeq2 1.12.0. The RNA-seq environment used DESeq2 1.26.0 with R 3.6.1 because that was compatible with the available environment. Figure scripts were run locally with R 4.6.1.
- WGS strain assignments are inferred, not author-confirmed. ERR5533591 remains unidentified in the WGS workflow notes.
- The WGS non-evolved reference is ERR5533566, identified in the analysis as the Producer_Fz passage-5 population. This follows the project's interpretation of the paper's design and is not confirmed by the authors.
- WGS runs include MiSeq and HiSeq 4000 data; the non-evolved reference is a HiSeq sample.
- Some amino-acid positions in the recreated EV4B table differ slightly from the paper. A difference in assembly or annotation may contribute.
- The TF-enrichment method is a project choice because the paper does not identify its TF enrichment procedure. The STRING network therefore approximates Fig. EV5.
- The Shiny app uses the full eligible enriched TF set; the static 13-TF network is the compact report version.

## Reference

Pereira F, Lopes H, Maia P, Meyer B, Nocon J, Jouhten P, Konstantinidis D, Kafkia E, Rocha M, Kötter P, Rocha I, Patil KR (2021). Model-guided development of an evolutionarily stable yeast chassis. *Molecular Systems Biology* 17: e10253. [https://doi.org/10.15252/msb.202110253](https://doi.org/10.15252/msb.202110253)
