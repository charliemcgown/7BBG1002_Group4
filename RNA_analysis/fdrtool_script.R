# Set the RNA-seq data directory and the directory containing DESeq2 results
base <- "/scratch/grp/msc_appbio/cloud_computing_group_4/RNA-Seq_data"
input_dir <- file.path(base, "deseq2_results")

# Find the DESeq2 result files
deseq_files <- list.files(input_dir, pattern = "*.csv", full.names = TRUE)
basename(deseq_files)

library(fdrtool)

# Set the directory for the fdrtool results
output_dir <- file.path(base, "fdrtool_results")
dir.create(output_dir, showWarnings = FALSE)

for (file in deseq_files) {
  # Read the DESeq2 results table
  result <- read.csv(file, stringsAsFactors = FALSE)
  
  # Use only non-missing raw p-values for the fdrtool calculation
  valid <- !is.na(result$pvalue)
  
  fit_result <- fdrtool(
    result$pvalue[valid],
    statistic = "pvalue",
    plot = FALSE,
    verbose = FALSE
  )
  
  # Because lengths differ, direct assignment would error. So pre-create the column.
  result$fdrtool_FDR <- NA_real_
  result$fdrtool_FDR[valid] <- fit_result$qval
  # Flag genes with an fdrtool FDR below 0.1 as significantly differentially expressed
  result$significant_FDR_lt_0.1 <-
    !is.na(result$fdrtool_FDR) & result$fdrtool_FDR < 0.1
  # Save the full results table, including the original DESeq2 columns and added fdrtool columns
  output_file <- file.path(output_dir, basename(file))
  write.csv(result, output_file, row.names = FALSE)
}