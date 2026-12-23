# Figure Results

This README describes the figure files in `7BBG1002_Group4/results/figures`. The folder contains the exported figures produced by the analysis scripts in `scripts/scripts_to_create_figures`.

## Figure files

| File | Figure or content | Source script | Notes |
| --- | --- | --- | --- |
| `EV4B_recreated.png` | EV4B-style table of coding mutations in evolved strains | `WGS_recreate_EV4B.R` | PNG image of the gene-by-strain mutation table. |
| `Figure_EV4C_RNAseq_only.pdf` | RNA-seq PCA | `PCA.Rmd` | Axis percentages are calculated from the PCA variance explained by each component. |
| `Up_and_Downregulated_Genes_After_Evolution.pdf` | Counts of upregulated and downregulated genes in F, Mz, and Sz evolved-versus-parental comparisons | `Up and Downregulated Genes After Evolution.Rmd` | Uses adjusted P < 0.05 and absolute log2 fold change >= 1. |
| `RNA-seq_only_pathway_plot.pdf` | RNA-seq pathway plot | `RNA_only_pathway.Rmd` | Bars show RNA-seq log2 fold changes; significance marks use adjusted P < 0.05 and absolute log2 fold change >= 1. |
| `FigureS4_RNA_only_GO_BP.pdf` | RNA-only GO Biological Process enrichment plot | `RNA_only_GO_BP.Rmd` | Shows significant GO BP terms for the six up/downregulated query sets. |
| `FigureS4_RNA_only_GO_BP_15.pdf` | GO BP plot with a 15-term display | `RNA_only_GO_BP_15.Rmd` | Keeps the 15 terms with the smallest minimum FDR across the six query sets for readability and report use. The full significant-term plot is available separately for appendix viewing. |
| `Figure5_RNA_WGS_network_13.pdf` | TF and WGS network approximation with up to 13 enriched TFs | `network_13.Rmd` | A more readable version intended for report use. STRING edges are displayed by evidence channel. The broader network is available separately for appendix or Shiny viewing. |
| `Figure5_RNA_WGS_network_whole.pdf` | Broader TF and WGS network approximation | `network_whole_prepare Rshiny.Rmd` | Uses the eligible enriched TF set without a top-13 cap; the interactive Shiny app can be used to inspect and filter the network. |

The paper describes STRING interaction evidence in its network figure but does not specify the software used to draw the network. R was selected for this reproduction, with Shiny used for interactive viewing.

## File formats and reproduction

`EV4B_recreated.png` is a raster image. The other figures are PDF files, which preserve vector graphics and text for scalable viewing and printing.

The scripts that create these figures are in `scripts/scripts_to_create_figures`. Their inputs, filters, and workflow notes are documented in that folder's README. All scripts in the figure-generation folder were run using R 4.6.1.
