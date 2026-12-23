# Interactive TF–WGS STRING Network

This README describes `7BBG1002_Group4/scripts/scripts_to_create_figures/network_Rshiny`, which contains the Shiny app for exploring the TF–WGS STRING network.

## App

[Open the interactive network](https://yanxinyang.shinyapps.io/network/)

The Shiny app provides an interactive way to inspect the network. Its RDS data bundle is prepared by `network_whole_prepare Rshiny.Rmd` and includes all enriched TFs that pass `FDR < 0.1` and `overlap > 0`; it is not limited to the top 13 TFs.

The paper describes STRING interaction evidence for its network figure but does not specify the software used to draw it. R was selected for this reproduction; the interactive version is implemented with R Shiny and `visNetwork`.

## Files

| File | Purpose |
| --- | --- |
| `app.R` | Defines the Shiny interface, filters the network, and displays selected-node details. |
| `TF_network_data.rds` | Full-network data bundle used by the app. It contains the eligible TF and WGS nodes, STRING evidence edges, WGS mutations, RNA-seq results, and gene-name mappings. |
| `network.Rproj` | RStudio project file for opening and running the app. |
| `rsconnect/shinyapps.io/yanxinyang/network.dcf` | Local `rsconnect` deployment record linking this project to its ShinyApps.io application. Keep this file when updating that deployment. |

## App controls

- Filter variant nodes by strain.
- Select STRING evidence channels and a combined-score range.
- Choose TF–TF, WGS variant–WGS variant, TF–WGS variant, or all connection types.
- Select node types or choose `All`.
- Search for a gene to focus on it and its directly connected neighbours.
- Click a node to display its RNA-seq and WGS details.

## Run locally

1. Open `network.Rproj` in RStudio.
2. Install the required packages if needed:

   ```r
   install.packages(c("shiny", "dplyr", "visNetwork"))
   ```

3. Open `app.R` and click **Run App**, or run this from the project directory:

   ```r
   shiny::runApp()
   ```

`TF_network_data.rds` must remain beside `app.R`; the app reads it with `readRDS("TF_network_data.rds")`.

