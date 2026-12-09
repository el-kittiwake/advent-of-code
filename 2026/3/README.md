# Day 3

The input is a map of a forest, drawn as a grid. Each position is either a tree (`#`) or bare ground (`.`). The task is to find squares whose four corners are trees. This hints that parts of the forest were planted rather than grown naturally.

Example input:

```text
#.#.
....
#.##
..##
```

This example contains two squares: a 3 x 3 one in the top left, and a 2 x 2 one in the bottom right.

My answers are: 418 and 2544 for parts 1 and 2 respectively.

## Input

My input is a 141 x 141 grid, roughly 8% of which is trees (about 1,590, or 11 per row).

The file is passed as an argument read by `commandArgs()` and is read into a vector of strings with `scan()`. This vector of strings is converted into a single string with `paste()` and each character converted to integers with `utf8ToInt()`. A logical string is created with `#` meaning TRUE and `.` meaning false. Finally this string is converted using `matrix()` into a logical matrix of the same dimensions and shape as the original data.

Following roughly this flow:

```text
input     "#.#."  "...."  "#.##"  "..##"
             |  paste(collapse = "")
joined    "#.#.....#.##..##"
             |  utf8ToInt()
codes     35 46 35 46 46 46 46 46 35 46 35 35 46 46 35 35
             |  == utf8ToInt("#")
logical    T  F  T  F  F  F  F  F  T  F  T  T  F  F  T  T
             |  matrix(nrow = number of rows, byrow = TRUE)

           [,1] [,2] [,3] [,4]
      [1,]   T    F    T    F
      [2,]   F    F    F    F
      [3,]   T    F    T    T
      [4,]   F    F    T    T
```

## Part 1

Count the grid-aligned squares which have a tree on all four corners. Squares of every size count, and they may share trees.

The example input has 2 squares:

```text
@.@.        #.#.
....        ....
@.@#        #.@@
..##        ..@@
```

### Part 1 solution

Every aligned square has a bottom edge. So for each row, take each pair of trees as a possible bottom edge. The distance between them is the side length `d`, which fixes where the top corners must be. Only two lookups are needed, and each square is counted once.

```text
          c1      c2
row - d   ?-------?      <- look up these two
          |       |
          |       |  d = c2 - c1
row       #-------#      <- pair of trees in the current row
```

Every row from the second down gets checked. A vector of tree locations is created for the row and the row is skipped if there are fewer than 2 trees on it.

Each pair of trees in the row is checked. `d = c2 - c1` gives the height required for the current pair of trees. `d < row` keeps the top edge inside the grid. It is tested first, and `&&` stops there if it fails, so row 0 or a negative index is never used.

If `d` is acceptable, the two potential corners on the `row - d` row are checked and if they exist the square counter is incremented.

Each step for the example data:

| Row | Tree columns | Pair | d | Inside grid | Top corners | Total |
|-----|--------------|------|---|-------------|-------------|-------|
| 2   | none         | -    | - | -           | -           | 0     |
| 3   | 1 3 4        | 1, 3 | 2 | yes         | both trees  | 1     |
| 3   |              | 1, 4 | 3 | no          | not checked | 1     |
| 3   |              | 3, 4 | 1 | yes         | missing     | 1     |
| 4   | 3 4          | 3, 4 | 1 | yes         | both trees  | 2     |

## Part 2

The squares may now be rotated, as long as all four corners are still trees.

Example, one square:

```text
.#...
...#.
#....
..#..
.....
```

### Part 2 solution

A square is defined by one edge. If the step from one corner to the next is `(a, b)`, meaning `a` rows down and `b` columns right, then each subsequent edge is the previous one turned by a quarter:

```text
(a, b) -> (b, -a) -> (-a, -b) -> (-b, a)
```

Tilted example from above:

```text
   1 2 3 4 5
1  . P . . .    P(1,2) -> Q(2,4)    step (a, b) = ( 1,  2)
2  . . . Q .    Q(2,4) -> R(4,3)    step ( 2, -1)
3  S . . . .    R(4,3) -> S(3,1)    step (-1, -2)
4  . . R . .    S(3,1) -> P(1,2)    step (-2,  1)
5  . . . . .
```

So for any pair of starter trees (in this case P and Q), the end two corners are just arithmetic:

```text
R = (Q.row + b, Q.col - a)
S = (P.row + b, P.col - a)
```

The solution is to search pairs of trees, using a list of all trees in the input created using `which()`. Every first tree (P) is tried with all second trees (Q). Q must be on the same row or lower and to the right of P.

```text
. P x x x    x = allowed positions for Q
. . x x x    a >= 0   (same row or lower)
. . x x x    b > 0    (strictly to the right)
. . x x x
```

For every valid P-Q pair the check for a complete square is a matter of performing 2 lookups of the tree grid. If trees are found at both of those locations, a square is counted.

About 1,590 trees makes about 2.5 million start pairs. Time for my input: part 1, 0.3 s and part 2, 11 s.

## Notes

- There are about 924,000 possible aligned squares in a 141 x 141 grid. Given by: `(N−1) x N x (2N−1) / 6` where N is the side length.
- Part 1 is a limited version of part 2 (`a = 0`). I kept the faster, simpler function for part 1, and can use it as a partial check for part 2.

### Language lessons learned

- `:` is higher on the order of operations than `+` and `-`. `1:n - 1` is `(1:n) - 1` so brackets are needed: `1:(n - 1)`.
- `strsplit()` returns a list of character vectors, one per input string.
- `utf8ToInt()` accepts only one string, so the rows are joined first.
- `length()` counts the elements of a vector, `nchar()` counts the characters in each string.
- `unique()` on a matrix compares whole rows. `unique(as.vector(m))` works for the values.
- `a:b` includes both ends, and counts downwards if `b` is smaller than `a` `seq_len()` is the safe alternative.
- `which()` returns the positions of the `TRUE` values.
- `0L + 1` results in a double. For an integer counter, use `+ 1L`.

### Things that caught me out

- `paste()` on the output of `strsplit()`, produced character codes for `c(`, `"`, commas and spaces.
- Printing a 141-column matrix is hard to read. Printing `dim()` and a small corner is more useful.

### Other ideas

- Vectorise the inner loop in part 1. For each bottom row `r` and one side `d`, logical AND `&` the row `r - d` with current row `r` to get the columns that have a tree in both rows. AND that sliced at `d` (one to the left other to the right) and add the result to the total.

```R
both <- top & bottom                           # Logical vector
left <- both[seq_len(num_cols - d)]            # That vector's left side
right <- both[(d + 1):num_cols]                # ... right side
num_squares <- num_squares + sum(left & right)
```

- Vectorising the second part stands to improve time quite a lot.
