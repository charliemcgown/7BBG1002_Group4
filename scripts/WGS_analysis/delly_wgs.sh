#!/bin/bash
#SBATCH --job-name=delly_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/delly_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/delly_%j.err
#SBATCH --time=12:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
ref="$data_dir/reference/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.dna.toplevel.fa"
svprops="$project_dir/svprops/src/svprops"
output_dir="$data_dir/sv"
ref_sample="ERR5533566"

cd "$data_dir"
mkdir -p "$output_dir"

test -s "$ref"
test -s "$data_dir/bam/$ref_sample.dedup.bam"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u
export LD_LIBRARY_PATH="$CONDA_PREFIX/lib:${LD_LIBRARY_PATH:-}"

names=()
for bam in "$data_dir"/bam/ERR*.dedup.bam
do
    names+=("$(basename "$bam" .dedup.bam)")
done

# 1. Call SVs per sample
for name in "${names[@]}"
do
    delly call -g "$ref" -o "$output_dir/$name.delly.bcf" "$data_dir/bam/$name.dedup.bam"
done

# 2. Merge SV sites, then genotype every sample at those sites
delly merge -o "$output_dir/sites.bcf" $(for n in "${names[@]}"; do echo "$output_dir/$n.delly.bcf"; done)

for name in "${names[@]}"
do
    delly call -g "$ref" -v "$output_dir/sites.bcf" \
        -o "$output_dir/$name.geno.bcf" "$data_dir/bam/$name.dedup.bam"
done

bcftools merge -m id -O b -o "$output_dir/merged.bcf" $(for n in "${names[@]}"; do echo "$output_dir/$n.geno.bcf"; done)
bcftools index "$output_dir/merged.bcf"

# 3. Filter each sample against the reference strain, then svprops
for name in "${names[@]}"
do
    [ "$name" == "$ref_sample" ] && continue

    printf "%s\ttumor\n%s\tcontrol\n" "$name" "$ref_sample" > "$output_dir/samples_$name.tsv"
    bcftools view -s "$name,$ref_sample" -O b -o "$output_dir/pair_$name.bcf" "$output_dir/merged.bcf"
    bcftools index "$output_dir/pair_$name.bcf"
    delly filter -f somatic -o "$output_dir/$name.somatic.bcf" \
        -s "$output_dir/samples_$name.tsv" "$output_dir/pair_$name.bcf"

    bcftools view -O z -o "$output_dir/$name.somatic.vcf.gz" "$output_dir/$name.somatic.bcf"
    "$svprops" "$output_dir/$name.somatic.vcf.gz" > "$output_dir/$name.svprops.tab"
done

echo "Delly finished."
