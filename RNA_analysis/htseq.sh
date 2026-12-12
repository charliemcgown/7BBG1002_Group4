#!/bin/bash
#SBATCH --job-name=htseq
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/htseq_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/htseq_%j.err
#SBATCH --time=03:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq"
container="$project_dir/containers/htseq_0.9.1.sif"
input_dir="$project_dir/star_results"
gtf="$project_dir/reference/ensembl_release49/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.49.gtf"
output_dir="$project_dir/htseq_results"

cd "$project_dir"
mkdir -p "$output_dir"

for file in "$input_dir"/ERR*/Aligned.out.bam
do
    name=$(basename "$(dirname "$file")")
    mkdir -p "$output_dir/$name"

    singularity exec --bind "$project_dir:$project_dir" "$container" \
        htseq-count \
        -f bam \
        -s reverse \
        -t exon \
        -i gene_id \
        -m union \
        -a 10 \
        "$file" \
        "$gtf" \
        > "$output_dir/$name/counts.txt"
done

echo "HTSeq counting finished."
