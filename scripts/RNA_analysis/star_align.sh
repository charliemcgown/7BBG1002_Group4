#!/bin/bash
#SBATCH --job-name=star_align
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/star_align_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/star_align_%j.err
#SBATCH --time=03:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq"
index="$project_dir/star_index"

cd "$project_dir"
mkdir -p "$project_dir/star_results"

for file in "$project_dir"/faqcs_results/ERR*/ERR*.unpaired.trimmed.fastq
do
    test -s "$file"

    name=$(basename "$file" .unpaired.trimmed.fastq)
    mkdir -p "$project_dir/star_results/$name"

    conda run -n rnaseq_analysis STAR \
        --runThreadN "$SLURM_CPUS_PER_TASK" \
        --genomeDir "$index" \
        --readFilesIn "$file" \
        --outFileNamePrefix "$project_dir/star_results/$name/" \
        --outSAMtype BAM Unsorted
done

echo "STAR alignment finished."
