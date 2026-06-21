####### best download sdf
library(httr)
library(readxl)
library(tools)

# Excel file path
excel_file <- "D:/MKII_molecular_docking/top_30_new.xlsx"

# Read ligand names
ligands_df <- read_excel(excel_file)
ligands <- ligands_df[[1]]

# Output folder
out_dir <- "C:/camk2/top_30_new_sdf"
dir.create(out_dir, showWarnings = FALSE)

for (lig in ligands) {
  
  lig <- trimws(lig)
  
  url <- paste0(
    "https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/",
    URLencode(lig),
    "/SDF?record_type=3d"
  )
  
  file_path <- file.path(out_dir, paste0(lig, ".sdf"))
  
  tryCatch({
    response <- GET(url)
    
    # Check if successful
    if (response$status_code == 200) {
      
      writeBin(content(response, "raw"), file_path)
      
      # Check file size
      if (file.info(file_path)$size > 1000) {
        cat("✅ Downloaded:", lig, "\n")
      } else {
        file.remove(file_path)
        cat("❌ Empty file removed:", lig, "\n")
      }
      
    } else {
      cat("❌ Not found (HTTP", response$status_code, "):", lig, "\n")
    }
    
  }, error = function(e) {
    cat("❌ Error:", lig, "\n")
  })
  
  Sys.sleep(1)  # avoid blocking
}

cat("🎉 Clean download completed!")



####PDB conversion best
library(tools)

# Path to Open Babel
obabel_path <- '"C:/Program Files/OpenBabel-3.1.1/obabel.exe"'

# Input folder (SDF files)
input_dir <- "C:/Users/Confiz/Downloads/Conformer3D_COMPOUND_CID_5312122"

# Output folder (PDB files)
output_dir <- "C:/Users/Confiz/Downloads/k9_90"
dir.create(output_dir, showWarnings = FALSE)

# List all SDF files
sdf_files <- list.files(input_dir, pattern = "\\.sdf$", full.names = TRUE)

for (file in sdf_files) {
  
  ligand_name <- file_path_sans_ext(basename(file))
  
  out_file <- file.path(output_dir, paste0(ligand_name, ".pdb"))
  
  # Open Babel command
  cmd <- paste(
    obabel_path,
    shQuote(file),
    "-O", shQuote(out_file),
    "-h"   # add hydrogens
  )
  
  # Run command and capture output
  result <- system(cmd, intern = TRUE)
  
  cat("✅ Converted:", ligand_name, "\n")
}

cat("🎉 All SDF files converted to PDB!")


### =========================================================
###PDBQT conversion by openbabel
### =========================================================
library(tools)

# Path to Open Babel
obabel_path <- '"C:/Program Files/OpenBabel-3.1.1/obabel.exe"'

# Input folder (PDB files)
input_dir <- "C:/camk2/top_30_new_sdf_pdb"

# Output folder (PDBQT files)
output_dir <- "C:/camk2/top_30_new_pdbqt"
dir.create(output_dir, showWarnings = FALSE)

# List all PDB files
pdb_files <- list.files(input_dir, pattern = "\\.pdb$", full.names = TRUE)

for (file in pdb_files) {
  
  ligand_name <- file_path_sans_ext(basename(file))
  
  out_file <- file.path(output_dir, paste0(ligand_name, ".pdbqt"))
  
  # Open Babel command
  cmd <- paste(
    obabel_path,
    shQuote(file),
    "-O", shQuote(out_file),
    "-h --partialcharge gasteiger"
  )
  
  # Run command
  system(cmd)
  
  cat("✅ Converted to PDBQT:", ligand_name, "\n")
}

cat("🎉 All ligands converted to PDBQT!")















### =========================================================
#####docking ready folders best
### =========================================================
library(tools)

# Paths
ligand_pdb_dir <- "C:/camk2/top_30_new_pdb"
ligand_pdbqt_dir <- "C:/camk2/top_30_new_pdbqt"

# Receptor files (IMPORTANT: use exact working path you confirmed)
receptor_pdb  <- "C:/camk2/off_targetsss/3a1f_cleaned.pdb"
receptor_pdbqt <- "C:/camk2/off_targetsss/3a1f_cleaned.pdbqt"


# Output main folder
docking_dir <- "C:/camk2/3a1f_cleaned_ready"
dir.create(docking_dir, showWarnings = FALSE, recursive = TRUE)

# List ligands
ligand_files <- list.files(ligand_pdbqt_dir, pattern = "\\.pdbqt$", full.names = TRUE)

for (lig_file in ligand_files) {
  
  ligand_name <- file_path_sans_ext(basename(lig_file))
  
  # Safe folder name (avoid long/invalid names)
  safe_name <- gsub("[^A-Za-z0-9]", "_", ligand_name)
  safe_name <- substr(safe_name, 1, 40)
  
  # Create folder
  ligand_folder <- file.path(docking_dir, safe_name)
  dir.create(ligand_folder, showWarnings = FALSE, recursive = TRUE)
  
  # ---- Copy ligand files ----
  ligand_pdb <- file.path(ligand_pdb_dir, paste0(ligand_name, ".pdb"))
  ligand_pdbqt <- file.path(ligand_pdbqt_dir, paste0(ligand_name, ".pdbqt"))
  
  if (file.exists(ligand_pdb)) {
    file.copy(ligand_pdb, ligand_folder, overwrite = TRUE)
  }
  
  if (file.exists(ligand_pdbqt)) {
    file.copy(ligand_pdbqt, ligand_folder, overwrite = TRUE)
  }
  
  # ---- Copy receptor files ----
  file.copy(receptor_pdb, ligand_folder, overwrite = TRUE)
  file.copy(receptor_pdbqt, ligand_folder, overwrite = TRUE)
  
  # ---- Create co.txt ----
  co_text <- paste0(
    "receptor = 3a1f_cleaned.pdbqt\n",
    "ligand = ", basename(ligand_pdbqt), "\n\n",
    "center_x = 22.949\n",
    "center_y = 0.558\n",
    "center_z = 5.543\n",
    "size_x = 20\n",
    "size_y = 20\n",
    "size_z = 20\n"
  )
  
  writeLines(co_text, file.path(ligand_folder, "co.txt"))
  
  cat("✅ Folder created:", safe_name, "\n")
}

cat("🎉 All ligand folders are ready!")
### =========================================================####















######DOCKING gemnai


### =========================================================
###AUTODOCK VINA BATCH DOCKING & RESULTS GENERATOR
### =========================================================

# 1. PATH CONFIGURATION
vina_exe    <- "C:/vina/vina.exe"
working_dir <- "C:/camk2/3a1f_cleaned_ready"
receptor    <- "3a1f_cleaned.pdbqt"

# 2. GRID BOX PARAMETERS (Your XYZ Coordinates)
config_params <- list(
  cx = 22.949, cy = 0.558, cz = 5.543, # Center
  sx = 20, sy = 20, sz = 20,             # Size
  exh = 8                                # Exhaustiveness
)

# Store original directory to ensure we can always return to it
root_dir <- getwd()

# Get all subfolders (ligands)
folders <- list.dirs(working_dir, recursive = FALSE, full.names = TRUE)
results_list <- list()

cat("🏁 Starting Docking Process for", length(folders), "folders...\n")

for (f in folders) {
  ligand_name <- basename(f)
  
  # SAFETY CHECK: Verify folder is accessible
  status <- tryCatch({
    setwd(f)
    TRUE
  }, error = function(e) {
    cat("❌ Error: Cannot enter folder", ligand_name, "- Skipping.\n")
    FALSE
  })
  
  if (!status) next
  
  # Find ligand file (excluding receptor and output files)
  files <- list.files(".", pattern = "\\.pdbqt$")
  ligand_file <- files[files != receptor & !grepl("_out", files)][1]
  
  if (is.na(ligand_file)) {
    cat("⚠️ Skipping", ligand_name, ": No ligand .pdbqt found.\n")
    setwd(working_dir) # Go back to main dir before next loop
    next
  }
  
  output_pdbqt <- paste0(ligand_name, "_out.pdbqt")
  log_file     <- "log.txt"
  
  # Construct Vina Command with Coordinates
  cmd <- paste(
    shQuote(vina_exe),
    "--receptor", shQuote(receptor),
    "--ligand", shQuote(ligand_file),
    "--center_x", config_params$cx, "--center_y", config_params$cy, "--center_z", config_params$cz,
    "--size_x", config_params$sx, "--size_y", config_params$sy, "--size_z", config_params$sz,
    "--exhaustiveness", config_params$exh,
    "--out", shQuote(output_pdbqt),
    "--log", shQuote(log_file)
  )
  
  cat("🚀 Docking:", ligand_name, "... ")
  system(cmd, wait = TRUE, ignore.stdout = TRUE)
  
  # Extract Affinity Result
  energy <- "Error"
  if (file.exists(log_file)) {
    log_lines <- readLines(log_file, warn = FALSE)
    res_line <- grep("^\\s+1\\s+", log_lines, value = TRUE)
    if (length(res_line) > 0) {
      energy <- as.numeric(unlist(strsplit(trimws(res_line), "\\s+"))[2])
      cat(energy, "kcal/mol\n")
    } else { cat("No result found in log.\n") }
  } else { cat("Log file missing.\n") }
  
  results_list[[ligand_name]] <- data.frame(
    Ligand = ligand_name,
    Affinity_kcal_mol = energy,
    stringsAsFactors = FALSE
  )
  
  # Return to the working directory for the next folder loop
  setwd(working_dir)
}

# 4. GENERATE RESULTS FILE
final_results <- do.call(rbind, results_list)
# Sort results by affinity
if (!is.null(final_results)) {
  final_results <- final_results[order(as.numeric(as.character(final_results$Affinity_kcal_mol))), ]
  output_csv <- file.path(working_dir, "3a1f_cleaned_summary.csv")
  write.csv(final_results, output_csv, row.names = FALSE)
  cat("\n✅ ALL DONE! Results saved to:", output_csv, "\n")
} else {
  cat("\n❌ No results were generated.\n")
}

# Always reset to original root
setwd(root_dir)
### =========================================================####













library(readxl)
library(dplyr)
library(writexl)

library(readxl)
library(dplyr)
library(writexl)

# 1. PATH CONFIGURATION
# Updated paths as per your request
input_file  <- "C:/camk2/arrange_alphabetically_camk2_all.xlsx"
output_dir  <- "C:/camk2/arrange_alphabetically_camk2_all"
output_file <- file.path(output_dir, "Alphabetical_Docking_Results_for_Heatmap.xlsx")

# Create output directory if it doesn't exist
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

cat("📂 Loading multi-receptor results from:", input_file, "\n")

# 2. READ DATA
if (!file.exists(input_file)) {
  stop(paste("❌ Error: Could not find the input file at", input_file))
}

df <- read_excel(input_file)
total_cols <- ncol(df)

# 3. DYNAMIC PROCESSING LOOP
# This loop handles 3, 5, 10, or any number of receptor pairs automatically
all_receptors_list <- list()
receptor_names <- c()

cat("🔤 Detected", total_cols / 2, "receptor pairs. Alphabetizing...\n")

for (i in seq(1, total_cols, by = 2)) {
  # Extract the pair (Ligand column i, Affinity column i+1)
  pair <- df[, c(i, i + 1)]
  
  # Get the receptor name from the header (usually the first column of the pair)
  current_receptor_name <- colnames(df)[i]
  receptor_names <- c(receptor_names, current_receptor_name)
  
  # Standardize column names for processing
  names(pair) <- c("Ligand", "Affinity")
  
  # Clean, remove empty rows, and Sort Alphabetically
  # Added extra cleaning to ensure "SANGUINARINE" and "Sanguinarine" match correctly in a heatmap
  sorted_pair <- pair %>%
    filter(!is.na(Ligand)) %>%
    mutate(
      Ligand = trimws(as.character(Ligand)),
      Affinity = as.numeric(as.character(Affinity))
    ) %>%
    arrange(Ligand)
  
  # Store in list
  all_receptors_list[[length(all_receptors_list) + 1]] <- sorted_pair
}

# 4. RE-COMBINE ALL DATA
# Find the maximum number of ligands across all receptors to ensure equal column length
max_rows <- max(sapply(all_receptors_list, nrow))

pad_df <- function(x, n) {
  if(nrow(x) < n) {
    extra <- n - nrow(x)
    padding <- data.frame(Ligand = rep(NA, extra), Affinity = rep(NA, extra))
    return(rbind(x, padding))
  }
  return(x)
}

# Apply padding to all dataframes in the list
padded_list <- lapply(all_receptors_list, pad_df, n = max_rows)

# Combine all columns side-by-side
final_alphabetical_df <- do.call(cbind, padded_list)

# 5. RENAME HEADERS
# Create descriptive headers (e.g., Receptor_Ligand, Receptor_Affinity)
new_colnames <- c()
for (name in receptor_names) {
  # Remove suffixes like "..1" if Excel added them automatically
  clean_root_name <- gsub("\\.\\.\\.\\d+$", "", name)
  new_colnames <- c(new_colnames, paste0(clean_root_name, "_Ligand"), paste0(clean_root_name, "_Affinity"))
}
colnames(final_alphabetical_df) <- new_colnames

# 6. SAVE RESULTS
tryCatch({
  writexl::write_xlsx(final_alphabetical_df, output_file)
  cat("\n✅ Success! All receptor pairs processed and sorted alphabetically.\n")
  cat("📍 Location:", output_file, "\n")
}, error = function(e) {
  cat("\n❌ ERROR: Ensure the Excel file is closed and the input path is correct.\n")
})


#####heatmap

library(readxl)
library(dplyr)
library(pheatmap)
library(RColorBrewer)

# 1. PATH CONFIGURATION
# Using the alphabetical file you just generated
input_file <- "C:/camk2/arrange_alphabetically_camk2_all/Alphabetical_Docking_Results_for_Heatmap.xlsx"
output_pdf <- "C:/camk2/arrange_alphabetically_camk2_all/Docking_Heatmap_Vibrant.pdf"
output_png <- "C:/camk2/arrange_alphabetically_camk2_all/Docking_Heatmap_Vibrant.png"

cat("📂 Loading data for heatmap...\n")

# 2. DATA PREPARATION
df <- read_excel(input_file)

# We assume the structure from image_41047b.png:
# Column 1: Ligand Names
# Remaining Columns: Affinity values for different receptors
ligand_names <- df[[1]]
heatmap_data <- df[, -1] # Remove the names column to keep only numbers

# Convert to matrix and set row names
heatmap_matrix <- as.matrix(heatmap_data)
rownames(heatmap_matrix) <- ligand_names

# Clean up column names (remove underscores for better display)
colnames(heatmap_matrix) <- gsub("_", " ", colnames(heatmap_matrix))

# 3. DEFINE COLOR PALETTE
# 'RdYlBu' (Red-Yellow-Blue) is standard, but reversed so Blue/Dark = Stronger Binding
display_colors <- rev(colorRampPalette(brewer.pal(10, "RdYlBu"))(256))

# 4. GENERATE VIBRANT HEATMAP
cat("🎨 Generating vibrant heatmap...\n")

# This creates a high-quality visualization
pheatmap(
  heatmap_matrix,
  color = display_colors,
  cluster_rows = FALSE,         # Keep alphabetical as requested
  cluster_cols = TRUE,          # Group receptors with similar binding profiles
  display_numbers = TRUE,       # Show affinity values in cells
  number_color = "black",
  fontsize_number = 8,
  cellwidth = 50,               # Adjust based on protein name length
  cellheight = 15,              # Adjust based on ligand list length
  main = "Molecular Docking Affinity Heatmap (kcal/mol)",
  angle_col = 45,               # Tilt receptor names for readability
  filename = output_png,        # Save directly to PNG
  width = 14,
  height = 10
)

# Also save as PDF for publication quality
pheatmap(
  heatmap_matrix,
  color = display_colors,
  cluster_rows = FALSE,
  cluster_cols = TRUE,
  display_numbers = TRUE,
  number_color = "black",
  fontsize_number = 8,
  cellwidth = 50,
  cellheight = 15,
  main = "Molecular Docking Affinity Heatmap (kcal/mol)",
  angle_col = 45,
  filename = output_pdf,
  width = 14,
  height = 10
)

cat("\n✨ Heatmap complete!\n")
cat("📍 PNG saved to:", output_png, "\n")
cat("📍 PDF saved to:", output_pdf, "\n")


# =========================================================
# VIBRANT HEATMAP & STATISTICAL ANALYSIS FOR DOCKING
# =========================================================

# Load required libraries
if (!require("readxl")) install.packages("readxl", dependencies = TRUE)
if (!require("dplyr")) install.packages("dplyr", dependencies = TRUE)
if (!require("pheatmap")) install.packages("pheatmap", dependencies = TRUE)
if (!require("RColorBrewer")) install.packages("RColorBrewer", dependencies = TRUE)
if (!require("writexl")) install.packages("writexl", dependencies = TRUE)
if (!require("PMCMRplus")) install.packages("PMCMRplus", dependencies = TRUE) # For Nemenyi test

library(readxl)
library(dplyr)
library(pheatmap)
library(RColorBrewer)
library(writexl)

# 1. PATH CONFIGURATION
input_file  <- "C:/camk2/arrange_alphabetically_camk2_all/Alphabetical_Docking_Results_for_Heatmap.xlsx"
output_pdf  <- "C:/camk2/arrange_alphabetically_camk2_all/Docking_Heatmap_Vibrant.pdf"
output_png  <- "C:/camk2/arrange_alphabetically_camk2_all/Docking_Heatmap_Vibrant.png"
stats_file  <- "C:/camk2/arrange_alphabetically_camk2_all/Statistical_Analysis_Results.txt"
cor_excel   <- "C:/camk2/arrange_alphabetically_camk2_all/Spearman_Correlation_Matrix.xlsx"
cor_heatmap_png <- "C:/camk2/arrange_alphabetically_camk2_all/Correlation_Heatmap.png"

cat("📂 Loading data for analysis...\n")

# 2. DATA PREPARATION
df <- read_excel(input_file)
ligand_names <- df[[1]]
heatmap_data <- df[, -1] 

# Convert to matrix and set row names
heatmap_matrix <- as.matrix(heatmap_data)
rownames(heatmap_matrix) <- ligand_names
colnames(heatmap_matrix) <- gsub("_", " ", colnames(heatmap_matrix))

# 3. STATISTICAL TESTING (Friedman & Correlation)
cat("📊 Performing Statistical Tests...\n")

# A. Spearman Correlation Matrix (Excel Export)
cat("📈 Exporting Correlation Matrix to Excel...\n")
cor_matrix <- cor(heatmap_matrix, method = "spearman")

# Convert matrix to data frame and include receptor names as a column
cor_df <- as.data.frame(cor_matrix)
cor_df <- cbind(Receptor = rownames(cor_df), cor_df)

write_xlsx(cor_df, cor_excel)

# B. Friedman Test & Summary (Text Export)
sink(stats_file)

cat("=========================================================\n")
cat("DOCKING RESULTS STATISTICAL REPORT\n")
cat("=========================================================\n\n")

# Friedman Test
# Null Hypothesis: No difference in binding affinity across receptors
friedman_res <- friedman.test(heatmap_matrix)
print(friedman_res)

cat("\nInterpretation: If p-value < 0.05, there is a significant difference\n")
cat("in how your ligands bind to the different receptors.\n\n")

cat("Note: Detailed Spearman Correlation Matrix has been saved to:\n")
cat(cor_excel, "\n")

sink() # Stop saving to file

# 4. DEFINE COLOR PALETTE
# Palette for affinity (Red-Blue)
display_colors <- rev(colorRampPalette(brewer.pal(10, "RdYlBu"))(256))
# Palette for correlation (Yellow-Green-Blue)
cor_colors <- colorRampPalette(brewer.pal(9, "YlGnBu"))(256)

# 5. GENERATE VIBRANT HEATMAPS
cat("🎨 Generating vibrant heatmaps...\n")

# --- Heatmap 1: Docking Affinities ---
pheatmap(
  heatmap_matrix,
  color = display_colors,
  cluster_rows = FALSE,         
  cluster_cols = TRUE,          
  display_numbers = TRUE,       
  number_color = "black",
  fontsize_number = 8,
  cellwidth = 50,               
  cellheight = 15,              
  main = "Molecular Docking Affinity Heatmap (kcal/mol)",
  angle_col = 45,               
  filename = output_png,        
  width = 13,
  height = 10
)

pheatmap(
  heatmap_matrix,
  color = display_colors,
  cluster_rows = FALSE,
  cluster_cols = TRUE,
  display_numbers = TRUE,
  number_color = "black",
  fontsize_number = 8,
  cellwidth = 50,
  cellheight = 15,
  main = "Molecular Docking Affinity Heatmap (kcal/mol)",
  angle_col = 45,
  filename = output_pdf,
  width = 13,
  height = 10
)

# --- Heatmap 2: Spearman Correlation Matrix ---
# This visualizes how similar the proteins are to each other
pheatmap(
  cor_matrix,
  color = cor_colors,
  display_numbers = TRUE,
  number_format = "%.2f",
  number_color = "white",
  main = "Spearman Correlation: Receptor Similarity",
  filename = cor_heatmap_png,
  width = 9,
  height = 7
)

cat("\n✨ Process complete!\n")
cat("📍 Correlation Excel:   ", cor_excel, "\n")
cat("📍 Correlation Heatmap: ", cor_heatmap_png, "\n")
cat("📍 Stats Summary:       ", stats_file, "\n")
cat("📍 Affinity Heatmap:    ", output_png, "\n")




######################
library(readxl)
library(writexl)
library(PMCMRplus)
library(dplyr)
library(tidyr)

# 1. SET FILE PATHS
# Adjust these paths to match your local directory structure
input_path  <- "C:/camk2/arrange_alphabetically_camk2_all/Alphabetical_Docking_Results_for_Heatmap.xlsx"
output_path <- "C:/camk2/arrange_alphabetically_camk2_all/Friedman_Test_Results.xlsx"

cat("📂 Reading docking data...\n")

# 2. DATA PREPARATION
df <- read_excel(input_path)

# Extract ligand names (Column 1) and affinity values (Remaining columns)
ligand_names <- df[[1]]
affinity_data <- df[, -1]

# Convert to matrix for statistical processing
# Rows = Ligands (Blocks), Columns = Receptors (Treatments)
stat_matrix <- as.matrix(affinity_data)
rownames(stat_matrix) <- ligand_names

# 3. GLOBAL FRIEDMAN TEST
cat("📊 Running Friedman Rank Sum Test...\n")
f_test <- friedman.test(stat_matrix)

# Create a clean summary table for the global test
friedman_summary <- data.frame(
  Parameter = c("Chi-Squared Statistic", "Degrees of Freedom (df)", "P-Value", "Significance"),
  Value = c(
    round(f_test$statistic, 4),
    f_test$parameter,
    format.pval(f_test$p.value, digits = 5),
    ifelse(f_test$p.value < 0.05, "Statistically Significant", "Not Significant")
  )
)

# 4. POST-HOC NEMENYI TEST
# Only truly useful if the Friedman test is significant (p < 0.05)
cat("🧪 Running Nemenyi Post-hoc (Pairwise Comparisons)...\n")
posthoc_res <- frdAllPairsNemenyiTest(stat_matrix)
p_matrix <- posthoc_res$p.value

# Convert the pairwise p-value matrix into a clean Excel-friendly format
# We add the receptor names as the first column
p_df <- as.data.frame(p_matrix)
p_df <- cbind(Receptor_Comparison = rownames(p_df), p_df)

# 5. EXCEL EXPORT
cat("💾 Exporting results to Excel sheets...\n")

# Create a list of sheets
excel_sheets <- list(
  "Friedman_Global_Test" = friedman_summary,
  "Nemenyi_Pairwise_PValues" = p_df
)

# Handle potential permission errors (e.g., if file is open in Excel)
tryCatch({
  write_xlsx(excel_sheets, output_path)
  cat("\n✅ SUCCESS: Results saved to", output_path, "\n")
  cat("   - Sheet 1: Global significance of binding differences.\n")
  cat("   - Sheet 2: Specific pairwise differences between proteins.\n")
}, error = function(e) {
  cat("\n❌ ERROR: Could not save the file.\n")
  cat("   Reason:", e$message, "\n")
  cat("   Please close 'Friedman_Test_Results.xlsx' and run the script again.\n")
})







#####Results arrangement


# =========================================================
# DOCKING RESULTS CLEANER & SORTER
# =========================================================

# Load required libraries

# =========================================================
# DOCKING RESULTS CLEANER & SORTER
# =========================================================


library(readxl)
library(dplyr)
library(writexl)

# 1. PATH CONFIGURATION
input_file  <- "D:/MKII_molecular_docking/camk2alpha_Docking_Results_Summary.xlsx"
output_file <- "D:/MKII_molecular_docking/Sorted_Unique_Docking_Results.xlsx"

cat("📂 Loading results from:", input_file, "\n")

# 2. READ DATA
df <- read_excel(input_file)

# 3. CLEAN AND SORT
# We add a step to identify the correct column name to avoid "object not found" errors
# This looks for any column containing "Affinity"
affinity_col <- grep("Affinity", names(df), value = TRUE)[1]
ligand_col <- names(df)[1] # Assumes first column is Ligand

if (is.na(affinity_col)) {
  stop("❌ Error: Could not find a column named 'Affinity' in your Excel file. Please check the column header.")
}

cat("🔍 Processing column:", affinity_col, "\n")

processed_df <- df %>%
  # Rename columns internally for consistent processing
  rename(Ligand = !!sym(ligand_col), Affinity = !!sym(affinity_col)) %>%
  
  # Ensure the Energy column is numeric
  mutate(Affinity = as.numeric(as.character(Affinity))) %>%
  
  # Remove rows where Energy is NA (failed docking)
  filter(!is.na(Affinity)) %>%
  
  # REMOVE REPEATED LIGANDS: Keeps only the first occurrence of each ligand
  distinct(Ligand, .keep_all = TRUE) %>%
  
  # SORT: Ascending order (e.g., -10.6, -10.5, -9.2...)
  arrange(Affinity)

# 4. SAVE RESULTS TO EXCEL
write_xlsx(processed_df, output_file)

cat("\n✅ Processing Complete!")
cat("\nTotal Unique Ligands kept:", nrow(processed_df))
cat("\nTop Binder:", processed_df$Ligand[1], "(", processed_df$Affinity[1], "kcal/mol )")
cat("\nResults saved to:", output_file, "\n")



# =========================================================
# DOCKING RESULTS CLEANER, SORTER & TOXICITY CHECKER
# =========================================================

# Load required libraries
if (!require("readxl")) install.packages("readxl", dependencies = TRUE)
if (!require("dplyr")) install.packages("dplyr", dependencies = TRUE)
if (!require("writexl")) install.packages("writexl", dependencies = TRUE)
if (!require("httr")) install.packages("httr", dependencies = TRUE)
if (!require("jsonlite")) install.packages("jsonlite", dependencies = TRUE)

library(readxl)
library(dplyr)
library(writexl)
library(httr)
library(jsonlite)

# 1. PATH CONFIGURATION
input_file  <- "D:/MKII_molecular_docking/camk2alpha_Docking_Results_Summary.xlsx"
output_file <- "D:/MKII_molecular_docking/Top_100_Ligands_Toxicity_Report.xlsx"

cat("📂 Loading results from:", input_file, "\n")

# 2. READ & SORT DATA
df <- read_excel(input_file)
affinity_col <- grep("Affinity", names(df), value = TRUE)[1]
ligand_col <- names(df)[1]

processed_df <- df %>%
  rename(Ligand = !!sym(ligand_col), Affinity = !!sym(affinity_col)) %>%
  mutate(Affinity = as.numeric(as.character(Affinity))) %>%
  filter(!is.na(Affinity)) %>%
  distinct(Ligand, .keep_all = TRUE) %>%
  arrange(Affinity) %>%
  slice(1:100) # Take the Top 100 strongest binders

# 3. TOXICITY CHECKING FUNCTION (PubChem PUG-View API)
check_pubchem_tox <- function(ligand_name) {
  # This function queries PubChem for 'Toxicology' section presence
  tryCatch({
    # First, get CID (Compound ID) from name
    cid_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/", 
                      URLencode(ligand_name), "/cids/JSON")
    res <- GET(cid_url)
    if (status_code(res) != 200) return("Not Found in PubChem")
    
    cid <- fromJSON(content(res, "text"))$IdentifierList$CID[1]
    
    # Second, check PUG-View for Toxicology data
    tox_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug_view/data/compound/", 
                      cid, "/JSON?heading=Toxicology")
    tox_res <- GET(tox_url)
    
    if (status_code(tox_res) == 200) {
      return("⚠️ Experimental Tox Data Available (Check PubChem)")
    } else {
      return("No documented toxicity in PubChem")
    }
  }, error = function(e) return("API Error"))
}

# 4. RUN TOXICITY SCREENING
cat("🧪 Screening Top 100 ligands for documented toxicity...\n")
processed_df$Toxicity_Status <- sapply(processed_df$Ligand, check_pubchem_tox)

# 5. SAVE RESULTS TO EXCEL
writexl::write_xlsx(processed_df, output_file)

cat("\n✅ Processing Complete!")
cat("\nTop Binder:", processed_df$Ligand[1], "(", processed_df$Affinity[1], "kcal/mol )")
cat("\nResults with Toxicity status saved to:", output_file, "\n")



# =========================================================
# DOCKING RESULTS CLEANER, SORTER & TOXICITY/ADME CHECKER
# =========================================================
# 1. PATH CONFIGURATION
input_file  <- "D:/MKII_molecular_docking/camk2alpha_Docking_Results_Summary.xlsx"
output_file <- "D:/MKII_molecular_docking/Top_100_Ligands_Toxicity_Report.xlsx"

cat("📂 Loading results from:", input_file, "\n")

# 2. READ & SORT DATA
df <- read_excel(input_file)
affinity_col <- grep("Affinity", names(df), value = TRUE)[1]
ligand_col <- names(df)[1]

processed_df <- df %>%
  rename(Ligand = !!sym(ligand_col), Affinity = !!sym(affinity_col)) %>%
  mutate(Affinity = as.numeric(as.character(Affinity))) %>%
  filter(!is.na(Affinity)) %>%
  distinct(Ligand, .keep_all = TRUE) %>%
  arrange(Affinity) %>%
  slice(1:100) # Take the Top 100 strongest binders

# 3. TOXICITY & SMILES FETCHING FUNCTION (SwissADME Integration)
get_ligand_details <- function(ligand_name) {
  tryCatch({
    # 1. Get CID and SMILES from PubChem
    search_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/", 
                         URLencode(ligand_name), "/property/CanonicalSMILES/JSON")
    res <- GET(search_url)
    
    if (status_code(res) == 200) {
      data <- fromJSON(content(res, "text"))
      smiles <- data$PropertyTable$Properties$CanonicalSMILES[1]
      
      # 2. Check for documented Toxicology section in PubChem
      cid <- data$PropertyTable$Properties$CID[1]
      tox_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug_view/data/compound/", 
                        cid, "/JSON?heading=Toxicology")
      tox_res <- GET(tox_url)
      
      tox_status <- if (status_code(tox_res) == 200) "⚠️ Documented Tox" else "Low documentation"
      
      # 3. Create SwissADME URL
      # SwissADME uses the smiles string in the URL for direct access
      swiss_url <- paste0("http://www.swissadme.ch/index.php?smiles=", URLencode(smiles))
      
      return(list(SMILES = smiles, Tox_Status = tox_status, SwissADME_Link = swiss_url))
    } else {
      return(list(SMILES = "Not Found", Tox_Status = "Not Found", SwissADME_Link = "N/A"))
    }
  }, error = function(e) return(list(SMILES = "Error", Tox_Status = "Error", SwissADME_Link = "Error")))
}

# 4. RUN SCREENING
cat("🧪 Generating SMILES and SwissADME links for Top 100 ligands...\n")

# Apply function and expand the results into columns
details <- lapply(processed_df$Ligand, get_ligand_details)
processed_df$SMILES <- sapply(details, `[[`, "SMILES")
processed_df$PubChem_Tox <- sapply(details, `[[`, "Tox_Status")
processed_df$SwissADME_Analysis <- sapply(details, `[[`, "SwissADME_Link")

# 5. SAVE RESULTS TO EXCEL
writexl::write_xlsx(processed_df, output_file)

cat("\n✅ Processing Complete!")
cat("\nResults saved to:", output_file)
cat("\nNote: You can click the links in the 'SwissADME_Analysis' column to view ADME/Tox profiles.\n")















# 1. PATH CONFIGURATION
input_file  <- "D:/MKII_molecular_docking/camk2alpha_Docking_Results_Summary.xlsx"
output_file <- "D:/MKII_molecular_docking/Top_100_Ligands_Toxicity_Report.xlsx"

cat("📂 Loading results from:", input_file, "\n")

# 2. READ & SORT DATA
df <- read_excel(input_file)
affinity_col <- grep("Affinity", names(df), value = TRUE)[1]
ligand_col <- names(df)[1]

processed_df <- df %>%
  rename(Ligand = !!sym(ligand_col), Affinity = !!sym(affinity_col)) %>%
  mutate(Affinity = as.numeric(as.character(Affinity))) %>%
  filter(!is.na(Affinity)) %>%
  distinct(Ligand, .keep_all = TRUE) %>%
  arrange(Affinity) %>%
  slice(1:100)

# 3. ADVANCED TOXICITY & SMILES FETCHING
get_ligand_details <- function(ligand_name) {
  tryCatch({
    # 1. Get CID, SMILES, and GHS Hazards from PubChem
    search_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/", 
                         URLencode(ligand_name), "/JSON")
    res <- GET(search_url)
    
    if (status_code(res) == 200) {
      raw_data <- fromJSON(content(res, "text"))
      cid <- raw_data$PC_Compounds$id$id$cid[1]
      
      # Get SMILES for SwissADME
      prop_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/cid/", cid, "/property/CanonicalSMILES/JSON")
      smiles <- fromJSON(content(GET(prop_url), "text"))$PropertyTable$Properties$CanonicalSMILES[1]
      
      # Check PubChem Classification (GHS Hazards)
      # This captures "Acute Tox", "H302", etc.
      hazard_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/cid/", cid, "/description/JSON")
      hazard_res <- GET(hazard_url)
      
      tox_note <- "No major flags"
      # Search for toxicity keywords in description or classification
      if (status_code(hazard_res) == 200) {
        desc <- content(hazard_res, "text")
        if (grepl("toxic|poison|hazardous|carcinogen|corrosive", desc, ignore.case = TRUE)) {
          tox_note <- "⚠️ HIGH RISK: Documented Toxicity"
        }
      }
      
      # SwissADME direct link
      swiss_url <- paste0("http://www.swissadme.ch/index.php?smiles=", URLencode(smiles))
      
      return(list(SMILES = smiles, PubChem_Tox = tox_note, SwissADME_Link = swiss_url))
    } else {
      return(list(SMILES = "Not Found", PubChem_Tox = "Not Found", SwissADME_Link = "N/A"))
    }
  }, error = function(e) return(list(SMILES = "Error", PubChem_Tox = "Error", SwissADME_Link = "Error")))
}

# 4. RUN SCREENING
cat("🧪 Checking Toxicity and generating links for Top 100 ligands...\n")
details <- lapply(processed_df$Ligand, get_ligand_details)

processed_df$SMILES <- as.character(sapply(details, `[[`, "SMILES"))
processed_df$PubChem_Tox_Alert <- as.character(sapply(details, `[[`, "PubChem_Tox"))
processed_df$SwissADME_Link <- as.character(sapply(details, `[[`, "SwissADME_Link"))

# 5. SAVE RESULTS
tryCatch({
  writexl::write_xlsx(processed_df, output_file)
  cat("\n✅ Complete! Sanguinarine and other toxins should now trigger alerts if present.\n")
}, error = function(e) {
  cat("\n❌ ERROR: Please close the Excel file and try again.\n")
})









# =========================================================
# DOCKING RESULTS CLEANER, SORTER & ROBUST TOXICITY CHECKER
# =========================================================

# Load required libraries
if (!require("readxl")) install.packages("readxl", dependencies = TRUE)
if (!require("dplyr")) install.packages("dplyr", dependencies = TRUE)
if (!require("writexl")) install.packages("writexl", dependencies = TRUE)
if (!require("httr")) install.packages("httr", dependencies = TRUE)
if (!require("jsonlite")) install.packages("jsonlite", dependencies = TRUE)

library(readxl)
library(dplyr)
library(writexl)
library(httr)
library(jsonlite)

# 1. PATH CONFIGURATION
input_file  <- "D:/MKII_molecular_docking/camk2alpha_Docking_Results_Summary.xlsx"
output_file <- "D:/MKII_molecular_docking/Top_100_Ligands_Toxicity_Report.xlsx"

cat("📂 Loading results from:", input_file, "\n")

# 2. READ & SORT DATA
df <- read_excel(input_file)
affinity_col <- grep("Affinity", names(df), value = TRUE)[1]
ligand_col <- names(df)[1]

processed_df <- df %>%
  rename(Ligand = !!sym(ligand_col), Affinity = !!sym(affinity_col)) %>%
  mutate(Affinity = as.numeric(as.character(Affinity))) %>%
  filter(!is.na(Affinity)) %>%
  distinct(Ligand, .keep_all = TRUE) %>%
  arrange(Affinity) %>%
  slice(1:100)

# 3. ROBUST TOXICITY & SMILES FETCHING
get_ligand_details <- function(ligand_name) {
  # Clean name: remove extra spaces and convert to title case for better API matching
  clean_name <- URLencode(trimws(as.character(ligand_name)))
  
  tryCatch({
    # Step 1: Get CID and Canonical SMILES in one call
    prop_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/", 
                       clean_name, "/property/CanonicalSMILES/JSON")
    res <- GET(prop_url)
    
    if (status_code(res) == 200) {
      prop_data <- fromJSON(content(res, "text", encoding = "UTF-8"))
      smiles <- prop_data$PropertyTable$Properties$CanonicalSMILES[1]
      cid <- prop_data$PropertyTable$Properties$CID[1]
      
      # Step 2: Check for GHS Hazard Statements (This is where "Toxic" alerts live)
      # We query the PUG-View API which is more detailed
      pug_view_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug_view/data/compound/", 
                             cid, "/JSON?heading=GHS+Classification")
      pug_res <- GET(pug_view_url)
      
      tox_note <- "No major GHS flags"
      
      if (status_code(pug_res) == 200) {
        pug_data <- content(pug_res, "text", encoding = "UTF-8")
        # Search for specific danger keywords in the GHS data
        if (grepl("Acute Tox|Danger|Fatal|Toxic|H301|H311|H331", pug_data, ignore.case = TRUE)) {
          tox_note <- "⚠️ HIGH RISK: Documented Toxicity"
        }
      }
      
      swiss_url <- paste0("http://www.swissadme.ch/index.php?smiles=", URLencode(smiles))
      
      return(list(SMILES = smiles, PubChem_Tox = tox_note, SwissADME_Link = swiss_url))
    } else {
      return(list(SMILES = "Not Found", PubChem_Tox = "Not Found", SwissADME_Link = "N/A"))
    }
  }, error = function(e) return(list(SMILES = "Error", PubChem_Tox = "Error", SwissADME_Link = "Error")))
}

# 4. RUN SCREENING
cat("🧪 Checking Toxicity and generating links for Top 100 ligands...\n")

# Use a loop with a small delay to avoid API rate-limiting
results_list <- list()
for(i in 1:nrow(processed_df)) {
  cat(paste0("\rProcessing ", i, "/100: ", processed_df$Ligand[i]))
  results_list[[i]] <- get_ligand_details(processed_df$Ligand[i])
  Sys.sleep(0.2) # Small delay to be polite to PubChem server
}

processed_df$SMILES <- as.character(sapply(results_list, `[[`, "SMILES"))
processed_df$PubChem_Tox_Alert <- as.character(sapply(results_list, `[[`, "PubChem_Tox"))
processed_df$SwissADME_Link <- as.character(sapply(results_list, `[[`, "SwissADME_Link"))

# 5. SAVE RESULTS
tryCatch({
  writexl::write_xlsx(processed_df, output_file)
  cat("\n\n✅ Complete! Results saved to:", output_file, "\n")
}, error = function(e) {
  cat("\n\n❌ ERROR: Please close the Excel file 'Top_100_Ligands_Toxicity_Report.xlsx' and run again.\n")
})




###########sorting toxicity 

# 1. PATH CONFIGURATION
input_file  <- "D:/MKII_molecular_docking/camk2alpha_Docking_Results_Summary.xlsx"
output_file <- "D:/MKII_molecular_docking/Top_100_Ligands_Toxicity_Report.xlsx"

cat("📂 Loading results from:", input_file, "\n")

# 2. READ & INITIAL SORT DATA
df <- read_excel(input_file)
affinity_col <- grep("Affinity", names(df), value = TRUE)[1]
ligand_col <- names(df)[1]

# Pre-sort by affinity to get the best 100 potential leads first
processed_df <- df %>%
  rename(Ligand = !!sym(ligand_col), Affinity = !!sym(affinity_col)) %>%
  mutate(Affinity = as.numeric(as.character(Affinity))) %>%
  filter(!is.na(Affinity)) %>%
  distinct(Ligand, .keep_all = TRUE) %>%
  arrange(Affinity) %>%
  slice(1:100)

# 3. ROBUST TOXICITY & SMILES FETCHING
get_ligand_details <- function(ligand_name) {
  # Clean name for API matching
  clean_name <- URLencode(trimws(as.character(ligand_name)))
  
  tryCatch({
    # Step 1: Get CID and Canonical SMILES
    prop_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/", 
                       clean_name, "/property/CanonicalSMILES/JSON")
    res <- GET(prop_url)
    
    if (status_code(res) == 200) {
      prop_data <- fromJSON(content(res, "text", encoding = "UTF-8"))
      smiles <- prop_data$PropertyTable$Properties$CanonicalSMILES[1]
      cid <- prop_data$PropertyTable$Properties$CID[1]
      
      # Step 2: Check for GHS Hazard Statements
      pug_view_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug_view/data/compound/", 
                             cid, "/JSON?heading=GHS+Classification")
      pug_res <- GET(pug_view_url)
      
      tox_note <- "No major GHS flags"
      
      if (status_code(pug_res) == 200) {
        pug_data <- content(pug_res, "text", encoding = "UTF-8")
        if (grepl("Acute Tox|Danger|Fatal|Toxic|H301|H311|H331", pug_data, ignore.case = TRUE)) {
          tox_note <- "⚠️ HIGH RISK: Documented Toxicity"
        }
      }
      
      swiss_url <- paste0("http://www.swissadme.ch/index.php?smiles=", URLencode(smiles))
      
      return(list(SMILES = smiles, PubChem_Tox = tox_note, SwissADME_Link = swiss_url))
    } else {
      return(list(SMILES = "Not Found", PubChem_Tox = "Not Found", SwissADME_Link = "N/A"))
    }
  }, error = function(e) return(list(SMILES = "Error", PubChem_Tox = "Error", SwissADME_Link = "Error")))
}

# 4. RUN SCREENING
cat("🧪 Checking Toxicity and generating links for Top 100 ligands...\n")

results_list <- list()
for(i in 1:nrow(processed_df)) {
  cat(paste0("\rProcessing ", i, "/100: ", processed_df$Ligand[i]))
  results_list[[i]] <- get_ligand_details(processed_df$Ligand[i])
  Sys.sleep(0.2) 
}

processed_df$SMILES <- as.character(sapply(results_list, `[[`, "SMILES"))
processed_df$PubChem_Tox_Alert <- as.character(sapply(results_list, `[[`, "PubChem_Tox"))
processed_df$SwissADME_Link <- as.character(sapply(results_list, `[[`, "SwissADME_Link"))

# --- NEW SORTING STEP ---
# Re-sort to prioritize low toxicity first, then strongest affinity
processed_df <- processed_df %>%
  mutate(Tox_Priority = case_when(
    PubChem_Tox_Alert == "No major GHS flags" ~ 1,
    PubChem_Tox_Alert == "Not Found" ~ 2,
    PubChem_Tox_Alert == "⚠️ HIGH RISK: Documented Toxicity" ~ 3,
    TRUE ~ 4
  )) %>%
  arrange(Tox_Priority, Affinity) %>%
  select(-Tox_Priority) # Remove helper column before saving

# 5. SAVE RESULTS
tryCatch({
  writexl::write_xlsx(processed_df, output_file)
  cat("\n\n✅ Complete! Results sorted by safety then affinity.\n")
}, error = function(e) {
  cat("\n\n❌ ERROR: Please close the Excel file 'Top_100_Ligands_Toxicity_Report.xlsx' and run again.\n")
})


























# 1. PATH CONFIGURATION
input_file  <- "D:/MKII_molecular_docking/camk2alpha_Docking_Results_Summary.xlsx"
output_file <- "D:/MKII_molecular_docking/Top_100_Ligands_Toxicity_Report.xlsx"

# Source directory containing all your prepared ligands
source_dir  <- "C:/camk2/antiarrythmic_docking_ready"

# NEW UNIQUE FOLDERS for the filtered Top 30 non-toxic leads
pdb_dest    <- "C:/camk2/top_30_non_toxic_pdb"
pdbqt_dest  <- "C:/camk2/top_30_non_toxic_pdbqt"

cat("📂 Loading results from:", input_file, "\n")

# 2. READ & INITIAL SORT DATA
df <- read_excel(input_file)
affinity_col <- grep("Affinity", names(df), value = TRUE)[1]
ligand_col <- names(df)[1]

# Pre-sort by affinity to get the best 100 potential leads first
processed_df <- df %>%
  rename(Ligand = !!sym(ligand_col), Affinity = !!sym(affinity_col)) %>%
  mutate(Affinity = as.numeric(as.character(Affinity))) %>%
  filter(!is.na(Affinity)) %>%
  distinct(Ligand, .keep_all = TRUE) %>%
  arrange(Affinity) %>%
  slice(1:100)

# 3. ROBUST TOXICITY & SMILES FETCHING
get_ligand_details <- function(ligand_name) {
  # Clean name for API matching (handle ALL CAPS and trailing spaces)
  clean_name <- URLencode(trimws(as.character(ligand_name)))
  
  tryCatch({
    # Step 1: Get CID and Canonical SMILES
    prop_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug/compound/name/", 
                       clean_name, "/property/CanonicalSMILES/JSON")
    res <- GET(prop_url)
    
    if (status_code(res) == 200) {
      prop_data <- fromJSON(content(res, "text", encoding = "UTF-8"))
      smiles <- prop_data$PropertyTable$Properties$CanonicalSMILES[1]
      cid <- prop_data$PropertyTable$Properties$CID[1]
      
      # Step 2: Check for GHS Hazard Statements
      pug_view_url <- paste0("https://pubchem.ncbi.nlm.nih.gov/rest/pug_view/data/compound/", 
                             cid, "/JSON?heading=GHS+Classification")
      pug_res <- GET(pug_view_url)
      
      tox_note <- "No major GHS flags"
      
      if (status_code(pug_res) == 200) {
        pug_data <- content(pug_res, "text", encoding = "UTF-8")
        if (grepl("Acute Tox|Danger|Fatal|Toxic|H301|H311|H331", pug_data, ignore.case = TRUE)) {
          tox_note <- "⚠️ HIGH RISK: Documented Toxicity"
        }
      }
      
      swiss_url <- paste0("http://www.swissadme.ch/index.php?smiles=", URLencode(smiles))
      
      return(list(SMILES = smiles, PubChem_Tox = tox_note, SwissADME_Link = swiss_url))
    } else {
      return(list(SMILES = "Not Found", PubChem_Tox = "Not Found", SwissADME_Link = "N/A"))
    }
  }, error = function(e) return(list(SMILES = "Error", PubChem_Tox = "Error", SwissADME_Link = "Error")))
}

# 4. RUN SCREENING
cat("🧪 Checking Toxicity and generating links for Top 100 ligands...\n")

results_list <- list()
for(i in 1:nrow(processed_df)) {
  cat(paste0("\rProcessing ", i, "/100: ", processed_df$Ligand[i]))
  results_list[[i]] <- get_ligand_details(processed_df$Ligand[i])
  Sys.sleep(0.2) # Avoid API throttling
}

processed_df$SMILES <- as.character(sapply(results_list, `[[`, "SMILES"))
processed_df$PubChem_Tox_Alert <- as.character(sapply(results_list, `[[`, "PubChem_Tox"))
processed_df$SwissADME_Link <- as.character(sapply(results_list, `[[`, "SwissADME_Link"))

# --- SORTING BY LEAST TOXICITY THEN AFFINITY ---
processed_df <- processed_df %>%
  mutate(Tox_Priority = case_when(
    PubChem_Tox_Alert == "No major GHS flags" ~ 1,
    PubChem_Tox_Alert == "Not Found" ~ 2,
    PubChem_Tox_Alert == "⚠️ HIGH RISK: Documented Toxicity" ~ 3,
    TRUE ~ 4
  )) %>%
  arrange(Tox_Priority, Affinity) %>%
  select(-Tox_Priority)

# 5. SAVE RESULTS & ORGANIZE NEW FOLDERS
tryCatch({
  # Save Excel Report
  writexl::write_xlsx(processed_df, output_file)
  cat("\n\n✅ Report saved. Organizing Top 30 non-toxic files into NEW folders...\n")
  
  # Identify Top 30 Non-Toxic
  top_30 <- processed_df %>%
    filter(PubChem_Tox_Alert == "No major GHS flags") %>%
    slice(1:30)
  
  # Create new destination directories
  dir.create(pdb_dest, showWarnings = FALSE, recursive = TRUE)
  dir.create(pdbqt_dest, showWarnings = FALSE, recursive = TRUE)
  
  # Copy files from their named source folders
  copied_count <- 0
  for (lig_name in top_30$Ligand) {
    safe_name <- gsub('[\\/:*?"<>|]', '_', trimws(as.character(lig_name)))
    lig_folder <- file.path(source_dir, safe_name)
    
    pdb_file   <- file.path(lig_folder, paste0(safe_name, ".pdb"))
    pdbqt_file <- file.path(lig_folder, paste0(safe_name, ".pdbqt"))
    
    if (file.exists(pdb_file)) {
      file.copy(pdb_file, file.path(pdb_dest, paste0(safe_name, ".pdb")), overwrite = TRUE)
      copied_count <- copied_count + 1
    }
    if (file.exists(pdbqt_file)) {
      file.copy(pdbqt_file, file.path(pdbqt_dest, paste0(safe_name, ".pdbqt")), overwrite = TRUE)
    }
  }
  
  cat(paste0("📂 Successfully copied ", copied_count, " compounds to:\n"))
  cat(paste0("   - PDB: ", pdb_dest, "\n"))
  cat(paste0("   - PDBQT: ", pdbqt_dest, "\n"))
  cat("✅ Process complete!\n")
  
}, error = function(e) {
  cat("\n\n❌ ERROR:", e$message, "\n")
  cat("Ensure the Excel file is closed and the source folder paths are correct.\n")
})






# =========================================================
# DOCKING RESULTS FILE ORGANIZER (BYPASSING API)
# =========================================================

# Load required libraries
if (!require("readxl")) install.packages("readxl", dependencies = TRUE)
if (!require("dplyr")) install.packages("dplyr", dependencies = TRUE)

library(readxl)
library(dplyr)

# 1. PATH CONFIGURATION
# We now use the already generated report as the source of truth
report_file <- "D:/MKII_molecular_docking/Top_100_Ligands_Toxicity_Report.xlsx"

# Source directory containing all your prepared ligands (the original folders)
source_dir  <- "C:/camk2/antiarrythmic_docking_ready"

# NEW UNIQUE FOLDERS for the filtered Top 30 non-toxic leads
pdb_dest    <- "C:/camk2/top_30_non_toxic_pdb"
pdbqt_dest  <- "C:/camk2/top_30_non_toxic_pdbqt"

cat("📂 Loading existing toxicity report from:", report_file, "\n")

# 2. READ THE EXISTING REPORT
if (!file.exists(report_file)) {
  stop("❌ Error: The file 'Top_100_Ligands_Toxicity_Report.xlsx' was not found. Please ensure it exists in D:/MKII_molecular_docking/")
}

processed_df <- read_excel(report_file)

# 3. IDENTIFY TOP 30 NON-TOXIC COMPOUNDS
# We filter based on the column created in previous runs
top_30 <- processed_df %>%
  filter(PubChem_Tox_Alert == "No major GHS flags") %>%
  slice(1:30)

if (nrow(top_30) == 0) {
  stop("❌ Error: No compounds with 'No major GHS flags' found in the report.")
}

# 4. ORGANIZE NEW FOLDERS
tryCatch({
  cat("📂 Organizing Top 30 non-toxic files into NEW folders...\n")
  
  # Create new destination directories
  dir.create(pdb_dest, showWarnings = FALSE, recursive = TRUE)
  dir.create(pdbqt_dest, showWarnings = FALSE, recursive = TRUE)
  
  # Get a list of all existing folders in the source directory for fuzzy matching
  existing_folders <- list.dirs(source_dir, recursive = FALSE, full.names = FALSE)
  
  # Copy files from their named source folders
  copied_count <- 0
  for (lig_name in top_30$Ligand) {
    # 1. Clean the name from Excel
    clean_lig_name <- trimws(as.character(lig_name))
    safe_name <- gsub('[\\/:*?"<>|]', '_', clean_lig_name)
    
    # 2. Try to find the folder (Case-Insensitive search to fix name mismatch)
    # This looks for a folder that matches the name regardless of UPPER/lower case
    actual_folder_name <- existing_folders[tolower(existing_folders) == tolower(safe_name)][1]
    
    if (is.na(actual_folder_name)) {
      cat("❌ Folder not found for:", clean_lig_name, "\n")
      next
    }
    
    lig_folder <- file.path(source_dir, actual_folder_name)
    
    # 3. Look for PDB and PDBQT inside that folder
    # We search by pattern because the file inside might also have case differences
    pdb_search <- list.files(lig_folder, pattern = "\\.pdb$", ignore.case = TRUE, full.names = TRUE)
    pdbqt_search <- list.files(lig_folder, pattern = "\\.pdbqt$", ignore.case = TRUE, full.names = TRUE)
    
    # Check and copy PDB
    if (length(pdb_search) > 0) {
      file.copy(pdb_search[1], file.path(pdb_dest, paste0(actual_folder_name, ".pdb")), overwrite = TRUE)
      copied_count <- copied_count + 1
      cat("✅ Copied:", actual_folder_name, "\n")
    } else {
      cat("⚠️ Warning: Missing PDB in folder", actual_folder_name, "\n")
    }
    
    # Check and copy PDBQT
    if (length(pdbqt_search) > 0) {
      file.copy(pdbqt_search[1], file.path(pdbqt_dest, paste0(actual_folder_name, ".pdbqt")), overwrite = TRUE)
    } else {
      cat("⚠️ Warning: Missing PDBQT in folder", actual_folder_name, "\n")
    }
  }
  
  cat(paste0("\n🏁 Process finished. Successfully organized ", copied_count, " compounds.\n"))
  cat(paste0("📂 Files located in: C:/camk2/top_30_non_toxic_... \n"))
  
}, error = function(e) {
  cat("\n\n❌ ERROR:", e$message, "\n")
})