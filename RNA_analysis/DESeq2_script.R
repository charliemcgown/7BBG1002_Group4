library(DESeq2)

# RNA-seq data directory
base <- "/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq_data"

# Sample accessions and their groups, in matching order
sample_info <- data.frame(
  sample = paste0("ERR", 4553381:4553400),
  group = c(
    "Chassis_F", "Chassis_F", "Chassis_F",
    "Chassis_Mz", "Chassis_Mz", "Chassis_Mz",
    "Chassis_Sz", "Chassis_Sz",
    "E_Chassis_F", "E_Chassis_F", "E_Chassis_F",
    "E_Chassis_Mz", "E_Chassis_Mz", "E_Chassis_Mz",
    "E_Chassis_Sz", "E_Chassis_Sz", "E_Chassis_Sz",
    "WT", "WT", "WT"
  ),
  stringsAsFactors = FALSE
)

# Display the number of samples in each group
print(table(sample_info$group))

samples <- sample_info$sample

# File paths to the HTSeq count files for each sample
files <- file.path(base, "htseq_results", samples, "counts.txt")

# Read gene IDs and read counts from each sample's HTSeq file
counts_list <- lapply(files, function(file) {
  x <- read.delim(
    file,
    header = FALSE,
    sep = "\t",
    stringsAsFactors = FALSE
  )
  
  # Remove HTSeq summary rows, such as __no_feature
  x <- x[!grepl("^__", x$V1), ]
  
  # Convert the count column to integers and use gene IDs as vector names
  setNames(as.integer(x$V2), x$V1)
})

# Use the first sample's gene order and reorder all sample vectors to match
genes <- names(counts_list[[1]])
counts_list <- lapply(counts_list, function(x) x[genes])

# Combine the sample count vectors as columns in a matrix
counts <- do.call(cbind, counts_list)
rownames(counts) <- genes
colnames(counts) <- samples
storage.mode(counts) <- "integer"

# Create sample group metadata and set row names to match the count matrix columns
metadata <- sample_info["group"]
rownames(metadata) <- sample_info$sample
metadata$group <- factor(metadata$group)

# Provide the count matrix, sample metadata, and model design to DESeq2
# Use group as an explanatory variable in the model
dds <- DESeqDataSetFromMatrix(
  countData = counts,
  colData = metadata,
  design = ~ group
)


# Retrieve the counts stored in dds, sum them across samples for each gene,
# and remove genes with zero counts across all samples
dds <- dds[rowSums(counts(dds)) > 0, ]

# Run DESeq2 to estimate size factors and dispersions, fit the model, and test for differences
dds <- DESeq(dds)

# Define the six group comparisons to extract
contrasts <- list(
  Chassis_F_vs_WT = c("group", "Chassis_F", "WT"),
  Chassis_Mz_vs_WT = c("group", "Chassis_Mz", "WT"),
  Chassis_Sz_vs_WT = c("group", "Chassis_Sz", "WT"),
  E_Chassis_F_vs_parent = c("group", "E_Chassis_F", "Chassis_F"),
  E_Chassis_Mz_vs_parent = c("group", "E_Chassis_Mz", "Chassis_Mz"),
  E_Chassis_Sz_vs_parent = c("group", "E_Chassis_Sz", "Chassis_Sz")
)

# Set and create the output directory
output_dir <- file.path(base, "deseq2_results")
dir.create(output_dir, showWarnings = FALSE)

# Extract the results for each comparison and write them to CSV files
for (name in names(contrasts)) {
  result <- as.data.frame(
    results(
      dds,
      contrast = contrasts[[name]],
      alpha = 0.1
    )
  )
  
  # Add gene IDs as a column
  result <- cbind(gene_id = rownames(result), result)
  
  # Save the results for the current comparison
  output_file <- file.path(output_dir, paste0(name, ".csv"))
  write.csv(result, output_file, row.names = FALSE)
}
