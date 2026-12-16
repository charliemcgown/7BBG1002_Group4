#!/bin/bash
#SBATCH --job-name=gene_cov_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/gene_cov_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/gene_cov_%j.err
#SBATCH --time=01:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
gff="$data_dir/reference/cenpk.gff3"
bam_dir="$data_dir/bam"
out_dir="$data_dir/gene_coverage"
targets="SER3 SER33 ZWF1 FUM1 SDH3 MAE1 MDH1 MDH2 GDH1 GDH2"

cd "$data_dir"
test -s "$gff"
mkdir -p "$out_dir"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

# BED of every gene. Name = description without the trailing "p" (Gdh3p -> GDH3), else the gene ID
awk -F'\t' 'BEGIN{OFS="\t"} $3=="gene"{
  id=$9; sub(/.*gene_id=/,"",id); sub(/;.*/,"",id);
  nm=id;
  if($9 ~ /description=/){d=$9; sub(/.*description=/,"",d); sub(/;.*/,"",d);
    if(d ~ /p$/ && d !~ / /){nm=toupper(substr(d,1,length(d)-1))}}
  print $1,$4-1,$5,nm,id}' "$gff" > "$out_dir/genes.bed"

echo "Genes in BED: $(wc -l < "$out_dir/genes.bed")"
echo "Target genes found by name (0 = not found):"
for g in $targets; do
    printf "%s\t%s\n" "$g" "$(awk -v g="$g" '$4==g' "$out_dir/genes.bed" | wc -l)"
done

# mean depth per gene, divided by that sample's median gene depth
for bam in "$bam_dir"/ERR*.bam; do
    run=$(basename "$bam" | grep -o 'ERR[0-9]*' | head -1)
    samtools bedcov "$out_dir/genes.bed" "$bam" \
        | awk -v r="$run" 'BEGIN{OFS="\t"} {len=$3-$2; print r,$4,$1,len,$6/len}' > "$out_dir/$run.gene_depth.tsv"
    med=$(cut -f5 "$out_dir/$run.gene_depth.tsv" | sort -g | awk '{a[NR]=$1} END{print a[int((NR+1)/2)]}')
    awk -v m="$med" 'BEGIN{OFS="\t"} {print $1,$2,$5,$5/m}' "$out_dir/$run.gene_depth.tsv" > "$out_dir/$run.gene_relative.tsv"
done

# summary: ~1 = gene present, ~0 = gene deleted
{
    printf "sample"; for g in $targets; do printf "\t%s" "$g"; done; printf "\n"
    for f in "$out_dir"/ERR*.gene_relative.tsv; do
        run=$(basename "$f" .gene_relative.tsv); printf "%s" "$run"
        for g in $targets; do
            v=$(awk -v g="$g" '$2==g{printf "%.2f",$4}' "$f"); printf "\t%s" "${v:-NA}"
        done
        printf "\n"
    done
} > "$out_dir/target_gene_relative_depth.tsv"

cat "$out_dir/target_gene_relative_depth.tsv"
echo "Gene coverage finished."
