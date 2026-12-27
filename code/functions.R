#function to take an xml, transform and create dataframe with music library for a given month
import_library <- function(xml) {
  data <- xml_xslt(read_xml(xml), read_xml("formatter.xsl"))
  
  songs <- data %>%
    xml_find_all("/library/tunes/item") %>%
    as_list() %>%
    lapply(unlist) %>%
    bind_rows()
  
  #loading music library as list of IDs
  music_library <- data %>%
    xml_find_all("/library/playlists/item[title = 'Music']/elements/track_id") %>%
    as_list() %>% 
    list_simplify()
  
  #excluding library items that are not in the music library (such as podcasts or movies)
  songs <- songs %>% filter(id %in% music_library)
  
  return(songs)
}

#function to join 13 monthly libraries into one and select desired columns
join_libraries <- function(prevyear, jan, feb, mar, apr, may, june, july, aug, sept, oct, nov, dec) {

  #step by step joining all months into one
  lib <- prevyear %>% 
    right_join(jan, by = "prst_id", suffix = c("", "_jan"), keep = FALSE) %>%
    right_join(feb, by = "prst_id", suffix = c("", "_feb"), keep = FALSE) %>%
    right_join(mar, by = "prst_id", suffix = c("", "_mar"), keep = FALSE) %>%
    right_join(apr, by = "prst_id", suffix = c("", "_apr"), keep = FALSE) %>%
    right_join(may, by = "prst_id", suffix = c("", "_may"), keep = FALSE) %>%
    right_join(june, by = "prst_id", suffix = c("", "_june"), keep = FALSE) %>%
    right_join(july, by = "prst_id", suffix = c("", "_july"), keep = FALSE) %>%
    right_join(aug, by = "prst_id", suffix = c("", "_aug"), keep = FALSE) %>%
    right_join(sept, by = "prst_id", suffix = c("", "_sept"), keep = FALSE) %>%
    right_join(oct, by = "prst_id", suffix = c("", "_oct"), keep = FALSE) %>%
    right_join(nov, by = "prst_id", suffix = c("", "_nov"), keep = FALSE) %>%
    right_join(dec, by = "prst_id", suffix = c("", "_dec"), keep = FALSE) %>% 
    rename_with(.fn = ~ paste0(.x, "_prevyear"), .cols = 2:12) #.cols argument might require changing if you change the xsl stylesheet
           
    return(lib)
}

#function to format data, select variables, etc
format_library <- function(lib) {
  lib <-  lib %>%
    #selecting desired columns
    select(
      #for most variables you would typically only need the latest value :
      ends_with("dec") & !starts_with("id"),
      #first and last bitrate to compare changes in files during year :
      starts_with("bitrate") & ends_with("prevyear"),
      #all playcounts are needed
      starts_with("playcount")) %>% 
    rename(Title = title_dec,
           Artist = artist_dec,
           Album = album_dec,
           length = length_dec,
           Year = year_dec,
           added = added_dec,
           Album_Artist = album_artist_dec) %>%
    mutate(Album_Artist = if_else(is.na(Album_Artist), Artist, Album_Artist)) %>% 
    mutate(across(starts_with("playcount") | starts_with("bitrate") | starts_with("Year") | starts_with("length"), as.numeric),
           across(c(Artist, Album, Album_Artist), as.factor)) %>% 
    mutate(across(starts_with("playcount"), ~ replace_na(.x, 0))) %>%
    mutate(artist_computed = if_else(tolower(Album_Artist) == "various artists", Artist, Album_Artist) %>%
      as.factor() %>% droplevels() #artist computed uses album artist except for compilation albums
    )
  
  return(lib)
}

#adds the following variables :
## total_plays_* : playcount increases for each month and year
## total_playtime_* : time spent listening to a given song based on total_plays and length
add_playcount_vars <- function(lib) {
  lib <- lib %>% 
    mutate(
      total_plays_jan = playcount_jan - playcount_prevyear,
      total_plays_feb = playcount_feb - playcount_jan,
      total_plays_mar = playcount_mar - playcount_feb,
      total_plays_apr = playcount_apr - playcount_mar,
      total_plays_may = playcount_may - playcount_apr,
      total_plays_june = playcount_june - playcount_may,
      total_plays_july = playcount_july - playcount_june,
      total_plays_aug = playcount_aug - playcount_july,
      total_plays_sept = playcount_sept - playcount_aug,
      total_plays_oct = playcount_oct - playcount_sept,
      total_plays_nov = playcount_nov - playcount_oct,
      total_plays_dec = playcount_dec - playcount_nov,
      total_plays_year = playcount_dec - playcount_prevyear,
     ) %>% 
    mutate(
      total_playtime_jan = total_plays_jan * length,
      total_playtime_feb = total_plays_feb * length,
      total_playtime_mar = total_plays_mar * length,
      total_playtime_apr = total_plays_apr * length,
      total_playtime_may = total_plays_may * length,
      total_playtime_june = total_plays_june * length,
      total_playtime_july = total_plays_july * length,
      total_playtime_aug = total_plays_aug * length,
      total_playtime_sept = total_plays_sept * length,
      total_playtime_oct = total_plays_oct * length,
      total_playtime_nov = total_plays_nov * length,
      total_playtime_dec = total_plays_dec * length,
      total_playtime_year = total_plays_year * length
    )
  
  return(lib)
}

#for prettier printing of times
time_format <- function(x) {
  x = round(x / 1000, 0)
  seconds = x %% 60
  x = x %/% 60
  minutes = x %% 60
  x = x %/% 60
  hours = x %% 24
  days =  x %/% 24 # days = x = x %/% 24
  
  string <- paste0(
    ifelse(days != 0, paste0(days, " days, "), ""),
    ifelse(hours != 0, paste0(hours, " hours, "), ""),
    ifelse(minutes != 0, paste0(minutes, " minutes, "), ""),
    ifelse(seconds != 0, paste0(seconds, " seconds"), "")
  ) %>% 
    trimws(whitespace = "[ ,]")
  
  return(string)
}
