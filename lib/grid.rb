class Grid
  include Enumerable

  attr_reader :width, :height

  def initialize(width, height)
    @width, @height = width, height
    @buffer = Array.new(@width * @height) { yield }
  end

  def in_bounds?(x, y)
    x >= 0 && x < @width && y >= 0 && y < @height
  end

  def [](x, y)
    return nil unless in_bounds?(x, y)
    @buffer[y * @width + x]
  end

  def []=(x, y, value)
    return nil unless in_bounds?(x, y)
    @buffer[y * @width + x] = value
  end

  def each
    0.upto(@height - 1) do |y|
      0.upto(@width - 1) do |x|
        yield x, y
      end
    end
  end

  def neighbors(x, y)
    [
      self[x - 1, y],
      self[x + 1, y],
      self[x, y - 1],
      self[x, y + 1],
    ]
  end

  def to_s
    @buffer.each_slice(@width).map { |r| r.map { it.to_s.rjust(1, '_') }.join(", ") }.join("\n")
  end
end
