# Figure Generation Scripts

This README describes the scripts in `7BBG1002_Group4/scripts/scripts_to_create_figures`. The scripts recreate selected RNA-seq, WGS, pathway, GO BP, and TF-network figures for the coursework project.

## Files

| File | Purpose |
| --- | --- |
| `PCA.Rmd` | Builds an RNA-seq PCA figure from the sample sheet and HTSeq count files. |
| `Up and Downregulated Genes After Evolution.Rmd` | Counts up- and downregulated genes for the evolved F, Mz, and Sz comparisons and plots the counts. |
| `RNA_only_pathway.Rmd` | Creates the RNA-seq-only pathway plot. |
| `RNA_only_GO_BP.Rmd` | Runs the RNA-only GO Biological Process analysis and creates the GO BP plot. |
| `RNA_only_GO_BP_15.Rmd` | Creates a GO BP plot showing the 15 terms ranked with the lowest FDR. |
| `WGS_recreate_EV4B.R` | Recreates the EV4B mutation matrix from the processed WGS coding-variant table. |
| `network_13.Rmd` | Builds the TF–WGS network approximation using up to 13 enriched TFs. |
| `network_whole_prepare Rshiny.Rmd` | Prepares the broader TF–WGS network, saves `TF_network_data.rds`, and creates a PDF network figure. |
| `network_Rshiny/app.R` | Runs the interactive network using `TF_network_data.rds`. |
| `network_Rshiny/network.Rproj` | RStudio project file for the interactive network app. |

## Notes by script

All scripts in this folder were run using R 4.6.1.

### `PCA.Rmd`

- It reads the sample information and HTSeq count files, removes HTSeq summary rows such as `__no_feature`, aligns the gene rows across samples, and combines the raw integer counts into one matrix.
- It removes genes with zero counts in every sample; no additional low-count filter is applied. DESeq2's variance-stabilising transformation is run with `blind = TRUE` for exploratory PCA.
- It transposes the transformed matrix so samples are observations for `prcomp()`, then matches PCA scores back to sample metadata by sample ID.
- The percentages on the PCA axes are calculated from the fitted PCA as `pca$sdev^2 / sum(pca$sdev^2) * 100`. They are calculated automatically from the variance explained by each component.
- The figure output is `Figure_EV4C_RNAseq_only.pdf`.

### `Up and Downregulated Genes After Evolution.Rmd`

- It reads the three evolved-versus-parental DESeq2 result tables for F, Mz, and Sz, counts up- and downregulated genes, reshapes the counts for plotting, and draws grouped bars by comparison and direction.
- Upregulated genes meet `padj < 0.05` and `log2FoldChange >= 1`; downregulated genes meet `padj < 0.05` and `log2FoldChange <= -1`. The script labels these as the paper's thresholds.
- The output is `Up_and_Downregulated_Genes_After_Evolution.pdf`.

### `RNA_only_pathway.Rmd`

- It selects the pathway genes defined in the script, downloads the CEN.PK113-7D GFF annotation from NCBI, and links CEN.PK IDs to SGD ORF IDs using the annotation's yeast-similarity notes. Genes without a usable mapping are excluded.
- It reads the F, Mz, and Sz evolved-versus-parental DESeq2 tables, combines them, and keeps mapped genes from the selected pathways.
- Significance marking uses `padj < 0.05` and `abs(log2FoldChange) >= 1`. Bar height and fill represent RNA-seq log2 fold change; no WGS or protein data are included in this plot.
- The output is `RNA-seq_only_pathway_plot.pdf`.

### `RNA_only_GO_BP.Rmd`

- The paper specifies g:Profiler for the GO BP enrichment analysis, so g:Profiler is used here to follow the paper's method.
- It downloads the CEN.PK annotation, maps CEN.PK gene IDs to SGD ORF IDs through yeast-similarity notes, and removes unmapped and duplicate IDs.
- It reads the three evolved-versus-parental `fdrtool` result tables and makes six query lists: upregulated and downregulated genes for F, Mz, and Sz. Query membership uses `fdrtool_FDR < 0.1` and the sign of log2 fold change.
- Following the GO BP enrichment method specified in the paper's supplementary materials, it runs g:Profiler separately for each query. The custom background is the mapped set with a non-missing raw p-value, and the g:Profiler adjusted-P threshold is `0.05`.
- It combines the six enrichment result sets, calculates `GeneRatio` as `intersection_size / term_size`, and separates the results into upregulated and downregulated panels.
- The plotted `GeneRatio` is `intersection_size / term_size`. This version displays the significant terms returned by the analysis without a 15-term cap.
- The output is `FigureS4_RNA_only_GO_BP.pdf`.

### `RNA_only_GO_BP_15.Rmd`

- It uses the same six query sets, ID mapping, custom background, and g:Profiler settings as `RNA_only_GO_BP.Rmd`.
- For each GO term, the script takes its smallest FDR across the six query sets and ranks terms by that value in ascending order. `slice_head(n = 15)` displays the 15 terms with the smallest such FDR values.

### `WGS_recreate_EV4B.R`

- It reads `mutation_summary/paper_genes_hom_coding.tsv`, removes runs not shown in Figure EV4B, and assigns the remaining runs to the five paper strain columns: `E_Producer_F`, `E_Producer_Mz`, `E_Producer_Sz`, `E_Producer_FzG`, and `E_Chassis_z`.
- It reformats amino-acid substitutions, frameshifts, and deletion/insertion descriptions to match the paper's labels. It then arranges the gene-by-strain table in the paper's row and column order, leaving cells blank when no homozygous coding change is listed.
- The script draws the outer frame and title, strain colour strip, gene/mutation cells, legend, and footnote, then writes the matrix under `mutation_summary/EV4B/`.
- This script was run with R 4.6.1.

### `network_13.Rmd`

- The workflow has two distinct steps. TF enrichment identifies which regulators are associated with the differentially expressed genes, so the script uses YEASTRACT direct TF–target associations for this part. STRING is then used to retrieve and display network connections among the enriched TFs and WGS variant genes. The paper describes STRING in Figure EV5 as showing known interactions between enriched TFs and genes with identified indel mutations; it is used there for network visualization and interaction evidence, rather than as the source of TF-binding-site enrichment.
- STRING can also perform functional enrichment (including GO-term enrichment) and PPI enrichment, which tests whether a protein set has more interactions than expected. Those analyses answer different questions: GO enrichment tests over-represented functional annotations, and PPI enrichment tests overall interaction connectivity. Therefore, STRING was not used for TF enrichment in this workflow; YEASTRACT was used instead to identify TFs associated with the RNA-seq gene lists.
- It first combines the three evolved-versus-parental result tables. For each comparison, genes meeting `fdrtool_FDR < 0.1` form the DEG query set.
- It loads curated direct TF–target associations from YEASTRACT and tests the overlap between each TF's target genes and each DEG query with a hypergeometric test. P-values are adjusted separately within each comparison. This is the script's TF-target enrichment approximation.
- Both network preparation scripts download the YEASTRACT+ *S. cerevisiae* S288c regulation file dated 2026-10-28. A 2020 YEASTRACT+ update paper exists, but I could not locate a publicly downloadable flat-file snapshot dated 2020 or 2021; the current scripts therefore use the available dated file, not a time-matched snapshot of the 2021 study ([official flat-file download page](https://yeastract-plus.org/download.php)).
- Enriched TF records are filtered to `FDR < 0.1` and positive overlap. The script keeps each TF's lowest-FDR record, orders unique TFs by FDR, and displays up to 13.
- It combines the selected TFs with the WGS variant genes, maps both sets to STRING IDs, retrieves STRING edges, matches endpoint pairs in either order, and expands positive evidence channels into separately drawable edges. A graph-based layout positions the nodes; overlapping evidence lines receive perpendicular offsets.
- STRING is queried for *S. cerevisiae* (taxon 4932) with `required_score = 400`, the medium-confidence cutoff on STRING's 0–1000 score scale. This keeps medium-confidence and stronger links while excluding lower-scoring links, balancing network coverage against less reliable connections. This is the threshold used in this reproduction ([STRING API score parameter](https://version5.string-db.org/help/api/)).
- The paper describes STRING interaction evidence for its network figure but does not specify the software used to draw it. R was selected for the static network reconstruction; the interactive version uses R Shiny.
- The output is `Figure5_RNA_WGS_network_13.pdf`.

### `network_whole_prepare Rshiny.Rmd`

- It follows the same YEASTRACT direct-target, hypergeometric enrichment, per-comparison FDR adjustment, WGS-node construction, and STRING evidence-edge workflow as `network_13.Rmd`.
- It filters enriched TF records to `FDR < 0.1` and positive overlap, then retains the eligible enriched TF set without a top-13 cap.
- It creates the STRING-based node layout and edge evidence records, saves the broader network data in `TF_network_data.rds`, and writes `Figure5_RNA_WGS_network_whole.pdf`.
- The Shiny app uses the saved nodes, edges, variant records, RNA-seq results, and gene-name mapping to support interactive filtering and inspection.

### `network_Rshiny/app.R`

- The app reads `TF_network_data.rds` from the `network_Rshiny` folder beside `app.R` when using the project-relative path in the script.
- The app provides interactive filters for strain, node type, STRING evidence, score range, and connection type, plus gene search and node details.
- Published app: [https://yanxinyang.shinyapps.io/network/](https://yanxinyang.shinyapps.io/network/)

## Running the scripts

1. Open the relevant `.Rmd` or `.R` file in RStudio.
2. Install the R packages used by that script if they are not already installed.
3. Knit an `.Rmd` file, or source the `.R` script, from the project folder expected by its relative input paths.
4. Check the output filename in the final plotting or writing section of the script. Outputs are generally written relative to the current working directory.

The RNA-only GO BP and pathway scripts download the CEN.PK genome annotation from NCBI, so knitting them requires internet access. The TF network preparation scripts also retrieve YEASTRACT and STRING data.

## Inputs and path notes

- PCA and TF-network scripts use RNA-seq results and count data under `results/RNA-seq/`. The RNA-seq analysis scripts are in `scripts/RNA_analysis/`.
- The EV4B script reads `mutation_summary/paper_genes_hom_coding.tsv` relative to its working directory and writes the recreated matrix under `mutation_summary/EV4B/`.
- The Shiny app expects `TF_network_data.rds` to be in the `network_Rshiny` folder beside `app.R` when using its current relative path.
- Several scripts use relative paths. If a file-not-found error occurs, check the RStudio working directory and the relative paths near the top of the script.
