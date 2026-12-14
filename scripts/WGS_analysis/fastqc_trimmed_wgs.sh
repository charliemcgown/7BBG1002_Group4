#!/bin/bash
#SBATCH --job-name=fastqc_trimmed_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/fastqc_trimmed_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/fastqc_trimmed_%j.err
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
input_dir="$data_dir/trimmed"
output_dir="$data_dir/fastqc_trimmed_results"

cd "$data_dir"
mkdir -p "$output_dir"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

fastqc \
    -t "$SLURM_CPUS_PER_TASK" \
    -o "$output_dir" \
    "$input_dir"/*.trim.fastq

echo "Trimmed FastQC finished."
