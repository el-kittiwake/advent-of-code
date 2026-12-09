# Helpers for 2026 Advent of Code. R language.

#' Read a vector of values from a given path.
#' 
#' @note scan() returns doubles by default.
#' @note scan() stops on encountering a non-numeric in the file
#' @note scan() splits on whitespace when what = character()
#' @param path Path to the file to be read
#' @param what Type of data to be read. Default: double()
#' @return A vector of the contents of the file.
read_input <- function(path, what = double()) {
  stopifnot("Input path is not an existing file"
            = file.exists(path) && !dir.exists(path))
  scan(file = path, what = what, quiet = TRUE)
}

#' Read command arguments and check that at least one argument is passed
#' 
#' @return Any arguments passed to the script.
get_args <- function() {
  # commandArgs() populates args with the arguments passed to the script
  args <- commandArgs(trailingOnly = TRUE)

  # Check if arguments are provided
  if (length(args) == 0) {
    script_name <- basename(sub("^--file=", "",
                                grep("^--file=", commandArgs(),
                                     value = TRUE)))
    stop("No arguments provided\nUsage: Rscript ", script_name, " <input file>",
         call. = FALSE)
  }

  args
}
