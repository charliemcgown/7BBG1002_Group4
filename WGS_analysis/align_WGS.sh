#!/bin/bash
#SBATCH --job-name=align_wgs
#SBATCH --partition=msc_appbio
#SBATCH --array=0-9
#SBATCH --output=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/align_%A_%a.out
#SBATCH --error=/scratch/grp/msc_appbio/cloud_computing_group_4/Genome_sequencing_data/job_files/align_%A_%a.err
#SBATCH --time=06:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G

set -euo pipefail
export LC_ALL=C

project_dir="/scratch/grp/msc_appbio/cloud_computing_group_4"
data_dir="$project_dir/Genome_sequencing_data"
env_dir="$project_dir/envs/WGS"
ref="$data_dir/reference/Saccharomyces_cerevisiae_cen_pk113_7d_gca_000269885.ASM26988v1.dna.toplevel.fa"
picard="$project_dir/picard-1.129/picard-tools-1.129/picard.jar"
tmp_dir="$data_dir/tmp"

cd "$data_dir"
mkdir -p "$data_dir/bam" "$tmp_dir"

files=("$data_dir"/trimmed/ERR*_1.trim.fastq)
file="${files[$SLURM_ARRAY_TASK_ID]}"
name=$(basename "$file" _1.trim.fastq)
b="$data_dir/bam/$name"

test -s "$file"
test -s "$data_dir/trimmed/${name}_2.trim.fastq"

module load anaconda3
source "$(conda info --base)/etc/profile.d/conda.sh"
set +u; conda activate "$env_dir"; set -u

bwa mem -t "$SLURM_CPUS_PER_TASK" "$ref" \
    "$data_dir/trimmed/${name}_1.trim.fastq" \
    "$data_dir/trimmed/${name}_2.trim.fastq" > "$b.sam"

java -Xmx8g -jar "$picard" AddOrReplaceReadGroups I="$b.sam" O="$b.rg.bam" \
    RGID="$name" RGLB="lib_$name" RGPL=illumina RGPU="unit_$name" RGSM="$name" TMP_DIR="$tmp_dir"
java -Xmx8g -jar "$picard" SortSam I="$b.rg.bam" O="$b.sorted.bam" SORT_ORDER=coordinate TMP_DIR="$tmp_dir"
java -Xmx8g -jar "$picard" ReorderSam I="$b.sorted.bam" O="$b.reordered.bam" R="$ref" TMP_DIR="$tmp_dir"
java -Xmx8g -jar "$picard" MarkDuplicates I="$b.reordered.bam" O="$b.dedup.bam" M="$b.dup_metrics.txt" TMP_DIR="$tmp_dir"
java -Xmx8g -jar "$picard" BuildBamIndex I="$b.dedup.bam"

rm "$b.sam" "$b.rg.bam" "$b.sorted.bam" "$b.reordered.bam"

echo "Alignment finished for $name."
