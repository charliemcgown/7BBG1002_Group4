# RNA-seq reference files

This folder contains the *Saccharomyces cerevisiae* CEN.PK113-7D (ASM26988v1, GCA_000269885) reference files from Ensembl releases 49, 50 and 63. The files were retained to document the release comparison made during the RNA-seq workflow.

## Contents

| Folder | Files | Role in the workflow |
| --- | --- | --- |
| `ensembl_release63/` | Unmasked `dna.toplevel.fa` and release 63 GTF | The FASTA was initially used for STAR indexing and alignment. The release 63 GTF was not used for HTSeq. |
| `ensembl_release49/` | Unmasked `dna.toplevel.fa`, release 49 GTF, `CHECKSUMS`, and `CHECKSUMS_gtf` | The release 49 GTF was used for HTSeq. Release 49 FASTA/GTF/GFF3 files were also used for WGS. |
| `ensembl_release50/` | Unmasked `dna.toplevel.fa`, release 50 GTF, `CHECKSUMS`, and `CHECKSUMS_gtf` | Retained as an additional comparison set. |

## Version comparison

The FASTA files in releases 63, 49 and 50 contain the same 70 named sequences. The comparison ignored FASTA line wrapping and compared the sequence content by sequence name. The STAR index and alignments were therefore retained after release 49 was identified; STAR was not rerun.

The GTF records differ between release 63 and release 49. Release 49 and release 50 contain the same GTF annotation records. Because the GTF affects HTSeq feature counting, the counts were produced with the release 49 GTF after release 49 was identified and before downstream DESeq2 analysis.

## Workflow chronology

STAR indexing and alignment came before HTSeq counting. STAR was initially run with the release 63 FASTA downloaded from the Ensembl page that then presented the latest release. Release 49 was identified afterward, while preparing HTSeq. The release 63, 49 and 50 FASTA files contain the same 70 named sequences, so STAR was not rerun. Release 63 GTF records differ from release 49, while release 49 and 50 GTF records are identical; either would provide the same HTSeq feature annotation. Release 49 was selected because its December 2020 release date is close to the paper's July 2021 publication. HTSeq and WGS both used release 49. The paper names the CEN.PK113-7D assembly but does not state which Ensembl release its authors used.

The comparison scripts are in `scripts/RNA_analysis/`: [`check_fastq.sh`](../../../scripts/RNA_analysis/check_fastq.sh) compares FASTA sequence files despite its recorded filename, and [`check_gtf.sh`](../../../scripts/RNA_analysis/check_gtf.sh) compares GTF records. `check_fastq.sh` does not compare RNA-seq FASTQ reads.
