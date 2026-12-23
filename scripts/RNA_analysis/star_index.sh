#!/bin/bash
#SBATCH --job-name=star_index
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/star_index_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/star_index_%j.err
#SBATCH --time=01:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq"
env_name="rnaseq_analysis"
fasta="$project_dir/reference/ensembl_release49/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.dna.toplevel.fa"
index="$project_dir/star_index"

cd "$project_dir"

test -s "$fasta"
test "$(conda run -n "$env_name" STAR --version)" = "STAR_2.5.2a"

mkdir -p "$index"

conda run -n "$env_name" STAR \
    --runMode genomeGenerate \
    --runThreadN "$SLURM_CPUS_PER_TASK" \
    --genomeDir "$index" \
    --genomeFastaFiles "$fasta" \
    --genomeSAindexNbases 10

echo "STAR index finished."
