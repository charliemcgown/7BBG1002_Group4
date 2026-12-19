# Recreate Fig EV4B (Genomics: mutations in CDS, evolved strains)
# Input: paper_genes_hom_coding.tsv (made by mutation_summary_wgs.sh)
# import dataset
library(readr)

mutations <- read_tsv("mutation_summary/paper_genes_hom_coding.tsv")
View(mutations)


# examine structure of the dataset

str(mutations)
nrow(mutations)
names(mutations)
head(mutations)
table(mutations$run)
table(mutations$gene)


# match each run to its paper strain

# ERR5533562, 566 and 591 are not in Fig EV4B so they are removed
mutations$strain <- NA
mutations$strain[mutations$run == "ERR5533561"] <- "E_Chassis_z"
mutations$strain[mutations$run == "ERR5533563"] <- "E_Producer_FzG"
mutations$strain[mutations$run == "ERR5533564"] <- "E_Producer_Sz"
mutations$strain[mutations$run == "ERR5533565"] <- "E_Producer_Sz"
mutations$strain[mutations$run == "ERR5533581"] <- "E_Producer_F"
mutations$strain[mutations$run == "ERR5533583"] <- "E_Producer_F"
mutations$strain[mutations$run == "ERR5533584"] <- "E_Producer_Mz"

mutations_clean <- mutations[!is.na(mutations$strain), ]
table(mutations_clean$strain)


# write protein changes in the paper's style

# "10I>10V" becomes "I10V"
# "frameshift at E218" becomes "E218fs"
# "285D>285VEEYD" becomes "D285>VEEYD"

pc <- mutations_clean$protein_change
mutations_clean$label <- pc

is_fs <- grepl("^frameshift at", pc)
is_single <- grepl("^[0-9]+[A-Z*]>[0-9]+[A-Z*]$", pc)
is_multi <- grepl("^[0-9]+[A-Z*]>[0-9]+.+$", pc) & !is_single

mutations_clean$label[is_fs] <- paste0(sub("frameshift at ", "", pc[is_fs]), "fs")
mutations_clean$label[is_single] <- sub("^([0-9]+)([A-Z*])>([0-9]+)([A-Z*])$", "\\2\\1\\4", pc[is_single])
mutations_clean$label[is_multi] <- sub("^([0-9]+)([A-Z*])>([0-9]+)(.+)$", "\\2\\1>\\4", pc[is_multi])

table(mutations_clean$label)


# build the gene x strain table

# columns in the paper's order
strains <- c("E_Producer_F", "E_Producer_Mz", "E_Producer_Sz", "E_Producer_FzG", "E_Chassis_z")
strain_cols <- c("#F28E2B", "#1B6B3A", "#4E8BD4", "#A8636B", "#8C8C8C")

# rows in the paper's order
# gene name in my data (KIC1 is the STE20 row, see footnote)
genes <- c("TOR1", "KIC1", "TRS85", "RTK1", "GLY1", "RPS3", "TDA9", "CTI6", "GCN5", "ERG5",
           "EAF5", "UBC8", "HOM3", "NMD2", "TUP1", "GDH1", "NMA111", "SCC2", "NAM7")
# label shown in the paper
gene_labels <- c("TOR1/2", "STE20*", "TRS85", "RTK1", "GLY1", "RPS3", "TDA9", "CTI6", "GCN5", "ERG5",
                 "EAF5", "UBC8", "HOM3", "NMD2", "TUP1", "GDH1/3", "Nma11", "Scc2", "Nam7")

ev4b <- matrix("", nrow = length(genes), ncol = length(strains),
               dimnames = list(gene_labels, strains))

for (i in 1:length(genes)) {
  for (j in 1:length(strains)) {
    found <- unique(mutations_clean$label[mutations_clean$gene == genes[i] &
                                            mutations_clean$strain == strains[j]])
    ev4b[i, j] <- paste(found, collapse = " / ")
  }
}

print(ev4b)
# empty cells = no homozygous coding change found (TDA9 row is empty)

dir.create("mutation_summary/EV4B", showWarnings = FALSE)
write.csv(ev4b, "mutation_summary/EV4B/EV4B_matrix.csv")


# draw the table

n_genes <- length(genes)
n_strains <- length(strains)
gene_width <- 1.7           # width of the gene name column
legend_top <- n_genes + 0.7 # top of the legend box

png("mutation_summary/EV4B/EV4B_recreated.png", width = 1100, height = 1750, res = 200)

par(mar = c(0.2, 0.2, 0.2, 0.2))
plot(NULL, xlim = c(-gene_width - 0.3, n_strains + 0.3), ylim = c(legend_top + 3.5, -3.5),
     axes = FALSE, xlab = "", ylab = "", xaxs = "i", yaxs = "i")

## outer frame and titles
rect(-gene_width - 0.2, -3.3, n_strains + 0.2, legend_top + 3.3, border = "grey30", lwd = 1.5)
text(-gene_width - 0.05, -2.6, "Genomics", adj = c(0, 0.5), font = 2, cex = 1.2)
text(n_strains / 2, -1.7, "Mutations in CDS - Evolved strains", font = 2, cex = 0.9)

## coloured strip above each strain column
for (j in 1:n_strains) {
  rect(j - 1, -1.1, j, -0.7, col = strain_cols[j], border = "grey30")}

## gene names and cells
for (i in 1:n_genes) {
  y_top <- i - 1
  y_bottom <- i
  y_mid <- (y_top + y_bottom) / 2
  
  rect(-gene_width, y_top, 0, y_bottom, border = "grey30")
  text(-gene_width + 0.08, y_mid, gene_labels[i], adj = c(0, 0.5), font = 4, cex = 0.85)  # bold italic
  
  for (j in 1:n_strains) {
    rect(j - 1, y_top, j, y_bottom, border = "grey30")
    txt <- ev4b[i, j]
    
    if (txt != "") {
      # long labels (NMD2) get a smaller font so they fit in the cell
      txt_size <- 0.72
      if (nchar(txt) > 8) txt_size <- 0.55
      
      # a single frameshift is written with an italic "fs", as in the paper
      if (grepl("fs$", txt) & !grepl("/", txt, fixed = TRUE)) {
        aa <- sub("fs$", "", txt)
        text(j - 0.5, y_mid, bquote(paste(.(aa), italic("fs"))), cex = txt_size)
      } else {
        text(j - 0.5, y_mid, txt, cex = txt_size)      }
    }
  }
}

## legend box
rect(-gene_width, legend_top, n_strains, legend_top + 2.4, border = "grey30")
legend_x <- c(-gene_width + 0.2, -gene_width + 0.2, 0.9, 0.9, 3.0)
legend_y <- c(legend_top + 0.75, legend_top + 1.65, legend_top + 0.75, legend_top + 1.65, legend_top + 1.2)

for (k in 1:n_strains) {
  rect(legend_x[k], legend_y[k] - 0.18, legend_x[k] + 0.3, legend_y[k] + 0.18,
       col = strain_cols[k], border = NA)
  text(legend_x[k] + 0.4, legend_y[k], strains[k], adj = c(0, 0.5), cex = 0.62)
}

## footnote
text(-gene_width + 0.05, legend_top + 2.85,
     "* annotated as KIC1 in the Ensembl release 49 CEN.PK113-7D GFF3",
     adj = c(0, 0.5), cex = 0.5)

dev.off()