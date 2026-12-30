###################################################################
#the first section of the script needs to be filled out
#with the user's information and choices for the report
#see the README for details
###################################################################

#user's name for the author field of the report (optional):
username <- "maude"
#current year for which the report is made:
year <- "2025"
#previous year from report:
pyear <- "2025"
#desired model for the report, choices from /models:
report_model <- "annual.Rmd"
#desired file name for final output:
output_name <- "annual-2026"
#set the path to the repository on your local machine:
setwd("~/Documents/projects/itunes wrapped/repo")
#set the path to where the data for the current year is located:
path_data <- "~/Documents/projects/itunes wrapped/2025/data"
#set the path to where the data for the previous year is located:
#the script only uses the last of these files to get the beginning of the year baseline
path_pyear_data <- "~/Documents/projects/itunes wrapped/2024/data"
#set the path to where images for the report are stored
#optional; typically requires running the rmarkdown::render() call twice
path_images <- "~/Documents/projects/itunes wrapped/2026/images"

############# end of user information section #######################

#getting utilities for the project
source("code/functions.R")
formatter <- "code/formatter.xsl"
#packages
library(tidyverse)
library(xml2)
library(xslt)

#creating vector of library files with previous year's last file and current year's files
libpaths <- list.files(path_pyear_data, pattern = pyear, full.names = T) #last year's dated library files
libpaths <- c(libpaths[length(libpaths)], #keeping only the last file from last year
              list.files(path_data, pattern = year, full.names = T)) #adding this year's files

#creating list of monthly dataframes and naming based on date in filename
music <- lapply(libpaths, import_library, formatter = formatter)

#storing number of songs in library at beginning of the year
n_prev <- nrow(music[[1]])

#create final single dataframe
dates <- str_extract(basename(libpaths), "\\d{4}-\\d{2}-\\d{2}")
music <- join_libraries(music, dates)

#removing unnecessary columns based on first and last dates in data
music <- music |> 
  select(
    #keeping all variables from the most recent data file
    ends_with(dates[length(dates)]),
    #also keeping first bitrate to check for changes in files during the year
    starts_with("bitrate") & ends_with(dates[1]),
    #keeping all playcounts
    starts_with("playcount")
  )

#renaming song attributes to undated versions
music <- music |> 
  rename(Title = starts_with("title"),
         Artist = starts_with("artist"),
         Album_Artist = starts_with("album_artist"),
         Album = matches("album_\\d"),
         Length = starts_with("length"),
         Year = starts_with("year"),
         added = starts_with("added"))

#filling Album_Artist NA's with Artist
music <- music |> 
  mutate(Album_Artist = if_else(is.na(Album_Artist), Artist, Album_Artist))

#transforming variables to doubles and factors
music <- music |> 
  mutate(across(starts_with("playcount") | starts_with("bitrate") | starts_with("Year") | starts_with("length"), as.numeric),
         across(c(Artist, Album, Album_Artist), as.factor))

#replacing NA's in playcounts with 0's
music <- music |> 
  mutate(across(starts_with("playcount"), ~ replace_na(.x, 0)))

#calculating artist_computed, which is Artist if Album is a compilation, and
#Album_Artist otherwise
music <- music |>
  mutate(artist_computed = if_else(tolower(Album_Artist) == "various artists",
                                   Artist, Album_Artist) |>
           as.factor() |>
           droplevels()
  )

#adding variations in playcount between each dated file, and calculating time
#spent listening to each track in the same intervals
for (i in 2:length(dates)) {
  #finding columns of playcounts
  previous_date <- music[, paste0("playcount_", dates[i-1])]
  current_date <- music[, paste0("playcount_", dates[i])]
  #calculating difference
  diff_plays <- current_date - previous_date
  #creating new column
  music[, paste0("new_plays_", dates[i])] <- diff_plays
  music[, paste0("new_playtime_", dates[i])] <- diff_plays * music$Length
}

#save created library data file
saveRDS(music, file = file.path(path_data, "music.rds"))

#knitting desired report
rmarkdown::render(file.path("templates", report_model), 
                  params = list(
                    year = year,
                    data = music,
                    author = username,
                    images = path_images,
                    n_prev = n_prev,
                    dates = dates),
                  output_file = output_name,
                  output_dir = "reports")