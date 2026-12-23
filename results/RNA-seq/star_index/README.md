# STAR Genome Index

This folder contains the STAR reference-genome index used to align the RNA-seq reads. It is an index built from the reference genome, not a collection of sample reads or alignment results.

## Files

The index files include `Genome`, `SA`, `SAindex`, `chrLength.txt`, `chrName.txt`, `chrNameLength.txt`, `chrStart.txt`, and `genomeParameters.txt`. STAR reads these files during alignment.

STAR indexing and alignment were completed first using the unmasked CEN.PK113-7D release 63 `dna.toplevel.fa`, before release 49 was identified. After STAR alignment and before HTSeq counting, the release 63, 49 and 50 FASTA files were compared by sequence name; all contain the same 70 sequences. The existing STAR index and alignments were therefore retained without rerunning STAR. The current `star_index.sh` points to the sequence-equivalent, unmasked release 49 FASTA. The release 63 GTF records differ from release 49, while the sorted, non-comment GTF records for releases 49 and 50 are identical. Either release 49 or 50 GTF would therefore provide the same gene-feature annotation to HTSeq. Release 49 was selected because its December 2020 release date is relatively close to the paper's July 2021 publication; the actual HTSeq and WGS workflows both used release 49. The paper identifies the CEN.PK113-7D assembly but does not specify an Ensembl release, so this records the project version choice and does not identify the authors' release.
