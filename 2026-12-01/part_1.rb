#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/1

require "stringio"

def solve(input)
  input.readlines.map(&:chomp)
    .tally.sort_by { |n, count| count }.reverse.first(3).map { |x| x.first.to_i }.reduce(&:*)
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

test_input = StringIO.new(<<~TEST_INPUT)
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
TEST_INPUT

tests = {
  test_input => 186276
}.each do |(input, expectation)|
  result = solve(input)
  unless result == expectation
    $stderr.puts <<~ERROR
      Expected: #{expectation}
        Actual: #{result}
    ERROR

    exit 1
  end
end

# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

File.open(File.join(__dir__, 'input.txt'), 'r') do |file|
  puts solve(file)
end
