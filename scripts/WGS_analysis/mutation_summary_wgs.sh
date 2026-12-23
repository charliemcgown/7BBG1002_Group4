#!/bin/bash
#SBATCH --job-name=mutation_summary_wgs
#SBATCH --partition=msc_appbio
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/mutation_summary_%j.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/mutation_summary_%j.err
#SBATCH --time=00:30:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
ann_dir="$data_dir/annotation"
denovo_dir="$data_dir/denovo"
out_dir="$ann_dir/mutation_summary"

runs="ERR5533561 ERR5533562 ERR5533563 ERR5533564 ERR5533565 ERR5533581 ERR5533583 ERR5533584 ERR5533591"
paper_genes="TOR1 TOR2 STE20 KIC1 TRS85 RTK1 GLY1 RPS3 TDA9 CTI6 GCN5 ERG5 EAF5 UBC8 HOM3 NMD2 TUP1 GDH1 GDH3 NMA111 SCC2 NAM7"

cd "$data_dir"
test -d "$ann_dir"
mkdir -p "$out_dir"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

# 1. Coding changes per run (duplicate lines removed): all calls in gene +/- 500 bp, and homozygous only
printf "run\ttype\tcoding_all\tcoding_hom\n" > "$out_dir/coding_counts.tsv"
for r in $runs; do
    for t in snps indels; do
        n_all=$(sort -u "$ann_dir/$t.$r.denovo.pm500.coding.tsv" | wc -l)
        n_hom=$(sort -u "$ann_dir/$t.$r.denovo.pm500.hom.coding.tsv" | wc -l)
        printf "%s\t%s\t%s\t%s\n" "$r" "$t" "$n_all" "$n_hom" >> "$out_dir/coding_counts.tsv"
    done
done

# 2. Paper genes: homozygous coding changes (Fig EV4B genes)
printf "run\ttype\tchrom\tpos\tref\talt\teffect\tgene\tprotein_change\n" > "$out_dir/paper_genes_hom_coding.tsv"
for r in $runs; do
    for t in snps indels; do
        sort -u "$ann_dir/$t.$r.denovo.pm500.hom.coding.tsv" \
            | awk -F'\t' -v r="$r" -v t="$t" -v genes="$paper_genes" 'BEGIN{OFS="\t"; n=split(genes,a," "); for(i=1;i<=n;i++) g[a[i]]=1}
                ($8 in g){split($6,c,","); split(c[1],b,"|"); aa=b[6];
                 if(b[1]=="frameshift"){match(aa,/^[0-9]+/); aa="frameshift at " substr(aa,RSTART,RLENGTH)}
                 print r,t,$1,$2,$3,$4,b[1],$8,aa}' >> "$out_dir/paper_genes_hom_coding.tsv"
    done
done

# 3. Paper genes: ANY variant in the gene (any genotype, any effect), to find calls the homozygous filter removed
printf "run\ttype\tchrom\tpos\tref\talt\tgenotype\teffect\tgene\n" > "$out_dir/paper_genes_any_variant.tsv"
for r in $runs; do
    for t in snps indels; do
        sort -u "$ann_dir/$t.$r.denovo.pm500.tsv" \
            | awk -F'\t' -v r="$r" -v t="$t" -v genes="$paper_genes" 'BEGIN{OFS="\t"; n=split(genes,a," "); for(i=1;i<=n;i++) g[a[i]]=1}
                ($8 in g){split($6,c,","); split(c[1],b,"|"); print r,t,$1,$2,$3,$4,$5,b[1],$8}' >> "$out_dir/paper_genes_any_variant.tsv"
    done
done

# 4. Do the paper's gene names exist in the GFF3 (gene ID per name)?
printf "gene\tgff3_gene_id\n" > "$out_dir/paper_genes_in_gff3.tsv"
for g in $paper_genes; do
    id=$(awk -F'\t' -v g="$g" '$2==g{printf "%s ", $1}' "$ann_dir/gene_names.tsv")
    printf "%s\t%s\n" "$g" "${id:-NOT_FOUND}" >> "$out_dir/paper_genes_in_gff3.tsv"
done

# 5. Genome-wide de novo counts (all genotypes, and homozygous alt only)
printf "run\ttype\tdenovo_all\tdenovo_hom\n" > "$out_dir/genomewide_denovo_counts.tsv"
for r in $runs; do
    for t in snps indels; do
        f="$denovo_dir/$t.$r.denovo.vcf.gz"
        n_all=$(bcftools view -H "$f" | wc -l)
        n_hom=$(bcftools view -H -i 'GT="AA"' "$f" | wc -l)
        printf "%s\t%s\t%s\t%s\n" "$r" "$t" "$n_all" "$n_hom" >> "$out_dir/genomewide_denovo_counts.tsv"
    done
done

echo "== coding_counts.tsv";             cat "$out_dir/coding_counts.tsv"
echo "== paper_genes_hom_coding.tsv";    cat "$out_dir/paper_genes_hom_coding.tsv"
echo "== paper_genes_any_variant.tsv";   cat "$out_dir/paper_genes_any_variant.tsv"
echo "== paper_genes_in_gff3.tsv";       cat "$out_dir/paper_genes_in_gff3.tsv"
echo "== genomewide_denovo_counts.tsv";  cat "$out_dir/genomewide_denovo_counts.tsv"
echo "Mutation summary finished."
