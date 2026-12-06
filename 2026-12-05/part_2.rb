#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/5#part2

require "stringio"

def press(value, button)
  new_val = case button
  when /^\d$/ then value == '0' ? button : value + button # Append
  when /^\*\d$/ then (value.to_i * button[1].to_i).to_s # Multiply
  when /^\/\d$/ then (value.to_i / button[1].to_i).to_s # Divide
  when /^\d\-\>\d$/ then value.gsub(/#{button[0]}/, button[-1].to_s) # Replace
  when /oct/ then value.to_i.to_s(8)
  when /bksp/ then (value[0..-2].to_i.to_s)
  end

  new_val.size > 4 ? value : new_val
end

def press_all(values, buttons)
  results = Set.new
  values.each do |value|
    buttons.each do |button|
      results << press(value, button)
    end
  end
  results
end

def solve(input)
  buttons = input.read.chomp[1...-1].split("] [")

  values = Set.new(%w[0])

  loop do
    current_size = values.size
    values |= press_all(values, buttons)
    break if values.size == current_size
  end

  values.map(&:to_i).sum
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  <<~TEST_INPUT => 35332647,
  [9] [*9] [/2] [1->9] [oct] [bksp]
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
