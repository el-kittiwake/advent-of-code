# Advent of code 2026, day 3. R.
# Part 1: 418
# Part 2: 2544

# Shared functions
# Relative to the working directory!
source("../../helpers.R")

#' Take input as read and convert to matrix of logical values.
#'
#' @param tree_field The given input read by scan(). `#` = tree, `.` = empty
#' @return Matrix of logical values where TRUE indicates the location of a tree
parse_input <- function(tree_field) {
  # paste() Join vectors together, separate with collapse.
  joined_chars <- paste(tree_field, collapse = "")
  # utf8ToInt() Convert character to integer value
  char_codes <- utf8ToInt(joined_chars)
  # Logical expression that converts any character matching `#` to TRUE and all
  #    others to FALSE. This does not guard against stray characters.
  logical_vector <- char_codes == utf8ToInt("#")
  # matrix() Create a matrix from logical_vector, each row the length of the
  #    original data's row. Build rowwise.
  tree_grid <- matrix(logical_vector, nrow = length(tree_field),
                byrow = TRUE)

  tree_grid
}

#' Count the number of aligned squares available in the given logical matrix
#'
#' @param tree_grid Logical matrix. TRUE indicates the location of a tree.
#' @return Number of squares with a tree on all four corners aligned to grid
count_aligned_squares <- function(tree_grid) {
  # Guard to check for a logical matrix with no NAs.
  stopifnot("Tree grid matrix is incorrectly formed"
            = is.matrix(tree_grid), is.logical(tree_grid), !anyNA(tree_grid))

  # L appended to a number explicitly defines type as integer
  num_squares <- 0L
  # Number of rows in the tree grid
  n_rows <- nrow(tree_grid)

  # Run through every row to nrow(), maximum rows in matrix.
  # seq_len() generates a sequence of matrix row length
  for (r in seq_len(n_rows)) {
    # which() Returns vector of indices for columns which are TRUE
    #    If statement guards against rows with fewer than 2 trees
    #    (impossible to make square). This is a big time saver.
    columns <- which(tree_grid[r, ])
    if (length(columns) < 2) {
      next
    }

    # length(columns) = number of trees on a row. Each pair a potential square
    n <- length(columns)
    # i indexes the left corner, j the right of a theoretical square.
    # i never goes to the last column and j never the first.
    for (i in 1:(n - 1)) {
      for (j in (i + 1):n) {
        # c1 and c2 are the position of the theoretical square's bottom corners
        c1 <- columns[i]
        c2 <- columns[j]

        # d is the side length. The top edge lies on row r - d, which is inside
        #    the grid only if d < r.
        d <- c2 - c1
        # First test d vs. r, on failure the lookups are omitted.
        # Test the left corner, then the right.
        # If these tests pass then increment the number of squares
        if (d < r && tree_grid[r - d, c1] && tree_grid[r - d, c2]) {
          num_squares <- num_squares + 1L
        }
      }
    }
  }

  num_squares
}

#' Count the number of squares available in the given logical matrix.
#'
#' @param tree_grid Logical matrix. TRUE indicates the location of a tree.
#' @return Number of squares with a tree on all four corners in any orientation
count_all_squares <- function(tree_grid) {
  # L appended to a number explicitly defines type as integer
  num_squares <- 0L

  # which() 2 column matrix of coordinates of TRUE values. List of trees.
  #    which walks columnwise by default (column-major order)
  trees <- which(tree_grid, arr.ind = TRUE)

  # Loop through every tree in the trees matrix. Outer loop is start corner.
  # p_xxx is either the row or column position of the start corner.
  for (i in seq_len(nrow(trees))) {
    p_row <- trees[i, "row"]
    p_col <- trees[i, "col"]

    # For simplicity loop through all the trees for the inner loop (next corner
    #    clockwise). a and b are the step between the first two corners.
    #    a is vertical, b is horizontal.
    for (j in seq_len(nrow(trees))) {
      q_row <- trees[j, "row"]
      q_col <- trees[j, "col"]
      a <- q_row - p_row
      b <- q_col - p_col

      # Allow vertically aligned x distances but not horizontally aligned y
      #    This prevents 0 sized squares and allows aligned squares.
      #    a < 1 results in a count with no aligned squares
      if (a < 0 || b <= 0) {
        next
      }
      # Guard for coordinates that are off the grid
      if (p_col - a < 1 || q_row + b > nrow(tree_grid)) {
        next
      }
      # Positions for the final 2 expected corners
      #    If these do not exist in the grid, the square is invalid.
      corner_r <- c(q_row + b, q_col - a)
      corner_s <- c(p_row + b, p_col - a)
      if (tree_grid[corner_r[1], corner_r[2]] &&
            tree_grid[corner_s[1], corner_s[2]]) {
        num_squares <- num_squares + 1L
      }
    }
  }

  num_squares
}

main <- function() {
  # Take input arguments
  args <- get_args()

  # Read file into vector of strings, one element per line
  tree_field <- read_input(args[1], what = character())
  # Guard against invalid input
  stopifnot("Input file is not square"
            = all(nchar(tree_field) == length(tree_field)))

  tree_grid <- parse_input(tree_field)

  # cat() Concatenates and prints the given strings and variables.
  cat("Part 1:", count_aligned_squares(tree_grid), "\n")
  cat("Part 2:", count_all_squares(tree_grid), "\n")
}

main()
