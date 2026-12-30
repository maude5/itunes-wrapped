#packages, for reference
#library(xml2)
#library(xslt)
#library(tidyverse)

#function to take an xml, transform and create dataframe with music library for a single file
import_library <- function(xml, formatter) {
  #running the formatter on the original xlm itunes library
  data <- xml_xslt(read_xml(xml), read_xml(formatter))
  
  #finding song items in data
  songs <- data |>
    xml_find_all("/library/tunes/item") |>
    as_list() |>
    lapply(unlist) |>
    bind_rows()
  
  #loading music library as list of IDs
  music_library <- data |>
    xml_find_all("/library/playlists/item[title = 'Music']/elements/track_id") |>
    as_list() |> 
    list_simplify()
  
  #excluding library items that are not music
  songs <- songs |> filter(id %in% music_library)
  
  #removing id column
  songs <- select(songs, !id)
  
  return(songs)
}

#function to join multiple libraries into one
##libraries should be a list of dataframes,
##and dates a list of dates to append to the name of duplicate cols
join_libraries <- function(libraries, dates) {
  #initializing final library with the first library in the list
  lib <- libraries[[1]]
  
  #right_joining every subsequent month
  for (i in 2:length(libraries)) {
    lib <- right_join(lib, libraries[[i]],
                      by = "prst_id", suffix = c("", paste0("_", dates[i])),
                      keep = FALSE)
  }
  
  #renaming first columns with prefix
  lib <- lib |> 
    rename_with(.fn = ~ paste0(.x, "_", dates[1]), .cols = !matches("\\d{4}-\\d{2}-\\d{2}"))
  
  return(lib)
}