#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/5

require "stringio"

def press(value, button)
  case button
  when /^\d$/ then value == '0' ? button : value + button # Append
  when /^\*\d$/ then (value.to_i * button[1].to_i).to_s # Multiply
  when /^\/\d$/ then (value.to_i / button[1].to_i).to_s # Divide
  when /^\d\-\>\d$/ then value.gsub(/#{button[0]}/, button[-1].to_s) # Replace
  when /oct/ then value.to_i.to_s(8)
  when /bksp/ then (value[0..-2].to_i.to_s)
  end
end

def press_all(values, buttons)
  results = []
  values.each do |value|
    buttons.each do |button|
      results << press(value, button)
    end
  end
  results.uniq
end

def solve(input)
  buttons = input.read.chomp[1...-1].split("] [")

  values = %w[0]

  1.upto(3) do |presses|
    result = press_all(values, buttons)
    values = (values + result).uniq
  end

  values.map(&:to_i).sum
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  <<~TEST_INPUT => 4268,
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
