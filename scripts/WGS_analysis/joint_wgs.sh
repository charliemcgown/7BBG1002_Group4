#!/bin/bash
#SBATCH --job-name=joint_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/joint_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/joint_%j.err
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=2
#SBATCH --mem=16G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
ref="$data_dir/reference/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.dna.toplevel.fa"

cd "$data_dir"
mkdir -p "$data_dir/vcf"

gvcf_args=()
for file in "$data_dir"/gvcf/ERR*.g.vcf.gz
do
    test -s "$file"
    gvcf_args+=(-V "$file")
done

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

gatk --java-options "-Xmx8g" CombineGVCFs \
    -R "$ref" "${gvcf_args[@]}" \
    -O "$data_dir/vcf/combined.g.vcf.gz"

gatk --java-options "-Xmx8g" GenotypeGVCFs \
    -R "$ref" \
    -V "$data_dir/vcf/combined.g.vcf.gz" \
    -O "$data_dir/vcf/joint.vcf.gz"

echo "Joint genotyping finished."
