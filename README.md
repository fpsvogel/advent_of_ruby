# Advent of Ruby

A library and CLI for doing Advent of Code in Ruby.

There are [lots of CLI tools like this](#prior-art). Why make another?

This one does a few things differently:

- It **shows other people's solutions**. This was inspired by Exercism's community solutions ([example](https://exercism.org/tracks/ruby/exercises/circular-buffer/solutions)).
- It's geared toward **leisurely solving puzzles across all years**, though you *can* use it for the competition in December.
- It uses **Git instead of a database** to track the user's progress and current state.

## Installation

```
gem install advent_of_ruby
```

## Usage

To work on a puzzle, create file named for its day inside a directory named for its year, e.g. `2026/01.rb`. Then call `Arb.puzzle` in it:

```ruby
require "arb"
Arb.puzzle
```

Then when you run the file (`ruby 2026/01.rb`), the puzzle input and instructions will be downloaded into the year directory. (And if this is your first time running the gem, you'll be prompted for your Advent of Code session cookie and your editor command.)

Once you've read the instructions, add your solution as well as test input and output from the puzzle instructions:

```ruby
def part_1(input) # `input` is a string
  # your solution here...
end

test = ["test input", 1234]

require "arb"
Arb.puzzle(*test)
```

If the test passes, your solution will run against the real input and you'll be prompted to submit the answer.

If you get stuck, return `:help` to see other people's solutions:

```ruby
def part_1(input)
  :help
end

test = ["test input", 1234]

require "arb"
Arb.puzzle(*test)
```

After you submit a correct answer for Part One, Part Two instructions will be downloaded and you can then add the test output for Part Two:

```ruby
def part_1(input) = # ...

def part_2(input) = # ...

test = ["test input", 1234, 5678]

require "arb"
Arb.puzzle(*test)
```

If the test input for Part Two is different than for Part One, make it an array:

```ruby
test = [["test input 1", "test input 2"], 1234, 5678]
```

For each part that has multiple test cases, make its input and its output an array. Here's an example of Part One (but not Part Two) having two test cases:

```ruby
test = [[["test input 1a", "test input 1b"], "test input 2"], [12, 34], 5678]
```

You can add variant solutions too:

```ruby
def part_1(input) = #...

def part_1_faster(input) = # ...

def part_2(input) = # ...

test = ["test input", 1234, 5678]

require "arb"
Arb.puzzle(*test)
```

If a variant solution doesn't work with the test input, return `:skip` only when running the test:

```ruby
def part_1_faster(input)
  return :skip if Arb.test?
  # ...
end
```

## Running all solutions

Use the `arb` command to run all solutions of a year, or of all years, optionally running only tests and not real input.

```
$ arb           # tests and real input of all years
$ arb 2018      # tests and real input of 2018
$ arb test      # tests of all years
$ arb test 2018 # tests of 2018
```

## Credits for other solutions

For other solutions, thanks to everyone who posted Ruby solutions on [/r/adventofcode](https://www.reddit.com/r/adventofcode) and in these repos:

- <https://github.com/ahorner/advent-of-code>
- <https://github.com/eregon/adventofcode>
- <https://github.com/erikw/advent-of-code-solutions>
- <https://github.com/gchan/advent-of-code-ruby>
- <https://github.com/ZogStriP/adventofcode>

## Prior art

- [AoC-rb](https://github.com/Keirua/aoc-cli)
- [AocRb](https://github.com/pacso/aoc_rb)
- [aoc-cli](https://github.com/apexatoll/aoc-cli)
- [aocli](https://github.com/astley92/aocli)
- [advent_of_code_cli](https://github.com/egiurleo/advent_of_code_cli)
- [advent_of_code_generator](https://github.com/Tyflomate/advent_of_code_generator)
- [advent-rb](https://github.com/dnlgrv/advent-rb)
