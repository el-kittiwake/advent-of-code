/**
 * Advent of Code, 2024, day 1.
 * C++17
 * 
 * Part 1: 1666427
 * Part 2: 24316233
 */
#include <fstream>
#include <iostream>
#include <vector>
#include <unordered_map>
#include <algorithm>
#include <numeric>

// #DEFINE INFILE.... too C for ++. Below is more proper.
constexpr const char* INFILE = "../d1_input";

/**     PART TWO
 * Passing parameters by reference as they are unmodified.
 * Iterate through right until end.
 *      ++<map>[<key>]: Constructs <key> if absent, precrements.
 * Iterate through left until end.
 * For each element check if the current value exists in the frequency map using
 *      .find(<key>): Returns iterator if found, .end() if not.
 *      .end(): The iterator that follows the last element of the container.
 *      ->first & ->second: key and value respectively (used in maps and pairs).
 * If value exists as a key, multiply the key by the value.
 *      Add this to the running result variable.
 */
int partTwo(const std::vector<int>& left, const std::vector<int>& right)
{
    // Frequency map for part 2
    std::unordered_map<int, int> freqMap;
    int result = 0;

    for (auto e : right)
        ++freqMap[e];

    for (auto e : left)
    {
        if (auto found = freqMap.find(e); found != freqMap.end())
            result += e * found->second;
    }

    return result;
}

int main(void)
{
    // Open stream of input file
    std::ifstream inputData(INFILE);

    // Results variables
    int totalOne = 0;
    int totalTwo = 0;

    // Input data vectors
    std::vector<int> leftLocs;
    std::vector<int> rightLocs;

    // Temporary variables, stand in between input stream and data vectors
    int left;
    int right;
    // While there is data. Slip whitespace delimited values into their own
    // variables. .push_back() to put them at the end of respective vectors.
    while (inputData >> left >> right)
    {
        leftLocs.push_back(left);
        rightLocs.push_back(right);
    }
    inputData.close();

    // sort(<first>, <last>): sort ascending. Params are iterators.
    std::sort(leftLocs.begin(), leftLocs.end());
    std::sort(rightLocs.begin(), rightLocs.end());

    /*
    transform_reduce(<first1>, <last1>, <first2>, <init>, <reduceF>, <transformF>)
        firstX:     iterator at start position of container.
        last1:      iterator at end of left container.
        init:       Initial value of the total.
        reduceF:    Function to apply once transform is done. (Ideally associative
                    and commutative operation).
        transformF: Function to perform on every left-right pair.
    std::plus(): addition function
    transformF is a lambda finding the absolute difference between l and r.
    */
    totalOne = std::transform_reduce(leftLocs.begin(), leftLocs.end(),
                    rightLocs.begin(), 0L, std::plus<>(),
                    [](int l, int r){ return std::abs(l - r); });

    totalTwo = partTwo(leftLocs, rightLocs);

    // Output results
	std::cout << "Part 1: " << totalOne << "\n";
	std::cout << "Part 2: " << totalTwo << std::endl;
}
