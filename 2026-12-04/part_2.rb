#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/4#part2

require "stringio"

class Barcode
  attr_reader :value

  def initialize(value)
    @value = value
  end

  def chars = @chars ||= @value.chars
  def char_set = @char_set ||= chars.to_set.delete('?')
  def lower_bound = char_set.size.clamp(1..)

  # Put the pattern into a grid and check if each column has only one char (or none for all ?)
  def pattern?(n)
    chars.each_slice(n).map { |s| s.size < n ? s + ('?' * (n - s.size)).chars : s }
      .transpose.map { it.to_set.delete('?').size }.all? { it <= 1 }
  end
end

def solve(input)
  total = 0
  barcode = Barcode.new(input.readlines(chomp: true).join)

  barcode.lower_bound.upto(barcode.value.size) do |n|
    if barcode.pattern?(n)
      total += n
      break
    end
  end
  total
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  <<~TEST_INPUT => 16,
    rro??
    ?g
    ?g???
    ??r?????
    ??g?
    ??
    yy?v?o
    ???v
    b?g??
    ?y??v?or
    ????r?o
    ??
    ?????
    ?r??v?r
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
