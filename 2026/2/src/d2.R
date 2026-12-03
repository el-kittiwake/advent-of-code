# Advent of code 2026, day 2. R.
# Part 1: 3798
# Part 2: 6313

# Shared functions
# Relative to the working directory!
source("../../helpers.R")

# Shared constants
waypoint_pattern <- "roygbv"
n_colours <- nchar(waypoint_pattern)
red_index <- 1

#' Take program string and convert to vector of waypoint colour indexes
#'
#' @param program_string The contents of the input file
#' @returns The colour indexes parsed from the program_string
parse_program <- function(prog_string) {
  # The waypoint pattern string from the puzzle
  waypoint_codes <- utf8ToInt(waypoint_pattern)

  # Use utf8ToInt() to convert each char in the string into integers
  codes <- utf8ToInt(prog_string)
  # match() Checks where the pattern of allowed waypoints match with the
  #   converted string. No match returns NA. Any NAs cause early termination.
  colour_indexes <- match(codes, waypoint_codes)
  stopifnot("Program contains an unknown colour" = !anyNA(colour_indexes))

  print(prog_string)
  print(codes)
  print(colour_indexes)

  colour_indexes
}

#' Find the total distance travelled by a robot
#'
#' @param colour_indexes Vector of colour indexes
#' @returns The sum of distances travelled
total_distance <- function(colour_indexes) {
  # diff() Returns vector of differences between an element and e+1 neighbour.
  diffs <- diff(c(red_index, colour_indexes))

  # Convert each gap to a travel distance in 1..6. A gap is how far apart two
  # colours are in the pattern, as a number from -5 to 5.
  # Wrapping it modulo 6 gives the forward distance round the repeating strip.
  # The "- 1 ... + 1" shifts the result from 0..5 to 1..6, so a gap of 0 (same
  # colour again) becomes a full lap of 6 instead of no move at all.
  corrected_diffs <- (diffs - 1) %% n_colours + 1


  print(diffs)
  print(corrected_diffs)

  sum(corrected_diffs)
}

#' Find the solution to part one of the problem
#'
#' @param colour_indexes Vector of colour indexes
#' @returns The total distance travelled by a robot
solve_one <- function(colour_indexes) {
  total_distance(colour_indexes)
}

#' Find the solution to part two of the problem
#'
#' @param colour_indexes Vector of colour indexes
#' @returns The total distance travelled by a robot
solve_two <- function(colour_indexes) {
  # tabulate() returns a frequency table of values
  counts <- tabulate(colour_indexes, nbins = n_colours)
  # waypoint_rot is the rotation sequence of waypoints
  # rep() replicates values in a vector, in this case in sequence with the
  #   waypoint_rot from counts in the frequency table.
  waypoint_rot <- c(1, 6, 5, 4, 3, 2)
  rearranged_prog <- rep(waypoint_rot, times = counts[waypoint_rot])

  print(counts)
  print(rearranged_prog)

  total_distance(rearranged_prog)
}

main <- function() {
  # Take input arguments.
  args <- get_args()

  # Read file in argument 1 into prog_string as a vector.
  prog_string <- read_input(args[1], character())
  # Guard against stray whitespace in the input
  stopifnot("Input must contain exactly one program" = length(prog_string) == 1)

  # Create vector of colour indexes and check for invalid colours
  colour_indexes <- parse_program(prog_string)

  # cat() Concatenates and prints the given strings and variables.
  cat("Part 1:", solve_one(colour_indexes), "\n")
  cat("Part 2:", solve_two(colour_indexes), "\n")
}

main()
