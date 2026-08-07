/**
 * Advent of Code, 2024, day 2.
 * C++17
 * 
 * Part 1: 598
 * Part 2: 634
 */
#include <fstream>
#include <sstream>
#include <iostream>
#include <vector>
#include <numeric>
#include <algorithm>
#include <iterator>
#include <cassert>

constexpr const char* INFILE = "../d2_input";

/**
 * Struct to handle report data and conditions
 * No need for typedef in C++
 * Default for bool according to C.48
 */
struct repData_t {
    bool safe = false;
    std::vector<int> numbers;
    std::vector<int> diffs;
};

/**
 * Create vector of ints from string of values.
 * getline(<input>, <output>, <delim>): Split an input stream by a delimiter.
 */
void makeStruct(repData_t& currRep, const std::string& currLine)
{
    //Make a stream from the string for processing with getline()
    std::stringstream sstream(currLine);
    std::string token;

    // Fill vector with integers from string
    while (getline(sstream, token, ' '))
        currRep.numbers.push_back(std::stoi(token));
}

/**
 * Fill diffs vector with differences from number set.
 * Requires the diffs vector to be empty when called.
 * adjacent_difference(<start>, <end>, <output start>): Fills output container
 *      with: value of first element, then difference between each adjacent pair.
 *      Defaults to subtraction. Can take a custom criterion.
 * back_inserter(<container>): Creates an iterator to allow for insertion of
 *      new element at the end of the container.
 *      Only for containers with a .push_back() method.
 */
void calcDiffs(repData_t& currRep)
{
    //Fill vector of differences
    std::adjacent_difference(currRep.numbers.begin(), currRep.numbers.end(),
                             std::back_inserter(currRep.diffs));
}

/**
 * Helper for part functions. Checks validity of a report struct.
 * To prevent single value set crash: assert(currRep.diffs.size() >= 2);
 * minmax_element(<start>, <end>): Returns a std::pair of the min and max values
 *      found in the range.
 */
bool checkSafe(repData_t& currRep)
{
    // Single pass, 2 comparisons
    auto [min, max] = std::minmax_element(currRep.diffs.begin() + 1, currRep.diffs.end());
    bool safe = (*min >= 1 && *max <= 3) || (*max <= -1 && *min >= -3);

    return safe;
}

/**
 * Solution to part 1 (and by extension to some of part 2)
 */
void partOne(repData_t& currRep)
{
    //Fill diffs vector.
    calcDiffs(currRep);

    //Check and set safe for current report
    currRep.safe = checkSafe(currRep);
}

/**
 * A line only gets here if it is deemed unsafe by partOne checking.
 * Using indexing because iteration will break on each iteration, but .erase()
 *         requires iterator.
 */
bool partTwo(repData_t& currRep)
{
    for (std::size_t skip = 0; skip < currRep.numbers.size(); ++skip)
    {
        repData_t candidate;
        candidate.numbers = currRep.numbers;
        candidate.numbers.erase(candidate.numbers.begin() + skip);

        calcDiffs(candidate);
        if (checkSafe(candidate))
            return true;
    }
    return false;
}

// Open file, loop through lines, run puzzle code, return values.
int main (void)
{
    //Output variables
    int partOneRes = 0;
    int partTwoRes = 0;

    //Open input file as a filestream
    std::ifstream inputData(INFILE);

    //Loop through the file linewise until the file ends
    for ( std::string currLine; getline(inputData, currLine); )
    {
        //diff/safe struct for the current line "report"
        repData_t currRep;
        makeStruct(currRep, currLine);

        //Solve puzzle. Part 1 safe is part 2 safe by default.
        // part 1 unsafe could be part 2 safe.
        partOne(currRep);

        if (currRep.safe)
        {
            ++partOneRes;
            ++partTwoRes;
        } else {
            partTwoRes += partTwo(currRep);
        }
    }

    // Output results
    std::cout << "Part 1: " << partOneRes << "\n";
    std::cout << "Part 2: " << partTwoRes << std::endl;
}
