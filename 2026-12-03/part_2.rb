#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/3#part2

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

  def square_points(x, y, s, r)
    [
      [x + s - r, y + r],     # tree top-right
      [x + s - 2 * r, y + s], # tree bottom-right
      [x - r, y + s - r],     # tree bottom-left
    ]
  end

  def square_at?(x, y, s, r)
    square_points(x, y, s, r).all? { |(x, y)| in_bounds?(x, y) && self[x, y] }
  end
end

def solve(input)
  forest = Forest.parse(input)
  squares = 0
  forest.each do |x, y|
    size = [forest.width, forest.height].max
    1.upto(size - 1) do |s|
      break unless forest[x, y] # tree at origin

      0.upto(s - 1) do |r|
        squares += 1 if forest.square_at?(x, y, s, r)
      end
    end
  end

  squares
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  <<~TEST => 1,
    #...#
    .....
    .....
    .....
    #...#
  TEST
  <<~TEST => 1,
    .#...
    ....#
    .....
    #....
    ...#.
  TEST
  <<~TEST => 1,
    ..#..
    .....
    #...#
    .....
    ..#..
  TEST
  <<~TEST => 1,
    ....#..
    .......
    #......
    .......
    ......#
    .......
    ..#....
  TEST
  <<~TEST => 6,
    #..#..#
    .......
    .......
    #..#..#
    .......
    .......
    #..#..#
  TEST
  <<~TEST => 6,
    ..#....
    ....#..
    .#....#
    ...#...
    #....#.
    ..#....
    ....#..
  TEST
  <<~TEST => 5,
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#
  TEST
  <<~TEST => 196,
    #######
    #######
    #######
    #######
    #######
    #######
    #######
  TEST
}.each_with_index do |(input, expectation), tn|
  result = solve(StringIO.new(input))
  unless result == expectation
    $stderr.puts <<~ERROR
      Test #{tn + 1}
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
