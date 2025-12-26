#Code written by: Sassan Mohammady
#Code annotated by: Adan Auyeung and Yihoi Jung


#Read Me
#This code is for merging all of the commas seperated value files (.csv) outputs from the google earth code from the years 1984 to 2023
#It merges the "ChlaYEAR_MissedFieldWork_Lakes" where YEAR denotes the year range of 1984 to 2023
#The output of this will be an excel file where the first column is the HydroLakes Lakes ID (Hylak_id) from smallest to largest
#The next 40 columns will contain the raw annual mean Chl-a data from 1984 to 2023 

#This installs the packages in the next block of code below
#Only required if Error in library(Package) : there is no package called ‘Package' appears in the console
install.packages('readr')
install.packages('dplyr')
install.packages('openxlsx')
install.packages('tools')

# Loads all of the required libraries for tools used in this merger code
library(readr)
library(dplyr)
library(openxlsx)
library(tools)  # for file_path_sans_ext

# Directory where the downloaded output "ChlaYEAR_MissedFieldWork_Lakes" CSV files are located, where YEAR is 1984-2023 (unless GEE code and date range was changed)
directory <- "Folder/Location/Of/CSV/Files/From/GEE"

# Creates a variable list all CSV files in the directory for processing
files <- list.files(path = directory, pattern = "\\.csv$", full.names = TRUE)

# Initialize merged data with Hylak_id (Hydrolakes Unique Lake ID) from the first file
initialize_data <- function(file_path) {
  df <- read_csv(file_path) %>%
    select(Hylak_id, mean)
  
  col_name <- paste0(basename(file_path_sans_ext(file_path)), "_mean")
  colnames(df)[2] <- col_name  # Rename 'mean' to unique column name which in this case is df[2], the year.
  
  return(df)
}

# Start processing and merging with first file
merged_data <- initialize_data(files[1])

# Loop through remaining files and join by Hylak_id
for (i in 2:length(files)) {
  df <- read_csv(files[i]) %>%
    select(Hylak_id, mean)
  
  col_name <- paste0(basename(file_path_sans_ext(files[i])), "_mean")
  colnames(df)[2] <- col_name
  
  merged_data <- full_join(merged_data, df, by = "Hylak_id")
}

# Sort by Hylak_id from smallest to largest
merged_data <- merged_data %>% arrange(Hylak_id)

# Save the now ordered and time series merged data to a new excel file
output_excel <- "Output/Folder/Location/merged_means_by_file.xlsx"
write.xlsx(merged_data, file = output_excel, rowNames = FALSE, overwrite = TRUE)
