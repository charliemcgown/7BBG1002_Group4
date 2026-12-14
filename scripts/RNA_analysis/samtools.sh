#!/bin/bash
#SBATCH --job-name=bam_index
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/bam_index_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/bam_index_%j.err
#SBATCH --time=01:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq"

cd "$project_dir"

for bam in "$project_dir"/star_results/ERR*/Aligned.out.bam
do
    test -s "$bam"

    sorted="${bam%.out.bam}.sorted.bam"

    samtools sort \
        -@ "$SLURM_CPUS_PER_TASK" \
        -m 512M \
        -o "$sorted" \
        "$bam"

    samtools index -@ "$SLURM_CPUS_PER_TASK" "$sorted"
done

echo "BAM sorting and indexing finished."
