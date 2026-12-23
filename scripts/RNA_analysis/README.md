# RNA-seq analysis workflow

The scripts in the `RNA_analysis` folder are mainly used to attempt to reproduce the RNA-seq workflow described in Pereira et al. (2021), *Model-guided development of an evolutionarily stable yeast chassis*.

The E-MTAB-9499 SDRF records 20 *Saccharomyces cerevisiae* samples (ERR4553381–ERR4553400). The analysis compares WT with three parental chassis strains (Chassis_F, Chassis_Mz and Chassis_Sz), and each evolved strain with its corresponding parent (E_Chassis_F, E_Chassis_Mz and E_Chassis_Sz).

## Workflow

The steps follow the order used in the project:

1. FastQC on raw reads
2. Cutadapt adapter trimming
3. FastQC on trimmed reads
4. FaQCs read filtering
5. STAR genome index generation
6. STAR alignment
7. HTSeq gene counting
8. DESeq2 differential-expression analysis
9. fdrtool FDR calculation

The samtools sorting and indexing step was run after the existing HTSeq counts had been checked. HTSeq was not rerun using the sorted BAM. `Aligned.out.bam` is STAR's output; `Aligned.sorted.bam` is a coordinate-sorted copy; `.bai` is an index, not a BAM backup.

## Scripts

| Script | Purpose |
| --- | --- |
| `fastqc.sh` | Runs FastQC 0.11.5 on raw FASTQ files in `fastq_data/`; reports go to `fastqc_results/`. |
| `cutadapt.sh` | Uses Cutadapt 2.3 with adapter `AGATCGGAAGAGCACACGTCTGAACTCCAGTCA`; `AGATCGGAAGAGC` is the shared core, and NEBNext uses the same adapter architecture. Trimmed reads and logs go to `cutadapt_results/`. |
| `fastqc_trimmed.sh` | Runs FastQC 0.11.5 on Cutadapt output; reports go to `fastqc_trimmed_results/`. |
| `faqcs.sh` | Filters trimmed reads with FaQCs 2.08 using `-q 20 --min_L 30 -n 3`. STAR uses the resulting unpaired trimmed reads. |
| `star_index.sh` | The current script builds the STAR 2.5.2a index from the release 49 FASTA in `star_index/`. The original index was built from release 63 before release 49 was identified; the two FASTA sequences were later checked as identical, so the original index was retained. |
| `star_align.sh` | Uses STAR 2.5.2a to align FaQCs unpaired reads and writes an unsorted `Aligned.out.bam` for each sample under `star_results/`. |
| `htseq.sh` | Runs HTSeq 0.9.1 on STAR BAM files with the release 49 GTF. It uses reverse-stranded counting, exon features, `gene_id`, union mode and minimum alignment quality 10; counts go to `htseq_results/`. |
| `samtools.sh` | Uses samtools 1.23.1 to sort each STAR BAM to `Aligned.sorted.bam` and index it. The original BAM remains unchanged. |
| `DESeq2_script.R` | Uses DESeq2 1.26.0 to read the 20 HTSeq count files, remove summary rows and genes with zero total counts, fit design `~ group`, and write six contrasts under `deseq2_results/`. It calls `results(..., alpha = 0.1)`. |
| `fdrtool_script.R` | Applies fdrtool 1.2.15 to raw DESeq2 p-values, adds FDR values and flags FDR < 0.1, then writes updated tables under `fdrtool_results/`. |

The six contrasts are Chassis_F, Chassis_Mz and Chassis_Sz versus WT, and E_Chassis_F, E_Chassis_Mz and E_Chassis_Sz versus their respective parental chassis.


## Reference and software

The workflow order is STAR index generation, STAR alignment, then HTSeq counting. STAR was initially indexed and run with the release 63 FASTA, downloaded directly from the Ensembl page that then presented the latest release. After STAR alignment was complete and before HTSeq counting, release 49 was identified. The release 63, 49 and 50 FASTA files were compared by named sequence and contained the same 70 sequences, so the index and alignments were not regenerated. The current `star_index.sh` points to the equivalent release 49 FASTA. A separate GTF-record comparison found release 63 differs from release 49, while release 49 and 50 contain the same annotation records. HTSeq was run with the release 49 GTF. Release 49 was selected for the annotation steps because it was released in December 2020, close to the paper's July 2021 publication. The paper names the CEN.PK113-7D assembly but does not state an Ensembl release, so the authors' exact release remains unknown.

| Tool | Version | Execution |
| --- | --- | --- |
| FastQC | 0.11.5 | Singularity |
| Cutadapt | 2.3 | Singularity |
| FaQCs | 2.08 | Singularity |
| STAR | 2.5.2a | Conda environment `rnaseq_analysis` |
| HTSeq | 0.9.1 | Singularity |
| samtools | 1.23.1 | HPC module |
| R | 3.6.1 | Conda environment `rnaseq_analysis` |
| DESeq2 | 1.26.0 | Conda environment `rnaseq_analysis` (R 3.6.1) |
| fdrtool | 1.2.15 | Conda environment `rnaseq_analysis` (R 3.6.1) |

The paper reports DESeq2 1.12.0, which was incompatible with the project's R 3.6.1 environment. The project therefore used DESeq2 1.26.0 and retained R 3.6.1. Conda precompiled packages for `matrixStats` (a DESeq2 dependency) and `fdrtool` produced build-version warnings indicating they were built under R 3.6.3. These were warnings only and did not affect the analysis; the active R runtime remained R 3.6.1.
## Running on the HPC

Submit the Slurm scripts in workflow order. Wait for each job to finish and check its outputs before starting the next step. After HTSeq has produced the count files, run `DESeq2_script.R`, followed by `fdrtool_script.R`.

Before submitting scripts that call `conda run`, load the Conda module provided by the HPC; otherwise, the job may fail with `No module named 'conda'`. Before submitting `samtools.sh`, load the samtools module in the submitting shell with `module load samtools/1.23.1`.

## Main output directories

The scripts write their results to these directories:

- `fastqc_results/` and `fastqc_trimmed_results/` — FastQC reports
- `cutadapt_results/` — trimmed FASTQ files and Cutadapt logs
- `faqcs_results/` — filtered reads, including the unpaired FASTQ files used by STAR
- `star_index/` — STAR genome index
- `star_results/` — per-sample STAR BAM files
- `htseq_results/` — per-sample gene counts
- `deseq2_results/` — six DESeq2 result tables
- `fdrtool_results/` — tables with fdrtool FDR values
- `job_files/` — Slurm output and error logs

## References

- Pereira et al. (2021), [Model-guided development of an evolutionarily stable yeast chassis](https://doi.org/10.15252/msb.202110253).
- Ensembl, [Masking the repeats](https://www.ensembl.org/info/genome/genebuild/assembly_repeats.html).
- Illumina, [Adapter trimming reference](https://knowledge.illumina.com/library-preparation/general/library-preparation-general-reference_material-list/000001314).










