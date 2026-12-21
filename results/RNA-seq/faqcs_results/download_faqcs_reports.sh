#!/usr/bin/env bash
set -euo pipefail

destination="/d/applied bioinformatics/7BBG1002 Applied Bioinformatics and Cloud Computing/Coursework/faqcs_results"
remote_root="k25131873@hpc.create.kcl.ac.uk:/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq_data/faqcs_results"

for number in {3381..3400}; do
    sample="ERR455${number}"
    remote="$remote_root/$sample"
    local_dir="$destination/$sample"

    mkdir -p "$local_dir"

    scp -i "$HOME/.ssh/create_msc" \
        "$remote/$sample.stats.txt" \
        "$remote/${sample}_qc_report.pdf" \
        "$remote/faqcs.log" \
        "$local_dir/"
done

echo "finish"
