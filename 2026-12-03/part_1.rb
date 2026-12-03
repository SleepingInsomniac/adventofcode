#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/3

require "stringio"
require_relative "../lib/dot_display.rb"

class Forest < DotDisplay
  def self.parse(io)
    lines = io.readlines(chomp: true)
    forest = new(lines[0].size, lines.size)
    lines.each_with_index do |line, y|
      line.chars.each_with_index do |char, x|
        forest[x, y] = true if char == "#"
      end
    end
    forest
  end

  def square_at?(x, y, s)
    return false unless self[x + s, y]     # tree top-right
    return false unless self[x + s, y + s] # tree bottom-right
    return false unless self[x, y + s]     # tree bottom-left
    true
  end
end

def solve(input)
  forest = Forest.parse(input)
  squares = 0
  forest.each do |x, y|
    size = [forest.width - x, forest.height - y].min
    1.upto(size - 1) do |s|
      break unless forest[x, y] # tree at origin

      squares += 1 if forest.square_at?(x, y, s)
    end
  end

  squares
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

test_input1 = StringIO.new(<<~TEST_INPUT)
#...#
.....
.....
.....
#...#
TEST_INPUT

test_input2 = StringIO.new(<<~TEST_INPUT)
.#..#
.....
.....
.#..#
.....
TEST_INPUT

test_input3 = StringIO.new(<<~TEST_INPUT)
.....
.....
.##..
.##..
.....
TEST_INPUT

test_input4 = StringIO.new(<<~TEST_INPUT)
#.###
.##.#
##.##
.#.#.
.##.#
TEST_INPUT

test_input5 = StringIO.new(<<~TEST_INPUT)
    #.#.#
    .....
    #.#.#
    .....
    #.#.#
TEST_INPUT

tests = {
  test_input1 => 1,
  test_input2 => 1,
  test_input3 => 1,
  test_input4 => 1,
  test_input5 => 5,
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
