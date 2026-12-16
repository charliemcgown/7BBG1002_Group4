#!/bin/bash
#SBATCH --job-name=annotate_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/annotate_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/annotate_%j.err
#SBATCH --time=01:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
ref="$data_dir/reference/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.dna.toplevel.fa"
gtf="$data_dir/reference/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.49.gtf"
gff="$data_dir/reference/cenpk.gff3"
denovo_dir="$data_dir/denovo"
out_dir="$data_dir/annotation"

cd "$data_dir"
test -s "$ref"
test -s "$gtf"
test -s "$gff"
mkdir -p "$out_dir"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

# gene locus +/- 500 bp (as in the paper)
awk -F'\t' 'BEGIN{OFS="\t"} $3=="gene"{s=$4-500; if(s<1)s=1; print $1,s,$5+500}' "$gtf" \
    | sort -k1,1 -k2,2n > "$out_dir/genes_pm500.regions.tsv"

# gene ID -> name (description without trailing "p"), for readable output
awk -F'\t' 'BEGIN{OFS="\t"} $3=="gene"{
  id=$9; sub(/.*gene_id=/,"",id); sub(/;.*/,"",id);
  nm=id;
  if($9 ~ /description=/){d=$9; sub(/.*description=/,"",d); sub(/;.*/,"",d);
    if(d ~ /p$/ && d !~ / /){nm=toupper(substr(d,1,length(d)-1))}}
  print id,nm}' "$gff" > "$out_dir/gene_names.tsv"

for vcf in "$denovo_dir"/snps.ERR*.denovo.vcf.gz "$denovo_dir"/indels.ERR*.denovo.vcf.gz; do
    test -s "$vcf" || continue
    base=$(basename "$vcf" .vcf.gz)
    echo "$base: samples in file = $(bcftools query -l "$vcf" | wc -l)"
    bcftools index -f -t "$vcf"

    # all de novo calls within gene +/- 500 bp
    bcftools view -R "$out_dir/genes_pm500.regions.tsv" "$vcf" -Oz -o "$out_dir/$base.pm500.vcf.gz"
    # stricter version: homozygous alt only
    bcftools view -i 'GT="1|1" || GT="1/1"' "$out_dir/$base.pm500.vcf.gz" -Oz -o "$out_dir/$base.pm500.hom.vcf.gz"

    for v in pm500 pm500.hom; do
        # -l = local csq (avoids the haplotype crash on clustered variants)
        bcftools csq -l -f "$ref" -g "$gff" "$out_dir/$base.$v.vcf.gz" -Ov 2> "$out_dir/$base.$v.csq.log" \
            | bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t[%GT]\t%INFO/BCSQ\n' \
            | awk -F'\t' 'BEGIN{OFS="\t"} NR==FNR{n[$1]=$2; next}
                {id="."; if(match($6,/CENPK1137D_[0-9]+/)){id=substr($6,RSTART,RLENGTH)}
                 print $0, id, (id in n ? n[id] : ".")}' "$out_dir/gene_names.tsv" - \
            > "$out_dir/$base.$v.tsv"
        # coding-changing calls only
        grep -E 'missense|frameshift|stop_gained|stop_lost|start_lost|inframe' "$out_dir/$base.$v.tsv" \
            > "$out_dir/$base.$v.coding.tsv" || true
        echo "$base $v: $(wc -l < "$out_dir/$base.$v.tsv") in gene+/-500, $(wc -l < "$out_dir/$base.$v.coding.tsv") coding"
    done
done

echo "Annotation finished."
