# ---
# title: "Dataset 200051001 build script (template)"
# author: "Your Name"
# date: "2026-12-07"
# version: 1.0
# description: "Build data objects for dataset 999. Reads source data, checks missing and error values, standardizes variables, and writes cleaned data"
# depends: [dplyr, readr]
# ---

library(readr)
library(dplyr)

# Set the data input and output paths
# You could source a configuration file (optional, used in juntar repositories)
source('config.R')
# Or set paths directly
out_path <- file.path(im_path, "LTAR_packages", "200051001_BB_STMLiterature")
in_path <- file.path(out_path, "source_data")

# Output data file name
f_out <- "Bestelmeyer_STM_Literature_Dataset.csv"

# Read in data
df_in <- read_csv(file.path(in_path, "Bestelmeyer_STM literature dataset.csv"), 
	  skip = 0, na = c('nan', '.', ''))

# Replace spaces and decimals in column headers with underscores
names(df_in) <- gsub("[ .]", "_", names(df_in))

# Fix some errors
df_in$Link[df_in$Link %in% "10.3375/043.034.0406"] <- "10.3375/043.034.0405"
df_in$Authors <- sub("Williams, C\\. J\\. Williams", "C. J. Williams", df_in$Authors)
df_in$Title <- sub("change sin", "changes in", df_in$Title)
df_in$Citation <- sub("change sin", "changes in", df_in$Citation)
df_in$Citation <- sub(" <Go to ISI>:.*", "", df_in$Citation)

# Create a data table to export (which can be different from input data)
df.export <- df_in # %>%
#  dplyr::select(type, mpg, wt, cyl, gear)

# Mutating columns is good sometimes also
#df.export <- df_in %>%
#  mutate(date = as.Date(paste(Year,Month,Day,Hour,Minute,Second, sep='-'),
#                        format="%Y-%m-%d-%H-%M-%S")) %>%
#  select(date, R_tower, R2, R3, R4)

# Check for NAs and unique values of catvars
sapply(df.export, function(x) sum(is.na(x)))
unique(df.export$Type)

# Export df.export as a csv to current directory (no rownames or quoting)
options(scipen=999)   # turns off scientific notation
# Quoting is necessary for this dataset (set to T)
write.csv(df.export, file.path(out_path, f_out), quote=T, row.names=F)

#### Publish?
library(jerald)
publish_dataset(200051001, "edi.staging", out_path, dry_run=FALSE, s3_upload=TRUE)
