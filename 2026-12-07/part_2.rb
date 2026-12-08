#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/7#part2

require "stringio"

class System
  def initialize
    @pivots = {}
  end

  def add(terms, constant)
    terms = terms.transform_values(&:to_r)
    constant = constant.to_r

    terms.keys.each do |name|
      next unless (pivot = @pivots[name]) && (factor = terms.delete(name))

      rest, value = pivot
      rest.each { |other, c| terms[other] = (terms[other] || 0r) - factor * c }
      constant -= factor * value
    end
    terms.reject! { |_, c| c.zero? }
    return if terms.empty?

    name, coeff = terms.first
    rest = terms.except(name).transform_values { |c| c / coeff }
    value = constant / coeff

    @pivots.each do |other, (other_rest, other_value)|
      next unless (factor = other_rest.delete(name))

      rest.each { |n, c| other_rest[n] = (other_rest[n] || 0r) - factor * c }
      other_rest.reject! { |_, c| c.zero? }
      @pivots[other] = [other_rest, other_value - factor * value]
    end

    @pivots[name] = [rest, value]
  end

  def value(name)
    rest, value = @pivots[name]
    return nil unless rest&.empty?

    value
  end
end

class Map
  def initialize
    @axes = [System.new, System.new]
  end

  def <<(instruction)
    terms = Hash.new(0)

    case instruction
    when /is at/
      match = instruction.match(/^(?<key>[A-Z]+) is at (?<x>[\+\-]?\d+),(?<y>[\+\-]?\d+)/)
      equation({ match[:key] => 1 }, match[:x].to_i, match[:y].to_i)
    when /is between/
      match = instruction.match(/^(?<key>[A-Z]+) is between (?<r1>[A-Z]+) and (?<r2>[A-Z]+)/)
      terms[match[:key]] += 2
      terms[match[:r1]] -= 1
      terms[match[:r2]] -= 1
      equation(terms, 0, 0)
    when /is [+-]\d+,[+-]\d+ from/
      match = instruction.match(/^(?<key>[A-Z]+) is (?<x>[\+\-]?\d+),(?<y>[\+\-]?\d+) from (?<rel>[A-Z]+)/)
      terms[match[:key]] += 1
      terms[match[:rel]] -= 1
      equation(terms, match[:x].to_i, match[:y].to_i)
    else
      raise "Unknown instruction: #{instruction}"
    end
  end

  def location(key)
    x, y = @axes.map { |axis| axis.value(key) }
    return nil unless x && y

    [x.to_i, y.to_i]
  end

  def equation(terms, x, y)
    @axes[0].add(terms, x)
    @axes[1].add(terms, y)
  end
end

def solve(input, dest)
  map = Map.new
  input.each_line(chomp: true) { |line| map << line }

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
