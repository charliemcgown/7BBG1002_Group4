#!/bin/bash
#SBATCH --job-name=gene_cov_wgs
#SBATCH --partition=msc_appbio
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/gene_cov_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/gene_cov_%j.err

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data"
env_dir="/scratch/grp/msc_appbio/cloud_computing_group_4/envs/WGS"
bam_dir="${project_dir}/bam"
ref_dir="${project_dir}/reference"
out_dir="${project_dir}/gene_coverage"
targets="SER3 SER33 ZWF1 FUM1 SDH3 MAE1 MDH1 MDH2 GDH1 GDH2"

gtf="${ref_dir}/$(ls ${ref_dir} | grep -E '\.49\.gtf$' | head -1)"

module load anaconda3
set +u; conda activate "$env_dir"; set -u
mkdir -p "$out_dir"

# BED of every gene (0-based start) with its name (falls back to gene_id)
awk -F'\t' 'BEGIN{OFS="\t"} $3=="gene"{
  id=$9; sub(/.*gene_id "/,"",id); sub(/".*/,"",id);
  nm=id; if($9 ~ /gene_name "/){nm=$9; sub(/.*gene_name "/,"",nm); sub(/".*/,"",nm)}
  print $1,$4-1,$5,nm,id}' "$gtf" > "${out_dir}/genes.bed"

echo "Target genes found in GTF by name:"
for g in $targets; do
  printf "%s\t%s\n" "$g" "$(awk -v g=$g '$4==g' ${out_dir}/genes.bed | wc -l)"
done

# mean depth per gene per sample, divided by the median gene depth of that sample
for bam in "${bam_dir}"/ERR*.bam; do
  run=$(basename "$bam" | grep -o 'ERR[0-9]*' | head -1)
  samtools bedcov "${out_dir}/genes.bed" "$bam" \
    | awk -v r="$run" 'BEGIN{OFS="\t"} {len=$3-$2; print r,$4,$1,len,$6/len}' > "${out_dir}/${run}.gene_depth.tsv"
  med=$(cut -f5 "${out_dir}/${run}.gene_depth.tsv" | sort -g | awk '{a[NR]=$1} END{print a[int((NR+1)/2)]}')
  awk -v m="$med" 'BEGIN{OFS="\t"} {print $1,$2,$5,$5/m}' "${out_dir}/${run}.gene_depth.tsv" > "${out_dir}/${run}.gene_relative.tsv"
done

# summary: relative depth of each target gene in each sample (~1 = present, ~0 = deleted)
{
  printf "sample"; for g in $targets; do printf "\t%s" "$g"; done; printf "\n"
  for f in "${out_dir}"/ERR*.gene_relative.tsv; do
    run=$(basename "$f" .gene_relative.tsv); printf "%s" "$run"
    for g in $targets; do
      v=$(awk -v g=$g '$2==g{printf "%.2f",$4}' "$f"); printf "\t%s" "${v:-NA}"
    done; printf "\n"
  done
} > "${out_dir}/target_gene_relative_depth.tsv"
cat "${out_dir}/target_gene_relative_depth.tsv"
