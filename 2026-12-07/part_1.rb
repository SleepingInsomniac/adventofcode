#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/7

require "stringio"

class Node
end

class AbsNode < Node
  def initialize(map, name, x, y)
    @map = map
    @name, @x, @y = name, x, y
  end

  def to_s
    "#{@name}: (#{@x}, #{@y})"
  end

  def location
    [@x, @y]
  end
end

class FromNode < Node
  def initialize(map, name, rx, ry, other)
    @map = map
    @name, @rx, @ry, @other = name, rx, ry, other
  end

  def other = @map[@other]

  def location
    other_loc = other.location
    [other_loc[0] + @rx, other_loc[1] + @ry]
  end
end

class BetweenNode < Node
  def initialize(map, name, n1, n2)
    @map = map
    @name, @n1, @n2 = name, n1, n2
  end

  def n1 = @map[@n1]
  def n2 = @map[@n2]

  def location
    x1, y1 = n1.location
    x2, y2 = n2.location
    [x1 + (x2 - x1) / 2, y1 + (y2 - y1) / 2]
  end
end

def solve(input)
  map = {}

  input.each_line(chomp: true) do |line|
    case line
    when /is at/
      match = line.match(/^(?<key>[A-Z]+) is at (?<x>[\+\-]?\d+),(?<y>[\+\-]?\d+)/)
      map[match[:key]] = AbsNode.new(map, match[:key], match[:x].to_i, match[:y].to_i)
    when /is between/
      match = line.match(/^(?<key>[A-Z]+) is between (?<r1>[A-Z]+) and (?<r2>[A-Z]+)/)
      map[match[:key]] = BetweenNode.new(map, match[:key], match[:r1], match[:r2])
    when /is [+-]\d+,[+-]\d+ from/
      match = line.match(/^(?<key>[A-Z]+) is (?<x>[\+\-]?\d+),(?<y>[\+\-]?\d+) from (?<rel>[A-Z]+)/)
      map[match[:key]] = FromNode.new(map, match[:key], match[:x].to_i, match[:y].to_i, match[:rel])
    else
      raise "Unknown instruction: #{line}"
    end
  end

  map["SHOVEL"].location.join(',')
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  <<~TEST_INPUT => "10185,13797",
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
  TEST_INPUT
}.each do |(input, expectation)|
  result = solve(StringIO.new(input))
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
