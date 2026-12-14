#!/bin/bash
#SBATCH --job-name=fastqc
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/fastqc_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/fastqc_%j.err
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq"
container="$project_dir/containers/fastqc_0.11.5.sif"
input_dir="$project_dir/fastq_data"
output_dir="$project_dir/fastqc_results"

cd "$project_dir"
mkdir -p "$output_dir"

for file in "$input_dir"/*.fastq
do
    singularity exec --bind "$project_dir:$project_dir" "$container" \
        /usr/local/bin/fastqc \
        -t "$SLURM_CPUS_PER_TASK" \
        -o "$output_dir" \
        "$file"
done

echo "FastQC finished."

