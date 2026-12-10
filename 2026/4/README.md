# Day 4

The input is a list of damaged barcodes, each a string of six colour codes (`r o y g b v`) with `?` wherever a colour is illegible.

There is a printer that takes a list of instructions and repeats it until the barcode is the right length, truncating the last repeat.

The solution is the shortest instruction list that reproduces every readable colour; the `?` positions can be anything.

Example input:

```text
rg?
?rg?o
rg?
???b
o??
?orgbo
```

For this example, Part 1 gives 14 (2 + 4 + 2 + 1 + 1 + 4) and Part 2 gives 4.

My answers are: 7862 and 1749 for parts 1 and 2 respectively.

## Input

3945 lines, each between 3 and 8 characters. Nothing clever is needed to parse it. `scan()` with `what = character()` gives one string per line, and each string is split into single characters with `strsplit(x, "")`.

```text
"?orgbo" - strsplit ->    "?" "o" "r" "g" "b" "o"
```

## Solution

The counting solution fits for both parts, with some slight change in machinery leading up to that counting.

Part 1's solution is the sum of each barcode's shortest instruction list.

Part 2's solution is the length of the instruction list when all new lines are removed and the barcodes within are treated as one long barcode.

### Counting

At first I was thinking of it as building the instruction list and fitting the known letters into it. In the end the way was to do that the other way round and ask which period `p` the barcode is consistent with.

With an instruction list of length `p`, output position `i` comes from instruction `i %% p`. So the positions split into `p` [residue classes](https://artofproblemsolving.com/wiki/index.php/Residue_class), and every legible position in a class has to share one colour; the ? positions are free. A period works only if every class holds at most one distinct readable colour, a `?` is allowable. Classes that are all `?` don't matter.

Working through `?orgbo`:

```text
index    0  1  2  3  4  5
char     ?  o  r  g  b  o

p = 2    0  1  0  1  0  1
         class 0 = {?, r, b}  NOK  r != b

p = 3    0  1  2  0  1  2
         class 1 = {o, b}     NOK

p = 4    0  1  2  3  0  1
         class 0 = {?, b}     ok
         class 1 = {o, o}     ok
         class 2 = {r}        ok
         class 3 = {g}        ok  ->  answer 4  (e.g. "borg")
```

The answer is the smallest passing `p`, found by looping upwards from 1 to `p = n`. `p = n` always passes because every position gets its own class, so the loop will always end here.

In R a vectorised solution was chosen:

```text
chars     ?  o  r  g  b  o
is_known  F  T  T  T  T  T          chars != "?"
class_id  0  1  2  3  0  1          pos %% p       (p = 4)
              │
              v  split(chars[is_known], class_id[is_known])
$`0` "b"    $`1` "o" "o"    $`2` "r"    $`3` "g"
              │
              v  vapply(..., length(unique(g)) <= 1, logical(1))
TRUE TRUE TRUE TRUE  -- all() ->  TRUE
```

Masking out `?` before splitting means the groups count only unique letters. It also gives any all-`?` barcodes a count of 1 by default because `split()` returns an empty list, `vapply` returns `logical(0)`, and `all(logical(0))` is `TRUE`.

### Part 1

The total is counted by `sum(vapply(barcodes, min_period, integer(1)))`. It completes in about 0.8 s, probably mostly accounting for the ~3945 × (up to) 8 `split()` calls.

### Part 2

Only the input changes, the new lines are removed and the individual barcodes are joined together.

```text
"rg?" "?rg?o" "rg?" ...  -- paste(collapse = "") -> "rg??rg?org????bo???orgbo"
                         -- strsplit()           ->  one long character vector
```

My example joins to a 24-character string with period 4 (`rgbo`).

On the real input (tens of thousands of characters) it took 17 s to complete, for an answer of 1749.

## Notes

### Language lessons learned

- `split(x, f)` a "group by" function. It turns `f` into a factor and returns a named list with one element per level. Names are strings (`groups[["0"]]`), and levels follow sorted order, not first appearance.
- `vapply` applies a function on a data structure. It preallocates, and checks every result against the declared type. It stops with a clear error.
- `str(x)` straight after creating something shows its type and length.

### Things that caught me out

- `[ ]` vs `[[ ]]` on lists. `barcode_vec[2]` is a list of length 1, while `barcode_vec[[2]]` is the character vector inside it.

### Other ideas

1. Last-write-wins (replacing `split()`). Give each class a slot and assign every known letter to its class's slot. With repeated writes the last write wins, then check that every letter equals its slot. If a class has two different letters, at least one won't match. This removes the need to sort, list and no need for closures. This should speed up Part 2 quite a lot.

   ```text
   letters   o  r  g  b  o        (only known colours, ?orgbo, p = 4)
   class     1  2  3  0  1
   slot[]    after writes:  [0]=b [1]=o [2]=r [3]=g
   check     o=o r=r g=g b=b o=o  ->  valid
   ```
