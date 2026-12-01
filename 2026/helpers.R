# Helpers for 2026 Advent of Code. R language.

#' Read a vector of values from a given path.
#' @note scan() returns doubles by default.
#' @note scan() stops on encountering a non-numeric in the file
#' @param path Path to the file to be read
#' @return A vector of the contents of the file.
readIds <- function(path) {
  stopifnot("Input file not found" = file.exists(path))
  scan(file = path, quiet = TRUE)
}
