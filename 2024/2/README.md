# Day 2

I am given a list of whitespace separated numbers. Each line is a "report". Example below:

``` text
45 47 49 51 53
10 13 16 14 18
5 7 9 9 12
20 24 30 33 36
60 55 58 52 48
8 9 10 12 99
```

Each report is either "safe" or "unsafe", the three rules for safe are:

1. The difference between numbers is always increasing or decreasing.
   * `10 13 16 14 18` violates this rule.
1. The difference between numbers is no less than one.
   * `5 7 9 9 12` violates this rule.
1. The difference between numbers is no more than three.
   * `20 24 30 33 36` violates this rule.

My input file has 1000 lines, each with no more than 8 values, each value no more than double figures. My results should be well within the bounds of an integer.

My answers are: 598 and 634 for parts 1 and 2 respectively.

## Input parsing

The input file is opened and processed as a `std::ifstream`, read linewise in a for loop. Each line can be processed independently, so the only data structure needed is a string.

This string is then converted into a vector of integers.

## Part 1

The solution is the total number of safe reports, using the numbers as they are given in the input file.

### Part 1 solution

Using the function `adjacent_difference` I fill a vector with the differences between each value (the first element of this vector is the first element of the source vector).

Safe checking is then done by placing the minimum and maximum differences into a pair (using `minmax_element`). This pair is checked for value 1 or above and 3 or below, for both positive and negative values. Code below:

`(*min >= 1 && *max <= 3) || (*max <= -1 && *min >= -3)`

## Part 2

The solution is the total number of safe reports. With the ability to remove at most one number if required.

### Part 2 solution

This one took me a little too long in retrospect. I was overthinking and overcomplicating what was a really simple solution.

If part 1 passes then part 2 passes automatically. If part 1 comes back as unsafe, then I need to find the right number to remove.

Ultimately I went for the naive solution of removing each number from the set one at a time until a safe set is found or all sets are unsafe. While not optimal, this is fine with only 1000 lines and at most 8 numbers per line.

## Notes

If I hadn't got stuck with a bad approach and some other issues (talked about below) this would have been another quick one. Again, even the supposedly simple ones gave me opportunities to learn

### Lessons learned

I mixed up `reserve` vs `resize` when preparing `diffs` for use. This led to `diffs` appearing empty after `adjacent_difference`. Ultimately this was fixed by using `back_inserter`, but the differences should be known:

* `reserve()` allocates capacity, not size.
* `resize()` changes the container to contain the given number of elements.

Like with yesterday, I neglected to pass the `currLine` string by reference. According to core guidelines it should be `const string&`. Similarly, in my initial part one solution I returned an int where I should have been using a boolean.

My initial check for safety used five passes over `diffs`. This was replaced by the single-pass `minmax_element` expression and a pair of comparisons. I was using `all_of` and `any_of`, shown below:

``` C++
if (
    std::any_of(numbers.begin() + 1, numbers.end(), [](int i) {return i == 0;}) 
    || std::any_of(numbers.begin() + 1, numbers.end(), [](int i) {return i > 3;})
    || std::any_of(numbers.begin() + 1, numbers.end(), [](int i) {return i < -3;})
    || (!std::all_of(numbers.begin() + 1, numbers.end(), [](int i) {return i > 0;})
    && !std::all_of(numbers.begin() + 1, numbers.end(), [](int i) {return i < 0;}))
    ) {
        return 0; }
```
I had a couple of segfaults that sent me round the houses a bit, good opportunity to re-establish familiarity with GDB.

The first one was because `fillStruct` declared a local `repData_t currRep`, shadowing the caller's struct entirely. main's `currRep.numbers` stayed empty, so `minmax_element(diffs.begin()+1, diffs.end())` ran on an invalid range. Fixed by passing `repData_t&` into the fill function and actually writing into it.

The second one was in the brute-force rewrite. Three bugs working together to hurt me:

1. Using `numbers.erase(i)` invalidates iterator `i` all the way to `.end()`. `++i` then increments the invalid iterator which is an undefined behaviour.
1. `numbers` edited in place. Each pass of the loop was shrinking the vector and not testing copies with a single removed value.
1. Not clearing `diffs` between candidate sets. Causing `back_inserter` to append to the existing diffs vector in the `calcDiffs` function, rather than replacing it.

This whole mess was fixed by deep copying the original `repData_t` struct to a new one. Then it was easy to erase the current value from the set and recompute the diffs before checking the safety.

My first part two answer of 620 was too low. Initially I was using a manual direction-flag and just taking the sign of the first difference and using it to decide on rule 1 (always in/decrease). This of course will not account for all cases and will only work when the first number is the one needing removing.

Example: `10 1 2 3 4` (diffs: `10, -9, 1, 1, 1`). The first bad diff suggests removing `numbers[1]`, which won't test as safe. Removing `numbers[0]` will test as safe.

In my direction-flag version I needed to convert an iterator to an index. This was new to me and achieved by `std::distance(<container>.begin(), <iterator>)`.

### Possible alternative methods

A direction-flag loop could work for part two and would be more optimal, but the risk of mistakes is high and the payoff essentially non-existent.

Even though all of the following should be faster than the chosen method, at report length n <= 8 the O(n²) cost is a trifle. The alternatives only matter if report length grows substantially.

#### State tracking/branching

The direction-flag method could be made more robust by tracking two states as we iterate through the set:

* state A: "sequence so far is valid, no skip used yet"
* state B: "sequence so far is valid, one skip already used"

When a rule breaking value in the set is met at `numbers[i]`, then branch:

``` text
Option 1: skip numbers[i-1] -> compare numbers[i] against numbers[i-2]
Option 2: skip numbers[i]   -> compare numbers[i+1] against numbers[i-1]
```

Once branched, set state to B. Iteration continues along both branches until a further rule breaker is found or the end is reached. Only one of them needs to be safe for the count of safe reports to increase.

#### Targeted brute-force

A similar option is to omit the state tracking part and reuse existing `checkSafe`/`calcDiffs` for both possible candidates.

When a rule breaker is found two new sets are rerun through `calcDiffs` and `checkSafe` with the offending `numbers[i]` and `numbers[i-1]` removed. Only one of them needs to be safe for the count of safe reports to increase.

This would be faster than the chosen brute-force option, however marginally slower than the state tracking method as it has to completely rerun the diff and checking process for each candidate.

#### Two-pointers

Another option is to have a pointer tracking the last good value and another one value ahead. These are compared and when a rule breaker is found two things happen, one after the other:

1. Second pointer `i` is skipped to `i+1`. First pointer `i-1` is compared to second `i+1`. If good, the pointers continue as before until a rule breaker is met or the end reached.
1. First pointer `i-1` is skipped, falls back to `i-2`. Second pointer `i` is compared to first `i-2`. If good, the pointers continue as before until a rule breaker is met or the end reached.

Only one of these branches needs to be safe for the count of safe reports to increase.
