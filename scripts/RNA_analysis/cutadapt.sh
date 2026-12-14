#!/bin/bash
#SBATCH --job-name=cutadapt
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/cutadapt_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq/job_files/cutadapt_%j.err
#SBATCH --time=03:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq"
container="$project_dir/containers/cutadapt_2.3.sif"
input_dir="$project_dir/fastq_data"
output_dir="$project_dir/cutadapt_results"

cd "$project_dir"
mkdir -p "$output_dir"

for file in "$input_dir"/*.fastq
do
    name=$(basename "$file" .fastq)

    singularity exec --bind "$project_dir:$project_dir" "$container" \
        cutadapt -j "$SLURM_CPUS_PER_TASK" \
        -a AGATCGGAAGAGCACACGTCTGAACTCCAGTCA \
        -o "$output_dir/${name}.trimmed.fastq.gz" \
        "$file" > "$output_dir/${name}.cutadapt.log"
done

echo "Cutadapt finished."
