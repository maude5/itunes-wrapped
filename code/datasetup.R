#packages
library(tidyverse)
library(xml2)
library(xslt)

#importing functions from file
source("functions.R")

#add paths to your own files here
prevyear = "data/2025-01-01 Itunes library.xml"
jan = "data/2025-01-31 Itunes library.xml"
feb = "data/2025-02-28 Itunes library.xml"
mar = "data/2025-03-31 Itunes library.xml"
apr = "data/2025-04-30 Itunes library.xml"
may = "data/2025-05-31 Itunes library.xml"
june = "data/2025-06-30 Itunes library.xml"
july = "data/2025-07-31 Itunes library.xml"
aug = "data/2025-08-31 Itunes library.xml"
sept = "data/2025-09-30 Itunes library.xml"
oct = "data/2025-10-31 Itunes library.xml"
nov = "data/2025-11-30 Itunes library.xml"
dec = "data/2025-12-31 Itunes library.xml"

#creating final dataframe with previously loaded functions
prevyear_lib <- import_library(prevyear)
n_prevyear <- nrow(prevyear_lib)

music <- join_libraries(prevyear_lib,
                  import_library(jan),
                  import_library(feb),
                  import_library(mar),
                  import_library(apr),
                  import_library(may),
                  import_library(june),
                  import_library(july),
                  import_library(aug),
                  import_library(sept),
                  import_library(oct),
                  import_library(nov),
                  import_library(dec)) %>% 
  format_library() %>% #formatting tasks
  add_playcount_vars() #adding necessary variables

#saving data to be loaded by the rmd file
save(music, n_prevyear, file = "music.RData")
