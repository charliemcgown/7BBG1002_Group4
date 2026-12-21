# 7BBG1002_Group4
Applied Bioinformatics and Cloud Computing coursework.

This repository holds the scripts, results and figures from our attempt to reproduce the RNA-seq and whole-genome-sequencing (WGS) analyses of Pereira et al. (2021), [Model-guided development of an evolutionarily stable yeast chassis](https://doi.org/10.15252/msb.202110253), *Molecular Systems Biology* 17: e10253. All analysis was run on the university HPC cluster with Slurm.

## What the project does

The paper builds *Saccharomyces cerevisiae* (CEN.PK113-7D) chassis strains for dicarboxylic acid production, evolves them in the laboratory, and characterises the evolved strains with genomics, transcriptomics, proteomics and metabolomics. We reproduced the genomics and transcriptomics parts from the raw public data:

- **RNA-seq:** reads to gene counts and differential expression, comparing each evolved strain with its parent.
- **WGS:** reads to variant calls in the evolved strains, a structural-variant check, annotation of coding changes and a comparison with the paper's mutation table (Fig EV4B).
- **Figures:** six figures recreated from our own results, including one that links the RNA-seq and WGS results.

The proteomics and metabolomics data were not analysed.

## Data

| Data | Source | Accession | Used for |
|---|---|---|---|
| RNA-seq | ArrayExpress | E-MTAB-9499 (ERR4553381–ERR4553400, 20 samples) | Differential expression |
| WGS | ENA | PRJEB41109 (ERR5533561–ERR5533591, 10 runs) | Variant and SV calling |
| Proteomics | PRIDE | PXD020611 | Downloaded only |
| Extracellular metabolomics | MetaboLights | MTBLS2007 | Not analysed |
| Reference genome | Ensembl release 49 | *S. cerevisiae* CEN.PK113-7D, ASM26988v1 (GCA_000269885) | Alignment and annotation |

The paper cites the CEN.PK113-7D assembly of Salazar et al. (2017) but does not name an Ensembl release. Release 49 was chosen for both analyses, and it is not confirmed that the two assemblies are the same.

## Repository structure

```
.
├── README.md
├── scripts/
│   ├── script_to_download_data/    Slurm scripts and URL lists for downloading the data
│   ├── RNA_analysis/               RNA-seq scripts and README
│   ├── WGS_analysis/               WGS scripts and README
│   └── scripts_to_create_figures/  R and R Markdown scripts for the figures
└── results/
    ├── RNA-seq/                    QC reports, STAR index and logs, HTSeq counts, DESeq2 and fdrtool tables, job logs
    ├── WGS/                        QC reports, variant files, SV results, annotation tables, gene coverage, job logs
    └── figures/                    The recreated figures
```

Large raw files (FASTQ, BAM) are not in the repository. They are downloaded by the scripts in `scripts/script_to_download_data/`.

## Workflows

Each analysis has its own README with the full steps, software versions and settings:

| Analysis | Folder | README |
|---|---|---|
| RNA-seq | `scripts/RNA_analysis/` | [README](scripts/RNA_analysis/README.md) |
| WGS | `scripts/WGS_analysis/` | [README](scripts/WGS_analysis/README_WGS.md) |

**RNA-seq:** FastQC, Cutadapt, FaQCs, STAR alignment, HTSeq counts, DESeq2 and fdrtool. The comparisons are WT against each parental chassis strain (Chassis_F, Chassis_Mz, Chassis_Sz), and each evolved strain against its parent.

**WGS:** FastQC, Cutadapt, BWA-MEM, Picard, GATK4 HaplotypeCaller and joint genotyping, variant filtering, de novo variants against the non-evolved reference strain (ERR5533566), Delly structural variants, and annotation with `bcftools csq`. We also used read depth over the engineered genes to infer which strain each run is, because ENA gives only generic sample names.

## Reproducing the analysis

1. **Download the data** with the scripts in `scripts/script_to_download_data/`.
2. **RNA-seq:** submit the scripts in `scripts/RNA_analysis/` in the order given in its README, then run `DESeq2_script.R` and `fdrtool_script.R`.
3. **WGS:** submit the scripts in `scripts/WGS_analysis/` in the order given in its README.
4. **Figures:** knit or run the scripts in `scripts/scripts_to_create_figures/`. They read the DESeq2, fdrtool and WGS tables from `results/`, so check the input paths at the top of each script match where your files are.

Software is run from conda environments and Singularity containers, as listed in the two workflow READMEs.

## Figures

The figures are in `results/figures/`.

| Figure file | Script | Finding from paper it tries to recreate |
|---|---|---|
| `EV4B_recreated.png` | `WGS_recreate_EV4B.R` | Fig EV4B, coding mutations in the evolved strains |
| `Figure_EV4C_RNAseq_only.pdf` | `PCA.Rmd` | Fig EV4C, transcriptomics PCA |
| `Up_and_Downregulated_Genes_After_Evolution.pdf` | `Up and Downregulated Genes After Evolution.Rmd` | Gene counts in the Results text (the paper has no figure for them) |
| `RNA-seq_only_pathway_plot.pdf` | `RNA_only_pathway.Rmd` | Fig 3, RNA layer only |
| `FigureS4_RNA_only_GO_BP.pdf` | `RNA_only_GO_BP.Rmd` | Appendix Fig S4, GO enrichment (RNA only) |
| `Figure5_RNA_WGS_network_approximation.pdf` | `TF.Rmd` | Fig EV5, TF and mutated-gene network |

All figures use our own results. The protein layers of Fig 3 and Appendix Fig S4 are not reproduced because the proteomics data were not analysed.

## Methods used for the figures

- **PCA:** DESeq2 variance-stabilising transformation (`vst`, blind) of the counts.
- **Gene counts and pathway plot:** DESeq2, adjusted P < 0.05 and |log2 fold change| ≥ 1.
- **GO enrichment:** differentially expressed genes (fdrtool FDR < 0.1), split into up- and down-regulated, tested for GO biological process enrichment with g:Profiler (`gprofiler2`), FDR-adjusted P < 0.05, with the tested genes as the background.
- **TF enrichment:** hypergeometric test of differentially expressed genes (fdrtool FDR < 0.1) against YEASTRACT TF-target associations, Benjamini-Hochberg FDR < 0.1, showing up to 13 TFs. The paper does not state how its enriched TFs were found, so this step is our own choice.
- **Network:** STRING interactions between the enriched TFs and the genes with WGS mutations, yeast (species 4932), minimum score 400.

## Notes and limitations

- Strain assignments for the WGS runs are inferred from gene coverage and shared mutations, not from author metadata. One run (ERR5533591) is not identified.
- The non-evolved reference for the WGS comparison (ERR5533566, the Producer_Fz population at passage 5) follows the paper's methods but is not confirmed by the authors.
- The WGS runs come from two sequencing platforms (MiSeq and HiSeq 4000), and the reference is a HiSeq sample.
- Some amino acid positions in the recreated Fig EV4B differ from the paper by a few residues. This fits a possible difference between the paper's assembly and annotation and ours.
- The numbers of differentially expressed genes differ from those reported in the paper.
- The paper used DESeq2 1.12.0, which was incompatible with our R 3.6.1 environment, so we used DESeq2 1.26.0.
- Parts of the network figure, such as the TF enrichment, are our own approach, so it approximates the paper's Fig EV5.

## Reference

Pereira F, Lopes H, Maia P, Meyer B, Nocon J, Jouhten P, Konstantinidis D, Kafkia E, Rocha M, Kötter P, Rocha I, Patil KR (2021). Model-guided development of an evolutionarily stable yeast chassis. *Molecular Systems Biology* 17: e10253. https://doi.org/10.15252/msb.202110253
