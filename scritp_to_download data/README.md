# Data download scripts

This folder contains Slurm scripts for downloading some of the data used in an attempt to reproduce the paper, *Model-guided development of an evolutionarily stable yeast chassis*.

## Scripts

| Script | What it downloads | Method |
| --- | --- | --- |
| `RNA-Seq_fastq_download_links.sh` | 20 RNA-seq FASTQ files listed in `RNA-Seq fastq download_links.csv` | `wget -c -i` downloads the URLs and resumes partial files when possible. |
| `proteomics_data_download.sh` | Proteomics files listed in `proteomics_data_download_scrpit.csv` | `wget -c -i` downloads the URLs and resumes partial files when possible. |
| `Genome_download_llinks.sh` | Paired FASTQ files for 10 ENA runs (20 files total) | Contains direct ENA FTP links; `wget -nc` skips files that already exist. |

Each script requests up to six hours of Slurm wall time and writes a job-specific `.out` file.

## URL lists

The two URL-list files are included in this folder. Each contains one complete URL per line; despite the `.csv` suffix, they are plain-text lists rather than spreadsheet-style CSV tables.

- `RNA-Seq fastq download_links.csv` contains 20 FASTQ URLs extracted from the `Comment[FASTQ_URI]` column of `E-MTAB-9499.sdrf.txt` and matches the filename used by `RNA-Seq_fastq_download_links.sh`.
- `proteomics_data_download_scrpit.csv` contains 82 proteomics URLs. The URLs include the names of the proteomics files to be downloaded.



## Submit jobs

Submit from the directory containing the scripts and URL lists:

```bash
sbatch RNA-Seq_fastq_download_links.sh
sbatch proteomics_data_download.sh
sbatch Genome_download_llinks.sh
```

Downloaded files are written to the directory from which the jobs are submitted.
