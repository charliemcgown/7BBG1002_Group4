#!/bin/bash
#SBATCH --job-name=faqcs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/faqcs_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/faqcs_%j.err
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq"
container="$project_dir/containers/faqcs_2.08.sif"
input_dir="$project_dir/cutadapt_results"
output_dir="$project_dir/faqcs_results"

cd "$project_dir"

for file in "$input_dir"/*.trimmed.fastq.gz
do
    name=$(basename "$file" .trimmed.fastq.gz)
    mkdir -p "$output_dir/$name"

    singularity exec --bind "$project_dir:$project_dir" "$container" \
        FaQCs -u "$file" \
        -q 20 --min_L 30 -n 3 \
        -t "$SLURM_CPUS_PER_TASK" \
        --prefix "$name" \
        -d "$output_dir/$name" \
        > "$output_dir/$name/faqcs.log" 2>&1
done

echo "FaQCs finished."
