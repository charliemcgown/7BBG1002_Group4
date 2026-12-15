#!/bin/bash
#SBATCH --job-name=denovo_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/denovo_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/denovo_%j.err
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
vcf_dir="$data_dir/vcf"
output_dir="$data_dir/denovo"
ref_sample="ERR5533566"

cd "$data_dir"
mkdir -p "$output_dir"

test -s "$vcf_dir/snps.filtered.vcf.gz"
test -s "$vcf_dir/indels.filtered.vcf.gz"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

for type in snps indels
do
    in="$vcf_dir/$type.filtered.vcf.gz"
    bcftools index -f "$in"

    bcftools view -f PASS -s "$ref_sample" "$in" \
        | bcftools filter -S . -e 'FMT/GQ<30 || FMT/DP<5' \
        | bcftools view -c 1 -O z -o "$output_dir/$type.$ref_sample.vcf.gz"
    bcftools index -f "$output_dir/$type.$ref_sample.vcf.gz"

    for bam in "$data_dir"/bam/ERR*.dedup.bam
    do
        name=$(basename "$bam" .dedup.bam)
        [ "$name" == "$ref_sample" ] && continue

        bcftools view -f PASS -s "$name" "$in" \
            | bcftools filter -S . -e 'FMT/GQ<30 || FMT/DP<5' \
            | bcftools view -c 1 -O z -o "$output_dir/$type.$name.vcf.gz"
        bcftools index -f "$output_dir/$type.$name.vcf.gz"

        bcftools isec -C -O z -p "$output_dir/isec_${type}_$name" \
            "$output_dir/$type.$name.vcf.gz" "$output_dir/$type.$ref_sample.vcf.gz"
        mv "$output_dir/isec_${type}_$name/0000.vcf.gz" "$output_dir/$type.$name.denovo.vcf.gz"
    done
done

echo "De novo variant extraction finished."
