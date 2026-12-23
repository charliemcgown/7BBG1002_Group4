# Environment setup files

This folder contains Conda exports for the RNA-seq and WGS workflows. The exports were made from the Linux environment used on the university HPC. They record software dependencies; they do not include input data, HPC modules, Singularity images, or all workflow configuration.

## Files

| Environment | Conda YAML | Linux explicit specification | Main use |
|---|---|---|---|
| `rnaseq_analysis` | `environment_rnaseq_analysis.yml` | `explicit-linux_rnaseq_analysis.txt` | STAR 2.5.2a and the R 3.6.1 analysis packages, including DESeq2 1.26.0 and fdrtool 1.2.15 |
| `WGS` | `environment_WGS.yml` | `explicit-linux_WGS.txt` | FastQC 0.10.1, BWA 0.7.12, GATK4 4.1.0.0, Delly 0.7.7, bcftools 1.9, and samtools 1.9 |
| `WGS-cutadapt` | `environment_WGS-cutadapt.yml` | `explicit-linux_WGS-cutadapt.txt` | Cutadapt 1.10 with Python 3.5.5, kept separate from the Python 3.6.9 WGS environment |

The explicit files contain package download URLs and build identifiers and are marked `linux-64`. Use them for recreating the corresponding Linux package set. The YAML files list package versions and channels and are easier to inspect, but Conda resolves their dependencies when creating an environment.

## Creating an environment

Run these commands in Linux on the same architecture as the exports (for example, the HPC or Ubuntu under WSL2). From the repository root, an explicit specification can be installed with:

```bash
conda create --name rnaseq_analysis --file scripts/environment_setup/explicit-linux_rnaseq_analysis.txt
conda create --name WGS --file scripts/environment_setup/explicit-linux_WGS.txt
conda create --name WGS-cutadapt --file scripts/environment_setup/explicit-linux_WGS-cutadapt.txt
```

To create from a YAML file instead, use `conda env create -f <file.yml>`. Each YAML currently has a `prefix:` entry pointing to the original HPC environment directory under `/scratch`. Remove or change that entry before using the YAML at a different location. The WGS scripts activate environments by path (`$project_dir/envs/WGS` and `$project_dir/envs/WGS-cutadapt`), so their `env_dir` settings must point to the locations where those environments are created. The RNA STAR scripts activate the named environment `rnaseq_analysis`.

These are Linux exports, not native Windows environment definitions. A Windows Conda solve can fail because packages such as BWA, bcftools, and Linux runtime libraries are unavailable for `win-64`. Use WSL2 Ubuntu for local Linux-compatible recreation. The explicit files are platform-specific and should not be used in native Windows Conda.

## Software provided outside these Conda environments

The RNA-seq scripts invoke the following tools through `singularity exec`, using `.sif` images under `$project_dir/containers/`: FastQC 0.11.5 (`fastqc_0.11.5.sif`), Cutadapt 2.3 (`cutadapt_2.3.sif`), FaQCs 2.08 (`faqcs_2.08.sif`), and HTSeq 0.9.1 (`htseq_0.9.1.sif`). These tools are intentionally absent from the Conda YAML and explicit exports because the workflow runs them inside Singularity containers. Samtools 1.23.1 is provided separately by an HPC module, so it is also absent from `environment_rnaseq_analysis.yml`.

The WGS workflow uses Picard 1.129 from a separately downloaded JAR and `svprops` built from source. These are not included in the WGS Conda exports. The WGS YAML records samtools 1.9; the WGS workflow README should be read alongside this file for the commands and execution details.

The Conda exports do not set project data paths or make the HPC workflow scripts directly runnable on a different machine. The figure-generation scripts use local R 4.6.1, separately from the RNA-seq analysis environment's R 3.6.1.