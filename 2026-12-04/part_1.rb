#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/4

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
  input.each_line(chomp: true) do |line|
    barcode = Barcode.new(line)

    barcode.lower_bound.upto(barcode.value.size) do |n|
      if barcode.pattern?(n)
        total += n
        break
      end
    end
  end
  total
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  "rgbrgbrgbr" => 3,
  "?rv"        => 2,
  "o??v???y"   => 5,
  "??bg?v??"   => 4,
  "??b?????"   => 1,
  "???"        => 1,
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
