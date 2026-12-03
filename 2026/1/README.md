# Day 1

We are given a list of container IDs. Many of these IDs are repeated. Example below:

``` text
15
8
22
15
63
8
15
41
22
15
8
5
15
22
41
8
```

Part 1 asks for the three most common IDs, and part 2 asks for the three least common. In both cases the puzzle answer is the three IDs multiplied together.

Counts for that list: 15 appears 5 times, 8 four times, 22 three times, 41 twice, and 5 and 63 once each. With `n = 3`, part 1 gives 15 * 8 * 22 = 2640 and part 2 gives 41 * 5 * 63 = 12915.

My answers are: 228101132 and 82294380 for parts 1 and 2 respectively.

## Input parsing

My input has 2008 numbers, one per line, all three digits. That means at most 900 distinct IDs (100 to 999), so a frequency table is small.

The script takes arguments, the first of which (only the first is used) has to be the file name of the input. This is done with a simple `commandArgs()` call with a no argument guard.

The file is read using `scan()` into a vector. If the given file cannot be found execution ends and a message is printed. This is all performed by a helper `readIds()` which lives in `helpers.R`. This is loaded with `source()` in the main script.

## Solution for both parts

The whole thing follows the sequence below:

```text
ids -> table() -> sort(decreasing) -> head(n) -> names() -> as.numeric() -> prod()
                                   OR tail(n) 
```

The frequency table is created using `table()`. This table is fed into `sort()` which sorts the data by frequency in descending order `decreasing = TRUE`.

Parts 1 and 2 are now handled by independent functions `solveOne` and `solveTwo`. These both check the data for tied frequencies between `n = 3` and `n + 1 = 3` as this situation could lead to a false solution (and likely means corrupt input data for an AoC puzzle).

- `solveOne` takes the product of the 3 most frequent IDs
- `solveTwo` takes the product of the 3 least frequent IDs

These values are then passed to a helper function which takes the `names()` of the now n long frequency table (the IDs) and converts them to numbers using `as.numeric()`. Finally returning the product of those n IDs.

### Part 1 specifics

Find the `n = 3` IDs that occur most often and multiply them together.

Visual example with the example input above:

```text
table(ids)         name:   5   8  15  22  41  63
                   count:  1   4   5   3   2   1

sort(decreasing)   name:  15   8  22  41   5  63    (5 and 63 tie; either order)
                   count:  5   4   3   2   1   1
                          \________/
                           head(3)  ->  15, 8, 22  ->  prod = 2640
```

A table is an integer vector with a "heading" of names, these names are strings. these need to be converted to numbers before performing any arithmetic on them. I used `as.numeric()`.

`head()` keeps the names of the table attached, which is key for removing the IDs from the highest frequency.

### Part 2 specifics

Same idea as part 1 but from the other end. Find the `n = 3` IDs that occur least often and multiply them together.

The table is already sorted, so the least common IDs are at the tail end. There is no need to sort again.

Visual example with the example input above:

```text
sort(decreasing)   name:  15   8  22  41   5  63
                   count:  5   4   3   2   1   1
                                      \_________/
                                       tail(3)  ->  41, 5, 63  ->  prod = 12915
```

## Design decisions

- `hasTieAtCutoff()` only returns `TRUE` or `FALSE`. The caller then decides what to do about it, so changing how to handle this unlikely and minor error is a one-word edit.
- The sorted-descending frequency table is a relatively arbitrary choice. An ascending table would swap the two answers.

## Notes

R was completely new to me today. Some things that I found notable:

- Everything was a vector. No looping anywhere today.
- Indexing starts at 1, and `[[ ]]` extracts a single value without its name.
- `<-` is for assignment and `=` is for naming arguments.
- A function returns the value of its last expression. `return` can be used for early exits.
- Roxygen-style `#'` blocks are a nice way to document.
- Helpers live in `helpers.R` and are loaded with `source()`, which is relative to the working directory, not to the script.
- Style for this year: snake_case (to satisfy `lintr`) and 2-space indentation.

### Language lessons learned

- `stopifnot()` stops unless the expression is true, so the check is `file.exists(path) && !dir.exists(path)`. My first attempt had the negation on the wrong term, which could never be true.

### Things that caught me out

- Stale session state: After renaming variables I got the old results while running against the example. I had missed updating one parameter so R used existing data, instead of raising "object not found". Running `Rscript` in a fresh terminal was a good way to check for this issue.
- My first writeup of `hasTieAtCutoff()` had an `if` that computed `FALSE` and then threw it away, and a second `if` without an `else` that returned `NULL` when it was false. Early exits need `return()`, and the last expression is the return value. A variable name can be the last expression.
- When working on part 2 I ended up with the `topIds` variable holding the least common IDs. I should try to name my variables relating to their content, not the process that uses or creates them.
- Under `Rscript` warnings print after the output of the top level call, so the results can appear before the warning. `immediate. = TRUE` can fix that if the order is important.
- `source()` paths are relative to the working directory, not to the script. The relative path to `helpers.R` will break if I launch from another folder. This caught me out early on and will likely catch me out again!

### Other ideas

During working on this I came upon a few other ideas that may have worked for this puzzle and may be useful later.

- `tabulate()`, the closest to building a C array of counts. It counts positive integers directly, with no strings or conversions needed:

```text
counts  = tabulate(ids)                      # counts[i] = occurrences of ID i
topIds  = order(counts, decreasing)[1:3]     # positions work as IDs
```

- Sort the data and use `rle()` then pick the longest or shortest runs.

- `read.table()` would also load the file, but it returns a data frame for what is a plain list of numbers, so `scan()` fits better. `readLines()` is the general-purpose choice for text and grid puzzles.
