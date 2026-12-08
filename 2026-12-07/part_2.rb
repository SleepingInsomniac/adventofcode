#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/7#part2

# This solution doesn't work because some instructions cancel out.
# It really needs a solver like rulp from 2025 day 10 part 2.
# I'm happy with the improvements from part 1 so just committing as is.

require "stringio"

class Map
  def initialize
    @map = Hash.new { |hash, key| hash[key] = [] }
    @resolving = Set.new
  end

  def instructions = @map

  def abs(x, y) = [x, y]

  def from(x, y, other)
    return nil unless (ox, oy = location(other))

    [ox + x, oy + y]
  end

  def between(r1, r2)
    return nil unless (x1, y1 = location(r1))
    return nil unless (x2, y2 = location(r2))

    [x1 + (x2 - x1) / 2, y1 + (y2 - y1) / 2]
  end

  def reflect(center, other)
    return nil unless (x1, y1 = location(center))
    return nil unless (x2, y2 = location(other))

    [x1 * 2 - x2, y1 * 2 - y2]
  end

  def <<(instruction)
    case instruction
    when /is at/
      match = instruction.match(/^(?<key>[A-Z]+) is at (?<x>[\+\-]?\d+),(?<y>[\+\-]?\d+)/)
      @map[match[:key]] << [method(:abs), match[:x].to_i, match[:y].to_i]
    when /is between/
      match = instruction.match(/^(?<key>[A-Z]+) is between (?<r1>[A-Z]+) and (?<r2>[A-Z]+)/)
      @map[match[:key]] << [method(:between), match[:r1], match[:r2]]
      @map[match[:r1]] << [method(:reflect), match[:key], match[:r2]]
      @map[match[:r2]] << [method(:reflect), match[:key], match[:r1]]
    when /is [+-]\d+,[+-]\d+ from/
      match = instruction.match(/^(?<key>[A-Z]+) is (?<x>[\+\-]?\d+),(?<y>[\+\-]?\d+) from (?<rel>[A-Z]+)/)
      @map[match[:key]] << [method(:from), match[:x].to_i, match[:y].to_i, match[:rel]]
      @map[match[:rel]] << [method(:from), -match[:x].to_i, -match[:y].to_i, match[:key]]
    else
      raise "Unknown instruction: #{instruction}"
    end
  end

  def location(key)
    return nil if @resolving.include?(key)
    @resolving << key
    @map.fetch(key, []).each do |(method, *args)|
      result = method.call(*args)
      if result
        @map[key] = [[method(:abs), result[0], result[1]]]
        return result
      end
    end
    nil
  ensure
    @resolving.delete(key)
  end
end

def solve(input, dest]
  map = Map.new
  input.each_line(chomp: true) { |line| map << line }
  pp map.instructions

  map.location(dest).join(',')
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  <<~TEST_INPUT => "10492,13797",
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    G is between A and E
  TEST_INPUT
}.each do |(input, expectation)|
  result = solve(StringIO.new(input), "H")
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
  puts solve(file, "X")
end
