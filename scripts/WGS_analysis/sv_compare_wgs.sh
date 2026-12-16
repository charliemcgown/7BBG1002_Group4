#!/bin/bash
#SBATCH --job-name=sv_compare_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/sv_compare_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/sv_compare_%j.err
#SBATCH --time=00:30:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
sv_dir="$data_dir/sv"
ref_sample="ERR5533566"

cd "$data_dir"
test -s "$sv_dir/merged.bcf"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

bcftools query -l "$sv_dir/merged.bcf" > "$sv_dir/merged_samples.txt"

bcftools query -i 'FILTER="PASS"' \
    -f '%CHROM\t%POS\t%INFO/END\t%INFO/SVTYPE\t%ID[\t%GT]\n' \
    "$sv_dir/merged.bcf" > "$sv_dir/merged_pass_genotypes.tsv"

ref_col=$(awk -v r="$ref_sample" '$1==r {print NR+5}' "$sv_dir/merged_samples.txt")
test -n "$ref_col"

printf "sample\tonly_in_sample\tonly_in_reference\tshared\tmissing_genotype\n" > "$sv_dir/sv_compare_summary.tsv"

while read -r name col
do
    [ "$name" == "$ref_sample" ] && continue

    awk -F'\t' -v OFS='\t' -v s="$col" -v r="$ref_col" -v name="$name" \
        -v out_s="$sv_dir/$name.only_in_sample.tsv" \
        -v out_r="$sv_dir/$name.only_in_reference.tsv" '
        BEGIN {
            print "chrom","start","end","svtype","id","sample_gt","ref_gt" > out_s
            print "chrom","start","end","svtype","id","sample_gt","ref_gt" > out_r
        }
        {
            sg = $s; rg = $r
            if (sg ~ /\./ || rg ~ /\./) { n_miss++; next }
            sa = (sg ~ /1/); ra = (rg ~ /1/)
            if (sa && !ra)      { print $1,$2,$3,$4,$5,sg,rg > out_s; n_s++ }
            else if (!sa && ra) { print $1,$2,$3,$4,$5,sg,rg > out_r; n_r++ }
            else if (sa && ra)  { n_sh++ }
        }
        END { print name, n_s+0, n_r+0, n_sh+0, n_miss+0 }
    ' "$sv_dir/merged_pass_genotypes.tsv" >> "$sv_dir/sv_compare_summary.tsv"
done < <(awk '{print $1, NR+5}' "$sv_dir/merged_samples.txt")

cat "$sv_dir/sv_compare_summary.tsv"
echo "SV comparison finished."
