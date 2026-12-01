struct DotDisplay
  MASKS = UInt8[
    0b00000001u8,
    0b00001000u8,
    0b00000010u8,
    0b00010000u8,
    0b00000100u8,
    0b00100000u8,
    0b01000000u8,
    0b10000000u8,
  ]

  # Given a UInt8 as the bits representing a 2x8 char, return the
  # corresponding braille character.
  def self.braille_char(bits : UInt8) : Char
    v = 0u8
    m = 0b1000_0000u8
    8.times do |n|
      v |= MASKS[n] unless bits & m == 0
      m >>= 1
    end

    code_point = 0x2800 + v
    code_point.chr
  end

  property width : UInt32
  property height : UInt32
  getter bytes : Bytes

  def initialize(@width, @height)
    @bytes = Bytes.new(@width * @height)
  end

  private def byte_mask(x, y)
    y1, y2 = y.divmod(4)
    x1, x2 = x.divmod(2)

    byte = y1 * (@width // 2) + x1
    bit = y2 * 2 + x2

    mask = 0b1000_0000u8 >> bit
    {byte, mask}
  end

  def [](x, y)
    raise "out of bounds" if x < 0 || x > @width || y < 0 || y > @height

    byte, mask = byte_mask(x, y)
    @bytes[byte] & mask > 0
  end

  def []=(x, y, value)
    raise "out of bounds" if x < 0 || x > @width || y < 0 || y > @height

    byte, mask = byte_mask(x, y)

    if value
      @bytes[byte] |= mask
    else
      @bytes[byte] &= ~mask
    end
  end

  def to_s
    w = @width // 2
    h = @height // 4

    Array(String).new(h) do |y|
      String.build do |io|
        w.times do |x|
          io << self.class.braille_char(@bytes[y * w + x])
        end
      end
    end.join("\n")
  end
end
