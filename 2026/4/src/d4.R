# Advent of code 2026, day 4. R.
# Part 1: 7862
# Part 2: 1749

# Shared functions
# Relative to the working directory!
source("../../helpers.R")

#' Find the shortest instruction sequence that can print a barcode
#'
#' @param chars Character vector, one colour code or "?" per element.
#' @return Integer, the smallest valid period. p = length(chars) always
#'   passes, so a non-empty input always returns a value.
min_period <- function(chars) {
  # TRUE where the colour is legible
  is_known <- chars != "?"
  n <- length(chars)

  # 0-based positions, so position i belongs to class i %% p
  pos <- seq_along(chars) - 1

  for (p in seq_len(n)) {
    # Residue class of every position for this candidate period
    class_id <- pos %% p
    # Bucket the legible colours by class; all-"?" classes never appear
    groups <- split(chars[is_known], class_id[is_known])

    # Each class may contain at most one distinct legible colour
    per_group <- vapply(groups, function(g) length(unique(g)) <= 1, logical(1))
    # all(logical(0)) is TRUE, so an all-"?" barcode returns p = 1
    if (all(per_group)) return(p)
  }
  stop()
}

#' Part 1: total instructions needed to reprint every barcode separately
#'
#' @param broken_barcodes Character vector, one barcode string per element.
#' @return Integer, the sum of min_period() over all barcodes.
count_minimum_instr_short <- function(broken_barcodes) {
  # List of character vectors, one per barcode
  barcode_vec <- strsplit(broken_barcodes, "")
  # Map min_period over the barcodes, then reduce with sum()
  sum(vapply(barcode_vec, min_period, integer(1)))
}

#' Part 2: instructions needed to reprint all lines as one barcode
#'
#' @param broken_barcodes Character vector, one barcode fragment per element.
#' @return Integer, min_period() of the concatenated barcode.
count_minimum_instr_long <- function(broken_barcodes) {
  # Join the lines (newlines already stripped on read), then split to chars
  long_barcode <- strsplit(paste(broken_barcodes, collapse = ""), "")[[1]]
  min_period(long_barcode)
}

#' Entry point: read the input file named on the command line, print answers
main <- function() {
  # Take input arguments
  args <- get_args()

  # Read file into a vector of strings
  broken_barcodes <- read_input(args[1], what = character())

  # cat() Concatenates part headings and result of their solving function
  cat("Part 1:", count_minimum_instr_short(broken_barcodes), "\n")
  cat("Part 2:", count_minimum_instr_long(broken_barcodes), "\n")
}

main()
