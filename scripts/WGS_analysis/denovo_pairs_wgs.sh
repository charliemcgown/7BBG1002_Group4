#!/bin/bash
#SBATCH --job-name=denovo_pairs_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/denovo_pairs_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/denovo_pairs_%j.err
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
vcf_dir="$data_dir/vcf"
out_dir="$data_dir/denovo_pairs"
per_dir="$out_dir/per_sample"

# same-lineage, same-batch pairs (lineage from the gene-coverage check)
#   F  (HiSeq): 581 / 583      Sz (MiSeq): 564 / 565
#   Fz (MiSeq): 562 / 563      Fz (HiSeq): 566 / 591
pairs="ERR5533581:ERR5533583 ERR5533564:ERR5533565 ERR5533562:ERR5533563 ERR5533566:ERR5533591"

cd "$data_dir"
test -s "$vcf_dir/snps.filtered.vcf.gz"
test -s "$vcf_dir/indels.filtered.vcf.gz"
mkdir -p "$per_dir"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

printf "type\tsample\tother\tsample_alt_sites\tabsent_or_masked_in_other\tconfident_ref_in_other\n" > "$out_dir/pair_summary.tsv"

for t in snps indels; do
    vcf="$vcf_dir/$t.filtered.vcf.gz"

    # per sample: PASS sites, genotypes with GQ<30 or DP<5 set to missing, then
    #   .alt.vcf.gz = sites carrying the alt allele
    #   .ref.vcf.gz = sites confidently homozygous reference
    for pair in $pairs; do
        for r in ${pair%%:*} ${pair##*:}; do
            f="$per_dir/$t.$r.alt.vcf.gz"
            g="$per_dir/$t.$r.ref.vcf.gz"
            if [ ! -s "$f" ] || [ ! -s "$g" ]; then
                bcftools view -s "$r" -f PASS "$vcf" -Ou \
                    | bcftools filter -S . -e 'FMT/GQ<30 || FMT/DP<5' -Oz -o "$per_dir/$t.$r.masked.vcf.gz"
                bcftools index -f -t "$per_dir/$t.$r.masked.vcf.gz"
                bcftools view -i 'GT="alt"' "$per_dir/$t.$r.masked.vcf.gz" -Oz -o "$f"
                bcftools view -i 'GT="ref"' "$per_dir/$t.$r.masked.vcf.gz" -Oz -o "$g"
                bcftools index -f -t "$f"
                bcftools index -f -t "$g"
            fi
        done
    done

    # both directions: x carries the alt allele and y is confidently homozygous reference there
    for pair in $pairs; do
        a=${pair%%:*}; b=${pair##*:}
        for dir in "$a:$b" "$b:$a"; do
            x=${dir%%:*}; y=${dir##*:}
            o="$out_dir/$t.${x}_not_in_${y}.vcf.gz"
            bcftools isec -n=2 -w1 "$per_dir/$t.$x.alt.vcf.gz" "$per_dir/$t.$y.ref.vcf.gz" -Oz -o "$o"
            bcftools index -f -t "$o"
            n_alt=$(bcftools view -H "$per_dir/$t.$x.alt.vcf.gz" | wc -l)
            n_old=$(bcftools isec -C "$per_dir/$t.$x.alt.vcf.gz" "$per_dir/$t.$y.alt.vcf.gz" | wc -l)
            n_conf=$(bcftools view -H "$o" | wc -l)
            printf "%s\t%s\t%s\t%s\t%s\t%s\n" "$t" "$x" "$y" "$n_alt" "$n_old" "$n_conf" >> "$out_dir/pair_summary.tsv"
            echo "$t $x vs $y: $n_conf confident (was $n_old), of $n_alt"
        done
    done
done

echo "Pair de novo finished."
cat "$out_dir/pair_summary.tsv"
