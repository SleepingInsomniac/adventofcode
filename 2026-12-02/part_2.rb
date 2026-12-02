#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/2#part2

require "stringio"

WAYPOINTS = "roygbv".chars.freeze

def distance(pos, dest)
  index = WAYPOINTS.index(dest)
  [index, (index - pos - 1) % WAYPOINTS.size + 1]
end

def solve(input)
  total_distance = 0
  position = 0

  instructions = input.read.chomp.chars
  tally = instructions.tally

  instructions.size.times do
    position, travel, chosen = tally.keys.collect do |destination|
      distance(position, destination) << destination
    end.max_by { |_, t| t }

    tally[chosen] -= 1
    tally.delete(chosen) if tally[chosen] == 0

    total_distance += travel
  end

  total_distance
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  "rybryb" => 32,
  "vrvbvg" => 33,
  "groovyyoyo" => 55,
  "roygbvroygbvroygbv" => 103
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
