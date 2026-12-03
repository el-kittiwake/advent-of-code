# Day 2

The input is a string, this string is a program that a robot follows. Each letter in the string is a certain colour. Each colour corresponds to a waypoint on a path the robot follows, the path is a repeating pattern of the colours `roygbv`. This pattern continues forever.

Section of the path:

```text
roygbvroygbvroygbvroygbvroygbv....
```

Example robot program input:

```text
gyrovygo
```

The above example results in: 25 for part 1 and 43 for part 2.

Every move costs between 1 and 6 steps. A move must always be made, so moving to the same colour again costs a full lap of 6, not 0. The solution to the task is the total distance travelled, starting on red.

My answers are: 3798 and 6313 for parts 1 and 2 respectively.

## Input

The input is a single line of 1053 letters, each one of `r o y g b v`. The colours are spread fairly evenly, and blue never appears in my particular input.

The file is passed as an argument read by `commandArgs()` and is read into a string with `scan()`. This string is converted to an integer vector with `utf8ToInt()`, which is indexed to `roygbv` with `match()`.

This is where the solutions diverge and the colour_index is sent to each solver function in turn.

`match()` turns each character into its position in the pattern. Anything not in the pattern becomes `NA`, and `parse_program()` stops on that.

Working for the example above:

```text
"gyrovygo" -> utf8ToInt -> 103 121 114 111 118 121 103 111
"roygbv"   -> utf8ToInt -> 114 111 121 103  98 118
match                   ->   4   3   1   2   6   3   4   2
                             (r=1 o=2 y=3 g=4 b=5 v=6)
```

## Part 1

Find the total distance travelled when the robot follows the program exactly as it is in the input.

### Part 1 solution

The path repeats `roygbv` continuously, so the robot's absolute position doesn't matter, only the colour it is standing on. No need to loop over the path because each move depends only on the current colour and the target colour.

```text
position:   1  2  3  4  5  6 |  7  8  9 10 11 12 | 13 14 ...
colour:     r  o  y  g  b  v |  r  o  y  g  b  v |  r  o ...
index:      1  2  3  4  5  6 |  1  2  3  4  5  6 |  1  2 ...
```

The distance `from` one colour `to` the next is:

```text
d = ((to - from - 1) %% 6) + 1
```

First thought: `gap %% 6`. However, this gave values of 0 to 5, but a move must cost 1 to 6, and a gap of 0 (same colour) has to cost a full rotation of 6. Running through `%%` treats 0 and 6 as the same value and picks 0, so I shift the range before the wrap and shift it back afterwards:

```text
gap -> gap-1 -> (gap-1)%%6 -> +1 = distance
 0      -1           5           6          (same colour: full rotation)
 1       0           0           1          (next colour along)
 5       4           4           5
-1      -2           4           5          (one back = 5 forward)
```

Gaps can be -5 to 5, because a colour later can come first. R's `%%` returns a non-negative result for a positive divisor (`-2 %% 6` is `4`), so negative gaps come back round to the correct forward distance with nothing else required. In some languages (C and C++ included) `%` can be negative.

`diff()` returns a vector of all the gaps. Inserting the start (red = 1) gives
the first move for free:

```text
program                g   y   r   o   v   y   g   o
indexes          1 |   4   3   1   2   6   3   4   2     (leading 1 = start on red)
diff                   3  -1  -2   1   4  -3   1  -2
(d - 1)%%6 + 1         3   5   4   1   4   3   1   4     = 25
```

## Part 2

The instructions in the program can now be rearranged, so long as the colour counts remain the same. At every move the robot is given the remaining instruction that carries it furthest, and the answer is the total distance of the rearranged program. This also turns out to be the maximum distance possible.

### Part 2 solution

From the current colour `c`, a move to a different colour costs:

```text
colour:    c    c-1   c-2   c-3   c-4   c-5      (c-1 = one step back round the
distance:  6     5     4     3     2     1        colour rotation)
```

Part 2 is deceptively simple. Stay on the current colour while any are left, then step backwards to the nearest colour that still has instructions remaining. Exhausted colours never come back, so the program is always one block per colour, in the same fixed order from red:

```text
r --> v --> b --> g --> y --> o        (empty colours are skipped)
1     6     5     4     3     2         indexes
```

Count each colour once, build the blocks in that order, then reuse the Part 1 distance function:

Example: the same program `gyrovygo`. It has one `r`, one `v`, two each of `g`, `y` and `o`, and no `b`:

```text
colour       r    v    b    g    y    o        (visit order)
count        1    1    0    2    2    2
rearranged   r    v    -    g g  y y  o o      -> "rvggyyoo"
distance     6    5    -    4 6  5 6  5 6      = 43
```

Rearranging increases the total from 25 to 43. There are no blues, so the jump from `v` to `g` is two steps back and costs 4.

Sanity check: every move costs at most 6, so the total is at most 6 x 8 = 48 for the example. The difference (48 - 43 = 5) is the backward steps taken between blocks: 1 (r to v) + 2 (v to g, skipping blue) + 1 (g to y) + 1 (y to o) = 5, giving 43. My real input has the same shape: at most 6 x 1053 = 6318, minus 5, giving 6313.

## Notes

- The robot always starts on red. The start colour does seem to matter: one `r` and one `o` gives 7 starting on red, but 11 starting on orange.

### Language lessons learned

- `&&` is non-vectorised and takes a single logical statement per side, it stops as soon as the answer is known. `&` is the vectorised equivalent which evaluate element by element and returns a logical vector.
- `args[0]` is empty in R. The script name is not in `commandArgs(trailingOnly = TRUE)` either. It comes from the `--file=` entry in the full `commandArgs()`.
- `tabulate(nbins = 6)` rather than `table()`. `table()` drops colours that never
  appear, which would break the position/colour alignment.

### Things that caught me out

- Stale comments were a very common post review fix.
- I use VSCode and its R extension needs `jsonlite` and `languageserver`. Compiling from source failed because a third-party apt repository had replaced a library. Precompiled packages from Posit Package Manager was a smooth fix.

### Other ideas

- Use characters instead of numeric codes. `strsplit()` and `match()` against `c("r", "o", ...)`. Reads well but a little roundabout.
- Bigram count. Build a distance table (6 x 6) of all possible pairs of colours. Count the number of times each pair occurs in the program and multiply these counts by their respective values in the table. Sum those products for the total. It is overkill at this size.
- Sorting part 2: Sort the indexes with the key `(red_index - idx) %% 6`, which ranks colours by backward distance from red. It gives the same rearranged program without counting.
- A `while` loop that always picks the best remaining colour, using a count per colour: O(n), with about 6 checks per move. A useful brute-force check that the per-move rule really does give one block per colour.
