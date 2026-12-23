#
# This is a Shiny web application. You can run the application by clicking
# the 'Run App' button above.
#
# Find out more about building applications with Shiny here:
#
#    https://shiny.posit.co/
#

library(shiny)
library(dplyr)
#install.packages("visNetwork")
library(visNetwork)
# Load the saved network data bundle from the parent folder.
network_data <- readRDS("TF_network_data.rds")
# Extract the network nodes and STRING evidence edges.
nodes <- network_data$nodes
edges <- network_data$edges
# Extract the WGS mutation records and RNA-seq results.
mutations <- network_data$mutations
results <- network_data$results
# Extract the gene ID-to-name mapping table.
gene_names <- network_data$gene_names

# Add RNA-seq details for each mapped gene.
rna_info <- results %>%
  inner_join(gene_names, by = "gene_id") %>%
  mutate(
    gene_name = toupper(gene_name),
    rna_line = paste0(
      comparison,
      ": log2FC = ", round(log2FoldChange, 2),
      ", fdrtool FDR = ", signif(fdrtool_FDR, 3)
    )
  ) %>%
  group_by(gene_name) %>%
  summarise(
    rna_info = paste(unique(rna_line), collapse = "\n"),
    .groups = "drop"
  )

# Add WGS mutation details for each gene and evolved strain.
wgs_info <- mutations %>%
  mutate(
    gene = toupper(gene),
    wgs_line = paste0(
      run, ": ", type, " ",
      chrom, ":", pos, " ",
      ref, ">", alt,
      " (", effect, "; genotype ", genotype, ")"
    )
  ) %>%
  group_by(gene, strain) %>%
  summarise(
    wgs_info = paste(unique(wgs_line), collapse = "\n"),
    .groups = "drop"
  )

# Give each node an ID matching the STRING edge endpoint keys.
nodes <- nodes %>%
  mutate(
    node_type = if_else(variant_class == "TF", "TF", "Variant"),
    strain = if_else(node_type == "TF", NA_character_, group),
    id = paste(gene, strain, node_type, sep = "|"),
    label = gene
  ) %>%
  left_join(rna_info, by = c("gene" = "gene_name")) %>%
  left_join(wgs_info, by = c("gene", "strain")) %>%
  mutate(
    rna_info = if_else(is.na(rna_info), "No mapped RNA-seq result", rna_info),
    wgs_info = if_else(is.na(wgs_info), "No WGS variant record", wgs_info),
    title = paste0(
      "Gene: ", gene,
      "<br>Node type: ", node_type,
      "<br>Strain: ", if_else(is.na(strain), "All comparisons", strain),
      "<br>Variant: ", variant_class,
      "<br><br>RNA-seq:<br>", gsub("\n", "<br>", rna_info),
      "<br><br>WGS:<br>", gsub("\n", "<br>", wgs_info)
    ),
    shape = case_when(
      variant_class == "TF" ~ "diamond",
      variant_class == "Indel" ~ "dot",
      variant_class == "SNV" ~ "square",
      TRUE ~ "triangle"
    ),
    color.background = case_when(
      group == "Enriched TF" ~ "#E6E6E6",
      group == "E_Producer_F" ~ "#F5C46A",
      group == "E_Producer_Sz" ~ "#A7D6F5",
      group == "E_Producer_Mz" ~ "#A6D7B8",
      group == "E_Producer_FzG" ~ "#E3B0CF"
    ),
    color.border = "black",
    size = 25
  )

# Keep STRING evidence channels and their combined scores on each edge.
edges <- edges %>%
  mutate(
    from = node1_key,
    to = node2_key,
    edge_class = case_when(
      type1 == "TF" & type2 == "TF" ~ "TF-TF",
      type1 != type2 ~ "TF-variant",
      TRUE ~ "Variant-variant"
    ),
    title = paste0(evidence, "; STRING combined score = ", score),
    color = case_when(
      evidence == "Co-expression" ~ "#3A3A3A",
      evidence == "Co-occurrence" ~ "#CC79A7",
      evidence == "Experiments" ~ "#D55E00",
      evidence == "Curated databases" ~ "#0072B2",
      evidence == "Text mining" ~ "#009E73",
      evidence == "Gene neighborhood" ~ "#6F4C9B",
      evidence == "Gene fusion" ~ "#B8860B",
      TRUE ~ "#00A6D6"
    )
  )
# Define the node legend entries for TFs, WGS variants, and strains.
node_legend <- data.frame(
  id = seq_len(7),
  label = c(
    "Enriched TF",
    "Indel",
    "SNV",
    "E_Producer_F",
    "E_Producer_Sz",
    "E_Producer_Mz",
    "E_Producer_FzG"
  ),
  shape = c(
    "diamond", "dot", "square",
    "dot", "dot", "dot", "dot"
  ),
  color = c(
    "#E6E6E6", "#E6E6E6", "#E6E6E6",
    "#F5C46A", "#A7D6F5", "#A6D7B8", "#E3B0CF"
  )
)
# Define the STRING evidence legend entries and their display colours.
edge_legend <- data.frame(
  label = c(
    "Co-expression",
    "Experiments",
    "Curated databases",
    "Text mining",
    "Gene neighborhood",
    "Gene fusion",
    "Co-occurrence"
  ),
  color = c(
    "#3A3A3A", "#D55E00", "#0072B2", "#009E73",
    "#6F4C9B", "#B8860B", "#CC79A7"
  )
)
# Get the evidence types available in the edge data.
evidence_choices <- sort(unique(edges$evidence))
# Get the gene names available for the search control.
gene_choices <- sort(unique(nodes$gene))
# Get strain names from variant nodes, excluding the enriched TF group.
strain_choices <- sort(unique(
  nodes$group[nodes$group != "Enriched TF"]
))
# Get the node types available in the node data.
node_type_choices <- sort(unique(nodes$variant_class))

# Define UI for application that draws a histogram
ui <- fluidPage(

    # Application title
   titlePanel("RNA-seq and WGS STRING network"),

   # Arrange the strain filters beside the interactive network. 
   sidebarLayout(
     sidebarPanel(
       # Choose whether to show all strains or one evolved strain.
       selectInput(
         "strain",
         "Strain:",
         choices = c("All strains", strain_choices),
         selected = "All strains"
       ),
       # Let users show all STRING evidence channels or choose specific ones.
       checkboxGroupInput(
         "evidence",
         "STRING evidence types:",
         choices = c("All", evidence_choices),
         selected = "All"
       ),
       # Set the minimum and maximum STRING combined scores for visible edges.
       sliderInput(
         "score",
         "STRING score range:",
         min = 0,
         max = 1,
         value = c(0, 1),
         step = 0.05
       ),
       # Choose which types of network connections to display.
       radioButtons(
         "edge_scope",
         "Connection type:",
         choices = c(
           "TF–TF" = "tf_tf",
           "WGS variant–WGS variant" = "variant_variant",
           "TF–WGS variant" = "tf_variant",
           "All three types" = "all"
         ),
         selected = "all"
       ),
       # Let users show all node types or choose specific ones.
       checkboxGroupInput(
         "node_type",
         "Node type:",
         choices = c("All", node_type_choices),
         selected = "All"
       ),
       # Select a gene to focus the network on that gene and its neighbours.
       selectizeInput(
         "focus_gene",
         "Search gene and focus on its neighbours:",
         choices = c("All genes", gene_choices),
         selected = "All genes",
         options = list(placeholder = "Type a gene name")
       ),
       # Show details for the selected network node.
       h4("Selected node"),
       verbatimTextOutput("node_info")
     ),

     # Display the interactive STRING network.
     mainPanel(
       visNetworkOutput("network", height = "850px")
     )
   )
)

# Define server logic required to draw a histogram
server <- function(input, output, session) {
  # Render the network after applying the selected filters.
   output$network <- renderVisNetwork({
     # Use all STRING evidence channels when "All" is selected.
     selected_evidence <- if ("All" %in% input$evidence) {
       evidence_choices
     } else {
       input$evidence
     }
     # Use all node types when "All" is selected.
     selected_node_types <- if ("All" %in% input$node_type) {
       node_type_choices
     } else {
       input$node_type
     }
     # Keep nodes that match the selected node types and strain.
     visible_nodes <- nodes %>%
       filter(variant_class %in% selected_node_types) %>%
       filter(
         input$strain == "All strains" |
           (node_type == "Variant" & strain == input$strain)
       )
     # Keep edges that match the selected evidence channels and score range.
     visible_edges <- edges %>%
       filter(
         evidence %in% selected_evidence,
         score >= input$score[1],
         score <= input$score[2]
       )
     # Keep only TF–TF edges when that connection type is selected.
     if (input$edge_scope == "tf_tf") {
       visible_edges <- visible_edges %>%
         filter(type1 == "TF", type2 == "TF")
     }
     # Keep only WGS variant–WGS variant edges when selected.
     if (input$edge_scope == "variant_variant") {
       visible_edges <- visible_edges %>%
         filter(type1 != "TF", type2 != "TF")
     }
     # Keep only TF–WGS variant edges when selected.
     if (input$edge_scope == "tf_variant") {
       visible_edges <- visible_edges %>%
         filter(type1 != type2)
     }
     # Remove edges whose endpoint nodes are not currently visible.
     visible_edges <- visible_edges %>%
       filter(from %in% visible_nodes$id, to %in% visible_nodes$id)
     
     # Keep the selected gene and its directly connected neighbours.
     if (input$focus_gene != "All genes") {
       focus_ids <- visible_nodes$id[
         visible_nodes$gene == input$focus_gene
       ]
       # Collect the focused gene IDs and their directly connected neighbours.
       neighbour_ids <- unique(c(
         focus_ids,
         visible_edges$from[visible_edges$to %in% focus_ids],
         visible_edges$to[visible_edges$from %in% focus_ids]
       ))
       # Keep only the focused gene and its directly connected neighbours.
       visible_nodes <- visible_nodes %>%
         filter(id %in% neighbour_ids)
       # Keep only edges between the remaining visible nodes.
       visible_edges <- visible_edges %>%
         filter(from %in% neighbour_ids, to %in% neighbour_ids)
     }
     
     # Let the force-directed layout position the visible subnetwork.
     vis_nodes <- visible_nodes %>%
       select(-x, -y)
     # Build the network from the currently visible nodes and edges.
     visNetwork(vis_nodes, visible_edges) %>%
       # Set the appearance of node labels.
       visNodes(
         font = list(size = 20, face = "Arial")
       ) %>%
       # Let edge curves adjust as nodes move.
       visEdges(
         smooth = list(enabled = TRUE, type = "dynamic")
       ) %>%
       # Spread nodes apart and stabilize the force-directed layout.
       visPhysics(
         solver = "forceAtlas2Based",
         forceAtlas2Based = list(
           gravitationalConstant = -120,
           centralGravity = 0.005,
           springLength = 180,
           springConstant = 0.08,
           damping = 0.4,
           avoidOverlap = 1
         ),
         stabilization = list(
           enabled = TRUE,
           iterations = 1000,
           updateInterval = 100
         )
       ) %>%
       # Highlight the selected node and its nearest neighbour.
       visOptions(
         highlightNearest = list(enabled = TRUE, degree = 1, hover = TRUE)
       ) %>%
       # Enable the navigation buttons and keyboard controls.
       visInteraction(
         navigationButtons = TRUE,
         keyboard = TRUE
       ) %>%
       # Add the custom node and STRING evidence legends.
       visLegend(
         useGroups = FALSE,
         addNodes = node_legend,
         addEdges = edge_legend,
         position = "right",
         width = 0.25,
         main = "Legend"
       ) %>%
       # Send the selected node ID to Shiny when a node is clicked.
       visEvents(
         selectNode = paste0(
           "function(params) {",
           "Shiny.setInputValue('network_clicked', params.nodes[0],",
           "{priority: 'event'});",
           "}"
         )
       )
   })
   
   # Show RNA-seq and WGS details when a node is clicked.
   output$node_info <- renderPrint({
     # Wait until a network node has been clicked.
     req(input$network_clicked)
     # Find the clicked node and select the details to display.
     selected_node <- nodes %>%
       filter(id == input$network_clicked) %>%
       select(
         Gene = gene,
         Node_type = node_type,
         Strain = strain,
         Variant = variant_class,
         RNA_seq = rna_info,
         WGS = wgs_info
       )
   })
}

# Run the application 
shinyApp(ui = ui, server = server)
