# Scripts

This folder contains the download, RNA-seq, WGS, and figure-generation scripts for the 7BBG1002 Group 4 coursework project.

## Subfolders

| Folder | Purpose | Workflow guide |
|---|---|---|
| `script_to_download_data/` | Slurm scripts and URL lists for downloading RNA-seq FASTQ, WGS FASTQ, and proteomics files. | [README](script_to_download_data/README.md) |
| `environment_setup/` | Conda environment YAML files and Linux explicit specifications. | [README](environment_setup/README.md) |
| `RNA_analysis/` | RNA-seq QC, trimming, FaQCs filtering, STAR alignment, HTSeq counting, DESeq2, and fdrtool scripts. | [README](RNA_analysis/README.md) |
| `WGS_analysis/` | WGS QC, trimming, BWA/Picard/GATK variant analysis, structural-variant analysis, and annotation scripts. | [README](WGS_analysis/README.md) |
| `scripts_to_create_figures/` | R and R Markdown scripts for RNA-seq, WGS, GO BP, pathway, and TF-network figures. | [README](scripts_to_create_figures/README.md) |
| `scripts_to_create_figures/network_Rshiny/` | Shiny app for interactively exploring the broader TF–WGS STRING network. | [README](scripts_to_create_figures/network_Rshiny/README.md) |

## Running the workflows

RNA-seq and WGS processing scripts are submitted to the university HPC with Slurm. Follow the steps and software environments in each workflow README. The data-download scripts should be submitted from the directory containing their URL lists; downloaded files are written relative to the submission directory.

Figure-generation scripts use the outputs under `../results/`. They were run locally with R 4.6.1. Check the input paths near the top of each R or R Markdown script before running it. The network Shiny app uses `TF_network_data.rds`, prepared by `network_whole_prepare Rshiny.Rmd`.
