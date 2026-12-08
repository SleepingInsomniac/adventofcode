#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/8

require "stringio"

def solve(input)
  seed, start, length = input.readlines(chomp: true).map { it.split(': ').last }
  start, length = start.to_i, length.to_i

  # puts "Start: #{start}, Length: #{length}"

  (1..).each do |n|
    # puts "Step #{n}:"
    # puts seed
    # puts (" " * (n - 1)) + ("^" * n)
    l = seed.length
    addition = seed[(n - 1)..((n - 1) * 2)].reverse
    seed += addition
    # puts ("v" * addition.size).rjust(seed.size)
    # puts seed
    # puts
    break if seed.length >= start + length
  end

  seed[(start - 1)..(start + length - 2)]
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  <<~TEST_INPUT => "dceacbed",
    Seed: abcde
    Password start: 60
    Password length: 8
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
