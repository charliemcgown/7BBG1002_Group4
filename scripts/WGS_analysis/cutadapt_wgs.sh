#!/bin/bash
#SBATCH --job-name=cutadapt_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/cutadapt_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/cutadapt_%j.err
#SBATCH --time=06:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS-cutadapt"
output_dir="$data_dir/trimmed"
adapter="AGATCGGAAGAGC"

cd "$data_dir"
mkdir -p "$output_dir"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

cutadapt --version

for file in "$data_dir"/ERR*_1.fastq
do
    name=$(basename "$file" _1.fastq)
    test -s "$data_dir/${name}_2.fastq"

    cutadapt \
        -a "$adapter" -A "$adapter" \
        -q 30,30 -m 31 \
        -o "$output_dir/${name}_1.trim.fastq" \
        -p "$output_dir/${name}_2.trim.fastq" \
        "$data_dir/${name}_1.fastq" "$data_dir/${name}_2.fastq" \
        > "$output_dir/${name}.cutadapt.log"
done

echo "cutadapt finished."
