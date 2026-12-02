#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/2

require "stringio"

WAYPOINTS = "roygbv".chars.freeze

def distance(pos, dest)
  index = WAYPOINTS.index(dest)
  [index, (index - pos - 1) % WAYPOINTS.size + 1]
end

def solve(input)
  total_distance = 0
  position = 0

  input.each_char do |instr|
    next unless WAYPOINTS.include?(instr)

    position, travel = distance(position, instr)
    total_distance += travel
  end

  total_distance
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  StringIO.new("obbvb") => 16,
  StringIO.new("roygbv") => 11,
  StringIO.new("vbgyor") => 30,
  StringIO.new("vvvvvv") => 35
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
