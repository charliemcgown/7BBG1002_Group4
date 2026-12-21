# WGS analysis workflow

The scripts in the `WGS_scripts` folder are used to attempt to reproduce the whole-genome-sequencing workflow described in Pereira et al. (2021), [Model-guided development of an evolutionarily stable yeast chassis](https://doi.org/10.15252/msb.202110253).

The ENA project PRJEB41109 holds 10 paired-end whole-genome runs of *Saccharomyces cerevisiae* (ERR5533561–ERR5533591): five sequenced on an Illumina MiSeq (ERR5533561–565) and five on an Illumina HiSeq 4000 (ERR5533566, 581, 583, 584, 591). ENA gives only generic sample names (`chassis1` to `chassis10`), so the strain behind each run was inferred. Read depth over the engineered target genes (SER3, SER33, ZWF1, FUM1, SDH3, MAE1, MDH1, MDH2) identifies the lineage of each run, and matching homozygous coding mutations to the paper's Fig EV4B identifies the evolved strain. These assignments are not confirmed by the authors.

| Run | Platform | Lineage (from gene coverage) | Probable paper strain (from mutations) |
|---|---|---|---|
| ERR5533561 | MiSeq | Chassis_z | E_Chassis_z |
| ERR5533562 | MiSeq | Fz | E_Producer_Fz (hypermutator), probable |
| ERR5533563 | MiSeq | Fz | E_Producer_FzG |
| ERR5533564, ERR5533565 | MiSeq | Sz | E_Producer_Sz (two isolates) |
| ERR5533566 | HiSeq 4000 | Fz | Producer_Fz, 5th-passage population, used as the non-evolved reference |
| ERR5533581, ERR5533583 | HiSeq 4000 | F | E_Producer_F (two isolates) |
| ERR5533584 | HiSeq 4000 | Mz | E_Producer_Mz |
| ERR5533591 | HiSeq 4000 | Fz | Not identified |

Every evolved run is compared with the single non-evolved reference `ERR5533566`, as in the paper's design: de novo variants are variants "occurring only in independent evolved isolates and not in the non-evolved reference engineered strain".

## Workflow

The steps follow the order used in the project:

1. FastQC on raw reads
2. Cutadapt adapter and quality trimming
3. FastQC on trimmed reads
4. Reference indexing (samtools, BWA, Picard)
5. BWA-MEM alignment and Picard BAM processing
6. GATK HaplotypeCaller (GVCF mode)
7. Joint genotyping
8. Variant filtering
9. De novo variants against the reference strain (bcftools)
10. Structural variants (Delly, svprops)
11. Direct SV comparison with the reference strain (bcftools)
12. Lineage check by gene coverage
13. Gene-region filter and annotation of the de novo lists
14. Within-lineage pair comparison (extra check, not in the paper)
15. Annotation of the pair lists
16. Summary tables and recreation of Fig EV4B

Steps 12 to 15 and the `mutation_summary_wgs.sh` and `EV4B_table.R` scripts are additions used to interpret the results. They are not described in the paper's methods.

## Scripts

| Script | Purpose |
|---|---|
| `fastqc_wgs.sh` | Runs FastQC 0.10.1 on the 20 raw FASTQ files; reports go to `fastqc_results/`. |
| `cutadapt_wgs.sh` | Runs Cutadapt 1.10 with adapter `AGATCGGAAGAGC` on both reads (`-a`, `-A`), quality cut-off `-q 30,30` and minimum length `-m 31`. Trimmed reads and logs go to `trimmed/`. |
| `fastqc_trimmed_wgs.sh` | Runs FastQC on the trimmed reads; reports go to `fastqc_trimmed_results/`. |
| `index_ref_wgs.sh` | Builds the `samtools faidx`, `bwa index` and Picard `CreateSequenceDictionary` indexes next to the reference FASTA. |
| `align_wgs.sh` | Array job (0-9). Aligns each trimmed pair with `bwa mem` (default parameters), then runs Picard `AddOrReplaceReadGroups`, `SortSam`, `ReorderSam`, `MarkDuplicates` and `BuildBamIndex`. Writes `bam/<run>.dedup.bam` and `.dup_metrics.txt`. |
| `hapcaller_wgs.sh` | Array job (0-9). Runs GATK4 `HaplotypeCaller` with `-ERC GVCF` and default parameters; GVCFs go to `gvcf/`. |
| `joint_wgs.sh` | Runs `CombineGVCFs` and `GenotypeGVCFs` to produce `vcf/joint.vcf.gz`. |
| `filter_wgs.sh` | Splits SNPs and indels with `SelectVariants` and applies the paper's thresholds with `VariantFiltration` (SNVs: QD < 2, FS > 60, MQ < 50, MQRankSum < -12.5, ReadPosRankSum < -8, GQ < 30, DP < 5; indels: QD < 2, FS > 200, MQ < 50, ReadPosRankSum < -20, GQ < 30, DP < 5). |
| `denovo_wgs.sh` | For each run, keeps PASS sites, masks genotypes with GQ < 30 or DP < 5, keeps sites carrying the alternate allele, and removes sites also present in `ERR5533566` with `bcftools isec -C`. Writes `denovo/*.denovo.vcf.gz`. |
| `delly_wgs.sh` | Runs Delly 0.7.7 (`call`, `merge`, re-genotype, `bcftools merge`), then `delly filter -f somatic` for each run against `ERR5533566`, then svprops. Output goes to `sv/`. |
| `sv_compare_wgs.sh` | Direct SV genotype comparison of each run with `ERR5533566`, because the Delly somatic filter returned no records. Writes `sv/sv_compare_summary.tsv` and per-sample lists. |
| `gene_cov_wgh.sh` | Measures read depth over each gene with `samtools bedcov`, normalises by the median gene depth and writes `gene_coverage/target_gene_relative_depth.tsv`. Gene names come from the GFF3 descriptions. |
| `annotate_cds_wgs.sh` | Keeps de novo variants within gene loci plus 500 bp (from the GTF `gene` rows), makes a homozygous-only (`1|1`) version, annotates both with `bcftools csq -l` against the GFF3 and lists coding changes. Output goes to `annotation/`. |
| `denovo_pairs_wgs.sh` | Compares runs within the same lineage and sequencing batch (581:583, 564:565, 562:563, 566:591). A site is private to one run only if the other is confidently homozygous reference there. Output goes to `denovo_pairs/`. |
| `annotate_pairs_wgs.sh` | Applies the same gene-region filter and annotation as `annotate_cds_wgs.sh` to the pair lists. Output goes to `annotation_pairs/`. |
| `mutation_summary_wgs.sh` | Builds the summary tables in `annotation/mutation_summary/`: coding counts per run, the paper's genes (homozygous coding and any variant), their presence in the GFF3, and genome-wide de novo counts. |
| `EV4B_table.R` | Run locally in RStudio. Draws the recreated Fig EV4B from `paper_genes_hom_coding.tsv`. |

## Reference and software

The reference is the Ensembl release 49 genome of *S. cerevisiae* CEN.PK113-7D (ASM26988v1, GCA_000269885), the same release used for the RNA-seq analysis. The paper cites the CEN.PK113-7D assembly of Salazar et al. (2017) but does not name an Ensembl release, and it is not confirmed that the two assemblies are the same. Contig names, coordinates and gene models could therefore differ from the paper. Annotation uses the release 49 GTF (gene regions) and GFF3 (`bcftools csq` and gene names). The CEN.PK GTF has no gene names, so gene names come from the GFF3 `description` field (for example `Gdh3p` becomes `GDH3`). Some paper gene names have no match in the GFF3; for example, the paper's STE20 N681S appears as KIC1 and TDA9 H228N was not found.

The adapter `AGATCGGAAGAGC` (TruSeq) was confirmed by searching the first 100,000 reads of one MiSeq and one HiSeq sample.

| Tool | Version | Execution |
|---|---|---|
| FastQC | 0.10.1 | Conda environment `WGS` |
| Cutadapt | 1.10 | Conda environment `WGS-cutadapt` (needs Python 3.5) |
| BWA | 0.7.12 | Conda environment `WGS` |
| Picard | 1.129 | Release `.jar` downloaded from GitHub; run with the Java 8 from `WGS` |
| GATK4 | 4.1.0.0 | Conda environment `WGS` (needs OpenJDK 8) |
| Delly | 0.7.7 | Conda environment `WGS` |
| bcftools | 1.9 | Conda environment `WGS` |
| svprops | Commit `16a07c4` (April 2020) | Built from source; the paper names svprops without a version |
| samtools | Version not recorded | Conda environment `WGS`; used for `faidx`, `bedcov` and read statistics |
| R | Local RStudio | `EV4B_table.R` only |

Cutadapt 1.10 needs Python 2.7, 3.4 or 3.5, so it cannot share an environment with the Python 3.6.9 tools in `WGS`. Picard 1.129 is not available on conda.

## Running on the HPC

Submit the Slurm scripts in workflow order. Wait for each job to finish and check its outputs before starting the next step. Scripts set their own paths at the top and write logs to `job_files/`. `align_wgs.sh` and `hapcaller_wgs.sh` are array jobs, so submit them once and they run the ten samples in parallel.

Every script loads the Conda module and activates its environment with:

```
module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u
```

Leaving out the `source` line causes the error `Run 'conda init' before 'conda activate'`. The alignment tasks each request 16 GB, so some wait in the queue behind the per-user memory limit (`QOSMaxMemoryPerUser`) and start on their own when memory frees up.

`bcftools csq` is run with `-l` (local mode). The default haplotype-aware mode crashed on a cluster of variants on chromosome IX (IX:429372 to 429391).

## Main output directories

The scripts write their results to these directories:

- `fastqc_results/` and `fastqc_trimmed_results/` — FastQC reports
- `trimmed/` — trimmed FASTQ files and Cutadapt logs
- `reference/` — release 49 FASTA, GTF, GFF3 and index files
- `bam/` — deduplicated BAM files, indexes and duplicate metrics
- `gvcf/` — per-sample GVCFs
- `vcf/` — joint VCF and the filtered SNP and indel files
- `denovo/` — per-sample de novo variant lists
- `sv/` — Delly outputs, merged BCF, svprops tables and the SV comparison
- `gene_coverage/` — gene depth tables used for the lineage check
- `annotation/` — gene-region and annotated variant tables, and `mutation_summary/` with the summary tables
- `denovo_pairs/` and `annotation_pairs/` — within-lineage pair comparison and its annotation
- `job_files/` — Slurm output and error logs
- `sample_sheet.csv` and `sample_sheet_lineage.csv` — original and lineage sample sheets

## Notes and limitations

- Strain assignments are inferred from gene coverage and shared mutations, not from author metadata. ERR5533562 as the Producer_Fz hypermutator is probable, and ERR5533591 is not identified.
- Using ERR5533566 as the non-evolved reference follows the paper's Methods but is not confirmed by the authors.
- The MiSeq (561 to 565) and HiSeq (566 to 591) runs form two sequencing batches, and the reference is a HiSeq sample, so platform and depth are confounded with the comparison.
- Some protein positions differ from the paper's Fig EV4B by a few residues, which fits the possible assembly and annotation difference.
- The Delly somatic filter returned no records. The result is reported as "no SVs passed Delly's somatic filter"; step 11 gives the direct comparison.
- Mapping rates range from 74.0% to 99.6% across runs, so up to about a quarter of reads do not map in some of them. The reference has no mitochondrial or 2-micron contig, so mitochondrial reads cannot map, but the unmapped read count has not been checked.

## References

- Pereira et al. (2021), [Model-guided development of an evolutionarily stable yeast chassis](https://doi.org/10.15252/msb.202110253).
- ENA project [PRJEB41109](https://www.ebi.ac.uk/ena/browser/view/PRJEB41109).
- Salazar et al. (2017), Nanopore sequencing enables near-complete de novo assembly of *Saccharomyces cerevisiae* reference strain CEN.PK113-7D, FEMS Yeast Research 17: fox074.
