#!/bin/bash
#SBATCH --job-name=filter_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/filter_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/filter_%j.err
#SBATCH --time=01:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
ref="$data_dir/reference/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.dna.toplevel.fa"
vcf_dir="$data_dir/vcf"

cd "$data_dir"
test -s "$vcf_dir/joint.vcf.gz"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

gatk SelectVariants -R "$ref" -V "$vcf_dir/joint.vcf.gz" \
    --select-type-to-include SNP -O "$vcf_dir/snps.vcf.gz"
gatk SelectVariants -R "$ref" -V "$vcf_dir/joint.vcf.gz" \
    --select-type-to-include INDEL -O "$vcf_dir/indels.vcf.gz"

gatk VariantFiltration -R "$ref" -V "$vcf_dir/snps.vcf.gz" -O "$vcf_dir/snps.filtered.vcf.gz" \
    --filter-expression "QD < 2.0 || FS > 60.0 || MQ < 50.0 || MQRankSum < -12.5 || ReadPosRankSum < -8.0" \
    --filter-name "SNP_filter" \
    --genotype-filter-expression "GQ < 30 || DP < 5" --genotype-filter-name "GT_filter"

gatk VariantFiltration -R "$ref" -V "$vcf_dir/indels.vcf.gz" -O "$vcf_dir/indels.filtered.vcf.gz" \
    --filter-expression "QD < 2.0 || FS > 200.0 || MQ < 50.0 || ReadPosRankSum < -20.0" \
    --filter-name "INDEL_filter" \
    --genotype-filter-expression "GQ < 30 || DP < 5" --genotype-filter-name "GT_filter"

echo "Filtering finished."
