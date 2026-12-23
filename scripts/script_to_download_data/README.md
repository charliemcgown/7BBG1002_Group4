# Data download scripts

This folder contains Slurm scripts for downloading some of the data used in the coursework reproduction of Pereira et al. (2021), *Model-guided development of an evolutionarily stable yeast chassis*.

## Scripts

| Script | What it downloads | Method |
|---|---|---|
| `RNA-Seq_fastq_download_links.sh` | 20 RNA-seq FASTQ files listed in `RNA-Seq_fastq_download_links.csv` | `wget -c -i` downloads the URLs and resumes partial files when possible. |
| `proteomics_data_download.sh` | Proteomics files listed in `proteomics_data_download_script.csv` | `wget -c -i` downloads the URLs and resumes partial files when possible. |
| `Genome_download_links.sh` | Paired FASTQ files for 10 ENA runs (20 files total) | Contains direct ENA FTP links; `wget -nc` skips files that already exist. |

Each script requests up to six hours of Slurm wall time and writes a job-specific `.out` file.

## URL lists

- `RNA-Seq_fastq_download_links.csv` contains the 20 FASTQ URLs from the `Comment[FASTQ_URI]` column of `E-MTAB-9499.sdrf.txt`.
- To create `proteomics_data_download_script.csv`, the 82 PXD020611 download URLs were copied from the PRIDE webpage and pasted into a new file, one URL per line. The URLs include the names of the files to download; the Slurm script passes this list to `wget -c -i`.

## Submit jobs

Submit the downloads with `sbatch` so they run as HPC jobs. If the SSH or login session disconnects, the submitted jobs can continue downloading without the terminal staying open. Submit from the directory containing the scripts and URL lists:

```bash
sbatch RNA-Seq_fastq_download_links.sh
sbatch proteomics_data_download.sh
sbatch Genome_download_links.sh
```

Downloaded files are written to the directory from which the jobs are submitted.
