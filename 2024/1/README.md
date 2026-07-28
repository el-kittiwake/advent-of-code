# Day 1

I am given two lists in the form of a whitespace delimited text file. Each column is a list of "location IDs". Example below:

``` text
3   5
4   2
3   9
2   7
4   2
4   2
```

My input file has 1000 lines and each location ID is less than 100000. My results should be well within the bounds of an integer.

My answers are: 1666427 and 24316233 for parts 1 and 2 respectively.

## Input parsing

The input file is opened and processed as a `std::ifstream`, read linewise. Because the file consists of two whitespace delimited integers per line, using the `>>` operator is adequate enough to extract the values from the stream and place them into given variables.

## Part 1

The solution is the total distance between each location in the left list against each location in the right list. Starting with the 2 smallest location IDs in each list followed by the second smallest and so on.

### Part 1 solution

Sorting each list ascending and summing each value in turn is the naive and probably optimal solution.

After sorting I used:
    `transform_reduce(<first1>, <last1>, <first2>, <init>, <reduceF>, <transformF>)`
to sum the differences. [The function](https://en.cppreference.com/cpp/algorithm/transform_reduce) walks two containers performing the transform function on each one. The reduce function is called on the results.

Operation on example values:

``` text
left:   [2, 3, 3, 4, 4, 4]
right:  [2, 2, 2, 5, 7, 9]
         │  │  │  │  │  │
      transformF (abs(l-r)) applied pairwise
         │  │  │  │  │  │
         0  1  1  1  3  5
         └──┴──┴──┴──┴──┘
              reduceF (plus()) collapses left to right,
              starting from init (0)
                    │
                   sum = 11
```

## Part 2

The answer is found by multiplying the left value by the number of times that value appears in the right list. Duplicates in the left are processed and not ignored.

### Part 2 solution

The method I chose was to use a frequency map (using `std::unordered_map`). Each value in the left is an individual and unique key. The values of that map are the total count of occurrences on the right.

Initially the right is iterated through. Its value is checked for existence as a key in the frequency map. If found the value at that key is incremented, if not found the key is initialised with a value of 1.

Adding to a map can be done in a number of ways, the four below seemed most suitable for this task:

* Using the `operator[ ]`: `freqMap[i]` returns a reference to `i`'s value default constructing it if it does not exist. Returns the reference either way.
* Using `.insert(std::make_pair(<key>, <value>))`: Inserts the k/v pair if not already present, does nothing otherwise. The pair is created regardless by the `std::make_pair()` call.
* Using `.emplace(<key>, <value>)`: Inserts the k/v pair if not already present. Constructs the k/v in place in the map's memory. This skips the intermediate pair, depending on implementation.
* Using `.try_emplace(<key>, <value>)`: Checks whether \<key> exists and only constructs the \<value> if insertion will occur.

For this task any of them should work with almost indiscernible speed differences. However, the operator[ ] solution chosen was so short and cool, I chose that. After having tried .emplace().

The next step is to iterate through left, checking for its value as a key. If found the key is multiplied by the value (left by number of times left appears in right). This result is added to the total result.

## Notes

A nice straightforward start to the year. Gave me the opportunity to feel like I know what I'm doing! But even with the relatively simple ones, I learned new things.

### Lessons learned

Using `constexpr const char* INFILE =` instead of the usual C `DEFINE`. INFILE is a string literal, which is a character pointer (type `const char*`). Pointers have two components that can be constant: the pointer itself, and its pointee. `constexpr` only constrains the pointer; the separate `const` before char is what makes the pointee immutable. The const is also required for the type.

* `constexpr` denotes a value that must be computable at compile time.
* `const` denotes a value that cannot be modified after initialisation (read-only).

I used a few C versions of functions at first. The instance with the most potential for harm was probably in an older version of the summing loop for part 1, where I used `abs()` initially. This worked out fine because the types were int. But if types changed then it could silently cause bugs.

One efficiency mistake I was making was in using `.at()` to index my vectors. This forces a bounds check (can throw `std::out_of_range`), which is unnecessary overhead when the limits of the container are known. `operator[]` is the better and more efficient choice. However, accessing out of bounds memory with operator[] is undefined and could lead to a crash or worse.

Passing parameters by reference `&param` is something I should be more aware of. I do that with my `partTwo()` function, but initially I was passing the value. As these parameters are not changed by the function, passing as reference saved making a copy of 2000 integers.

`.emplace()` doesn't guarantee not constructing the node on a duplicate key. Initially I thought it did, however `.try_emplace()` is the method that functions this way.

### Possible alternative methods

I could have used `std::equal_range` from `<algorithm>`. This method requires a sorted input and as part 1 already uses a sorted input, this is a "free" step for part 2.

[The function](https://en.cppreference.com/cpp/algorithm/equal_range) returns a pair of the first and last location the desired value was found. Doing something like `std::equal_range(right.begin(), right.end(), left[i])` for each left element. Advancing the first iterator as we progress to prevent treading the same path repeatedly.

Another option to try could have been a "[two pointer](https://medium.com/@0shel_/mastering-the-two-pointer-algorithm-a-powerful-technique-for-efficient-problem-solving-9d43f676de16)" method. Starting from the first element on both arrays and running through them together.

Read the left value and find it on the right:

* Skip values smaller than left.
* Continue the left loop when larger values are met.

Once the first matching value is found, mark that position. Iterate the right pointer until the value no longer matches. Calculate the number of matches, then add to the running result total. Do this until the end.

Two pointers is very versatile and a useful method to know. But for today it was nice enough to do the frequency map and save other methods for later.
