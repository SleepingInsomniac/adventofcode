class Terminal
  alias Color = Tuple(Int, Int, Int)

  # Defined in ttycom.h:
  #
  # ttycom.h : _IOR('t', 104, struct winsize)
  # ioccom.h :
  #   #define _IOC(inout, group, num, len) \
  #     (inout | ((len & IOCPARM_MASK) << 16) | ((group) << 8) | (num))
  TIOCGWINSZ = {% if flag?(:darwin) %}
                 LibC::ULong.new(1074295912)
               {% elsif flag?(:linux) %}
                 LibC::ULong.new(0x00005413)
               {% else %}
                 raise "Unsupported platform for TIOCGWINSZ"
               {% end %}

  # Bindings for ioctl
  lib C
    struct Winsize
      rows : LibC::UShort
      cols : LibC::UShort
      width : LibC::UShort
      height : LibC::UShort
    end

    fun ioctl(fd : LibC::Int, request : LibC::ULong, ...) : LibC::Int
  end

  ESC = "\033"
  CSI = "#{ESC}["

  module ANSI
    module CLEAR
      TO_END   = "0J"
      TO_START = "1J"
      ALL      = "2J" # Clear screen
      SCROLL   = "3J" # Clears the scrollback buffer too
    end

    module CURSOR
      TRUNC   = "K" # Truncate line
      HOME    = "H" # Return to top left
      UP      = "A"
      DOWN    = "B"
      FORWARD = "C"
      BACK    = "D"
      SAVE    = "s" # Save cursor position
      RESTORE = "u" # Restore cursor position
      HIDE    = "?25l"
      SHOW    = "?25h"

      module SHAPE
        module BLOCK
          BLINKING = 1
          STEADY   = 2
        end

        module UNDERLINE
          BLINKING = 3
          STEADY   = 4
        end

        module BAR
          BLINKING = 5
          STEADY   = 6
        end
      end
    end

    module ALT_BUFFER
      ENTER = "?1049h"
      LEAVE = "?1049l"
    end
  end

  @[Flags]
  enum TextMode
    Bold
    Dim
    Italic
    Underline
    Blink
    Reverse
    Hidden
    Strikethrough
  end

  def self.size
    screen_size = uninitialized C::Winsize
    ret = C.ioctl(0, TIOCGWINSZ, pointerof(screen_size))
    if ret == -1
      errno = Errno.value
      raise "ioctl(TIOCGWINSZ) failed (#{errno}): #{errno.message}"
    end

    screen_size
  end

  @x : Int16
  @y : Int16
  @text_mode = TextMode::None
  property fore : Color::RGB? = nil
  property back : Color::RGB? = nil
  @size : C::Winsize? = nil

  def initialize(@io = STDOUT)
    @x = 0
    @y = 0
  end

  def size
    @size ||= begin
                Signal::WINCH.trap { @size = self.class.size }
                self.class.size
              end
  end

  def on_change
    Signal::WINCH.trap do
      yield
    end
  end

  # Move cursor to line, column
  def move(x : Int, y : Int)
    return if @x == x && @y == y
    @x = x.to_i16
    @y = y.to_i16
    @io.print "\033[#{@y};#{@x}H"
  end

  # Delete the rest of the line from cursor pos
  def trunc
    put(ANSI::CURSOR::TRUNK)
  end

  # Clear the screen
  def clear
    put(ANSI::CLEAR::ALL)
  end

  def home
    put(ANSI::CURSOR::HOME)
  end

  def clear_scroll
    put(ANSI::CLEAR::SCROLL)
  end

  def alt_buffer
    put(ANSI::ALT_BUFFER::ENTER)
  end

  def restore_main_buffer
    put(ANSI::ALT_BUFFER::LEAVE)
  end

  def show_cursor
    put(ANSI::CURSOR::SHOW)
  end

  def hide_cursor
    put(ANSI::CURSOR::HIDE)
  end

  # Clears the terminal, allows drawing, etc. then returns to previous state
  def in_alt_buffer
    alt_buffer
    yield
    restore_main_buffer
  end

  def cursor_shape=(shape : CursorShape)
    put(shape.value.to_s + " q")
  end

  def hidden_cursor
    hide_cursor
    yield
  ensure
    show_cursor
  end

  def text_mode
    @text_mode
  end

  def text_mode=(mode : TextMode)
    return if mode == @text_mode

    put "0m"
    put "1m" if mode.bold?
    put "2m" if mode.dim?
    put "3m" if mode.italic?
    put "4m" if mode.underline?
    put "5m" if mode.blink?
    put "7m" if mode.reverse?
    put "8m" if mode.hidden?
    put "9m" if mode.strikethrough?
    @text_mode = mode
  end

  def with_color(fore : Color? = nil, back : Color? = nil)
    old_fore = @fore
    old_back = @back
    self.fore = fore
    self.back = back
    yield
  ensure
    self.fore = old_fore
    self.back = old_back
  end

  def fore=(color : Color?)
    return if @fore == color

    if color.nil?
      @io.print "\033[39m"
    else
      @io.print "\033[38;2;", color.r.to_s, ";", color.g.to_s, ";", color.b.to_s, "m"
    end
    @fore = color
  end

  def back=(color : Color?)
    return if @back == color

    if color.nil?
      @io.print "\033[49m"
    else
      @io.print "\033[48;2;", color.r.to_s, ";", color.g.to_s, ";", color.b.to_s, "m"
    end
    @back = color
  end

  def print(*args)
    width = 0
    args.each do |a|
      if a.is_a?(String)
        width += a.size
      else
        width += 1
      end
    end
    @io.print(*args)
    @x += width
  end

  private def put(sequence)
    @io.print String.build { |io| io << CSI << sequence }
    self
  end
end
