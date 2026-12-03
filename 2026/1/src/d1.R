# Advent of code 2026, day 1. R.
# Part 1: 228101132
# Part 2: 82294380

# Shared functions
source("../../helpers.R")

#' Check whether the cut-off after the first n entries is a tie.
#' 
#' @param counts Frequency table sorted descending
#' @param n Number of entries to keep
#' @return TRUE if the nth and (n+1)th counts are equal, otherwise FALSE.
hasTieAtCutoff <- function(counts, n) {
  # Nothing is excluded, so there is no boundary to tie across.
  if (length(counts) <= n) {
    return(FALSE)
  }

  counts[[n]] == counts[[n + 1]]
}

#' Product of the IDs named in a frequency table.
#' 
#' @param counts Frequency table whose names are numeric IDs. Reduced data set.
#' @return Numeric product of the IDs.
idsToProduct <- function(counts) {
  # names() extracts the "heading"s of the frequency table
  idNames <- names(counts)
  # as.numeric() converts the contents of the given object to numbers
  idsAsNumber <- as.numeric(idNames)
  # prod() returns the product of the contents of a given vector
  prod(idsAsNumber)
}

#' The solution of part 1. n most frequent IDs.
#' 
#' @param counts Frequency table of sorted descending values. Full data set.
#' An ascending table would result in the answer for the other solver.
#' @param n Number of items to cut from the frequency table.
#' @return Numeric product of the IDs. The solution to the puzzle.
solveOne <- function(counts, n) {
  # Test for a tie between n and n+1. If so, faulty data.
  if (hasTieAtCutoff(counts, n)) {
    warning("Tie at the cut-off: the top ", n, " IDs are ambiguous")
  }

  # head() cuts the n first values from counts
  topIds <- head(counts, n)
  idsToProduct(topIds)
}

#' The solution of part 2. n least frequent IDs.
#' 
#' @param counts Frequency table of sorted descending values. Full data set.
#' An ascending table would result in the answer for the other solver.
#' @param n Number of items to cut from the frequency table.
#' @return Numeric product of the IDs. The solution to the puzzle.
solveTwo <- function(counts, n) {
  # Test for a tie between n and n+1. If so, faulty data.
  if (hasTieAtCutoff(rev(counts), n)) {
    warning("Tie at the cut-off: the bottom ", n, " IDs are ambiguous")
  }

  # tail() cuts the n last values from counts
  botIds <- tail(counts, n)
  idsToProduct(botIds)
}

main <- function() {
  # Number of IDs to find the product of
  n <- 3

  # Take input arguments. Very simple.
  args <- commandArgs(trailingOnly = TRUE)
  # Check if arguments are provided
  if (length(args) == 0) {
    stop("No arguments provided\nUsage: d1.R <inputFile>")
  }

  # Read file in argument 1 into ids as a vector.
  ids <- read_input(args[1])
  # stopifnot() Stops execution unless the expression(s) are true.
  # Prints an error message indicating where the stop occurred.
  stopifnot("Invalid input data" = !anyNA(ids), length(ids) > 0)
  # table() Creates a frequency table from the given data.
  idFreqTable <- table(ids)
  # sort() Sorts the given data by its frequency
  idsSorted <- sort(idFreqTable, decreasing = TRUE)

  # cat() Concatenates and prints the given strings and variables.
  # format() Pretty print. Do not print large numbers in sci notation.
  cat("Part 1:", format(solveOne(idsSorted, n), scientific = FALSE), "\n")
  cat("Part 2:", format(solveTwo(idsSorted, n), scientific = FALSE), "\n")
}

# A function needs to run, otherwise nothing happens.
main()
