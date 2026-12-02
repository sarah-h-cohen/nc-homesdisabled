### Keys for matching death certificates to ICF providers
# Used by 03-icf-provider-match.R, and later to search the statewide death file for
# ICF deaths missing from the hand-built list. Build provider and death-certificate keys
# with these same functions so they line up.

# street number + first word of the street name, ignoring a leading direction or "OLD"
# e.g. "1234 N MAIN ST" -> "1234 MAIN"
addr_key <- function(x) {
  x <- toupper(x)
  num <- str_extract(x, "^\\d+")
  word <- str_remove(x, "^\\d+\\s*") |>
    str_remove("^(N|S|E|W|NORTH|SOUTH|EAST|WEST|OLD)\\.?\\s+") |>
    str_extract("^[A-Z0-9]+")
  if_else(is.na(num) | is.na(word), NA_character_, paste(num, word))
}

# facility or provider name without punctuation and generic words like HOME or ICF
name_key <- function(x) {
  toupper(x) |>
    str_replace_all("[^A-Z0-9 ]", " ") |>
    str_remove_all("\\b(GROUP HOME|HOME|ICF|MR|IDD|INC|THE|CENTER|CTR|RESIDENCE|FACILITY|COTTAGE|HOUSE)\\b") |>
    str_squish()
}
