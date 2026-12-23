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

The RNA-seq and proteomics URL-list files contain one complete URL per line; despite their `.csv` suffixes, they are plain-text lists rather than spreadsheet-style CSV tables.

- `RNA-Seq_fastq_download_links.csv` contains the 20 FASTQ URLs from the `Comment[FASTQ_URI]` column of `E-MTAB-9499.sdrf.txt`.
- `proteomics_data_download_script.csv` contains 82 proteomics URLs, including the names of the files to be downloaded.

## Submit jobs

Submit from the directory containing the scripts and URL lists:

```bash
sbatch RNA-Seq_fastq_download_links.sh
sbatch proteomics_data_download.sh
sbatch Genome_download_links.sh
```

Downloaded files are written to the directory from which the jobs are submitted.
