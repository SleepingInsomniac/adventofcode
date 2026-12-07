#!/usr/bin/env ruby

# https://adventofcode.com/2026/day/6#part2

require "stringio"
require_relative "../lib/grid"

ORIENTATIONS = [
  [1,  0,  0,  1],
  [1,  0,  0, -1],
  [-1, 0,  0, -1],
  [-1, 0,  0,  1],
  [0,  1,  1,  0],
  [0,  1, -1,  0],
  [0, -1,  1,  0],
  [0, -1, -1,  0],
]

class Node
  include Enumerable

  attr_reader :id, :child

  def initialize(id, child)
    @id, @child = id, child
  end

  def length
    @child ? @child.length + 1 : 1
  end

  def to_s
    @child ? "#{@id} < #{@child.to_s}" : "#{@id}"
  end

  def each
    curr = self
    loop do
      yield curr.id
      break unless curr.child
      curr = curr.child
    end
  end
end

class Lights
  def initialize(lights)
    @lights = lights
  end

  def corners
    @lights.filter { |id, connections| connections.size == 2 }.keys
  end

  def neighbors?(a, b)
    @lights[a].include?(b)
  end

  def path(origin, dest)
    visited = Set.new([origin])
    distance = 0

    nodes = [Node.new(origin, nil)]
    node = nil

    loop do
      node = nodes.pop
      break if node.id == dest

      @lights[node.id].each do |id|
        nodes.unshift(Node.new(id, node)) unless visited.include?(id)
        visited << id
      end
    end

    node
  end

  def to_grid
    c1, c2, c3, c4 = corners
    e1, e2 = [path(c1, c2), path(c1, c3), path(c1, c4)].sort_by(&:length).first(2)
    grid = Grid.new(e1.length, e2.length) { nil }
    e1.each_with_index { |id, x| grid[grid.width - x - 1, 0] = id }
    e2.each_with_index { |id, y| grid[0, grid.height - y - 1] = id }

    1.upto(grid.height - 1) do |y|
      1.upto(grid.width - 1) do |x|
        above = grid[x, y - 1]
        left = grid[x - 1, y]
        neighbors = (grid.neighbors(x, y - 1) + grid.neighbors(x - 1, y)).compact
        candidates = (@lights[above] & @lights[left])
        candidates = candidates.difference(neighbors)
        grid[x, y] = candidates.first
      end
    end

    grid
  end
end

def orient(grid, anchors, target)
  by_id = {}
  grid.each { |x, y| by_id[grid[x, y]] = [x, y] }
  o1, t1 = by_id[1], anchors[1]

  apply = ->(m, id) {
    dx, dy = by_id[id][0] - o1[0], by_id[id][1] - o1[1]
    [t1[0] + m[0] * dx + m[1] * dy, t1[1] + m[2] * dx + m[3] * dy]
  }

  fits = ORIENTATIONS.select { |m| [2, 3].all? { |i| apply.(m, i) == anchors[i] } }
  apply.(fits[0], target).join(",")
end

def solve(input, anchors, target)
  lights = {}

  input.each(chomp: true) do |line|
    id, *connections = line.split(/[-,]/).map(&:to_i)
    [id, *connections].each { |id| lights[id] ||= Set.new }

    lights[id] |= connections.to_set
    connections.each { |c| lights[c] << id }
  end

  grid = Lights.new(lights).to_grid
  orient(grid, anchors, target)
end

# Tests ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

tests = {
  <<~TEST_INPUT => "12,22",
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
  TEST_INPUT
}.each do |(input, expectation)|
  result = solve(StringIO.new(input), {1 => [11,20], 2 => [10,22], 3 => [12,20]}, 7)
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
  puts solve(file, {1 => [47,30], 2 => [29,59], 3 => [56,35]}, 2026)
end
